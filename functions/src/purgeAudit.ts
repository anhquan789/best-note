import type { Firestore } from 'firebase-admin/firestore';
import { onSchedule } from 'firebase-functions/v2/scheduler';

export async function purgeOldAudit(_db: Firestore, _now: Date = new Date(), _batchSize?: number): Promise<number> {
  throw new Error('chưa làm');
}

export const purgeAudit = onSchedule('every day 04:00', async () => {
  throw new Error('chưa làm');
});
