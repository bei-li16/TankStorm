// In-memory, deterministic economic stress tests. No bridge, player save or wall clock.
import assert from 'node:assert/strict';
import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { fileURLToPath } from 'node:url';
import { loadRules, profileTech, profiles, sampleSeeds } from './combat-rules.mjs';

const START = 1791158400000;
const HOUR = 3600000;
const MIX = ['tank', 'tank_destroyer', 'tank', 'spg', 'rocket', 'spg'];
const sum = (rows, pick) => rows.reduce((n, row) => n + pick(row), 0);
const byKey = (keys, pick) => Object.fromEntries(keys.map((k) => [k, pick(k)]));
const tierAt = (rules, level) =>
  Object.values(rules.content.vehicleUnlockLevels).filter((minimum) => minimum <= level).length;
const squad = (tier, count) => MIX.map((id) => ({ unitId: id + '_t' + tier, count }));

function player(rules, profile, seed) {
  const { engine, commander, industry } = rules;
  const s = engine.newGame('audit42', '经济样本', START, seed);
  const { level, leadership, skill } = profile;
  for (const id of Object.keys(s.buildings)) s.buildings[id] = level;
  if (level >= industry.INDUSTRY_UNLOCK)
    Object.assign(s.industry, { factory2: level, refit: level });
  s.tech = profileTech(rules, profile);
  Object.assign(s.commander, {
    leadership,
    prestige: commander.prestigeRequired(leadership),
    attackSkill: skill,
    initiativeSkill: skill,
    extraFireSkill: skill,
  });
  s.formation = squad(tierAt(rules, level), commander.leadershipCapacity(leadership));
  for (const { unitId, count } of s.formation) {
    s.createdUnits[unitId] += count;
    s.available[unitId] += count;
  }
  engine.assertState(s);
  return s;
}

// Sweep all tiers at their actual unlock level. Both conditions have a warehouse
// and resource buildings of the quoted level. Core and donor requirements are separate.
function sweep(rules, seed) {
  const {
    engine,
    content,
    arsenal,
    growth,
    types: { resources },
  } = rules;
  const rows = [];
  for (let level = 1; level <= growth.MAX_LEVEL; level++) {
    const s = engine.newGame('curve', '产能曲线', START, seed);
    for (const id of Object.keys(s.buildings)) s.buildings[id] = level;
    if (!engine.rate(s, 'titanium')) s.buildings.titanium = 1;
    if (level >= rules.industry.INDUSTRY_UNLOCK)
      Object.assign(s.industry, { factory2: level, refit: level });
    for (const tech of [0, level]) {
      s.tech = profileTech(rules, { level, tech });
      const cap = engine.capacity(s);
      const rates = byKey(resources, (r) => engine.rate(s, r));
      const products = [];
      for (const unit of content.unitList) {
        if (unit.tier !== tierAt(rules, level)) continue;
        const quote = arsenal.productionQuote(s, unit.unitId);
        assert.equal(quote.block, '');
        const hours = byKey(resources, (r) => {
          const bill = (quote.unitCost[r] ?? 0) * growth.MAX_PRODUCTION_BATCH;
          if (bill) assert.ok(rates[r] > 0);
          return bill ? bill / rates[r] : 0;
        });
        const bottleneck = resources.reduce((a, b) => (hours[a] >= hours[b] ? a : b));
        products.push({
          unitId: unit.unitId,
          bottleneck,
          hours: hours[bottleneck],
          loadFraction:
            (Math.max(...Object.values(quote.unitCost)) * growth.MAX_PRODUCTION_BATCH) / cap,
          workHours: (quote.duration * growth.MAX_PRODUCTION_BATCH) / HOUR,
        });
      }
      assert.equal(products.length, Object.keys(content.classNames).length);
      const research = content.researchCost(level - 1);
      rows.push({
        level,
        tech,
        cap,
        protected: engine.protectedAmount(s),
        rates,
        products,
        researchHours: byKey(resources, (r) => (research[r] ? research[r] / rates[r] : 0)),
      });
    }
  }
  return rows;
}

