import { randomUUID } from 'node:crypto';
import type { ArmyStack, GameState } from '../../src/core/types';
import { archiveRows } from '../../src/core/archive';
import { transportStatus } from '../../src/core/overview';

// Only one acknowledged base is needed. If the client loses a response or reconnects
// it sends an older token, so it automatically receives a complete replacement.
type Fields = Record<string, unknown>;
type View = { state: Fields; info: Fields };
type Fingerprints = Record<string, string>;

function compare(fields: Fields, previous?: Fingerprints, stable?: Set<unknown>) {
  const signatures: Fingerprints = Object.create(null);
  const changed: Fields = Object.create(null);
  for (const key of Object.keys(fields)) {
    const value = fields[key];
    if (value === undefined) continue; // JSON omits the key entirely.
    // Very large arrays cached by ArchiveProjection have immutable dependencies.
    const signature = previous && stable?.has(value) ? previous[key] : JSON.stringify(value);
    signatures[key] = signature;
    if (signature !== previous?.[key]) changed[key] = value;
  }
  const removed = previous && Object.keys(previous).some((k) => !(k in signatures));
  return { signatures, changed, removed };
}

export class ViewChannel {
  private previous?: {
    token: string;
    id: unknown;
    state: Fingerprints;
    info: Fingerprints;
    reports: unknown;
    archive: unknown;
  };
  encode(view: View, token: unknown, reset: boolean) {
    if (typeof token !== 'string') {
      this.previous = undefined;
      return view;
    }
    const base =
      !reset && token && token === this.previous?.token && this.previous.id === view.state.id
        ? this.previous
        : undefined;
    const stable = base && new Set([base.reports, base.archive]);
    const state = compare(view.state, base?.state, stable);
    const info = compare(view.info, base?.info, stable);
    const viewToken = randomUUID();
    this.previous = {
      token: viewToken,
      id: view.state.id,
      state: state.signatures,
      info: info.signatures,
      reports: view.state.reports,
      archive: view.info.archive,
    };
    if (!base || state.removed || info.removed) return { ...view, viewToken };
    // Replace changed top-level fields in their entirety, including nested deletions.
    return { ...view, state: state.changed, info: info.changed, patch: true, viewToken };
  }
}

function projectHistory(s: GameState) {
  const shipments = new Map(
    s.reports.filter((r) => r.mode === 'world').map((r) => [r.id, transportStatus(s, r)]),
  );
  return {
    reports: s.reports.map((report) => {
      const { events, initial, final, actions, ...r } = report;
      return { ...r, transport: shipments.get(report.id) ?? transportStatus(s, report) };
    }),
    archive: archiveRows(s).map((r) =>
      r.mode === 'world' ? { ...r, transport: shipments.get(r.id) } : r,
    ),
  };
}

export class ArchiveProjection {
  private previous?: {
    reports: GameState['reports'];
    transport: string;
    value: ReturnType<typeof projectHistory>;
  };
  project(s: GameState) {
    if (s.reports.some((r) => !Object.isFrozen(r))) {
      this.previous = undefined;
      return projectHistory(s);
    }
    const transport =
      s.expeditionLog?.length || s.reports.some((r) => r.mode === 'world')
        ? JSON.stringify([
            s.expeditionLog,
            s.marches.map((m) => [m.id, m.targetId, m.phase, m.cargo]),
            s.world.map((t) => [t.id, t.kind, t.name, t.x, t.y]),
          ])
        : '';
    const prev = this.previous;
    if (
      prev &&
      prev.transport === transport &&
      prev.reports.length === s.reports.length &&
      s.reports.every((r, i) => r === prev.reports[i])
    )
      return prev.value;
    const value = projectHistory(s);
    this.previous = { reports: s.reports.slice(), value, transport };
    return value;
  }
}

// Stage enemies repeat the same vehicle attributes thousands of times. Only
// the slot, unit count and total HP belong to an individual formation row.
export class EnemyProfiles {
  readonly profiles: Omit<ArmyStack, 'slot' | 'count' | 'totalHp'>[] = [];
  private indices = new Map<string, number>();
  encode(army: ArmyStack[]) {
    return army.map(({ slot, count, totalHp, ...profile }) => {
      const signature = JSON.stringify(profile);
      let index = this.indices.get(signature);
      if (index === undefined) {
        index = this.profiles.length;
        this.profiles.push(profile);
        this.indices.set(signature, index);
      }
      return [index, slot, count, totalHp];
    });
  }
}
