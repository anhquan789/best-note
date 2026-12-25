// Q182 (R3-DESIGN mục 5, "chặn ghi khi đang chờ xóa"): không gian có `deleteAt` thì mọi vai đọc như cũ nhưng không ai tạo/sửa/xóa dữ liệu con.
// Đường dẫn, thân tài liệu và quyền lấy từ ../permissions.json (cùng nguồn với permissions.matrix.test.mjs).
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { Timestamp, collection, deleteDoc, deleteField, doc, getDoc, getDocs, serverTimestamp, setDoc, updateDoc, writeBatch } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

const W = 'w1';
const matrix = JSON.parse(readFileSync(new URL('../permissions.json', import.meta.url), 'utf8'));
const { roles, capabilities, collections } = matrix;
const DATA = ['folders', 'notes', 'events', 'tasks', 'tags', 'templates', 'eventNotes', 'comments', 'updates', 'snapshots'];
/** Bộ sưu tập cho xóa cứng tombstone (`purged: true`). */
const PURGEABLE = ['notes', 'events', 'tasks', 'tags', 'templates', 'eventNotes'];
const bodies = { notes: matrix.noteSync.matrixBodies, ...matrix.docSync.matrixBodies, ...matrix.noteChildren.matrixBodies };
const fill = (b, uid) => Object.fromEntries(Object.entries(b).map(([k, v]) => [k, v === '$ts' ? serverTimestamp() : v === '$uid' ? uid : v]));
const bodyOf = (name, kind, uid, fallback) => (bodies[name] ? fill(bodies[name][kind], uid) : fallback);
const uidOf = (role) => (role === 'anonymous' ? null : `${role}1`);
const pathOf = (name, id, wid = W) => collections[name].path.replace('{w}', wid).replace('{id}', id);
const parentOf = (name) => pathOf(name, 'x').split('/').slice(0, -1).join('/');

let env;
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-best-note-pending', firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') } });
});
after(async () => env.cleanup());

const admin = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));
const dbOf = (role) => (role === 'anonymous' ? env.unauthenticatedContext().firestore() : env.authenticatedContext(uidOf(role)).firestore());
const setPending = (pending) =>
  admin((db) => updateDoc(doc(db, `workspaces/${W}`), pending ? { deleteAt: Timestamp.fromMillis(Date.now() + 86_400_000) } : { deleteAt: deleteField() }));

beforeEach(async () => {
  await env.clearFirestore();
  await admin(async (db) => {
    await setDoc(doc(db, `workspaces/${W}`), { name: 'Nhóm', kind: 'shared' });
    for (const role of capabilities.member) await setDoc(doc(db, `workspaces/${W}/members/${role}1`), { role });
    for (const name of DATA) await setDoc(doc(db, pathOf(name, 'd1')), bodyOf(name, 'seed', 'seed', { x: 1 }));
    for (const name of PURGEABLE) await setDoc(doc(db, pathOf(name, 'xac')), { purged: true, revision: 1 });
    await setDoc(doc(db, `workspaces/${W}/folders/xac`), { x: 1 });
  });
  await setPending(true);
});

const writes = {
  create: (db, name, uid) => setDoc(doc(db, pathOf(name, 'moi')), bodyOf(name, 'create', uid, { x: 1 })),
  update: (db, name, uid) => updateDoc(doc(db, pathOf(name, 'd1')), bodyOf(name, 'update', uid, { x: 2 })),
  delete: (db, name) => deleteDoc(doc(db, pathOf(name, PURGEABLE.includes(name) || name === 'folders' ? 'xac' : 'd1'))),
};

describe('đang chờ xóa: đọc giữ nguyên theo ma trận vai', () => {
  for (const name of DATA) {
    for (const role of roles) {
      const yes = capabilities[collections[name].get].includes(role);
      test(`${name}: ${role} ${yes ? 'đọc được' : 'bị từ chối'}`, async () => {
        const expect = yes ? assertSucceeds : assertFails;
        await expect(getDoc(doc(dbOf(role), pathOf(name, 'd1'))));
        await expect(getDocs(collection(dbOf(role), parentOf(name))));
      });
    }
  }
  test('thành viên đọc được tài liệu không gian và danh sách thành viên', async () => {
    for (const role of capabilities.member) {
      await assertSucceeds(getDoc(doc(dbOf(role), `workspaces/${W}`)));
      await assertSucceeds(getDocs(collection(dbOf(role), `workspaces/${W}/members`)));
    }
  });
});

describe('đang chờ xóa: không ai tạo/sửa/xóa dữ liệu con', () => {
  for (const name of DATA) {
    for (const role of roles) {
      test(`${name}: ${role} không ghi được`, async () => {
        for (const op of Object.values(writes)) await assertFails(op(dbOf(role), name, uidOf(role)));
      });
    }
  }
});

describe('hoàn tác (bỏ deleteAt): ghi lại được theo ma trận vai', () => {
  beforeEach(async () => setPending(false));
  for (const name of DATA) {
    for (const op of ['create', 'update']) {
      for (const role of roles) {
        const yes = capabilities[collections[name][op]].includes(role);
        test(`${name}.${op}: ${role} ${yes ? 'được' : 'bị từ chối'}`, async () => {
          await (yes ? assertSucceeds : assertFails)(writes[op](dbOf(role), name, uidOf(role)));
        });
      }
    }
  }
  for (const name of [...PURGEABLE, 'folders']) {
    test(`${name}: editor xóa lại được`, async () => assertSucceeds(writes.delete(dbOf('editor'), name)));
  }
});

describe('không gian cá nhân p_<uid> không đổi', () => {
  test('tạo không gian cá nhân và ghi dữ liệu như cũ', async () => {
    const db = env.authenticatedContext('u7').firestore();
    const b = writeBatch(db);
    b.set(doc(db, 'workspaces/p_u7'), { name: 'Cá nhân', ownerUid: 'u7', plan: 'free', kind: 'personal', createdAt: serverTimestamp() });
    b.set(doc(db, 'workspaces/p_u7/members/u7'), { role: 'owner', joinedAt: serverTimestamp() });
    await assertSucceeds(b.commit());
    await assertSucceeds(setDoc(doc(db, pathOf('folders', 'f1', 'p_u7')), { x: 1 }));
    await assertSucceeds(setDoc(doc(db, pathOf('notes', 'n1', 'p_u7')), bodyOf('notes', 'create', 'u7')));
  });
});
