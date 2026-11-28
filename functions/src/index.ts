import { initializeApp } from 'firebase-admin/app';
import { setGlobalOptions } from 'firebase-functions/v2';

initializeApp();
// Vùng Singapore, khớp Firestore (xem docs/ARCHITECTURE.md mục 1).
setGlobalOptions({ region: 'asia-southeast1', maxInstances: 10 });

export { createWorkspace } from './workspace';
