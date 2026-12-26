import { afterEach, describe, expect, it, vi } from 'vitest';
import { deepStrictEqual } from 'node:assert';
import { mkdirSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { NativeStore } from '../native/rules/bridge';
import { ViewChannel } from '../native/rules/projection';
import { advance, assertState, execute } from '../src/core/engine';
import { parseSave, exportSave } from '../src/core/storage';

const opened: NativeStore[] = [];
function make() {
  vi.useFakeTimers();
  vi.setSystemTime(1800000000000);
  mkdirSync('artifacts', { recursive: true });
  const s = new NativeStore(mkdtempSync(join('artifacts', 'rpc-test-')));
  opened.push(s);
  return s;
}
afterEach(() => {
  for (const store of opened.splice(0)) {
    store.close();
    rmSync(store.root, { recursive: true, force: true });
  }
  vi.restoreAllMocks();
  vi.useRealTimers();
});

const wire = (x: unknown) => JSON.parse(JSON.stringify(x));
describe('native polling and durable state', () => {
  it('replaces a nested field wholesale and falls back to full views when top-level keys disappear', () => {
    const ch = new ViewChannel();
    const before = { state: { id: 'a', jobs: { production: 7 } }, info: { savedAt: 1 } };
    const after = { state: { id: 'a', jobs: {} }, info: { savedAt: 1 } };
    const token = wire(ch.encode(before, '', false)).viewToken;
    const patch = wire(ch.encode(after, token, false));
    expect(patch).toMatchObject({ patch: true, state: { jobs: {} }, info: {} });
    expect(patch.state.jobs).toEqual({});
    const removed = wire(ch.encode({ state: { id: 'a' }, info: {} }, patch.viewToken, false));
    expect(removed.patch).toBeUndefined();
    expect(removed.state).not.toHaveProperty('jobs');
    expect(wire(new ViewChannel().encode(before, removed.viewToken, false)).patch).toBeUndefined();
  });
  it('preserves both serialized ledgers on restart, cancellation, failed commit and same-id replay replacement', async () => {
    const store = make();
    store.boot();
    const battle = (stage: number) =>
      store.handle({ op: 'command', command: { type: 'battle', stage, training: true } });
    const first = await battle(2);
    const id = store.state.id;
    await store.handle({
      op: 'command',
      command: { type: 'produce', unitId: 'tank_t1', count: 1 },
    });
    await store.handle({ op: 'command', command: { type: 'cancel', kind: 'production' } });
    const read = (suffix = '.json') => JSON.parse(readFileSync(store.path(id, suffix), 'utf8'));
    deepStrictEqual(read(), wire(store.state));
    expect(read('.backup').jobs.production.total).toBe(1);
    const save = store.atomic.bind(store);
    const simulate = vi.spyOn(store, 'atomic').mockImplementation((path, data) => {
      if (path === store.path(id)) throw Error('模拟写入失败');
      save(path, data);
    });
    await expect(battle(3)).rejects.toThrow('模拟写入失败');
    deepStrictEqual(read(), wire(store.state));
    simulate.mockRestore();
    const changed = structuredClone(store.state);
    changed.reports[0].title = '另一份存档中的同号报告';
    await store.handle({ op: 'import', text: await exportSave(changed) });
    expect(store.state.reports[0].id).toBe(first.report.id);
    expect(store.state.reports[0].title).not.toBe(first.report.title);
    store.close();
    const reopened = new NativeStore(store.root);
    try {
      reopened.boot();
      expect(reopened.state.reports[0].title).toBe(changed.reports[0].title);
      reopened.load(id);
      expect(reopened.state.reports[0].title).toBe(first.report.title);
      expect(reopened.state.reports[0].events).toEqual(first.report.events);
    } finally {
      reopened.close();
    }
  });
  it('does not clobber the pre-command backup on a receipt replay', async () => {
    const store = make();
    store.boot();
    const before = store.state.nickname;
    const req = { op: 'command', id: 'same', command: { type: 'rename', nickname: '第二基地' } };
    await store.handle(req);
    const backup = store.path(store.state.id, '.backup');
    const previous = readFileSync(backup, 'utf8');
    await store.handle(req);
    expect(readFileSync(backup, 'utf8') === previous).toBe(true);
    await store.handle({ op: 'restore' });
    expect(store.state.nickname).toBe(before);
  });
  it('replays the original preset receipt without resolving a removed or reused slot', async () => {
    const store = make();
    store.boot();
    const edit = (command: object) => store.handle({ op: 'command', command });
    await edit({ type: 'presetSave', name: '旧预设' });
    const req = {
      op: 'command',
      id: 'load-preset',
      command: { type: 'presetLoad', index: 0 },
    };
    const first = await store.handle(req);
    expect(first.presetLoad.name).toBe('旧预设');
    const retry = async () => {
      const previous = store.state;
      const replay = await store.handle(req);
      expect(replay.message).toBe(first.message);
      expect(replay.presetLoad).toBeUndefined();
      expect(store.state).toBe(previous);
    };
    await edit({ type: 'presetDelete', index: 0 });
    await retry();
    await edit({ type: 'presetSave', name: '替代预设' });
    await retry();
  });
  it('rejects stale requests after a lost switch response while permitting resync and legacy calls', async () => {
    const store = make();
    const initial = await store.handle({ op: 'boot', viewToken: '' });
    const stale = { expectedSaveId: initial.state.id, viewToken: initial.viewToken };
    await store.handle({ op: 'new', nickname: '新基地', ...stale }); // Response lost.
    const current = store.state;
    const request = { op: 'command', id: 'edit', command: { type: 'rename', nickname: '改名' } };
    for (const op of [
      request,
      { op: 'restore' },
      { op: 'save' },
      { op: 'load', id: initial.state.id },
    ])
      await expect(store.handle({ ...op, ...stale })).rejects.toThrow('存档已切换');
    expect(store.state).toBe(current);
    const sync = await store.handle({ op: 'tick', ...stale });
    expect(sync.patch).toBeUndefined();
    expect(sync.state.id).toBe(current.id);
    expect(sync.state.nickname).toBe('新基地');
    await store.handle({ op: 'list', ...stale });
    await store.handle({ op: 'boot', ...stale });
    await store.handle({ ...request, expectedSaveId: current.id });
    expect(store.state.nickname).toBe('改名');
    await store.handle({ op: 'load', id: initial.state.id });
    expect(store.state.id).toBe(initial.state.id);
  });
  it('reconstructs the same full view on page changes, timers, actions and lost responses', async () => {
    const store = make();
    let token = '',
      state: any,
      info: any;
    async function send(op: string, params: Record<string, unknown> = {}, patch = true) {
      const reply = wire(await store.handle({ op, viewToken: token, ...params }));
      expect(!!reply.patch).toBe(patch);
      expect(reply.viewToken).toBeTruthy();
      state = reply.patch ? { ...state, ...reply.state } : reply.state;
      info = reply.patch ? { ...info, ...reply.info } : reply.info;
      token = reply.viewToken;
      const full = wire(store.view(Number(params.prestigePage ?? 0)));
      deepStrictEqual(state, full.state);
      deepStrictEqual(info, full.info);
      return reply;
    }
    await send('boot', {}, false);
    const originalId = state.id;
    vi.advanceTimersByTime(1000);
    const tick = await send('tick');
    expect(tick.state).not.toHaveProperty('world');
    expect(tick.info).not.toHaveProperty('archive');
    expect(tick.info).not.toHaveProperty('stageStatus');
    await send('tick', { prestigePage: 3 });
    await send('command', { command: { type: 'produce', unitId: 'tank_t1', count: 1 } });
    await send('command', { command: { type: 'cancel', kind: 'production' } });
    expect(state.jobs).toEqual({});
    await send('command', { command: { type: 'battle', stage: 1, training: true } });
    expect(state.reports[0]).not.toHaveProperty('events');
    const replay = await send('report', { id: state.reports[0].id });
    expect(replay.report.events.length).toBeGreaterThan(0);
    await send('command', { command: { type: 'march', mission: 'gather', targetId: 'site-0' } });
    vi.advanceTimersByTime(30000);
    await send('tick');
    await send('command', { command: { type: 'rest', minutes: 480 } });
    expect(state.expeditionLog).toHaveLength(1);
    await store.handle({ op: 'tick', viewToken: token });
    await send('tick', {}, false);
    await send('copy', { nickname: '副本' }, false);
    await send('new', {}, false);
    expect(state.expeditionLog).toBeUndefined();
    await send('load', { id: originalId }, false);
    await send('restore', {}, false);
    await send('import', { text: await exportSave(store.state) }, false);
    const legacy = wire(await store.handle({ op: 'tick' }));
    expect(legacy.patch).toBeUndefined();
    expect(legacy.state).toEqual(wire(store.view().state));
  });
  it('round trips every compact enemy army without altering combat attributes', async () => {
    const store = make();
    const plain = wire(await store.handle({ op: 'boot' }));
    const compact = wire(await store.handle({ op: 'boot', compactEnemies: true }));
    expect(JSON.stringify(compact.catalog).length).toBeLessThan(
      JSON.stringify(plain.catalog).length,
    );
    for (const list of [compact.catalog.stages, compact.catalog.dungeons])
      for (const level of list)
        level.enemy.army = level.enemy.army.map(([k, slot, count, totalHp]: number[]) => ({
          ...compact.catalog.enemyProfiles[k],
          slot,
          count,
          totalHp,
        }));
    delete compact.catalog.enemyProfiles;
    deepStrictEqual(compact.catalog, plain.catalog);
  });
  it('keeps old and new battles immutable across native transactions while imported edits are checked', async () => {
    const store = make();
    store.boot();
    await store.handle({ op: 'command', command: { type: 'battle', stage: 10, training: true } });
    const report = store.state.reports[0];
    expect(Object.isFrozen(report.events[0])).toBe(true);
    await store.handle({ op: 'tick' });
    expect(store.state.reports[0]).toBe(report);
    const first = store.state;
    const invalid = structuredClone(first);
    invalid.reports[0].events[0].damage = -1;
    expect(() => assertState(invalid)).toThrow();
    expect(() =>
      execute(invalid, { type: 'rename', nickname: '坏档' }, invalid.now, 'broken'),
    ).toThrow();
    const restored = await parseSave(await exportSave(first));
    const mutable = advance(restored, restored.now + 1000);
    deepStrictEqual(mutable.reports, restored.reports);
    for (const field of [
      'initial',
      'final',
      'actions',
      'events',
      'casualties',
      'tactics',
      'rewards',
    ] as const)
      expect(mutable.reports[0][field]).not.toBe(restored.reports[0][field]);
    mutable.reports[0].events[0].damage = -1;
    assertState(restored);
    expect(() => assertState(mutable)).toThrow();
    const at = first.now + 30000;
    const step = advance(advance(first, at - 10000), at);
    const all = advance(first, at);
    expect({ ...step, revision: all.revision }).toEqual(all);
  });
});
