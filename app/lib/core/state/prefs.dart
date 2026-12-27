import 'dart:ui' show Locale;

import '../services/device_time_zone.dart';
import '../utils/zoned_time.dart';
import 'package:flutter/material.dart' show ThemeMode, WidgetsBinding, WidgetsBindingObserver;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tùy chọn người dùng trên máy này (giao diện, ngôn ngữ). Đổi là áp dụng ngay, không cần mạng.
/// Lưu cục bộ bằng shared_preferences, đọc xong TRƯỚC runApp (xem bootstrap) nên không nháy giao diện sai lúc khởi động.
/// TODO(chờ chủ dự án): đồng bộ theo tài khoản (Firestore users/{uid}/prefs).

/// Kho tùy chọn đã nạp sẵn. `null` (mặc định, như trong test) nghĩa là chỉ giữ trong bộ nhớ.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

const _themeKey = 'pref.themeMode';
const _langKey = 'pref.language';

/// Số lần không ghi được tùy chọn (đầy bộ nhớ, hệ điều hành từ chối...). Giao diện nghe để báo người dùng (xem `WorkspaceNoticeHost`).
class PrefsFailureNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void report() => state++;
}

final prefsFailureProvider = NotifierProvider<PrefsFailureNotifier, int>(PrefsFailureNotifier.new);

/// Ghi một tùy chọn (không chặn người gọi). Ném lỗi hoặc trả false thì báo qua [prefsFailureProvider]: lựa chọn vẫn dùng trong phiên này,
/// nhưng người dùng phải biết là lần mở sau có thể không còn (Q312).
void persistPref(Ref ref, Future<bool> Function(SharedPreferences p) op) {
  final p = ref.read(sharedPreferencesProvider);
  if (p == null) return;
  final failures = ref.read(prefsFailureProvider.notifier);
  () async {
    var ok = false;
    try {
      ok = await op(p);
    } catch (_) {
      ok = false;
    }
    if (!ok) failures.report();
  }();
}

/// Sáng / tối / theo hệ thống (SCR-SET-APPEARANCE).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final saved = ref.read(sharedPreferencesProvider)?.getString(_themeKey);
    return ThemeMode.values.where((m) => m.name == saved).firstOrNull ?? ThemeMode.system;
  }

  void set(ThemeMode m) {
    state = m;
    persistPref(ref, (p) => p.setString(_themeKey, m.name));
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Lựa chọn ngôn ngữ trong Cài đặt: theo máy hoặc một trong ba ngôn ngữ hỗ trợ.
enum LanguageChoice { system, vi, en, ja }

class LanguageChoiceNotifier extends Notifier<LanguageChoice> {
  @override
  LanguageChoice build() {
    final saved = ref.read(sharedPreferencesProvider)?.getString(_langKey);
    return LanguageChoice.values.where((c) => c.name == saved).firstOrNull ?? LanguageChoice.system;
  }

  void set(LanguageChoice c) {
    state = c;
    persistPref(ref, (p) => p.setString(_langKey, c.name));
  }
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

const _textScaleKey = 'pref.textScale';
const textScaleMin = 85, textScaleMax = 200, textScaleStep = 5;

/// Làm tròn về bội của 5 rồi kẹp trong 85–200.
int snapTextScale(num percent) => ((percent / textScaleStep).round() * textScaleStep).clamp(textScaleMin, textScaleMax);

/// Cỡ chữ riêng của app, phần trăm (SCR-SET-TEXT): 85–200, bước 5. `null` (mặc định) = THEO HỆ THỐNG: không ghi đè cỡ chữ của máy
/// (Dynamic Type / font scale). Chọn một mức thì THAY cỡ chữ của máy bằng mức đó. Giá trị lưu hỏng thì về theo hệ thống.
class TextScaleNotifier extends Notifier<int?> {
  @override
  int? build() {
    Object? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.get(_textScaleKey);
    } catch (_) {}
    return raw is int ? snapTextScale(raw) : null;
  }

  void set(int percent) {
    state = snapTextScale(percent);
    persistPref(ref, (p) => p.setInt(_textScaleKey, state!));
  }

  /// Bỏ cỡ chữ riêng, trở về theo cỡ chữ của máy.
  void useSystem() {
    state = null;
    persistPref(ref, (p) => p.remove(_textScaleKey));
  }
}

final textScaleProvider = NotifierProvider<TextScaleNotifier, int?>(TextScaleNotifier.new);

/// Lựa chọn ngày đầu tuần: theo ngôn ngữ (vi → Thứ Hai, còn lại → Chủ Nhật) hoặc chọn rõ.
enum FirstDayChoice { auto, monday, sunday, saturday }

const _firstDayKey = 'pref.firstDay';

class FirstDayChoiceNotifier extends Notifier<FirstDayChoice> {
  @override
  FirstDayChoice build() {
    Object? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.get(_firstDayKey);
    } catch (_) {}
    return FirstDayChoice.values.where((c) => raw is String && c.name == raw).firstOrNull ?? FirstDayChoice.auto;
  }

  void set(FirstDayChoice c) {
    state = c;
    persistPref(ref, (p) => p.setString(_firstDayKey, c.name));
  }
}

