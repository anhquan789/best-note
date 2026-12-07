import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/folder.dart';
import '../../data/models/note_template.dart';
import '../../data/providers/folders_providers.dart';
import '../../data/providers/templates_providers.dart';

/// SCR-NOTE-NEW — chọn nơi lưu và cách bắt đầu: ghi chú trống, checklist, ghi chú nhanh hoặc từ mẫu.
/// Trạng thái: default, không có quyền (chỉ xem), ngoại tuyến (lưu trên máy), mẫu đang tải / lỗi / rỗng.
/// TODO: nối trình soạn thảo thật (hiện mở trang giữ chỗ `/notes/editor`) và màn Ghi chú nhanh.
class NewNotePage extends ConsumerStatefulWidget {
  const NewNotePage({super.key});

  @override
  ConsumerState<NewNotePage> createState() => _NewNotePageState();
}

class _NewNotePageState extends ConsumerState<NewNotePage> {
  String _folder = '';

  void _close() => context.canPop() ? context.pop() : context.go('/notes');

  void _start({required String kind, String? template}) {
    final q = {'start': kind, if (_folder.isNotEmpty) 'folder': _folder, 'tpl': ?template};
    context.pushReplacement(Uri(path: '/notes/editor', queryParameters: q).toString());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final folders = ref.watch(foldersProvider).asData?.value ?? const <Folder>[];
    final templates = ref.watch(templatesProvider);
    final palette = t.eventColors;

    Widget header() => Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s4, AppTokens.s1),
          child: Row(children: [
            Semantics(
              button: true,
              label: 'Đóng',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('x', color: t.ink))),
              ),
            ),
            Expanded(child: Text('Ghi chú mới', style: ts(t.ink, 17, w: FontWeight.w700))),
          ]),
        );

    Widget body;
    if (!canEdit) {
      body = StateBlock(
        art: const ToneArt(icon: 'lock', tone: NoteTone.neutral),
        title: 'Bạn chỉ có quyền xem',
        text: 'Vai trò hiện tại của bạn ở Studio Hoa Mai chưa cho tạo ghi chú. Nhờ Quản trị viên nâng quyền, hoặc chuyển sang không gian làm việc khác.',
        actions: [
          PillButton(label: 'Chuyển không gian làm việc', kind: BtnKind.tonal, leading: 'users', expand: false, onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Màn chuyển không gian sẽ có ở bước sau')))),
          PillButton(label: 'Về danh sách', kind: BtnKind.text, expand: false, onTap: _close),
        ],
      );
    } else {
      body = Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _Label('Lưu vào'),
          Wrap(spacing: 8, runSpacing: 0, children: [
            _Pick(label: 'Không thư mục', icon: 'notes', selected: _folder.isEmpty, onTap: () => setState(() => _folder = '')),
            for (final f in folders) _Pick(label: f.name, icon: 'folder', iconColor: palette[f.colorIndex % palette.length], selected: _folder == f.id, onTap: () => setState(() => _folder = f.id)),
          ]),
          const _Label('Bắt đầu từ'),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _StartCard(title: 'Ghi chú trống', sub: 'Con trỏ nằm sẵn ở tiêu đề', icon: 'note', onTap: () => _start(kind: 'blank'))),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: _StartCard(title: 'Checklist', sub: 'Tích khi xong từng mục', icon: 'checklist', onTap: () => _start(kind: 'checklist'))),
          ]),
          const SizedBox(height: AppTokens.s3),
          _WideCard(
            title: 'Ghi chú nhanh',
            sub: 'Gõ ngay, một chạm để lưu',
            icon: 'sparkle',
            onTap: () => context.push('/notes/quick'),
          ),
          const SizedBox(height: AppTokens.s5),
          Row(children: [
            const Expanded(child: _Label('Từ mẫu', top: 0)),
            Container(padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf), decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.rPill)), child: Text('Mẫu', style: ts(t.info, 12, w: FontWeight.w700))),
          ]),
          const SizedBox(height: AppTokens.s2),
          templates.when(
            skipLoadingOnRefresh: false,
            loading: () => Semantics(label: 'Đang tải mẫu', child: Wrap(spacing: 8, runSpacing: 8, children: [for (var i = 0; i < 4; i++) Container(width: 110, height: AppTokens.touch, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.rPill)))])),
            error: (e, _) => Row(children: [
              Expanded(child: Text('Chưa tải được mẫu.', style: ts(t.ink3, 14))),
              PillButton(label: 'Thử lại', kind: BtnKind.text, expand: false, small: true, height: AppTokens.touch, onTap: () => ref.invalidate(templatesProvider)),
            ]),
            data: (list) => Wrap(spacing: 8, runSpacing: 8, children: [
              for (final tp in list.where((x) => !x.custom).take(4)) _TplChip(template: tp, color: palette[tp.colorIndex % palette.length], onTap: () => _start(kind: 'template', template: tp.id)),
              _TplChip(label: 'Xem tất cả mẫu', icon: 'template', onTap: () => context.push('/notes/templates')),
            ]),
          ),
          const SizedBox(height: AppTokens.s5),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppIcon.sm('info', color: t.ink3),
            const SizedBox(width: AppTokens.s2),
            Expanded(child: Text('Thoát khi chưa gõ gì thì ghi chú trống không được lưu.', style: ts(t.ink3, 12, h: 1.5))),
          ]),
        ]),
      );
    }

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          header(),
          if (offline)
            Container(
              margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, 0),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppIcon.sm('cloud_off', color: t.warn),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: Text('Ngoại tuyến — ghi chú lưu trên máy, đồng bộ khi có mạng', style: ts(t.warn, 14, w: FontWeight.w600, h: 1.4))),
              ]),
            ),
          Expanded(child: SingleChildScrollView(child: body)),
        ]),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.top = 16});
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(padding: EdgeInsets.only(top: top, bottom: AppTokens.s2), child: Text(text.toUpperCase(), style: ts(context.tokens.ink3, 12, w: FontWeight.w700, ls: .7)));
}

