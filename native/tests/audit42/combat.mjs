// Deterministic balance audit. The production simulator is the only damage/turn engine.
import assert from 'node:assert/strict';
import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { fileURLToPath } from 'node:url';
import { loadRules, profileTech, profiles, sampleSeeds } from './combat-rules.mjs';

const mixed = ['tank', 'tank_destroyer', 'tank', 'spg', 'rocket', 'spg'];
const pure = (id, n = 6) => Array(n).fill(id);
const percent = (n, d) => (d ? ((100 * n) / d).toFixed(1) + '%' : '—');
const ratio = (n, d) => (d ? (n / d).toFixed(2) : '—');
const bars = (n, d) => '█'.repeat(Math.round((20 * n) / d)).padEnd(20, '·');
const number = (n) => n.toLocaleString('en-US');

export function squad(rules, profile, composition, skills = {}) {
  const tech = profileTech(rules, profile);
  const tier = Object.values(rules.content.vehicleUnlockLevels).filter(
    (l) => l <= profile.level,
  ).length;
  const count = rules.commander.leadershipCapacity(profile.leadership);
  const commander = {
    prestige: rules.commander.prestigeRequired(profile.leadership),
    attackSkill: profile.skill,
    initiativeSkill: profile.skill,
    extraFireSkill: profile.skill,
    ...skills,
  };
  const form = composition.map((id) => ({ unitId: id + '_t' + tier, count }));
  const stacks = rules.battle.army(form, tech, commander.attackSkill, commander);
  const tactics = rules.battle.commanderStats(tech, commander);
  const power = rules.power.armyPower(stacks, tactics);
  assert(Number.isSafeInteger(power) && power > 0);
  return { stacks, tactics, power, tier, count };
}

function counters() {
  return {
    wins: 0,
    winsBeforeReply: 0,
    firstActionWins: 0,
    sent: 0,
    lost: 0,
    repairable: 0,
    destroyed: 0,
    eligible: 0,
    extra: 0,
    shots: 0,
    ground: 0,
    misses: 0,
    hits: 0,
    critical: 0,
    stopped: 0,
    stoppedExtra: 0,
    extraHits: 0,
    zeroDamage: 0,
    raw: 0,
    effective: 0,
    extraEffective: 0,
    criticalEffective: 0,
  };
}

function tally(rules, report, sides) {
  const current = report.initial.map((team) => new Map(team.map((u) => [u.slot, u.totalHp])));
  const winner = sides[report.winner];
  winner.wins++;
  if (report.actions.length === 1) winner.firstActionWins++;
  if (report.actions.every((a) => a.side === report.winner)) winner.winsBeforeReply++;
  for (const a of report.actions) {
    if (a.extra) sides[a.side].extra++;
    if (a.extraRoll !== undefined) sides[a.side].eligible++;
  }
  for (const e of report.events) {
    const s = sides[e.side];
    s.shots++;
    if (e.ground) {
      s.ground++;
      continue;
    }
    if (e.miss) {
      s.misses++;
      continue;
    }
    s.hits++;
    if (e.critical) s.critical++;
    if (e.extra) s.extraHits++;
    // Reconstruct the penetration boundary independently from the groups alive at this shot.
    const other = 1 - e.side;
    const unit = report.initial[e.side].find((u) => u.slot === e.from);
    const target = report.initial[other].find((u) => u.slot === e.to);
    const before = current[other].get(e.to);
    const attack =
      Math.ceil(current[e.side].get(e.from) / unit.hp) * unit.attack * unit.attackBonus;
    const defense =
      Math.ceil(before / target.hp) *
      rules.combat_research.defenseStats(target).flat *
      10000 *
      (e.extra ? 2 : 1);
    assert(Number.isSafeInteger(attack) && Number.isSafeInteger(defense));
    if (attack <= defense) {
      assert.equal(e.damage, 0, 'non-penetrating hits cannot be amplified');
      s.stopped++;
      if (e.extra) s.stoppedExtra++;
    }
    if (!e.damage) s.zeroDamage++;
    const effective = before - e.hp;
    assert.equal(effective, Math.min(before, e.damage));
    s.raw += e.damage;
    s.effective += effective;
    if (e.extra) s.extraEffective += effective;
    if (e.critical) s.criticalEffective += effective;
    current[other].set(e.to, e.hp);
  }
  for (const side of [0, 1]) {
    const losses =
      side === 0
        ? report.casualties
        : rules.battle.casualtySummary(
            report.initial[side],
            report.final[side],
            true,
            rules.content.rules.battle.losses.stage.repairableBps,
          );
    for (const row of losses) {
      assert.equal(row.sent, row.survived + row.repairable + row.destroyed);
      for (const k of ['sent', 'lost', 'repairable', 'destroyed']) sides[side][k] += row[k];
    }
  }
}

