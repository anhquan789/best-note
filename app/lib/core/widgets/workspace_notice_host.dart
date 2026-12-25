import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/reminder_tap_providers.dart' show ReminderTapNotice, reminderTapNoticeProvider;
import '../../data/providers/workspace_guard_providers.dart';
import '../../l10n/app_localizations.dart';

/// Hiện một lần thông báo "bạn không còn ở không gian vừa mở" (xem [workspaceNoticeProvider]) bằng SnackBar, rồi xóa nó.
class WorkspaceNoticeHost extends ConsumerWidget {
  const WorkspaceNoticeHost({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(workspaceNoticeProvider, (_, name) {
      if (name == null) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(name.isEmpty ? l.wsLostNoticeUnknown : l.wsLostNotice(name))));
      ref.read(workspaceNoticeProvider.notifier).clear();
    });
    ref.listen(reminderTapNoticeProvider, (_, notice) {
      if (notice == null) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(notice == ReminderTapNotice.gone ? l.reminderWorkspaceGone : l.reminderWorkspaceUnreachable)));
      ref.read(reminderTapNoticeProvider.notifier).clear();
    });
    return child;
  }
}