final firstDayChoiceProvider = NotifierProvider<FirstDayChoiceNotifier, FirstDayChoice>(FirstDayChoiceNotifier.new);

/// Lựa chọn định dạng giờ: theo ngôn ngữ (English → 12 giờ, còn lại → 24 giờ), 24 giờ, hoặc 12 giờ.
enum TimeFormatChoice { auto, h24, h12 }

const _timeFormatKey = 'pref.timeFormat';

class TimeFormatChoiceNotifier extends Notifier<TimeFormatChoice> {
  @override
  TimeFormatChoice build() {
    Object? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.get(_timeFormatKey);
    } catch (_) {}
    return TimeFormatChoice.values.where((c) => raw is String && c.name == raw).firstOrNull ?? TimeFormatChoice.auto;
  }

  void set(TimeFormatChoice c) {
    state = c;
    persistPref(ref, (p) => p.setString(_timeFormatKey, c.name));
  }
}

final timeFormatChoiceProvider = NotifierProvider<TimeFormatChoiceNotifier, TimeFormatChoice>(TimeFormatChoiceNotifier.new);

/// Thời lượng mặc định của sự kiện tạo nhanh (phút), dùng khi tạo nhanh không chỉ định (SCR-SET-CALENDAR).
const calendarDurationChoices = [15, 30, 45, 60, 90, 120];

const _calDurationKey = 'pref.cal.duration';

class DefaultEventDurationNotifier extends Notifier<int> {
  @override
  int build() {
    Object? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.get(_calDurationKey);
    } catch (_) {}
    return raw is int && calendarDurationChoices.contains(raw) ? raw : 60;
  }

  /// Giá trị ngoài danh sách bị bỏ qua.
  void set(int minutes) {
    if (!calendarDurationChoices.contains(minutes)) return;
    state = minutes;
    persistPref(ref, (p) => p.setInt(_calDurationKey, minutes));
  }
}

final defaultEventDurationProvider = NotifierProvider<DefaultEventDurationNotifier, int>(DefaultEventDurationNotifier.new);

/// Lời nhắc mặc định cho sự kiện TẠO MỚI (số phút nhắc trước; null = không nhắc, mặc định). Sự kiện cả ngày tính từ 09:00.
const timedReminderChoices = [0, 5, 10, 30, 60, 1440];
const allDayReminderChoices = [0, 1440, 2880, 10080];

class DefaultReminderNotifier extends Notifier<int?> {
  DefaultReminderNotifier(this._key, this.choices);
  final String _key;
  final List<int> choices;

  @override
  int? build() {
    Object? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.get(_key);
    } catch (_) {}
    return raw is int && choices.contains(raw) ? raw : null; // dữ liệu hỏng: không nhắc
  }

  /// null = không nhắc; giá trị ngoài danh sách bị bỏ qua.
  void set(int? minutes) {
    if (minutes != null && !choices.contains(minutes)) return;
    state = minutes;
    persistPref(ref, (p) => minutes == null ? p.remove(_key) : p.setInt(_key, minutes));
  }
}

final defaultTimedReminderProvider = NotifierProvider<DefaultReminderNotifier, int?>(() => DefaultReminderNotifier('pref.cal.reminderTimed', timedReminderChoices));
final defaultAllDayReminderProvider = NotifierProvider<DefaultReminderNotifier, int?>(() => DefaultReminderNotifier('pref.cal.reminderAllDay', allDayReminderChoices));

/// Danh sách lời nhắc của một sự kiện mới theo loại.
List<int> defaultReminders(Ref ref, {required bool allDay}) => [?ref.read(allDay ? defaultAllDayReminderProvider : defaultTimedReminderProvider)];

const _calViewKey = 'pref.cal.view';

/// Kiểu xem Lịch (SCR-SET-CALENDAR › Khi mở lịch). Tên là giá trị lưu; [route] là đường dẫn của kiểu đó.
enum CalendarViewKind {
  month('/calendar'),
  week('/calendar/week'),
  day('/calendar/day'),
  list('/calendar/list');

  const CalendarViewKind(this.route);
  final String route;
}

