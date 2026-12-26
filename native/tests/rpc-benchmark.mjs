// From the repository root: node native/tests/rpc-benchmark.mjs <label>
// Each workload runs in a fresh Node process, talking to a real isolated loopback server.
import { build } from 'esbuild';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, mkdirSync, readFileSync, writeFileSync, rmSync } from 'node:fs';
import { resolve, join } from 'node:path';
import { randomUUID } from 'node:crypto';
import { createRequire } from 'node:module';
import { cpus } from 'node:os';
import { fileURLToPath } from 'node:url';

const root = resolve(import.meta.dirname, '../..');
const label = process.argv[2];
if (!/^[a-zA-Z0-9-]+$/.test(label ?? '')) throw Error('Supply a benchmark label');
const dir = join(root, 'artifacts', 'rpc-benchmark');
const cases = ['new', 'mid', 'late', 'heavy'];
const sample = process.argv[3];
if (!sample) {
  mkdirSync(dir, { recursive: true });
  const bundle = join(dir, label + '.cjs');
  await build({
    stdin: {
      contents: `
        export { serve } from './native/rules/bridge';
        export { newGame, assertState, advance, execute, capacity, usableFormation } from './src/core/engine';
        export { archiveRows } from './src/core/archive';
        export { dungeons, dungeonBlock } from './src/core/arsenal';
        export { marchQuote } from './src/core/vip';
      `,
      resolveDir: root,
    },
    outfile: bundle,
    bundle: true,
    platform: 'node',
    format: 'cjs',
    target: 'node24',
  });
  const runs = [];
  for (const profile of cases) {
    const result = JSON.parse(
      execFileSync(
        process.execPath,
        ['--expose-gc', fileURLToPath(import.meta.url), label, profile],
        { encoding: 'utf8' },
      ),
    );
    runs.push(result);
    console.log(JSON.stringify(result));
    writeFileSync(
      join(dir, label + '.json'),
      JSON.stringify(
        {
          node: process.version,
          cpu: cpus()[0].model,
          cores: cpus().length,
          runs,
        },
        null,
        2,
      ),
    );
  }
} else {
  if (!cases.includes(sample)) throw Error('Unexpected profile');
  const {
    serve,
    newGame,
    assertState,
    advance,
    execute,
    capacity,
    archiveRows,
    dungeons,
    dungeonBlock,
    marchQuote,
    usableFormation,
  } = createRequire(import.meta.url)(join(dir, label + '.cjs'));
  const clock = 1800000000000;
  const fixture = newGame('bench', '规则基准', clock, 2601001);
  if (sample !== 'new') {
    const mid = sample === 'mid';
    for (const k of Object.keys(fixture.buildings)) fixture.buildings[k] = mid ? 35 : 120;
    for (const k of Object.keys(fixture.tech)) fixture.tech[k] = mid ? 20 : 99;
    fixture.industry = { version: 1, factory2: mid ? 32 : 118, refit: mid ? 31 : 115 };
    fixture.cleared = Array.from({ length: mid ? 100 : 550 }, (_, i) => i);
    fixture.arsenal.cleared = dungeons.slice(0, mid ? 20 : 280).map((d) => d.id);
    for (const k of Object.keys(fixture.wallet))
      fixture.wallet[k] = Math.floor(capacity(fixture) * 0.97);
    fixture.commander.leadership = mid ? 32 : 172;
    fixture.commander.prestige = mid ? 40000 : 1200000;
    fixture.formation = ['tank', 'tank', 'tank_destroyer', 'rocket', 'rocket', 'spg'].map((c) => {
      const unitId = c + (mid ? '_t4' : '_t7');
      fixture.createdUnits[unitId] = fixture.available[unitId] = 12000;
      return { unitId, count: mid ? 120 : 1000 };
    });
  }
  const reportCount = { new: 0, mid: 40, late: 90, heavy: 400 }[sample];
  // Independent training battles avoid including fixture-generation history in setup time.
  for (let i = 0; i < reportCount; i++) {
    const s = execute(
      { ...fixture, reports: [], seed: 2601001 + i },
      { type: 'battle', training: true, stage: sample === 'mid' ? 90 + (i % 20) : 550 + (i % 25) },
      clock,
      'test' + i,
    ).state;
    fixture.reports.unshift(s.reports[0]);
    fixture.sequence = s.sequence;
  }
  assertState(fixture);
  const temp = mkdtempSync(join(dir, 'isolated-'));
  const ready = join(temp, 'ready');
  writeFileSync(join(temp, 'active.json'), JSON.stringify({ id: 'bench' }));
  const encoded = JSON.stringify(fixture);
  for (const suffix of ['.json', '.backup']) writeFileSync(join(temp, 'bench' + suffix), encoded);
  const token = randomUUID();
  let time = clock;
  Date.now = () => time;
  const { store, server, shutdown } = await serve(temp, ready, token, process.pid);
  const url = 'http://127.0.0.1:' + JSON.parse(readFileSync(ready, 'utf8')).port + '/rpc';
  let viewToken = '';
  async function rpc(op) {
    const res = await fetch(url, {
      method: 'POST',
      headers: { Authorization: 'Bearer ' + token },
      body: JSON.stringify({ ...op, viewToken, compactEnemies: true }),
    });
    const buf = await res.arrayBuffer();
    const reply = JSON.parse(Buffer.from(buf).toString('utf8'));
    if (!reply.ok) throw Error(reply.error);
    viewToken = reply.viewToken ?? '';
    return buf.byteLength;
  }
  const bytes = (value) => Buffer.byteLength(JSON.stringify(value));
  async function measure(fn, n = 25, warmup = 5) {
    const times = [];
    let last;
    for (let i = -warmup; i < n; i++) {
      const t0 = performance.now();
      last = await fn();
      if (i >= 0) times.push(performance.now() - t0);
    }
    times.sort((a, b) => a - b);
    const percentile = (p) => +times[Math.ceil(p * n) - 1].toFixed(3);
    return {
      median: percentile(0.5),
      p95: percentile(0.95),
      ...(typeof last === 'number' ? { bytes: last } : {}),
    };
  }
  try {
    const boot = await measure(() => rpc({ op: 'boot' }), 1, 0);
    global.gc();
    const memoryBefore = process.memoryUsage();
    const result = {
      profile: sample,
      reportCount,
      events: fixture.reports.reduce((n, r) => n + r.events.length, 0),
      saveBytes: Buffer.byteLength(encoded),
      boot,
      memoryBefore,
    };
    const { state, info } = store.view();
    result.fullBytes = {
      state: bytes(state),
      reports: bytes(state.reports),
      info: bytes(info),
      archive: bytes(info.archive),
      unitStats: bytes(info.unitStats),
      march: bytes(info.marchQuotes),
      stages: bytes([info.stageStatus, info.dungeonStatus]),
    };
    const measurements = {
      advance: () => advance(store.state, time + 1000),
      validate: () => assertState(store.state),
      execute: () =>
        execute(store.state, { type: 'formation', slots: store.state.formation }, time, 'trial'),
      archive: () => archiveRows(store.state),
      map: () =>
        store.state.world.map((site) =>
          marchQuote(store.state, site, usableFormation(store.state)),
        ),
      dungeon: () => dungeons.map((d) => dungeonBlock(store.state, d)),
      view: () => store.view(),
      stringify: () => JSON.stringify({ state, info }),
      tick: () => {
        time += 1000;
        return rpc({ op: 'tick' });
      },
      command: () =>
        rpc({
          op: 'command',
          id: randomUUID(),
          command: { type: 'formation', slots: fixture.formation },
        }),
    };
    for (const [k, fn] of Object.entries(measurements)) result[k] = await measure(fn);
    global.gc();
    result.memoryAfter = process.memoryUsage();
    result.maxRssKiB = process.resourceUsage().maxRSS;
    console.log(JSON.stringify(result));
  } finally {
    shutdown();
    server.closeAllConnections();
    rmSync(temp, { recursive: true, force: true });
  }
}
