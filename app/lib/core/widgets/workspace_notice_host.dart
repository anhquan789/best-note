import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../data/providers/reminder_failure_provider.dart';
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
      final unsent = ref.read(lostUnsentProvider);
      final text = unsent == 0 ? (name.isEmpty ? l.wsLostNoticeUnknown : l.wsLostNotice(name)) : (name.isEmpty ? l.wsLostNoticeUnknownUnsent(unsent) : l.wsLostNoticeUnsent(name, unsent));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
      if (unsent > 0) ref.read(lostUnsentProvider.notifier).clear();
      ref.read(workspaceNoticeProvider.notifier).clear();
    });
    ref.listen(lostUnsentElsewhereProvider, (_, unsent) {
      if (unsent == 0) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).wsLostUnsentElsewhere(unsent))));
      ref.read(lostUnsentElsewhereProvider.notifier).set(0);
    });
    ref.listen(prefsFailureProvider, (_, _) => _say(context, AppLocalizations.of(context).prefsSaveFailed));
    ref.listen(reminderFailureProvider, (_, failed) {
      if (failed) _say(context, AppLocalizations.of(context).reminderScheduleFailed);
    });
    ref.listen(reminderTapNoticeProvider, (_, notice) {
      if (notice == null) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(notice == ReminderTapNotice.gone ? l.reminderWorkspaceGone : l.reminderWorkspaceUnreachable)));
      ref.read(reminderTapNoticeProvider.notifier).clear();
    });
    return child;
  }

  /// Nhiều lần hỏng liền nhau chỉ hiện một câu.
  void _say(BuildContext context, String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
