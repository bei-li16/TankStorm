// Build a shared save pair and a deterministic, mixed-class replay for both releases.
import assert from 'node:assert/strict';
import { writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { assertState, execute, newGame } from '../../../src/core/engine';
import { exportSave } from '../../../src/core/storage';
import { army, simulate } from '../../../src/core/battle';
import { battleSummary } from '../../../src/core/overview';
import type { Command } from '../../../src/core/types';

function write(name: string, contents: string) {
  writeFileSync(join(__dirname, name), contents, { flag: 'wx' });
}

async function main() {
  const vehicles = ['rocket', 'tank', 'rocket', 'spg', 'tank_destroyer', 'tank'];
  const troops = army(vehicles.map((id) => ({ unitId: id + '_t7', count: 150 })));
  const report = simulate(troops, structuredClone(troops), 2751, 'training');
  Object.assign(report, { title: '钢铁堡垒', id: 'replay41', summary: battleSummary(report) });
  write('battle.json', JSON.stringify(report));

  let s = newGame('bench41', '负载实测', Date.now(), 41);
  for (const k of Object.keys(s.buildings) as (keyof typeof s.buildings)[]) s.buildings[k] = 94;
  s.buildings.hq = 100;
  for (const k of Object.keys(s.tech) as (keyof typeof s.tech)[]) s.tech[k] = 75;
  s.industry = { version: 1, factory2: 90, refit: 85 };
  s.vip = { version: 1, paidGold: 1000000, lastDaily: -1 };
  for (const k of Object.keys(s.wallet) as (keyof typeof s.wallet)[]) s.wallet[k] = 1000000000;
  s.damaged.tank_t7 = s.createdUnits.tank_t7 = 8000;
  s.available.tank_t6 = s.createdUnits.tank_t6 = 10000;
  assert(s.arsenal);
  for (const id of Object.keys(s.arsenal.cores)) s.arsenal.cores[id] = 10000;
  s.cleared = Array.from({ length: 350 }, (_, i) => i);
  let seq = 0;
  function act(c: Command) {
    s = execute(s, c, s.now, 'b' + ++seq).state;
  }
  const buildings = ['iron', 'oil', 'lead', 'titanium', 'crystal', 'lab', 'warehouse'] as const;
  for (const building of buildings) act({ type: 'upgrade', building });
  for (const tech of ['hp', 'attack', 'production', 'construction'] as const) {
    act({ type: 'research', tech });
    for (const facility of ['factory', 'factory2'] as const)
      act({ type: 'produce', facility, unitId: 'tank_t5', count: 500 });
    act({ type: 'repair', unitId: 'tank_t7', count: 500 });
    act({ type: 'refit', unitId: 'tank_t7', count: 500 });
  }
  for (const k of Object.keys(s.wallet) as (keyof typeof s.wallet)[]) s.wallet[k] = 142000000;
  assertState(s);
  assert.equal(s.jobBacklog?.length, 15);
  write('full.json', await exportSave(s));

  let t = newGame('archive41', '战报实测', s.now, 41);
  t = execute(t, { type: 'battle', stage: 0, training: true }, s.now, 'preview').state;
  s.reports = Array.from({ length: 400 }, (_, i) => ({
    ...structuredClone(t.reports[0]),
    id: 'r' + i,
    at: s.now - i * 60000,
  }));
  s.sequence = 1000;
  assertState(s);
  write('archive.json', await exportSave(s));
}

void main();
