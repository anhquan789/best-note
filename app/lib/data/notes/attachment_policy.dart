/// Chính sách tệp đính kèm: giới hạn kích thước và chặn loại tệp thực thi/nguy hiểm. Kiểm tra SỚM ở app; kiểm tra thật (kích thước, quét, loại nội dung)
/// còn phải ở Storage rules/Cloud Functions.
class AttachmentPolicy {
  const AttachmentPolicy({this.maxBytes = 25 * 1024 * 1024, this.blockedExtensions = defaultBlockedExtensions});
  final int maxBytes;
  final Set<String> blockedExtensions;

  /// Rỗng/âm → [AttachmentProblem.empty]; quá [maxBytes] → tooLarge; đuôi tệp (sau khi làm sạch tên, không phân biệt hoa thường) bị chặn → blockedType.
  AttachmentCheck validate({required String name, required int sizeBytes}) {
    if (sizeBytes <= 0) return const AttachmentRejected(AttachmentProblem.empty);
    if (sizeBytes > maxBytes) return const AttachmentRejected(AttachmentProblem.tooLarge);
    final safe = sanitizeFileName(name);
    final ext = _extOf(safe).toLowerCase();
    if (ext.isNotEmpty && blockedExtensions.contains(ext.substring(1))) return const AttachmentRejected(AttachmentProblem.blockedType);
    return AttachmentOk(safe);
  }
}

const defaultBlockedExtensions = <String>{'exe', 'bat', 'cmd', 'com', 'scr', 'msi', 'dll', 'sh', 'app', 'apk', 'ipa', 'dmg', 'jar', 'js', 'vbs', 'ps1', 'pif', 'lnk', 'reg', 'cpl', 'hta', 'wsf'};

sealed class AttachmentCheck {
  const AttachmentCheck();
}

class AttachmentOk extends AttachmentCheck {
  const AttachmentOk(this.safeName);

  /// Tên đã làm sạch, dùng khi lưu.
  final String safeName;
}

class AttachmentRejected extends AttachmentCheck {
  const AttachmentRejected(this.reason);
  final AttachmentProblem reason;
}

enum AttachmentProblem { empty, tooLarge, blockedType }

String attachmentMessage(AttachmentProblem p, {int maxBytes = 25 * 1024 * 1024}) => switch (p) {
      AttachmentProblem.empty => 'Tệp này trống nên không đính kèm được.',
      AttachmentProblem.tooLarge => 'Tệp lớn hơn ${maxBytes ~/ (1024 * 1024)} MB. Hãy chọn tệp nhỏ hơn.',
      AttachmentProblem.blockedType => 'Loại tệp này không được đính kèm vì lý do an toàn.',
    };

const _maxNameRunes = 120;
const _fallbackName = 'tệp';
final _forbidden = RegExp(r'[\u0000-\u001F\u007F:*?"<>|]');
final _reserved = RegExp(r'^(con|prn|aux|nul|com[1-9]|lpt[1-9])$', caseSensitive: false);

String _extOf(String name) {
  final i = name.lastIndexOf('.');
  return (i <= 0 || i == name.length - 1) ? '' : name.substring(i);
}

String _cutRunes(String s, int max) => s.runes.length <= max ? s : String.fromCharCodes(s.runes.take(max));

/// Tên tệp an toàn: chỉ lấy phần cuối của đường dẫn (chặn `../`), bỏ ký tự điều khiển và `:*?"<>|`, bỏ khoảng trắng/dấu chấm cuối,
/// tránh tên thiết bị của Windows (CON, NUL, COM1...), cắt còn tối đa 120 ký tự nhưng GIỮ phần mở rộng. Luôn không rỗng.
String sanitizeFileName(String name) {
  final segments = name.split(RegExp(r'[/\\]')).where((s) => s.trim().isNotEmpty).toList();
  var s = segments.isEmpty ? '' : segments.last;
  s = s.replaceAll(_forbidden, '').trim().replaceFirst(RegExp(r'^\.{2,}'), '');
  s = s.replaceFirst(RegExp(r'[.\s]+$'), '');
  if (s.isEmpty || s == '.') return _fallbackName;
  final stem = s.split('.').first;
  if (_reserved.hasMatch(stem)) s = '_$s';
  if (s.runes.length > _maxNameRunes) {
    final ext = _extOf(s);
    final keep = ext.runes.length < 20 ? ext : '';
    s = '${_cutRunes(s.substring(0, s.length - keep.length), _maxNameRunes - keep.runes.length)}$keep';
  }
  return s;
}

/// Tên không trùng với [existing] (không phân biệt hoa thường): thêm " (2)", " (3)"... trước phần mở rộng, vẫn trong giới hạn độ dài.
String uniqueFileName(String name, Iterable<String> existing) {
  final taken = {for (final e in existing) e.toLowerCase()};
  if (!taken.contains(name.toLowerCase())) return name;
  final ext = _extOf(name);
  final stem = name.substring(0, name.length - ext.length);
  for (var n = 2;; n++) {
    final suffix = ' ($n)$ext';
    final candidate = '${_cutRunes(stem, _maxNameRunes - suffix.runes.length)}$suffix';
    if (!taken.contains(candidate.toLowerCase())) return candidate;
  }
}
