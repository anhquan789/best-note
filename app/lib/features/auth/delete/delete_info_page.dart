import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/providers/account_deletion_providers.dart';
import '../../../data/providers/auth_providers.dart' show authRepositoryProvider;
import '../widgets/auth_widgets.dart';
import 'delete_widgets.dart';
import '../../../core/theme/app_motion.dart';

/// SCR-AUTH-DELETE-INFO — nói rõ 5 hậu quả; chạm từng mục để mở chi tiết.
class DeleteInfoPage extends ConsumerStatefulWidget {
  const DeleteInfoPage({super.key});

  @override
  ConsumerState<DeleteInfoPage> createState() => _DeleteInfoPageState();
}

class _DeleteInfoPageState extends ConsumerState<DeleteInfoPage> {
  bool _leaving = false;

  /// Không còn làm chủ không gian chung nào thì bỏ qua bước xử lý. Không đọc được thì KHÔNG coi là không có.
  Future<void> _continue() async {
    if (_leaving) return;
    _leaving = true;
    var needs = true;
    try {
      needs = (await ref.read(accountDeletionImpactProvider.future)).owned.isNotEmpty;
    } catch (_) {}
    _leaving = false;
    if (mounted) context.push(needs ? '/delete/owner' : '/delete/confirm');
  }

  /// Bản dùng thử không có máy chủ nên không có phần cá nhân nào bị xóa: không thêm mục này (đã có dòng riêng của Q355).
  bool get _cloud => ref.watch(accountDeleterProvider) != null;

  List<(String, String, String)> get _items => [
    if (_cloud) ('folder', context.l10n.authDelInfo0Title, context.l10n.authDelInfo0Text),
    ('user', context.l10n.authDelInfo1Title, context.l10n.authDelInfo1Text),
    ('users', context.l10n.authDelInfo2Title, context.l10n.authDelInfo2Text),
    ('note', context.l10n.authDelInfo3Title, context.l10n.authDelInfo3Text),
    ('link', context.l10n.authDelInfo4Title, context.l10n.authDelInfo4Text),
    ('logout', context.l10n.authDelInfo5Title, context.l10n.authDelInfo5Text),
  ];

  int? _open;
  final _seen = <int>{};

  /// Màu theo nội dung mục (không theo vị trí, vì bản dùng thử không có mục đầu).
  (Color, Color) _tone(AppTokens t, int i) => switch (_items[i].$1) {
        'folder' || 'user' || 'link' => (t.dangerSoft, t.danger),
        'users' || 'logout' => (t.warnSoft, t.warn),
        _ => (t.successSoft, t.success),
      };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    ref.watch(accountDeletionImpactProvider); // đọc sẵn để nút Tiếp tục không phải chờ
    final email = ref.watch(authRepositoryProvider).currentUser?.email ?? '';
    return DeleteScaffold(
      title: context.l10n.authDelInfoTitle,
      bottom: Row(children: [
        Expanded(child: PillButton(label: context.l10n.authDelInfoKeep, kind: BtnKind.tonal, onTap: () => context.canPop() ? context.pop() : context.go('/settings/profile'))),
        const SizedBox(width: AppTokens.s3),
        Expanded(child: PillButton(key: const Key('del-info-continue'), label: context.l10n.authDelInfoContinue, kind: BtnKind.danger, onTap: _continue)),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s5),
        children: [
          // Bản dùng thử (chưa nối Firebase) không xóa gì thật: nói rõ ngay từ đầu (Q355).
          if (ref.watch(accountDeleterProvider) == null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.s3),
              child: NoteBox(key: const Key('del-trial-banner'), tone: NoteTone.warn, icon: 'info', text: context.l10n.authDelTrialBefore),
            ),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: AppTokens.d54,
              height: AppTokens.d54,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.dangerSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
              child: AppIcon('alert', size: 26, color: t.danger),
            ),
            const SizedBox(width: AppTokens.d14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.l10n.authDelInfoHeading, style: ts(t.ink, AppTokens.tSubhead, w: FontWeight.w800, h: 1.2, ls: -0.4)),
                const SizedBox(height: AppTokens.s1h),
                Text(context.l10n.authDelInfoLead, style: ts(t.ink2, AppTokens.tSm)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.d18),
          Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTokens.rPill),
                child: LinearProgressIndicator(value: _seen.length / _items.length, minHeight: 8, backgroundColor: t.surface3, color: t.primary),
              ),
            ),
            const SizedBox(width: AppTokens.s3),
            Text('${_seen.length}/${_items.length}', style: ts(t.ink3, AppTokens.tXs)),
          ]),
          const SizedBox(height: AppTokens.d14),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(AppTokens.rLg),
              border: Border.all(color: t.line),
            ),
            child: Column(children: [
              for (var i = 0; i < _items.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                _row(t, i),
              ],
            ]),
          ),
          const SizedBox(height: AppTokens.d18),
          Container(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s2),
            decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                AppIcon.sm('download', color: t.info),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Text(context.l10n.authDelInfoExportAsk, style: ts(t.info, AppTokens.tSm))),
              ]),
              Padding(
                padding: const EdgeInsets.only(left: AppTokens.d30, top: AppTokens.s1),
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    key: const Key('del-info-export'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.push('/settings/export'),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                      alignment: Alignment.centerLeft,
                      child: Text(context.l10n.authDelInfoExport,
                          style: ts(t.primary, AppTokens.tSm, w: FontWeight.w700).copyWith(decoration: TextDecoration.underline, decorationColor: t.primary)),
                    ),
                  ),
                ),
              ),
            ]),
          ),
          if (email.isNotEmpty) ...[
            const SizedBox(height: AppTokens.d14),
            Text(context.l10n.authDelInfoAccount(email), key: const Key('del-info-account'), style: ts(t.ink3, AppTokens.tXs)),
          ],
        ],
      ),
    );
  }

  Widget _row(AppTokens t, int i) {
    final (icon, title, desc) = _items[i];
    final (bg, fg) = _tone(t, i);
    final open = _open == i;
    return Semantics(
      button: true,
      expanded: open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          _open = open ? null : i;
          if (!open) _seen.add(i);
        }),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              IconTile(icon: icon, bg: bg, fg: fg, ring: _seen.contains(i) ? t.success : null),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(title, style: ts(t.ink, AppTokens.tLead, w: FontWeight.w700))),
              const SizedBox(width: AppTokens.s2),
              AnimatedRotation(turns: open ? .5 : 0, duration: context.motion.base, curve: AppMotion.standard, child: AppIcon.sm('chevron_d', color: t.ink2)),
            ]),
            AnimatedSize(
              duration: context.motion.base,
              curve: AppMotion.standard,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(padding: const EdgeInsets.only(left: AppTokens.d52, top: AppTokens.s2h, right: AppTokens.s1), child: Text(desc, style: ts(t.ink2, AppTokens.tSm)))
                  : const SizedBox(width: double.infinity),
            ),
          ]),
        ),
      ),
    );
  }
}
