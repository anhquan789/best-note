// Tiện ích test Cloud Functions trên Firestore Emulator (R3-DESIGN lát F1). Chỉ dùng trong test; không được export từ index.ts.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { initializeTestEnvironment, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { getApps, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import type { CallableFunction, CallableRequest } from 'firebase-functions/v2/https';

/** Project `demo-*`: Emulator không gọi mạng và không chạm `best-note-cfce7`. */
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
export function callAs<T, R>(fn: CallableFunction<T, R>, uid: string | undefined, data: T, claims: Record<string, unknown> = {}): Promise<Awaited<R>> {
  const request = { data, auth: uid ? { uid, token: { uid, ...claims } } : undefined, rawRequest: {} } as unknown as CallableRequest<T>;
  return Promise.resolve(fn.run(request)) as Promise<Awaited<R>>;
}

/** Đọc tài liệu không gian (hoặc thành viên `memberUid`) bằng Admin SDK (bỏ qua Rules), để kiểm thứ Function đã ghi. */
export async function workspaceOf(workspaceId: string, memberUid?: string): Promise<Record<string, unknown>> {
  const ref = getFirestore().collection('workspaces').doc(workspaceId);
  const snap = await (memberUid ? ref.collection('members').doc(memberUid) : ref).get();
  if (!snap.exists) throw new Error(`Không có tài liệu (${workspaceId}${memberUid ? '/' + memberUid : ''})`);
  return snap.data() as Record<string, unknown>;
}

/** Vai trò theo thứ tự quyền giảm dần (khớp firebase/permissions.json). */
export const ROLES = ['owner', 'admin', 'editor', 'commenter', 'viewer'] as const;
export type TestRole = (typeof ROLES)[number];

/** Dựng sẵn một không gian chung: tài liệu, thành viên, chỉ mục ngược `users/{uid}/memberships` và bộ đếm không gian của chủ. Bỏ qua Rules (Admin SDK). */
export async function seedWorkspace(wid: string, members: Record<string, TestRole>, name = 'Nhóm thử'): Promise<void> {
  const db = getFirestore();
  const ownerUid = Object.entries(members).find(([, r]) => r === 'owner')?.[0] ?? 'nobody';
  const batch = db.batch();
  const ws = db.collection('workspaces').doc(wid);
  batch.set(ws, { name, ownerUid, plan: 'free', kind: 'shared', memberCount: Object.keys(members).length, createdAt: new Date() });
  for (const [uid, role] of Object.entries(members)) {
    batch.set(ws.collection('members').doc(uid), { role, joinedAt: new Date() });
    batch.set(db.collection('users').doc(uid).collection('memberships').doc(wid), { wid, role, joinedAt: new Date() });
  }
  await batch.commit();
}

/** Bản đồ uid → vai trò của một không gian. */
export async function membersOf(wid: string): Promise<Record<string, string>> {
  const snap = await getFirestore().collection('workspaces').doc(wid).collection('members').get();
  return Object.fromEntries(snap.docs.map((d) => [d.id, String(d.data().role)]));
}

/** Bản đồ wid → vai trò trong chỉ mục ngược của một người. */
export async function membershipsOf(uid: string): Promise<Record<string, string>> {
  const snap = await getFirestore().collection('users').doc(uid).collection('memberships').get();
  return Object.fromEntries(snap.docs.map((d) => [d.id, String(d.data().role)]));
}

export async function workspaceDoc(wid: string): Promise<Record<string, unknown> | undefined> {
  return (await getFirestore().collection('workspaces').doc(wid).get()).data();
}

/** Nhật ký kiểm toán của một không gian (theo thứ tự thời gian). */
export async function auditOf(wid: string): Promise<Record<string, unknown>[]> {
  const snap = await getFirestore().collection('workspaces').doc(wid).collection('audit').get();
  return snap.docs.map((d) => d.data()).sort((a, b) => String(a.action).localeCompare(String(b.action)));
}

/** Số không gian đang làm chủ mà bộ đếm giới hạn ghi nhận cho `uid` (0 nếu chưa có). */
export async function ownedCountOf(uid: string): Promise<number> {
  const s = await getFirestore().collection('users').doc(uid).collection('limits').doc('workspaces').get();
  return Number(s.data()?.owned ?? 0);
}

/** Số tài liệu `workspaces` hiện có. */
export async function workspaceCount(): Promise<number> {
  return (await getFirestore().collection('workspaces').get()).size;
}

/** Đọc mọi tài liệu (đệ quy) thành một chuỗi JSON, để test khẳng định thứ gì đó KHÔNG xuất hiện ở bất kỳ đâu trong Firestore. */
export async function dumpAll(): Promise<string> {
  const out: Record<string, unknown> = {};
  async function walk(cols: FirebaseFirestore.CollectionReference[]): Promise<void> {
    for (const c of cols) {
      for (const d of await c.get().then((s) => s.docs)) {
        out[d.ref.path] = d.data();
        await walk(await d.ref.listCollections());
      }
    }
  }
  await walk(await getFirestore().listCollections());
  return JSON.stringify(out);
}

/** Các lời mời của một không gian (id → dữ liệu). */
export async function invitesOf(wid: string): Promise<Record<string, Record<string, unknown>>> {
  const snap = await getFirestore().collection('workspaces').doc(wid).collection('invites').get();
  return Object.fromEntries(snap.docs.map((d) => [d.id, d.data()]));
}

/** Sửa trực tiếp một lời mời (bỏ qua Rules), ví dụ làm cho nó hết hạn. */
export async function patchInvite(wid: string, id: string, patch: Record<string, unknown>): Promise<void> {
  await getFirestore().collection('workspaces').doc(wid).collection('invites').doc(id).update(patch);
}

/** Đặt số thành viên ghi trong tài liệu không gian (để kiểm giới hạn gói). */
export async function setMemberCount(wid: string, n: number): Promise<void> {
  await getFirestore().collection('workspaces').doc(wid).update({ memberCount: n });
}