function budget(rules, s) {
  const {
    engine,
    content,
    growth,
    vip,
    arsenal,
    research,
    types: { resources },
  } = rules;
  const capacity = engine.capacity(s);
  const rates = byKey(resources, (r) => engine.rate(s, r));
  const batch = growth.MAX_PRODUCTION_BATCH;
  const expenses = [];
  function quote(state, command, id, cost, duration, count = 1) {
    const bill = byKey(resources, (r) => (cost[r] ?? 0) * count);
    const hours = byKey(resources, (r) => bill[r] / rates[r]);
    assert.ok(Object.values(hours).every(Number.isFinite));
    const bottleneck = resources.reduce((a, b) => (hours[a] >= hours[b] ? a : b));
    // Give each transaction exactly its quoted budget. For workshops, also
    // verify that donor vehicles and cores are reserved on submission.
    const prepared = structuredClone(state);
    Object.assign(prepared.wallet, bill);
    const extras = {};
    if (command.unitId) {
      const q = arsenal.productionQuote(state, command.unitId, command.type);
      extras.donor = q.sourceUnitId || null;
      extras.cores = q.coreCost ? { [q.coreCost.id]: q.coreCost.count * count } : {};
      Object.assign(prepared.arsenal.cores, extras.cores);
      if (extras.donor) {
        prepared.available[extras.donor] += count;
        prepared.createdUnits[extras.donor] += count;
      }
      if (command.type === 'repair') {
        prepared.damaged[command.unitId] += count;
        prepared.createdUnits[command.unitId] += count;
      }
    }
    const queued = engine.execute(prepared, command, prepared.now, 'quote').state;
    const [job] = vip.allJobs(queued);
    assert.equal(job.duration, duration);
    assert.equal(job.total, count);
    for (const r of resources) assert.equal(queued.wallet[r], 0);
    if (extras.donor) assert.equal(queued.available[extras.donor], state.available[extras.donor]);
    for (const core in extras.cores) assert.equal(queued.arsenal.cores[core], 0);
    if (command.type === 'repair') assert.equal(queued.damaged[command.unitId], 0);
    expenses.push({
      id,
      count,
      bill,
      hours,
      bottleneck,
      supplyHours: hours[bottleneck],
      workHours: vip.effectiveTime(s, duration * count) / HOUR,
      capacityFraction: Math.max(...Object.values(bill)) / capacity,
      ...extras,
    });
  }
  // Marginal cost *to reach* the profile level. Evaluate building/tech in
  // isolation at the previous level, normalize supply to the completed base.
  for (const id of Object.keys(content.buildingNames)) {
    const state = { ...s, buildings: { ...s.buildings, [id]: s.buildings[id] - 1 } };
    quote(
      state,
      { type: 'upgrade', building: id },
      'building:' + id,
      research.materialCost(state, content.upgradeCost(id, state.buildings[id])),
      vip.buildingDuration(state, id),
    );
  }
  for (const id of ['factory2', 'refit']) {
    if (!s.industry[id]) continue;
    const state = { ...s, industry: { ...s.industry, [id]: s.industry[id] - 1 } };
    const q = engine.facilityUpgradeQuote(state, id);
    assert.equal(q.block, '');
    quote(
      state,
      { type: 'facilityUpgrade', facility: id },
      'building:' + id,
      q.unitCost,
      q.duration,
    );
  }
  for (const [id, level] of Object.entries(s.tech)) {
    if (!level) continue;
    const state = { ...s, tech: { ...s.tech, [id]: level - 1 } };
    assert.equal(research.researchRequirements(state, id).block, '');
    quote(
      state,
      { type: 'research', tech: id },
      'research:' + id,
      content.researchCost(level - 1),
      vip.researchDuration(state, id),
    );
  }
  for (const unit of content.unitList) {
    if (unit.tier !== tierAt(rules, s.buildings.hq)) continue;
    for (const mode of ['produce', 'refit', 'repair']) {
      const q = arsenal.productionQuote(s, unit.unitId, mode);
      if (q.block) {
        assert.equal(mode, 'refit');
        continue;
      }
      quote(
        s,
        { type: mode, unitId: unit.unitId, count: batch },
        mode + ':' + unit.unitId,
        q.unitCost,
        q.duration,
        batch,
      );
    }
  }
  const production = s.formation.map(({ unitId, count }) => ({
    count,
    q: arsenal.productionQuote(s, unitId),
  }));
  const lines =
    vip.queueStatus(s, 'production', 'factory').slots +
    (s.industry.factory2 ? vip.queueStatus(s, 'production', 'factory2').slots : 0);
  assert.ok(lines > 0);
  const fullArmy = {
    count: sum(production, (r) => r.count),
    lines,
    minDays: sum(production, (r) => r.count * r.q.duration) / HOUR / 24 / lines,
    coreCount: sum(production, (r) => r.count * (r.q.coreCost?.count ?? 0)),
    cost: byKey(resources, (k) => sum(production, (r) => r.count * (r.q.unitCost[k] ?? 0))),
  };
  return { rates, capacity, protected: engine.protectedAmount(s), expenses, fullArmy };
}

