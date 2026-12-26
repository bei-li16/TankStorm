// Run from the repository root. Optional arguments: run label, source root.
// The audit only reads rules and creates isolated in-memory game states.
import { build } from 'esbuild';
import { createHash } from 'node:crypto';
import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import assert from 'node:assert/strict';

const label = process.argv[2] || 'current';
if (!/^[\w-]+$/.test(label)) throw Error('Invalid run label');
const source = resolve(process.argv[3] || '.');
const { outputFiles } = await build({
  stdin: {
    contents: [
      'engine',
      'content',
      'arsenal',
      'research',
      'vip',
      'world',
      'battle',
      'power',
      'attributes',
      'commander',
      'types',
      'industry',
    ]
      .map((k) => 'export * as ' + k + " from './src/core/" + k + "';")
      .join('\n'),
    resolveDir: source,
  },
  bundle: true,
  write: false,
  platform: 'node',
  format: 'esm',
  target: 'node24',
});
const {
  engine: {
    newGame,
    rate,
    capacity,
    protectedAmount,
    advance,
    execute,
    facilityUpgradeQuote,
    assertState,
  },
  content: {
    unitList,
    buildingNames,
    stageNames,
    stageFormation,
    stageReward,
    stageGrowth,
    upgradeCost,
    researchCost,
    vehicleUnlockLevels,
  },
  arsenal: { productionQuote, dungeons, dungeonArmy, dungeonGrowth },
  research: { researchTree, materialCost },
  vip: { effectiveTime, researchDuration, buildingDuration, marchQuote },
  power: { armyPower, powerOverview },
  attributes: { attributeSheet },
  commander: { leadershipCapacity, prestigeRequired },
  battle: { army, simulate, commanderStats, rng32 },
  world: { guardArmy, scoutCost },
  types: { resources },
  industry: { INDUSTRY_UNLOCK },
} = await import(
  'data:text/javascript;base64,' + Buffer.from(outputFiles[0].contents).toString('base64')
);

const H = 3600000,
  start = 1791158400000,
  seed = 410041;
const initial = newGame('balance', '经济与战斗核验', start, seed);
const round = (v) => +v.toFixed(4);
const results = { income: [], expenses: [], worlds: [], stages: [], comparisons: [], duels: [] };
const hash = (v) => createHash('sha256').update(JSON.stringify(v)).digest('hex');
const ledger = createHash('sha256');
function player(l, high) {
  const s = structuredClone(initial);
  for (const b of Object.keys(s.buildings)) s.buildings[b] = l;
  if (l < 6) s.buildings.titanium = 1;
  if (l >= INDUSTRY_UNLOCK) s.industry = { version: 1, factory2: l, refit: l };
  if (high) {
    s.vip = { version: 1, paidGold: 1000000, lastDaily: -1 };
    for (const t of researchTree) if (l >= t.lab) s.tech[t.id] = l;
  }
  s.commander.leadership = l;
  s.commander.prestige = prestigeRequired(l);
  return s;
}
const tierAt = (l) => Object.values(vehicleUnlockLevels).filter((n) => n <= l).length;
function economy(l, high) {
  const s = player(l, high);
  const cap = capacity(s),
    rates = resources.map((r) => rate(s, r));
  const tier = tierAt(l);
  const protection = protectedAmount(s);
  assert(protection < cap);
  results.income.push({ l, high, tier, cap, protection, rates });
  function quote(name, cost, ms, count = 1) {
    const amounts = resources.map((r) => (cost[r] ?? 0) * count);
    const hours = amounts.map((n, i) => (n ? round(n / rates[i]) : 0));
    assert(hours.every(Number.isFinite), name + ' unpaid at L' + l);
    const pct = amounts.map((n) => round((100 * n) / cap));
    assert(Math.max(...pct) <= 100, name + ' warehouse limit at L' + l);
    results.expenses.push({
      l,
      high,
      name,
      count,
      amounts,
      hours,
      pct,
      limit: resources[hours.indexOf(Math.max(...hours))],
      time: round(effectiveTime(s, ms * count) / H),
    });
  }
  // Buildings to the indicated target level. Preserve the budget at the reference base.
  if (l > 1) {
    for (const b of Object.keys(buildingNames)) {
      if (b === 'titanium' && l < 6) continue;
      const state = { ...s, buildings: { ...s.buildings, [b]: l - 1 } };
      quote('build:' + b, materialCost(state, upgradeCost(b, l - 1)), buildingDuration(state, b));
    }
    if (l >= INDUSTRY_UNLOCK)
      for (const id of ['refit', 'factory2']) {
        const q = facilityUpgradeQuote({ ...s, industry: { ...s.industry, [id]: l - 1 } }, id);
        quote('build:' + id, q.unitCost, q.duration);
      }
  }
  for (const t of researchTree) {
    if (l < t.lab) continue;
    const st = { ...s, tech: { ...s.tech, [t.id]: l - 1 } };
    quote('tech:' + t.id, researchCost(l - 1), researchDuration(st, t.id));
  }
  for (const u of unitList) {
    const id = u.unitId;
    for (const mode of ['produce', 'refit', 'repair']) {
      const q = productionQuote(s, id, mode);
      if (mode !== 'repair')
        assert.equal(
          !q.block,
          u.tier <= tier && (mode === 'produce' || (l >= INDUSTRY_UNLOCK && u.tier > 1)),
        );
      if (q.block || u.tier > tier) continue;
      quote(mode + ':' + id, q.unitCost, q.duration, 100);
    }
    if (l >= INDUSTRY_UNLOCK && u.unlock.factoryLevel < l) {
      const q = productionQuote(s, id);
      const other = productionQuote(
        { ...s, industry: { ...s.industry, factory2: l - 1 } },
        id,
        'produce',
        'factory2',
      );
      assert.equal(other.block, '');
      assert(other.duration > q.duration, id + ' identical at ' + l);
      assert.deepEqual(other.unitCost, q.unitCost);
    }
  }
  const p = powerOverview(s, s.formation);
  const a = attributeSheet(s, s.formation, p);
  for (const sheet of [...Object.values(a.byUnit), a.ceiling, a.formation]) {
    const total = sheet.base + (sheet.capacity || 0) + sheet.rows.reduce((n, r) => n + r.delta, 0);
    assert.equal(total, sheet.power);
  }
  ledger.update(
    JSON.stringify([
      p,
      a.formation.power,
      a.ceiling.power,
      Object.values(a.byUnit).map((u) => u.rows.map((r) => [r.value, r.delta])),
    ]),
  );
}
for (let l = 1; l <= 120; l++) for (const high of [false, true]) economy(l, high);
results.powerDigest = ledger.digest('hex');

