import { build } from 'esbuild';
import { createHash } from 'node:crypto';
import { fileURLToPath } from 'node:url';

// Drawing consecutive values from the battle engine's own xorshift stream would
// reuse practically the same hit/crit sequence in every encounter.
export function sampleSeeds(seed, samples) {
  if (!Number.isInteger(seed) || seed <= 0 || seed > 0xffffffff)
    throw RangeError('seed must be a nonzero uint32');
  if (!Number.isInteger(samples) || samples < 1 || samples > 0xffffffff)
    throw RangeError('samples must be a positive uint32');
  const seeds = new Set([seed]);
  for (let i = 1; seeds.size < samples; i++) {
    const value = createHash('sha256').update(`${seed}/${i}`).digest().readUInt32LE();
    if (value) seeds.add(value);
  }
  return [...seeds];
}

// Only in-memory modules and synthetic snapshots; never open a player save.
export async function loadRules({ plugins = [] } = {}) {
  const modules = [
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
    'growth',
    'combat_research',
    'protection',
    'cargo',
  ];
  const { outputFiles } = await build({
    stdin: {
      contents: modules.map((id) => `export * as ${id} from './src/core/${id}'`).join('\n'),
      resolveDir: fileURLToPath(new URL('../../../', import.meta.url)),
    },
    bundle: true,
    plugins,
    write: false,
    platform: 'node',
    format: 'esm',
    target: 'node22',
  });
  return import(
    'data:text/javascript;base64,' + Buffer.from(outputFiles[0].contents).toString('base64')
  );
}

export const profiles = [
  { name: '新手', level: 6, leadership: 6, tech: 3, skill: 1 },
  { name: '成长', level: 36, leadership: 36, tech: 24, skill: 15 },
  { name: '后期', level: 120, leadership: 120, tech: 120, skill: 90 },
  { name: '超高统率', level: 120, leadership: 2500, tech: 120, skill: 2500 },
];

// Only grant levels that can be reached at the profile's lab and prerequisite levels.
export function profileTech({ research }, profile) {
  const state = { tech: {}, buildings: { lab: profile.level } };
  for (const { id } of research.researchTree) {
    state.tech[id] = 0;
    while (state.tech[id] < profile.tech && !research.researchRequirements(state, id).block) {
      state.tech[id]++;
    }
  }
  return state.tech;
}
