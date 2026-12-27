// Cùng mô hình với dart/lib/model.dart: mảng "blocks" các map {id, done, text: Y.Text}.
import * as Y from 'yjs';

export const blocksOf = (doc) => doc.getArray('blocks');

export function apply(doc, op) {
  const blocks = blocksOf(doc);
  doc.transact(() => {
    switch (op.t) {
      case 'addBlock': {
        const m = new Y.Map();
        m.set('id', op.id);
        m.set('done', false);
        const text = new Y.Text();
        m.set('text', text);
        blocks.insert(Math.min(op.at, blocks.length), [m]);
        text.insert(0, op.text);
        break;
      }
      case 'delBlock': blocks.delete(op.at, 1); break;
      case 'ins': blocks.get(op.b).get('text').insert(op.at, op.s); break;
      case 'del': blocks.get(op.b).get('text').delete(op.at, op.n); break;
      case 'fmt': blocks.get(op.b).get('text').format(op.at, op.n, { bold: true }); break;
      case 'done': blocks.get(op.b).set('done', op.v); break;
      default: throw new Error(`op lạ ${op.t}`);
    }
  });
}

/** Dạng chuẩn để so hai máy: chữ, định dạng đậm theo từng đoạn, cờ xong. */
export function canon(doc) {
  return blocksOf(doc).toArray().map((m) => {
    const runs = [];
    for (const d of m.get('text').toDelta()) {
      const bold = d.attributes?.bold ? 1 : 0;
      const last = runs[runs.length - 1];
      if (last && last[1] === bold) last[0] += d.insert;
      else runs.push([d.insert, bold]);
    }
    return { id: m.get('id'), done: m.get('done'), runs };
  });
}

// ---- Mô hình PHẲNG (cho y_crdt 0.2.0: không lồng được Y.Text trong Y.Map): mảng id ở gốc "ids",
// chữ mỗi khối là Y.Text gốc "t:<id>", cờ xong ở map gốc "done".
export function applyFlat(doc, op) {
  const ids = doc.getArray('ids');
  const text = (b) => doc.getText(`t:${ids.get(b)}`);
  doc.transact(() => {
    switch (op.t) {
      case 'addBlock':
        ids.insert(Math.min(op.at, ids.length), [op.id]);
        doc.getText(`t:${op.id}`).insert(0, op.text);
        break;
      case 'delBlock': ids.delete(op.at, 1); break;
      case 'ins': text(op.b).insert(op.at, op.s); break;
      case 'del': text(op.b).delete(op.at, op.n); break;
      case 'fmt': text(op.b).format(op.at, op.n, { bold: true }); break;
      case 'done': doc.getMap('done').set(ids.get(op.b), op.v); break;
      default: throw new Error(`op lạ ${op.t}`);
    }
  });
}

export function canonFlat(doc) {
  return doc.getArray('ids').toArray().map((id) => {
    const runs = [];
    for (const d of doc.getText(`t:${id}`).toDelta()) {
      const bold = d.attributes?.bold ? 1 : 0;
      const last = runs[runs.length - 1];
      if (last && last[1] === bold) last[0] += d.insert;
      else runs.push([d.insert, bold]);
    }
    return { id, done: doc.getMap('done').get(id) ?? false, runs };
  });
}
