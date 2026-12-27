// PvE cross-check. The candidate also affects enemy tank destroyers.
import assert from 'node:assert/strict';
import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseArgs } from 'node:util';
import { profiles, sampleSeeds } from './combat-rules.mjs';
import { candidate } from './combat-trial.mjs';
import { squad } from './combat.mjs';

const mixed = ['tank', 'tank_destroyer', 'tank', 'spg', 'rocket', 'spg'];
const tiers = [
  ...profiles.slice(0, 3),
  { ...profiles[2], name: '精锐', leadership: 192, skill: 120 },
  profiles.at(-1),
];
const names = { main: '主线 16', rocket: '核心 16', tank: '核心 13', tank_destroyer: '核心 14' };
const percent = (n, d) => ((100 * n) / d).toFixed(2) + '%';

function compare(rules, seeds, mode, team, enemy, tactics) {
  const row = {
    runs: seeds.length,
    sent: team.count * 6 * seeds.length,
    baseWin: 0,
    trialWin: 0,
    baseLost: 0,
    trialLost: 0,
    baseWreck: 0,
    trialWreck: 0,
    changed: 0,
    newWin: 0,
    newLoss: 0,
  };
  for (const seed of seeds) {
    const reports = rules.map((r) =>
      r.battle.simulate(team.stacks, enemy, seed, mode, [team.tactics, tactics]),
    );
    const [a, b] = reports;
    if (a.winner !== b.winner) row[b.winner === 0 ? 'newWin' : 'newLoss']++;
    for (const [j, r] of reports.entries()) {
      const key = j ? 'trial' : 'base';
      row[key + 'Win'] += Number(!r.winner);
      for (const c of r.casualties) {
        row[key + 'Lost'] += c.lost;
        row[key + 'Wreck'] += c.destroyed;
      }
    }
    const diff =
      a.winner !== b.winner ||
      a.rounds !== b.rounds ||
      a.final.some((side, n) => side.some((st, m) => st.totalHp !== b.final[n][m].totalHp));
    row.changed += Number(diff);
  }
  assert.equal(row.trialWin - row.baseWin, row.newWin - row.newLoss);
  return row;
}

function summarize(rows) {
  const sum = (k) => rows.reduce((s, row) => s + row[k], 0);
  const pct = (k, d) => percent(sum(k), sum(d));
  return [
    names[rows[0].kind],
    rows[0].profile,
    rows.length,
    pct('baseWin', 'runs'),
    pct('trialWin', 'runs'),
    pct('baseLost', 'sent'),
    pct('trialLost', 'sent'),
    sum('newWin'),
    sum('newLoss'),
    sum('changed'),
  ];
}

function describe({ seed, samples, holdoutSeed, holdoutSamples, rows, holdout, battles }) {
  const lines = [
    '# 坦克限定增益对副本的影响',
    '',
    `采用与全关卡审计相同的五档混编，双方歼击车均可触发每额外一列对坦克目标增加 60% 破防后伤害。共 ${battles.toLocaleString('en-US')} 场。仅对比战斗，包含未达到工厂门槛的压力样本。`,
    '',
    `每章最后一关采用种子 ${seed} 的 ${samples} 组配对样本。核心末关均由火箭车驻守，另测各章第 13 关坦克和第 14 关歼击车。胜率和战损均为我方口径。变动场次指胜负、回合数或最终血量至少一项发生变化。`,
    '',
    '|关卡组|档位|关数|原胜率|候选胜率|原战损率|候选战损率|转胜|转败|变动场次|',
    '|---|---|---:|---:|---:|---:|---:|---:|---:|---:|',
  ];
  for (const kind of Object.keys(names))
    for (const p of tiers) {
      const group = rows.filter((row) => row.kind === kind && row.profile === p.name);
      lines.push('|' + summarize(group).join('|') + '|');
    }
  lines.push(
    '',
    '## 关键关卡复测',
    '',
    `另取种子 ${holdoutSeed} 的 ${holdoutSamples} 组配对样本，重点复测成长档主线和后期档核心中胜场变化突出的相邻关卡。每行独立对比同一关卡。`,
    '',
    '|副本|关卡|档位|原胜场|候选胜场|原胜率|候选胜率|原战损率|候选战损率|',
    '|---|---|---|---:|---:|---:|---:|---:|---:|',
  );
  for (const r of holdout)
    lines.push(
      '|' +
        [
          r.mode === 'stage' ? '主线' : '核心',
          r.chapter + '-' + r.step,
          r.profile,
          r.baseWin,
          r.trialWin,
          percent(r.baseWin, r.runs),
          percent(r.trialWin, r.runs),
          percent(r.baseLost, r.sent),
          percent(r.trialLost, r.sent),
        ].join('|') +
        '|',
    );
  return lines.join('\n') + '\n';
}

