import 'package:flutter/material.dart';
import '../../core/error/write_failure.dart';
import '../../core/widgets/late_toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/local_migration_offer.dart';
import '../../data/migration/local_data_migrator.dart';
import '../../data/migration/local_migration_store.dart';
import '../../data/providers/database_providers.dart' show localWriteTickProvider;
import '../../data/providers/local_migration_providers.dart';
import '../../l10n/l10n.dart';
import 'kept_copies_section.dart';
import 'subpage_scaffold.dart';

/// Cài đặt → "Dữ liệu trên máy này" (MIGRATION-DESIGN lát M3): trạng thái dữ liệu tạo trước khi đăng nhập, đưa vào tài khoản sau (hoặc tiếp tục lượt dừng vì
/// hạn mức) và hoàn tác trong 7 ngày (chỉ gỡ bản ghi do lần đưa tạo mà chưa sửa; DB `local` không bị đụng). Không đăng nhập thật thì chỉ giải thích.
class LocalDataPage extends ConsumerStatefulWidget {
  const LocalDataPage({super.key});

  @override
  ConsumerState<LocalDataPage> createState() => _LocalDataPageState();
}

class _LocalDataPageState extends ConsumerState<LocalDataPage> {
  Future<LocalDataStatus>? _future;
  LocalMigrationUndoReport? _undone;
  bool _undoing = false;

  void _reload() => setState(() => _future = null);

  Future<void> _move(LocalDataMigrator m, LocalDataStatus s) async {
    await showLocalMigrationSheet(context, migrator: m, preview: s.preview, onChanged: () => ref.read(localWriteTickProvider.notifier).bump());
    if (mounted) {
      _undone = null;
      _reload();
    }
  }

  Future<void> _undo(LocalDataMigrator m) async {
    if (_undoing) return; // lượt trước còn chạy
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
              key: const Key('local-data-undo-ask'),
              padding: const EdgeInsets.all(AppTokens.s5),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Semantics(header: true, child: Text(ctx.l10n.localDataUndoAskTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
                const SizedBox(height: AppTokens.s2),
                Text(ctx.l10n.localDataUndoAskText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
                const SizedBox(height: AppTokens.s4),
                PillButton(key: const Key('local-data-undo-confirm'), label: ctx.l10n.localDataUndoConfirm, onTap: () => Navigator.of(ctx).pop(true)),
                const SizedBox(height: AppTokens.s2),
                PillButton(key: const Key('local-data-undo-cancel'), label: ctx.l10n.localDataUndoCancel, kind: BtnKind.tonal, onTap: () => Navigator.of(ctx).pop(false)),
              ]),
            ),
          ),
        );
      },
    );
    if (ok != true || !mounted) return;
    final tick = ref.read(localWriteTickProvider.notifier);
    final gone = LateToast(context);
    final LocalMigrationUndoReport r;
    _undoing = true;
    try {
      r = await m.undo();
    } catch (e) {
      gone.show(writeFailureText(gone.l10n, e)); // nút hoàn tác còn đó để thử lại
      return;
    } finally {
      _undoing = false;
      tick.bump(); // có thể đã gỡ được một phần
    }
    if (!mounted) return;
    _undone = r;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final m = ref.watch(localMigratorProvider).asData?.value;

    Widget card(List<Widget> children) => Container(
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        );

    final body = <Widget>[Text(l.localDataLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)), const SizedBox(height: AppTokens.s4)];
    if (m == null) {
      body.add(card([Text(l.localDataNone, key: const Key('local-data-none'), style: ts(t.ink2, AppTokens.tSm, h: 1.45))]));
    } else {
      _future ??= m.status();
      body.add(FutureBuilder<LocalDataStatus>(
        future: _future,
        builder: (context, snap) {
          final s = snap.data;
          if (s == null) return const SizedBox.shrink();
          final stateText = switch (s.state) {
            LocalMigrationState.done => l.localDataStateDone,
            LocalMigrationState.inProgress || LocalMigrationState.paused => l.localDataStateInProgress,
            _ => l.localDataStateNever,
          };
          final resume = s.state == LocalMigrationState.inProgress || s.state == LocalMigrationState.paused;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            card([
              Text(l.localMigCounts(s.preview.notes, s.preview.tasks, s.preview.events), key: const Key('local-data-counts'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
              const SizedBox(height: AppTokens.s1),
              Text(stateText, key: const Key('local-data-status'), style: ts(t.ink2, AppTokens.tSm)),
              if (s.state != LocalMigrationState.done) ...[
                const SizedBox(height: AppTokens.s3),
                PillButton(key: const Key('local-data-move'), label: resume ? l.localDataResume : l.localDataMove, onTap: () => _move(m, s)),
              ],
            ]),
            if (s.canUndo) ...[
              const SizedBox(height: AppTokens.s3),
              card([
                Text(l.localDataUndoInfo(s.undoDaysLeft), style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
                const SizedBox(height: AppTokens.s3),
                PillButton(key: const Key('local-data-undo'), label: l.localDataUndo, kind: BtnKind.tonal, onTap: () => _undo(m)),
              ]),
            ],
            if (_undone != null) ...[
              const SizedBox(height: AppTokens.s3),
              Column(key: const Key('local-data-undo-result'), crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.localDataUndoResult(_undone!.removed), style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700, h: 1.4)),
                if (_undone!.keptEdited > 0) Text(l.localDataUndoKept(_undone!.keptEdited), style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
              ]),
            ],
          ]);
        },
      ));
    }
    body.add(const KeptCopiesSection());
    return Material(type: MaterialType.transparency, child: SettingsSubpage(title: l.localDataTitle, children: body));
  }
}
