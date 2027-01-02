import 'package:flutter/semantics.dart';
import '../../../core/widgets/note_time_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/state/haptics.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_widgets.dart' show ts;
import '../../../core/widgets/card_segment.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/note.dart';
import '../../../data/settings/gesture_prefs.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/note_text_l10n.dart';

const _lh = 1.45;

/// Bản dựng lười của [NoteList] cho danh sách dài: chỉ dựng các dòng gần màn hình (5.000 ghi chú vẫn mở nhanh).
/// Giao diện giống hệt [NoteList]: thẻ bo 16, viền trong 1px, ngăn dòng 1px; mỗi dòng tự vẽ phần nền và viền của mình
/// (dòng đầu bo hai góc trên, dòng cuối bo hai góc dưới) nên ghép lại thành một thẻ liền.
class NoteListSliver extends StatelessWidget {
  const NoteListSliver({super.key, required this.notes, this.folderNames = const {}, this.onOpen, this.onActions, this.swipeLeft = SwipeAction.none, this.swipeRight = SwipeAction.none, this.onSwipe});
  final List<NoteItem> notes;

  /// Hành động thật của từng bên vuốt (đã lọc theo vai trò, xem `effectiveSwipe`); [SwipeAction.none] thì bên đó không vuốt được.
  final SwipeAction swipeLeft, swipeRight;
  final Future<void> Function(NoteItem, SwipeAction)? onSwipe;
  final ValueChanged<NoteItem>? onOpen;
  final ValueChanged<NoteItem>? onActions;
  final Map<String, String> folderNames;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SliverList.builder(
      itemCount: notes.length,
      itemBuilder: (context, i) {
        final n = notes[i];
        return CardSegment(
          first: i == 0,
          last: i == notes.length - 1,
          child: Column(children: [
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            SwipeActionRow(
              note: n,
              left: onSwipe == null ? SwipeAction.none : swipeLeft,
              right: onSwipe == null ? SwipeAction.none : swipeRight,
              onSwipe: onSwipe,
              child: (actions) => NoteRow(note: n, folderName: folderNames[n.folderId] ?? '', onTap: onOpen == null ? null : () => onOpen!(n), onActions: onActions == null ? null : () => onActions!(n), semanticsActions: actions),
            ),
          ]),
        );
      },
    );
  }
}


class NoteRow extends StatelessWidget {
  const NoteRow({super.key, required this.note, this.folderName = '', this.onTap, this.onActions, this.semanticsActions});
  final NoteItem note;
  final String folderName;
  final VoidCallback? onTap, onActions;

  /// Hành động cho trình đọc màn hình thay cho cử chỉ vuốt.
  final Map<CustomSemanticsAction, VoidCallback>? semanticsActions;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      customSemanticsActions: semanticsActions,
      label: note.locked ? context.l10n.noteActLockedLabel(note.title) : note.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onActions,
        child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
        color: t.surface,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: AppTokens.d4,
                constraints: const BoxConstraints(minHeight: 44),
                decoration: BoxDecoration(color: t.eventColors[note.colorIndex], borderRadius: BorderRadius.circular(AppTokens.rGrab)),
              ),
              const SizedBox(width: AppTokens.s3),
              if (note.icon.isNotEmpty) ...[
                Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    key: Key('note-icon-${note.id}'),
                    width: AppTokens.s10,
                    height: AppTokens.s10,
                    decoration: BoxDecoration(color: t.eventColors[note.colorIndex % t.eventColors.length], borderRadius: BorderRadius.circular(AppTokens.rMd)),
                    child: Center(child: AppIcon(note.icon, color: t.onColor)),
                  ),
                ),
                const SizedBox(width: AppTokens.s3),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(note.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: t.ink, fontSize: AppTokens.tBody, fontWeight: FontWeight.w600, height: _lh)),
                        ),
                        if (note.pinned) ...[const SizedBox(width: AppTokens.s1h), AppIcon.sm('pin', color: t.ink)],
                        const SizedBox(width: AppTokens.s1h),
                        NoteTimeLabel(note: note, builder: (context, label) => Text(label, style: TextStyle(color: t.ink3, fontSize: AppTokens.tXs, height: _lh))),
                        if (onActions != null) _MoreButton(label: context.l10n.noteActSemanticsMore(note.title), onTap: onActions!),
                      ],
                    ),
                    if (note.locked && note.preview.isEmpty)
                      Row(key: Key('note-locked-${note.id}'), children: [
                        AppIcon.sm('lock', color: t.ink3),
                        const SizedBox(width: AppTokens.s1),
                        Text(context.l10n.noteActLockedPreview, style: TextStyle(color: t.ink3, fontSize: AppTokens.tSm, height: _lh)),
                      ])
                    else
                      Text(note.preview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: t.ink3, fontSize: AppTokens.tSm, height: _lh)),
                    const SizedBox(height: AppTokens.s2),
                    _Meta(note: note, folderName: folderName),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.note, required this.folderName});
  final NoteItem note;
  final String folderName;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = TextStyle(color: t.ink3, fontSize: AppTokens.tXs, height: _lh);
    final palette = t.eventColors;
    return Row(
      children: [
        // Chưa biết người viết là ai (không gian chung, chưa hỏi được máy chủ): giữ chiều cao dòng, không đoán tên.
        if (note.by.isUnknown) const SizedBox(height: AppTokens.d22) else ...[
          Container(
            width: AppTokens.d22,
            height: AppTokens.d22,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: palette[note.by.colorIndex % palette.length], shape: BoxShape.circle),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(context.l10n.noteAuthorInitial(note.by), style: TextStyle(color: t.onColor, fontSize: AppTokens.tNano, fontWeight: FontWeight.w800, height: _lh))),
          ),
          const SizedBox(width: AppTokens.s1h),
          Text(context.l10n.noteAuthorName(note.by), style: style),
        ],
        if (folderName.isNotEmpty) ...[if (!note.by.isUnknown) const SizedBox(width: AppTokens.s1h), Flexible(child: Text(note.by.isUnknown ? folderName : '· $folderName', maxLines: 1, overflow: TextOverflow.ellipsis, style: style))],
        if (note.collab > 0) ...[
          const SizedBox(width: AppTokens.s1h),
          Container(width: AppTokens.s2, height: AppTokens.s2, decoration: BoxDecoration(color: t.success, shape: BoxShape.circle)),
          const SizedBox(width: AppTokens.s1h),
          Text('${note.collab}', style: TextStyle(color: t.success, fontSize: AppTokens.tXs, height: _lh)),
        ],
      ],
    );
  }
}

