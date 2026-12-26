import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của Khóa ghi chú (SCR-NOTE-LOCK) theo ngôn ngữ đang chọn.
class NoteLockStrings {
  const NoteLockStrings(this.l);
  final AppLocalizations l;

  String get chip => l.edLockChip;
  String get chipOn => l.edLockChipOn;
  String get back => l.edLockBack;
  String get title => l.edLockTitle;
  String get switchLabel => l.edLockSwitchLabel;
  String get switchSub => l.edLockSwitchSub;
  String get hideLabel => l.edLockHideLabel;
  String get hideSub => l.edLockHideSub;
  String get relockLabel => l.edLockRelockLabel;
  String get infoOff => l.edLockInfoOff;
  String get infoOn => l.edLockInfoOn;
  String get unavailable => l.edLockUnavailable;
  String get offTitle => l.edLockOffTitle;
  String get offText => l.edLockOffText;
  String get keep => l.edLockKeep;
  String get turnOff => l.edLockTurnOff;
  String get lockedTitle => l.edLockLockedTitle;
  String get lockedText => l.edLockLockedText;
  String get unlock => l.edLockUnlock;
  String get authenticating => l.edLockAuthenticating;
  String get failed => l.edLockFailed;
  String get tooMany => l.edLockTooMany;
  String get unavailableAuth => l.edLockUnavailableAuth;
}

extension NoteLockStringsContext on BuildContext {
  NoteLockStrings get edLock => NoteLockStrings(l10n);
}
