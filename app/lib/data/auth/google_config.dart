import '../../core/env/app_env.dart';

/// OAuth client loại **Web** của project `best-note-cfce7` (dev và staging dùng chung project). Giá trị công khai, KHÔNG phải bí mật.
/// Android cần nó làm `serverClientId` để Credential Manager cấp idToken cho Firebase.
const _webClientIdBestNoteProject = '86276681446-8imon7489liq54thsgmak066tlbqlj1t.apps.googleusercontent.com';

/// `serverClientId` của Google Sign-In theo flavor; [override] (từ `--dart-define=GOOGLE_SERVER_CLIENT_ID`) thắng nếu không rỗng.
/// Prod chưa có project nên mặc định null (nút ghi "Chưa cấu hình").
String? googleServerClientIdFor(Flavor flavor, {String override = ''}) {
  if (override.trim().isNotEmpty) return override.trim();
  return switch (flavor) {
    Flavor.dev || Flavor.staging => _webClientIdBestNoteProject,
    Flavor.prod => null,
  };
}
