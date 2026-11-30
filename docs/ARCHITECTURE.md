# Kiến trúc & hạ tầng — Best Note (Team Calendar Notes)

> Trạng thái: **ĐỀ XUẤT v0.1** để thảo luận. Đã chốt: **Flutter + Firebase**. Các mục đánh dấu ⚠ là giả định, cần xác nhận.
> Giao diện tham chiếu: `design/prototype/` (131 màn hình, chỉ là tham chiếu hình ảnh, không phải đặc tả).

## 1. Giả định (⚠ chờ xác nhận)
| # | Giả định | Ảnh hưởng nếu sai |
|---|---|---|
| 1 | Nền tảng 1.0: **iOS + Android**; web chỉ có trang liên kết công khai và trang xóa tài khoản | Thêm web app đầy đủ → Flutter Web hoặc app riêng |
| 2 | Quy mô 6–12 tháng đầu: ≤ 10.000 người dùng, ≤ 2.000 không gian | Lớn hơn → xem lại chi phí Firestore |
| 3 | Vùng dữ liệu: **`asia-east1` (Đài Loan)** cho Firestore, Storage và Cloud Functions — đã chốt (2026-11-30); vùng Firestore không đổi được sau khi tạo | Yêu cầu lưu trong nước → không đáp ứng được bằng Firebase |
| 4 | Họp trực tiếp/bảng vẽ **ngoài 1.0** (D-73) | Đưa vào 1.0 → thêm Realtime Database/WebSocket |
| 5 | Xóa tài khoản hoàn tất trong 30 ngày (NFR-018) | Đổi thời hạn → chỉnh job xóa |

## 2. Tổng quan

```
┌────────────────────────── Flutter app (iOS/Android) ──────────────────────────┐
│ UI (theo prototype) → State (Riverpod) → Repository                           │
│                                   │                                           │
│   Drift/SQLite (nguồn dữ liệu cục bộ, offline-first)  ◄─ hàng đợi đồng bộ     │
│   Yjs doc (nội dung ghi chú) ◄──────────────┐                                 │
└───────────────┬─────────────────────────────┼─────────────────────────────────┘
                │ Firestore SDK / Functions   │
┌───────────────▼─────────────────────────────▼─────────────────────────────────┐
│ Firebase Auth (Google, Apple, Email)   App Check (Play Integrity / DeviceCheck)│
│ Firestore (metadata, lịch, quyền, bình luận, update Yjs)   Cloud Storage (tệp)│
│ Cloud Functions 2nd gen (Node/TS): quyền, mời, xóa, gói, Google Calendar sync │
│ FCM (push)   Cloud Scheduler (nhắc hẹn, dọn thùng rác, xóa tài khoản)         │
│ Remote Config (kill-switch, giới hạn gói)   Crashlytics + Analytics           │
│ Firebase Hosting (liên kết công khai, trang xóa tài khoản, trang tải app)     │
└────────────────────────────────────────────────────────────────────────────────┘
        │ OAuth                                   │ Webhook
   Google Calendar API                    Apple/Google Play (IAP) → Functions
```

## 3. Client (Flutter)
- **Cấu trúc**: feature-first (`lib/features/{auth,workspace,notes,calendar,editor,sharing,settings}`), `lib/core` (theme, i18n, router, sync), `lib/data` (Drift, Firestore, repositories).
- **State**: Riverpod. **Điều hướng**: go_router (deep link cho liên kết mời/chia sẻ).
- **Design tokens**: chuyển từ `design/prototype/assets/css` sang `ThemeData` + `ThemeExtension`. Sáng/tối, cỡ chữ 85–200%, vùng chạm ≥ 44 dp (theo UX-FINDINGS). **Một bộ theme dùng chung, cấm hardcode màu/bóng/kích thước ở màn hình** (xem `.claude/skills/theme-consistency/SKILL.md`).
- **i18n**: `intl`/ARB cho vi, en, ja. Prototype có sẵn chuỗi trong `assets/js` để trích.
- **Offline-first**: UI đọc từ Drift; ghi vào Drift + `outbox`; worker đẩy lên Firestore khi có mạng. Trạng thái đồng bộ (chờ, xung đột, bị từ chối) khớp nhóm màn `08-notifications-sync`.
- **Editor**: `flutter_quill` hoặc AppFlowy Editor làm giao diện; nội dung là tài liệu **Yjs** (xem mục 5). ⚠ Cần spike 1–2 tuần: Yjs trên Dart (`y_crdt`, binding FFI) và độ tương thích với IME tiếng Việt/Nhật (có màn `edit-ime`).
- **Widget màn hình chính** (có `note-widget`, `cal-widget`): `home_widget`, cập nhật qua dữ liệu Drift.

