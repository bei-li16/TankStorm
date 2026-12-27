// Compare proposals by compiling a temporary battle module. Production source is read-only.
import assert from 'node:assert/strict';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseArgs } from 'node:util';
import { loadRules, profiles, sampleSeeds } from './combat-rules.mjs';
import { series, squad } from './combat.mjs';

const td = 'tank_destroyer';
const full = (id) => Array(6).fill(id);
const cases = {
  solo: [[td], ['tank']],
  tank: [full(td), full('tank')],
  artillery: [full(td), full('spg')],
  rockets: [full(td), full('rocket')],
  mixedTank: [['tank', 'tank', 'tank', td, td, td], full('tank')],
  mixed: [
    ['tank', 'tank', 'tank', 'tank', td, 'tank'],
    ['tank', 'tank', 'tank', 'spg', 'rocket', 'spg'],
  ],
};

export async function candidate(step, tankOnly) {
  if (step === 0) return loadRules();
  assert(Number.isInteger(step) && step > 0);
  // Multiply the penetrating damage after flat defense, not the base attack.
  // Enemy columns are counted at the start of each action, including follow-up fire.
  let patched = 0;
  const plugin = {
    name: 'column-trial',
    setup(build) {
      build.onLoad({ filter: /[\\/]src[\\/]core[\\/]battle\.ts$/ }, ({ path }) => {
        const source = readFileSync(path, 'utf8');
        const anchor = 'BigInt(profile.patternMultiplierBps)';
        assert.equal(
          source.split(anchor).length,
          2,
          'Recheck the production multiplier before testing',
        );
        const trial = `BigInt(profile.patternMultiplierBps + (source.classId === 'tank_destroyer'
          ${tankOnly ? "&& target.classId === 'tank'" : ''}
          ? ${step * 100} * (new Set(enemies.map(t => (t.slot - 1) % 3)).size - 1) : 0))`;
        patched++;
        return { contents: source.replace(anchor, trial), loader: 'ts' };
      });
    },
  };
  const rules = await loadRules({ plugins: [plugin] });
  assert.equal(patched, 1);
  assert.equal(rules.content.rules.battle.classProfiles[td].patternMultiplierBps, 10000);
  return rules;
}

function compare(rules, seeds, profile, [a, b]) {
  const left = squad(rules, profile, a),
    right = squad(rules, profile, b);
  const forward = series(rules, seeds, left, right);
  const reverse = series(rules, seeds, right, left);
  const own = (k) => forward.sides[0][k] + reverse.sides[1][k];
  const enemy = (k) => forward.sides[1][k] + reverse.sides[0][k];
  return {
    battles: seeds.length * 2,
    wins: own('wins'),
    sent: own('sent'),
    lost: own('lost'),
    enemySent: enemy('sent'),
    enemyLost: enemy('lost'),
    effective: own('effective'),
    firstWins: forward.sides[0].wins,
    secondWins: reverse.sides[1].wins,
  };
}

const pct = (n, d) => ((100 * n) / d).toFixed(1) + '%';
function explain({ rows, seed, samples, battles }) {
  const lines = [
    '# 歼击车对多列目标的增益试验',
    '',
    `首个种子 ${seed}，每组 ${samples} 个配对种子，双方轮流先攻。共 ${battles.toLocaleString('en-US')} 场。候选规则只存在于测试进程，当前游戏沿用 0% 档。`,
    '',
    '每次歼击车开火时按仍有守军的列数计。每多一列就为已破防的伤害增加一档，三列时累加两档。保留对列首个目标、连击减半、暴击和减伤判定。单列对照包含先后攻两种顺序。',
    '',
    '下表聚焦后期档，科技与统率均为 120 级，各技能 90 级。限定组只对坦克目标生效。单格对坦克的胜负、战损和伤害在所有档位均与原版一致。',
    '',
    '|每多一列|六格对坦克胜率|坦克战损率|对火炮胜率|对火箭胜率|三坦三歼对六坦胜率|五坦一歼对混编战损率|',
    '|---|---:|---:|---:|---:|---:|---:|',
  ];
  for (const r of rows.filter((row) => row.profile === '后期')) {
    const win = (s) => pct(s.wins, s.battles);
    lines.push(
      `|${r.step}%${r.tankOnly ? ' 限定' : ''}|${win(r.tank)}|${pct(r.tank.enemyLost, r.tank.enemySent)}|${win(r.artillery)}|${win(r.rockets)}|${win(r.mixedTank)}|${pct(r.mixed.lost, r.mixed.sent)}|`,
    );
  }
  lines.push(
    '',
    '坦克战损按纯歼击车对六格坦克时坦克方的损失计。三坦三歼为前排坦克、后排歼击车。五坦一歼的 5 号位是歼击车，敌方前三格坦克，后三格依次为自行火炮、火箭车、自行火炮。其余各列为纯系。',
    '',
  );
  for (const r of rows.filter((row) => row.tankOnly && row.profile === '后期')) {
    const pairs = profiles.map((p) => {
      const group = rows.filter((row) => row.profile === p.name);
      const score = (row) => pct(row.mixedTank.wins, row.mixedTank.battles);
      return `${p.name} ${score(group[0])} → ${score(group.find((row) => row.tankOnly && row.step === r.step))}`;
    });
    lines.push(
      `每列 ${r.step}% 限定组对比原版，三坦三歼对六坦胜率依次为${pairs.join('、')}。对纯火炮和纯火箭车的战损、胜负和伤害在每一档均与原版一致。`,
      '',
    );
  }
  return lines.join('\n');
}

export async function runCombatTrial({
  outDir,
  seed = 420042,
  samples = 128,
  steps = [0, 15, 25, 40, 60, 80],
  tankSteps = [60],
} = {}) {
  const seeds = sampleSeeds(seed, samples);
  assert.equal(steps[0], 0);
  const rows = [];
  for (const { step, tankOnly } of [
    ...steps.map((step) => ({ step, tankOnly: false })),
    ...tankSteps.map((step) => ({ step, tankOnly: true })),
  ]) {
    const rules = await candidate(step, tankOnly);
    for (const p of profiles) {
      const row = { profile: p.name, step, tankOnly };
      for (const [key, duel] of Object.entries(cases)) row[key] = compare(rules, seeds, p, duel);
      if (step) {
        const base = rows.find((r) => !r.step && r.profile === p.name);
        assert.deepEqual(row.solo, base.solo, 'Single-column output changed');
        if (tankOnly) {
          assert.deepEqual(row.artillery, base.artillery, 'Unexpected effect against artillery');
          assert.deepEqual(row.rockets, base.rockets, 'Unexpected effect against rockets');
        }
      }
      rows.push(row);
    }
  }
  const battles = rows.length * Object.keys(cases).length * 2 * samples;
  const data = { seed, samples, battles, cases, rows };
  const markdown = explain(data);
  if (outDir) {
    mkdirSync(outDir, { recursive: true });
    writeFileSync(resolve(outDir, 'combat-trial.json'), JSON.stringify(data, null, 2) + '\n');
    writeFileSync(resolve(outDir, 'combat-trial.md'), markdown);
  }
  return { data, markdown };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const { values } = parseArgs({
    options: {
      'out-dir': { type: 'string', default: 'tmp/audit42' },
      seed: { type: 'string', default: '420042' },
      samples: { type: 'string', default: '128' },
    },
  });
  const { data } = await runCombatTrial({
    outDir: values['out-dir'],
    seed: Number(values.seed),
    samples: Number(values.samples),
  });
  console.log(
    `Combat trial: ${data.battles} battles, seed ${data.seed}, output in ${values['out-dir']}`,
  );
}
