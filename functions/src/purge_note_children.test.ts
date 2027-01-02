// Q201: xóa hẳn một ghi chú (tombstone `purged` hoặc xóa tài liệu) thì dọn bình luận, phiên bản và nhánh con khác. Chạy trên Firestore Emulator.
import assert from 'node:assert/strict';
import { before, beforeEach, describe, test } from 'node:test';
import { getFirestore } from 'firebase-admin/firestore';
import { purgeNoteChildren } from './purgeNoteChildren';
import { clearFirestore, seedWorkspace, setupEmulator, skipReason } from './testing/emulator';

const skip = skipReason();
const note = (nid: string) => getFirestore().doc(`workspaces/w1/notes/${nid}`);
const SUBS = ['comments', 'snapshots', 'updates'];

async function seedNote(nid: string, data: Record<string, unknown> = { title: 't' }): Promise<void> {
  await note(nid).set(data);
  for (const sub of SUBS) for (const id of ['a', 'b']) await note(nid).collection(sub).doc(id).set({ x: 1 });
}
const count = async (nid: string) => (await Promise.all(SUBS.map(async (s) => (await note(nid).collection(s).get()).size))).reduce((a, b) => a + b, 0);

/** Sự kiện `onDocumentWritten` tối thiểu: chỉ những gì hàm đọc. */
function written(nid: string, before_: object | undefined, after: object | undefined): never {
  const snap = (d: object | undefined) => ({ exists: d !== undefined, data: () => d });
  return { params: { wid: 'w1', nid }, data: { before: snap(before_), after: snap(after) } } as never;
}

describe('Q201 purgeNoteChildren trên Emulator', { skip }, () => {
  before(() => setupEmulator());
  beforeEach(async () => {
    await clearFirestore();
    await seedWorkspace('w1', { o: 'owner' });
    await seedNote('n1');
    await seedNote('n2');
  });

  test('ghi tombstone: dọn mọi nhánh con của đúng ghi chú đó, giữ tài liệu tombstone và ghi chú khác', async () => {
    await note('n1').set({ purged: true });
    await purgeNoteChildren.run(written('n1', { title: 't' }, { purged: true }));
    assert.equal(await count('n1'), 0);
    assert.equal(await count('n2'), 6);
    assert.equal((await note('n1').get()).data()?.purged, true);
  });

  test('tài liệu ghi chú bị xóa (xóa tài khoản, dọn tombstone): cũng dọn', async () => {
    await note('n1').delete();
    await purgeNoteChildren.run(written('n1', { title: 't' }, undefined));
    assert.equal(await count('n1'), 0);
    assert.equal(await count('n2'), 6);
  });

  test('sửa thường, vào thùng rác, tạo mới, ghi lại tombstone: không đụng', async () => {
    for (const [b, a] of [
      [{ title: 't' }, { title: 'u' }],
      [{ title: 't' }, { title: 't', trashedAt: 1 }],
      [undefined, { title: 't' }],
      [{ purged: true }, { purged: true, x: 1 }],
    ] as const) {
      await purgeNoteChildren.run(written('n1', b, a));
    }
    assert.equal(await count('n1'), 6);
  });

  test('chạy lại sau khi đã dọn: không lỗi', async () => {
    const event = written('n1', { title: 't' }, { purged: true });
    await purgeNoteChildren.run(event);
    await purgeNoteChildren.run(event);
    assert.equal(await count('n1'), 0);
  });
});
