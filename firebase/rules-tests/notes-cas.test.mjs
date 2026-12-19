// Rules CAS cho ghi chú (SYNC-DESIGN §1.4, Q158): revision mới = revision cũ + lastBumps (1..100), opIds <= 20, updatedAt do máy chủ, người ghi là chính mình.
// Mỗi ca là một cách ghi sai mà Rules phải chặn; ca đầu là đường đi hợp lệ.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, Timestamp, updateDoc } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';

const WID = 'w1';
const matrix = JSON.parse(readFileSync(new URL('../permissions.json', import.meta.url), 'utf8'));
const N = matrix.noteSync;

let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-best-note-notes', firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') } });
});
after(async () => env.cleanup());

const dbOf = (uid) => env.authenticatedContext(uid).firestore();
const ref = (db, id = 'n1') => doc(db, `workspaces/${WID}/notes/${id}`);
const full = (over = {}) => ({
  title: 'Họp', folderId: '', blocks: [{ id: 'b1', kind: 'paragraph', text: 'x', done: false }], format: 'blocksV1',
  revision: 3, lastBumps: 1, opIds: ['o1'], updatedAt: serverTimestamp(), updatedBy: 'editor1', purged: false, trashedAt: null, ...over,
});
const newDoc = (over = {}) => full({ revision: 1, lastBumps: 1, ...over });

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `workspaces/${WID}`), { name: 'Studio' });
    for (const [uid, role] of [['owner1', 'owner'], ['editor1', 'editor'], ['viewer1', 'viewer']]) await setDoc(doc(db, `workspaces/${WID}/members/${uid}`), { role });
    await setDoc(doc(db, `workspaces/${WID}/notes/n1`), { ...full(), updatedAt: Timestamp.fromMillis(1000) });
  });
});

describe('khai báo noteSync trong ma trận', () => {
  test('hằng số dùng chung với Rules', () => {
    assert.equal(N.maxBumps, 100);
    assert.equal(N.maxOpIds, 20);
    assert.equal(N.format, 'blocksV1');
    const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');
    assert.ok(rules.includes(`<= ${N.maxBumps}`));
    assert.ok(rules.includes(`<= ${N.maxOpIds}`));
    assert.ok(rules.includes(`'${N.format}'`));
    for (const f of N.fields) assert.ok(rules.includes(`'${f}'`), `thiếu trường ${f}`);
  });
});

describe('tạo ghi chú', () => {
  test('hợp lệ: editor tạo với revision = lastBumps', async () => {
    await assertSucceeds(setDoc(ref(dbOf('editor1'), 'n2'), newDoc()));
    await assertSucceeds(setDoc(ref(dbOf('editor1'), 'n3'), newDoc({ revision: 2, lastBumps: 2 })));
  });
  for (const [label, over] of [
    ['revision khác lastBumps', { revision: 5, lastBumps: 1 }],
    ['revision 0', { revision: 0, lastBumps: 0 }],
    ['lastBumps vượt trần', { revision: 101, lastBumps: 101 }],
    ['lastBumps âm', { revision: -1, lastBumps: -1 }],
    ['revision không phải số nguyên', { revision: 1.5, lastBumps: 1 }],
    ['opIds quá 20', { opIds: Array.from({ length: 21 }, (_, i) => `o${i}`) }],
    ['opIds không phải mảng', { opIds: 'o1' }],
    ['updatedAt do máy khách đặt', { updatedAt: Timestamp.fromMillis(5000) }],
    ['người ghi là người khác', { updatedBy: 'owner1' }],
    ['trường lạ', { isAdmin: true }],
    ['định dạng lạ', { format: 'evil' }],
    ['purged bật sẵn', { purged: true }],
    ['tiêu đề không phải chuỗi', { title: 7 }],
    ['khối không phải mảng', { blocks: 'x' }],
  ]) {
    test(`bị chặn: ${label}`, async () => assertFails(setDoc(ref(dbOf('editor1'), 'n2'), newDoc(over))));
  }
  test('viewer và người ngoài không tạo được', async () => {
    await assertFails(setDoc(ref(dbOf('viewer1'), 'n2'), newDoc({ updatedBy: 'viewer1' })));
    await assertFails(setDoc(ref(dbOf('stranger'), 'n2'), newDoc({ updatedBy: 'stranger' })));
  });
});

