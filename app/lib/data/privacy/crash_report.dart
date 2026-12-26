/// Báo lỗi đã lọc: chỉ gồm trường kỹ thuật cho phép.
class CrashReport {
  const CrashReport({required this.id, required this.appVersion, required this.os, required this.device, required this.errorType, required this.frames, required this.atUtc, required this.anonId});
  final String id, appVersion, os, device, errorType, anonId;
  final List<String> frames;
  final DateTime atUtc;
}

/// Dựng báo lỗi từ lỗi thô: CHỈ giữ phiên bản app, hệ điều hành, mẫu máy, loại lỗi, tên hàm + dòng mã, giờ, mã ẩn danh.
/// Thông điệp lỗi KHÔNG bao giờ được giữ (có thể chứa tiêu đề/nội dung ghi chú, email, token).
CrashReport buildCrashReport({
  required String id,
  required Object error,
  required String stack,
  required String appVersion,
  required String os,
  required String device,
  required DateTime now,
  required String anonId,
  Set<String> privateStrings = const {},
}) {
  String hide(String v) {
    var o = v;
    for (final p in privateStrings) {
      if (p.isEmpty) continue;
      o = o.replaceAll(RegExp(RegExp.escape(p), caseSensitive: false), '[ẩn]');
    }
    return o;
  }

  String clean(String v) {
    final c = v.replaceAll(RegExp(r'[^A-Za-z0-9 ._+()-]'), '');
    return hide(c.length > 40 ? c.substring(0, 40) : c);
  }

  final type = error.runtimeType.toString();
  final ident = RegExp(r'^[A-Za-z_$][A-Za-z0-9_$<>]*$');
  final fn = RegExp(r'^[A-Za-z_$<][A-Za-z0-9_.$<>]*$');
  final frame = RegExp(r'^#\d+\s+(\S+)\s+\([a-z]+:[^)]*?([^/:)\s]+\.dart):(\d+)(?::\d+)?\)\s*$');
  final frames = <String>[];
  for (final line in stack.split('\n')) {
    final m = frame.firstMatch(line.trim());
    if (m == null) continue;
    final name = fn.hasMatch(m[1]!) ? m[1]! : '[ẩn]';
    frames.add(hide('$name ${m[2]!}:${m[3]!}'));
  }
  return CrashReport(
    id: id,
    appVersion: clean(appVersion),
    os: clean(os),
    device: clean(device),
    errorType: hide(ident.hasMatch(type) ? type : 'Error'),
    frames: frames,
    atUtc: now.toUtc(),
    anonId: clean(anonId),
  );
}

/// Toàn bộ chữ của báo lỗi (để hiển thị và để kiểm tra rò rỉ).
String reportText(CrashReport r) => [r.id, r.appVersion, r.os, r.device, r.errorType, r.anonId, r.atUtc.toIso8601String(), ...r.frames].join('\n');

/// Thêm vào hàng đợi trên máy, giữ tối đa [maxItems] báo lỗi mới nhất (không sửa [queue]).
List<CrashReport> enqueueReport(List<CrashReport> queue, CrashReport r, {int maxItems = 20}) {
  final all = [...queue, r];
  return all.length > maxItems ? all.sublist(all.length - maxItems) : all;
}

/// Báo lỗi được phép gửi lúc này: rỗng khi ngoại tuyến hoặc chưa được phép; còn lại là cả hàng đợi.
List<CrashReport> flushable(List<CrashReport> queue, {required bool canSend, required bool offline}) => canSend && !offline ? List.of(queue) : const [];
