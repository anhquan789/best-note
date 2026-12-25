import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/env/app_env.dart';
import '../../core/env/app_link.dart';
import '../../core/router/app_router.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Cổng nhận liên kết mở app (scheme riêng). Bản thật bọc plugin `app_links`; test thay bằng bản giả.
abstract class AppLinkGateway {
  /// Liên kết đã mở app từ trạng thái đóng (null nếu không có).
  Future<Uri?> initialLink();

  /// Liên kết đến khi app đang chạy.
  Stream<Uri> get links;
}

class AppLinksGateway implements AppLinkGateway {
  AppLinksGateway() : _links = AppLinks();
  final AppLinks _links;

  @override
  Future<Uri?> initialLink() async {
    try {
      return await _links.getInitialLink();
    } catch (_) {
      return null; // không có plugin (test/nền tảng chưa hỗ trợ): coi như không có liên kết
    }
  }

  @override
  Stream<Uri> get links => _links.uriLinkStream.handleError((Object _) {});
}

final appLinkGatewayProvider = Provider<AppLinkGateway>((ref) => AppLinksGateway());

/// Mở liên kết mời → màn xem trước `/join/<mã>` (không tự tham gia: app khác có thể đăng ký cùng scheme). Chưa đăng nhập thì màn đó tự hiện "cần
/// đăng nhập" và nhớ đích để quay lại sau khi đăng nhập. Liên kết lạ bị bỏ ([routeForAppLink]); không ghi liên kết hay mã vào nhật ký.
/// Chỉ hoạt động ở release (dev/staging cũng chạy release trên máy thật).
final appLinkBootProvider = Provider<void>((ref) {
  if (!ref.watch(releaseModeProvider)) return;
  final gw = ref.watch(appLinkGatewayProvider);
  final env = ref.watch(appEnvProvider);
  void open(Uri? u) {
    if (u == null) return;
    final route = routeForAppLink(u, env);
    if (route != null) ref.read(routerProvider).go(route);
  }

  final sub = gw.links.listen(open, onError: (Object _) {});
  ref.onDispose(sub.cancel);
  unawaited(gw.initialLink().then(open, onError: (Object _) {}));
});
