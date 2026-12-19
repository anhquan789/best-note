// Q163 (SYNC-DESIGN §5, hàng "Xóa tài khoản", Spark không có Functions): người dùng tự xóa không gian cá nhân `p_<uid>` của MÌNH, CHỈ khi
// `users/{uid}.deletionRequestedAt` đã được đặt. Mỗi ca dưới đây là một cách lạm dụng phải bị chặn; ca đầu là đường đi hợp lệ.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc, writeBatch } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, test } from 'node:test';

const matrix = JSON.parse(readFileSync(new URL('../permissions.json', import.meta.url), 'utf8'));
const A = matrix.accountDelete;

let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-best-note-account-delete', firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') } });
});
after(async () => env.cleanup());
beforeEach(async () => env.clearFirestore());

const dbOf = (uid) => (uid ? env.authenticatedContext(uid).firestore() : env.unauthenticatedContext().firestore());
const stamp = (extra = {}) => ({ updatedAt: new Date(), updatedBy: 'a', purged: false, ...extra });

/** Dựng không gian cá nhân của `uid` với đủ loại tài liệu (bỏ qua Rules). `flag`: đặt cờ xóa. */
async function seed(uid, { flag = false, flagValue = new Date() } = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const w = `workspaces/p_${uid}`;
    await setDoc(doc(db, w), { name: 'Nhà', ownerUid: uid, plan: 'free', kind: 'personal', createdAt: new Date() });
    await setDoc(doc(db, `${w}/members/${uid}`), { role: 'owner', joinedAt: new Date() });
    await setDoc(doc(db, `users/${uid}`), flag ? { name: 'Lan', deletionRequestedAt: flagValue } : { name: 'Lan' });
    await setDoc(doc(db, `${w}/notes/n1`), { title: 'sống', revision: 1, lastBumps: 1, opIds: [], updatedAt: new Date(), updatedBy: uid, purged: false });
    await setDoc(doc(db, `${w}/notes/n2`), { title: 'tombstone', revision: 2, lastBumps: 1, opIds: [], updatedAt: new Date(), updatedBy: uid, purged: true });
    await setDoc(doc(db, `${w}/events/e1`), { title: 'e', revision: 1, lastBumps: 1, opIds: [], ...stamp() });
    await setDoc(doc(db, `${w}/tasks/t1`), { title: 't', revision: 1, lastBumps: 1, opIds: [], ...stamp() });
    await setDoc(doc(db, `${w}/tags/g1`), { name: 'g', ...stamp() });
    await setDoc(doc(db, `${w}/templates/m1`), { name: 'm', ...stamp() });
    await setDoc(doc(db, `${w}/eventNotes/x1`), { noteId: 'n1', ...stamp() });
    await setDoc(doc(db, `${w}/folders/f1`), { name: 'f' });
  });
}

describe('tệp ma trận khai báo xóa tài khoản', () => {
  test('accountDelete có đủ trường mà Rules và app dùng chung', () => {
    assert.equal(A.flagField, 'deletionRequestedAt');
    assert.equal(A.dataClearedField, 'deletionDataClearedAt');
    assert.deepEqual(A.collections, ['notes', 'events', 'tasks', 'tags', 'templates', 'eventNotes', 'folders']);
    assert.equal(A.batchSize, 500);
  });
  test('firestore.rules nhắc đúng tên cờ', () => {
    const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');
    assert.ok(rules.includes(`'${A.flagField}'`));
  });
});

describe('đường đi hợp lệ: đã đặt cờ', () => {
  test('đặt cờ ở hồ sơ của mình, rồi xóa từng loại tài liệu, thành viên, không gian, hồ sơ — đúng thứ tự', async () => {
    await seed('a');
    const db = dbOf('a');
    await assertSucceeds(setDoc(doc(db, 'users/a'), { deletionRequestedAt: serverTimestamp() }, { merge: true }));
    const w = 'workspaces/p_a';
    for (const c of A.collections) {
      const snap = await assertSucceeds(getDocs(collection(db, `${w}/${c}`)));
      const b = writeBatch(db);
      snap.forEach((d) => b.delete(d.ref));
      await assertSucceeds(b.commit());
    }
    await assertSucceeds(setDoc(doc(db, 'users/a'), { deletionDataClearedAt: serverTimestamp() }, { merge: true }));
    await assertSucceeds(deleteDoc(doc(db, `${w}/members/a`)));
    await assertSucceeds(deleteDoc(doc(db, w)));
    await assertSucceeds(deleteDoc(doc(db, 'users/a')));
    await env.withSecurityRulesDisabled(async (ctx) => {
      assert.equal((await getDoc(doc(ctx.firestore(), w))).exists(), false);
      assert.equal((await getDoc(doc(ctx.firestore(), `${w}/notes/n1`))).exists(), false);
    });
  });

  test('một lô 200 lệnh xóa vẫn qua (giới hạn số lần Rules đọc hồ sơ)', async () => {
    await seed('a', { flag: true });
    await env.withSecurityRulesDisabled(async (ctx) => {
      const b = writeBatch(ctx.firestore());
      for (let i = 0; i < 200; i++) b.set(doc(ctx.firestore(), `workspaces/p_a/tags/t${i}`), { name: `${i}`, ...stamp() });
      await b.commit();
    });
    const db = dbOf('a');
    const snap = await getDocs(collection(db, 'workspaces/p_a/tags'));
    const b = writeBatch(db);
    snap.forEach((d) => b.delete(d.ref));
    await assertSucceeds(b.commit());
  });

  test('đã đặt cờ thì đọc không gian chưa từng tạo được (null) để biết không có gì cần xóa; xóa tài liệu chưa có cũng qua', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => setDoc(doc(ctx.firestore(), 'users/a'), { deletionRequestedAt: new Date() }));
    const db = dbOf('a');
    const s = await assertSucceeds(getDoc(doc(db, 'workspaces/p_a')));
    assert.equal(s.exists(), false);
    await assertSucceeds(deleteDoc(doc(db, 'workspaces/p_a')));
  });
});

