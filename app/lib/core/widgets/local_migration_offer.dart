import 'route_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/migration/local_data_migrator.dart';
import '../../data/providers/database_providers.dart' show localWriteTickProvider;
import '../../data/providers/local_migration_providers.dart';
import '../../l10n/l10n.dart';
import '../theme/tokens.dart';
import 'app_widgets.dart';

/// Hỏi MỘT lần mỗi lượt mở app "Đưa dữ liệu trên máy này vào tài khoản?" sau đăng nhập thật (MIGRATION-DESIGN §3, lát M2): đặt quanh khung điều hướng chính.
/// Chỉ hỏi khi [LocalDataMigrator.shouldPrompt] (local có dữ liệu chưa xử lý cho tài khoản này, hoặc có lượt dở/bản ghi mới).
/// "Để sau" không ghi dấu (lần mở sau hỏi lại), "Không đưa" ghi dấu; cả hai KHÔNG xóa DB `local`. Chờ hộp thoại khác đóng rồi mới hỏi.
class LocalMigrationHost extends ConsumerStatefulWidget {
  const LocalMigrationHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<LocalMigrationHost> createState() => _LocalMigrationHostState();
}

class _LocalMigrationHostState extends ConsumerState<LocalMigrationHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offer(0));
  }

  Future<void> _offer(int attempt) async {
    if (!mounted) return;
    final LocalDataMigrator? m;
    try {
      m = await ref.read(localMigratorProvider.future);
    } catch (_) {
      return;
    }
    if (m == null || !mounted || !await m.shouldPrompt() || !mounted) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true) && attempt < 40) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return _offer(attempt + 1);
    }
    final preview = await m.preview();
    if (!mounted) return;
    await showLocalMigrationSheet(context, migrator: m, preview: preview, onChanged: () => ref.read(localWriteTickProvider.notifier).bump());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Hộp hỏi/tiến độ đưa dữ liệu `local` vào tài khoản; dùng chung cho lần hỏi sau đăng nhập và nút trong Cài đặt "Dữ liệu trên máy này".
Future<void> showLocalMigrationSheet(BuildContext context, {required LocalDataMigrator migrator, required LocalMigrationPreview preview, required VoidCallback onChanged}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      useRootNavigator: true,
      backgroundColor: context.tokens.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
      builder: (_) => _MigrationSheet(migrator: migrator, preview: preview, onChanged: onChanged),
    );

enum _Phase { ask, running, done, failed, paused }

class _MigrationSheet extends StatefulWidget {
  const _MigrationSheet({required this.migrator, required this.preview, required this.onChanged});
  final LocalDataMigrator migrator;
  final LocalMigrationPreview preview;
  final VoidCallback onChanged;

  @override
  State<_MigrationSheet> createState() => _MigrationSheetState();
}

class _MigrationSheetState extends State<_MigrationSheet> {
  _Phase _phase = _Phase.ask;
  LocalMigrationProgress? _progress;
  LocalMigrationReport? _report;

  Future<void> _run() async {
    setState(() {
      _phase = _Phase.running;
      _progress = null;
    });
    try {
      final r = await widget.migrator.run(onProgress: (p) async {
        if (mounted) setState(() => _progress = p);
      });
      widget.onChanged();
      if (mounted) {
        setState(() {
          _report = r;
          _phase = r.paused ? _Phase.paused : _Phase.done;
        });
      }
    } catch (_) {
      widget.onChanged();
      if (mounted) setState(() => _phase = _Phase.failed);
    }
  }

  Future<void> _never() async {
    await widget.migrator.decline();
    if (mounted && isOnTop(context)) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final Widget body;
    switch (_phase) {
      case _Phase.ask:
        body = _column(t, key: 'local-mig', title: l.localMigTitle, children: [
          Text(l.localMigText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s3),
          Text(l.localMigCounts(widget.preview.notes, widget.preview.tasks, widget.preview.events), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
          const SizedBox(height: AppTokens.s3),
          Text(l.localMigKeepNote, style: ts(t.ink3, AppTokens.tXs, h: 1.45)),
          const SizedBox(height: AppTokens.s4),
          PillButton(key: const Key('local-mig-do'), label: l.localMigDo, onTap: _run),
          const SizedBox(height: AppTokens.s2),
          PillButton(key: const Key('local-mig-later'), label: l.localMigLater, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop()),
          const SizedBox(height: AppTokens.s2),
          PillButton(key: const Key('local-mig-never'), label: l.localMigNever, kind: BtnKind.text, onTap: _never),
        ]);
      case _Phase.running:
        final p = _progress;
        body = _column(t, key: 'local-mig-progress', title: l.localMigRunning, children: [
          LinearProgressIndicator(value: p == null || p.total == 0 ? null : p.done / p.total, color: t.primary, backgroundColor: t.surface2),
          if (p != null) ...[
            const SizedBox(height: AppTokens.s2),
            Text(l.localMigProgress(p.done, p.total), style: ts(t.ink3, AppTokens.tXs)),
          ],
        ]);
      case _Phase.done:
        final r = _report!;
        body = _column(t, key: 'local-mig-done', title: l.localMigDoneTitle, children: [
          Text(l.localMigDoneText(r.notes, r.tasks, r.events), style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          if (r.lockedNoteIds.isNotEmpty) ...[
            const SizedBox(height: AppTokens.s2),
            Text(l.localMigLockedNote(r.lockedNoteIds.length), style: ts(t.ink3, AppTokens.tXs, h: 1.45)),
          ],
          if (r.broken.isNotEmpty) ...[
            const SizedBox(height: AppTokens.s2),
            Text(l.localMigBroken(r.broken.length), style: ts(t.ink3, AppTokens.tXs, h: 1.45)),
          ],
          const SizedBox(height: AppTokens.s4),
          PillButton(key: const Key('local-mig-close'), label: l.localMigClose, onTap: () => Navigator.of(context).pop()),
        ]);
      case _Phase.paused:
        body = _column(t, key: 'local-mig-paused', title: l.localMigPausedTitle, children: [
          Text(l.localMigPausedText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s4),
          PillButton(key: const Key('local-mig-resume'), label: l.localMigResume, onTap: _run),
          const SizedBox(height: AppTokens.s2),
          PillButton(key: const Key('local-mig-close'), label: l.localMigClose, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop()),
        ]);
      case _Phase.failed:
        body = _column(t, key: 'local-mig-fail', title: l.localMigFailTitle, children: [
          Text(l.localMigFailText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s4),
          PillButton(key: const Key('local-mig-retry'), label: l.localMigRetry, onTap: _run),
          const SizedBox(height: AppTokens.s2),
          PillButton(key: const Key('local-mig-close'), label: l.localMigClose, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop()),
        ]);
    }
    return SafeArea(child: SingleChildScrollView(child: body));
  }

  Widget _column(AppTokens t, {required String key, required String title, required List<Widget> children}) => Padding(
        key: Key(key),
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(title, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s2),
          ...children,
        ]),
      );
}
