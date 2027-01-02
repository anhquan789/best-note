import 'package:flutter/widgets.dart';

import '../data/repositories/auth_repository.dart';
import 'l10n.dart';

/// Lời báo cho người dùng ứng với mã lỗi đăng nhập/xác minh. Không đưa mã kỹ thuật ra giao diện.
String authErrorMessage(BuildContext context, AuthErrorCode code) => switch (code) {
      AuthErrorCode.network => context.l10n.authLoginErrNetwork,
      AuthErrorCode.accountDeleted => context.l10n.authLoginErrDeleted,
      AuthErrorCode.sessionExpired => context.l10n.authLoginErrExpired,
      AuthErrorCode.invalidEmail => context.l10n.authLoginErrEmail,
      AuthErrorCode.wrongCredentials => context.l10n.authLoginErrWrong,
      AuthErrorCode.emailInUse => context.l10n.authLoginErrEmailInUse,
      AuthErrorCode.weakPassword => context.l10n.authLoginErrWeak,
      AuthErrorCode.tooManyRequests => context.l10n.authLoginErrTooMany,
      AuthErrorCode.accountDisabled => context.l10n.authLoginErrDisabled,
      AuthErrorCode.wrongAccount => context.l10n.authErrWrongAccount,
      AuthErrorCode.revokeFailed => context.l10n.authLoginErrRevoke,
      AuthErrorCode.notConfigured => context.l10n.authLoginErrNotConfigured,
      AuthErrorCode.accountExistsWithDifferentCredential => context.l10n.authLoginErrAccountExists,
      AuthErrorCode.cancelled || AuthErrorCode.unknown => context.l10n.authLoginErrUnknown,
    };