// Find the largest equal slot count whose no-loss cargo fits BOTH the mine and
// the warehouse after outbound, gathering and return. No advance knowledge of RNG.
function fitted(rules, s, site) {
  const r = site.resource;
  let lo = 0,
    hi = s.formation[0].count;
  while (lo < hi) {
    const mid = Math.ceil((lo + hi) / 2);
    const q = rules.vip.marchQuote(
      s,
      site,
      s.formation.map((slot) => ({ ...slot, count: mid })),
    );
    const generated = Math.floor((rules.engine.rate(s, r) * q.totalMs) / HOUR);
    if (q.load <= site.reserve && q.load + s.wallet[r] + generated <= rules.engine.capacity(s))
      lo = mid;
    else hi = mid - 1;
  }
  // Keep one stack per slot for stress cases where even that can overflow.
  return Math.max(1, lo);
}

function expedition(rules, base, site, fill, strategy) {
  const {
    engine,
    arsenal,
    vip,
    types: { resources },
  } = rules;
  const resource = site.resource;
  const cap = engine.capacity(base);
  const s = {
    ...base,
    wallet: { ...base.wallet, ...byKey(resources, () => Math.floor(cap * fill)) },
  };
  const count = strategy === 'fit' ? fitted(rules, s, site) : s.formation[0].count;
  const formation = s.formation.map((slot) => ({ ...slot, count }));
  const returnAtCapacity = strategy === 'recall';
  const q = vip.marchQuote(s, site, formation, returnAtCapacity);
  const command = {
    type: 'march',
    targetId: site.id,
    mission: 'gather',
    formation,
    returnAtCapacity,
  };
  let end = engine.execute(s, command, s.now, 'gather').state;
  let steps = 0;
  while (end.marches.length) {
    assert.ok(++steps <= 3);
    const m = end.marches[0];
    end = engine.advance(end, m.dueAt);
  }
  engine.assertState(end);
  const receipt = end.expeditionLog[0];
  const { casualties, success } = receipt;
  const stored = receipt.stored[resource],
    discarded = receipt.discarded[resource];
  assert.equal(stored + discarded, receipt.cargo[resource]);
  if (strategy === 'recall') assert.equal(discarded, 0);
  const duration = end.now - s.now,
    own = (engine.rate(s, resource) * duration) / HOUR;
  assert.equal(end.wallet[resource], Math.min(cap, s.wallet[resource] + Math.floor(own) + stored));
  const combatCost = byKey(resources, (r) =>
    sum(
      casualties,
      (c) =>
        c.destroyed * (arsenal.productionQuote(s, c.unitId).unitCost[r] ?? 0) +
        c.repairable * (arsenal.productionQuote(s, c.unitId, 'repair').unitCost[r] ?? 0),
    ),
  );
  const net = byKey(resources, (r) => (r === resource ? stored : 0) - combatCost[r]);
  const lost = sum(casualties, (c) => c.lost);
  assert.equal(lost + receipt.survivors, count * formation.length);
  return {
    seed: s.worldSeed,
    resource,
    site: site.id,
    level: site.level,
    reserve: site.reserve,
    fill,
    strategy,
    returnAtCapacity,
    sent: count * formation.length,
    load: q.load,
    planned: q.amount,
    duration,
    travelEach: q.outboundMs,
    own,
    success,
    stored,
    discarded,
    lost,
    destroyed: sum(casualties, (c) => c.destroyed),
    combatCost,
    net,
    cores: sum(
      casualties,
      (c) => c.destroyed * (arsenal.productionQuote(s, c.unitId).coreCost?.count ?? 0),
    ),
    repairMs: sum(
      casualties,
      (c) => c.repairable * arsenal.productionQuote(s, c.unitId, 'repair').duration,
    ),
    replacementMs: sum(
      casualties,
      (c) => c.destroyed * arsenal.productionQuote(s, c.unitId).duration,
    ),
  };
}

