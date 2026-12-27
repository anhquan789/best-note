import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/db_health.dart';
import '../../data/providers/database_providers.dart';
import '../../data/providers/export_providers.dart';
import '../../data/providers/rescue_providers.dart';
import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'app_widgets.dart';
import 'state_block.dart';

/// Chưa mở được cơ sở dữ liệu trên máy thì thay cả app bằng màn nói rõ lý do và nút thử lại (Q325): không để hiện màn trắng hay thư viện
/// rỗng khiến người dùng tưởng mất dữ liệu. Đang kiểm thì che app (giữ nguyên trạng thái bên dưới).
class DatabaseGate extends ConsumerWidget {
  const DatabaseGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(databaseStateProvider);
    final failure = s.failure;
    if (failure == null) {
      return Stack(fit: StackFit.passthrough, children: [
        child,
        if (s.checking) Positioned.fill(child: BlockSemantics(child: ColoredBox(color: context.tokens.bg))),
      ]);
    }
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: StateBlock(
              art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
              title: l.dbFailTitle,
              text: switch (failure) {
                DbFailure.newer => l.dbFailNewer,
                DbFailure.corrupt => l.dbFailCorrupt,
                DbFailure.full => l.dbFailFull,
                DbFailure.other => l.dbFailOther,
              },
              actions: [
                KeyedSubtree(key: const Key('db-retry'), child: PillButton(label: l.dbFailRetry, onTap: ref.read(databaseStateProvider.notifier).retry)),
                if (failure == DbFailure.corrupt) const _RescueBlock(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Lưu phần còn đọc được" (Q329): đọc bản chép của tệp hỏng, đóng gói zip rồi mở bảng chia sẻ; nói rõ lưu được gì và mất gì.
class _RescueBlock extends ConsumerStatefulWidget {
  const _RescueBlock();

  @override
  ConsumerState<_RescueBlock> createState() => _RescueBlockState();
}

class _RescueBlockState extends ConsumerState<_RescueBlock> {
  bool _busy = false;
  List<String> _lines = const [];

  Future<void> _save() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size; // neo bảng chia sẻ trên iPad
    final run = ref.read(rescueRunnerProvider);
    final sink = ref.read(noteFileSinkProvider);
    setState(() {
      _busy = true;
      _lines = [l.dbRescueBusy];
    });
    List<String> lines;
    try {
      final r = await run();
      final file = r.file;
      final lost = [
        if (r.unreadable > 0) l.dbRescueLost(r.unreadable),
        if (r.unknownLost) l.dbRescueLostUnknown,
        if (r.partial > 0) l.dbRescuePartial(r.partial),
        if (r.locked > 0) l.dbRescueLocked(r.locked),
      ];
      if (file == null) {
        lines = [l.dbRescueNothing, ...lost];
      } else if (sink != null && await sink.share(file, origin: origin)) {
        lines = [l.dbRescueDone(r.notes, r.events, r.tasks), ...lost];
      } else {
        lines = [l.dbRescueCancelled];
      }
    } catch (_) {
      lines = [l.dbRescueFail];
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _lines = lines;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = AppLocalizations.of(context);
    return Column(children: [
      KeyedSubtree(key: const Key('db-rescue'), child: PillButton(label: l.dbRescue, kind: BtnKind.outline, onTap: _busy ? null : _save)),
      if (_lines.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: AppTokens.s3),
          child: Semantics(liveRegion: true, child: Text(_lines.join('\n'), textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.5))),
        ),
    ]);
  }
}
