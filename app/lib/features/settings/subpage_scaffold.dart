import 'package:flutter/widgets.dart';

import '../../core/widgets/subpage_scaffold.dart';
import 'settings_strings.dart';

/// Khung chung cho màn con của Cài đặt (dùng [SubpageScaffold] chung với màn quản trị không gian).
class SettingsSubpage extends StatelessWidget {
  const SettingsSubpage({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SubpageScaffold(title: title, backLabel: SettingsStrings.back, children: children);
}
