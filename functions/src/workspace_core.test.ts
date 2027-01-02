// Q174 (R3-DESIGN lát F2): createWorkspace (kind, memberCount, memberships, giới hạn), setMemberRole, removeMember, leaveWorkspace.
// Ma trận vai × hàm so với một "nhà tiên tri" độc lập viết ngay trong test; chạy trên Firestore Emulator (xem functions/README.md).
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';
import { createWorkspace } from './workspace';
import { setMemberRole } from './setMemberRole';
import { removeMember } from './removeMember';
import { leaveWorkspace } from './leaveWorkspace';
import { OWNED_WORKSPACE_LIMIT } from './limits';
import {
  ROLES, type TestRole, auditOf, callAs, clearFirestore, membersOf, membershipsOf, ownedCountOf, rulesEnv, seedWorkspace, setupEmulator,
  skipReason, workspaceCount, workspaceDoc,
} from './testing/emulator';

const skip = skipReason();
const W = 'w1';
const code = (p: Promise<unknown>) => p.then(() => 'ok', (e: { code?: string }) => e.code ?? 'error');

describe('F2 trên Emulator', { skip }, () => {
  let env: Awaited<ReturnType<typeof rulesEnv>>;
  before(async () => {
    setupEmulator();
    env = await rulesEnv();
  });
  after(async () => env.cleanup());
  beforeEach(async () => clearFirestore());

  describe('createWorkspace', () => {
    test('ghi kind shared, memberCount 1, chủ, chỉ mục ngược, bộ đếm và nhật ký', async () => {
      const { workspaceId } = await callAs(createWorkspace, 'u1', { name: 'Nhóm' });
      const ws = await workspaceDoc(workspaceId);
      assert.equal(ws?.kind, 'shared');
      assert.equal(ws?.memberCount, 1);
      assert.equal(ws?.ownerUid, 'u1');
      assert.deepEqual(await membershipsOf('u1'), { [workspaceId]: 'owner' });
      assert.equal(await ownedCountOf('u1'), 1);
      const audit = await auditOf(workspaceId);
      assert.deepEqual(audit.map((a) => [a.action, a.actor]), [['workspace.create', 'u1']]);
    });

    test(`giới hạn ${OWNED_WORKSPACE_LIMIT} không gian làm chủ: cái thứ ${OWNED_WORKSPACE_LIMIT + 1} bị từ chối, không tạo gì`, async () => {
      for (let i = 0; i < OWNED_WORKSPACE_LIMIT; i++) await callAs(createWorkspace, 'u1', { name: `N${i}` });
      assert.equal(await code(callAs(createWorkspace, 'u1', { name: 'thừa' })), 'resource-exhausted');
      assert.equal(await workspaceCount(), OWNED_WORKSPACE_LIMIT);
      assert.equal(await ownedCountOf('u1'), OWNED_WORKSPACE_LIMIT);
    });

    test('chỉ tính không gian MÌNH làm chủ, không tính không gian mình chỉ là thành viên', async () => {
      for (let i = 0; i < 5; i++) await seedWorkspace(`other${i}`, { boss: 'owner', u1: 'editor' });
      for (let i = 0; i < OWNED_WORKSPACE_LIMIT; i++) await callAs(createWorkspace, 'u1', { name: `N${i}` });
      assert.equal(await ownedCountOf('u1'), OWNED_WORKSPACE_LIMIT);
    });

    test('người khác không bị ảnh hưởng bởi giới hạn của u1', async () => {
      for (let i = 0; i < OWNED_WORKSPACE_LIMIT; i++) await callAs(createWorkspace, 'u1', { name: `N${i}` });
      await callAs(createWorkspace, 'u2', { name: 'Của u2' });
    });

    test('đồng thời: 6 lần gọi cùng lúc chỉ thành công đúng giới hạn', async () => {
      const results = await Promise.all(Array.from({ length: 6 }, (_, i) => code(callAs(createWorkspace, 'u1', { name: `N${i}` }))));
      assert.equal(results.filter((r) => r === 'ok').length, OWNED_WORKSPACE_LIMIT, results.join(','));
      assert.equal(await workspaceCount(), OWNED_WORKSPACE_LIMIT);
      assert.equal(await ownedCountOf('u1'), OWNED_WORKSPACE_LIMIT);
    });
  });

  describe('đầu vào chung của setMemberRole / removeMember / leaveWorkspace', () => {
    const fns = [
      ['setMemberRole', (uid: string | undefined, d: object) => callAs(setMemberRole, uid, d as never)],
      ['removeMember', (uid: string | undefined, d: object) => callAs(removeMember, uid, d as never)],
      ['leaveWorkspace', (uid: string | undefined, d: object) => callAs(leaveWorkspace, uid, d as never)],
    ] as const;
    for (const [name, call] of fns) {
      test(`${name}: chưa đăng nhập bị từ chối`, async () => {
        await seedWorkspace(W, { o: 'owner', t: 'viewer' });
        assert.equal(await code(call(undefined, { workspaceId: W, targetUid: 't', role: 'viewer' })), 'unauthenticated');
      });
      test(`${name}: thiếu mã không gian bị từ chối (invalid-argument)`, async () => {
        assert.equal(await code(call('o', { targetUid: 't', role: 'viewer' })), 'invalid-argument');
      });
      test(`${name}: không gian không tồn tại (not-found)`, async () => {
        assert.equal(await code(call('o', { workspaceId: 'khongco', targetUid: 't', role: 'viewer' })), 'not-found');
      });
      test(`${name}: không gian cá nhân p_… bị từ chối (failed-precondition)`, async () => {
        await seedWorkspace('p_abc', { abc: 'owner', t: 'viewer' });
        assert.equal(await code(call('abc', { workspaceId: 'p_abc', targetUid: 't', role: 'viewer' })), 'failed-precondition');
      });
    }
  });

  describe('setMemberRole: ma trận người gọi × vai hiện tại của đích × vai mới', () => {
    const callerRoles: (TestRole | 'stranger')[] = [...ROLES, 'stranger'];
    const newRoles = [...ROLES]; // 'owner' không bao giờ gán được qua hàm này (chuyển quyền là hàm riêng)
    /** Nhà tiên tri: kết quả mong đợi theo R3-DESIGN mục 4. */
    function expected(caller: TestRole | 'stranger', target: TestRole, next: TestRole): string {
      if (next === 'owner') return 'invalid-argument';
      if (caller === 'stranger') return 'permission-denied';
      if (caller !== 'owner' && caller !== 'admin') return 'permission-denied';
      if (target === 'owner') return 'permission-denied';
      if (caller === 'admin' && (target === 'admin' || next === 'admin')) return 'permission-denied';
      return 'ok';
    }
    for (const caller of callerRoles) {
      for (const target of ROLES) {
        if (caller === 'owner' && target === 'owner') continue; // cùng một người
        for (const next of newRoles) {
          const want = expected(caller, target, next);
          test(`${caller} đặt ${target} → ${next}: ${want}`, async () => {
            const members: Record<string, TestRole> = { t: target };
            if (caller !== 'stranger') members.c = caller;
            if (!Object.values(members).includes('owner')) members.o = 'owner';
            await seedWorkspace(W, members);
            const got = await code(callAs(setMemberRole, 'c', { workspaceId: W, targetUid: 't', role: next }));
            assert.equal(got, want);
            const after = await membersOf(W);
            assert.equal(after.t, want === 'ok' ? next : target, 'vai của đích');
            assert.equal(Object.values(after).filter((r) => r === 'owner').length, 1, 'luôn đúng một owner');
            if (want === 'ok') assert.equal((await membershipsOf('t'))[W], next, 'chỉ mục ngược đổi theo');
            const audit = (await auditOf(W)).filter((a) => a.action === 'member.setRole');
            assert.equal(audit.length, want === 'ok' ? 1 : 0, 'nhật ký chỉ khi thành công');
          });
        }
      }
    }

    test('không tự đổi vai của chính mình (kể cả owner, admin)', async () => {
      await seedWorkspace(W, { o: 'owner', a: 'admin' });
      assert.equal(await code(callAs(setMemberRole, 'a', { workspaceId: W, targetUid: 'a', role: 'owner' })), 'invalid-argument');
      assert.equal(await code(callAs(setMemberRole, 'a', { workspaceId: W, targetUid: 'a', role: 'editor' })), 'permission-denied');
      assert.equal(await code(callAs(setMemberRole, 'o', { workspaceId: W, targetUid: 'o', role: 'editor' })), 'permission-denied');
      assert.deepEqual(await membersOf(W), { o: 'owner', a: 'admin' });
    });

    test('đích không phải thành viên (not-found)', async () => {
      await seedWorkspace(W, { o: 'owner' });
      assert.equal(await code(callAs(setMemberRole, 'o', { workspaceId: W, targetUid: 'xa', role: 'viewer' })), 'not-found');
    });

    test('vai không hợp lệ (invalid-argument)', async () => {
      await seedWorkspace(W, { o: 'owner', t: 'viewer' });
      for (const role of ['root', '', undefined, 5]) {
        assert.equal(await code(callAs(setMemberRole, 'o', { workspaceId: W, targetUid: 't', role } as never)), 'invalid-argument', String(role));
      }
    });
  });

  describe('removeMember: ma trận người gọi × vai của đích', () => {
    const callerRoles: (TestRole | 'stranger')[] = [...ROLES, 'stranger'];
    function expected(caller: TestRole | 'stranger', target: TestRole): string {
      if (caller === 'stranger') return 'permission-denied';
      if (caller !== 'owner' && caller !== 'admin') return 'permission-denied';
      if (target === 'owner') return 'permission-denied';
      if (caller === 'admin' && target === 'admin') return 'permission-denied';
      return 'ok';
    }
    for (const caller of callerRoles) {
      for (const target of ROLES) {
        if (caller === 'owner' && target === 'owner') continue;
        const want = expected(caller, target);
        test(`${caller} đuổi ${target}: ${want}`, async () => {
          const members: Record<string, TestRole> = { t: target };
          if (caller !== 'stranger') members.c = caller;
          if (!Object.values(members).includes('owner')) members.o = 'owner';
          await seedWorkspace(W, members);
          const before = Object.keys(members).length;
          assert.equal(await code(callAs(removeMember, 'c', { workspaceId: W, targetUid: 't' })), want);
          const after = await membersOf(W);
          assert.equal('t' in after, want !== 'ok', 'đích còn/mất');
          assert.equal((await workspaceDoc(W))?.memberCount, want === 'ok' ? before - 1 : before, 'memberCount');
          assert.equal(W in (await membershipsOf('t')), want !== 'ok', 'chỉ mục ngược');
          assert.equal((await auditOf(W)).filter((a) => a.action === 'member.remove').length, want === 'ok' ? 1 : 0);
          assert.equal(Object.values(after).filter((r) => r === 'owner').length, 1);
        });
      }
    }

    test('không tự đuổi mình (dùng leaveWorkspace)', async () => {
      await seedWorkspace(W, { o: 'owner', a: 'admin' });
      assert.equal(await code(callAs(removeMember, 'a', { workspaceId: W, targetUid: 'a' })), 'permission-denied');
    });

    test('đích không phải thành viên (not-found)', async () => {
      await seedWorkspace(W, { o: 'owner' });
      assert.equal(await code(callAs(removeMember, 'o', { workspaceId: W, targetUid: 'xa' })), 'not-found');
    });

    test('đồng thời: hai lần đuổi cùng một người, chỉ một lần thành công và memberCount giảm đúng một', async () => {
      await seedWorkspace(W, { o: 'owner', a: 'admin', t: 'editor' });
      const r = await Promise.all([code(callAs(removeMember, 'o', { workspaceId: W, targetUid: 't' })), code(callAs(removeMember, 'a', { workspaceId: W, targetUid: 't' }))]);
      assert.deepEqual([...r].sort(), ['not-found', 'ok']);
      assert.equal((await workspaceDoc(W))?.memberCount, 2);
    });

    test('đồng thời: bị đuổi và tự rời cùng lúc, memberCount vẫn khớp số thành viên thật', async () => {
      await seedWorkspace(W, { o: 'owner', t: 'editor', e: 'viewer' });
      await Promise.all([code(callAs(removeMember, 'o', { workspaceId: W, targetUid: 't' })), code(callAs(leaveWorkspace, 't', { workspaceId: W }))]);
      const m = await membersOf(W);
      assert.equal((await workspaceDoc(W))?.memberCount, Object.keys(m).length);
      assert.ok(!('t' in m));
    });
  });

  describe('leaveWorkspace', () => {
    for (const role of ROLES) {
      test(`${role} rời khi còn người khác`, async () => {
        const members: Record<string, TestRole> = { c: role };
        if (role !== 'owner') members.o = 'owner';
        else members.x = 'viewer';
        await seedWorkspace(W, members);
        const want = role === 'owner' ? 'failed-precondition' : 'ok';
        assert.equal(await code(callAs(leaveWorkspace, 'c', { workspaceId: W })), want);
        assert.equal('c' in (await membersOf(W)), want !== 'ok');
        assert.equal(W in (await membershipsOf('c')), want !== 'ok');
        assert.equal((await workspaceDoc(W))?.memberCount, want === 'ok' ? 1 : 2);
        assert.equal((await auditOf(W)).filter((a) => a.action === 'member.leave').length, want === 'ok' ? 1 : 0);
      });
    }

    test('owner là người duy nhất: không rời được (đi đường xóa không gian)', async () => {
      await seedWorkspace(W, { o: 'owner' });
      assert.equal(await code(callAs(leaveWorkspace, 'o', { workspaceId: W })), 'failed-precondition');
      assert.deepEqual(await membersOf(W), { o: 'owner' });
    });

    test('người không thuộc không gian không rời được (permission-denied)', async () => {
      await seedWorkspace(W, { o: 'owner' });
      assert.equal(await code(callAs(leaveWorkspace, 'xa', { workspaceId: W })), 'permission-denied');
    });

    test('đồng thời: bốn người cùng rời, memberCount khớp số thành viên còn lại', async () => {
      await seedWorkspace(W, { o: 'owner', a: 'admin', b: 'editor', c: 'commenter', d: 'viewer' });
      const r = await Promise.all(['a', 'b', 'c', 'd'].map((u) => code(callAs(leaveWorkspace, u, { workspaceId: W }))));
      assert.deepEqual(r, ['ok', 'ok', 'ok', 'ok']);
      assert.deepEqual(await membersOf(W), { o: 'owner' });
      assert.equal((await workspaceDoc(W))?.memberCount, 1);
    });
  });
});