/// Nút ⋯ (vùng chạm ≥ 44) mở bảng thao tác; cùng việc với giữ lâu dòng.
class _MoreButton extends StatelessWidget {
  const _MoreButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(width: AppTokens.touch - AppTokens.s1, height: AppTokens.touch - AppTokens.s1, child: Center(child: AppIcon.sm('more_v', color: t.ink3))),
      ),
    );
  }
}


String _swipeName(AppLocalizations l, SwipeAction a) => switch (a) {
  SwipeAction.trash => l.settingsPrefsSwipeTrash,
  SwipeAction.pin => l.settingsPrefsSwipePin,
  SwipeAction.move => l.settingsPrefsSwipeMove,
  SwipeAction.none => l.settingsPrefsSwipeNone,
};

/// Vuốt một dòng theo cài đặt cử chỉ: phải = [right], trái = [left]. Dòng không bị gỡ khỏi cây khi vuốt:
/// hành động tự cập nhật danh sách (xóa có Hoàn tác, ghim đổi vị trí, chuyển thư mục hỏi thư mục trước).
class SwipeActionRow extends ConsumerWidget {
  const SwipeActionRow({super.key, required this.note, required this.left, required this.right, required this.onSwipe, required this.child});
  final NoteItem note;
  final SwipeAction left, right;
  final Future<void> Function(NoteItem, SwipeAction)? onSwipe;
  final Widget Function(Map<CustomSemanticsAction, VoidCallback>? actions) child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = left != SwipeAction.none, r = right != SwipeAction.none;
    if (onSwipe == null || (!l && !r)) return child(null);
    final l10n = context.l10n;
    final actions = {
      if (l) CustomSemanticsAction(label: _swipeName(l10n, left)): () => onSwipe!(note, left),
      if (r && right != left) CustomSemanticsAction(label: _swipeName(l10n, right)): () => onSwipe!(note, right),
    };
    return Dismissible(
      key: ValueKey('swipe-${note.id}'),
      direction: l && r ? DismissDirection.horizontal : (l ? DismissDirection.endToStart : DismissDirection.startToEnd),
      background: _SwipeBackground(action: right, alignStart: true),
      secondaryBackground: _SwipeBackground(action: left, alignStart: false),
      onUpdate: (d) {
        if (d.reached && !d.previousReached) ref.read(hapticsProvider).select(); // vừa chạm ngưỡng
      },
      confirmDismiss: (d) async {
        await onSwipe!(note, d == DismissDirection.endToStart ? left : right);
        return false;
      },
      child: child(actions),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.action, required this.alignStart});
  final SwipeAction action;
  final bool alignStart;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, icon) = switch (action) {
      SwipeAction.trash => (t.danger, 'trash'),
      SwipeAction.pin => (t.accent, 'pin'),
      SwipeAction.move => (t.info, 'folder'),
      SwipeAction.none => (t.surface, 'check'),
    };
    return ExcludeSemantics(
      child: Container(
        key: Key('swipe-bg-${action.name}'),
        color: bg,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
        alignment: alignStart ? Alignment.centerLeft : Alignment.centerRight,
        child: action == SwipeAction.none ? null : Row(mainAxisSize: MainAxisSize.min, children: [
          AppIcon(icon, color: t.onColor),
          const SizedBox(width: AppTokens.s2),
          Text(_swipeName(context.l10n, action), style: ts(t.onColor, AppTokens.tSm, w: FontWeight.w700)),
        ]),
      ),
    );
  }
}
