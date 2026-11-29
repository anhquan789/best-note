import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';

/// Trang GIỮ CHỖ cho SCR-EDIT-NOTE (trình soạn thảo, mốc M2-C). Chỉ cho thấy tham số "Ghi chú mới" truyền sang.
class EditorPlaceholderPage extends StatelessWidget {
  const EditorPlaceholderPage({super.key, required this.start, this.folderId = '', this.templateId = ''});

  /// `blank`, `checklist`, `template`.
  final String start;
  final String folderId, templateId;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final what = switch (start) {
      'checklist' => 'Checklist',
      'template' => 'Từ mẫu${templateId.isEmpty ? '' : ' “$templateId”'}',
      _ => 'Ghi chú trống',
    };
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
            child: Row(children: [
              Semantics(
                button: true,
                label: 'Đóng',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('x', color: t.ink))),
                ),
              ),
              Expanded(child: Text('Ghi chú mới', style: ts(t.ink, 17, w: FontWeight.w700))),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: StateBlock(
                art: const ToneArt(icon: 'edit', tone: NoteTone.info),
                title: 'Trình soạn thảo sẽ có ở bước sau',
                text: 'Bắt đầu từ: $what${folderId.isEmpty ? '' : ' · thư mục $folderId'}.',
                actions: [PillButton(label: 'Về danh sách', kind: BtnKind.tonal, expand: false, onTap: () => context.go('/notes'))],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