## 4. Mô hình dữ liệu Firestore (rút gọn)
```
users/{uid}                      profile, locale, prefs, fcmTokens
workspaces/{wid}                 name, plan, ownerUid, createdAt, deletedAt?
workspaces/{wid}/members/{uid}   role (owner|admin|editor|commenter|viewer), joinedAt
workspaces/{wid}/invites/{id}    token hash, role, expiresAt, maxUses
workspaces/{wid}/folders/{fid}   name, parentId (một cấp)
workspaces/{wid}/notes/{nid}     title, folderId, tags[], eventId?, updatedAt, trashedAt?, shareLink?
workspaces/{wid}/notes/{nid}/updates/{uid}   bản cập nhật Yjs (nhị phân, gộp định kỳ)
workspaces/{wid}/notes/{nid}/snapshots/{sid} phiên bản đặt tên/tự động
workspaces/{wid}/notes/{nid}/comments/{cid}  anchor (Yjs relative position), thread, resolved
workspaces/{wid}/events/{eid}    start, end, tz, rrule, invitees, color, googleId?
workspaces/{wid}/tasks/{tid}     due, done, assignee, noteId?
users/{uid}/notifications/{id}   loại, đã đọc
publicLinks/{token}              wid, nid, bật/tắt (đọc bằng Function, không đọc trực tiếp)
```
- Phân quyền kiểm bằng **Security Rules** đọc `members/{uid}.role` (dùng `get()`; mỗi lần đọc tốn 1 read, nên cân nhắc custom claims cho vai trò chính khi cần tối ưu).
- Tệp đính kèm: `gs://…/workspaces/{wid}/notes/{nid}/{file}`, giới hạn 25 MB (⚠ số minh họa), Storage Rules kiểm vai trò.

## 5. Soạn thảo cộng tác & phiên bản
- Mỗi ghi chú là **Yjs doc**. Client ghi bản cập nhật nhỏ vào `updates/`, các máy khác nghe `snapshots` listener và áp dụng. Offline: tích lũy bản cập nhật cục bộ, gộp khi có mạng — không mất dữ liệu, không cần giải quyết xung đột thủ công.
- **Cloud Function nén**: khi `updates/` vượt ngưỡng (ví dụ 200 bản hoặc 1 MB) → gộp thành một bản, xóa bản cũ (giảm chi phí đọc).
- **Phiên bản** (`ver-*`): snapshot tự động mỗi N phút/khi đóng ghi chú + phiên bản đặt tên; khôi phục = tạo update mới đưa nội dung về trạng thái cũ (không rewrite lịch sử).
- **Hiện diện** (con trỏ, avatar): dùng Firestore doc `presence` với TTL, cập nhật 5–10 giây/lần. ⚠ Nếu cần mượt hơn thì dùng Realtime Database (rẻ hơn cho ghi tần suất cao).
- **Bình luận**: neo bằng Yjs relative position để bám theo đoạn văn khi văn bản đổi; mất neo → trạng thái "mồ côi" (`cmt-orphan`).

## 6. Cloud Functions (Node/TypeScript, 2nd gen)
| Nhóm | Hàm | Kích hoạt |
|---|---|---|
| Quyền | `createWorkspace`, `inviteMember`, `acceptInvite`, `changeRole`, `transferOwnership`, `leaveWorkspace` | callable |
| Liên kết | `createPublicLink`, `getPublicNote` (đọc chỉ xem, giới hạn tốc độ) | callable / HTTPS |
| Yjs | `compactUpdates`, `createSnapshot` | Firestore trigger / schedule |
| Thông báo | `onComment`, `onMention`, `onInvite`, `sendReminders` | trigger + Scheduler |
| Lịch | `googleCalendarConnect/Sync` (OAuth, refresh token lưu trong Secret Manager/Firestore mã hóa), webhook push của Google | callable + HTTPS |
| Gói | `verifyPurchase`, webhook App Store/Play → cập nhật `workspaces.plan` | HTTPS |
| Vòng đời | `emptyTrash` (30 ngày), `processAccountDeletion` (30 ngày, xóa dữ liệu + ẩn danh "Người dùng đã xóa") | Scheduler |
| Vận hành | `exportWorkspace` (US-1503 sao lưu/khôi phục) | callable |

