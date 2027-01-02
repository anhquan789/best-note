// Q201 (docs/R4-DESIGN.md mục 5): bình luận và phiên bản dưới ghi chú. Giới hạn lấy từ ../permissions.json → noteChildren.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { Timestamp, deleteDoc, deleteField, doc, getDoc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';

const matrix = JSON.parse(readFileSync(new URL('../permissions.json', import.meta.url), 'utf8'));
const L = matrix.noteChildren;
const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');

let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-best-note-comments', firestore: { rules } });
});
after(async () => env.cleanup());

const admin = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));
const as = (uid) => env.authenticatedContext(uid).firestore();
const N = 'workspaces/w1/notes/n1';
const cm = (db, id, note = N) => doc(db, `${note}/comments/${id}`);
const sn = (db, id, note = N) => doc(db, `${note}/snapshots/${id}`);
const OLD = Timestamp.fromMillis(1000);

const comment = (uid, id, over = {}) => ({ threadId: id, blockId: 'b1', quote: 'Đoạn một', by: uid, body: 'Chào', at: serverTimestamp(), ...over });
const snapshot = (uid, over = {}) => ({ blocks: [], title: 'Họp', by: uid, at: serverTimestamp(), kind: 'auto', ...over });

beforeEach(async () => {
  await env.clearFirestore();
  await admin(async (db) => {
    await setDoc(doc(db, 'workspaces/w1'), { name: 'Nhóm', kind: 'shared' });
    for (const role of ['owner', 'admin', 'editor', 'commenter', 'viewer']) await setDoc(doc(db, `workspaces/w1/members/${role}1`), { role });
    await setDoc(doc(db, N), { title: 'Gốc', purged: false });
    await setDoc(doc(db, 'workspaces/w1/notes/daxoa'), { purged: true });
    // c1: bình luận gốc của commenter1; r1: trả lời của editor1 trong cùng luồng.
    await setDoc(cm(db, 'c1'), comment('commenter1', 'c1', { at: OLD }));
    await setDoc(cm(db, 'r1'), comment('editor1', 'r1', { threadId: 'c1', body: 'Ừ', at: OLD }));
    await setDoc(sn(db, 's1'), snapshot('editor1', { at: OLD }));
  });
});

describe('tạo bình luận', () => {
  test('mọi vai được bình luận tạo được lời của CHÍNH MÌNH, kể cả trả lời', async () => {
    for (const uid of ['owner1', 'admin1', 'editor1', 'commenter1']) {
      await assertSucceeds(setDoc(cm(as(uid), `moi-${uid}`), comment(uid, `moi-${uid}`)));
      await assertSucceeds(setDoc(cm(as(uid), `tl-${uid}`), comment(uid, `tl-${uid}`, { threadId: 'c1' })));
    }
  });
  test('ghi chú chưa đẩy lên vẫn bình luận được (hàng đợi ngoại tuyến không kẹt)', async () => {
    await assertSucceeds(setDoc(cm(as('editor1'), 'x', 'workspaces/w1/notes/chua-co'), comment('editor1', 'x')));
  });
  const bad = {
    'giả `by` người khác': comment('editor1', 'x'),
    'giờ tự đặt': comment('commenter1', 'x', { at: OLD }),
    'trường lạ': comment('commenter1', 'x', { admin: true }),
    'thiếu blockId': (({ blockId, ...rest }) => rest)(comment('commenter1', 'x')),
    'lời rỗng': comment('commenter1', 'x', { body: '' }),
    'lời quá dài': comment('commenter1', 'x', { body: 'a'.repeat(L.commentBodyMaxUtf16 + 1) }),
    'trích quá dài': comment('commenter1', 'x', { quote: 'a'.repeat(L.quoteMaxUtf16 + 1) }),
    'mã luồng quá dài': comment('commenter1', 'x', { threadId: 'a'.repeat(L.idMax + 1) }),
    'tạo sẵn đã xử lý': comment('commenter1', 'x', { resolvedBy: 'commenter1', resolvedAt: serverTimestamp() }),
    'tạo sẵn đã xóa': comment('commenter1', 'x', { deleted: true }),
  };
  for (const [name, body] of Object.entries(bad)) {
    test(`bị từ chối: ${name}`, async () => assertFails(setDoc(cm(as('commenter1'), 'x'), body)));
  }
  test('viewer, người ngoài và người đã bị đuổi không tạo được', async () => {
    await assertFails(setDoc(cm(as('viewer1'), 'x'), comment('viewer1', 'x')));
    await assertFails(setDoc(cm(as('stranger1'), 'x'), comment('stranger1', 'x')));
    await admin((db) => deleteDoc(doc(db, 'workspaces/w1/members/commenter1')));
    await assertFails(setDoc(cm(as('commenter1'), 'x'), comment('commenter1', 'x')));
    await assertFails(getDoc(cm(as('commenter1'), 'c1')));
  });
  test('ghi chú đã xóa hẳn không nhận thêm bình luận', async () => {
    await assertFails(setDoc(cm(as('owner1'), 'x', 'workspaces/w1/notes/daxoa'), comment('owner1', 'x')));
  });
});

