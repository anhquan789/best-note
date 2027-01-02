import 'dart:async';
import 'dart:io' show Platform;

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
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
  /// [source]/[initial] chỉ để test (thay plugin); bản thật dùng `AppLinks`.
  AppLinksGateway({Stream<Uri> Function()? source, Future<Uri?> Function()? initial})
      : _source = source ?? (() => AppLinks().uriLinkStream),
        _initial = initial ?? (() => AppLinks().getInitialLink());
  final Stream<Uri> Function() _source;
  final Future<Uri?> Function() _initial;

  @override
  Future<Uri?> initialLink() async {
    try {
      return await _initial();
    } catch (_) {
      return null; // không có plugin (test/nền tảng chưa hỗ trợ): coi như không có liên kết
    }
  }

  /// Luồng an toàn: lỗi plugin (không có ở test/nền tảng chưa hỗ trợ, `MissingPluginException`) bị nuốt ngay ở nơi nghe, không thành lỗi chưa bắt.
  @override
  Stream<Uri> get links {
    late final StreamController<Uri> out;
    StreamSubscription<Uri>? sub;
    out = StreamController<Uri>(
      onListen: () {
        try {
          sub = _source().listen(out.add, onError: (Object _) {}, cancelOnError: false);
        } catch (_) {}
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }
}

/// Không có liên kết (máy tính để bàn, web, test chạy trên máy dev): plugin không có ở đó nên không gọi.
class NoAppLinkGateway implements AppLinkGateway {
  const NoAppLinkGateway();
  @override
  Future<Uri?> initialLink() async => null;
  @override
  Stream<Uri> get links => const Stream.empty();
}

/// Chỉ Android và iOS có plugin thật; chỗ khác (kể cả `flutter test` trên máy dev) dùng bản rỗng để không phát `MissingPluginException`.
final appLinkGatewayProvider = Provider<AppLinkGateway>((ref) => !kIsWeb && (Platform.isAndroid || Platform.isIOS) ? AppLinksGateway() : const NoAppLinkGateway());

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