const classes = ['tank', 'tank_destroyer', 'tank', 'spg', 'rocket', 'spg'];
const squad = (tier, count, ids = classes) =>
  ids.map((id) => ({ unitId: id + '_t' + tier, count }));
function expedition(site, fill) {
  const l = site.level,
    s = player(l, false);
  for (const t of researchTree) if (l >= t.lab) s.tech[t.id] = Math.floor(l / 2);
  s.formation = squad(tierAt(l), leadershipCapacity(l));
  for (const t of s.formation) {
    s.available[t.unitId] += t.count;
    s.createdUnits[t.unitId] += t.count;
  }
  for (const r of resources) s.wallet[r] = Math.floor(capacity(s) * fill);
  const mine = site.kind === 'mine',
    q = marchQuote(s, site, s.formation);
  const cmd = { type: 'march', targetId: site.id, mission: mine ? 'gather' : 'raid' };
  const sent = execute(s, cmd, start, 'trip').state;
  let end = sent;
  while (end.marches.length) end = advance(end, end.marches[0].dueAt);
  const once = advance(sent, end.now);
  assert.deepEqual({ ...end, revision: once.revision }, once);
  assertState(end);
  const receipt = end.expeditionLog[0];
  const amount = (k) => resources.reduce((n, r) => n + receipt[k][r], 0);
  const cargo = amount('cargo'),
    stored = amount('stored'),
    discarded = amount('discarded');
  assert.equal(stored + discarded, cargo);
  assert.equal(end.counters.cargo ?? 0, stored);
  const stats = commanderStats({ march: Math.floor(l / 2), ballistics: Math.floor(l / 2) });
  const home = (rate(s, site.resource) * (end.now - start)) / H;
  const losses = receipt.casualties;
  const repairs = losses.reduce(
    (n, row) => n + row.repairable * productionQuote(s, row.unitId, 'repair').unitCost.crystal,
    0,
  );
  const replacement = resources.map((r) =>
    losses.reduce(
      (n, row) => n + row.destroyed * (productionQuote(s, row.unitId).unitCost[r] ?? 0),
      0,
    ),
  );
  results.worlds.push({
    site: site.id,
    l,
    mine,
    resource: site.resource,
    fill,
    guard: armyPower(guardArmy(site), stats),
    reserve: site.reserve,
    load: q.load,
    planned: q.amount,
    scoutingCrystal: scoutCost(site),
    travel: q.outboundMs + q.returnMs,
    total: end.now - start,
    lost: losses.reduce((n, r) => n + r.lost, 0),
    repairs,
    replacement,
    stored,
    cargo,
    discarded,
    success: receipt.success,
    free: capacity(s) - s.wallet[site.resource],
    ratio: home ? round(stored / home) : null,
  });
}
for (const site of initial.world) for (const fill of [0, 0.95]) expedition(site, fill);

