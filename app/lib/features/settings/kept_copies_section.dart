import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/byte_format.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/rescue_share.dart';
import '../../data/db/kept_copies.dart';
import '../../data/providers/export_providers.dart';
import '../../data/providers/rescue_providers.dart';
import '../../l10n/formats.dart';
import '../../l10n/l10n.dart';

/// Bản tệp dữ liệu hỏng được giữ lại (Q340): lưu phần còn đọc được, hoặc xóa hẳn sau khi xác nhận. Không có bản nào thì không hiện gì.
class KeptCopiesSection extends ConsumerStatefulWidget {
  const KeptCopiesSection({super.key});

  @override
  ConsumerState<KeptCopiesSection> createState() => _KeptCopiesSectionState();
}

class _KeptCopiesSectionState extends ConsumerState<KeptCopiesSection> {
  bool _busy = false;

  /// Câu báo gắn với bản vừa thao tác (đường dẫn thư mục).
  String _about = '';
  List<String> _lines = const [];

  void _report(KeptCopy c, List<String> lines, {required bool busy}) => setState(() {
        _busy = busy;
        _about = c.dir.path;
        _lines = lines;
      });

  Future<void> _save(KeptCopy c, BuildContext button) async {
    final db = c.database;
    if (_busy) return;
    final l = context.l10n;
    if (db == null) return _report(c, [l.dbRescueNothing], busy: false);
    final box = button.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size; // neo bảng chia sẻ trên iPad
    final rescue = ref.read(rescueFileProvider);
    final sink = ref.read(noteFileSinkProvider);
    _report(c, [l.dbRescueBusy], busy: true);
    final result = await rescueAndShare(() => rescue(db), sink, l, origin: origin);
    if (mounted) _report(c, result.lines, busy: false);
  }

  Future<void> _delete(KeptCopy c) async {
    if (_busy) return;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: context.tokens.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
      builder: (ctx) {
        final t = ctx.tokens;
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.s5),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Semantics(header: true, child: Text(ctx.l10n.keptDeleteTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
                const SizedBox(height: AppTokens.s2),
                Text(ctx.l10n.keptDeleteText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
                const SizedBox(height: AppTokens.s4),
                PillButton(key: const Key('kept-delete-yes'), label: ctx.l10n.keptDeleteYes, kind: BtnKind.danger, onTap: () => Navigator.of(ctx).pop(true)),
                const SizedBox(height: AppTokens.s2),
                PillButton(key: const Key('kept-delete-no'), label: ctx.l10n.keptDeleteNo, kind: BtnKind.tonal, onTap: () => Navigator.of(ctx).pop(false)),
              ]),
            ),
          ),
        );
      },
    );
    if (ok != true || !mounted) return;
    final delete = ref.read(deleteKeptCopyProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.keptDeleteFail;
    _report(c, const [], busy: true);
    var lines = const <String>[];
    try {
      await delete(c);
    } catch (_) {
      lines = [failed];
      if (!mounted) messenger.showSnackBar(SnackBar(content: Text(failed))); // rời trang giữa chừng vẫn phải biết là chưa xóa
    }
    container.invalidate(keptCopiesProvider);
    if (mounted) _report(c, lines, busy: false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final copies = ref.watch(keptCopiesProvider).asData?.value ?? const <KeptCopy>[];
    if (copies.isEmpty) return const SizedBox.shrink();
    final locale = Localizations.localeOf(context);

    String when(DateTime utc) {
      final d = utc.toLocal();
      return '${formatDate(locale, d)} · ${formatClock(locale.languageCode, d.hour, d.minute)}';
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: AppTokens.s5),
      Semantics(header: true, child: Text(l.keptHead, key: const Key('kept-head'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
      const SizedBox(height: AppTokens.s1),
      Text(l.keptInfo, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
      for (final (i, c) in copies.indexed) ...[
        const SizedBox(height: AppTokens.s3),
        Container(
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(when(c.savedAt), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s1),
            Text(formatBytes(c.bytes, lang: locale.languageCode), style: ts(t.ink2, AppTokens.tSm)),
            const SizedBox(height: AppTokens.s3),
            Builder(builder: (button) => PillButton(key: Key('kept-save-$i'), label: l.dbRescue, kind: BtnKind.outline, onTap: _busy ? null : () => _save(c, button))),
            const SizedBox(height: AppTokens.s2),
            if (c.moving)
              Text(l.keptMoving, style: ts(t.ink2, AppTokens.tSm, h: 1.45))
            else
              PillButton(key: Key('kept-delete-$i'), label: l.keptDelete, kind: BtnKind.dangerSoft, onTap: _busy ? null : () => _delete(c)),
            if (_about == c.dir.path && _lines.isNotEmpty) ...[
              const SizedBox(height: AppTokens.s3),
              Semantics(liveRegion: true, child: Text(_lines.join('\n'), key: const Key('kept-result'), style: ts(t.ink2, AppTokens.tSm, h: 1.45))),
            ],
          ]),
        ),
      ],
    ]);
  }
}
