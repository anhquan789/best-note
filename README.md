# Best Note

Ứng dụng ghi chú + lịch cho nhóm (Flutter + Firebase). Kiến trúc: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Giao diện tham chiếu: `design/prototype/`.

```
app/        Flutter (iOS/Android) — theme từ token prototype, 3 tab đáy
functions/  Cloud Functions (TypeScript, asia-southeast1)
firebase/   firebase.json, firestore/storage rules, indexes, .firebaserc (dev/staging/prod)
web/public/ Hosting: trang tải app, liên kết công khai, xóa tài khoản
docs/       Tài liệu
design/     Prototype HTML
```

## Chạy
```bash
# App
cd app && flutter pub get && flutter run

# Functions
cd functions && npm install && npm run build

# Emulator (cần: firebase login, đã có project thật hoặc dùng --project demo-bestnote)
cd firebase && firebase emulators:start --project demo-bestnote

# Xem prototype
cd design/prototype && python3 -m http.server 8765
```

## Chưa làm (M0)
- `flutterfire configure` cho 3 môi trường, khởi tạo `Firebase.initializeApp`.
- Drift (offline), i18n vi/en/ja, spike Yjs + editor + IME.
- Test Security Rules bằng Emulator.
