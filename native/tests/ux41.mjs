// Generate isolated saves, or add --run [--matrix | --timing] to import and
// exercise a copy of the native project without touching a player's files.
import { build } from 'esbuild';
import { execFileSync } from 'node:child_process';
import { copyFileSync, cpSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
const root = resolve(import.meta.dirname, '../..');
const out = resolve(root, 'artifacts/ux');
mkdirSync(out, { recursive: true });
await build({
  stdin: {
    contents: String.raw`
import {newGame,assertState,capacity,execute} from './src/core/engine';
import {exportSave} from './src/core/storage';
import {prestigeRequired} from './src/core/commander';
import {unitList} from './src/core/content';
import {writeFileSync} from 'node:fs';
async function main() {
  let s=newGame('ux41','三条流程验收',Date.now(),41);
  for (const k of Object.keys(s.buildings)) s.buildings[k]=68;
  s.buildings.hq=90;
  s.industry={version:1,factory2:65,refit:64};
  s.commander.prestige=prestigeRequired(100);
  s.commander.leadership=60;
  s.commander.attackSkill=20;
  s.vip={version:1,paidGold:500000,lastDaily:-1};
  for (const k of Object.keys(s.tech)) s.tech[k]=30;
  for (const k of Object.keys(s.wallet)) s.wallet[k]=Math.floor(capacity(s)*0.8);
  s.wallet.gold=500000;
  for (const u of unitList) {s.available[u.unitId]+=5000;s.createdUnits[u.unitId]+=5000;}
  for (const k of Object.keys(s.arsenal.cores)) s.arsenal.cores[k]=2000;
  s.damaged.rocket_t6=750;
  s.createdUnits.rocket_t6+=750;
  s.formation=Array.from({length:6},()=>({unitId:'rocket_t7',count:250}));
  for(let i=0;i<3;i++) s=execute(s,{type:'produce',facility:'factory2',unitId:'tank_t7',count:50},s.now,'fixture'+i).state;
  const site=s.world.find(t=>t.id==='site-0');
  if(site.kind!=='mine') throw Error('Unexpected world fixture');
  site.guards=[{unitId:'tank_t1',count:1},null,null,null,null,null];
  assertState(s);
  writeFileSync('artifacts/ux/ux41.json',await exportSave(s));
  s.wallet[site.resource]=0;
  writeFileSync('artifacts/ux/ux41-gather.json',await exportSave(s));
  s.wallet.crystal=0;
  s.wallet.gold=0;
  s.wallet[site.resource]=capacity(s);
  assertState(s);
  writeFileSync('artifacts/ux/ux41-full.json',await exportSave(s));
  console.log('UX41_FIXTURE_READY',site.resource,site.id);
}
main();`,
    resolveDir: root,
    loader: 'ts',
  },
  bundle: true,
  platform: 'node',
  format: 'cjs',
  outfile: out + '/ux41.cjs',
});
execFileSync(process.execPath, [out + '/ux41.cjs'], { cwd: root, stdio: 'inherit' });

if (process.argv.includes('--run')) {
  const godot = resolve(root, '.tools/godot/Godot_v4.6.2-stable_win64_console.exe');
  const project = resolve(out, 'native');
  const rules = resolve(out, 'release/development');
  const data = resolve(out, 'appdata');
  for (const sub of [data, project + '/tests', rules + '/runtime']) {
    mkdirSync(sub, { recursive: true });
  }
  for (const name of ['assets', 'scripts', 'main.tscn', 'tests/ux41.gd', 'tests/ux41.tscn']) {
    cpSync(resolve(root, 'native', name), resolve(project, name), { recursive: true });
  }
  writeFileSync(
    resolve(project, 'project.godot'),
    readFileSync(resolve(root, 'native/project.godot'), 'utf8').replace(
      /^config\/name=.*$/m,
      'config/name="TankStormUX41"',
    ),
  );
  copyFileSync(process.execPath, rules + '/runtime/node.exe');
  await build({
    entryPoints: [resolve(root, 'native/rules/bridge.ts')],
    bundle: true,
    platform: 'node',
    target: 'node24',
    format: 'cjs',
    outfile: rules + '/rules/bridge.cjs',
  });
  const opts = {
    cwd: root,
    windowsHide: true,
    env: { ...process.env, APPDATA: data },
    stdio: 'inherit',
    timeout: 300000,
  };
  execFileSync(godot, ['--headless', '--path', project, '--editor', '--import'], opts);
  const dir = resolve(out, 'run-' + Date.now());
  const flags = process.argv.filter((v) =>
    ['--matrix', '--timing', '--baseline', '--recovery', '--reopen'].includes(v),
  );
  console.log('UX41_OUTPUT', dir);
  execFileSync(
    godot,
    ['--path', project, 'res://tests/ux41.tscn', '--', '--smoke', '--qa-output=' + dir, ...flags],
    opts,
  );
  if (!JSON.parse(readFileSync(resolve(dir, 'ui.json'), 'utf8')).pass) {
    throw Error('Native UI route failed');
  }
}