function world(rules, profile, seeds) {
  return seeds.flatMap((seed) => {
    const s = player(rules, profile, seed);
    return rules.types.resources.flatMap((resource) => {
      const site = s.world
        .filter((v) => v.kind === 'mine' && v.resource === resource)
        .sort(
          (a, b) =>
            Math.abs(a.level - profile.level) - Math.abs(b.level - profile.level) ||
            a.level - b.level,
        )[0];
      const trips = [
        expedition(rules, s, site, 0, 'full'),
        expedition(rules, s, site, 0.95, 'full'),
        expedition(rules, s, site, 0.95, 'fit'),
        expedition(rules, s, site, 0.95, 'recall'),
      ];
      assert.equal(trips[1].lost, trips[3].lost);
      assert.ok(trips[1].duration >= trips[3].duration);
      return trips;
    });
  });
}

function daily(rules, s) {
  const next = rules.engine.execute(s, { type: 'daily' }, s.now, 'daily').state;
  return {
    gold: next.wallet.gold - s.wallet.gold,
    ...byKey(['prestige', 'books', 'skillPoints'], (k) => next.commander[k] - s.commander[k]),
  };
}

function growth(rules, seed, samples) {
  const { content, arsenal, engine, commander, battle } = rules;
  const s = engine.newGame('income', '成长核算', START, seed);
  const first = {
    initial: {
      gold: s.wallet.gold,
      books: s.commander.books,
      prestige: s.commander.prestige,
      skillPoints: s.commander.skillPoints,
    },
    quests: {
      gold: sum(content.quests, (q) => q.reward.gold ?? 0),
      books: sum(content.quests, (q) => q.books ?? 0),
    },
  };
  const sources = {
    main: content.stageNames.map((_, i) =>
      [true, false].map((firstClear) => ({
        ...content.stageGrowth(i, firstClear),
        gold: content.stageReward(i, firstClear).gold ?? 0,
      })),
    ),
    core: arsenal.dungeons.map((d) =>
      [true, false].map((firstClear) => arsenal.dungeonGrowth(d, firstClear)),
    ),
  };
  const currencies = ['books', 'gold', 'skillPoints', 'prestige'];
  const repeat = {};
  for (const [id, stages] of Object.entries(sources)) {
    first[id] = byKey(currencies, (k) => sum(stages, (pair) => pair[0][k] ?? 0));
    repeat[id] = byKey(currencies, (k) => sum(stages, (pair) => pair[1][k] ?? 0));
  }
  const stock = byKey(currencies, (k) => sum(Object.values(first), (row) => row[k] ?? 0));
  const repeatMax = Math.max(
    ...Object.values(sources)
      .flat()
      .map((pair) => pair[1].prestige),
  );
  const dailyEarly = daily(rules, s);
  s.buildings.hq = content.MAX_LEVEL;
  const dailyLate = daily(rules, s);
  const price = commander.BOOK_PRICE;
  const costTo = [0, 0],
    reach = [];
  const targets = [
    ...new Set([
      ...profiles.map((p) => p.leadership),
      commander.earnedPrestigeLevel(stock.prestige),
    ]),
  ].sort((a, b) => a - b);
  for (let l = 2; l <= targets.at(-1); l++)
    costTo.push(costTo.at(-1) + 10000 / commander.leadershipChance(l));
  const budget = stock.books + Math.floor(stock.gold / price);
  // Under the independent-roll model the waiting time is geometric. Inverse-CDF
  // sampling gives one synthetic trajectory per seed without millions of engine calls.
  const paths = sampleSeeds(seed, samples).map((sampleSeed) => {
    const random = battle.rng32(sampleSeed);
    let attempts = 0,
      level = 1;
    const at = {};
    for (let l = 2; l <= targets.at(-1); l++) {
      const p = commander.leadershipChance(l) / 10000;
      attempts += p === 1 ? 1 : 1 + Math.floor(Math.log1p(-random() / 2 ** 32) / Math.log1p(-p));
      if (attempts <= budget && commander.prestigeRequired(l) <= stock.prestige) level = l;
      if (targets.includes(l)) at[l] = attempts;
    }
    return { sampleSeed, level, at };
  });
  const pct = (fn, f) => paths.map(fn).sort((a, b) => a - b)[Math.ceil(samples * f) - 1];
  for (const target of targets) {
    const needed = commander.prestigeRequired(target);
    const expected = costTo[target];
    const supplyDays = (daily) =>
      Math.max(
        0,
        Math.ceil(
          (Math.ceil(expected) * price - stock.gold - stock.books * price) /
            (daily.books * price + daily.gold),
        ),
      );
    reach.push({
      target,
      needed,
      expected,
      earlyDays: supplyDays(dailyEarly),
      days: supplyDays(dailyLate),
      prestigeRepeats: Math.max(0, Math.ceil((needed - stock.prestige) / repeatMax)),
      p50: pct((p) => p.at[target], 0.5),
      p90: pct((p) => p.at[target], 0.9),
    });
  }
  const skills = profiles.map((p) => ({
    name: p.name,
    total: p.skill * 3,
    days: Math.max(0, Math.ceil((p.skill * 3 - stock.skillPoints) / dailyLate.skillPoints)),
  }));
  return {
    first,
    repeat,
    stock,
    dailyEarly,
    dailyLate,
    price,
    budget,
    repeatMax,
    prestigeLevel: commander.earnedPrestigeLevel(stock.prestige),
    paths,
    p10: pct((p) => p.level, 0.1),
    p50: pct((p) => p.level, 0.5),
    p90: pct((p) => p.level, 0.9),
    reach,
    skills,
  };
}

