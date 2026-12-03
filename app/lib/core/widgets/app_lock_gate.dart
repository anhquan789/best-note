import 'package:flutter/widgets.dart';

/// Lớp khóa ứng dụng bọc cả app.
class AppLockGate extends StatelessWidget {
  const AppLockGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => throw UnimplementedError();
}
