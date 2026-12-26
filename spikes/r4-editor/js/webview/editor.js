// Trang soạn thảo tối thiểu cho phương án WebView: Quill + Y.Text + cầu nối với app.
import Quill from 'quill';
import * as Y from 'yjs';
import { QuillBinding } from 'y-quill';

const doc = new Y.Doc();
const quill = new Quill('#editor', { modules: { toolbar: false } });
new QuillBinding(doc.getText('body'), quill);
const b64 = (u) => btoa(String.fromCharCode(...u));
doc.on('update', (u, origin) => { if (origin !== 'remote') window.Bridge?.postMessage(b64(u)); });
window.applyRemote = (s) => Y.applyUpdate(doc, Uint8Array.from(atob(s), (c) => c.charCodeAt(0)), 'remote');

// Chạy tay trên máy thật: ô tích "máy kia" chèn một dấu • mỗi giây ở đầu bài; "hoãn" giữ lại khi đang soạn.
const peer = new Y.Doc();
let composing = false;
const held = [];
const hold = () => document.getElementById('hold')?.checked;
quill.root.addEventListener('compositionstart', () => { composing = true; });
quill.root.addEventListener('compositionend', () => {
  composing = false;
  setTimeout(() => held.splice(0).forEach((s) => window.applyRemote(s)), 0);
});
setInterval(() => {
  if (!document.getElementById('remote')?.checked) return;
  Y.applyUpdate(peer, Y.encodeStateAsUpdate(doc, Y.encodeStateVector(peer)));
  const sv = Y.encodeStateVector(peer);
  peer.getText('body').insert(0, '•');
  const s = b64(Y.encodeStateAsUpdate(peer, sv));
  if (composing && hold()) held.push(s);
  else window.applyRemote(s);
}, 1000);
