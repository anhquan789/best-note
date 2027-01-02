// Q185 (R3-DESIGN mục 10 câu 8): dọn nhật ký kiểm toán quá 90 ngày. Chạy trên Firestore Emulator (xem functions/README.md).
import assert from 'node:assert/strict';
import { before, beforeEach, describe, test } from 'node:test';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';
import { AUDIT_RETENTION } from './limits';
import { purgeAudit, purgeOldAudit } from './purgeAudit';
import { clearFirestore, membersOf, seedWorkspace, setupEmulator, skipReason } from './testing/emulator';

const skip = skipReason();
const DAY = 86_400_000;
const NOW = new Date('2027-01-01T00:00:00Z');
const cutoff = NOW.getTime() - AUDIT_RETENTION.days * DAY;

async function log(wid: string, id: string, at: number): Promise<void> {
  await getFirestore().collection('workspaces').doc(wid).collection('audit').doc(id).set({ action: 'x', actor: 'o', at: Timestamp.fromMillis(at) });
}
const ids = async (wid: string) => (await getFirestore().collection('workspaces').doc(wid).collection('audit').get()).docs.map((d) => d.id).sort();

describe('Q185 dọn audit trên Emulator', { skip }, () => {
  before(() => setupEmulator());
  beforeEach(async () => clearFirestore());

  test('giữ đúng 90 ngày: cũ hơn thì xóa, đúng mốc và mới hơn thì giữ; dữ liệu khác nguyên vẹn', async () => {
    assert.equal(AUDIT_RETENTION.days, 90);
    for (const wid of ['w1', 'w2']) {
      await seedWorkspace(wid, { o: 'owner' });
      await log(wid, 'cu', cutoff - 1);
      await log(wid, 'rat-cu', cutoff - 100 * DAY);
      await log(wid, 'dung-moc', cutoff);
      await log(wid, 'moi', NOW.getTime() - DAY);
    }
    await getFirestore().collection('workspaces').doc('w1').collection('notes').doc('n').set({ at: Timestamp.fromMillis(0) });

    assert.equal(await purgeOldAudit(getFirestore(), NOW), 4);

    for (const wid of ['w1', 'w2']) {
      assert.deepEqual(await ids(wid), ['dung-moc', 'moi']);
      assert.deepEqual(await membersOf(wid), { o: 'owner' });
    }
    assert.ok((await getFirestore().collection('workspaces').doc('w1').collection('notes').doc('n').get()).exists);
  });

  test('nhiều hơn một lô vẫn xóa hết; chạy lại không xóa thêm', async () => {
    await seedWorkspace('w1', { o: 'owner' });
    for (let i = 0; i < 5; i++) await log('w1', `c${i}`, cutoff - DAY);
    assert.equal(await purgeOldAudit(getFirestore(), NOW, 2), 5);
    assert.deepEqual(await ids('w1'), []);
    assert.equal(await purgeOldAudit(getFirestore(), NOW, 2), 0);
  });

  test('hàm lịch gọi được, dùng giờ hiện tại', async () => {
    await seedWorkspace('w1', { o: 'owner' });
    await log('w1', 'cu', Date.now() - (AUDIT_RETENTION.days + 1) * DAY);
    await log('w1', 'moi', Date.now());
    await purgeAudit.run({} as never);
    assert.deepEqual(await ids('w1'), ['moi']);
  });
});
