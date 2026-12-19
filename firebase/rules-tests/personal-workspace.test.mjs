// Phương án B của docs/SYNC-DESIGN.md §2.3: client tự tạo đúng MỘT không gian cá nhân `p_<uid>` (cùng thành viên owner) bằng một batch.
// Mỗi ca dưới đây là một cách tấn công/lạm dụng phải bị Rules chặn; ca đầu tiên là đường đi hợp lệ.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, Timestamp, updateDoc, writeBatch } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';

const matrix = JSON.parse(readFileSync(new URL('../permissions.json', import.meta.url), 'utf8'));
const P = matrix.personalWorkspace;

let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-best-note-personal', firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') } });
});
after(async () => env.cleanup());
beforeEach(async () => env.clearFirestore());

const dbOf = (uid) => (uid ? env.authenticatedContext(uid).firestore() : env.unauthenticatedContext().firestore());
const wid = (uid) => `${P.idPrefix}${uid}`;
const wsDoc = (over = {}) => ({ name: 'Nhà', ownerUid: 'a', plan: 'free', kind: 'personal', createdAt: serverTimestamp(), ...over });
const memberDoc = (over = {}) => ({ role: 'owner', joinedAt: serverTimestamp(), ...over });

/** Batch hợp lệ cho `uid` (có thể ghi đè từng phần để tạo ca tấn công). */
function createBatch(db, { uid = 'a', workspaceId = wid(uid), memberUid = uid, ws = {}, member = {} } = {}) {
  const b = writeBatch(db);
  b.set(doc(db, `workspaces/${workspaceId}`), wsDoc({ ownerUid: uid, ...ws }));
  b.set(doc(db, `workspaces/${workspaceId}/members/${memberUid}`), memberDoc(member));
  return b.commit();
}

describe('tệp ma trận khai báo không gian cá nhân', () => {
  test('personalWorkspace có đủ trường mà Rules và app dùng chung', () => {
    assert.equal(P.idPrefix, 'p_');
    assert.deepEqual(P.workspaceFields, ['name', 'ownerUid', 'plan', 'kind', 'createdAt']);
    assert.deepEqual(P.memberFields, ['role', 'joinedAt']);
    assert.equal(P.plan, 'free');
    assert.equal(P.kind, 'personal');
    assert.equal(P.memberRole, 'owner');
    assert.equal(P.nameMaxLength, 80);
  });
  test('firestore.rules dùng đúng các hằng đó (lệch là đỏ)', () => {
    const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');
    assert.ok(rules.includes(`'${P.idPrefix}'`), 'tiền tố p_');
    for (const f of [...P.workspaceFields, ...P.memberFields]) assert.ok(rules.includes(`'${f}'`), `thiếu trường ${f}`);
    assert.ok(rules.includes(`'${P.plan}'`) && rules.includes(`'${P.kind}'`) && rules.includes(`'${P.memberRole}'`));
    assert.ok(rules.includes(`<= ${P.nameMaxLength}`));
  });
});

describe('đường đi hợp lệ', () => {
  test('người dùng tạo không gian cá nhân của chính mình bằng một batch; sau đó đọc và ghi dữ liệu trong đó', async () => {
    const db = dbOf('a');
    await assertSucceeds(createBatch(db));
    const ws = await getDoc(doc(db, 'workspaces/p_a'));
    assert.equal(ws.data().plan, 'free');
    assert.equal(ws.data().kind, 'personal');
    await assertSucceeds(setDoc(doc(db, 'workspaces/p_a/folders/f1'), { name: 'Việc' }));
    await assertSucceeds(setDoc(doc(db, 'workspaces/p_a/notes/n1'), { title: 'x', folderId: '', blocks: [], format: 'blocksV1', revision: 1, lastBumps: 1, opIds: ['o1'], updatedAt: serverTimestamp(), updatedBy: 'a', purged: false }));
    await assertSucceeds(updateDoc(doc(db, 'workspaces/p_a'), { name: 'Đổi tên' }));
  });
});

