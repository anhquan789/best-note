// Khung kiểm thử Security Rules (Firestore). Chạy: `npm test` trong thư mục này (cần Java 21 cho emulator).
// TODO(M1): mở rộng thành ma trận đầy đủ vai trò (owner/admin/editor/commenter/viewer/không phải thành viên) × thao tác (get/list/create/update/delete)
// × bộ sưu tập (notes, folders, events, tasks, members, invites), và thêm Storage rules.
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, getDoc, serverTimestamp, setDoc } from 'firebase/firestore';
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';

const WID = 'w1';
/** Ghi chú có Rules CAS (notes-cas.test.mjs): thân hợp lệ khi tạo. */
const newNote = (uid, over = {}) => ({ title: 'Mới', folderId: '', blocks: [], format: 'blocksV1', revision: 1, lastBumps: 1, opIds: ['o1'], updatedAt: serverTimestamp(), updatedBy: uid, purged: false, ...over });
let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-best-note',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  // Dữ liệu nền tạo bằng quyền admin của emulator (bỏ qua rules).
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `workspaces/${WID}`), { name: 'Studio' });
    for (const [uid, role] of [['owner1', 'owner'], ['editor1', 'editor'], ['viewer1', 'viewer']]) {
      await setDoc(doc(db, `workspaces/${WID}/members/${uid}`), { role });
    }
    await setDoc(doc(db, `workspaces/${WID}/notes/n1`), { title: 'Họp kế hoạch quý 4' });
  });
});

const dbOf = (uid) => (uid ? env.authenticatedContext(uid).firestore() : env.unauthenticatedContext().firestore());

describe('users/{uid}', () => {
  test('chỉ chính chủ đọc và ghi hồ sơ của mình', async () => {
    await assertSucceeds(setDoc(doc(dbOf('u1'), 'users/u1'), { name: 'A' }));
    await assertFails(getDoc(doc(dbOf('u2'), 'users/u1')));
    await assertFails(getDoc(doc(dbOf(null), 'users/u1')));
  });
});

describe('workspaces/{wid}', () => {
  test('thành viên đọc được không gian làm việc, người ngoài và khách thì không', async () => {
    await assertSucceeds(getDoc(doc(dbOf('viewer1'), `workspaces/${WID}`)));
    await assertFails(getDoc(doc(dbOf('stranger'), `workspaces/${WID}`)));
    await assertFails(getDoc(doc(dbOf(null), `workspaces/${WID}`)));
  });

  test('không ai ghi trực tiếp thông tin không gian, thành viên hay lời mời (chỉ Cloud Functions)', async () => {
    await assertFails(setDoc(doc(dbOf('owner1'), `workspaces/${WID}`), { name: 'Đổi tên' }));
    await assertFails(setDoc(doc(dbOf('owner1'), `workspaces/${WID}/members/evil`), { role: 'owner' }));
    await assertFails(setDoc(doc(dbOf('owner1'), `workspaces/${WID}/invites/i1`), { role: 'viewer' }));
  });
});

describe('workspaces/{wid}/notes/{id}', () => {
  test('mọi thành viên đọc ghi chú; người ngoài thì không', async () => {
    await assertSucceeds(getDoc(doc(dbOf('viewer1'), `workspaces/${WID}/notes/n1`)));
    await assertFails(getDoc(doc(dbOf('stranger'), `workspaces/${WID}/notes/n1`)));
  });

  test('editor ghi được, viewer và người ngoài không ghi được', async () => {
    await assertSucceeds(setDoc(doc(dbOf('editor1'), `workspaces/${WID}/notes/n2`), newNote('editor1')));
    await assertFails(setDoc(doc(dbOf('viewer1'), `workspaces/${WID}/notes/n3`), { title: 'Không được' }));
    await assertFails(setDoc(doc(dbOf('stranger'), `workspaces/${WID}/notes/n4`), { title: 'Không được' }));
  });

  test('bộ sưu tập lạ không ghi được dù là owner', async () => {
    await assertFails(setDoc(doc(dbOf('owner1'), `workspaces/${WID}/secrets/s1`), { x: 1 }));
  });
});
