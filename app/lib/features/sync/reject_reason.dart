import '../../l10n/app_localizations.dart';

/// Lý do máy chủ (hoặc cổng đẩy) từ chối là MÃ kỹ thuật (`permission_denied`, `note_too_large`, `bad_payload:…`). Chuỗi có dấu cách
/// hay chữ ngoài a-z là câu viết sẵn cho người, giữ nguyên.
bool isRejectCode(String reason) => RegExp(r'^[a-zA-Z_]+(:[\w.${}-]*)?$').hasMatch(reason);

/// Câu cho người dùng kèm việc nên làm; mã lạ dùng câu chung (mã gốc chỉ hiện ở dòng chi tiết kỹ thuật).
String rejectReasonText(AppLocalizations l, String reason) {
  if (reason.isEmpty) return l.syncRejDefaultReason;
  if (!isRejectCode(reason)) return reason;
  final kind = reason.split(':').first;
  return switch (kind) {
    'permission_denied' => l.syncRejReasonPermission,
    'note_locked' => l.syncRejReasonLocked,
    'invalid_data' => l.syncRejReasonInvalidData,
    'unexpected_error' => l.syncRejReasonUnexpected,
    'bad_payload' || 'unsupported_entity' => l.syncRejReasonApp,
    _ when kind.endsWith('_not_found') => l.syncRejReasonGone,
    _ when kind.endsWith('_purged') => l.syncRejReasonPurged,
    _ when kind.endsWith('_too_large') => l.syncRejReasonTooLarge,
    _ => l.syncRejReasonUnknown,
  };
}
