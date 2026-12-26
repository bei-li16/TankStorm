// Measure the bytes in completed atomic file replacements, excluding sockets and
// OS metadata. The store and filesystem calls are those in each shipped package.
import { mkdtempSync, mkdirSync, readFileSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { createRequire } from 'node:module';
import { strict as assert } from 'node:assert';

const require = createRequire(import.meta.url);
const [archive, ...builds] = process.argv.slice(2);
if (!archive || !builds.length) throw Error('Specify archive.json and release directory paths');
const fixture = readFileSync(resolve(archive), 'utf8');
const clock = JSON.parse(fixture).state.now;
const temp = resolve(import.meta.dirname, '../../../artifacts/writes');
mkdirSync(temp, { recursive: true });
const originalTime = Date.now;
for (const folder of builds) {
  const { NativeStore } = require(join(resolve(folder), 'rules', 'bridge.cjs'));
  let now = clock;
  const root = mkdtempSync(join(temp, 'store-'));
  const store = new NativeStore(root);
  const writes = [];
  const atomic = store.atomic.bind(store);
  store.atomic = (path, content) => {
    atomic(path, content);
    writes.push(statSync(path).size);
  };
  const result = {};
  function log(label) {
    result[label] = { commits: writes.length, bytes: writes.reduce((a, b) => a + b, 0) };
    writes.length = 0;
  }
  try {
    Date.now = () => now;
    store.boot();
    await store.handle({ op: 'import', text: fixture });
    assert.equal(store.state.reports.length, 400);
    writes.length = 0;
    for (let i = 0; i < 60; i++) {
      now += 1000;
      store.tick();
    }
    log('60 ticks');
    const command = {
      op: 'command',
      command: { type: 'formation', slots: store.state.formation },
      id: 'same-formation',
    };
    await store.handle(command);
    log('save');
    await store.handle(command);
    log('retry');
    assert.equal(store.state.reports.length, 400);
    console.log(folder, JSON.stringify(result));
  } finally {
    store.close();
    Date.now = originalTime;
  }
}
