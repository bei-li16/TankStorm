// Compare all stages on identical fixed forces. Prefer measured losses over power as a proxy.
import assert from 'node:assert/strict';
import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseArgs } from 'node:util';
import { loadRules, profiles, sampleSeeds } from './combat-rules.mjs';
import { squad } from './combat.mjs';

const mixed = ['tank', 'tank_destroyer', 'tank', 'spg', 'rocket', 'spg'];
const pct = (f) => (100 * f).toFixed(1) + '%';
const key = (i) => Math.floor(i / 16) + 1 + '-' + String((i % 16) + 1).padStart(2, '0');
const avg = (rows, fn) => rows.reduce((s, r) => s + fn(r), 0) / rows.length;
const bar = (x) => '█'.repeat(Math.round(x * 12)).padEnd(12, '·');

function fight(rules, team, enemy, tactics, mode, seeds) {
  let wins = 0,
    lost = 0,
    wrecks = 0,
    spent = 0,
    rounds = 0,
    timeout = 0,
    flawless = 0;
  const sent = team.count * 6 * seeds.length;
  const byType = {};
  for (const seed of seeds) {
    const battle = rules.battle.simulate(team.stacks, enemy, seed, mode, [team.tactics, tactics]);
    wins += Number(battle.winner === 0);
    rounds += battle.rounds;
    timeout += Number(battle.endReason === 'round-limit');
    flawless += Number(battle.winner === 0 && battle.casualties.every((r) => !r.lost));
    for (const c of battle.casualties) {
      assert.equal(c.lost, c.repairable + c.destroyed);
      lost += c.lost;
      spent += c.repairable;
      wrecks += c.destroyed;
      byType[c.unitId] = (byType[c.unitId] ?? 0) + c.destroyed;
    }
  }
  assert(lost <= sent);
  return {
    wins,
    flawless,
    rounds,
    timeout,
    lost,
    repairable: spent,
    destroyed: wrecks,
    byType,
    sent,
    rate: wins / seeds.length,
    loss: lost / sent,
  };
}

// Count expected *matching* replacement cores, separating all other casualties.
function supplies(rows, p, samples) {
  const totals = {};
  for (const r of rows) {
    const result = r.results[p];
    const earned = result.wins / samples;
    for (const drop of r.loot) {
      const entry = (totals[drop.id] ??= { first: 0, meanRepeat: 0, replacements: 0, net: 0 });
      entry.first += drop.first;
      entry.meanRepeat += (earned * (drop.min + drop.max)) / 2;
    }
    for (const [unit, n] of Object.entries(result.byType)) {
      const id = unit.replace(/_t([67])$/, '_core$1');
      if (!id.includes('_core')) continue;
      const entry = (totals[id] ??= { first: 0, meanRepeat: 0, replacements: 0, net: 0 });
      entry.replacements += n / samples;
    }
  }
  for (const entry of Object.values(totals)) entry.net = entry.meanRepeat - entry.replacements;
  return totals;
}

