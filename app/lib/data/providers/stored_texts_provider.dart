import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../l10n/app_localizations.dart';
import '../models/stored_texts.dart';

/// Chữ lưu theo ngôn ngữ ứng dụng đang chọn; kho dữ liệu đọc lúc tạo nên đổi ngôn ngữ sau đó không đổi dữ liệu đã lưu.
final storedTextsProvider = Provider<StoredTexts>((ref) {
  final code = ref.watch(effectiveLocaleProvider).languageCode;
  return StoredTexts.of(lookupAppLocalizations(Locale(AppLocalizations.supportedLocales.any((l) => l.languageCode == code) ? code : 'vi')));
});
