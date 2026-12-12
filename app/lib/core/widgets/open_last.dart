import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/last_note_providers.dart';
import '../../data/models/note.dart' show NotesSnapshot;
import '../../data/providers/notes_providers.dart' show notesProvider;
import '../../data/providers/scoped_settings_providers.dart';

class _Handled {
  bool done = false;
}

final _openLastHandledProvider = Provider<_Handled>((ref) => _Handled());

/// "Mở lại ghi chú đang sửa dở" (SCR-SET-NOTES): đặt quanh khung điều hướng chính, nên chỉ có sau khi đã đăng nhập và chọn không gian.
/// Đúng MỘT lần mỗi lần mở app: nếu đang bật và ghi chú sửa gần nhất còn trong danh sách (chưa xóa, chưa vào thùng rác) thì mở thẳng ghi chú đó;
/// ngược lại ở yên danh sách. Bật cài đặt sau khi đã vào app thì không nhảy.
class OpenLastHost extends ConsumerStatefulWidget {
  const OpenLastHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<OpenLastHost> createState() => _OpenLastHostState();
}

class _OpenLastHostState extends ConsumerState<OpenLastHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    final flag = ref.read(_openLastHandledProvider);
    if (!mounted || flag.done) return;
    flag.done = true;
    final id = ref.read(lastEditedNoteProvider);
    if (!ref.read(notesPrefsProvider).openLast || id == null) return;
    final router = GoRouter.of(context);
    // Dùng chung lần tải của chính danh sách Ghi chú (`notesProvider`): không đọc kho lần hai nên không làm chậm khởi động.
    final done = Completer<NotesSnapshot?>();
    final sub = ref.listenManual(notesProvider, (_, next) {
      if (done.isCompleted) return;
      if (next.hasValue) {
        done.complete(next.value);
      } else if (next.hasError) {
        done.complete(null); // Không đọc được danh sách thì ở yên: người dùng vẫn thấy màn lỗi/thử lại của danh sách.
      }
    }, fireImmediately: true);
    final snap = await done.future;
    sub.close();
    if (snap != null && mounted && snap.notes.any((n) => n.id == id)) router.push('/notes/edit/$id');
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
