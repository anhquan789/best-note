import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Token chuyển động dùng chung (gốc: `--dur-1/2/3`, `--ease`, `--ease-spring` trong `tokens.css`).
///
/// Màn hình KHÔNG tự đặt `Duration` hay `Curve` cho hiệu ứng: lấy từ `context.motion`
/// (`fast`/`base`/`slow`, `standard`/`spring`). Khi hệ thống bật "giảm chuyển động"
/// (`MediaQuery.disableAnimations`) mọi thời lượng về 0 nên hiệu ứng hoàn tất ngay.
/// Thời gian chờ không phải hiệu ứng (giữ để xác nhận, thông báo nổi) là hằng tĩnh, không bị giảm.
@immutable
class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({required this.fast, required this.base, required this.slow, required this.countdown});

  /// 120 / 220 / 340 ms (--dur-1 / --dur-2 / --dur-3) và vòng đếm ngược trang trí 2000 ms.
  static const standardSet = AppMotion(fast: Duration(milliseconds: 120), base: Duration(milliseconds: 220), slow: Duration(milliseconds: 340), countdown: Duration(milliseconds: 2000));

  /// Bản đã giảm chuyển động: mọi thời lượng bằng 0.
  static const reducedSet = AppMotion(fast: Duration.zero, base: Duration.zero, slow: Duration.zero, countdown: Duration.zero);

  /// cubic-bezier(.2,.8,.2,1) — đường cong chuẩn (--ease).
  static const Curve standard = Cubic(.2, .8, .2, 1);

  /// cubic-bezier(.34,1.56,.64,1) — lò xo, vọt nhẹ rồi về (--ease-spring).
  static const Curve spring = Cubic(.34, 1.56, .64, 1);

  /// Giữ để xác nhận xóa tài khoản: là ngưỡng an toàn, không phải hiệu ứng nên không về 0 khi giảm chuyển động.
  static const Duration holdToConfirm = Duration(seconds: 2);

  /// Một vòng quay của biểu tượng "đang đồng bộ" (--dur-spin, `ssSp` trong prototype). Vòng lặp trang trí: khi bật giảm chuyển động thì không quay.
  static const Duration spin = Duration(milliseconds: 1200);

  /// Thời gian hiện thông báo nổi (SnackBar): ngắn / thường / có nút hoàn tác.
  static const Duration toastBrief = Duration(seconds: 2), toast = Duration(seconds: 4), toastWithAction = Duration(milliseconds: 4500);

  final Duration fast, base, slow, countdown;

  /// Thời lượng theo [reduced]: bật giảm chuyển động thì trả về bộ bằng 0.
  AppMotion resolve({required bool reduced}) => reduced ? reducedSet : this;

  // ---- phản hồi rung (không phụ thuộc giảm chuyển động) ----
  /// Chạm nút thường.
  static Future<void> tap() => HapticFeedback.lightImpact();

  /// Đổi lựa chọn (tab, công tắc, chip).
  static Future<void> select() => HapticFeedback.selectionClick();

  /// Hoàn tất việc quan trọng (đã lưu, đã gửi).
  static Future<void> success() => HapticFeedback.mediumImpact();

  /// Hành động nguy hiểm / bị chặn.
  static Future<void> warning() => HapticFeedback.heavyImpact();

  @override
  AppMotion copyWith({Duration? fast, Duration? base, Duration? slow, Duration? countdown}) => AppMotion(fast: fast ?? this.fast, base: base ?? this.base, slow: slow ?? this.slow, countdown: countdown ?? this.countdown);

  @override
  AppMotion lerp(ThemeExtension<AppMotion>? other, double t) => t < .5 ? this : (other as AppMotion? ?? this);
}

extension AppMotionContext on BuildContext {
  /// Token chuyển động đã áp dụng "giảm chuyển động" của hệ thống.
  AppMotion get motion => (Theme.of(this).extension<AppMotion>() ?? AppMotion.standardSet).resolve(reduced: MediaQuery.disableAnimationsOf(this));
}

extension AppMotionPaging on PageController {
  /// Sang trang [page] bằng token chuyển động. Giảm chuyển động thì nhảy thẳng
  /// (`animateToPage` với thời lượng 0 vi phạm assert của Flutter).
  Future<void> goTo(BuildContext context, int page) {
    final m = context.motion;
    if (m.slow == Duration.zero) {
      jumpToPage(page);
      return Future<void>.value();
    }
    return animateToPage(page, duration: m.slow, curve: AppMotion.standard);
  }
}
