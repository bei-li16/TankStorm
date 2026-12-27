import { describe, expect, it } from 'vitest';
import { army, simulate } from '../src/core/battle';

const formation = () =>
  army([
    { unitId: 'rocket_t7', count: 1275 },
    { unitId: 'tank_t7', count: 1275 },
    { unitId: 'tank_destroyer_t7', count: 1275 },
    { unitId: 'spg_t7', count: 1275 },
  ]);

describe('mirror match snapshots', () => {
  it.each(['same army', 'shared stacks'])('isolates opposing sides with %s', (mode) => {
    const a = formation();
    const b = mode === 'same army' ? a : [a[0], a[1], { ...a[2], attack: 500 }, a[3]];
    const left = structuredClone(a);
    const right = structuredClone(b);
    for (const initiative of [90, 110]) {
      const tactics = [
        { initiative, extraFire: 450 },
        { initiative: 100, extraFire: 415 },
      ] as const;
      const expected = simulate(left, right, 420042, 'stage', [...tactics]);
      const actual = simulate(a, b, 420042, 'stage', [...tactics]);
      expect(actual.initial[0][0]).not.toBe(actual.initial[1][0]);
      expect(actual.final[0][0]).not.toBe(actual.final[1][0]);
      expect(actual).toStrictEqual(expected);
      expect(a).toStrictEqual(left);
      expect(b).toStrictEqual(right);
    }
  });
});
