import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../data/providers/reminder_failure_provider.dart';
import '../../data/providers/reminder_tap_providers.dart' show ReminderTapNotice, reminderTapNoticeProvider;
import '../../data/providers/workspace_guard_providers.dart';
import '../../l10n/app_localizations.dart';
import 'sheet_message.dart';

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
      _say(context, text, keep: unsent > 0, replace: false);
      if (unsent > 0) ref.read(lostUnsentProvider.notifier).clear();
      ref.read(workspaceNoticeProvider.notifier).clear();
    });
    ref.listen(lostUnsentElsewhereProvider, (_, unsent) {
      if (unsent == 0) return;
      _say(context, AppLocalizations.of(context).wsLostUnsentElsewhere(unsent), keep: true, replace: false);
      ref.read(lostUnsentElsewhereProvider.notifier).set(0);
    });
    ref.listen(prefsFailureProvider, (_, _) => _say(context, AppLocalizations.of(context).prefsSaveFailed));
    ref.listen(reminderFailureProvider, (_, failed) {
      if (failed) _say(context, AppLocalizations.of(context).reminderScheduleFailed);
    });
    ref.listen(reminderTapNoticeProvider, (_, notice) {
      if (notice == null) return;
      final l = AppLocalizations.of(context);
      _say(context, notice == ReminderTapNotice.gone ? l.reminderWorkspaceGone : l.reminderWorkspaceUnreachable, replace: false);
      ref.read(reminderTapNoticeProvider.notifier).clear();
    });
    return child;
  }

  /// Đang mở bảng hay hộp thoại thì báo ở lớp trên cùng (Q324), không thì `SnackBar`. [replace]: nhiều lần hỏng liền nhau chỉ hiện một câu.
  /// [keep]: câu nói dữ liệu đã mất, đứng tới khi người dùng tắt.
  void _say(BuildContext context, String text, {bool keep = false, bool replace = true}) {
    final modal = _openModal(context);
    if (modal != null) return showSheetMessage(modal, text, keep: keep);
    final messenger = ScaffoldMessenger.of(context);
    if (keep) return _keepSnack(messenger, text);
    if (replace) messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  /// Màn khác tắt SnackBar đang hiện để báo việc của nó thì câu này xếp hàng hiện lại; chỉ người dùng đóng hoặc vuốt mới hết.
  void _keepSnack(ScaffoldMessengerState messenger, String text) {
    messenger.showSnackBar(SnackBar(content: Text(text), persist: true, showCloseIcon: true)).closed.then((reason) {
      if (reason != SnackBarClosedReason.dismiss && reason != SnackBarClosedReason.swipe && messenger.mounted) _keepSnack(messenger, text);
    });
  }

  /// Ngữ cảnh trong bảng/hộp thoại đang mở (ở navigator bất kỳ bên dưới host, bỏ qua nhánh đang ẩn); null nếu không có.
  BuildContext? _openModal(BuildContext host) {
    BuildContext? found;
    void visit(Element e) {
      if (found != null) return;
      final w = e.widget;
      if (w is Offstage && w.offstage) return;
      if (e is StatefulElement && e.state is NavigatorState) {
        Route<dynamic>? top;
        (e.state as NavigatorState).popUntil((r) {
          top = r;
          return true; // chỉ để đọc route trên cùng, không đóng gì
        });
        if (top case final PopupRoute<dynamic> p) found = p.subtreeContext;
      }
      e.visitChildren(visit);
    }

    host.visitChildElements(visit);
    return found;
  }
}
