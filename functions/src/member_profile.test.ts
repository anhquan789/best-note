// Q185 (R3-DESIGN mục 10 câu 7): tên hiển thị/ảnh trong `members/{uid}` lấy từ token của chính người gọi, không bao giờ ghi email.
// Chạy trên Firestore Emulator (xem functions/README.md).
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';
import { getFirestore } from 'firebase-admin/firestore';
import { acceptInvite } from './acceptInvite';
import { createInvite } from './createInvite';
import { PROFILE_LIMITS, RATE_LIMITS } from './limits';
import { syncMemberProfile } from './syncMemberProfile';
import { createWorkspace } from './workspace';
import { auditOf, callAs, clearFirestore, dumpAll, membersOf, rulesEnv, seedWorkspace, setupEmulator, skipReason, workspaceOf } from './testing/emulator';

const skip = skipReason();
const W = 'w1';
const PHOTO = 'https://example.com/a.png';
const claims = { name: '  An Nguyễn  ', picture: PHOTO, email: 'an@example.com' };
const code = (p: Promise<unknown>) => p.then(() => 'ok', (e: { code?: string }) => e.code ?? 'error');
const sync = (uid: string | undefined, c: Record<string, unknown>, data: object = {}) => callAs(syncMemberProfile, uid, data as never, c);
const create = async (c: Record<string, unknown>, data: object = {}) =>
  ((await callAs(createWorkspace, 'o', { name: 'Nhóm', ...data } as never, c)) as { workspaceId: string }).workspaceId;
const profile = async (wid: string, uid: string) => {
  const m = await workspaceOf(wid, uid);
  return { displayName: m.displayName, photoUrl: m.photoUrl };
};

describe('Q185 hồ sơ thành viên trên Emulator', { skip }, () => {
  let env: Awaited<ReturnType<typeof rulesEnv>>;
  before(async () => {
    setupEmulator();
    env = await rulesEnv();
  });
  after(async () => env.cleanup());
  beforeEach(async () => clearFirestore());

  test('createWorkspace và acceptInvite ghi tên (đã cắt khoảng trắng) và ảnh từ token, không ghi email', async () => {
    const wid = await create(claims);
    const { token } = (await callAs(createInvite, 'o', { workspaceId: wid } as never)) as { token: string };
    await callAs(acceptInvite, 'b', { token } as never, { name: 'Bình', picture: PHOTO, email: 'binh@example.com' });
    assert.deepEqual(await profile(wid, 'o'), { displayName: 'An Nguyễn', photoUrl: PHOTO });
    assert.deepEqual(await profile(wid, 'b'), { displayName: 'Bình', photoUrl: PHOTO });
    assert.ok(!(await dumpAll()).includes('@example.com'));
  });

  test('hồ sơ gửi từ dữ liệu client bị bỏ qua', async () => {
    const forged = { displayName: 'Giả', photoUrl: 'https://evil.example/x.png', name: 'Nhóm' };
    const wid = await create({}, forged);
    assert.deepEqual(await profile(wid, 'o'), { displayName: undefined, photoUrl: undefined });
    await sync('o', { name: 'Thật' }, forged);
    assert.deepEqual(await profile(wid, 'o'), { displayName: 'Thật', photoUrl: undefined });
  });

  for (const [label, c] of [
    ['không có tên', { email: 'an@example.com' }],
    ['tên rỗng', { name: '   ', email: 'an@example.com' }],
    ['tên chính là email', { name: 'An@Example.com', email: 'an@example.com' }],
    ['tên trông như email', { name: 'ai.do@example.com' }],
  ] as const) {
    test(`${label}: bỏ trường, không điền email thay thế`, async () => {
      const wid = await create(c);
      const m = await workspaceOf(wid, 'o');
      assert.ok(!('displayName' in m));
      assert.ok(!('email' in m));
    });
  }

  for (const picture of ['http://example.com/a.png', 'javascript:alert(1)', 'data:image/png;base64,AA', 'không phải URL', `https://example.com/${'a'.repeat(PROFILE_LIMITS.photoUrl)}`, 7]) {
    test(`ảnh không hợp lệ bị bỏ: ${String(picture).slice(0, 30)}`, async () => {
      const wid = await create({ name: 'An', picture });
      assert.ok(!('photoUrl' in (await workspaceOf(wid, 'o'))));
    });
  }

  test('tên quá dài bị cắt, không xé đôi ký tự ghép', async () => {
    const wid = await create({ name: 'a'.repeat(PROFILE_LIMITS.displayName - 1) + '😀😀' });
    assert.equal((await workspaceOf(wid, 'o')).displayName, 'a'.repeat(PROFILE_LIMITS.displayName - 1));
  });

  describe('syncMemberProfile', () => {
    async function seed(): Promise<void> {
      await seedWorkspace(W, { o: 'owner', u: 'editor' });
      await seedWorkspace('w2', { u: 'owner', o: 'viewer' });
      await seedWorkspace('w3', { x: 'owner' });
    }

    test('cập nhật mọi không gian của người gọi, giữ vai, không đụng người khác', async () => {
      await seed();
      await sync('u', claims);
      for (const wid of [W, 'w2']) {
        assert.deepEqual(await profile(wid, 'u'), { displayName: 'An Nguyễn', photoUrl: PHOTO });
        assert.deepEqual(await profile(wid, 'o'), { displayName: undefined, photoUrl: undefined });
      }
      assert.deepEqual(await membersOf(W), { o: 'owner', u: 'editor' });
      assert.deepEqual(await membersOf('w2'), { u: 'owner', o: 'viewer' });
      assert.deepEqual((await auditOf(W)).map((a) => [a.action, a.actor]), [['member.syncProfile', 'u']]);
      assert.equal((await auditOf('w3')).length, 0);
      assert.ok(!(await dumpAll()).includes('@example.com'));
    });

    test('gọi lại không đổi gì thì không ghi nhật ký thêm', async () => {
      await seed();
      await sync('u', claims);
      await sync('u', claims);
      assert.equal((await auditOf(W)).length, 1);
    });

    test('token không còn tên/ảnh thì xóa trường cũ', async () => {
      await seed();
      await sync('u', claims);
      await sync('u', { email: 'an@example.com' });
      const m = await workspaceOf(W, 'u');
      assert.ok(!('displayName' in m) && !('photoUrl' in m));
      assert.equal(m.role, 'editor');
    });

    test('chỉ mục cũ (đã không còn là thành viên) không làm người đó sống lại', async () => {
      await seed();
      await getFirestore().collection('users').doc('u').collection('memberships').doc('w3').set({ wid: 'w3', role: 'editor' });
      await sync('u', claims);
      assert.deepEqual(await membersOf('w3'), { x: 'owner' });
    });

    test('chưa đăng nhập bị từ chối; targetUid trong dữ liệu không có tác dụng', async () => {
      await seed();
      assert.equal(await code(sync(undefined, claims)), 'unauthenticated');
      await sync('u', claims, { targetUid: 'o', uid: 'o' });
      assert.deepEqual(await profile(W, 'o'), { displayName: undefined, photoUrl: undefined });
    });

    test('giới hạn tần suất', async () => {
      await seed();
      for (let i = 0; i < RATE_LIMITS.profileSyncPerHour; i++) await sync('u', claims);
      assert.equal(await code(sync('u', claims)), 'resource-exhausted');
    });
  });
});
