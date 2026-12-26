// Q177 (R3-DESIGN lát F3): createInvite, previewInvite, acceptInvite, revokeInvite. Chạy trên Firestore Emulator (xem functions/README.md).
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';
import { acceptInvite } from './acceptInvite';
import { createInvite } from './createInvite';
import { PLAN_LIMITS, RATE_LIMITS } from './limits';
import { previewInvite } from './previewInvite';
import { revokeInvite } from './revokeInvite';
import {
  ROLES, type TestRole, auditOf, callAs, clearFirestore, dumpAll, invitesOf, membersOf, membershipsOf, patchInvite, rulesEnv, seedWorkspace,
  setMemberCount, setupEmulator, skipReason, workspaceDoc,
} from './testing/emulator';

const skip = skipReason();
const W = 'w1';
const code = (p: Promise<unknown>) => p.then(() => 'ok', (e: { code?: string }) => e.code ?? 'error');
const fail = (p: Promise<unknown>) => p.then(() => ({ code: 'ok', message: '' }), (e: { code?: string; message?: string }) => ({ code: e.code ?? 'error', message: e.message ?? '' }));

describe('F3 lời mời trên Emulator', { skip }, () => {
  let env: Awaited<ReturnType<typeof rulesEnv>>;
  before(async () => {
    setupEmulator();
    env = await rulesEnv();
  });
  after(async () => env.cleanup());
  beforeEach(async () => clearFirestore());

  const mk = async (uid: string, data: object = {}) => callAs(createInvite, uid, { workspaceId: W, ...data } as never);
  const accept = (uid: string | undefined, token: string) => callAs(acceptInvite, uid, { token } as never);
  const preview = (uid: string | undefined, token: string) => callAs(previewInvite, uid, { token } as never);

  describe('createInvite', () => {
    const callers: (TestRole | 'stranger')[] = [...ROLES, 'stranger'];
    for (const caller of callers) {
      const want = caller === 'owner' || caller === 'admin' ? 'ok' : 'permission-denied';
      test(`${caller} tạo lời mời: ${want}`, async () => {
        const members: Record<string, TestRole> = { o: 'owner' };
        if (caller !== 'stranger' && caller !== 'owner') members.c = caller;
        await seedWorkspace(W, members);
        const uid = caller === 'owner' ? 'o' : 'c';
        assert.equal(await code(mk(uid)), want);
        assert.equal(Object.keys(await invitesOf(W)).length, want === 'ok' ? 1 : 0);
      });
    }

    test('chưa đăng nhập bị từ chối; thiếu mã không gian; không gian không tồn tại; không gian cá nhân', async () => {
      await seedWorkspace(W, { o: 'owner' });
      await seedWorkspace('p_abc', { abc: 'owner' });
      assert.equal(await code(callAs(createInvite, undefined, { workspaceId: W } as never)), 'unauthenticated');
      assert.equal(await code(callAs(createInvite, 'o', {} as never)), 'invalid-argument');
      assert.equal(await code(mk('o', { workspaceId: 'khongco' })), 'not-found');
      assert.equal(await code(callAs(createInvite, 'abc', { workspaceId: 'p_abc' } as never)), 'failed-precondition');
    });

    test('mặc định: vai editor, hạn 7 ngày, một lượt; trả token có tiền tố mã không gian; chỉ lưu băm, id = 16 ký tự đầu của băm', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const before = Date.now();
      const r = await mk('o');
      assert.ok(r.token.startsWith(`${W}.`));
      assert.ok(r.token.length >= W.length + 1 + 43, 'ít nhất 256 bit ngẫu nhiên');
      const inv = (await invitesOf(W))[r.inviteId];
      assert.equal(r.inviteId.length, 16);
      assert.equal(inv.role, 'editor');
      assert.equal(inv.maxUses, 1);
      assert.equal(inv.uses, 0);
      assert.equal(inv.createdBy, 'o');
      assert.match(String(inv.tokenHash), /^[0-9a-f]{64}$/);
      assert.ok(String(inv.tokenHash).startsWith(r.inviteId));
      const days = ((inv.expiresAt as { toMillis(): number }).toMillis() - before) / 86400000;
      assert.ok(days > 6.99 && days < 7.01, String(days));
    });

    test('vai: viewer/commenter/editor ai cũng mời được; admin chỉ owner mời; owner và vai lạ không hợp lệ', async () => {
      await seedWorkspace(W, { o: 'owner', a: 'admin' });
      for (const role of ['viewer', 'commenter', 'editor']) {
        assert.equal(await code(mk('a', { role })), 'ok', role);
        assert.equal(await code(mk('o', { role })), 'ok', role);
      }
      assert.equal(await code(mk('o', { role: 'admin' })), 'ok');
      assert.equal(await code(mk('a', { role: 'admin' })), 'permission-denied');
      for (const role of ['owner', 'root', '', 5]) assert.equal(await code(mk('o', { role })), 'invalid-argument', String(role));
    });

    test('hạn và số lượt: biên hợp lệ và không hợp lệ', async () => {
      await seedWorkspace(W, { o: 'owner' });
      assert.equal(await code(mk('o', { expiresInDays: 30, maxUses: 100 })), 'ok');
      assert.equal(await code(mk('o', { expiresInDays: 1, maxUses: 1 })), 'ok');
      for (const d of [0, 31, -1, 1.5, 'x']) assert.equal(await code(mk('o', { expiresInDays: d })), 'invalid-argument', `days ${d}`);
      for (const n of [0, 101, -3, 2.5, 'x']) assert.equal(await code(mk('o', { maxUses: n })), 'invalid-argument', `uses ${n}`);
    });

    test(`tối đa ${PLAN_LIMITS.free.activeInvites} lời mời còn hiệu lực; hết hạn/thu hồi không tính`, async () => {
      await seedWorkspace(W, { o: 'owner' });
      const made: { inviteId: string }[] = [];
      for (let i = 0; i < PLAN_LIMITS.free.activeInvites; i++) made.push(await mk('o'));
      assert.equal(await code(mk('o')), 'resource-exhausted');
      await callAs(revokeInvite, 'o', { workspaceId: W, inviteId: made[0].inviteId } as never);
      await patchInvite(W, made[1].inviteId, { expiresAt: new Date(Date.now() - 1000) });
      assert.equal(await code(mk('o')), 'ok');
      assert.equal(await code(mk('o')), 'ok');
      assert.equal(await code(mk('o')), 'resource-exhausted');
    });

    test(`giới hạn tần suất tạo: ${RATE_LIMITS.createPerHour} lần/giờ/người; người khác không bị ảnh hưởng`, async () => {
      await seedWorkspace(W, { o: 'owner', a: 'admin' });
      await seedWorkspace('w2', { o: 'owner' });
      for (let i = 0; i < RATE_LIMITS.createPerHour; i++) {
        const r = await code(callAs(createInvite, 'o', { workspaceId: i % 2 ? W : 'w2', maxUses: 1 } as never));
        assert.ok(r === 'ok' || r === 'resource-exhausted', r);
      }
      assert.equal(await code(callAs(createInvite, 'o', { workspaceId: 'w2' } as never)), 'resource-exhausted');
      assert.equal(await code(mk('a')), 'ok');
    });

    test('nhật ký chỉ có mã lời mời và vai, không có token', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const r = await mk('o', { role: 'viewer' });
      const audit = (await auditOf(W)).filter((a) => a.action === 'invite.create');
      assert.equal(audit.length, 1);
      assert.equal(audit[0].actor, 'o');
      assert.deepEqual(audit[0].detail, { inviteId: r.inviteId, role: 'viewer' });
      assert.ok(!JSON.stringify(audit).includes(r.token));
    });
  });

  describe('previewInvite', () => {
    test('token hợp lệ: tên không gian và vai; không lộ danh sách thành viên hay mã người', async () => {
      await seedWorkspace(W, { o: 'owner', x: 'editor' }, 'Nhóm Hoa');
      const { token } = await mk('o', { role: 'viewer' });
      const p = await preview('u9', token);
      assert.deepEqual(p, { workspaceName: 'Nhóm Hoa', role: 'viewer' });
    });

    test('mọi lý do hỏng cho CÙNG một lỗi và thông báo: sai, thiếu, hết hạn, thu hồi, hết lượt, không gian không có, sai tiền tố', async () => {
      await seedWorkspace(W, { o: 'owner', m1: 'viewer' });
      const good = await mk('o');
      const expired = await mk('o');
      await patchInvite(W, expired.inviteId, { expiresAt: new Date(Date.now() - 1000) });
      const revoked = await mk('o');
      await callAs(revokeInvite, 'o', { workspaceId: W, inviteId: revoked.inviteId } as never);
      const used = await mk('o');
      await accept('u1', used.token);
      const tokens = [
        `${W}.khongphaitoken`, '', 'khongcodau', `khongco.${good.token.split('.')[1]}`, expired.token, revoked.token, used.token, `${W}.${good.token.split('.')[1]}x`,
      ];
      const seen = new Set<string>();
      for (const t of tokens) {
        const e = await fail(preview('u9', t));
        assert.equal(e.code, 'not-found', t);
        seen.add(e.message);
      }
      assert.equal(seen.size, 1, [...seen].join(' | '));
      assert.equal((await fail(accept('u9', tokens[0]))).message, [...seen][0]);
    });

    test('chưa đăng nhập bị từ chối; không ghi gì', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const { token } = await mk('o');
      assert.equal(await code(preview(undefined, token)), 'unauthenticated');
    });

    test(`giới hạn tần suất: ${RATE_LIMITS.checkPerMinute} lần/phút/người, tính cả lần đoán sai`, async () => {
      await seedWorkspace(W, { o: 'owner' });
      for (let i = 0; i < RATE_LIMITS.checkPerMinute; i++) assert.equal(await code(preview('doan', `${W}.sai${i}`)), 'not-found');
      assert.equal(await code(preview('doan', `${W}.sai`)), 'resource-exhausted');
      const { token } = await mk('o');
      assert.equal(await code(preview('nguoikhac', token)), 'ok');
    });
  });

  describe('acceptInvite', () => {
    test('thành công: thêm thành viên đúng vai, chỉ mục ngược, memberCount, uses, nhật ký (không có token)', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const { token, inviteId } = await mk('o', { role: 'commenter', maxUses: 3 });
      const r = await accept('u1', token);
      assert.deepEqual(r, { workspaceId: W, role: 'commenter', alreadyMember: false });
      assert.equal((await membersOf(W)).u1, 'commenter');
      assert.deepEqual(await membershipsOf('u1'), { [W]: 'commenter' });
      assert.equal((await workspaceDoc(W))?.memberCount, 2);
      const inv = (await invitesOf(W))[inviteId];
      assert.equal(inv.uses, 1);
      assert.ok(inv.lastUsedAt);
      const joins = (await auditOf(W)).filter((a) => a.action === 'member.join');
      assert.equal(joins.length, 1);
      assert.equal(joins[0].actor, 'u1');
      assert.deepEqual(joins[0].detail, { via: 'link', inviteId, role: 'commenter' });
      assert.ok(!(await dumpAll()).includes(token.split('.')[1]), 'token thô không có ở bất kỳ đâu trong Firestore');
    });

    test('ghi members có invitedBy và joinedVia', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const { token } = await mk('o');
      await accept('u1', token);
      const snap = await (await import('firebase-admin/firestore')).getFirestore().collection('workspaces').doc(W).collection('members').doc('u1').get();
      assert.equal(snap.data()?.invitedBy, 'o');
      assert.equal(snap.data()?.joinedVia, 'link');
    });

    test('chưa đăng nhập, thiếu token: bị từ chối', async () => {
      assert.equal(await code(accept(undefined, 'x.y')), 'unauthenticated');
      assert.equal(await code(callAs(acceptInvite, 'u1', {} as never)), 'not-found', 'thiếu token cũng cho lỗi đồng nhất');
    });

    test('idempotent: chính người đó nhận lại (kể cả khi lời mời đã hết lượt/hết hạn) thành công, không đổi uses, vai, memberCount', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const { token, inviteId } = await mk('o');
      await accept('u1', token);
      const again = await accept('u1', token);
      assert.deepEqual(again, { workspaceId: W, role: 'editor', alreadyMember: true });
      await patchInvite(W, inviteId, { expiresAt: new Date(Date.now() - 1000) });
      assert.equal((await accept('u1', token)).alreadyMember, true);
      assert.equal((await invitesOf(W))[inviteId].uses, 1);
      assert.equal((await workspaceDoc(W))?.memberCount, 2);
      assert.equal((await auditOf(W)).filter((a) => a.action === 'member.join').length, 1);
    });

    test('không hạ vai: người đã có vai cao hơn nhận lời mời thấp hơn vẫn giữ vai, không tốn lượt', async () => {
      await seedWorkspace(W, { o: 'owner', a: 'admin' });
      const { token, inviteId } = await mk('o', { role: 'viewer' });
      assert.equal((await accept('a', token)).role, 'admin');
      assert.equal((await accept('o', token)).role, 'owner');
      assert.deepEqual(await membersOf(W), { o: 'owner', a: 'admin' });
      assert.equal((await invitesOf(W))[inviteId].uses, 0);
    });

    test('không nâng vai: người đã là viewer nhận lời mời editor vẫn là viewer', async () => {
      await seedWorkspace(W, { o: 'owner', v: 'viewer' });
      const { token } = await mk('o', { role: 'editor' });
      assert.equal((await accept('v', token)).role, 'viewer');
      assert.equal((await membersOf(W)).v, 'viewer');
    });

    test('hết hạn, thu hồi, hết lượt: cùng một lỗi not-found, không thêm ai', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const exp = await mk('o');
      await patchInvite(W, exp.inviteId, { expiresAt: new Date(Date.now() - 1000) });
      const rev = await mk('o');
      await callAs(revokeInvite, 'o', { workspaceId: W, inviteId: rev.inviteId } as never);
      const one = await mk('o');
      await accept('u1', one.token);
      for (const t of [exp.token, rev.token, one.token]) assert.equal(await code(accept('u2', t)), 'not-found');
      assert.deepEqual(Object.keys(await membersOf(W)).sort(), ['o', 'u1']);
    });

    test(`giới hạn ${PLAN_LIMITS.free.members} thành viên (gói free): người thứ ${PLAN_LIMITS.free.members + 1} bị từ chối và không tốn lượt`, async () => {
      await seedWorkspace(W, { o: 'owner' });
      const { token, inviteId } = await mk('o', { maxUses: 100 });
      for (let i = 1; i < PLAN_LIMITS.free.members; i++) await accept(`u${i}`, token);
      assert.equal((await workspaceDoc(W))?.memberCount, PLAN_LIMITS.free.members);
      assert.equal(await code(accept('thua', token)), 'resource-exhausted');
      assert.equal((await invitesOf(W))[inviteId].uses, PLAN_LIMITS.free.members - 1);
      assert.ok(!('thua' in (await membersOf(W))));
    });

    test('đồng thời: hai người nhận cùng lúc lượt cuối (maxUses 1): chỉ một thành công', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const { token, inviteId } = await mk('o');
      const r = await Promise.all([code(accept('u1', token)), code(accept('u2', token))]);
      assert.deepEqual([...r].sort(), ['not-found', 'ok']);
      assert.equal(Object.keys(await membersOf(W)).length, 2);
      assert.equal((await invitesOf(W))[inviteId].uses, 1);
      assert.equal((await workspaceDoc(W))?.memberCount, 2);
    });

    test('đồng thời: nhiều người cùng nhận khi chỉ còn một chỗ theo gói: đúng một người vào, memberCount khớp', async () => {
      await seedWorkspace(W, { o: 'owner' });
      await setMemberCount(W, PLAN_LIMITS.free.members - 1);
      const { token } = await mk('o', { maxUses: 100 });
      const r = await Promise.all(['a', 'b', 'c', 'd'].map((u) => code(accept(u, token))));
      assert.equal(r.filter((x) => x === 'ok').length, 1, r.join(','));
      assert.equal((await workspaceDoc(W))?.memberCount, PLAN_LIMITS.free.members);
    });

    test('đồng thời: cùng một người nhận hai lần cùng lúc: cả hai thành công, chỉ tính một lượt và một thành viên', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const { token, inviteId } = await mk('o', { maxUses: 5 });
      const r = await Promise.all([code(accept('u1', token)), code(accept('u1', token))]);
      assert.deepEqual(r, ['ok', 'ok']);
      assert.equal((await invitesOf(W))[inviteId].uses, 1);
      assert.equal((await workspaceDoc(W))?.memberCount, 2);
    });

    test('người đã bị đuổi dùng lại lời mời còn hiệu lực thì vào lại được (tốn một lượt)', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const { token, inviteId } = await mk('o', { maxUses: 5 });
      await accept('u1', token);
      const { removeMember } = await import('./removeMember');
      await callAs(removeMember, 'o', { workspaceId: W, targetUid: 'u1' } as never);
      assert.equal((await accept('u1', token)).alreadyMember, false);
      assert.equal((await invitesOf(W))[inviteId].uses, 2);
    });
  });

  describe('revokeInvite', () => {
    const callers: (TestRole | 'stranger')[] = [...ROLES, 'stranger'];
    for (const caller of callers) {
      const want = caller === 'owner' || caller === 'admin' ? 'ok' : 'permission-denied';
      test(`${caller} thu hồi: ${want}`, async () => {
        const members: Record<string, TestRole> = { o: 'owner' };
        if (caller !== 'stranger' && caller !== 'owner') members.c = caller;
        await seedWorkspace(W, members);
        const { inviteId, token } = await mk('o');
        const uid = caller === 'owner' ? 'o' : 'c';
        assert.equal(await code(callAs(revokeInvite, uid, { workspaceId: W, inviteId } as never)), want);
        assert.equal(Boolean((await invitesOf(W))[inviteId].revokedAt), want === 'ok');
        if (want === 'ok') assert.equal(await code(accept('u1', token)), 'not-found');
      });
    }

    test('không có lời mời: not-found; thu hồi lại: thành công, không ghi nhật ký thêm; chưa đăng nhập bị từ chối', async () => {
      await seedWorkspace(W, { o: 'owner' });
      const { inviteId } = await mk('o');
      assert.equal(await code(callAs(revokeInvite, 'o', { workspaceId: W, inviteId: 'khongco' } as never)), 'not-found');
      assert.equal(await code(callAs(revokeInvite, undefined, { workspaceId: W, inviteId } as never)), 'unauthenticated');
      await callAs(revokeInvite, 'o', { workspaceId: W, inviteId } as never);
      await callAs(revokeInvite, 'o', { workspaceId: W, inviteId } as never);
      assert.equal((await auditOf(W)).filter((a) => a.action === 'invite.revoke').length, 1);
    });

    test('admin không thu hồi được lời mời vai admin do owner tạo', async () => {
      await seedWorkspace(W, { o: 'owner', a: 'admin' });
      const { inviteId } = await mk('o', { role: 'admin' });
      assert.equal(await code(callAs(revokeInvite, 'a', { workspaceId: W, inviteId } as never)), 'permission-denied');
      assert.equal(await code(callAs(revokeInvite, 'o', { workspaceId: W, inviteId } as never)), 'ok');
    });
  });

  test('Rules thật (R1): owner đọc được lời mời; thành viên thường và người lạ không; không ai ghi', async () => {
    await seedWorkspace(W, { o: 'owner', e: 'editor' });
    await mk('o');
    const { getDocs, collection, setDoc, doc } = await import('firebase/firestore');
    const { assertFails, assertSucceeds } = await import('@firebase/rules-unit-testing');
    await assertSucceeds(getDocs(collection(env.authenticatedContext('o').firestore(), 'workspaces', W, 'invites')));
    await assertFails(getDocs(collection(env.authenticatedContext('e').firestore(), 'workspaces', W, 'invites')));
    await assertFails(getDocs(collection(env.authenticatedContext('xa').firestore(), 'workspaces', W, 'invites')));
    await assertFails(setDoc(doc(env.authenticatedContext('o').firestore(), 'workspaces', W, 'invites', 'x'), { tokenHash: 'x' }));
  });
});
