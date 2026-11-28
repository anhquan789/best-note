import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import 'notes_data.dart';
import 'widgets/note_row.dart';
import 'widgets/notes_header.dart';

/// SCR-NOTE-LIST (prototype: screens/03-notes/note-list.html), trạng thái default, vai trò owner.
class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  /// Giá trị: `all`, `pin`, `f:tên-thư-mục` hoặc `t:thẻ`.
  String _filter = 'all';

  bool _match(NoteItem n) {
    if (_filter == 'all') return true;
    if (_filter == 'pin') return n.pinned;
    if (_filter.startsWith('f:')) return n.folder == _filter.substring(2);
    if (_filter.startsWith('t:')) return n.tags.contains(_filter.substring(2));
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final items = mockNotes.where(_match).toList();
    final pins = items.where((n) => n.pinned).toList();
    final rest = items.where((n) => !n.pinned).toList();
    final onlyPin = _filter == 'pin';

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                const NotesAppBar(workspaceName: 'Studio Hoa Mai', workspaceInitial: 'H', workspaceColor: Color(0xFF0F766E)),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      const LargeTitle('Ghi chú'),
                      SyncRow(noteCount: mockNotes.length),
                      FilterChips(selected: _filter, onSelected: (f) => setState(() => _filter = f)),
                      if (!onlyPin && pins.isNotEmpty) ...[const SectionHeader('Đã ghim'), NoteList(notes: pins)],
                      if (onlyPin && pins.isNotEmpty) ...[const SectionHeader('Đã ghim'), NoteList(notes: pins)],
                      if (!onlyPin && rest.isNotEmpty) ...[const SectionHeader('Ghi chú'), NoteList(notes: rest)],
                      const SizedBox(height: 96),
                    ],
                  ),
                ),
              ],
            ),
            Positioned(
              right: AppTokens.s4,
              bottom: AppTokens.s4,
              child: _Fab(onTap: () {}),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fab extends StatelessWidget {
  const _Fab({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: 'Tạo ghi chú',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: t.primary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(color: Color(0x1F14181C), offset: Offset(0, 6), blurRadius: 20),
              BoxShadow(color: Color(0x0F14181C), offset: Offset(0, 2), blurRadius: 6),
            ],
          ),
          alignment: Alignment.center,
          child: AppIcon('plus', color: t.primaryInk),
        ),
      ),
    );
  }
}
