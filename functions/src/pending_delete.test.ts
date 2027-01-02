// Q182: khi không gian đang chờ xóa, Functions chặn mở rộng quyền (setMemberRole, createInvite) nhưng vẫn cho thu quyền và rời;
// Rules thật chặn ghi dữ liệu cho tới khi hoàn tác. Chạy trên Firestore Emulator (xem functions/README.md).
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, getDoc, setDoc } from 'firebase/firestore';
import { createInvite } from './createInvite';
import { leaveWorkspace } from './leaveWorkspace';
import { removeMember } from './removeMember';
import { revokeInvite } from './revokeInvite';
import { scheduleDeleteWorkspace } from './scheduleDeleteWorkspace';
import { setMemberRole } from './setMemberRole';
import { undoDeleteWorkspace } from './undoDeleteWorkspace';
import { type TestRole, callAs, clearFirestore, invitesOf, membersOf, rulesEnv, seedWorkspace, setupEmulator, skipReason } from './testing/emulator';

const skip = skipReason();
const W = 'w1';
const TEAM: Record<string, TestRole> = { o: 'owner', a: 'admin', e: 'editor', v: 'viewer' };
const outcome = (p: Promise<unknown>) => p.then(() => 'ok', (e: { code?: string; message?: string }) => `${e.code}:${e.message}`);
const schedule = () => callAs(scheduleDeleteWorkspace, 'o', { workspaceId: W, confirmName: 'Nhóm thử' } as never);
const setRole = (uid: string) => callAs(setMemberRole, uid, { workspaceId: W, targetUid: 'v', role: 'editor' } as never);
const invite = (uid: string) => callAs(createInvite, uid, { workspaceId: W } as never) as Promise<{ inviteId: string }>;

describe('Q182 trên Emulator', { skip }, () => {
  let env: Awaited<ReturnType<typeof rulesEnv>>;
  before(async () => {
    setupEmulator();
    env = await rulesEnv();
  });
  after(async () => env.cleanup());
  beforeEach(async () => {
    await clearFirestore();
    await seedWorkspace(W, TEAM);
  });

  for (const uid of ['o', 'a']) {
    test(`setMemberRole và createInvite (${uid}) trả failed-precondition pendingDeletion, không đổi gì`, async () => {
      await schedule();
      assert.equal(await outcome(setRole(uid)), 'failed-precondition:pendingDeletion');
      assert.equal(await outcome(invite(uid)), 'failed-precondition:pendingDeletion');
      assert.deepEqual(await membersOf(W), TEAM);
      assert.deepEqual(await invitesOf(W), {});
    });
  }

  test('người không đủ quyền vẫn nhận permission-denied, không biết trạng thái chờ xóa', async () => {
    await schedule();
    for (const uid of ['e', 'xa']) {
      assert.match(await outcome(setRole(uid)), /^permission-denied:/);
      assert.match(await outcome(invite(uid)), /^permission-denied:/);
    }
  });

  test('removeMember, leaveWorkspace, revokeInvite vẫn chạy', async () => {
    const { inviteId } = await invite('o');
    await schedule();
    await callAs(revokeInvite, 'a', { workspaceId: W, inviteId } as never);
    await callAs(removeMember, 'o', { workspaceId: W, targetUid: 'v' } as never);
    await callAs(leaveWorkspace, 'e', { workspaceId: W } as never);
    assert.deepEqual(await membersOf(W), { o: 'owner', a: 'admin' });
    assert.ok((await invitesOf(W))[inviteId].revokedAt);
  });

  test('hoàn tác xong thì đổi vai, mời và ghi dữ liệu lại được', async () => {
    const db = env.authenticatedContext('e').firestore();
    const folder = doc(db, `workspaces/${W}/folders/f1`);
    await assertSucceeds(setDoc(folder, { x: 1 }));
    await schedule();
    await assertFails(setDoc(folder, { x: 2 }));
    await assertSucceeds(getDoc(folder));
    await callAs(undoDeleteWorkspace, 'o', { workspaceId: W } as never);
    await assertSucceeds(setDoc(folder, { x: 3 }));
    assert.equal(await outcome(setRole('o')), 'ok');
    assert.equal(await outcome(invite('o')), 'ok');
  });
});
