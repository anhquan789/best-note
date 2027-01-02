import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/sync_providers.dart';
import '../../l10n/l10n.dart';
import '../theme/tokens.dart';
import 'app_widgets.dart';
import 'sheet_parts.dart';

/// Hỏi MỘT lần "Đồng bộ lên tài khoản?" sau lần đăng nhập thật đầu tiên (SYNC-DESIGN §4): đặt quanh khung điều hướng chính nên chỉ có sau khi
/// đã đăng nhập, đồng ý và chọn không gian. Chỉ hỏi khi đồng bộ đủ điều kiện để bật (tài khoản thật + đã đồng ý) nhưng người dùng chưa bật và chưa được hỏi.
/// Ghi nhận "đã hỏi" ngay lúc hỏi (vuốt đóng cũng không hỏi lại); mặc định vẫn TẮT, chỉ bật khi chọn "Bật đồng bộ". Làm sau ở Cài đặt › Đồng bộ.
/// Nếu đang có hộp thoại khác che khung (gợi ý thiết lập lần đầu) thì chờ nó đóng rồi mới hỏi.
class SyncOptInHost extends ConsumerStatefulWidget {
  const SyncOptInHost({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SyncOptInHost> createState() => _SyncOptInHostState();
}

class _SyncOptInHostState extends ConsumerState<SyncOptInHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offer(0));
  }

  Future<void> _offer(int attempt) async {
    if (!mounted) return;
    if (ref.read(syncBlockProvider) != SyncBlock.disabled || ref.read(syncOptInProvider).asked) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true) && attempt < 40) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return _offer(attempt + 1);
    }
    final notifier = ref.read(syncOptInProvider.notifier)..markAsked();
    final on = await showEventSheet<bool>(context, (_) => const _OptInSheet());
    if (on == true) notifier.enable();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _OptInSheet extends StatelessWidget {
  const _OptInSheet();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SafeArea(
      child: Padding(
        key: const Key('sync-optin'),
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(header: true, child: Text(context.l10n.syncOptInTitle, style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25))),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.syncOptInText, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s4),
          PillButton(key: const Key('sync-optin-enable'), label: context.l10n.syncOptInEnable, onTap: () => Navigator.of(context).pop(true)),
          const SizedBox(height: AppTokens.s2),
          PillButton(key: const Key('sync-optin-later'), label: context.l10n.syncOptInLater, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop(false)),
        ]),
      ),
    );
  }
}
