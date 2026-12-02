import 'package:flutter/material.dart';

import '../../data/models/member.dart';

/// SCR-CAL-INVITEES — chọn người tham gia, chỉ trong [members]. Trả về mã theo thứ tự chọn (người tổ chức [meId] luôn đứng đầu); null khi hủy.
Future<List<String>?> showInviteesSheet(BuildContext context, {required List<Member> members, required List<String> selected, required String meId, required bool canEdit}) => throw UnimplementedError();
