import { onDocumentWritten } from 'firebase-functions/v2/firestore';

/** Chưa làm (Q201). */
export const purgeNoteChildren = onDocumentWritten('workspaces/{wid}/notes/{nid}', async () => {});