describe('chưa đặt cờ thì không xóa được gì', () => {
  test('không xóa được không gian, thành viên, ghi chú sống, sự kiện, việc, thẻ, mẫu, liên kết (thư mục vốn xóa được bình thường nên không xét)', async () => {
    await seed('a');
    const db = dbOf('a');
    for (const p of ['workspaces/p_a', 'workspaces/p_a/members/a', 'workspaces/p_a/notes/n1', 'workspaces/p_a/events/e1', 'workspaces/p_a/tasks/t1', 'workspaces/p_a/tags/g1', 'workspaces/p_a/templates/m1', 'workspaces/p_a/eventNotes/x1']) {
      await assertFails(deleteDoc(doc(db, p)));
    }
  });
  test('cờ đặt là null (chưa thật sự đặt) cũng không đủ', async () => {
    await seed('a', { flag: true, flagValue: null });
    await assertFails(deleteDoc(doc(dbOf('a'), 'workspaces/p_a/members/a')));
    await assertFails(deleteDoc(doc(dbOf('a'), 'workspaces/p_a')));
  });
});

describe('người khác không lợi dụng được', () => {
  test('B không xóa được dữ liệu của A, kể cả khi A đã đặt cờ, kể cả khi B tự đặt cờ của B', async () => {
    await seed('a', { flag: true });
    await seed('b', { flag: true });
    const db = dbOf('b');
    for (const p of ['workspaces/p_a', 'workspaces/p_a/members/a', 'workspaces/p_a/notes/n1', 'workspaces/p_a/folders/f1', 'workspaces/p_a/tags/g1']) {
      await assertFails(deleteDoc(doc(db, p)));
    }
    await assertFails(getDoc(doc(db, 'workspaces/p_a')));
    await assertSucceeds(deleteDoc(doc(db, 'workspaces/p_b/notes/n1')));
  });
  test('A đã đặt cờ vẫn không xóa được thành viên của người khác trong không gian của mình', async () => {
    await seed('a', { flag: true });
    await env.withSecurityRulesDisabled(async (ctx) => setDoc(doc(ctx.firestore(), 'workspaces/p_a/members/b'), { role: 'viewer', joinedAt: new Date() }));
    await assertFails(deleteDoc(doc(dbOf('a'), 'workspaces/p_a/members/b')));
    await assertSucceeds(deleteDoc(doc(dbOf('a'), 'workspaces/p_a/members/a')));
  });
  test('chưa đăng nhập không xóa được gì; cờ của A không mở quyền cho khách', async () => {
    await seed('a', { flag: true });
    await assertFails(deleteDoc(doc(dbOf(null), 'workspaces/p_a')));
    await assertFails(deleteDoc(doc(dbOf(null), 'workspaces/p_a/notes/n1')));
  });
  test('đặt cờ chỉ ở hồ sơ của chính mình: A không đặt được cờ ở hồ sơ của B', async () => {
    await seed('b');
    await assertFails(setDoc(doc(dbOf('a'), 'users/b'), { deletionRequestedAt: serverTimestamp() }, { merge: true }));
  });
});

describe('xóa xong thì không lách để dựng lại không gian nhờ cờ cũ', () => {
  test('sau khi xóa, tạo lại không gian cá nhân vẫn theo luật tạo (cần batch hợp lệ); cờ không cho ghi dữ liệu mới vào không gian không còn', async () => {
    await seed('a', { flag: true });
    const db = dbOf('a');
    await assertSucceeds(deleteDoc(doc(db, 'workspaces/p_a/members/a')));
    await assertSucceeds(deleteDoc(doc(db, 'workspaces/p_a')));
    await assertFails(setDoc(doc(db, 'workspaces/p_a/notes/moi'), { title: 'x', revision: 1, lastBumps: 1, opIds: [], updatedAt: serverTimestamp(), updatedBy: 'a', purged: false }));
  });
});
