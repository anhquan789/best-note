// Q173 (R3-DESIGN lát F1): test `createWorkspace` chạy trên Firestore Emulator thật, kèm Security Rules.
// Không có FIRESTORE_EMULATOR_HOST thì bỏ qua (chạy cục bộ: xem functions/README.md). Project demo-* nên không gọi mạng.
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, setDoc, updateDoc } from 'firebase/firestore';
import { createWorkspace } from './workspace';
import { callAs, clearFirestore, rulesEnv, setupEmulator, skipReason, workspaceOf } from './testing/emulator';

const skip = skipReason();

describe('createWorkspace trên Emulator', { skip }, () => {
  let env: Awaited<ReturnType<typeof rulesEnv>>;
  before(async () => {
    setupEmulator();
    env = await rulesEnv();
  });
  after(async () => env.cleanup());
  beforeEach(async () => clearFirestore());

  test('chưa đăng nhập bị từ chối (unauthenticated)', async () => {
    await assert.rejects(callAs(createWorkspace, undefined, { name: 'Nhóm' }), { code: 'unauthenticated' });
  });

  test('tên rỗng hoặc chỉ khoảng trắng bị từ chối (invalid-argument)', async () => {
    for (const name of ['', '   ', undefined, null]) {
      await assert.rejects(callAs(createWorkspace, 'u1', { name }), { code: 'invalid-argument' }, String(name));
    }
  });

  test('tên dài 80 đơn vị UTF-16 được, 81 bị từ chối', async () => {
    const ok = await callAs(createWorkspace, 'u1', { name: 'a'.repeat(80) });
    assert.ok(ok.workspaceId);
    await assert.rejects(callAs(createWorkspace, 'u1', { name: 'a'.repeat(81) }), { code: 'invalid-argument' });
  });

  test('emoji tính theo đơn vị UTF-16 (khớp Rules): 40 emoji = 80 được, 41 emoji = 82 bị từ chối', async () => {
    const e = '😀';
    assert.equal(e.repeat(40).length, 80);
    await callAs(createWorkspace, 'u1', { name: e.repeat(40) });
    await assert.rejects(callAs(createWorkspace, 'u1', { name: e.repeat(41) }), { code: 'invalid-argument' });
  });

  test('tạo được: tài liệu không gian và thành viên owner', async () => {
    const { workspaceId } = await callAs(createWorkspace, 'owner1', { name: '  Nhóm Một  ' });
    const ws = await workspaceOf(workspaceId);
    assert.equal(ws.name, 'Nhóm Một', 'tên được cắt khoảng trắng hai đầu');
    assert.equal(ws.ownerUid, 'owner1');
    assert.equal(ws.plan, 'free');
    assert.ok(ws.createdAt, 'có createdAt do máy chủ');
    assert.ok(!workspaceId.startsWith('p_'), 'không gian chung không mang tiền tố không gian cá nhân');
    const m = await workspaceOf(workspaceId, 'owner1');
    assert.equal(m.role, 'owner');
    assert.ok(m.joinedAt);
  });

  test('mỗi lần gọi tạo một không gian khác nhau', async () => {
    const a = await callAs(createWorkspace, 'u1', { name: 'A' });
    const b = await callAs(createWorkspace, 'u1', { name: 'A' });
    assert.notEqual(a.workspaceId, b.workspaceId);
  });

  test('Rules: owner đọc được không gian và thành viên; người lạ và chưa đăng nhập không đọc được', async () => {
    const { workspaceId } = await callAs(createWorkspace, 'owner1', { name: 'Nhóm' });
    const owner = env.authenticatedContext('owner1').firestore();
    const stranger = env.authenticatedContext('x').firestore();
    const anon = env.unauthenticatedContext().firestore();
    await assertSucceeds(getDoc(doc(owner, `workspaces/${workspaceId}`)));
    await assertSucceeds(getDoc(doc(owner, `workspaces/${workspaceId}/members/owner1`)));
    await assertFails(getDoc(doc(stranger, `workspaces/${workspaceId}`)));
    await assertFails(getDoc(doc(anon, `workspaces/${workspaceId}`)));
  });

  test('Rules: ngay cả owner cũng không tự đổi vai trò, thêm thành viên, đổi gói hay xóa không gian từ máy khách', async () => {
    const { workspaceId } = await callAs(createWorkspace, 'owner1', { name: 'Nhóm' });
    const owner = env.authenticatedContext('owner1').firestore();
    await assertFails(updateDoc(doc(owner, `workspaces/${workspaceId}/members/owner1`), { role: 'viewer' }));
    await assertFails(setDoc(doc(owner, `workspaces/${workspaceId}/members/other`), { role: 'admin', joinedAt: new Date() }));
    await assertFails(updateDoc(doc(owner, `workspaces/${workspaceId}`), { plan: 'pro' }));
    await assertFails(deleteDoc(doc(owner, `workspaces/${workspaceId}`)));
    await assertFails(setDoc(doc(owner, `workspaces/${workspaceId}/invites/i1`), { role: 'editor' }));
  });
});