/// Kiểu xem Lịch mở ra lần đầu mỗi lần vào app (mặc định Tháng). Giá trị lưu lạ thì về Tháng.
class DefaultCalendarViewNotifier extends Notifier<CalendarViewKind> {
  @override
  CalendarViewKind build() {
    Object? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.get(_calViewKey);
    } catch (_) {}
    return CalendarViewKind.values.where((k) => k.name == raw).firstOrNull ?? CalendarViewKind.month;
  }

  void set(CalendarViewKind kind) {
    state = kind;
    persistPref(ref, (p) => p.setString(_calViewKey, kind.name));
  }
}

final defaultCalendarViewProvider = NotifierProvider<DefaultCalendarViewNotifier, CalendarViewKind>(DefaultCalendarViewNotifier.new);

/// Lịch đã được mở trong lần chạy này chưa: kiểu mặc định chỉ áp dụng lần đầu, sau đó chuyển kiểu trong lịch tự do.
class CalendarOpenedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  /// true đúng một lần (lần gọi đầu).
  bool take() {
    if (state) return false;
    state = true;
    return true;
  }
}

final calendarOpenedProvider = NotifierProvider<CalendarOpenedNotifier, bool>(CalendarOpenedNotifier.new);

const _weekNumKey = 'pref.cal.weekNum';

/// Hiện cột số tuần ISO ở lịch tháng (SCR-SET-CALENDAR › Hiển thị). Mặc định tắt.
class ShowWeekNumbersNotifier extends Notifier<bool> {
  @override
  bool build() {
    Object? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.get(_weekNumKey);
    } catch (_) {}
    return raw == true;
  }

  void set(bool v) {
    state = v;
    persistPref(ref, (p) => p.setBool(_weekNumKey, v));
  }
}

final showWeekNumbersProvider = NotifierProvider<ShowWeekNumbersNotifier, bool>(ShowWeekNumbersNotifier.new);

const _workHoursKey = 'pref.cal.workHours';

/// Bước chỉnh giờ làm việc (phút).
const workingHoursStep = 30;

/// Giờ làm việc trong ngày, tính bằng phút đồng hồ của múi giờ đang xem (0 ≤ [start] < [end] ≤ 24:00, bội 30).
class WorkingHours {
  const WorkingHours(this.start, this.end);
  final int start, end;

  static const standard = WorkingHours(9 * 60, 18 * 60);

  bool get isValid => start >= 0 && end <= 24 * 60 && start < end && start % workingHoursStep == 0 && end % workingHoursStep == 0;

  @override
  bool operator ==(Object other) => other is WorkingHours && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Lưu trên máy dạng "đầu-cuối"; dữ liệu hỏng về 9:00–18:00. Giá trị không hợp lệ khi đặt thì bỏ qua.
class WorkingHoursNotifier extends Notifier<WorkingHours> {
  @override
  WorkingHours build() {
    Object? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.get(_workHoursKey);
    } catch (_) {}
    final m = raw is String ? RegExp(r'^(\d{1,4})-(\d{1,4})$').firstMatch(raw) : null;
    final v = m == null ? null : WorkingHours(int.parse(m[1]!), int.parse(m[2]!));
    return v != null && v.isValid ? v : WorkingHours.standard;
  }

  void setStart(int minutes) => _set(WorkingHours(minutes, state.end));
  void setEnd(int minutes) => _set(WorkingHours(state.start, minutes));

  void _set(WorkingHours v) {
    if (!v.isValid) return;
    state = v;
    persistPref(ref, (p) => p.setString(_workHoursKey, '${v.start}-${v.end}'));
  }
}

final workingHoursProvider = NotifierProvider<WorkingHoursNotifier, WorkingHours>(WorkingHoursNotifier.new);

const _reduceMotionKey = 'pref.reduceMotion';
const _boldTextKey = 'pref.boldText';
const _highContrastKey = 'pref.highContrast';

