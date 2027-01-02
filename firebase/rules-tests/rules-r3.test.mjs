// Q178 (R3-DESIGN lát R1): Rules cho không gian chung. Chỉ Functions ghi quyền/thành viên/giới hạn/chỉ mục; client chỉ đọc đúng phần của mình.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

const W = 'w1';
let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-best-note-r3', firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') } });
});
after(async () => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `workspaces/${W}`), { name: 'Nhóm', ownerUid: 'o', plan: 'free', kind: 'shared', memberCount: 4 });
    for (const [uid, role] of Object.entries({ o: 'owner', a: 'admin', e: 'editor', v: 'viewer' })) {
      await setDoc(doc(db, `workspaces/${W}/members/${uid}`), { role });
      await setDoc(doc(db, `users/${uid}/memberships/${W}`), { wid: W, role });
    }
    await setDoc(doc(db, `users/o/limits/workspaces`), { owned: 1 });
    await setDoc(doc(db, `workspaces/${W}/invites/i1`), { tokenHash: 'h', role: 'editor', createdBy: 'o', uses: 0 });
    await setDoc(doc(db, `workspaces/${W}/audit/a1`), { action: 'workspace.create', actor: 'o' });
  });
});
const as = (uid) => (uid ? env.authenticatedContext(uid).firestore() : env.unauthenticatedContext().firestore());

describe('users/{uid}/memberships: chỉ chính chủ đọc, không ai ghi', () => {
  test('chủ đọc tài liệu và liệt kê của chính mình', async () => {
    await assertSucceeds(getDoc(doc(as('e'), `users/e/memberships/${W}`)));
    await assertSucceeds(getDocs(collection(as('e'), 'users/e/memberships')));
  });
  test('người khác (kể cả owner/admin của không gian) và khách không đọc được của người khác', async () => {
    for (const uid of ['o', 'a', 'v', 'xa', null]) {
      await assertFails(getDoc(doc(as(uid), `users/e/memberships/${W}`)));
      await assertFails(getDocs(collection(as(uid), 'users/e/memberships')));
    }
  });
  test('chính chủ cũng không ghi/sửa/xóa được (nâng vai, tự thêm, tự gỡ)', async () => {
    const db = as('v');
    await assertFails(updateDoc(doc(db, `users/v/memberships/${W}`), { role: 'owner' }));
    await assertFails(setDoc(doc(db, 'users/v/memberships/w2'), { wid: 'w2', role: 'owner' }));
    await assertFails(deleteDoc(doc(db, `users/v/memberships/${W}`)));
  });
});

describe('users/{uid}/limits: client không đọc, không ghi', () => {
  test('chính chủ và người khác đều bị từ chối', async () => {
    for (const uid of ['o', 'a', null]) {
      await assertFails(getDoc(doc(as(uid), 'users/o/limits/workspaces')));
      await assertFails(setDoc(doc(as(uid), 'users/o/limits/workspaces'), { owned: 0 }));
    }
    await assertFails(updateDoc(doc(as('o'), 'users/o/limits/workspaces'), { owned: 0 }));
    await assertFails(setDoc(doc(as('o'), 'users/o/limits/inviteCreate'), { count: 0 }));
  });
});

describe('invites và audit: owner/admin đọc, không ai ghi', () => {
  const readers = { o: true, a: true, e: false, v: false, xa: false };
  for (const [uid, yes] of Object.entries(readers)) {
    test(`${uid} ${yes ? 'đọc được' : 'bị từ chối'} invites và audit`, async () => {
      const db = as(uid);
      for (const p of [`workspaces/${W}/invites/i1`, `workspaces/${W}/audit/a1`]) await (yes ? assertSucceeds : assertFails)(getDoc(doc(db, p)));
      for (const p of [`workspaces/${W}/invites`, `workspaces/${W}/audit`]) await (yes ? assertSucceeds : assertFails)(getDocs(collection(db, p)));
    });
  }
  test('khách không đọc được', async () => {
    await assertFails(getDoc(doc(as(null), `workspaces/${W}/invites/i1`)));
    await assertFails(getDocs(collection(as(null), `workspaces/${W}/audit`)));
  });
  test('owner/admin cũng không ghi, sửa, xóa được lời mời và nhật ký', async () => {
    for (const uid of ['o', 'a']) {
      const db = as(uid);
      await assertFails(setDoc(doc(db, `workspaces/${W}/invites/i2`), { tokenHash: 'x' }));
      await assertFails(updateDoc(doc(db, `workspaces/${W}/invites/i1`), { revokedAt: serverTimestamp() }));
      await assertFails(deleteDoc(doc(db, `workspaces/${W}/invites/i1`)));
      await assertFails(setDoc(doc(db, `workspaces/${W}/audit/a2`), { action: 'x' }));
      await assertFails(deleteDoc(doc(db, `workspaces/${W}/audit/a1`)));
    }
  });
});

