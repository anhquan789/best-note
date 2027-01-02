// Rules cho sự kiện/việc (CAS theo revision + lastBumps như ghi chú) và thẻ/mẫu/liên kết sự kiện–ghi chú (không revision, chỉ tem updatedAt/updatedBy) (Q160).
// Thân hợp lệ lấy từ permissions.json → docSync.matrixBodies (cùng nguồn với ma trận). Mỗi ca là một cách ghi sai mà Rules phải chặn.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, Timestamp, updateDoc } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';

const WID = 'w1';
const matrix = JSON.parse(readFileSync(new URL('../permissions.json', import.meta.url), 'utf8'));
const D = matrix.docSync;
const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');

let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-best-note-docs', firestore: { rules } });
});
after(async () => env.cleanup());

const dbOf = (uid) => env.authenticatedContext(uid).firestore();
const ref = (db, coll, id = 'd1') => doc(db, `workspaces/${WID}/${coll}/${id}`);
const fill = (b, uid) => Object.fromEntries(Object.entries(b).map(([k, v]) => [k, v === '$ts' ? serverTimestamp() : v === '$uid' ? uid : v]));

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `workspaces/${WID}`), { name: 'Studio' });
    for (const [uid, role] of [['owner1', 'owner'], ['editor1', 'editor'], ['viewer1', 'viewer']]) await setDoc(doc(db, `workspaces/${WID}/members/${uid}`), { role });
    for (const [coll, b] of Object.entries(D.matrixBodies)) await setDoc(ref(db, coll), { ...fill(b.seed, 'seed'), updatedAt: Timestamp.fromMillis(1000) });
  });
});

describe('khai báo docSync khớp Rules', () => {
  test('mọi trường được phép đều xuất hiện trong firestore.rules', () => {
    for (const [coll, fields] of Object.entries(D.fields)) for (const f of fields) assert.ok(rules.includes(`'${f}'`), `${coll}: thiếu trường ${f} trong Rules`);
  });
  test('mọi bộ sưu tập đồng bộ có khai báo trường và thân ma trận', () => {
    assert.deepEqual(Object.keys(D.fields).sort(), Object.keys(D.matrixBodies).sort());
  });
});

for (const coll of ['events', 'tasks']) {
  const B = D.matrixBodies[coll];
  describe(`${coll}: CAS theo revision + lastBumps`, () => {
    const create = (uid = 'editor1', over = {}) => ({ ...fill(B.create, uid), ...over });
    const upd = (uid = 'editor1', over = {}) => ({ ...fill(B.update, uid), ...over });
    test('hợp lệ: tạo revision = lastBumps; sửa +1 và nhảy đúng lastBumps', async () => {
      await assertSucceeds(setDoc(ref(dbOf('editor1'), coll, 'moi'), create()));
      await assertSucceeds(setDoc(ref(dbOf('editor1'), coll, 'moi2'), create('editor1', { revision: 2, lastBumps: 2 })));
      await assertSucceeds(updateDoc(ref(dbOf('editor1'), coll), upd()));
      await assertSucceeds(updateDoc(ref(dbOf('owner1'), coll), { ...upd('owner1'), revision: 7, lastBumps: 3 }));
    });
    for (const [label, over] of [
      ['revision khác lastBumps khi tạo', { revision: 5, lastBumps: 1 }],
      ['revision 0', { revision: 0, lastBumps: 0 }],
      ['lastBumps vượt trần', { revision: 101, lastBumps: 101 }],
      ['opIds quá 20', { opIds: Array.from({ length: 21 }, (_, i) => `o${i}`) }],
      ['updatedAt do máy khách đặt', { updatedAt: Timestamp.fromMillis(5000) }],
      ['người ghi giả', { updatedBy: 'owner1' }],
      ['trường lạ', { hack: 1 }],
      ['purged bật sẵn', { purged: true }],
    ]) test(`tạo bị chặn: ${label}`, async () => assertFails(setDoc(ref(dbOf('editor1'), coll, 'moi'), create('editor1', over))));
    for (const [label, over] of [
      ['giữ nguyên revision (trùng)', { revision: 3 }],
      ['lùi revision', { revision: 2 }],
      ['nhảy lớn hơn lastBumps', { revision: 9, lastBumps: 1 }],
      ['nhảy nhỏ hơn lastBumps', { revision: 4, lastBumps: 2 }],
      ['lastBumps = 0', { revision: 3, lastBumps: 0 }],
      ['opIds quá 20', { opIds: Array.from({ length: 21 }, (_, i) => `o${i}`) }],
      ['updatedAt giả', { updatedAt: Timestamp.fromMillis(5000) }],
      ['người ghi giả', { updatedBy: 'owner1' }],
      ['trường lạ', { hack: 1 }],
    ]) test(`sửa bị chặn: ${label}`, async () => assertFails(updateDoc(ref(dbOf('editor1'), coll), upd('editor1', over))));
    test('viewer và người ngoài không tạo/sửa được; thành viên đọc được, người ngoài không', async () => {
      await assertFails(setDoc(ref(dbOf('viewer1'), coll, 'moi'), create('viewer1')));
      await assertFails(updateDoc(ref(dbOf('viewer1'), coll), upd('viewer1')));
      await assertFails(setDoc(ref(dbOf('stranger'), coll, 'moi'), create('stranger')));
      await assertSucceeds(getDoc(ref(dbOf('viewer1'), coll)));
      await assertFails(getDoc(ref(dbOf('stranger'), coll)));
    });
    test('tombstone không sửa lại được; ghi đè cả tài liệu không đặt lại revision', async () => {
      await assertFails(setDoc(ref(dbOf('editor1'), coll), create()));
      await env.withSecurityRulesDisabled(async (ctx) => updateDoc(ref(ctx.firestore(), coll), { purged: true }));
      await assertFails(updateDoc(ref(dbOf('editor1'), coll), upd()));
    });
    test('xóa cứng chỉ cho tombstone', async () => {
      await assertFails(deleteDoc(ref(dbOf('editor1'), coll)));
      await env.withSecurityRulesDisabled(async (ctx) => updateDoc(ref(ctx.firestore(), coll), { purged: true }));
      await assertFails(deleteDoc(ref(dbOf('viewer1'), coll)));
      await assertSucceeds(deleteDoc(ref(dbOf('editor1'), coll)));
    });
  });
}

