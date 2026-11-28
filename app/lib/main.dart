import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
  // TODO(M0): WidgetsFlutterBinding + Firebase.initializeApp sau khi chạy `flutterfire configure`.
  runApp(const ProviderScope(child: BestNoteApp()));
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
