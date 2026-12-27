// Repeatable, offline balance suite. A changed result needs review, not an automatic rewrite.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { runCampaignAudit } from './campaign.mjs';
import { runChapterTrial } from './chapter-trial.mjs';
import { runCombatAudit } from './combat.mjs';
import { runCombatTrial } from './combat-trial.mjs';
import { runEconomyAudit } from './economy.mjs';

const { values } = parseArgs({
  options: {
    seed: { type: 'string', default: '420042' },
    verify: { type: 'boolean', default: false },
    'out-dir': { type: 'string', default: 'artifacts/balance-v42' },
  },
});
const seed = Number(values.seed);
const root = resolve(import.meta.dirname, '../../..');
const outDir = resolve(root, values['out-dir']);
const snapshot = resolve(root, 'docs/74-balance-audit');
assert.notEqual(outDir, snapshot, 'Keep working output separate from the approved reports');
if (values.verify) assert.equal(seed, 420042, 'Snapshots use seed 420042');
let total = 0;
for (const [name, run] of [
  ['combat', runCombatAudit],
  ['campaign', runCampaignAudit],
  ['economy', runEconomyAudit],
  ['combat-trial', runCombatTrial],
  ['chapter-trial', runChapterTrial],
]) {
  const { data, markdown } = await run({ outDir, seed });
  const file = name + '.md';
  const digest = createHash('sha256').update(markdown).digest('hex');
  console.log(file, data.battles ?? 'economy', digest);
  total += data.battles ?? 0;
  if (values.verify) {
    const reference = readFileSync(resolve(snapshot, file), 'utf8').replaceAll('\r\n', '\n');
    assert.equal(digest, createHash('sha256').update(reference).digest('hex'), file + ' changed');
  }
}
console.log(total, 'battles plus economy and expeditions. Reports:', outDir);