for (const coll of ['tags', 'templates', 'eventNotes']) {
  const B = D.matrixBodies[coll];
  describe(`${coll}: không revision, tem updatedAt/updatedBy`, () => {
    const create = (uid = 'editor1', over = {}) => ({ ...fill(B.create, uid), ...over });
    test('hợp lệ: editor tạo và sửa một phần', async () => {
      await assertSucceeds(setDoc(ref(dbOf('editor1'), coll, 'moi'), create()));
      await assertSucceeds(updateDoc(ref(dbOf('editor1'), coll), fill(B.update, 'editor1')));
    });
    for (const [label, over] of [
      ['updatedAt do máy khách đặt', { updatedAt: Timestamp.fromMillis(5000) }],
      ['người ghi giả', { updatedBy: 'owner1' }],
      ['trường lạ', { isAdmin: true }],
      ['purged bật sẵn khi tạo', { purged: true }],
    ]) test(`tạo bị chặn: ${label}`, async () => assertFails(setDoc(ref(dbOf('editor1'), coll, 'moi'), create('editor1', over))));
    test('sửa bị chặn: không tem, tem giả, trường lạ', async () => {
      const u = fill(B.update, 'editor1');
      const { updatedAt, ...noStamp } = u;
      await assertFails(updateDoc(ref(dbOf('editor1'), coll), noStamp));
      await assertFails(updateDoc(ref(dbOf('editor1'), coll), { ...u, updatedBy: 'owner1' }));
      await assertFails(updateDoc(ref(dbOf('editor1'), coll), { ...u, hack: 1 }));
    });
    test('viewer và người ngoài không ghi được; thành viên đọc được', async () => {
      await assertFails(setDoc(ref(dbOf('viewer1'), coll, 'moi'), create('viewer1')));
      await assertFails(setDoc(ref(dbOf('stranger'), coll, 'moi'), create('stranger')));
      await assertSucceeds(getDoc(ref(dbOf('viewer1'), coll)));
      await assertFails(getDoc(ref(dbOf('stranger'), coll)));
    });
    test('tombstone: đặt purged hợp lệ; xóa cứng chỉ khi đã purged', async () => {
      await assertFails(deleteDoc(ref(dbOf('editor1'), coll)));
      await assertSucceeds(updateDoc(ref(dbOf('editor1'), coll), { purged: true, updatedAt: serverTimestamp(), updatedBy: 'editor1' }));
      await assertFails(deleteDoc(ref(dbOf('viewer1'), coll)));
      await assertSucceeds(deleteDoc(ref(dbOf('editor1'), coll)));
    });
  });
}

describe('bộ sưu tập lạ vẫn bị chặn và folders giữ quy tắc cũ', () => {
  test('secrets không ghi được dù là owner; folders ghi được bởi editor', async () => {
    await assertFails(setDoc(ref(dbOf('owner1'), 'secrets', 's1'), { x: 1 }));
    await assertSucceeds(setDoc(ref(dbOf('editor1'), 'folders', 'f1'), { name: 'x' }));
  });
});
