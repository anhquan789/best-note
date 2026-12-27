import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/db_health.dart';
import '../../data/db/rescue.dart';
import '../../data/providers/sync_providers.dart';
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
  const DatabaseGate({super.key, required this.child, this.onImport});
  final Widget child;

  /// Mở màn Nhập sau khi bắt đầu lại mà không có đồng bộ (Q336).
  final VoidCallback? onImport;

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
                if (failure == DbFailure.corrupt) _RescueBlock(onImport: onImport),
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
  const _RescueBlock({this.onImport});
  final VoidCallback? onImport;

  @override
  ConsumerState<_RescueBlock> createState() => _RescueBlockState();
}

class _RescueBlockState extends ConsumerState<_RescueBlock> {
  bool _busy = false;
  List<String> _lines = const [];

  /// Kết quả cứu cho phép bắt đầu lại (đã lưu xong, hoặc không có gì để lưu); null thì chưa được (Q336).
  Rescue? _done;
  bool _confirm = false, _saved = false;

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
      _confirm = false;
    });
    List<String> lines;
    Rescue? done;
    var saved = false;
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
        done = r;
      } else if (sink != null && await sink.share(file, origin: origin)) {
        lines = [l.dbRescueDone(r.notes, r.events, r.tasks), ...lost];
        done = r;
        saved = true;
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
        // Lần thử sau hỏng không làm mất lần đã lưu được trước đó.
        if (done != null) {
          _done = done;
          _saved = _saved || saved;
        }
      });
    }
  }

  Future<void> _startFresh() async {
    if (_busy) return;
    final l = AppLocalizations.of(context);
    final run = ref.read(startFreshProvider);
    // Đọc trước khi chạy: xong là màn này biến mất.
    final goImport = _saved && ref.read(syncBlockProvider) != SyncBlock.none ? widget.onImport : null;
    setState(() => _busy = true);
    try {
      await run();
      goImport?.call();
    } catch (_) {
      if (mounted) setState(() => _lines = [l.dbFreshFail]);
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _confirm = false;
      });
    }
  }

  List<Widget> _fresh(AppLocalizations l, TextStyle style) {
    final r = _done;
    if (r == null) return const [];
    if (!_confirm) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: AppTokens.s4),
          child: KeyedSubtree(key: const Key('db-fresh'), child: PillButton(label: l.dbFresh, kind: BtnKind.dangerSoft, onTap: _busy ? null : () => setState(() => _confirm = true))),
        ),
      ];
    }
    final account = ref.watch(currentUserIdProvider) != 'local';
    final syncing = ref.watch(syncBlockProvider) == SyncBlock.none;
    final unsent = r.unsent;
    final lines = [
      l.dbFreshConfirm,
      if (account && unsent == null) l.dbFreshUnsentUnknown,
      if (account && unsent != null && unsent > 0) l.dbFreshUnsent(unsent),
      if (r.locked > 0) l.dbFreshLocked(r.locked),
      if (syncing) l.dbFreshThenSync,
      if (!syncing && _saved) l.dbFreshThenImport,
    ];
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.s4),
        child: Semantics(liveRegion: true, child: Text(lines.join('\n'), textAlign: TextAlign.center, style: style)),
      ),
      KeyedSubtree(key: const Key('db-fresh-yes'), child: PillButton(label: l.dbFreshYes, kind: BtnKind.danger, onTap: _busy ? null : _startFresh)),
      const SizedBox(height: AppTokens.s2),
      KeyedSubtree(key: const Key('db-fresh-no'), child: PillButton(label: l.dbFreshNo, kind: BtnKind.text, onTap: _busy ? null : () => setState(() => _confirm = false))),
    ];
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
      ..._fresh(l, ts(t.ink2, AppTokens.tBody, h: 1.5)),
    ]);
  }
}
