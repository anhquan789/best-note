// Q178: Functions + Rules cùng chạy trên Emulator: sau khi Function ghi, máy khách (Rules thật) thấy đúng phần của mình.
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { collection, doc, getDoc, getDocs, setDoc } from 'firebase/firestore';
import { acceptInvite } from './acceptInvite';
import { createInvite } from './createInvite';
import { createWorkspace } from './workspace';
import { callAs, clearFirestore, rulesEnv, setupEmulator, skipReason } from './testing/emulator';

const skip = skipReason();

describe('Rules R1 sau khi Function ghi', { skip }, () => {
  let env: Awaited<ReturnType<typeof rulesEnv>>;
  before(async () => {
    setupEmulator();
    env = await rulesEnv();
  });
  after(async () => env.cleanup());
  beforeEach(async () => clearFirestore());

  test('hành trình: tạo → mời → tham gia; mỗi người đọc đúng phần của mình qua Rules thật', async () => {
    const { workspaceId: w } = await callAs(createWorkspace, 'o', { name: 'Nhóm' });
    const { token, inviteId } = await callAs(createInvite, 'o', { workspaceId: w, role: 'editor', maxUses: 5 } as never);
    await callAs(acceptInvite, 'e', { token } as never);
    const { token: t2 } = await callAs(createInvite, 'o', { workspaceId: w, role: 'viewer', maxUses: 5 } as never);
    await callAs(acceptInvite, 'v', { token: t2 } as never);

    const db = (uid: string) => env.authenticatedContext(uid).firestore();
    // chỉ mục ngược: mỗi người thấy không gian của mình, không thấy của người khác
    const mine = await assertSucceeds(getDocs(collection(db('e'), 'users/e/memberships')));
    assert.deepEqual(mine.docs.map((d) => [d.id, d.data().role]), [[w, 'editor']]);
    await assertFails(getDocs(collection(db('e'), 'users/o/memberships')));
    // thành viên đọc không gian và danh sách thành viên
    await assertSucceeds(getDoc(doc(db('v'), `workspaces/${w}`)));
    assert.equal((await assertSucceeds(getDocs(collection(db('v'), `workspaces/${w}/members`)))).size, 3);
    // lời mời và nhật ký: chỉ owner/admin
    const inv = await assertSucceeds(getDoc(doc(db('o'), `workspaces/${w}/invites/${inviteId}`)));
    assert.ok(inv.data()?.tokenHash);
    assert.ok(!JSON.stringify(inv.data()).includes(token.split('.')[1]), 'tài liệu lời mời không chứa token thô');
    await assertFails(getDoc(doc(db('e'), `workspaces/${w}/invites/${inviteId}`)));
    await assertFails(getDocs(collection(db('v'), `workspaces/${w}/audit`)));
    assert.ok((await assertSucceeds(getDocs(collection(db('o'), `workspaces/${w}/audit`)))).size >= 4);
    // bộ đếm giới hạn: không ai đọc
    await assertFails(getDoc(doc(db('o'), 'users/o/limits/workspaces')));
    await assertFails(getDoc(doc(db('o'), 'users/o/limits/inviteCreate')));
    // client không tự cấp quyền dù biết mã không gian
    await assertFails(setDoc(doc(db('xa'), `workspaces/${w}/members/xa`), { role: 'owner' }));
    await assertFails(setDoc(doc(db('e'), `workspaces/${w}/members/e`), { role: 'owner' }));
  });
});