describe('không đoạt/giả mạo không gian của người khác', () => {
  test('B không tạo được p_A (kể cả khi kèm thành viên B hoặc thành viên A)', async () => {
    await assertFails(createBatch(dbOf('b'), { uid: 'b', workspaceId: 'p_a' }));
    await assertFails(createBatch(dbOf('b'), { uid: 'a', workspaceId: 'p_a', memberUid: 'a' }));
    await assertFails(createBatch(dbOf('b'), { uid: 'b', workspaceId: 'p_a', memberUid: 'a' }));
  });
  test('B không tự thêm mình vào không gian đã có của A', async () => {
    await assertSucceeds(createBatch(dbOf('a')));
    await assertFails(setDoc(doc(dbOf('b'), 'workspaces/p_a/members/b'), memberDoc()));
    await assertFails(getDoc(doc(dbOf('b'), 'workspaces/p_a')));
    await assertFails(setDoc(doc(dbOf('b'), 'workspaces/p_a/folders/f1'), { name: 'x' }));
  });
  test('không tạo được không gian mang id không bắt đầu bằng p_<uid>: id tự chọn, id của người khác, id không tiền tố', async () => {
    await assertFails(createBatch(dbOf('a'), { workspaceId: 'w1' }));
    await assertFails(createBatch(dbOf('a'), { workspaceId: 'p_ab' }));
    await assertFails(createBatch(dbOf('a'), { workspaceId: 'P_a' }));
  });
  test('khách chưa đăng nhập không tạo được gì', async () => {
    await assertFails(createBatch(dbOf(null), { uid: 'a' }));
  });
});

describe('không tự nâng gói, đổi chủ, đổi loại', () => {
  for (const [label, ws] of [
    ['gói trả phí', { plan: 'pro' }],
    ['loại không gian chia sẻ', { kind: 'team' }],
    ['chủ khác', { ownerUid: 'b' }],
    ['trường thừa', { admin: true }],
    ['tên rỗng', { name: '' }],
    ['tên quá dài', { name: 'x'.repeat(81) }],
    ['tên không phải chuỗi', { name: 5 }],
    ['giờ tạo do máy khách đặt', { createdAt: Timestamp.fromMillis(1000) }],
  ]) {
    test(`tạo với ${label}: bị chặn`, async () => assertFails(createBatch(dbOf('a'), { ws })));
  }
  test('thiếu một trường bắt buộc: bị chặn', async () => {
    const db = dbOf('a');
    const b = writeBatch(db);
    b.set(doc(db, 'workspaces/p_a'), { name: 'Nhà', ownerUid: 'a', plan: 'free', createdAt: serverTimestamp() });
    b.set(doc(db, 'workspaces/p_a/members/a'), memberDoc());
    await assertFails(b.commit());
  });
  test('tên đúng 80 ký tự: được', async () => assertSucceeds(createBatch(dbOf('a'), { ws: { name: 'x'.repeat(80) } })));
});

describe('thành viên đi kèm', () => {
  for (const [label, member] of [
    ['vai trò admin', { role: 'admin' }],
    ['vai trò editor', { role: 'editor' }],
    ['trường thừa', { extra: 1 }],
    ['giờ tham gia do máy khách đặt', { joinedAt: Timestamp.fromMillis(1000) }],
  ]) {
    test(`tạo với ${label}: bị chặn`, async () => assertFails(createBatch(dbOf('a'), { member })));
  }
  test('không tạo thành viên cho uid khác trong không gian của mình', async () => {
    await assertFails(createBatch(dbOf('a'), { memberUid: 'b' }));
  });
  test('không tạo không gian mà thiếu thành viên owner trong cùng batch', async () => {
    const db = dbOf('a');
    const b = writeBatch(db);
    b.set(doc(db, 'workspaces/p_a'), wsDoc());
    await assertFails(b.commit());
  });
  test('không tạo thành viên rời khi chưa có không gian', async () => {
    await assertFails(setDoc(doc(dbOf('a'), 'workspaces/p_a/members/a'), memberDoc()));
  });
});