export async function runChapterTrial({ outDir, seed = 420042 } = {}) {
  const rules = [await candidate(0, false), await candidate(60, true)];
  const { battle, content, arsenal } = rules[0];
  const samples = 32,
    holdoutSamples = 512;
  const seeds = sampleSeeds(seed, samples);
  const holdoutSeed = seed === 24573142 ? 420042 : 24573142;
  const reserved = sampleSeeds(holdoutSeed, holdoutSamples + samples)
    .filter((v) => !seeds.includes(v))
    .slice(0, holdoutSamples);
  const squads = tiers.map((p) => squad(rules[0], p, mixed));
  const rows = [],
    holdout = [];
  for (const mode of ['stage', 'dungeon']) {
    const core = mode === 'dungeon',
      list = core ? arsenal.dungeons : content.stageNames;
    for (let i = 0; i < list.length; i++) {
      const step = (i % 16) + 1;
      if (step !== 16 && !(core && [13, 14].includes(step))) continue;
      const d = core ? list[i] : null;
      const enemy = core ? arsenal.dungeonArmy(d) : battle.army(content.stageFormation(i));
      const tactics = core
        ? battle.commanderStats({ march: d.guardTech, ballistics: d.guardTech })
        : battle.commanderStats();
      const kind = core ? enemy[0].classId : 'main';
      if (core)
        assert(
          enemy.every(
            (u) => u.classId === { 13: 'tank', 14: 'tank_destroyer', 16: 'rocket' }[step],
          ),
        );
      const chapter = Math.floor(i / 16) + 1;
      for (const [idx, team] of squads.entries()) {
        const meta = { mode, chapter, kind, step, profile: tiers[idx].name };
        const run = (values) => ({
          ...meta,
          ...compare(rules, values, mode, team, enemy, tactics),
        });
        const row = run(seeds);
        if (core && step === 16) assert.equal(row.changed, 0);
        rows.push(row);
        if (
          core
            ? step === 14 && idx === 2 && [17, 18, 19].includes(chapter)
            : idx === 1 && [16, 17, 18].includes(chapter)
        )
          holdout.push(run(reserved));
      }
    }
  }
  assert.equal(rows.length, 96 * tiers.length);
  assert.equal(holdout.length, 6);
  const battles = rows.concat(holdout).reduce((n, row) => n + row.runs * 2, 0);
  const data = { seed, samples, holdoutSeed, holdoutSamples, battles, mixed, tiers, rows, holdout };
  const markdown = describe(data);
  if (outDir) {
    mkdirSync(outDir, { recursive: true });
    writeFileSync(resolve(outDir, 'chapter-trial.json'), JSON.stringify(data, null, 2) + '\n');
    writeFileSync(resolve(outDir, 'chapter-trial.md'), markdown);
  }
  return { data, markdown };
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const { values } = parseArgs({
    options: {
      'out-dir': { type: 'string', default: 'tmp/audit42' },
      seed: { type: 'string', default: '420042' },
    },
  });
  const { data } = await runChapterTrial({ outDir: values['out-dir'], seed: Number(values.seed) });
  console.log(
    `Chapter trial: ${data.battles} battles, seed ${data.seed}, output in ${values['out-dir']}`,
  );
}
