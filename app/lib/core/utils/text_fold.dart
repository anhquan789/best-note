const _from = 'àáảãạăằắẳẵặâầấẩẫậèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵđ';
const _to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

/// Bỏ dấu tiếng Việt và hạ chữ thường để tìm kiếm không phân biệt dấu ("ngôn ngữ" khớp "ngon ngu", "Đồng bộ" khớp "dong bo").
/// Chữ Nhật và chữ Latin khác giữ nguyên (chỉ hạ chữ thường).
String foldVietnamese(String s) {
  final lower = s.toLowerCase();
  final out = StringBuffer();
  for (final r in lower.runes) {
    final c = String.fromCharCode(r);
    final i = _from.indexOf(c);
    out.write(i >= 0 ? _to[i] : c);
  }
  return out.toString();
}
