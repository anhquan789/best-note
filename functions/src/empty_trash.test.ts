// Q265: hàm theo lịch xóa hẳn ghi chú trong thùng rác quá 30 ngày ở không gian chung. Chạy trên Firestore Emulator.
import assert from 'node:assert/strict';
import { before, beforeEach, describe, test } from 'node:test';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { emptyTrash, emptyOldTrash } from './emptyTrash';
import { TRASH_RETENTION } from './limits';
import { clearFirestore, seedWorkspace, setupEmulator, skipReason } from './testing/emulator';

const skip = skipReason();
const DAY = 86_400_000;
const NOW = new Date('2027-03-01T00:00:00Z');
const cutoff = NOW.getTime() - TRASH_RETENTION.days * DAY;
const at = (ms: number) => Timestamp.fromMillis(ms);
const ws = (wid: string) => getFirestore().collection('workspaces').doc(wid);
const note = (nid: string, wid = 'w1') => ws(wid).collection('notes').doc(nid);
const read = async (nid: string, wid = 'w1') => (await note(nid, wid).get()).data() as Record<string, unknown>;

/** Ghi chú như app ghi: bỏ vào thùng rác lúc [trashed] (ms; null = không ở thùng rác), lần ghi cuối lúc [updated]. */
async function seed(nid: string, trashed: number | null, { wid = 'w1', updated = trashed ?? NOW.getTime(), extra = {} }: { wid?: string; updated?: number; extra?: Record<string, unknown> } = {}) {
  await note(nid, wid).set({
    title: `t-${nid}`, blocks: [{ id: 'b', text: 'riêng tư' }], tagIds: ['x'], revision: 4, lastBumps: 1, opIds: ['op'], purged: false,
    trashedAt: trashed === null ? null : at(trashed), ...(trashed === null ? {} : { deletedBy: 'o' }), updatedAt: at(updated), updatedBy: 'o', ...extra,
  });
}
const purgedIds = async (wid = 'w1') => (await ws(wid).collection('notes').get()).docs.filter((d) => d.data().purged === true).map((d) => d.id).sort();

describe('Q265 dọn thùng rác không gian chung trên Emulator', { skip }, () => {
  before(() => setupEmulator());
  beforeEach(async () => {
    await clearFirestore();
    await seedWorkspace('w1', { o: 'owner' });
  });

  test('đúng mốc 30 ngày thì xóa hẳn thành tombstone; mới hơn, đang dùng và đã khôi phục thì giữ', async () => {
    assert.equal(TRASH_RETENTION.days, 30);
    await seed('cu', cutoff - DAY);
    await seed('dung-moc', cutoff);
    await seed('moi', cutoff + 1000);
    await seed('dang-dung', null, { updated: cutoff - DAY });

    assert.equal(await emptyOldTrash(getFirestore(), NOW), 2);

    assert.deepEqual(await purgedIds(), ['cu', 'dung-moc']);
    const dead = await read('cu');
    assert.deepEqual([dead.title, dead.blocks, dead.tagIds, dead.trashedAt, dead.deletedBy], ['', [], [], null, undefined]);
    assert.equal(dead.revision, 5);
    assert.ok((dead.updatedAt as Timestamp).toMillis() > NOW.getTime() - 3 * 365 * DAY);
    assert.equal((await read('moi')).title, 't-moi');
    assert.equal((await read('dang-dung')).title, 't-dang-dung');
  });

  test('giờ trong thùng rác do máy khách ghi sai về quá khứ: còn chờ đủ 30 ngày kể từ lần ghi cuối (giờ máy chủ)', async () => {
    await seed('dong-ho-sai', cutoff - 365 * DAY, { updated: NOW.getTime() - DAY });
    assert.equal(await emptyOldTrash(getFirestore(), NOW), 0);
    assert.equal((await read('dong-ho-sai')).title, 't-dong-ho-sai');
  });

  test('nhiều lô, tombstone cũ còn trashedAt không làm lặp mãi; chạy lại không đổi gì', async () => {
    for (let i = 0; i < 5; i++) await seed(`c${i}`, cutoff - DAY - i);
    await seed('da-xoa', cutoff - 10 * DAY, { extra: { purged: true, title: '' } });
    assert.equal(await emptyOldTrash(getFirestore(), NOW, 2), 5);
    assert.equal((await read('da-xoa')).revision, 4);
    const rev = (await read('c0')).revision;
    assert.equal(await emptyOldTrash(getFirestore(), NOW, 2), 0);
    assert.equal((await read('c0')).revision, rev);
  });

  test('vừa được khôi phục giữa lúc đọc và ghi: kiểm lại trong transaction nên giữ', async () => {
    await seed('a', cutoff - DAY);
    const purged = await emptyOldTrash(getFirestore(), NOW, 500, async (ref) => {
      await ref.update({ trashedAt: null, updatedAt: at(NOW.getTime()) });
    });
    assert.equal(purged, 0);
    assert.equal((await read('a')).title, 't-a');
  });

  test('gỡ liên kết sự kiện của ghi chú đã xóa hẳn, giữ liên kết khác', async () => {
    await seed('a', cutoff - DAY);
    await seed('b', null);
    for (const [id, noteId] of [['e1', 'a'], ['e2', 'b']]) await ws('w1').collection('eventNotes').doc(id).set({ eventId: id, noteId, purged: false, updatedAt: at(0), updatedBy: 'o' });
    await emptyOldTrash(getFirestore(), NOW);
    const links = (await ws('w1').collection('eventNotes').orderBy('eventId').get()).docs.map((d) => [d.data().noteId, d.data().purged]);
    assert.deepEqual(links, [['', true], ['b', false]]);
  });

  test('không đụng không gian cá nhân và không gian đang chờ xóa; một không gian lỗi không chặn không gian khác', async () => {
    await seed('ca-nhan', cutoff - DAY, { wid: 'p_o' });
    await ws('p_o').set({ x: 1 });
    await seedWorkspace('w2', { o: 'owner' });
    await ws('w2').update({ deleteAt: at(NOW.getTime() + DAY) });
    await seed('cho-xoa', cutoff - DAY, { wid: 'w2' });
    await seed('a', cutoff - DAY);
    await seedWorkspace('w0', { o: 'owner' });
    await seed('hong', cutoff - DAY, { wid: 'w0' });

    const purged = await emptyOldTrash(getFirestore(), NOW, 500, async (ref) => {
      if (ref.id === 'hong') throw new Error('lỗi giả');
    });
    assert.equal(purged, 1);
    assert.deepEqual([(await read('ca-nhan', 'p_o')).purged, (await read('cho-xoa', 'w2')).purged, (await read('hong', 'w0')).purged], [false, false, false]);
  });

  test('hàm lịch gọi được, dùng giờ máy chủ', async () => {
    await seed('cu', Date.now() - (TRASH_RETENTION.days + 1) * DAY);
    await seed('moi', Date.now() - DAY);
    await emptyTrash.run({} as never);
    assert.deepEqual(await purgedIds(), ['cu']);
  });
});
