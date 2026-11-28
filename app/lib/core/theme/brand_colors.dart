import 'package:flutter/painting.dart';

/// Màu thương hiệu bên thứ ba — ngoại lệ duy nhất được khai báo cứng.
/// Google và Apple bắt buộc nút đăng nhập đúng màu theo guideline thương hiệu của họ,
/// không đổi theo theme app. Khớp biến `--brand-*` trong design/prototype/assets/css/tokens.css.
class BrandPalette {
  const BrandPalette._();

  // Nút "Đăng nhập bằng Google" (nền, chữ, viền) — sáng / tối.
  static const googleBgLight = Color(0xFFFFFFFF),
      googleFgLight = Color(0xFF1F1F1F),
      googleLineLight = Color(0xFFDADCE0);
  static const googleBgDark = Color(0xFF131314),
      googleFgDark = Color(0xFFE3E3E3),
      googleLineDark = Color(0xFF8E918F);

  // Nút "Đăng nhập bằng Apple" — Apple đảo đen/trắng theo chế độ.
  static const appleBgLight = Color(0xFF000000),
      appleFgLight = Color(0xFFFFFFFF);
  static const appleBgDark = Color(0xFFFFFFFF), appleFgDark = Color(0xFF000000);

  static Color googleBg(bool dark) => dark ? googleBgDark : googleBgLight;
  static Color googleFg(bool dark) => dark ? googleFgDark : googleFgLight;
  static Color googleLine(bool dark) => dark ? googleLineDark : googleLineLight;
  static Color appleBg(bool dark) => dark ? appleBgDark : appleBgLight;
  static Color appleFg(bool dark) => dark ? appleFgDark : appleFgLight;

  /// Logo "G" 4 màu của Google (đỏ #EA4335, xanh #4285F4, vàng #FBBC05, lục #34A853).
  static const googleMarkSvg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg>';
}
