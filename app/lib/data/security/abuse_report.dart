// Báo cáo nội dung lạm dụng (SCR-SET-REPORT). Logic thuần.
// Quy tắc riêng tư: gói gửi đi CHỈ có mã (nội dung, không gian), loại, lý do và ghi chú do chính người báo gõ.
// Không bao giờ có tiêu đề, nội dung ghi chú/bình luận hay tên thành viên.

enum ReportKind { note, comment, member }

enum ReportReason { spam, harass, inappropriate, privacy, other }

const reportNoteMax = 500;

class AbuseReport {
  const AbuseReport({
    required this.kind,
    required this.contentId,
    required this.workspaceId,
    required this.reason,
    this.note = '',
  });
  final ReportKind kind;
  final String contentId, workspaceId, note;
  final ReportReason? reason;

  String get cleanNote {
    final n = note.trim();
    return n.length > reportNoteMax ? n.substring(0, reportNoteMax) : n;
  }

  Map<String, Object> toPayload() => {
    'kind': kind.name,
    'contentId': contentId.trim(),
    'workspaceId': workspaceId,
    'reason': reason!.name,
    if (cleanNote.isNotEmpty) 'note': cleanNote,
  };
}

/// Đủ điều kiện gửi: có mã nội dung, đã chọn lý do; lý do "khác" thì bắt buộc có ghi chú.
bool canSubmitReport(AbuseReport r) {
  if (r.contentId.trim().isEmpty || r.reason == null) return false;
  if (r.reason == ReportReason.other && r.cleanNote.isEmpty) return false;
  return true;
}
