// Cỡ bản cập nhật và thời gian áp, Yjs JavaScript (cũng là lõi của phương án WebView).
import { performance } from 'node:perf_hooks';
import * as Y from 'yjs';
import { apply } from './model.js';
import { scenario } from './scenario.js';

const doc = new Y.Doc();
doc.clientID = 1;
const updates = [];
doc.on('update', (u) => updates.push(u));
apply(doc, { t: 'addBlock', at: 0, id: 'x', text: '' });
const vectors = [];
const t0 = performance.now();
for (const op of scenario()) {
  vectors.push(Y.encodeStateVector(doc));
  apply(doc, op);
}
const localMs = performance.now() - t0;
const keys = updates.slice(1);
const batch = Y.encodeStateAsUpdate(doc, vectors[vectors.length - 10]);
const state = Y.encodeStateAsUpdate(doc);
const merged = Y.mergeUpdates(updates.slice(-10));
const median = (xs) => [...xs].sort((a, b) => a - b)[Math.floor(xs.length / 2)];
const timed = (fn) => median(Array.from({ length: 5 }, () => { const s = performance.now(); fn(); return performance.now() - s; }));
const replayMs = timed(() => { const d = new Y.Doc(); for (const u of updates) Y.applyUpdate(d, u); });
const loadMs = timed(() => Y.applyUpdate(new Y.Doc(), state));
const out = {
  engine: 'yjs 13.6.33 (node)', ops: keys.length,
  bytesPerKey: +(keys.reduce((a, u) => a + u.length, 0) / keys.length).toFixed(1),
  batch10Bytes: batch.length, merged10Bytes: merged.length, stateBytes: state.length,
  localUsPerOp: +((localMs * 1000) / keys.length).toFixed(1),
  replayMs: +replayMs.toFixed(1), loadStateMs: +loadMs.toFixed(2),
};
console.log(JSON.stringify(out));
