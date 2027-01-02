import '../models/member.dart';

/// Tên để ghi "ai đã xóa" (Q266). [deletedBy] là mã người dùng ('local' là phiên cục bộ trên chính máy này).
/// Mình thì [you]; thành viên khác thì tên; không tra được thì null để giao diện dùng câu chung, KHÔNG BAO GIỜ trả mã.
String? deleterName(String deletedBy, {required String meId, required List<Member> members, required String you}) {
  if (deletedBy == meId || deletedBy == 'local') return you;
  final name = members.where((m) => m.id == deletedBy).firstOrNull?.name;
  return name == null || name.trim().isEmpty ? null : name;
}
