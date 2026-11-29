import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/providers/folders_providers.dart';
import '../../data/providers/templates_providers.dart';

/// Trang GIỮ CHỖ cho SCR-EDIT-NOTE (trình soạn thảo, mốc M2/M3 trong docs/APP-FLOW-AND-STRUCTURE.md).
/// Tham số URL không đáng tin: `start` ngoài {blank, checklist, template} thành `blank`; `folder` và `tpl`
/// không tồn tại thì bị bỏ qua. Việc chặn người không có quyền sửa nằm ở `redirect` của route.
class EditorPlaceholderPage extends ConsumerWidget {
  const EditorPlaceholderPage({super.key, required this.start, this.folderId = '', this.templateId = ''});

  final String start;
  final String folderId, templateId;

  static const validStarts = {'blank', 'checklist', 'template'};

  /// `start` hợp lệ; ngược lại `blank`.
  static String sanitizeStart(String s) => validStarts.contains(s) ? s : 'blank';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final kind = sanitizeStart(start);
    final folders = ref.watch(foldersProvider).asData?.value ?? const [];
    final templates = ref.watch(templatesProvider).asData?.value ?? const [];
    final folder = folders.where((f) => f.id == folderId).firstOrNull;
    final template = kind == 'template' ? templates.where((x) => x.id == templateId).firstOrNull : null;
    final what = switch (kind) {
      'checklist' => 'Checklist',
      'template' => template == null ? 'Ghi chú trống' : 'Từ mẫu “${template.name}”',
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
                text: 'Bắt đầu từ: $what${folder == null ? '' : ' · thư mục ${folder.name}'}.',
                actions: [PillButton(label: 'Về danh sách', kind: BtnKind.tonal, expand: false, onTap: () => context.go('/notes'))],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