const next = rng32(seed),
  seeds = Array.from({ length: 32 }, () => next());
const tactic = (l) => commanderStats({ march: l, ballistics: l });
function simulateSeries(a, b, ca, cb) {
  const summary = { runs: seeds.length, wins: 0, rounds: 0, lost: 0, sent: 0 };
  for (const value of seeds) {
    const r = simulate(a, b, value, 'training', [ca, cb]);
    summary.wins += Number(!r.winner);
    summary.rounds += r.rounds;
    for (const c of r.casualties) {
      summary.lost += c.lost;
      summary.sent += c.sent;
    }
  }
  return summary;
}
for (const core of [false, true]) {
  let prev;
  for (let i = 0; i < (core ? dungeons : stageNames).length; i++) {
    const d = core ? dungeons[i] : null;
    const enemy = core ? dungeonArmy(d) : army(stageFormation(i));
    const enemyStats = tactic(d?.guardTech ?? 0);
    const power = armyPower(enemy, enemyStats);
    if (prev) assert(power >= prev.power, 'Reversed campaign power at ' + i);
    const growth = (first) => (core ? dungeonGrowth(d, first) : stageGrowth(i, first));
    const reward = (first) =>
      core ? d.drops.map((v) => (first ? v.first : [v.min, v.max])) : stageReward(i, first);
    const first = growth(true),
      repeat = growth(false);
    assert.equal(repeat.xp, first.xp);
    assert.equal(repeat.books + repeat.skillPoints, 0);
    assert.equal(
      repeat.prestige,
      core ? Math.floor(first.prestige / 2) : Math.floor(first.prestige / 10) * 5,
    );
    if (!core) assert.equal(reward(false).gold, 0);
    const key = Math.floor(i / 16) + 1 + '-' + String((i % 16) + 1).padStart(2, '0');
    const ratio = prev ? power / prev.power : 1;
    const st = {
      core,
      key,
      power,
      ratio: round(ratio),
      first,
      repeat,
      loot: reward(true),
      again: reward(false),
    };
    results.stages.push(st);
    if (prev && (i % 16 === 0 || ratio >= 1.2 || ratio < 1)) {
      // Both stages in a pair face the same reference squad and same seed set.
      const tech = Math.min(120, prev.level);
      const armyTech = {
        attack: tech,
        hp: tech,
        march: tech,
        armorPlating: tech,
        ballistics: tech,
      };
      const tier = unitList.find((u) => u.unitId === prev.enemy[0].unitId).tier;
      const n = prev.enemy[0].count;
      const a = army(squad(tier, n), armyTech);
      // Also test a developed force at each core border. Holding commander
      // initiative below the guard's at every border masks growth effects.
      let prepared;
      if (core && i % 16 === 0) {
        const commander = {
          attackSkill: 120,
          initiativeSkill: 120,
          extraFireSkill: 120,
          prestige: prestigeRequired(192),
        };
        const tech = player(120, true).tech;
        const veterans = army(
          squad(7, leadershipCapacity(192)),
          tech,
          commander.attackSkill,
          commander,
        );
        const stats = commanderStats(tech, commander);
        prepared = simulateSeries(veterans, enemy, stats, enemyStats);
      }
      results.comparisons.push({
        core,
        key,
        tier,
        n,
        tech,
        prepared,
        before: simulateSeries(a, prev.enemy, tactic(tech), prev.stats),
        after: simulateSeries(a, enemy, tactic(tech), enemyStats),
      });
    }
    prev = { power, enemy, stats: enemyStats, level: d?.guardTech ?? 0 };
  }
}
for (const a of new Set(classes))
  for (const b of new Set(classes)) {
    const team = (c) => army(squad(7, 100, Array(6).fill(c)));
    results.duels.push({ a, b, ...simulateSeries(team(a), team(b), tactic(0), tactic(0)) });
  }
const checks = Object.fromEntries(
  Object.entries(results).map(([name, data]) => [name, [data.length, hash(data)]]),
);
const dir = resolve('artifacts', 'balance');
mkdirSync(dir, { recursive: true });
writeFileSync(resolve(dir, label + '.json'), JSON.stringify(results));
console.log(JSON.stringify(checks, null, 2));
