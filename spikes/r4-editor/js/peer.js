// Một "máy" chạy Yjs JavaScript, điều khiển qua từng dòng JSON trên stdin (cho bộ so dart/bin/converge.dart).
import { createInterface } from 'node:readline';
import * as Y from 'yjs';
import { apply, applyFlat, canon, canonFlat } from './model.js';

const flat = process.argv.includes('--flat');

const docs = new Map();
const b64 = (u) => Buffer.from(u).toString('base64');
const un = (s) => new Uint8Array(Buffer.from(s, 'base64'));

for await (const line of createInterface({ input: process.stdin })) {
  const req = JSON.parse(line);
  let res = {};
  try {
    if (req.cmd === 'new') {
      const doc = new Y.Doc();
      doc.clientID = req.client;
      docs.set(req.doc, { doc, out: [] });
      doc.on('update', (u, origin) => { if (origin !== 'remote') docs.get(req.doc).out.push(b64(u)); });
    } else {
      const p = docs.get(req.doc);
      if (req.cmd === 'op') (flat ? applyFlat : apply)(p.doc, req.op);
      else if (req.cmd === 'canon') res = { canon: (flat ? canonFlat : canon)(p.doc) };
      else if (req.cmd === 'drain') res = { updates: p.out.splice(0) };
      else if (req.cmd === 'apply') Y.applyUpdate(p.doc, un(req.u), 'remote');
      else if (req.cmd === 'sv') res = { sv: b64(Y.encodeStateVector(p.doc)) };
      else if (req.cmd === 'diff') res = { u: b64(Y.encodeStateAsUpdate(p.doc, req.sv ? un(req.sv) : undefined)) };
      else if (req.cmd === 'merge') res = { u: b64(Y.mergeUpdates(req.us.map(un))) };
      else if (req.cmd === 'drop') docs.delete(req.doc);
    }
  } catch (e) {
    res = { error: String(e?.stack ?? e) };
  }
  process.stdout.write(`${JSON.stringify(res)}\n`);
}
