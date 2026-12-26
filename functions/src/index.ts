import { initializeApp } from 'firebase-admin/app';
import { setGlobalOptions } from 'firebase-functions/v2';

initializeApp();
// Vùng Đài Loan (asia-east1), khớp Firestore (SYNC-DESIGN mục 7 quyết định 3; docs/ARCHITECTURE.md mục 1).
setGlobalOptions({ region: 'asia-east1', maxInstances: 10 });

export { createWorkspace } from './workspace';
export { setMemberRole } from './setMemberRole';
export { removeMember } from './removeMember';
export { leaveWorkspace } from './leaveWorkspace';
export { createInvite } from './createInvite';
export { previewInvite } from './previewInvite';
export { acceptInvite } from './acceptInvite';
export { revokeInvite } from './revokeInvite';
export { transferOwnership } from './transferOwnership';
export { scheduleDeleteWorkspace } from './scheduleDeleteWorkspace';
export { undoDeleteWorkspace } from './undoDeleteWorkspace';
export { purgeWorkspace } from './purgeWorkspace';
export { syncMemberProfile } from './syncMemberProfile';
export { purgeAudit } from './purgeAudit';
export { emptyTrash } from './emptyTrash';
export { leaveAllWorkspaces } from './leaveAllWorkspaces';
export { updateWorkspaceInfo } from './updateWorkspaceInfo';
export { purgeNoteChildren } from './purgeNoteChildren';