export function series(rules, seeds, left, right) {
  const sides = [counters(), counters()];
  let rounds = 0,
    timeouts = 0;
  const first = left.tactics.initiative >= right.tactics.initiative ? 0 : 1;
  let chances;
  for (const seed of seeds) {
    const r = rules.battle.simulate(left.stacks, right.stacks, seed, 'stage', [
      left.tactics,
      right.tactics,
    ]);
    assert.equal(r.tactics.firstSide, first);
    chances = r.tactics.chances;
    if (r.endReason === 'round-limit') {
      assert.equal(r.winner, 1 - first);
      timeouts++;
    }
    rounds += r.rounds;
    tally(rules, r, sides);
  }
  for (const s of sides) {
    assert.equal(s.shots, s.hits + s.misses + s.ground);
    assert(Object.values(s).every((v) => Number.isSafeInteger(v) && v >= 0));
  }
  return {
    runs: seeds.length,
    rounds,
    timeouts,
    first,
    chances,
    tactics: [left.tactics, right.tactics],
    power: [left.power, right.power],
    sides,
  };
}

// Minimum group count for a strictly positive residual before the final floor.
function penetration(rules, source, defender) {
  const a = source.stacks[0],
    b = defender.stacks[0];
  const defense = rules.combat_research.defenseStats(b);
  const fixed = a.attack * a.attackBonus;
  const block = b.count * defense.flat * 10000;
  const minimum = (factor) => Math.floor((factor * block) / fixed) + 1;
  return {
    attack: fixed / 10000,
    flat: defense.flat,
    rating: defense.rating,
    count: b.count,
    minCount: minimum(1),
    extraMinCount: minimum(2),
  };
}

function measure(rules, seeds, profile) {
  const team = (id, n) => squad(rules, profile, pure(id, n));
  const matrix = [];
  const classes = Object.keys(rules.content.classNames);
  for (const a of classes)
    for (const b of classes) {
      const left = team(a),
        right = team(b);
      matrix.push({
        a,
        b,
        ...series(rules, seeds, left, right),
        threshold: penetration(rules, left, right),
      });
    }
  const single = rules.content.rules.matchup
    .filter((m) => m.multiplierBps > 10000)
    .map((m) => {
      const a = m.attackerClass,
        b = m.defenderClass;
      const left = team(a, 1),
        right = team(b, 1);
      return {
        a,
        b,
        multiplierBps: m.multiplierBps,
        first: series(rules, seeds, left, right),
        second: series(rules, seeds, right, left),
      };
    });
  const reference = squad(rules, profile, mixed);
  // Keep five positions and all commander stats constant when comparing the sixth vehicle type.
  const swaps = classes.map((id) => {
    const formation = pure('tank');
    formation[4] = id;
    const candidate = squad(rules, profile, formation);
    return {
      id,
      first: series(rules, seeds, candidate, reference),
      second: series(rules, seeds, reference, candidate),
    };
  });
  // Hold attack, lineup and the opponent fixed. A single initiative level reverses tied priority.
  const variants = [
    ['同值', {}, {}],
    ['对手预判 +1', {}, { initiativeSkill: profile.skill + 1 }],
    ['我方连击 +25', { extraFireSkill: profile.skill + 25 }, {}],
    ['我方连击 +63', { extraFireSkill: profile.skill + 63 }, {}],
    [
      '对手预判 +1，我方连击 +63',
      { extraFireSkill: profile.skill + 63 },
      { initiativeSkill: profile.skill + 1 },
    ],
  ].map(([label, a, b]) => ({
    label,
    ...series(rules, seeds, squad(rules, profile, mixed, a), squad(rules, profile, mixed, b)),
  }));
  const { tier, count } = reference;
  return {
    profile,
    tier,
    count,
    tech: profileTech(rules, profile),
    matrix,
    single,
    swaps,
    variants,
  };
}

// Give each side exactly the same seeds playing first and second.
function paired(group, a, b) {
  const find = (x, y) => group.matrix.find((row) => row.a === x && row.b === y);
  const f = find(a, b),
    r = find(b, a);
  const first = f.sides[0],
    second = r.sides[1];
  return { runs: f.runs + r.runs, first, second, wins: first.wins + second.wins };
}

