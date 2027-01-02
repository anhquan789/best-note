import 'app_env.dart';

/// Mã định danh app dùng làm scheme liên kết mời: một hằng duy nhất, KHÔNG dùng tên thương hiệu (chưa chốt). Khớp `applicationId` Android
/// (`com.bestnote.best_note`, gạch dưới đổi thành gạch ngang vì scheme không cho gạch dưới). Android và iOS lấy cùng chuỗi này (xem test `app_link_test`).
const appLinkIdentifier = 'com.bestnote.best-note';

/// Scheme của một flavor: mã định danh + hậu tố flavor (dev/staging) nên bản dev không cướp liên kết của bản thật.
String appLinkScheme(AppEnv env) => '$appLinkIdentifier${env.idSuffix}';

/// Liên kết mời để gửi cho người khác: `<scheme>://join/<mã>`. Mã luôn được mã hóa phần trăm.
String inviteLink(AppEnv env, String code) => '${appLinkScheme(env)}://join/${Uri.encodeComponent(code)}';

/// Bộ ký tự của mã mời (ký tự đầu phải là chữ/số để không thành `.`/`..`).
final _codePattern = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._\-]{3,127}$');

/// Liên kết mở app → đường dẫn nội bộ `/join/<mã>`, CHỈ khi đúng scheme của flavor này, host `join`, đúng một đoạn đường dẫn là mã hợp lệ và không có
/// userinfo/cổng. Mọi thứ khác (kể cả liên kết của app khác đăng ký cùng scheme) trả null. Query/fragment bị bỏ. Chỉ dẫn tới màn xem trước, không tự tham gia.
String? routeForAppLink(Uri uri, AppEnv env) {
  if (uri.scheme.toLowerCase() != appLinkScheme(env)) return null;
  if (uri.host.toLowerCase() != 'join' || uri.userInfo.isNotEmpty || uri.hasPort) return null;
  final segs = uri.pathSegments;
  if (segs.length != 1 || !_codePattern.hasMatch(segs.single)) return null;
  return '/join/${Uri.encodeComponent(segs.single)}';
}
