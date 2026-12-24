import { onSchedule } from 'firebase-functions/v2/scheduler';
import type { Firestore } from 'firebase-admin/firestore';

export async function purgeExpiredWorkspaces(_db: Firestore, _now: Date = new Date()): Promise<number> {
  throw new Error('chưa làm');
}

export const purgeWorkspace = onSchedule('every day 03:00', async () => {
  throw new Error('chưa làm');
});
