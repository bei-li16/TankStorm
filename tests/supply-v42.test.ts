import { describe, expect, it } from 'vitest';
import { dailySupply, leadershipChance } from '../src/core/commander';
import { execute, newGame } from '../src/core/engine';
import { exportSave, parseSave } from '../src/core/storage';

const now = 1791158400000;
const day = 86400000;
const claim = { type: 'daily' } as const;

describe('指挥中心每日补给', () => {
  it.each([
    [1, 1, 0],
    [20, 1, 0],
    [21, 1, 1],
    [29, 1, 1],
    [30, 2, 1],
    [60, 17, 1],
    [100, 65, 1],
    [120, 101, 1],
  ])('指挥中心 %i 级的实领数量与预告相同', (hq, books, skillPoints) => {
    const s = newGame('supply', '统率补给', now, 420042);
    s.buildings.hq = hq;
    const reward = { books, skillPoints, prestige: 20, crystal: 100, gold: 5 };
    expect(dailySupply(hq)).toEqual(reward);
    const { state: next, result } = execute(s, claim, now, 'claim');
    expect(result).toContain('统率书 +' + books);
    for (const k of ['books', 'skillPoints', 'prestige'] as const)
      expect(next.commander[k] - s.commander[k]).toBe(reward[k]);
    for (const k of ['gold', 'crystal'] as const)
      expect(next.wallet[k] - s.wallet[k]).toBe(reward[k]);
    expect(execute(next, claim, now, 'claim').state).toBe(next);
    expect(() => execute(next, claim, now, 'again')).toThrow('今日补给已领取');
  });

  it('补给不能靠读档、升级建筑或跨过多个刷新日重复领取', async () => {
    const s = newGame('supply', '存档补给', now, 420042);
    const first = execute(s, claim, now, 'first').state;
    first.buildings.hq = 120;
    const saved = await parseSave(await exportSave(first));
    expect(() => execute(saved, claim, now, 'again')).toThrow('今日补给已领取');
    const next = execute(saved, claim, now + 30 * day, 'later').state;
    expect(next.commander.books - first.commander.books).toBe(101);
  });

  it('奖励单调增长，满级基地连续领取十次覆盖 0.1% 升级的期望用书量', () => {
    for (let level = 2; level <= 120; level++)
      expect(dailySupply(level).books).toBeGreaterThanOrEqual(dailySupply(level - 1).books);
    expect(leadershipChance(120)).toBe(10);
    expect(leadershipChance(192)).toBe(10);
    const books = dailySupply(120).books;
    const expected = 10000 / leadershipChance(192);
    expect(books * 9).toBeLessThan(expected);
    expect(books * 10).toBeGreaterThanOrEqual(expected);
  });
});