class _Pick extends StatelessWidget {
  const _Pick({required this.label, required this.icon, required this.selected, required this.onTap, this.iconColor});
  final String label, icon;
  final Color? iconColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s2),
              decoration: BoxDecoration(color: selected ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: selected ? Border.all(color: t.primary, width: 1.5) : null),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppIcon.sm(icon, color: selected ? t.primary : (iconColor ?? t.ink2)),
                const SizedBox(width: AppTokens.s1h),
                Flexible(child: Text(label, style: ts(selected ? t.primary : t.ink, 14, w: FontWeight.w600))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard({required this.title, required this.sub, required this.icon, required this.onTap});
  final String title, sub, icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 140),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line), boxShadow: t.elev1),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 40, height: 40, alignment: Alignment.center, decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: AppIcon(icon, color: t.primary)),
            const SizedBox(height: AppTokens.s3),
            Text(title, style: ts(t.ink, 16, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.sHalf),
            Text(sub, style: ts(t.ink3, 12, h: 1.4)),
          ]),
        ),
      ),
    );
  }
}

class _WideCard extends StatelessWidget {
  const _WideCard({required this.title, required this.sub, required this.icon, required this.onTap});
  final String title, sub, icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line), boxShadow: t.elev1),
          child: Row(children: [
            Container(width: 40, height: 40, alignment: Alignment.center, decoration: BoxDecoration(color: t.accentSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)), child: AppIcon(icon, color: t.warn)),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ts(t.ink, 16, w: FontWeight.w700)), Text(sub, style: ts(t.ink3, 12))])),
            AppIcon('chevron_r', color: t.ink3),
          ]),
        ),
      ),
    );
  }
}

class _TplChip extends StatelessWidget {
  const _TplChip({this.template, this.color, this.label, this.icon, required this.onTap});
  final NoteTemplate? template;
  final Color? color;
  final String? label, icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = template?.name ?? label ?? '';
    return Semantics(
      button: true,
      label: text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          child: Center(
            widthFactor: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s2),
              decoration: BoxDecoration(color: template == null ? t.primarySoft : t.surface, borderRadius: BorderRadius.circular(AppTokens.rPill), border: Border.all(color: template == null ? t.primary : t.line)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (template != null)
                  Container(width: 24, height: 24, alignment: Alignment.center, decoration: BoxDecoration(color: color, shape: BoxShape.circle), child: AppIcon.sm(template!.icon, color: t.onColor))
                else
                  AppIcon.sm(icon ?? 'template', color: t.primary),
                const SizedBox(width: AppTokens.s2),
                Flexible(child: Text(text, style: ts(template == null ? t.primary : t.ink, 14, w: FontWeight.w600))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
