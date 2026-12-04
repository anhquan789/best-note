import 'package:flutter/painting.dart';

import 'tokens.dart';

/// Màu nền tô sáng 1..5 của khối chữ (0 = không tô → null). Thứ tự như prototype `note-textstyle`: vàng, xanh lá, xanh dương, đỏ, cam.
/// Màu lấy từ token nên đổi theo sáng/tối.
extension HighlightFill on AppTokens {
  Color? highlightFill(int n) => switch (n) {
        1 => accentSoft,
        2 => successSoft,
        3 => infoSoft,
        4 => dangerSoft,
        5 => warnSoft,
        _ => null,
      };
}
