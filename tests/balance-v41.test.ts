import { describe, it, expect } from 'vitest';
import { newGame, execute, advance, assertState } from '../src/core/engine';
import { unitList, techNames } from '../src/core/content';
import { army, commanderStats } from '../src/core/battle';
import { attributeSheet } from '../src/core/attributes';
import { armyPower, powerOverview } from '../src/core/power';
import { prestigeRequired } from '../src/core/commander';
import { exportSave, parseSave } from '../src/core/storage';
import { allJobs } from '../src/core/vip';
import type { Command } from '../src/core/types';

const start = 1791158400000;
const fresh = () => newGame('v41', '总量回归', start, 410041);

describe('v41 power attribution and settlement invariants', () => {
  it('links each armor benefit to the actual research and does not advertise a single base defense for a mixed formation', () => {
    const s = fresh();
    s.tech.armorPlating = 30;
    s.buildings.factory = s.buildings.hq = 60;
    const a = attributeSheet(s, s.formation);
    const hp = a.byUnit.tank_t1.rows.find((r) => r.id === 'hp')!;
    expect(hp.source).toContain(techNames.hp);
    expect(hp.source).toContain(techNames.armorPlating);
    const mixed = a.formation.rows.find((r) => r.id === 'defense')!;
    expect(mixed.source).toContain('各车型基础防御');
    expect(mixed.source).toContain(techNames.armorPlating);
  });
  it('keeps power and its breakdown aligned for every model after inventory and commander changes', () => {
    const s = fresh();
    for (const u of unitList) {
      s.createdUnits[u.unitId] += 75;
      s.available[u.unitId] += 75;
    }
    for (const l of [1, 60, 120, 192, 2500, 1]) {
      s.commander.leadership = l;
      s.commander.prestige = prestigeRequired(l);
      s.commander.extraFireSkill = l;
      s.commander.initiativeSkill = l;
      s.commander.attackSkill = l;
      s.tech.armorPlating = Math.min(l, 120);
      const p = powerOverview(s, s.formation),
        a = attributeSheet(s, s.formation);
      expect(a.formation.power).toBe(
        armyPower(army(s.formation, s.tech, l, s.commander), commanderStats(s.tech, s.commander)),
      );
      for (const u of unitList) {
        const row = a.byUnit[u.unitId];
        expect(row.power).toBe(p.units[u.unitId]);
        expect(row.base + row.rows.reduce((n, v) => n + v.delta, 0)).toBe(row.power);
      }
      expect(a.ceiling.power).toBe(p.ceiling);
      p.base.tank_t1 = -1;
      expect(powerOverview(s, s.formation).base.tank_t1).toBeGreaterThan(0);
    }
  });
  it('settles 500-unit deliveries, a cancellation, queues and a returning mine identically across clock boundaries', async () => {
    let state = fresh();
    state.buildings.hq =
      state.buildings.lab =
      state.buildings.factory =
      state.buildings.warehouse =
        60;
    state.industry = { version: 1, factory2: 59, refit: 60 };
    state.vip = { version: 1, paidGold: 1000000, lastDaily: -1 };
    for (const id of Object.keys(state.wallet))
      state.wallet[id as keyof typeof state.wallet] = 10000000;
    state.available.tank_t1 += 2500;
    state.damaged.tank_t7 = 2000;
    state.createdUnits.tank_t1 += 2500;
    state.createdUnits.tank_t7 = 2000;
    state.tech.attack = state.tech.hp = state.tech.gather = state.tech.construction = 20;
    const command = (c: Command) => {
      const id = 'batch-' + state.revision;
      state = execute(state, c, state.now, id).state;
      expect(execute(state, c, state.now, id).state).toBe(state);
    };
    command({ type: 'march', targetId: 'site-0', mission: 'gather' });
    for (const tech of ['attack', 'hp', 'gather', 'construction'] as const) {
      command({ type: 'research', tech });
      command({ type: 'produce', unitId: 'tank_t1', count: 500, facility: 'factory' });
      command({ type: 'produce', unitId: 'tank_t1', count: 500, facility: 'factory2' });
      command({ type: 'refit', unitId: 'tank_t2', count: 500 });
      command({ type: 'repair', unitId: 'tank_t7', count: 500 });
    }
    expect(allJobs(state)).toHaveLength(20);
    expect(state.jobBacklog).toHaveLength(15);
    state = advance(state, start + 3600000);
    const j = state.jobs.production!;
    expect(j.completed).toBeGreaterThan(0);
    expect(j.completed).toBeLessThan(500);
    const iron = state.wallet.iron;
    command({ type: 'cancel', kind: 'production', seq: j.seq });
    expect(state.wallet.iron - iron).toBe(j.unitCost.iron! * (500 - j.completed));
    const target = start + 720 * 3600000;
    const once = advance(state, target);
    let split = state;
    for (const hour of [2, 5, 13, 80, 210, 360, 720]) {
      split = advance(split, start + hour * 3600000);
      if (hour === 5) split = await parseSave(await exportSave(split));
    }
    expect({ ...split, revision: once.revision }).toEqual(once);
    expect(allJobs(once)).toHaveLength(0);
    expect(once.expeditionLog).toHaveLength(1);
    expect(once.expeditionLog![0].stored!.iron).toBeGreaterThan(0);
    expect(once.available.tank_t7).toBe(2000);
    expect(once.available.tank_t2).toBe(2000);
    assertState(once);
  });
});
