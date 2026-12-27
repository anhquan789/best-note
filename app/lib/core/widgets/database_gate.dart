import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/db_health.dart';
import '../../data/providers/database_providers.dart';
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
              actions: [KeyedSubtree(key: const Key('db-retry'), child: PillButton(label: l.dbFailRetry, onTap: ref.read(databaseStateProvider.notifier).retry))],
            ),
          ),
        ),
      ),
    );
  }
}
