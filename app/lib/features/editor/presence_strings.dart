import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của SCR-EDIT-PRESENCE theo ngôn ngữ đang chọn.
class PresenceStrings {
  const PresenceStrings(this.l);
  final AppLocalizations l;

  String get me => l.edPresMe;
  String get typing => l.edPresTyping;
  String get viewing => l.edPresViewing;
  String get barFew => l.edPresBarFew;
  String get offline => l.edPresOffline;
  String get unavailableTitle => l.edPresUnavailableTitle;
  String get unavailableText => l.edPresUnavailableText;
  String get lockedTitle => l.edPresLockedTitle;
  String get lockedText => l.edPresLockedText;
  String get barHint => l.edPresBarHint;
  String title(int total) => l.edPresTitle(total);
  String more(int n) => '+$n';
  String barMany(int n) => l.edPresBarMany(n);
  String row(String name, String role, String state) => '$name, $role, $state';
}

extension PresenceStringsContext on BuildContext {
  PresenceStrings get edPres => PresenceStrings(l10n);
}
