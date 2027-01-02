import 'package:flutter/widgets.dart';

import '../../core/widgets/subpage_scaffold.dart';
import '../../l10n/l10n.dart';

/// Khung chung cho màn con của Cài đặt (dùng [SubpageScaffold] chung với màn quản trị không gian).
class SettingsSubpage extends StatelessWidget {
  const SettingsSubpage({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SubpageScaffold(title: title, backLabel: context.l10n.commonBack, children: children);
}
