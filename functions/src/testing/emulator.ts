// Tiện ích test Cloud Functions trên Firestore Emulator (R3-DESIGN lát F1). Chỉ dùng trong test; không được export từ index.ts.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { initializeTestEnvironment, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { getApps, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import type { CallableFunction, CallableRequest } from 'firebase-functions/v2/https';

/** Project `demo-*`: Emulator không gọi mạng và không chạm `teamnotes-dev`. */
export const TEST_PROJECT = 'demo-best-note-functions';

/** Lý do bỏ qua test (không có Emulator), hoặc `undefined` khi chạy được. */
export function skipReason(): string | undefined {
  return process.env.FIRESTORE_EMULATOR_HOST ? undefined : 'cần FIRESTORE_EMULATOR_HOST (xem functions/README.md)';
}

/** Khởi tạo Admin SDK trỏ vào Emulator (một lần cho cả tiến trình test). */
export function setupEmulator(): void {
  process.env.GCLOUD_PROJECT = TEST_PROJECT;
  if (getApps().length === 0) initializeApp({ projectId: TEST_PROJECT });
}

/** Môi trường kiểm Security Rules (`firebase/firestore.rules` thật) trên cùng Emulator, để xem máy khách thấy gì sau khi Function ghi. */
export async function rulesEnv(): Promise<RulesTestEnvironment> {
  const rules = readFileSync(join(__dirname, '../../../firebase/firestore.rules'), 'utf8');
  return initializeTestEnvironment({ projectId: TEST_PROJECT, firestore: { rules } });
}

/** Xóa toàn bộ dữ liệu Firestore Emulator của project test. */
export async function clearFirestore(): Promise<void> {
  const host = process.env.FIRESTORE_EMULATOR_HOST;
  const res = await fetch(`http://${host}/emulator/v1/projects/${TEST_PROJECT}/databases/(default)/documents`, { method: 'DELETE' });
  if (!res.ok) throw new Error(`Không xóa được dữ liệu Emulator: ${res.status}`);
}

/** Gọi callable như người dùng `uid` (không có `uid` = chưa đăng nhập) mà không qua mạng: dùng `.run` của callable v2. */
export function callAs<T, R>(fn: CallableFunction<T, R>, uid: string | undefined, data: T): Promise<Awaited<R>> {
  const request = { data, auth: uid ? { uid, token: { uid } } : undefined, rawRequest: {} } as unknown as CallableRequest<T>;
  return Promise.resolve(fn.run(request)) as Promise<Awaited<R>>;
}

/** Đọc tài liệu không gian (hoặc thành viên `memberUid`) bằng Admin SDK (bỏ qua Rules), để kiểm thứ Function đã ghi. */
export async function workspaceOf(workspaceId: string, memberUid?: string): Promise<Record<string, unknown>> {
  const ref = getFirestore().collection('workspaces').doc(workspaceId);
  const snap = await (memberUid ? ref.collection('members').doc(memberUid) : ref).get();
  if (!snap.exists) throw new Error(`Không có tài liệu (${workspaceId}${memberUid ? '/' + memberUid : ''})`);
  return snap.data() as Record<string, unknown>;
}