export async function runEconomyAudit({
  outDir,
  seed = 420042,
  samples = 128,
  maps = 4,
  rules,
} = {}) {
  rules ??= await loadRules();
  const seeds = sampleSeeds(seed, maps);
  const data = {
    seed,
    samples,
    seeds,
    start: START,
    resources: rules.types.resources,
    names: rules.content.resourceNames,
    batch: rules.growth.MAX_PRODUCTION_BATCH,
    mix: MIX,
    sweep: sweep(rules, seed),
    growth: growth(rules, seed, samples),
    groups: profiles.map((profile) => {
      const s = player(rules, profile, seed);
      return {
        profile,
        tier: tierAt(rules, profile.level),
        tech: s.tech,
        budget: budget(rules, s),
        trips: world(rules, profile, seeds),
      };
    }),
  };
  const markdown = describe(data);
  if (outDir) {
    mkdirSync(outDir, { recursive: true });
    writeFileSync(resolve(outDir, 'economy.json'), JSON.stringify(data, null, 2) + '\n');
    writeFileSync(resolve(outDir, 'economy.md'), markdown);
  }
  return { data, markdown };
}

const fmt = (n, maximumFractionDigits = 0) => n.toLocaleString('en-US', { maximumFractionDigits });
const pct = (n, d = 1) => (d ? fmt((n * 100) / d, 2) + '%' : '—');
const bar = (n, d) => '█'.repeat(Math.round((n * 20) / d)).padEnd(20, '·');
if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const { values } = parseArgs({
    options: {
      'out-dir': { type: 'string', default: 'tmp/audit42' },
      seed: { type: 'string', default: '420042' },
      samples: { type: 'string', default: '128' },
      maps: { type: 'string', default: '4' },
    },
  });
  const { data } = await runEconomyAudit({
    outDir: values['out-dir'],
    seed: Number(values.seed),
    samples: Number(values.samples),
    maps: Number(values.maps),
  });
  console.log(
    'Economy audit:',
    data.sweep.length,
    'base snapshots,',
    sum(data.groups, (g) => g.trips.length),
    'trips, seed',
    data.seed,
    'output in',
    values['out-dir'],
  );
}