describe('sửa và xóa mềm: chỉ tác giả', () => {
  const edit = { body: 'Đã sửa', editedAt: serverTimestamp() };
  const remove = { body: '', deleted: true, editedAt: serverTimestamp() };
  test('tác giả sửa và xóa mềm lời của mình', async () => {
    await assertSucceeds(updateDoc(cm(as('commenter1'), 'c1'), edit));
    await assertSucceeds(updateDoc(cm(as('commenter1'), 'c1'), remove));
  });
  test('không ai sửa hay xóa lời người khác, kể cả owner', async () => {
    for (const uid of ['owner1', 'admin1', 'editor1']) {
      await assertFails(updateDoc(cm(as(uid), 'c1'), edit));
      await assertFails(updateDoc(cm(as(uid), 'c1'), remove));
      await assertFails(setDoc(cm(as(uid), 'c1'), comment(uid, 'c1')));
    }
  });
  test('xóa mềm phải xóa luôn chữ; đã xóa thì không sửa hay khôi phục được', async () => {
    const db = as('commenter1');
    await assertFails(updateDoc(cm(db, 'c1'), { deleted: true, editedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(cm(db, 'c1'), remove));
    await assertFails(updateDoc(cm(db, 'c1'), edit));
    await assertFails(updateDoc(cm(db, 'c1'), { deleted: false, body: 'Lại', editedAt: serverTimestamp() }));
  });
  test('sửa lời phải kèm giờ máy chủ và không đổi tác giả, luồng, giờ tạo', async () => {
    const db = as('commenter1');
    await assertFails(updateDoc(cm(db, 'c1'), { body: 'Lén' }));
    await assertFails(updateDoc(cm(db, 'c1'), { ...edit, by: 'editor1' }));
    await assertFails(updateDoc(cm(db, 'c1'), { ...edit, threadId: 'khac' }));
    await assertFails(updateDoc(cm(db, 'c1'), { ...edit, at: serverTimestamp() }));
  });
  test('tác giả bị hạ xuống viewer thì không sửa được nữa; không ai xóa cứng', async () => {
    await assertFails(deleteDoc(cm(as('commenter1'), 'c1')));
    await assertFails(deleteDoc(cm(as('owner1'), 'c1')));
    await admin((db) => updateDoc(doc(db, 'workspaces/w1/members/commenter1'), { role: 'viewer' }));
    await assertFails(updateDoc(cm(as('commenter1'), 'c1'), edit));
  });
});

describe('đã xử lý và gắn lại: mọi người được bình luận, chỉ trên bình luận gốc', () => {
  const resolve = (uid) => ({ resolvedBy: uid, resolvedAt: serverTimestamp() });
  test('đánh dấu đã xử lý rồi mở lại', async () => {
    await assertSucceeds(updateDoc(cm(as('editor1'), 'c1'), resolve('editor1')));
    await assertSucceeds(updateDoc(cm(as('owner1'), 'c1'), { resolvedBy: deleteField(), resolvedAt: deleteField() }));
  });
  test('không ghi tên người khác, giờ tự đặt, kèm sửa lời, hay trên một trả lời', async () => {
    const db = as('owner1');
    await assertFails(updateDoc(cm(db, 'c1'), resolve('editor1')));
    await assertFails(updateDoc(cm(db, 'c1'), { resolvedBy: 'owner1', resolvedAt: OLD }));
    await assertFails(updateDoc(cm(db, 'c1'), { ...resolve('owner1'), body: 'Lén' }));
    await assertFails(updateDoc(cm(db, 'r1'), resolve('owner1')));
    await assertFails(updateDoc(cm(as('viewer1'), 'c1'), resolve('viewer1')));
  });
  test('gắn luồng vào khối khác: chỉ đổi blockId và quote của bình luận gốc', async () => {
    await assertSucceeds(updateDoc(cm(as('editor1'), 'c1'), { blockId: 'b2', quote: 'Đoạn hai' }));
    await assertFails(updateDoc(cm(as('editor1'), 'r1'), { blockId: 'b2', quote: 'Đoạn hai' }));
    await assertFails(updateDoc(cm(as('viewer1'), 'c1'), { blockId: 'b3', quote: 'x' }));
    await assertFails(updateDoc(cm(as('editor1'), 'c1'), { blockId: '', quote: 'x' }));
  });
});

describe('phiên bản', () => {
  test('người được sửa tạo phiên bản của chính mình; commenter, viewer, người ngoài thì không', async () => {
    for (const uid of ['owner1', 'admin1', 'editor1']) await assertSucceeds(setDoc(sn(as(uid), `v-${uid}`), snapshot(uid, { name: 'Bản 1', kind: 'named' })));
    for (const uid of ['commenter1', 'viewer1', 'stranger1']) await assertFails(setDoc(sn(as(uid), `v-${uid}`), snapshot(uid)));
    await assertSucceeds(getDoc(sn(as('viewer1'), 's1')));
  });
  const bad = {
    'giả `by`': snapshot('owner1'),
    'giờ tự đặt': snapshot('editor1', { at: OLD }),
    'loại chỉ Functions được tạo': snapshot('editor1', { kind: 'preUpgrade' }),
    'tên quá dài': snapshot('editor1', { name: 'a'.repeat(L.versionNameMax + 1) }),
    'blocks không phải danh sách': snapshot('editor1', { blocks: 'x' }),
    'trường lạ': snapshot('editor1', { extra: 1 }),
  };
  for (const [name, body] of Object.entries(bad)) {
    test(`bị từ chối: ${name}`, async () => assertFails(setDoc(sn(as('editor1'), 'x'), body)));
  }
  test('chỉ đặt tên được; nội dung đã chụp không đổi; không xóa cứng', async () => {
    const db = as('owner1');
    await assertSucceeds(updateDoc(sn(db, 's1'), { name: 'Trước khi sửa' }));
    await assertFails(updateDoc(sn(db, 's1'), { title: 'Khác' }));
    await assertFails(updateDoc(sn(db, 's1'), { blocks: [1] }));
    await assertFails(updateDoc(sn(db, 's1'), { name: '' }));
    await assertFails(setDoc(sn(as('editor1'), 's1'), snapshot('editor1')));
    await assertFails(deleteDoc(sn(db, 's1')));
  });
  test('ghi chú đã xóa hẳn không nhận thêm phiên bản', async () => {
    await assertFails(setDoc(sn(as('owner1'), 'x', 'workspaces/w1/notes/daxoa'), snapshot('owner1')));
  });
});

describe('đang chờ xóa', () => {
  test('không tạo, không sửa được gì; đọc vẫn được', async () => {
    await admin((db) => updateDoc(doc(db, 'workspaces/w1'), { deleteAt: Timestamp.fromMillis(Date.now() + 86_400_000) }));
    const db = as('commenter1');
    await assertFails(setDoc(cm(db, 'x'), comment('commenter1', 'x')));
    await assertFails(updateDoc(cm(db, 'c1'), { body: 'Sửa', editedAt: serverTimestamp() }));
    await assertFails(updateDoc(cm(db, 'c1'), { resolvedBy: 'commenter1', resolvedAt: serverTimestamp() }));
    await assertFails(updateDoc(sn(as('editor1'), 's1'), { name: 'x' }));
    await assertSucceeds(getDoc(cm(db, 'c1')));
  });
});

test('khai báo noteChildren khớp Rules', () => {
  for (const fields of Object.values(L.fields)) for (const f of fields) assert.ok(rules.includes(`'${f}'`), `thiếu trường ${f} trong Rules`);
  for (const kind of L.snapshotKinds) assert.ok(rules.includes(`'${kind}'`));
  for (const n of [L.commentBodyMaxUtf16, L.quoteMaxUtf16, L.idMax, L.versionNameMax]) assert.ok(rules.includes(`${n}`), `thiếu giới hạn ${n} trong Rules`);
});
