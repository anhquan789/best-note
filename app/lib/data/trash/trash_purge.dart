import 'dart:convert';

/// Chốt đồng hồ cho việc tự xóa hẳn (Q264). Xóa không hoàn tác nên chỉ chạy khi giờ máy đáng tin so với lần mở trước.
///
/// Lùi quá [_slack], nhảy tới quá [maxGap] hoặc chưa có lần trước → "giữ" [holdFor]: đồng hồ sai thường được hệ điều hành chỉnh lại
/// trong khoảng đó (khi ấy thành lùi giờ và giữ tiếp). Hết thời gian giữ mà giờ vẫn đi tới thì chạy, nên người mở app thưa vẫn được dọn.
const maxGap = Duration(days: 3);
const holdFor = Duration(hours: 24);
const _slack = Duration(hours: 1);

({bool run, DateTime? holdFrom}) purgeGate({required DateTime now, DateTime? last, DateTime? holdFrom}) {
  if (last != null && now.isBefore(last.subtract(_slack))) return (run: false, holdFrom: now);
  if (holdFrom != null) {
    return now.difference(holdFrom) >= holdFor ? (run: true, holdFrom: null) : (run: false, holdFrom: holdFrom);
  }
  if (last == null || now.difference(last) > maxGap) return (run: false, holdFrom: now);
  return (run: true, holdFrom: null);
}

/// Mỗi lần mở chỉ tính tối đa ngần này là "đã thật sự trôi qua", nên một lần giờ máy nhảy xa chỉ góp được một ngày (Q321).
const _creditPerRun = Duration(days: 1);

/// Ghi chú từng được thấy CÒN HẠN thì phải tích đủ chừng này (hoặc số hạn còn lại nếu ít hơn) mới được tự xóa hẳn.
const _freshHold = Duration(days: 7);

/// Sổ chống xóa vĩnh viễn chỉ dựa vào giờ máy (Q321). [ledger] là sổ lần trước (null = chưa có), [last] là lần mở trước.
/// Trả sổ mới và các ghi chú chưa được xóa dù giờ máy nói đã quá hạn. Ghi chú thấy lần đầu đã quá hạn thì không giữ.
({String ledger, Set<String> held}) purgeHold(String? ledger, {required DateTime now, DateTime? last, required Iterable<({String id, DateTime trashedAt, DateTime expiresAt})> trashed}) {
  var credit = 0;
  var seen = <String, Object?>{};
  try {
    final v = jsonDecode(ledger ?? '') as Map<String, Object?>;
    credit = v['credit']! as int;
    seen = v['notes']! as Map<String, Object?>;
  } catch (_) {} // chưa có hoặc hỏng: bắt đầu lại
  if (last != null) credit += now.difference(last).inMilliseconds.clamp(0, _creditPerRun.inMilliseconds);
  final next = <String, Object?>{};
  final held = <String>{};
  for (final n in trashed) {
    final at = n.trashedAt.millisecondsSinceEpoch;
    final old = seen[n.id];
    var need = old is List && old.length == 2 && old[0] == at ? old[1] as int : null;
    final left = n.expiresAt.difference(now);
    if (need == null && left > Duration.zero) need = credit + (left < _freshHold ? left : _freshHold).inMilliseconds;
    if (need == null) continue;
    next[n.id] = [at, need];
    if (credit < need) held.add(n.id);
  }
  return (ledger: jsonEncode({'credit': credit, 'notes': next}), held: held);
}

