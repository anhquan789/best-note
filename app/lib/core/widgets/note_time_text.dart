import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/note.dart';
import '../../l10n/l10n.dart';
import '../../l10n/note_text_l10n.dart';
import '../state/app_state.dart';
import '../state/today.dart';

/// Nhãn thời gian của một ghi chú, tính lúc vẽ; chỉ phần này dựng lại khi sang ngày mới.
class NoteTimeLabel extends ConsumerWidget {
  const NoteTimeLabel({super.key, required this.note, required this.builder});

  final NoteItem note;
  final Widget Function(BuildContext context, String label) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = watchToday(ref);
    return builder(context, context.l10n.noteTimeText(note.timeAt(now.toUtc(), ref.watch(viewerTzProvider))));
  }
}
