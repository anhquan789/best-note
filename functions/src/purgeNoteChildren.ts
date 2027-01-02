import { getFirestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions/v2';
import { onDocumentWritten } from 'firebase-functions/v2/firestore';

/**
 * Ghi chú bị xóa hẳn (ghi tombstone `purged`) hoặc tài liệu bị xóa (xóa tài khoản, dọn tombstone) thì xóa mọi nhánh con
 * (`comments`, `snapshots`, `updates`): Rules không cho máy khách xóa chúng. Rules cũng chặn tạo thêm dưới tombstone. Idempotent, có thử lại.
 * Chạy ở MỌI lần ghi ghi chú nên phải thoát sớm, không đọc gì khi không phải xóa hẳn.
 */
export const purgeNoteChildren = onDocumentWritten({ document: 'workspaces/{wid}/notes/{nid}', retry: true }, async (event) => {
  const before = event.data?.before;
  const after = event.data?.after;
  if (!before?.exists) return;
  const removed = !after?.exists;
  const tombstoned = after?.data()?.purged === true && before.data()?.purged !== true;
  if (!removed && !tombstoned) return;

  const { wid, nid } = event.params;
  const db = getFirestore();
  const subs = await db.doc(`workspaces/${wid}/notes/${nid}`).listCollections();
  for (const sub of subs) await db.recursiveDelete(sub);
  logger.info('purgeNoteChildren', { workspaceId: wid, noteId: nid, collections: subs.length });
});
