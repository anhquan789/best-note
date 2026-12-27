// Phương án 4: lõi Yjs chạy trong bộ máy JS nhúng (QuickJS/JavaScriptCore), không có giao diện web.
// Cùng giao thức với peer.js nhưng gọi thẳng: globalThis.r4(jsonYêuCầu) → jsonTrảLời.
import './embed_polyfill.js';
import * as Y from 'yjs';
import { apply, canon } from './model.js';

const docs = new Map();
const b64 = (u) => { let s = ''; for (let i = 0; i < u.length; i++) s += String.fromCharCode(u[i]); return btoa(s); };
const un = (t) => { const s = atob(t); const u = new Uint8Array(s.length); for (let i = 0; i < s.length; i++) u[i] = s.charCodeAt(i); return u; };

globalThis.r4 = (json) => {
  const req = JSON.parse(json);
  let res = {};
  try {
    if (req.cmd === 'new') {
      const doc = new Y.Doc();
      doc.clientID = req.client;
      docs.set(req.doc, { doc, out: [] });
      doc.on('update', (u, origin) => { if (origin !== 'remote') docs.get(req.doc).out.push(b64(u)); });
    } else {
      const p = docs.get(req.doc);
      if (req.cmd === 'op') apply(p.doc, req.op);
      else if (req.cmd === 'canon') res = { canon: canon(p.doc) };
      else if (req.cmd === 'drain') res = { updates: p.out.splice(0) };
      else if (req.cmd === 'apply') Y.applyUpdate(p.doc, un(req.u), 'remote');
      else if (req.cmd === 'sv') res = { sv: b64(Y.encodeStateVector(p.doc)) };
      else if (req.cmd === 'diff') res = { u: b64(Y.encodeStateAsUpdate(p.doc, req.sv ? un(req.sv) : undefined)) };
      else if (req.cmd === 'drop') docs.delete(req.doc);
    }
  } catch (e) {
    res = { error: `${e}\n${e && e.stack}` };
  }
  return JSON.stringify(res);
};