function describe(data) {
  const { classes, samples, seed, battles } = data;
  const ids = Object.keys(classes);
  const lines = [
    '# 四车系实战与指挥成长',
    '',
    `按正式战斗模拟器 ${data.ruleset} 计算 ${number(battles)} 场。首个种子 ${seed}，其余按编号散列生成，各组复用相同的 ${samples} 个种子。战损按主线结算，仅使用内存快照。`,
    '',
    '四组样本取当级可造的最高兵阶，科技受实验室和前置限制。声望等级与统率相同，三项技能各取表内等级。超高统率档用来测极端数值，未假定玩家有足够库存和技能点。',
    '',
    '|档位|基地|统率|科技目标|各技能|兵阶|每格上限|',
    '|---|---:|---:|---:|---:|---:|---:|',
    ...data.groups.map(
      ({ profile: p, tier, count }) =>
        `|${p.name}|${p.level}|${number(p.leadership)}|${p.tech}|${number(p.skill)}|${tier}|${number(count)}|`,
    ),
    '',
    '## 六格纯系交锋',
    '',
    '同阶、同兵数，行车系对阵列车系，格内为行车系轮流先攻和后攻的合并胜率。镜像 50% 来自同一场的两方，不增加独立样本量。末列只计对另外三系的等权胜率。',
    '',
    '|档位|行车系|' + Object.values(classes).join('|') + '|异系平均|',
    '|---|---|---:|---:|---:|---:|---:|',
  ];
  for (const g of data.groups)
    for (const a of ids) {
      const rows = ids.map((b) => paired(g, a, b));
      const scores = rows.map((r) => percent(r.wins, r.runs));
      const wins = rows.reduce((n, r, i) => n + (a === ids[i] ? 0 : r.wins), 0);
      lines.push(
        `|${g.profile.name}|${classes[a]}|${scores.join('|')}|${percent(wins, 2 * (ids.length - 1) * samples)}|`,
      );
    }
  lines.push(
    '',
    '## 克制倍率与覆盖面',
    '',
    '每格兵数不变，先后攻各半。单格只部署 1 号位。伤害按目标实际扣血统计，排除空地弹与溢出。战损含可修和永久损失。',
    '',
    '|档位|克制方向|单格胜率|六格胜率|六格先手胜率|六格后手胜率|六格战损率|六格场均有效伤害|',
    '|---|---|---:|---:|---:|---:|---:|---:|',
  );
  for (const g of data.groups)
    for (const duel of g.single) {
      const { a, b } = duel;
      const { runs, first: f, second: r, wins } = paired(g, a, b);
      const single = duel.first.sides[0].wins + duel.second.sides[1].wins;
      lines.push(
        `|${g.profile.name}|${classes[a]} → ${classes[b]}|${percent(single, runs)}|${percent(wins, runs)}|${percent(f.wins, samples)}|${percent(r.wins, samples)}|${percent(f.lost + r.lost, f.sent + r.sent)}|${number(Math.round((f.effective + r.effective) / runs))}|`,
      );
    }
  lines.push(
    '',
    '## 改动一个阵位',
    '',
    '我方仅替换 5 号位，其余五格均为坦克。对手按坦克、歼击车、坦克、自行火炮、火箭车、自行火炮排列。保持两侧阵位和数量不变，各自先攻一半场次。用战损率和永久损失率区分同为全胜的方案。',
    '',
    '|档位|5 号位|胜率|战损率|永久损失率|场均大回合|',
    '|---|---|---:|---:|---:|---:|',
  );
  for (const g of data.groups)
    for (const { id, first, second } of g.swaps) {
      const sum = (key) => first.sides[0][key] + second.sides[1][key];
      const runs = first.runs + second.runs;
      lines.push(
        `|${g.profile.name}|${classes[id]}|${percent(sum('wins'), runs)}|${percent(sum('lost'), sum('sent'))}|${percent(sum('destroyed'), sum('sent'))}|${ratio(first.rounds + second.rounds, runs)}|`,
      );
    }
  lines.push(
    '',
    '## 破防与命中',
    '',
    '以纯系六格对阵同档坦克，目标单格满员。门槛指单个攻击阵位留下正数攻击余量的最低存活车数，实际伤害还会受末次向下取整影响。连击先将攻击减半。实战样本合并先攻与后攻，目标存活数随战斗变化。命中率按有目标的射击计，暴击率和未破防率按命中计。',
    '',
    '|档位|攻击方|单车攻击|坦克单车防御|普攻门槛|连击门槛|命中率|暴击率|普攻未破防|连击未破防|',
    '|---|---|---:|---:|---:|---:|---:|---:|---:|---:|',
  );
  for (const g of data.groups)
    for (const a of ids) {
      const t = g.matrix.find((m) => m.a === a && m.b === 'tank').threshold;
      const { first, second } = paired(g, a, 'tank');
      const sum = (k) => first[k] + second[k];
      const hits = sum('hits'),
        extra = sum('extraHits'),
        stopped = sum('stoppedExtra');
      lines.push(
        `|${g.profile.name}|${classes[a]}|${t.attack.toFixed(2)}|${t.flat}|${number(t.minCount)}|${number(t.extraMinCount)}|${percent(hits, hits + sum('misses'))}|${percent(sum('critical'), hits)}|${percent(sum('stopped') - stopped, hits - extra)}|${percent(stopped, extra)}|`,
      );
    }
  lines.push(
    '',
    '## 先手与连击的独立影响',
    '',
    '双方按坦克、歼击车、坦克、自行火炮、火箭车、自行火炮排列，每格满员。先手相同由我方先攻。预判和连击各自只改变一项技能。连击实测分母排除已歼敌、无须掷骰的行动。',
    '',
    '|档位|变动|我方连击率 / 对手|实测我方连击|我方胜率|平均回合|我方战损率|连击占有效伤害|',
    '|---|---|---:|---:|---:|---:|---:|---:|',
  );
  for (const g of data.groups)
    for (const row of g.variants) {
      const s = row.sides[0];
      lines.push(
        `|${g.profile.name}|${row.label}|${row.chances.map((x) => percent(x, 10000)).join(' / ')}|${percent(s.extra, s.eligible)}|${percent(s.wins, row.runs)}|${ratio(row.rounds, row.runs)}|${percent(s.lost, s.sent)}|${percent(s.extraEffective, s.effective)}|`,
      );
    }
  lines.push(
    '',
    '## 无限成长压力测试',
    '',
    '双方满科技、满编七阶火箭车，统率和声望同步增长。固定组各技能 90 级，同步组各技能与统率同级。指标为先手方在对方首次行动前获胜的比例，包含首次连击。每格约 5 个百分点。',
    '',
    '~~~text',
    '统率     单格上限    固定组                        同步组',
  );
  for (const row of data.stress) {
    const value = (s) =>
      bars(s.sides[0].winsBeforeReply, samples) +
      ' ' +
      percent(s.sides[0].winsBeforeReply, samples).padStart(6);
    lines.push(
      number(row.level).padEnd(9) +
        number(row.count).padEnd(12) +
        value(row.fixed) +
        '   ' +
        value(row.scaled),
    );
  }
  lines.push(
    '~~~',
    '',
    '同档对手的统率、声望和技能点为受控输入。阵容、先手、击中顺序和研究进度都会影响单场结果，以上比例不能直接外推至玩家总体胜率。',
    '',
  );
  return lines.join('\n');
}