function describe({ seed, samples, seeds, resources, names, batch, sweep, groups, growth: g }) {
  const products = sweep.flatMap((s) => s.products);
  const largest = Math.max(...products.map((p) => p.loadFraction));
  const resourceHead = resources.map((r) => names[r]).join('|');
  const rows = [
    '# 经济、远征与统率供给',
    '',
    `世界使用 ${seeds.length} 张地图，起始种子 ${seed}。所有实验采用 VIP 0、同级建筑、满足前置条件的科技与当前工厂最高阶车型。全部数据来自独立内存状态。超高统率仅检验边界，获取条件单独核算。`,
    '',
    '## 本地产能与仓储',
    '',
    '下表每种材料显示每小时产量。仓容及保护额度按每种资源分别计算。',
    '',
    '|档位|建筑 / 科技|' + resourceHead + '|仓容|保护额度|',
    '|---|---|---|---|---|---|---|---|---|',
  ];
  for (const { profile: p, budget: b } of groups)
    rows.push(
      `|${p.name}|${p.level} / ${p.tech}|${resources.map((r) => fmt(b.rates[r])).join('|')}|${fmt(b.capacity)}|${fmt(b.protected)}|`,
    );
  rows.push(
    '',
    '### 档位末级升级与车间工单',
    '',
    `四档共在隔离状态中提交 ${sum(groups, (g) => g.budget.expenses.length)} 笔订单，逐项核对资源扣款、车间原车与核心、工单数量与时长。每次只调整待测建筑或科技至前一级，其他加成保持档位值。结果反映单项边际成本。`,
    '',
    '每格为补齐该项开销所需的自产小时。所有资源同时生产，最慢一项决定备料时间。建筑和科研取升到表中等级的最后一级，产量与仓容按该档完成后计算。车间取最高阶坦克，每批 ' +
      batch +
      ' 辆。改装另扣低一阶车辆，维修需同车型待修车，六七阶制造与改装需要对应核心。完整车型及科技费用见 JSON。',
    '',
    '|档位|工单|' + resourceHead + '|工时|单种最高占仓|',
    '|---|---|---|---|---|---|---|---|---|',
  );
  const shown = new Set();
  for (const { profile: p, tier, budget: b } of groups) {
    const key = p.level + '/' + p.tech;
    if (shown.has(key)) continue;
    shown.add(key);
    const picked = {
      'building:hq': '指挥中心',
      'research:attack': '火控校准',
      ['produce:tank_t' + tier]: '制造',
      ['refit:tank_t' + tier]: '改装',
      ['repair:tank_t' + tier]: '维修',
    };
    for (const q of b.expenses.filter((q) => picked[q.id]))
      rows.push(
        `|${p.name}|${picked[q.id]}|${resources.map((r) => (q.hours[r] ? fmt(q.hours[r], 3) : '—')).join('|')}|${fmt(q.workHours, 3)}|${pct(q.capacityFraction)}|`,
      );
  }
  rows.push(
    '',
    `1 至 ${sweep.at(-1).level} 级分别测无科技和同级可及科技，共 ${products.length} 笔四系最高阶制造报价。单批 ${batch} 辆的最高单项仓容占比为 ${pct(largest)}，超仓 ${products.filter((q) => q.loadFraction > 1).length} 笔。相同等级与科技的两档共用一组工单数据。`,
    '',
    '### 采矿科技与科研开销',
    '',
    '各等级的科研报价取升到该级时的单项消耗，条形长度按同表最长备料时间归一。',
    '',
    '|等级|最长备料 / 无科技|最长备料 / 有科技|有科技备料时间|',
    '|---|---|---|---|',
  );
  const hours = (row) => Math.max(...Object.values(row.researchHours));
  const limits = [...new Set([1, 5, 6, 14, 24, 36, 48, 60, 80, 100, sweep.at(-1).level])]
    .map((l) => sweep.filter((row) => row.level === l))
    .filter((pair) => pair.length);
  const peak = Math.max(...limits.map((pair) => hours(pair[1])));
  for (const [base, boost] of limits) {
    const label = (row) =>
      names[resources.find((r) => row.researchHours[r] === hours(row))] +
      ' ' +
      fmt(hours(row), 2) +
      ' 小时';
    rows.push(`|${base.level}|${label(base)}|${label(boost)}|${bar(hours(boost), peak)}|`);
  }
  rows.push(
    '',
    '### 重建六格满编',
    '',
    '六格按坦克、歼击车、坦克、自行火炮、火箭车、自行火炮计算。假设材料、核心和排单充足，两厂均分工作量，表中为从零制造所需的游戏内时间下界，未用金币加速。',
    '',
    '|档位|统率|总车数|可用工厂|消耗核心|最低天数|',
    '|---|---|---|---|---|---|',
  );
  for (const {
    profile: p,
    budget: { fullArmy: a },
  } of groups)
    rows.push(
      `|${p.name}|${p.leadership}|${fmt(a.count)}|${a.lines}|${fmt(a.coreCount)}|${fmt(a.minDays, 2)}|`,
    );
  rows.push(
    '',
    '## 世界资源与损失',
    '',
    '每张地图各选一座等级最接近基地的铁、油、铅、钛、水晶矿，同距时选低一级。各次都从守军完整、矿储充足的独立快照出发。对同一矿点使用相同战斗种子。五矿共享各自地图的种子，样本配对，不据此推算独立胜率。',
    '',
    '空仓和 95% 仓分别满编。95% 仓另测两种方案。缩编按无损状态算出矿储及返航时可用仓容容纳的每格最多车辆，至少一辆。提前返航保持满编，启用按仓容提前返航选项，由游戏按战后运力、实际余仓、采速和返程自产计算采集量。测试期间无其它收入、支出、并发队伍或设施升级。',
    '',
    '|档位|仓库与方案|胜 / 次|每次平均小时|总损失|永久损失|丢弃占采得|平均入库倍数|',
    '|---|---|---|---|---|---|---|---|',
  );
  for (const { profile: p, trips } of groups) {
    for (const [fill, policy, name] of [
      [0, 'full', '空仓满编'],
      [0.95, 'full', '95% 满编'],
      [0.95, 'fit', '95% 缩编'],
      [0.95, 'recall', '95% 提前返航'],
    ]) {
      const subset = trips.filter((t) => t.strategy === policy && t.fill === fill);
      const n = subset.length,
        total = (key) => sum(subset, (t) => Number(t[key]));
      rows.push(
        `|${p.name}|${name}|${total('success')} / ${n}|${fmt(total('duration') / n / HOUR, 2)}|${fmt(total('lost'))}|${fmt(total('destroyed'))}|${pct(total('discarded'), total('discarded') + total('stored'))}|${fmt(sum(subset, (t) => t.stored / t.own) / n, 2)}×|`,
      );
    }
  }
  rows.push(
    '',
    '平均入库倍数取每次归队入库量除以同资源、同时间理论自产量的算术平均，含失败场次。丢弃率按采得数量加权。实际收益还要扣除战损。',
    '',
    '### 空仓满编五矿合计平均净收益',
    '',
    '五类矿各出击一次为一组，表中为每组净入库的跨地图平均值。扣除全部维修及按原车型重造永久损失的材料，核心另列。未侦察，不计本地自产和战损修复耗时。各点逐项战损成本、工时、征途时间和载重见 JSON。',
    '',
    '|档位|' + resourceHead + '|补车核心|',
    '|---|---|---|---|---|---|---|',
  );
  for (const { profile: p, trips } of groups) {
    const empty = trips.filter((t) => !t.fill);
    rows.push(
      `|${p.name}|${resources.map((r) => fmt(sum(empty, (t) => t.net[r]) / seeds.length)).join('|')}|${fmt(sum(empty, (t) => t.cores) / seeds.length, 2)}|`,
    );
  }
  rows.push(
    '',
    '## 一次性成长奖励与长期供给',
    '',
    '假定所有任务和副本均已完成，以此估计一次性成长资源的上界。没有计入世界远征、模拟充值、VIP 特权，也没有扣除金币加速等支出。',
    '',
    '|来源|声望|统率书|金币|技能点|',
    '|---|---|---|---|---|',
  );
  for (const [label, v] of [
    ['初始', g.first.initial],
    ['任务', g.first.quests],
    ['主线首通', g.first.main],
    ['核心首通', g.first.core],
    ['合计', g.stock],
    ['主线全重打一遍', g.repeat.main],
    ['核心全重打一遍', g.repeat.core],
    ['每日补给 · 1 级', g.dailyEarly],
    ['每日补给 · 满级', g.dailyLate],
  ])
    rows.push(
      `|${label}|${['prestige', 'books', 'gold', 'skillPoints'].map((k) => fmt(v[k] ?? 0)).join('|')}|`,
    );
  rows.push(
    '',
    `首通后累计声望允许统率达到 ${g.prestigeLevel} 级。全部金币按每次 ${g.price} 金币用于升级，连同统率书共可尝试 ${fmt(g.budget)} 次。${samples} 条独立抽样路径的到达等级 P10 / P50 / P90 为 ${g.p10} / ${g.p50} / ${g.p90}。`,
    '',
    '用规则给定的逐级成功率，按每级独立尝试直到成功的几何分布抽样。期望为各级成功率倒数之和。补给次数按向上取整的期望成本差额，计入每天赠书及金币，未考虑声望缺口。声望缺口单独折算为重复攻打最高声望关卡的胜场数。两项均为预算参考。',
    '',
    '|目标统率|声望门槛|期望总尝试|P50|P90|按初级补给|按满级补给|声望缺口折算胜场|',
    '|---|---|---|---|---|---|---|---|',
  );
  for (const row of g.reach)
    rows.push(
      '|' +
        [
          row.target,
          row.needed,
          Math.ceil(row.expected),
          row.p50,
          row.p90,
          row.earlyDays,
          row.days,
          row.prestigeRepeats,
        ]
          .map((n) => fmt(n))
          .join('|') +
        '|',
    );
  rows.push('', '|档位|三技能合计所需点数|首通后仍需每日补给次数|', '|---|---|---|');
  for (const row of g.skills) rows.push(`|${row.name}|${fmt(row.total)}|${fmt(row.days)}|`);
  return rows.join('\n') + '\n';
}
