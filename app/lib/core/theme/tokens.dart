import 'package:flutter/material.dart';

/// Design tokens chuyển từ design/prototype/assets/css/tokens.css.
/// Khi prototype đổi, cập nhật file này cho khớp.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.line,
    required this.primary,
    required this.primaryInk,
    required this.primarySoft,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.danger,
    required this.dangerSoft,
    required this.success,
    required this.successSoft,
    required this.warnSoft,
    required this.infoSoft,
    required this.warn,
    required this.info,
    required this.shadow,
    required this.shadowStrong,
    required this.onColor,
    required this.eventColors,
  });

  final Color bg, surface, surface2, surface3;
  final Color ink, ink2, ink3, line;
  final Color primary, primaryInk, primarySoft;
  /// [onAccent] (--on-accent): chữ trên nền hổ phách, mực tối ở cả hai chế độ vì [accent] sáng ở cả hai.
  final Color accent, accentSoft, onAccent;
  final Color danger, dangerSoft, success, successSoft, warn, warnSoft, info, infoSoft;

  /// Màu bóng đổ (--shadow, --shadow-strong) và chữ/icon trên nền màu (--on-color).
  final Color shadow, shadowStrong, onColor;

  /// 8 màu sự kiện / thẻ (--c1…--c8).
  final List<Color> eventColors;

  static const light = AppTokens(
    bg: Color(0xFFFAF8F4),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF3F0EA),
    surface3: Color(0xFFE9E5DD),
    ink: Color(0xFF1B2024),
    ink2: Color(0xFF4A545C),
    ink3: Color(0xFF5F676D),
    line: Color(0xFFE3DED5),
    primary: Color(0xFF0F766E),
    primaryInk: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFD9F0EC),
    accent: Color(0xFFBF7B09),
    accentSoft: Color(0xFFFDEFD0),
    onAccent: Color(0xFF1B2024),
    danger: Color(0xFFC62828),
    dangerSoft: Color(0xFFFBE3E1),
    success: Color(0xFF2D7A31),
    successSoft: Color(0xFFE1F2E2),
    warn: Color(0xFF9C5D00),
    warnSoft: Color(0xFFFFF0D6),
    info: Color(0xFF1D5FBF),
    infoSoft: Color(0xFFE1ECFB),
    shadow: Color(0x1F14181C),
    shadowStrong: Color(0x3814181C),
    onColor: Color(0xFFFFFFFF),
    eventColors: [
      Color(0xFF0F766E), Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFFDB2777),
      Color(0xFFEA580C), Color(0xFFBA7F04), Color(0xFF159E48), Color(0xFF475569),
    ],
  );

  static const dark = AppTokens(
    bg: Color(0xFF121518),
    surface: Color(0xFF1B1F23),
    surface2: Color(0xFF242A2F),
    surface3: Color(0xFF2E353B),
    ink: Color(0xFFECEFF1),
    ink2: Color(0xFFB4BDC4),
    ink3: Color(0xFF959FA6),
    line: Color(0xFF2E353B),
    primary: Color(0xFF3FC1B3),
    primaryInk: Color(0xFF06201D),
    primarySoft: Color(0xFF173A36),
    accent: Color(0xFFFBBF24),
    accentSoft: Color(0xFF3A2E10),
    onAccent: Color(0xFF1B2024),
    danger: Color(0xFFFF8A80),
    dangerSoft: Color(0xFF3E1F1D),
    success: Color(0xFF81C784),
    successSoft: Color(0xFF1D3320),
    warn: Color(0xFFFFB74D),
    warnSoft: Color(0xFF3A2C12),
    info: Color(0xFF8AB4F8),
    infoSoft: Color(0xFF1B2B45),
    shadow: Color(0x80000000),
    shadowStrong: Color(0xA6000000),
    onColor: Color(0xFF0B1114),
    eventColors: [
      Color(0xFF3FC1B3), Color(0xFF7AA7FF), Color(0xFFB79BFF), Color(0xFFFF8CC1),
      Color(0xFFFF9B66), Color(0xFFE6C14D), Color(0xFF6FD98C), Color(0xFFA5B4C4),
    ],
  );

  /// Tăng tương phản (Q272): chỉ đổi chữ phụ (≥ 7:1) và đường viền (≥ 3:1); khớp `--hc-*` trong tokens.css.
  static final lightHighContrast = light.copyWith(ink2: const Color(0xFF333B41), ink3: const Color(0xFF3D454B), line: const Color(0xFF787269));
  static final darkHighContrast = dark.copyWith(ink2: const Color(0xFFDCE2E6), ink3: const Color(0xFFC6CED4), line: const Color(0xFF858E96));

  // Khoảng cách (--s*), bo góc (--r-*), vùng chạm tối thiểu (--touch, NFR-020).
  static const double s1 = 4, s2 = 8, s3 = 12, s4 = 16, s5 = 20, s6 = 24, s8 = 32, s10 = 40;
  static const double rSm = 8, rMd = 12, rLg = 16, rXl = 24, rPill = 999, rGrab = 2;
  static const double touch = 48;
  // Nền ô ngày lịch tháng: màu chính đậm thêm 4% mỗi sự kiện, tối đa 16% (prototype `--heat`: min(4 x n, 16)).
  static const double monthHeatStep = .04, monthHeatMax = .16, notifUnreadFade = .7;
  // Độ đậm của dải giờ làm việc trên lưới lịch (--work-band-opacity): primarySoft pha nhạt để vạch giờ và sự kiện vẫn nổi.
  static const double workBandOpacity = 0.45;
  // Thanh kéo của bảng dưới (--grabber-w/--grabber-h); màu surface3, bo góc rGrab.
  static const double grabberW = 40, grabberH = 4;

  // Nửa bước và vùng chạm bổ sung (--s-half, --s1h, --s2h, --touch-min, --touch-lg).
  static const double sHalf = 2, s1h = 6, s2h = 10;
  static const double touchMin = 44, touchLg = 56;

  /// Bề rộng thanh điều hướng bên (cửa sổ Medium/Expanded).
  static const double navRail = 96;


  // Kích thước lẻ nằm ngoài thang s*/r*/touch, giữ NGUYÊN giá trị đang dùng để không đổi giao diện (tên theo dp: d14 = 14dp).
  // Dùng cho khoảng cách, bo góc và khung minh hoạ. Gom dần về thang chuẩn khi thiết kế cho phép (CSS: `--d14`).
  static const double dPx = 1, d1p5 = 1.5, d3 = 3, d4 = 4, d5 = 5, d6 = 6, d7 = 7, d10 = 10, d14 = 14, d15 = 15, d18 = 18, d20 = 20, d22 = 22, d25 = 25, d26 = 26, d28 = 28, d30 = 30, d32 = 32, d34 = 34, d36 = 36, d42 = 42, d46 = 46, d52 = 52, d54 = 54, d56 = 56, d60 = 60, d64 = 64, d72 = 72, d80 = 80, d84 = 84, d96 = 96, d100 = 100, d104 = 104, d110 = 110, d116 = 116, d124 = 124, d132 = 132, d176 = 176, d206 = 206, d300 = 300, d360 = 360;

  // Độ dày viền (--stroke, --stroke-strong).
  static const double stroke = 1, strokeStrong = 2;

  // Cỡ chữ (--t-*, chưa nhân hệ số cỡ chữ: `ts()` lo việc đó).
  static const double tNano = 9, tMicro = 11, tXs = 12, tCode = 12.5, tSm = 14, tBody = 16, tH = 17, tLg = 18, tXl = 20, tTitle = 22, tDisplay = 28,
      tFine = 10, tCaption = 13, tLead = 15, tSubhead = 21, tHeading = 24, tHeadline = 26, tAvatarLg = 34, tStat = 40;
  // tFine: số tuần/"+N" trong ô lịch tháng; tCaption/tLead: chữ phụ 13 và chữ dẫn 15 (nhãn bước, tiêu đề mục xóa tài khoản); tSubhead/tHeading/tHeadline: tiêu đề màn xóa tài khoản,
  // hồ sơ, chi tiết sự kiện; tAvatarLg: chữ cái trong avatar hồ sơ; tStat: số lớn của hàng đợi đồng bộ.
  // tNano: chữ cái đầu trong huy hiệu avatar nhỏ ở dòng ghi chú; tCode: chữ đơn cách (Menlo) của văn bản điều khoản/đồng ý.

  /// --font-mono: ui-monospace, "SF Mono", Menlo, Consolas, monospace (mã liên kết, mã mời).
  static const String fontMono = 'Menlo';
  static const List<String> fontMonoFallback = ['SF Mono', 'Consolas', 'monospace'];
  // Lưới giờ của lịch ngày/tuần (--cal-hour-h, --cal-gutter-w).
  /// Chiều cao tối thiểu của một màn / một bảng trước khi chuyển sang cuộn cả khối (máy xoay ngang mở bàn phím).
  static const double minPageH = 320, minSheetH = 260;
  static const double calHourH = 64, calGutterW = 48, calHourHDense = 56, calGutterWDense = 40;
  /// Trung tính cố định, không đổi theo theme (--white / --black trong tokens.css).
  static const Color white = Color(0xFFFFFFFF), black = Color(0xFF000000);

  // Bóng đổ dựng từ token, khớp --shadow-1/2/3 của prototype.
  List<BoxShadow> get elev1 => [
        BoxShadow(color: shadow.withValues(alpha: shadow.a * .67), offset: const Offset(0, 1), blurRadius: 2),
        BoxShadow(color: shadow.withValues(alpha: shadow.a * .33), offset: const Offset(0, 1), blurRadius: 1),
      ];
  List<BoxShadow> get elev2 => [
        BoxShadow(color: shadow, offset: const Offset(0, 6), blurRadius: 20),
        BoxShadow(color: shadow.withValues(alpha: shadow.a * .5), offset: const Offset(0, 2), blurRadius: 6),
      ];
  List<BoxShadow> get elev3 => [BoxShadow(color: shadowStrong, offset: const Offset(0, 16), blurRadius: 48)];

  @override
  AppTokens copyWith({Color? ink2, Color? ink3, Color? line}) => AppTokens(
        bg: bg, surface: surface, surface2: surface2, surface3: surface3,
        ink: ink, ink2: ink2 ?? this.ink2, ink3: ink3 ?? this.ink3, line: line ?? this.line,
        primary: primary, primaryInk: primaryInk, primarySoft: primarySoft,
        accent: accent, accentSoft: accentSoft, onAccent: onAccent,
        danger: danger, dangerSoft: dangerSoft, success: success, successSoft: successSoft,
        warn: warn, warnSoft: warnSoft, info: info, infoSoft: infoSoft,
        shadow: shadow, shadowStrong: shadowStrong, onColor: onColor, eventColors: eventColors,
      );

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) => t < 0.5 ? this : (other as AppTokens? ?? this);
}

extension AppTokensX on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}
