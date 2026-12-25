// Q190: updateWorkspaceInfo (tên, màu; chủ sở hữu và quản trị viên). Chạy trên Firestore Emulator (xem functions/README.md).
import assert from 'node:assert/strict';
import { before, beforeEach, describe, test } from 'node:test';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { WORKSPACE_COLOR_COUNT } from './limits';
import { updateWorkspaceInfo } from './updateWorkspaceInfo';
import { ROLES, type TestRole, auditOf, callAs, clearFirestore, seedWorkspace, setupEmulator, skipReason, workspaceDoc } from './testing/emulator';

const skip = skipReason();
const W = 'w1';
const TEAM: Record<string, TestRole> = { o: 'owner', a: 'admin', e: 'editor', c: 'commenter', v: 'viewer' };
const outcome = (p: Promise<unknown>) => p.then(() => 'ok', (e: { code?: string }) => e.code ?? 'error');
const message = (p: Promise<unknown>) => p.then(() => 'ok', (e: { message?: string }) => e.message ?? 'error');
const update = (uid: string | undefined, data: object = {}) =>
  callAs(updateWorkspaceInfo, uid, { workspaceId: W, name: 'Tên mới', colorIndex: 3, ...data } as never);
const info = async () => {
  const d = await workspaceDoc(W);
  return [d?.name, d?.colorIndex];
};

describe('Q190 updateWorkspaceInfo trên Emulator', { skip }, () => {
  before(() => setupEmulator());
  beforeEach(async () => {
    await clearFirestore();
    await seedWorkspace(W, TEAM);
  });

  for (const role of [...ROLES, 'ngoài'] as const) {
    const uid = role === 'ngoài' ? 'stranger' : Object.entries(TEAM).find(([, r]) => r === role)![0];
    const expected = role === 'owner' || role === 'admin' ? 'ok' : 'permission-denied';
    test(`${role}: ${expected}`, async () => {
      assert.equal(await outcome(update(uid)), expected);
      assert.deepEqual(await info(), expected === 'ok' ? ['Tên mới', 3] : ['Nhóm thử', undefined]);
    });
  }

  test('chưa đăng nhập, thiếu mã, không gian cá nhân, không tồn tại', async () => {
    assert.equal(await outcome(update(undefined)), 'unauthenticated');
    assert.equal(await outcome(update('o', { workspaceId: '' })), 'invalid-argument');
    assert.equal(await outcome(update('o', { workspaceId: 'p_o' })), 'failed-precondition');
    assert.equal(await outcome(update('o', { workspaceId: 'khong-co' })), 'not-found');
  });

  test('tên cắt khoảng trắng; 1–80 ký tự UTF-16 như createWorkspace', async () => {
    await update('o', { name: `  ${'a'.repeat(80)}  ` });
    assert.equal((await workspaceDoc(W))?.name, 'a'.repeat(80));
    for (const name of ['', '   ', 'a'.repeat(81), '😀'.repeat(41), undefined, 5]) {
      assert.equal(await outcome(update('o', { name })), 'invalid-argument', String(name));
    }
  });

  test('màu ngoài bảng bị từ chối, không đổi gì', async () => {
    for (const colorIndex of [-1, WORKSPACE_COLOR_COUNT, 1.5, '1', undefined, null]) {
      assert.equal(await outcome(update('o', { colorIndex })), 'invalid-argument', String(colorIndex));
    }
    assert.deepEqual(await info(), ['Nhóm thử', undefined]);
    assert.equal(await outcome(update('o', { colorIndex: WORKSPACE_COLOR_COUNT - 1 })), 'ok');
  });

  test('đang chờ xóa → failed-precondition pendingDeletion', async () => {
    await getFirestore().collection('workspaces').doc(W).update({ deleteAt: Timestamp.fromMillis(Date.now() + 1000) });
    assert.equal(await message(update('o')), 'pendingDeletion');
    assert.deepEqual(await info(), ['Nhóm thử', undefined]);
  });

  test('ghi nhật ký không chứa tên; gọi lại không đổi gì thì không ghi thêm', async () => {
    await update('a');
    await update('a');
    const audit = await auditOf(W);
    assert.deepEqual(audit.map((x) => [x.action, x.actor]), [['workspace.updateInfo', 'a']]);
    assert.ok(!JSON.stringify(audit).includes('Tên mới'));
  });
});