export async function runCampaignAudit({ outDir, seed = 420042, samples = 32 } = {}) {
  const rules = await loadRules();
  const { arsenal, content, battle, power } = rules;
  const seeds = sampleSeeds(seed, samples);
  const tiers = [
    ...profiles.slice(0, 3),
    { ...profiles[2], name: '精锐', leadership: 192, skill: 120 },
    profiles.at(-1),
  ];
  const teams = tiers.map((p) => squad(rules, p, mixed));
  const rows = [],
    chapters = [];
  for (const mode of ['stage', 'dungeon']) {
    const core = mode === 'dungeon';
    const list = core ? arsenal.dungeons : content.stageNames;
    assert.equal(list.length, core ? 320 : 576);
    let previous;
    for (let i = 0; i < list.length; i++) {
      const d = core ? list[i] : null;
      const enemy = core ? arsenal.dungeonArmy(d) : battle.army(content.stageFormation(i));
      const tactics = core
        ? battle.commanderStats({ march: d.guardTech, ballistics: d.guardTech })
        : battle.commanderStats();
      const score = power.armyPower(enemy, tactics);
      assert(Number.isSafeInteger(score) && score > 0);
      const growth = (first) =>
        core ? arsenal.dungeonGrowth(d, first) : content.stageGrowth(i, first);
      const first = growth(true),
        repeat = growth(false);
      assert.equal(first.xp, repeat.xp);
      assert.equal(repeat.books + repeat.skillPoints, 0);
      assert.equal(
        repeat.prestige,
        core ? Math.floor(first.prestige / 2) : Math.floor(first.prestige / 10) * 5,
      );
      if (!core) assert.equal(content.stageReward(i, false).gold, 0);
      const results = teams.map((t) => fight(rules, t, enemy, tactics, mode, seeds));
      const row = {
        mode,
        index: i,
        key: key(i),
        name: core ? d.name : list[i],
        gate: d?.factoryLevel ?? 1,
        score,
        ratio: score / (previous?.score ?? score),
        first,
        repeat,
        loot: core
          ? d.drops
          : { first: content.stageReward(i, true), repeat: content.stageReward(i, false) },
        results,
      };
      rows.push(row);
      previous = row;
      if (i % 16 === 15) {
        const page = rows.slice(-16);
        chapters.push({
          mode,
          number: 1 + Math.floor(i / 16),
          gate: row.gate,
          start: page[0].score,
          end: score,
          results: tiers.map((_, p) => ({
            win: avg(page, (r) => r.results[p].rate),
            loss: avg(page, (r) => r.results[p].loss),
            ...(core ? { cores: supplies(page, p, samples) } : {}),
          })),
        });
      }
    }
  }
  const battles = rows.length * teams.length * samples;
  const data = { seed, samples, seeds, battles, tiers, mixed, chapters, rows };
  const report = [
    '# 896 关难度与核心补给',
    '',
    '同一混编依次独立挑战每一关，每关每档 ' +
      samples +
      ' 个配对种子，首个种子 ' +
      seed +
      '，合计 ' +
      battles.toLocaleString('en-US') +
      ' 场。所有对局均调用正式主线或核心战斗结算。每次以满编开战，未模拟连续消耗、存量及通关解锁。工厂门槛单列，低于门槛的对局仅供难度对照。',
    '',
    '前排为坦克、歼击车、坦克，后排为自行火炮、火箭车、自行火炮。每档使用可解锁最高阶，声望等级与统率一致。技能为三项各自的等级。',
    '',
    '|档位|基地|统率|技能|科技目标|兵阶|单格|',
    '|---|---:|---:|---:|---:|---:|---:|',
    ...tiers.map(
      (p, i) =>
        '|' +
        [p.name, p.level, p.leadership, p.skill, p.tech, teams[i].tier, teams[i].count].join('|') +
        '|',
    ),
  ];
  for (const mode of ['stage', 'dungeon']) {
    const subset = rows.filter((r) => r.mode === mode),
      core = mode === 'dungeon';
    const chapterRows = chapters.filter((c) => c.mode === mode);
    const worst = [...subset].sort((a, b) => b.ratio - a.ratio)[0];
    report.push(
      '',
      '## ' + (core ? '核心行动' : '主线战役'),
      '',
      '守军战力回落 ' +
        subset.filter((r) => r.ratio < 1).length +
        ' 次。最大相邻增幅在 ' +
        worst.key +
        '，增加 ' +
        pct(worst.ratio - 1) +
        '。以下为每章各关的平均胜率，右列显示' +
        (core ? '精锐' : '后期') +
        '档平均战损率。',
      '',
      '|章|工厂门槛最高值|' + tiers.map((p) => p.name).join('|') + '|战损率|',
      '|---:|---:|---:|---:|---:|---:|---:|---|',
    );
    for (const c of chapterRows) {
      const loss = c.results[core ? 3 : 2].loss;
      report.push(
        '|' +
          [
            c.number,
            core ? c.gate : '—',
            ...c.results.map((r) => pct(r.win)),
            bar(loss) + ' ' + pct(loss),
          ].join('|') +
          '|',
      );
    }
    report.push(
      '',
      '### 相邻关卡胜率降幅最大的样本',
      '',
      '|档位|关卡|前关胜率|本关胜率|前关战损|本关战损|触及回合上限场数（逐关合计）|',
      '|---|---|---:|---:|---:|---:|---:|',
    );
    tiers.forEach((p, j) => {
      const result = subset.map((r) => r.results[j]);
      const i = result.reduce(
        (k, r, i) =>
          i && result[i - 1].rate - r.rate > (k ? result[k - 1].rate - result[k].rate : 0) ? i : k,
        0,
      );
      const timeout = result.reduce((a, r) => a + r.timeout, 0);
      report.push(
        '|' +
          [
            p.name,
            ...(i
              ? [
                  key(i),
                  pct(result[i - 1].rate),
                  pct(result[i].rate),
                  pct(result[i - 1].loss),
                  pct(result[i].loss),
                ]
              : ['无下降', '—', '—', '—', '—']),
            timeout,
          ].join('|') +
          '|',
      );
    });
  }
  report.push(
    '',
    '## 重复作战的核心收支',
    '',
    '精锐档每章 16 关各挑战一次。按胜率乘掉落区间均值，扣除全体战损中永久损失车辆的重造核心。VI 和 VII 分开计算，不折算为通用货币。可维修车辆不耗核心。此处未扣维修水晶、材料和生产工时。负值表示该档位在此章按此混编循环不可自给。',
    '',
    '|章|VI 期望产出|VII 期望产出|VII 重造需求|VII 净值|坦克净值|歼击车净值|自火净值|火箭车净值|',
    '|---:|---:|---:|---:|---:|---:|---:|---:|---:|',
  );
  for (const c of chapters.filter((c) => c.mode === 'dungeon')) {
    const items = c.results[3].cores;
    const sum = (tier, k) =>
      Object.entries(items).reduce((n, [id, x]) => n + (id.endsWith(tier) ? x[k] : 0), 0);
    report.push(
      '|' +
        [
          c.number,
          ...[
            sum('6', 'meanRepeat'),
            sum('7', 'meanRepeat'),
            sum('7', 'replacements'),
            sum('7', 'net'),
            ...['tank', 'tank_destroyer', 'spg', 'rocket'].map((cls) => items[cls + '_core7'].net),
          ].map((v) => v.toFixed(1)),
        ].join('|') +
        '|',
    );
  }
  const markdown = report.join('\n') + '\n';
  if (outDir) {
    mkdirSync(outDir, { recursive: true });
    writeFileSync(resolve(outDir, 'campaign.json'), JSON.stringify(data) + '\n');
    writeFileSync(resolve(outDir, 'campaign.md'), markdown);
  }
  return { data, markdown };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const { values } = parseArgs({
    options: {
      'out-dir': { type: 'string', default: 'tmp/audit42' },
      seed: { type: 'string', default: '420042' },
      samples: { type: 'string', default: '32' },
    },
  });
  const { data } = await runCampaignAudit({
    outDir: values['out-dir'],
    seed: Number(values.seed),
    samples: Number(values.samples),
  });
  console.log('Campaign audit complete', data.rows.length, data.battles);
}