describe('không gian chung: client không tự cấp quyền', () => {
  test('không tự thêm mình làm thành viên (mọi vai) của không gian chung', async () => {
    for (const role of ['viewer', 'editor', 'admin', 'owner']) {
      await assertFails(setDoc(doc(as('xa'), `workspaces/${W}/members/xa`), { role, joinedAt: serverTimestamp() }));
    }
  });
  test('không tự nâng vai, không đổi vai người khác, không gỡ thành viên', async () => {
    await assertFails(updateDoc(doc(as('v'), `workspaces/${W}/members/v`), { role: 'owner' }));
    await assertFails(updateDoc(doc(as('o'), `workspaces/${W}/members/v`), { role: 'admin' }));
    await assertFails(updateDoc(doc(as('a'), `workspaces/${W}/members/e`), { role: 'viewer' }));
    await assertFails(deleteDoc(doc(as('o'), `workspaces/${W}/members/v`)));
    await assertFails(deleteDoc(doc(as('v'), `workspaces/${W}/members/v`)));
  });
  test('không tạo, sửa, xóa tài liệu không gian chung (kể cả owner): chỉ Functions', async () => {
    await assertFails(setDoc(doc(as('xa'), 'workspaces/w9'), { name: 'Lậu', ownerUid: 'xa', plan: 'free', kind: 'shared', createdAt: serverTimestamp() }));
    for (const uid of ['o', 'a']) {
      await assertFails(updateDoc(doc(as(uid), `workspaces/${W}`), { name: 'Đổi' }));
      await assertFails(updateDoc(doc(as(uid), `workspaces/${W}`), { plan: 'pro' }));
      await assertFails(updateDoc(doc(as(uid), `workspaces/${W}`), { memberCount: 1 }));
      await assertFails(deleteDoc(doc(as(uid), `workspaces/${W}`)));
    }
  });
  test('thành viên đọc được không gian và danh sách thành viên; người lạ không', async () => {
    for (const uid of ['o', 'a', 'e', 'v']) {
      await assertSucceeds(getDoc(doc(as(uid), `workspaces/${W}`)));
      await assertSucceeds(getDocs(collection(as(uid), `workspaces/${W}/members`)));
    }
    await assertFails(getDoc(doc(as('xa'), `workspaces/${W}`)));
    await assertFails(getDocs(collection(as('xa'), `workspaces/${W}/members`)));
  });
});

describe('không gian cá nhân p_<uid> không bị ảnh hưởng', () => {
  test('người dùng mới vẫn tự tạo được không gian cá nhân cùng thành viên owner trong một batch', async () => {
    const db = as('u7');
    const { writeBatch } = await import('firebase/firestore');
    const b = writeBatch(db);
    b.set(doc(db, 'workspaces/p_u7'), { name: 'Cá nhân', ownerUid: 'u7', plan: 'free', kind: 'personal', createdAt: serverTimestamp() });
    b.set(doc(db, 'workspaces/p_u7/members/u7'), { role: 'owner', joinedAt: serverTimestamp() });
    await assertSucceeds(b.commit());
  });
  test('chủ không gian cá nhân đọc audit/invites của mình (là canAdmin) nhưng vẫn không ghi', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => {
      await setDoc(doc(ctx.firestore(), 'workspaces/p_u7'), { name: 'C', ownerUid: 'u7', plan: 'free', kind: 'personal' });
      await setDoc(doc(ctx.firestore(), 'workspaces/p_u7/members/u7'), { role: 'owner' });
    });
    await assertSucceeds(getDocs(collection(as('u7'), 'workspaces/p_u7/audit')));
    await assertFails(setDoc(doc(as('u7'), 'workspaces/p_u7/audit/x'), { a: 1 }));
  });
});
