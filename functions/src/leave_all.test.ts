// Q186: leaveAllWorkspaces dọn không gian chung trước khi xóa tài khoản. Chạy trên Firestore Emulator (xem functions/README.md).
import assert from 'node:assert/strict';
import { before, beforeEach, describe, test } from 'node:test';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { leaveAllWorkspaces } from './leaveAllWorkspaces';
import { purgeExpiredWorkspaces } from './purgeWorkspace';
import {
  auditOf, callAs, clearFirestore, membersOf, membershipsOf, seedWorkspace, setupEmulator, skipReason, workspaceDoc,
} from './testing/emulator';

const skip = skipReason();
const DAY = 86_400_000;
const loggedIn = (secondsAgo: number) => ({ auth_time: Math.floor(Date.now() / 1000) - secondsAgo });
const leaveAll = (uid: string | undefined, claims: Record<string, unknown> = loggedIn(10), data: object = {}) =>
  callAs(leaveAllWorkspaces, uid, data as never, claims);
type Failure = { code?: string; message?: string; details?: { workspaceIds?: string[] } };
const failure = (p: Promise<unknown>): Promise<Failure> => p.then(() => ({ code: 'ok' }), (e: Failure) => e);

const limitsOf = async (uid: string) => (await getFirestore().collection('users').doc(uid).collection('limits').get()).docs.map((d) => d.id).sort();
const setLimit = (uid: string, id: string, data: object) => getFirestore().collection('users').doc(uid).collection('limits').doc(id).set(data);
const setDeleteAt = (wid: string, ms: number) => getFirestore().collection('workspaces').doc(wid).update({ deleteAt: Timestamp.fromMillis(ms) });
const memberCount = async (wid: string) => (await workspaceDoc(wid))?.memberCount;

/** `u` là thành viên (mọi vai dưới owner) của ba không gian; `o` không liên quan tới w3. */
async function seedMember(): Promise<void> {
  await seedWorkspace('w1', { o: 'owner', u: 'admin', x: 'viewer' });
  await seedWorkspace('w2', { o: 'owner', u: 'editor' });
  await seedWorkspace('w3', { b: 'owner', u: 'viewer', x: 'commenter' });
  for (const uid of ['u', 'o']) {
    await setLimit(uid, 'workspaces', { owned: uid === 'o' ? 2 : 0 });
    await setLimit(uid, 'inviteCheck', { windowStart: Date.now(), count: 1 });
  }
}

