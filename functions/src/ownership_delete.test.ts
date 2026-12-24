// Q180 (R3-DESIGN lát F4): transferOwnership, scheduleDeleteWorkspace, undoDeleteWorkspace, purgeWorkspace.
// Chạy trên Firestore Emulator (xem functions/README.md).
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { createWorkspace } from './workspace';
import { transferOwnership } from './transferOwnership';
import { scheduleDeleteWorkspace } from './scheduleDeleteWorkspace';
import { undoDeleteWorkspace } from './undoDeleteWorkspace';
import { purgeExpiredWorkspaces, purgeWorkspace } from './purgeWorkspace';
import { createInvite } from './createInvite';
import { previewInvite } from './previewInvite';
import { acceptInvite } from './acceptInvite';
import { OWNED_WORKSPACE_LIMIT } from './limits';
import {
  ROLES, type TestRole, auditOf, callAs, clearFirestore, membersOf, membershipsOf, ownedCountOf, rulesEnv, seedWorkspace, setupEmulator,
  skipReason, workspaceDoc,
} from './testing/emulator';

const skip = skipReason();
const W = 'w1';
const DAY = 24 * 60 * 60 * 1000;
const code = (p: Promise<unknown>) => p.then(() => 'ok', (e: { code?: string }) => e.code ?? 'error');
const message = (p: Promise<unknown>) => p.then(() => 'ok', (e: { message?: string }) => e.message ?? 'error');
const loggedIn = (secondsAgo: number) => ({ auth_time: Math.floor(Date.now() / 1000) - secondsAgo });

const transfer = (uid: string | undefined, data: object, claims: Record<string, unknown> = loggedIn(10)) =>
  callAs(transferOwnership, uid, data as never, claims);
const schedule = (uid: string | undefined, data: object) =>
  callAs(scheduleDeleteWorkspace, uid, { confirmName: 'Nhóm thử', ...data } as never);
const undo = (uid: string | undefined, data: object) => callAs(undoDeleteWorkspace, uid, data as never);

async function setOwned(uid: string, owned: number): Promise<void> {
  await getFirestore().collection('users').doc(uid).collection('limits').doc('workspaces').set({ owned });
}

/** Không gian đã seed, kèm bộ đếm của chủ. */
async function seed(wid: string, members: Record<string, TestRole>, owned = 1): Promise<void> {
  await seedWorkspace(wid, members);
  const owner = Object.entries(members).find(([, r]) => r === 'owner')![0];
  await setOwned(owner, owned);
}

async function setDeleteAt(wid: string, ms: number): Promise<void> {
  await getFirestore().collection('workspaces').doc(wid).update({ deleteAt: Timestamp.fromMillis(ms), deletionRequestedAt: Timestamp.now() });
}

const millis = (v: unknown) => (v as Timestamp).toMillis();

const TEAM: Record<string, TestRole> = { o: 'owner', a: 'admin', e: 'editor', c: 'commenter', v: 'viewer' };