export async function runCombatAudit({ outDir, seed = 420042, samples = 128 } = {}) {
  const seeds = sampleSeeds(seed, samples);
  const rules = await loadRules();
  const groups = profiles.map((profile) => measure(rules, seeds, profile));
  const stress = [120, 192, 500, 1000, 1500, 2000, 2500, 5000].map((level) => {
    const mirror = (skill) => {
      const team = squad(
        rules,
        { level: 120, leadership: level, tech: 120, skill },
        pure('rocket'),
      );
      // Older builds clone both sides together. Keep independent inputs for baseline runs.
      return series(rules, seeds, team, structuredClone(team));
    };
    return {
      level,
      count: rules.commander.leadershipCapacity(level),
      fixed: mirror(90),
      scaled: mirror(level),
    };
  });
  const batches = groups
    .flatMap((g) => [
      ...g.matrix,
      ...g.variants,
      ...g.single.concat(g.swaps).flatMap((s) => [s.first, s.second]),
    ])
    .concat(stress.flatMap((row) => [row.fixed, row.scaled]));
  const battles = batches.reduce((n, b) => n + b.runs, 0);
  const data = {
    seed,
    samples,
    seeds,
    battles,
    ruleset: rules.battle.BATTLE_RULESET,
    classes: rules.content.classNames,
    mixed,
    groups,
    stress,
  };
  const markdown = describe(data);
  if (outDir) {
    mkdirSync(outDir, { recursive: true });
    writeFileSync(resolve(outDir, 'combat.json'), JSON.stringify(data, null, 2) + '\n');
    writeFileSync(resolve(outDir, 'combat.md'), markdown);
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
  const { data } = await runCombatAudit({
    outDir: values['out-dir'],
    seed: Number(values.seed),
    samples: Number(values.samples),
  });
  console.log(
    `Combat audit: ${data.battles} battles, seed ${data.seed}, output in ${values['out-dir']}`,
  );
}