describe('chỉ một lần, không sửa/xóa lung tung', () => {
  test('tạo lần hai (kể cả khác nội dung): bị chặn; dữ liệu gốc không đổi', async () => {
    const db = dbOf('a');
    await assertSucceeds(createBatch(db));
    await assertFails(createBatch(db, { ws: { name: 'Khác' } }));
    await assertFails(createBatch(db, { ws: { plan: 'pro' } }));
    await assertFails(setDoc(doc(db, 'workspaces/p_a/members/a'), memberDoc()));
    assert.equal((await getDoc(doc(db, 'workspaces/p_a'))).data().name, 'Nhà');
  });
  test('chỉ đổi được tên: đổi gói, chủ, loại, thêm trường đều bị chặn', async () => {
    const db = dbOf('a');
    await assertSucceeds(createBatch(db));
    const ref = doc(db, 'workspaces/p_a');
    await assertSucceeds(updateDoc(ref, { name: 'Tên mới' }));
    await assertFails(updateDoc(ref, { plan: 'pro' }));
    await assertFails(updateDoc(ref, { ownerUid: 'b' }));
    await assertFails(updateDoc(ref, { kind: 'team' }));
    await assertFails(updateDoc(ref, { extra: 1 }));
    await assertFails(updateDoc(ref, { name: '' }));
    await assertFails(updateDoc(ref, { name: 'x'.repeat(81) }));
    await assertFails(updateDoc(ref, { name: 'ok', plan: 'pro' }));
  });
  test('người khác không đổi được tên không gian của A', async () => {
    await assertSucceeds(createBatch(dbOf('a')));
    await assertFails(updateDoc(doc(dbOf('b'), 'workspaces/p_a'), { name: 'Chiếm' }));
  });
  test('không xóa không gian (để tạo lại), không sửa/xóa thành viên', async () => {
    const db = dbOf('a');
    await assertSucceeds(createBatch(db));
    await assertFails(deleteDoc(doc(db, 'workspaces/p_a')));
    await assertFails(deleteDoc(doc(db, 'workspaces/p_a/members/a')));
    await assertFails(updateDoc(doc(db, 'workspaces/p_a/members/a'), { role: 'admin' }));
  });
  test('không gian chia sẻ do Functions tạo vẫn không sửa được từ client (kể cả owner)', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'workspaces/w1'), { name: 'Studio', plan: 'free', kind: 'team', ownerUid: 'a' });
      await setDoc(doc(ctx.firestore(), 'workspaces/w1/members/a'), { role: 'owner' });
    });
    await assertFails(updateDoc(doc(dbOf('a'), 'workspaces/w1'), { name: 'Đổi' }));
    await assertFails(setDoc(doc(dbOf('a'), 'workspaces/w1/members/b'), memberDoc()));
  });
});

describe('lượt đồng bộ ĐẦU TIÊN của người dùng mới (chưa có không gian)', () => {
  test('đọc tài liệu không gian cá nhân CỦA MÌNH khi chưa tồn tại: được (trả "không có"), app dùng để biết có cần tạo không', async () => {
    const db = dbOf('newbie');
    const snap = await assertSucceeds(getDoc(doc(db, 'workspaces/p_newbie')));
    assert.equal(snap.exists(), false);
  });

  test('đọc không gian cá nhân của NGƯỜI KHÁC khi chưa tồn tại vẫn bị từ chối (không lộ ai đã có tài khoản)', async () => {
    await assertFails(getDoc(doc(dbOf('newbie'), 'workspaces/p_someone')));
  });

  test('đọc không gian đã tồn tại của người khác vẫn bị từ chối', async () => {
    await assertSucceeds(createBatch(dbOf('a')));
    await assertFails(getDoc(doc(dbOf('b'), 'workspaces/p_a')));
  });

  test('chưa đăng nhập: đọc không gian bất kỳ bị từ chối', async () => {
    await assertFails(getDoc(doc(dbOf(null), 'workspaces/p_newbie')));
  });

  test('đúng thứ tự của app: đọc (không có) → tạo → đọc lại → hồ sơ users/{uid} và bộ sưu tập rỗng đọc được', async () => {
    const db = dbOf('newbie');
    assert.equal((await assertSucceeds(getDoc(doc(db, 'workspaces/p_newbie')))).exists(), false);
    assert.equal((await assertSucceeds(getDoc(doc(db, 'users/newbie')))).exists(), false);
    await assertSucceeds(createBatch(db, { uid: 'newbie' }));
    assert.equal((await assertSucceeds(getDoc(doc(db, 'workspaces/p_newbie')))).exists(), true);
    assert.equal((await assertSucceeds(getDoc(doc(db, 'workspaces/p_newbie/members/newbie')))).exists(), true);
  });
});
