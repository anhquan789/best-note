import 'dart:ui' show Locale;

import 'package:flutter/material.dart' show ThemeMode, WidgetsBinding, WidgetsBindingObserver;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tùy chọn người dùng trên máy này (giao diện, ngôn ngữ). Đổi là áp dụng ngay, không cần mạng.
/// TODO(prefs): lưu bền (Drift/shared_preferences) và đồng bộ theo tài khoản; hiện mất khi khởi động lại app.

/// Sáng / tối / theo hệ thống (SCR-SET-APPEARANCE).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;
  void set(ThemeMode m) => state = m;
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Lựa chọn ngôn ngữ trong Cài đặt: theo máy hoặc một trong ba ngôn ngữ hỗ trợ.
enum LanguageChoice { system, vi, en, ja }

class LanguageChoiceNotifier extends Notifier<LanguageChoice> {
  @override
  LanguageChoice build() => LanguageChoice.system;
  void set(LanguageChoice c) => state = c;
}

final languageChoiceProvider = NotifierProvider<LanguageChoiceNotifier, LanguageChoice>(LanguageChoiceNotifier.new);

/// Ngôn ngữ của máy; cập nhật khi người dùng đổi ngôn ngữ hệ thống lúc app đang chạy (didChangeLocales).
class DeviceLocaleNotifier extends Notifier<Locale> with WidgetsBindingObserver {
  @override
  Locale build() {
    final binding = WidgetsBinding.instance..addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return binding.platformDispatcher.locale;
  }

  @override
  void didChangeLocales(List<Locale>? locales) => state = WidgetsBinding.instance.platformDispatcher.locale;
}

final deviceLocaleProvider = NotifierProvider<DeviceLocaleNotifier, Locale>(DeviceLocaleNotifier.new);

const supportedLanguageCodes = ['vi', 'en', 'ja'];

/// Ngôn ngữ thực dùng: lựa chọn rõ ràng, hoặc ngôn ngữ máy nếu được hỗ trợ, nếu không thì tiếng Việt.
final effectiveLocaleProvider = Provider<Locale>((ref) {
  final choice = ref.watch(languageChoiceProvider);
  if (choice != LanguageChoice.system) return Locale(choice.name);
  final device = ref.watch(deviceLocaleProvider);
  return supportedLanguageCodes.contains(device.languageCode) ? Locale(device.languageCode) : const Locale('vi');
});
