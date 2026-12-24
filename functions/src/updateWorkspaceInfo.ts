import { HttpsError, onCall } from 'firebase-functions/v2/https';

export const updateWorkspaceInfo = onCall(async (): Promise<Record<string, unknown>> => {
  throw new HttpsError('unimplemented', 'chưa làm');
});