describe('sửa ghi chú (so sánh-và-đặt)', () => {
  const upd = (over = {}) => ({ title: 'Mới', revision: 4, lastBumps: 1, opIds: ['o1', 'o2'], updatedAt: serverTimestamp(), updatedBy: 'editor1', ...over });
  test('hợp lệ: +1, và bước nhảy đúng bằng lastBumps', async () => {
    await assertSucceeds(updateDoc(ref(dbOf('editor1')), upd()));
    await assertSucceeds(updateDoc(ref(dbOf('owner1')), upd({ revision: 7, lastBumps: 3, updatedBy: 'owner1' })));
  });
  for (const [label, over] of [
    ['giữ nguyên revision (trùng)', { revision: 3 }],
    ['lùi revision', { revision: 2 }],
    ['nhảy lớn hơn lastBumps', { revision: 9, lastBumps: 1 }],
    ['nhảy nhỏ hơn lastBumps', { revision: 4, lastBumps: 2 }],
    ['lastBumps = 0', { revision: 3, lastBumps: 0 }],
    ['lastBumps vượt trần', { revision: 104, lastBumps: 101 }],
    ['opIds quá 20', { opIds: Array.from({ length: 21 }, (_, i) => `o${i}`) }],
    ['updatedAt giả', { updatedAt: Timestamp.fromMillis(5000) }],
    ['không đặt updatedAt', { updatedAt: undefined }],
    ['người ghi giả', { updatedBy: 'owner1' }],
    ['trường lạ', { hack: 1 }],
    ['format lạ', { format: 'x' }],
  ]) {
    test(`bị chặn: ${label}`, async () => {
      const body = upd(over);
      for (const k of Object.keys(body)) if (body[k] === undefined) delete body[k];
      await assertFails(updateDoc(ref(dbOf('editor1')), body));
    });
  }
  test('viewer và người ngoài không sửa được', async () => {
    await assertFails(updateDoc(ref(dbOf('viewer1')), upd({ updatedBy: 'viewer1' })));
    await assertFails(updateDoc(ref(dbOf('stranger')), upd({ updatedBy: 'stranger' })));
  });
  test('ghi chú đã bị xóa hẳn (tombstone) không sửa lại được', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => updateDoc(ref(ctx.firestore()), { purged: true }));
    await assertFails(updateDoc(ref(dbOf('editor1')), upd()));
  });
  test('không bỏ cờ purged hay đặt lại revision thấp bằng cách ghi đè cả tài liệu', async () => {
    await assertFails(setDoc(ref(dbOf('editor1')), newDoc()));
  });
  test('thành viên đọc được, người ngoài không', async () => {
    await assertSucceeds(getDoc(ref(dbOf('viewer1'))));
    await assertFails(getDoc(ref(dbOf('stranger'))));
  });
  test('không xóa cứng ghi chú còn sống (chỉ tombstone); viewer/người ngoài không xóa được gì', async () => {
    await assertFails(deleteDoc(ref(dbOf('editor1'))));
    await assertFails(deleteDoc(ref(dbOf('owner1'))));
    await assertFails(deleteDoc(ref(dbOf('viewer1'))));
  });
  test('dọn tombstone: editor xóa cứng được tài liệu đã purged; viewer và người ngoài thì không', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => updateDoc(ref(ctx.firestore()), { purged: true }));
    await assertFails(deleteDoc(ref(dbOf('viewer1'))));
    await assertFails(deleteDoc(ref(dbOf('stranger'))));
    await assertSucceeds(deleteDoc(ref(dbOf('editor1'))));
  });
});