describe('F4 trên Emulator', { skip }, () => {
  let env: Awaited<ReturnType<typeof rulesEnv>>;
  before(async () => {
    setupEmulator();
    env = await rulesEnv();
  });
  after(async () => env.cleanup());
  beforeEach(async () => clearFirestore());

  describe('đầu vào chung', () => {
    const fns = [
      ['transferOwnership', (uid: string | undefined, d: object) => transfer(uid, d)],
      ['scheduleDeleteWorkspace', schedule],
      ['undoDeleteWorkspace', undo],
    ] as const;
    for (const [name, call] of fns) {
      test(`${name}: chưa đăng nhập bị từ chối`, async () => {
        await seed(W, TEAM);
        assert.equal(await code(call(undefined, { workspaceId: W, targetUid: 'a' })), 'unauthenticated');
      });
      test(`${name}: thiếu mã không gian → invalid-argument`, async () => {
        assert.equal(await code(call('o', { targetUid: 'a' })), 'invalid-argument');
      });
      test(`${name}: không gian cá nhân → failed-precondition`, async () => {
        assert.equal(await code(call('o', { workspaceId: 'p_o', targetUid: 'a' })), 'failed-precondition');
      });
      test(`${name}: không gian không tồn tại → not-found`, async () => {
        assert.equal(await code(call('o', { workspaceId: 'khong-co', targetUid: 'a' })), 'not-found');
      });
    }
  });

  describe('ma trận vai × hàm (chỉ owner)', () => {
    for (const caller of [...ROLES, 'ngoài'] as const) {
      const uid = caller === 'ngoài' ? 'stranger' : Object.entries(TEAM).find(([, r]) => r === caller)![0];
      const expected = caller === 'owner' ? 'ok' : 'permission-denied';
      test(`${caller} → transferOwnership: ${expected}`, async () => {
        await seed(W, TEAM);
        const target = uid === 'a' ? 'e' : 'a';
        assert.equal(await code(transfer(uid, { workspaceId: W, targetUid: target })), expected);
        if (expected !== 'ok') assert.deepEqual(await membersOf(W), TEAM);
      });
      test(`${caller} → scheduleDeleteWorkspace: ${expected}`, async () => {
        await seed(W, TEAM);
        assert.equal(await code(schedule(uid, { workspaceId: W })), expected);
        assert.equal((await workspaceDoc(W))?.deleteAt !== undefined, expected === 'ok');
      });
      test(`${caller} → undoDeleteWorkspace: ${expected}`, async () => {
        await seed(W, TEAM);
        await setDeleteAt(W, Date.now() + DAY);
        assert.equal(await code(undo(uid, { workspaceId: W })), expected);
        assert.equal((await workspaceDoc(W))?.deleteAt === undefined, expected === 'ok');
      });
    }
  });

  describe('transferOwnership', () => {
    test('đổi chủ: cũ thành admin, đúng một owner, ownerUid, chỉ mục ngược, bộ đếm, nhật ký', async () => {
      await seed(W, TEAM, 2);
      await setOwned('e', 1);
      await transfer('o', { workspaceId: W, targetUid: 'e' });
      assert.deepEqual(await membersOf(W), { ...TEAM, o: 'admin', e: 'owner' });
      assert.equal((await workspaceDoc(W))?.ownerUid, 'e');
      assert.deepEqual(await membershipsOf('o'), { [W]: 'admin' });
      assert.deepEqual(await membershipsOf('e'), { [W]: 'owner' });
      assert.equal(await ownedCountOf('o'), 1);
      assert.equal(await ownedCountOf('e'), 2);
      const audit = await auditOf(W);
      assert.deepEqual(audit.map((a) => [a.action, a.actor, a.target]), [['ownership.transfer', 'o', 'e']]);
    });

    test('người nhận không phải thành viên → not-found, không đổi gì', async () => {
      await seed(W, TEAM);
      assert.equal(await code(transfer('o', { workspaceId: W, targetUid: 'stranger' })), 'not-found');
      assert.deepEqual(await membersOf(W), TEAM);
      assert.equal(await ownedCountOf('o'), 1);
      assert.equal(await ownedCountOf('stranger'), 0);
    });

    test('tự chuyển cho chính mình / thiếu targetUid → invalid-argument', async () => {
      await seed(W, TEAM);
      assert.equal(await code(transfer('o', { workspaceId: W, targetUid: 'o' })), 'invalid-argument');
      assert.equal(await code(transfer('o', { workspaceId: W })), 'invalid-argument');
    });

    for (const [label, claims] of [['đăng nhập quá 5 phút', loggedIn(301)], ['token không có auth_time', {}]] as const) {
      test(`${label} → failed-precondition recentLoginRequired`, async () => {
        await seed(W, TEAM);
        assert.equal(await code(transfer('o', { workspaceId: W, targetUid: 'a' }, claims)), 'failed-precondition');
        assert.equal(await message(transfer('o', { workspaceId: W, targetUid: 'a' }, claims)), 'recentLoginRequired');
        assert.deepEqual(await membersOf(W), TEAM);
      });
    }

    test('đăng nhập trong 5 phút thì được', async () => {
      await seed(W, TEAM);
      assert.equal(await code(transfer('o', { workspaceId: W, targetUid: 'a' }, loggedIn(290))), 'ok');
    });

    test(`người nhận đã làm chủ ${OWNED_WORKSPACE_LIMIT} không gian → resource-exhausted`, async () => {
      await seed(W, TEAM);
      await setOwned('a', OWNED_WORKSPACE_LIMIT);
      assert.equal(await code(transfer('o', { workspaceId: W, targetUid: 'a' })), 'resource-exhausted');
      assert.deepEqual(await membersOf(W), TEAM);
      assert.equal(await ownedCountOf('o'), 1);
      assert.equal(await ownedCountOf('a'), OWNED_WORKSPACE_LIMIT);
    });

    test('chủ cũ được tạo không gian mới sau khi chuyển (bộ đếm đã hạ)', async () => {
      await seed(W, TEAM, OWNED_WORKSPACE_LIMIT);
      await transfer('o', { workspaceId: W, targetUid: 'a' });
      assert.equal(await code(callAs(createWorkspace, 'o', { name: 'Mới' })), 'ok');
    });

    test('đang chờ xóa → failed-precondition pendingDeletion', async () => {
      await seed(W, TEAM);
      await setDeleteAt(W, Date.now() + DAY);
      assert.equal(await message(transfer('o', { workspaceId: W, targetUid: 'a' })), 'pendingDeletion');
      assert.deepEqual(await membersOf(W), TEAM);
    });

    test('đồng thời hai lần chuyển: chỉ một thành công, đúng một owner', async () => {
      await seed(W, TEAM);
      const results = await Promise.all(['a', 'e'].map((t) => code(transfer('o', { workspaceId: W, targetUid: t }))));
      assert.equal(results.filter((r) => r === 'ok').length, 1, results.join(','));
      const members = await membersOf(W);
      const owners = Object.entries(members).filter(([, r]) => r === 'owner').map(([u]) => u);
      assert.equal(owners.length, 1, JSON.stringify(members));
      assert.equal((await workspaceDoc(W))?.ownerUid, owners[0]);
      assert.equal(members.o, 'admin');
      assert.equal((await ownedCountOf('o')) + (await ownedCountOf('a')) + (await ownedCountOf('e')), 1);
    });

    test('đồng thời hai không gian cho cùng người nhận không vượt giới hạn', async () => {
      await seed(W, { o: 'owner', t: 'editor' });
      await seed('w2', { p: 'owner', t: 'editor' });
      await setOwned('t', OWNED_WORKSPACE_LIMIT - 1);
      const results = await Promise.all([
        code(transfer('o', { workspaceId: W, targetUid: 't' })),
        code(transfer('p', { workspaceId: 'w2', targetUid: 't' })),
      ]);
      assert.equal(results.filter((r) => r === 'ok').length, 1, results.join(','));
      assert.equal(await ownedCountOf('t'), OWNED_WORKSPACE_LIMIT);
    });
  });

  describe('scheduleDeleteWorkspace / undoDeleteWorkspace', () => {
    test('đặt deleteAt đúng 14 ngày, ghi nhật ký, giữ nguyên thành viên và bộ đếm', async () => {
      await seed(W, TEAM);
      const start = Date.now();
      const res = await schedule('o', { workspaceId: W });
      const ws = await workspaceDoc(W);
      const deleteAt = millis(ws?.deleteAt);
      assert.ok(deleteAt >= start + 14 * DAY && deleteAt <= Date.now() + 14 * DAY);
      assert.equal(res.deleteAt, deleteAt);
      assert.ok(ws?.deletionRequestedAt);
      assert.deepEqual(await membersOf(W), TEAM);
      assert.equal(await ownedCountOf('o'), 1);
      assert.deepEqual((await auditOf(W)).map((a) => [a.action, a.actor]), [['workspace.scheduleDelete', 'o']]);
    });

    test('gọi lại không gia hạn và không ghi thêm nhật ký', async () => {
      await seed(W, TEAM);
      await setDeleteAt(W, Date.now() + DAY);
      const before = millis((await workspaceDoc(W))?.deleteAt);
      const res = await schedule('o', { workspaceId: W });
      assert.equal(res.deleteAt, before);
      assert.equal(millis((await workspaceDoc(W))?.deleteAt), before);
      assert.equal((await auditOf(W)).length, 0);
    });

    test('thiếu confirmName → failed-precondition nameMismatch, không hẹn xóa', async () => {
      await seed(W, TEAM);
      assert.equal(await message(callAs(scheduleDeleteWorkspace, 'o', { workspaceId: W } as never)), 'nameMismatch');
      assert.equal((await workspaceDoc(W))?.deleteAt, undefined);
      assert.equal((await auditOf(W)).length, 0);
    });

    test('confirmName sai → failed-precondition nameMismatch; đúng thì được', async () => {
      await seed(W, TEAM);
      assert.equal(await message(schedule('o', { workspaceId: W, confirmName: 'khác' })), 'nameMismatch');
      assert.equal((await workspaceDoc(W))?.deleteAt, undefined);
      assert.equal(await code(schedule('o', { workspaceId: W, confirmName: 'Nhóm thử' })), 'ok');
    });

    test('hoàn tác trong hạn: bỏ deleteAt, ghi nhật ký', async () => {
      await seed(W, TEAM);
      await schedule('o', { workspaceId: W });
      await undo('o', { workspaceId: W });
      const ws = await workspaceDoc(W);
      assert.equal(ws?.deleteAt, undefined);
      assert.equal(ws?.deletionRequestedAt, undefined);
      assert.deepEqual((await auditOf(W)).map((a) => a.action), ['workspace.scheduleDelete', 'workspace.undoDelete']);
    });

    test('hoàn tác khi quá hạn → failed-precondition undoExpired', async () => {
      await seed(W, TEAM);
      await setDeleteAt(W, Date.now() - 1000);
      assert.equal(await message(undo('o', { workspaceId: W })), 'undoExpired');
      assert.ok((await workspaceDoc(W))?.deleteAt);
    });

    test('hoàn tác khi không chờ xóa → failed-precondition notPendingDelete', async () => {
      await seed(W, TEAM);
      assert.equal(await message(undo('o', { workspaceId: W })), 'notPendingDelete');
    });
  });

  describe('không gian đang chờ xóa không nhận thêm người', () => {
    test('preview/accept cho lỗi đồng nhất, không thêm thành viên; hoàn tác xong thì vào được', async () => {
      await seed(W, TEAM);
      await setOwned('o', 1);
      await getFirestore().collection('workspaces').doc(W).update({ memberCount: 1 });
      const { token } = (await callAs(createInvite, 'o', { workspaceId: W, role: 'viewer' } as never)) as { token: string };
      await schedule('o', { workspaceId: W });
      assert.equal(await code(callAs(previewInvite, 'n', { token } as never)), 'not-found');
      assert.equal(await code(callAs(acceptInvite, 'n', { token } as never)), 'not-found');
      assert.deepEqual(await membersOf(W), TEAM);
      assert.deepEqual(await membershipsOf('n'), {});
      await undo('o', { workspaceId: W });
      assert.equal(await code(callAs(acceptInvite, 'n', { token } as never)), 'ok');
    });
  });

  describe('purgeWorkspace', () => {
    async function seedContent(wid: string): Promise<void> {
      const ws = getFirestore().collection('workspaces').doc(wid);
      await ws.collection('invites').doc('i1').set({ role: 'viewer' });
      await ws.collection('audit').doc('a1').set({ action: 'workspace.create', actor: 'o' });
      await ws.collection('notes').doc('n1').set({ title: 'x' });
      await ws.collection('notes').doc('n1').collection('versions').doc('v1').set({ n: 1 });
    }

    async function leftovers(wid: string): Promise<string[]> {
      const ws = getFirestore().collection('workspaces').doc(wid);
      const out: string[] = (await ws.get()).exists ? [ws.path] : [];
      for (const path of ['members', 'invites', 'audit', 'notes', 'notes/n1/versions']) {
        for (const d of (await getFirestore().collection(`${ws.path}/${path}`).get()).docs) out.push(d.ref.path);
      }
      return out;
    }

    test('xóa sạch không gian quá hạn, gỡ memberships, hạ bộ đếm chủ; không đụng không gian khác', async () => {
      await seed(W, TEAM, 2);
      await seedContent(W);
      await setDeleteAt(W, Date.now() - 1000);
      await seed('w2', { o: 'owner', a: 'editor' }, 2);
      await seedContent('w2');
      await setDeleteAt('w2', Date.now() + DAY);
      await seed('w3', { x: 'owner', a: 'viewer' });

      assert.equal(await purgeExpiredWorkspaces(getFirestore()), 1);

      assert.deepEqual(await leftovers(W), []);
      assert.deepEqual(await membershipsOf('o'), { w2: 'owner' });
      assert.deepEqual(await membershipsOf('a'), { w2: 'editor', w3: 'viewer' });
      assert.deepEqual(await membershipsOf('v'), {});
      assert.equal(await ownedCountOf('o'), 1);
      assert.equal((await leftovers('w2')).length, 7);
      assert.ok(await workspaceDoc('w3'));
    });

    test('idempotent: chạy lại không hạ bộ đếm thêm', async () => {
      await seed(W, TEAM, 2);
      await setDeleteAt(W, Date.now() - 1000);
      await purgeExpiredWorkspaces(getFirestore());
      assert.equal(await purgeExpiredWorkspaces(getFirestore()), 0);
      assert.equal(await ownedCountOf('o'), 1);
    });

    test('lần trước đứt giữa chừng (đã hạ bộ đếm) thì chạy tiếp mà không hạ lần hai', async () => {
      await seed(W, TEAM, 1);
      await seedContent(W);
      await setDeleteAt(W, Date.now() - 1000);
      await getFirestore().collection('workspaces').doc(W).update({ purgeStartedAt: Timestamp.now() });
      assert.equal(await purgeExpiredWorkspaces(getFirestore()), 1);
      assert.deepEqual(await leftovers(W), []);
      assert.equal(await ownedCountOf('o'), 1);
    });

    test('xóa memberships thất bại thì giữ nguyên members để lượt sau làm lại', async () => {
      await seed(W, TEAM, 2);
      await setDeleteAt(W, Date.now() - 1000);
      const db = getFirestore();
      const broken = Object.create(db) as typeof db;
      broken.bulkWriter = () => ({ delete: () => Promise.reject(new Error('giả lỗi xóa')), close: async () => {} }) as never;

      assert.equal(await purgeExpiredWorkspaces(broken), 0);
      assert.deepEqual(await membersOf(W), TEAM);

      assert.equal(await purgeExpiredWorkspaces(db), 1);
      assert.deepEqual(await membershipsOf('v'), {});
      assert.equal(await ownedCountOf('o'), 1);
    });

    test('hai lượt chạy đồng thời chỉ hạ bộ đếm một lần', async () => {
      await seed(W, TEAM, 2);
      await setDeleteAt(W, Date.now() - 1000);
      await Promise.all([purgeExpiredWorkspaces(getFirestore()), purgeExpiredWorkspaces(getFirestore())]);
      assert.equal(await ownedCountOf('o'), 1);
      assert.deepEqual(await leftovers(W), []);
    });

    test('đã bắt đầu xóa thì không hoàn tác được', async () => {
      await seed(W, TEAM);
      await setDeleteAt(W, Date.now() + DAY);
      await getFirestore().collection('workspaces').doc(W).update({ purgeStartedAt: Timestamp.now() });
      assert.equal(await message(undo('o', { workspaceId: W })), 'undoExpired');
    });

    test('hàm lịch gọi được và xóa không gian quá hạn', async () => {
      await seed(W, TEAM);
      await setDeleteAt(W, Date.now() - 1000);
      await purgeWorkspace.run({} as never);
      assert.equal(await workspaceDoc(W), undefined);
    });
  });
});