describe('Q186 leaveAllWorkspaces trên Emulator', { skip }, () => {
  before(() => setupEmulator());
  beforeEach(async () => clearFirestore());

  test('rời hết: memberCount đúng từng nơi, gỡ memberships và limits, người khác nguyên vẹn', async () => {
    await seedMember();
    assert.deepEqual(await leaveAll('u'), { ok: true, left: 3 });
    assert.deepEqual(await membersOf('w1'), { o: 'owner', x: 'viewer' });
    assert.deepEqual(await membersOf('w2'), { o: 'owner' });
    assert.deepEqual(await membersOf('w3'), { b: 'owner', x: 'commenter' });
    assert.deepEqual([await memberCount('w1'), await memberCount('w2'), await memberCount('w3')], [2, 1, 2]);
    assert.deepEqual(await membershipsOf('u'), {});
    assert.deepEqual(await limitsOf('u'), []);
    assert.deepEqual(await membershipsOf('o'), { w1: 'owner', w2: 'owner' });
    assert.deepEqual(await limitsOf('o'), ['inviteCheck', 'workspaces']);
  });

  test('audit ghi ai rời và vai, không chứa tên hay ảnh', async () => {
    await seedMember();
    await getFirestore().collection('workspaces').doc('w2').collection('members').doc('u').update({ displayName: 'Tên Riêng', photoUrl: 'https://example.com/p.png' });
    await leaveAll('u');
    const [entry, ...rest] = await auditOf('w2');
    assert.equal(rest.length, 0);
    assert.deepEqual([entry.action, entry.actor, entry.detail], ['member.leave', 'u', { role: 'editor', via: 'accountDelete' }]);
    assert.ok(!JSON.stringify(entry).match(/Tên Riêng|example\.com/));
  });

  test('còn làm chủ không gian chưa hẹn xóa: trả danh sách mã và không đổi gì', async () => {
    await seedMember();
    await seedWorkspace('own1', { u: 'owner', x: 'editor' });
    await seedWorkspace('own2', { u: 'owner' });
    await seedWorkspace('own3', { u: 'owner' });
    await setDeleteAt('own3', Date.now() + DAY);
    const e = await failure(leaveAll('u'));
    assert.equal(e.code, 'failed-precondition');
    assert.equal(e.message, 'ownerMustTransfer');
    assert.deepEqual(e.details?.workspaceIds?.sort(), ['own1', 'own2']);
    assert.deepEqual(await membershipsOf('u'), { w1: 'admin', w2: 'editor', w3: 'viewer', own1: 'owner', own2: 'owner', own3: 'owner' });
    assert.deepEqual(await limitsOf('u'), ['inviteCheck', 'workspaces']);
    assert.equal(await memberCount('w1'), 3);
    assert.equal((await auditOf('w1')).length, 0);
  });

  test('không gian đang chờ xóa không chặn; purge sau đó vẫn chạy và không tạo lại limits của người đã rời', async () => {
    await seedWorkspace('own', { u: 'owner', x: 'editor' });
    await setLimit('u', 'workspaces', { owned: 1 });
    await setDeleteAt('own', Date.now() + DAY);
    await leaveAll('u');
    assert.deepEqual(await membersOf('own'), { x: 'editor' });
    assert.equal(await memberCount('own'), 1);
    assert.equal(await purgeExpiredWorkspaces(getFirestore(), new Date(Date.now() + 2 * DAY)), 1);
    assert.equal(await workspaceDoc('own'), undefined);
    assert.deepEqual(await membershipsOf('x'), {});
    assert.deepEqual(await limitsOf('u'), []);
  });

  test('đứt giữa chừng rồi chạy lại: xong tiếp, chỉ mục cũ được gỡ mà không trừ memberCount lần hai', async () => {
    await seedMember();
    // Lượt trước đã gỡ thành viên ở w1 nhưng còn chỉ mục (giả lập chỉ mục cũ), và chỉ mục trỏ tới không gian đã bị xóa.
    await getFirestore().collection('workspaces').doc('w1').collection('members').doc('u').delete();
    await getFirestore().collection('workspaces').doc('w1').update({ memberCount: 2 });
    await getFirestore().collection('users').doc('u').collection('memberships').doc('mat').set({ wid: 'mat', role: 'editor' });
    assert.deepEqual(await leaveAll('u'), { ok: true, left: 2 });
    assert.equal(await memberCount('w1'), 2);
    assert.equal(await workspaceDoc('mat'), undefined);
    assert.deepEqual(await membershipsOf('u'), {});
    assert.deepEqual(await leaveAll('u'), { ok: true, left: 0 });
    assert.equal(await memberCount('w2'), 1);
  });

  test('không gian cá nhân p_<uid> không bị đụng (client tự xóa)', async () => {
    await seedWorkspace('p_u', { u: 'owner' });
    assert.deepEqual(await leaveAll('u'), { ok: true, left: 0 });
    assert.deepEqual(await membersOf('p_u'), { u: 'owner' });
  });

  test('chưa đăng nhập bị từ chối; uid gửi từ dữ liệu không có tác dụng', async () => {
    await seedMember();
    assert.equal((await failure(leaveAll(undefined))).code, 'unauthenticated');
    await leaveAll('stranger', loggedIn(10), { uid: 'u', targetUid: 'u' });
    assert.equal(Object.keys(await membershipsOf('u')).length, 3);
  });

  for (const [label, claims] of [['đăng nhập quá 5 phút', loggedIn(301)], ['token không có auth_time', {}]] as [string, Record<string, number>][]) {
    test(`${label} → failed-precondition recentLoginRequired, không đổi gì`, async () => {
      await seedMember();
      const e = await failure(leaveAll('u', claims));
      assert.deepEqual([e.code, e.message], ['failed-precondition', 'recentLoginRequired']);
      assert.equal(Object.keys(await membershipsOf('u')).length, 3);
    });
  }
});
