import { describe, expect, it } from 'vitest';
import { advance, assertState, capacity, execute, newGame, rate } from '../src/core/engine';
import { expeditionStatus } from '../src/core/dispatch';
import { marchQuote } from '../src/core/vip';
import { exportSave, parseSave } from '../src/core/storage';
import type { Command, GameState } from '../src/core/types';

function fixture(room = 1000, vip = false) {
  const s = newGame('gather', '仓容返航', 1791158400000, 420042);
  if (vip) s.vip = { version: 1, paidGold: 1000000, lastDaily: -1 };
  s.wallet.iron = capacity(s) - room;
  s.remainders.iron = 3599999;
  return s;
}
const act = (s: GameState, c: Command) => execute(s, c, s.now, 'order' + s.revision).state;
const gather = { type: 'march', targetId: 'site-0', mission: 'gather' } as const;
const early = { ...gather, returnAtCapacity: true };
const depart = (s: GameState) => act(s, early);
const phase = (s: GameState) => advance(s, s.marches[0].dueAt);
const quote = (s: GameState) => marchQuote(s, s.world[0], s.formation, true);
const receipt = (s: GameState) => s.expeditionLog![0];

describe('按仓容提前返航', () => {
  it('突破驻军后按幸存车辆重算载重，保存读档不恢复满编载重', async () => {
    const s = newGame('guard', '战损返航', 1791000000000, 180018);
    for (const id of Object.keys(s.buildings) as Array<keyof typeof s.buildings>)
      s.buildings[id] = 120;
    for (const id of Object.keys(s.tech) as Array<keyof typeof s.tech>) s.tech[id] = 60;
    s.commander.leadership = 60;
    s.commander.prestige = 40 * 59 ** 2;
    const site = s.world.find(
      (v) => v.kind === 'mine' && v.resource === 'iron' && v.level === 120,
    )!;
    s.formation = ['tank', 'tank_destroyer', 'tank', 'spg', 'rocket', 'spg'].map((id) => {
      const unitId = id + '_t7',
        count = 315;
      s.available[unitId] += count;
      s.createdUnits[unitId] += count;
      return { unitId, count };
    });
    const sent = act(s, { ...early, targetId: site.id });
    const at = phase(sent);
    const m = at.marches[0];
    expect(m.phase).toBe('gathering');
    expect(m.capacity).toBeLessThan(sent.marches[0].capacity);
    expect(m.capacity).toBe(
      m.troops.reduce((n, t) => n + (t ? m.unitLoads![t.unitId] * t.count : 0), 0),
    );
    const saved = await parseSave(await exportSave(at));
    expect(saved.marches).toEqual(at.marches);
    const end = phase(phase(saved));
    expect(receipt(end).stored!.iron).toBe(m.capacity);
    expect(receipt(end).discarded!.iron).toBe(0);
  });
  it('默认和旧档仍按满载采集，超仓丢弃', () => {
    const s = fixture();
    const full = marchQuote(s, s.world[0], s.formation);
    const sent = act(s, gather);
    expect(sent.marches[0]).not.toHaveProperty('returnAtCapacity');
    expect(act(s, { ...gather, returnAtCapacity: false }).marches).toEqual(sent.marches);
    const restored = JSON.parse(JSON.stringify(sent));
    assertState(restored);
    const end = advance(restored, s.now + full.totalMs);
    expect(receipt(end).cargo!.iron).toBe(full.amount);
    expect(receipt(end).discarded!.iron).toBeGreaterThan(0);
  });
  it.each([false, true])('预估和结算考虑去程、返程、自产余数及 VIP 免费时间 (%s)', (vip) => {
    const s = fixture(1000, vip);
    const q = quote(s);
    const sent = depart(s);
    expect(q.amount).toBeGreaterThan(0);
    expect(q.amount).toBeLessThan(1000);
    const remaining = advance(sent, s.now + Math.floor(q.outboundMs / 2));
    expect(expeditionStatus(remaining, remaining.marches[0]).returnMs + remaining.now).toBe(
      s.now + q.totalMs,
    );
    const at = phase(sent);
    expect(at.marches[0].phase).toBe(vip ? 'returning' : 'gathering');
    expect(at.marches[0].capacity).toBe(q.amount);
    const end = advance(JSON.parse(JSON.stringify(at)), s.now + q.totalMs);
    expect(receipt(end).stored!.iron).toBe(q.amount);
    expect(receipt(end).discarded!.iron).toBe(0);
    expect(end.wallet.iron).toBe(
      s.wallet.iron +
        q.amount +
        Math.floor((rate(s, 'iron') * q.totalMs + s.remainders.iron) / 3600000),
    );
    expect(capacity(s) - end.wallet.iron).toBeLessThanOrEqual(1);
    expect(end.available).toEqual(s.available);
    assertState(end);
  });
  it('已满仓直接回程，途中支出后按抵达时库存重算', () => {
    const s = fixture(0);
    expect(quote(s).amount).toBe(0);
    const sent = depart(s);
    const back = phase(sent);
    expect(back.marches[0].phase).toBe('returning');
    expect(receipt(phase(back)).cargo!.iron).toBe(0);
    const paid = act(sent, { type: 'upgrade', building: 'hq' });
    const working = phase(paid);
    expect(working.marches[0].phase).toBe('gathering');
    expect(working.marches[0].capacity).toBeGreaterThan(0);
  });
  it('在外可手动召回，按已采数量结算，休整跨过归队时仅入库一次', () => {
    const s = fixture();
    const at = phase(depart(s));
    const partial = advance(at, at.now + Math.floor((at.marches[0].dueAt - at.now) / 2));
    const held = partial.marches[0].cargo.iron;
    expect(held).toBeGreaterThan(0);
    expect(held).toBeLessThan(quote(s).amount);
    const back = act(partial, { type: 'recall', marchId: partial.marches[0].id });
    const end = act(back, { type: 'rest', minutes: 480 });
    expect(receipt(end).stored!.iron).toBe(held);
    expect(end.counters.cargo).toBe(held);
    const again = act(end, { type: 'rest', minutes: 480 });
    expect(again.counters.cargo).toBe(held);
    expect(again.expeditionLog).toHaveLength(1);
    const auto = act(depart(s), { type: 'rest', minutes: 480 });
    expect(receipt(auto).stored!.iron).toBe(quote(s).amount);
    expect(auto.expeditionLog).toHaveLength(1);
  });
  it('少量矿储优先于可用仓容，归队新增资源仍遵守上限', () => {
    const s = fixture(2000);
    s.world[0].reserve = 200;
    expect(quote(s).amount).toBe(200);
    const back = phase(phase(depart(s)));
    back.wallet.iron = capacity(back);
    const end = phase(back);
    expect(receipt(end).discarded!.iron).toBe(200);
    expect(receipt(end).stored!.iron).toBe(0);
    expect(end.wallet.iron).toBe(capacity(end));
  });
  it('两支队伍同时采同类资源，各按实际归队次序入库，溢出在收据中可追溯', () => {
    const s = fixture(1000);
    const other = s.world.find(
      (v) => v.id !== early.targetId && v.kind === 'mine' && v.resource === 'iron',
    )!;
    other.guards = [null, null, null, null, null, null];
    const formation = [{ unitId: 'tank_t1', count: 10 }, null, null, null, null, null];
    const first = act(s, { ...early, formation });
    const both = act(first, { ...early, formation, targetId: other.id });
    expect(both.marches).toHaveLength(2);
    const end = act(both, { type: 'rest', minutes: 480 });
    expect(end.marches).toHaveLength(0);
    const log = end.expeditionLog!;
    expect(log).toHaveLength(2);
    expect(
      log.every((e) => e.cargo!.iron > 0 && e.stored!.iron + e.discarded!.iron === e.cargo!.iron),
    ).toBe(true);
    expect(log.some((e) => e.discarded!.iron > 0)).toBe(true);
    expect(end.wallet.iron).toBe(capacity(s));
    expect(end.available.tank_t1).toBe(s.available.tank_t1);
    assertState(end);
  });
  it('拒绝非布尔值和据点突袭，存档校验也不可绕过', () => {
    const s = fixture();
    expect(() => act(s, { ...early, returnAtCapacity: 'yes' } as unknown as Command)).toThrow();
    expect(() => act(s, { ...early, targetId: 'site-6', mission: 'raid' })).toThrow();
    const sent = depart(s);
    Object.assign(sent.marches[0], { returnAtCapacity: 1 });
    expect(() => assertState(sent)).toThrow();
    Object.assign(sent.marches[0], { returnAtCapacity: true, mission: 'raid' });
    expect(() => assertState(sent)).toThrow();
  });
});
