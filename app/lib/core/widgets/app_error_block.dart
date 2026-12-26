import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'app_widgets.dart';
import 'state_block.dart';

/// Khối "Có lỗi xảy ra" thay màn đỏ của `ErrorWidget`: chữ theo ngôn ngữ, màu theo token, nút Thử lại / Về Ghi chú (khi có router).
/// Dựng được cả khi lỗi xảy ra trên cao (chưa có theme/ngôn ngữ của app): khi đó rơi về tiếng Việt và kiểu mặc định.
class AppErrorBlock extends StatelessWidget {
  const AppErrorBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations) ?? lookupAppLocalizations(const Locale('vi'));
    final themed = Theme.of(context).extension<AppTokens>() != null;
    if (!themed) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: Padding(padding: const EdgeInsets.all(AppTokens.s4), child: Text(l.crashBlockTitle, key: const Key('error-block'), textAlign: TextAlign.center))),
      );
    }
    final router = GoRouter.maybeOf(context);
    return Material(
      key: const Key('error-block'),
      color: context.tokens.bg,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: StateBlock(
              art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
              title: l.crashBlockTitle,
              text: l.crashBlockText,
              actions: [
                if (router != null) ...[
                  PillButton(key: const Key('error-retry'), label: l.crashBlockRetry, onTap: router.refresh),
                  PillButton(key: const Key('error-home'), label: l.crashBlockHome, kind: BtnKind.tonal, onTap: () => router.go('/notes')),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
