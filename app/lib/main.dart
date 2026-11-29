import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/models/workspace_role.dart';
import 'core/router/app_router.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';

void main() {
  // TODO(M0): WidgetsFlutterBinding + Firebase.initializeApp sau khi chạy `flutterfire configure`.
  runApp(ProviderScope(
    // Debug tự nâng lên chủ sở hữu để thử mọi nút; release dùng vai trò thật (mặc định ít quyền nhất).
    overrides: [if (kDebugMode) currentRoleProvider.overrideWith(_DebugOwner.new)],
    child: const BestNoteApp(),
  ));
}

class _DebugOwner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class BestNoteApp extends ConsumerWidget {
  const BestNoteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Best Note',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