/// Công tắc bool lưu cục bộ cho trợ năng (mặc định tắt). Hỏng/không đọc được thì tắt.
class _BoolPref extends Notifier<bool> {
  _BoolPref(this._key);
  final String _key;
  @override
  bool build() {
    try {
      return ref.read(sharedPreferencesProvider)?.getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }

  void set(bool v) {
    state = v;
    persistPref(ref, (p) => p.setBool(_key, v));
  }
}

/// "Giảm chuyển động" trong app (SCR-SET-TEXT): cộng với cài đặt của hệ thống, bật một trong hai là tắt hoạt ảnh.
class ReduceMotionNotifier extends _BoolPref {
  ReduceMotionNotifier() : super(_reduceMotionKey);
}

/// "Chữ đậm" trong app: cộng với cài đặt của hệ thống.
class BoldTextNotifier extends _BoolPref {
  BoldTextNotifier() : super(_boldTextKey);
}

/// "Tăng độ tương phản" trong app: cộng với cài đặt của hệ thống.
class HighContrastNotifier extends _BoolPref {
  HighContrastNotifier() : super(_highContrastKey);
}

final highContrastProvider = NotifierProvider<HighContrastNotifier, bool>(HighContrastNotifier.new);
final reduceMotionProvider = NotifierProvider<ReduceMotionNotifier, bool>(ReduceMotionNotifier.new);
final boldTextProvider = NotifierProvider<BoldTextNotifier, bool>(BoldTextNotifier.new);

/// Múi giờ mặc định của người xem khi chưa chọn trong Hồ sơ.
const defaultViewerTz = 'Asia/Ho_Chi_Minh';

/// Múi giờ chọn được ở Hồ sơ (SCR-AUTH-PROFILE).
const profileTimeZones = [defaultViewerTz, 'Asia/Tokyo', 'Asia/Singapore', 'UTC'];

const _viewerTzKey = 'pref.viewerTz';

/// Múi giờ người xem chọn ở Hồ sơ, lưu trên máy; `null` = chưa chọn (theo máy, không đọc được thì [defaultViewerTz]). Giá trị lưu lạ bị bỏ.
/// `viewerTzProvider` (app_state.dart) đọc từ đây nên đổi ở Hồ sơ đổi giờ hiển thị ở khắp app.
class ProfileTzNotifier extends Notifier<String?> {
  @override
  String? build() {
    final saved = ref.read(sharedPreferencesProvider)?.getString(_viewerTzKey);
    return profileTimeZones.contains(saved) ? saved : null;
  }

  void set(String tz) {
    if (!profileTimeZones.contains(tz)) return;
    state = tz;
    persistPref(ref, (p) => p.setString(_viewerTzKey, tz));
  }

  /// Bỏ lựa chọn: theo múi giờ của máy.
  void followDevice() {
    state = null;
    persistPref(ref, (p) => p.remove(_viewerTzKey));
  }
}

/// Mã cũ mà máy còn trả về → mã trong danh sách của app, để Hồ sơ và sự kiện hiện đúng tên.
const _zoneAliases = {'Asia/Saigon': defaultViewerTz, 'Japan': 'Asia/Tokyo', 'ROK': 'Asia/Seoul', 'Singapore': 'Asia/Singapore', 'Etc/UTC': 'UTC', 'GMT': 'UTC', 'Etc/GMT': 'UTC'};

/// Múi giờ của máy (mã IANA đã kiểm). Tên lạ / không đọc được thì theo độ lệch hiện tại của máy (Q323); null = cũng không biết độ lệch. Đọc lại khi app quay lại từ nền (`DayWatcher`).
class DeviceTzNotifier extends Notifier<String?> {
  @override
  String? build() {
    refresh();
    return null;
  }

  /// [state] đang lấy từ tên máy trả về (không phải suy từ độ lệch).
  bool _named = false;

  Future<void> refresh() async {
    String? zone;
    try {
      zone = await ref.read(deviceTimeZoneProvider).current();
    } catch (_) {
      zone = null;
    }
    if (!ref.mounted) return;
    if (zone == null) {
      if (!_named) _followOffset(); // đã đọc được tên rồi thì lỗi nhất thời không đổi múi giờ đang dùng
      return;
    }
    zone = _zoneAliases[zone] ?? zone;
    if (zone.isNotEmpty && isKnownZone(zone)) {
      _named = true;
      state = zone;
      return;
    }
    _named = false;
    _followOffset(parseOffsetZone(zone));
  }

  /// Suy múi giờ từ [minutes], không có thì từ độ lệch của máy; lệch đúng như múi giờ mặc định thì giữ tên mặc định.
  void _followOffset([int? minutes]) {
    final device = ref.read(deviceTimeZoneProvider);
    final source = device is DeviceOffset ? device as DeviceOffset : null;
    final offset = minutes != null ? Duration(minutes: minutes) : source?.currentOffset();
    if (offset == null) {
      state = null;
      return;
    }
    final utc = source?.nowUtc() ?? DateTime.now().toUtc();
    // Không có mã lệch đúng (hiếm) thì giờ chẵn gần nhất, vẫn hơn múi giờ mặc định.
    state = zoneOffsetMinutes(defaultViewerTz, utc) == offset.inMinutes
        ? defaultViewerTz
        : zoneForOffset(offset, utc) ?? zoneForOffset(Duration(hours: (offset.inMinutes / 60).round()), utc);
  }

  /// Như [refresh] nhưng chờ nhiều nhất 500 ms để plugin treo không giữ app ở màn mở; đọc xong muộn thì vẫn cập nhật.
  Future<void> refreshForBoot() => refresh().timeout(const Duration(milliseconds: 500), onTimeout: () {});
}

final deviceTzProvider = NotifierProvider<DeviceTzNotifier, String?>(DeviceTzNotifier.new);

final profileTzProvider = NotifierProvider<ProfileTzNotifier, String?>(ProfileTzNotifier.new);