Quy tắc: mọi thao tác thay đổi quyền, gói, xóa đều qua Functions (Admin SDK), **không** cho client ghi trực tiếp.

## 7. Bảo mật
- **Auth**: Google, Apple (hỗ trợ email ẩn), email link. Liên kết tài khoản theo email đã xác minh.
- **App Check** bắt buộc cho Firestore/Storage/Functions (Play Integrity, App Attest).
- **Security Rules** có test bằng Firebase Emulator trong CI (ma trận vai trò × thao tác, nguồn: PERMISSIONS.md).
- Token mời/liên kết công khai: ngẫu nhiên ≥ 128 bit, lưu **băm**, có hạn và thu hồi.
- Khóa ứng dụng (`set-applock`): sinh trắc học cục bộ; Drift mã hóa bằng SQLCipher, khóa trong Keychain/Keystore.
- Quyền riêng tư: đồng ý phân tích/crash tách riêng (`priv-consent`), kill-switch qua Remote Config.

## 8. Môi trường, CI/CD, giám sát
- **3 project Firebase**: `bestnote-dev`, `bestnote-staging`, `bestnote-prod`; Emulator Suite cho local.
- **Monorepo**:
  ```
  best-note/
    app/            Flutter
    functions/      Cloud Functions (TS)
    firebase/       firestore.rules, storage.rules, indexes, firebase.json
    web/            Hosting (liên kết công khai, trang xóa tài khoản)
    docs/  design/
  ```
- **CI (GitHub Actions)**: `flutter analyze` + test, `functions` lint/test, **rules test với Emulator**, build app (Fastlane) → Firebase App Distribution (dev/staging) → TestFlight/Play internal; deploy `firebase deploy` theo nhánh (`main` → staging, tag → prod, cần duyệt tay).
- **Giám sát**: Crashlytics, Performance Monitoring, Cloud Logging + cảnh báo (lỗi Functions, tăng đột biến đọc Firestore), ngân sách GCP có cảnh báo.
- **Sao lưu**: Firestore scheduled backup (PITR 7 ngày + export hằng tuần sang Storage), Storage bật versioning cho bucket prod.

## 9. Chi phí ước tính (⚠ rất thô, cần đo lại sau spike)
Blaze (trả theo dùng). Với ~2.000 người dùng hoạt động hằng ngày: Firestore (đọc/ghi + listener Yjs) và Functions chiếm phần lớn, ước **50–200 USD/tháng**; Storage/Hosting/FCM gần như không đáng kể. Rủi ro chính: số lần đọc từ `updates/` và `get()` trong Rules → đã giảm bằng nén update và custom claims. Nên đặt budget alert 50/100/200 USD ngay từ đầu.

## 10. Lộ trình đề xuất
| Mốc | Nội dung |
|---|---|
| M0 (2 tuần) | Khung monorepo, Firebase 3 môi trường, CI, theme từ token prototype, **spike Yjs + editor + IME** |
| M1 | Auth, workspace, thành viên, vai trò + Rules + test |
| M2 | Ghi chú: danh sách, thư mục, thẻ, thùng rác, tệp; offline Drift/outbox |
| M3 | Editor cộng tác, bình luận, phiên bản |
| M4 | Lịch (tháng/tuần/ngày, lặp, múi giờ), ghi chú ↔ sự kiện, việc |
| M5 | Thông báo, Google Calendar, chia sẻ liên kết, gói/IAP, xóa tài khoản |
| M6 | Hardening: kiểm thử máy thật, hiệu năng, bảo mật, beta |
| Sau 1.0 | Họp trực tiếp/bảng vẽ, widget mở rộng, web app |

## 11. Rủi ro chính
1. **Yjs trên Dart + IME** chưa chín muồi → spike M0; phương án dự phòng: Firestore doc + operational transform đơn giản, hoặc editor Yjs trong WebView.
2. **Chi phí Firestore** tăng theo listener → nén update, giới hạn người cùng sửa, theo dõi sớm.
3. **Khóa vào Firebase** (vendor lock-in) → tách Repository để thay backend được; dữ liệu Yjs nhị phân dễ di chuyển.
4. **Google Calendar OAuth** cần xác minh app của Google (mất vài tuần) → nộp hồ sơ sớm.
5. **Giá/giới hạn gói, thời hạn pháp lý** là số minh họa (UX-FINDINGS mục C) → cần duyệt trước M5.
