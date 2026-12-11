import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';

const _lastNoteKey = 'pref.lastEditedNote';

/// Mã ghi chú người dùng sửa gần nhất trên máy này (cho "Mở lại ghi chú đang sửa dở" ở SCR-SET-NOTES). Chỉ lưu mã, không lưu nội dung.
class LastEditedNoteNotifier extends Notifier<String?> {
  @override
  String? build() => ref.read(sharedPreferencesProvider)?.getString(_lastNoteKey);

  void set(String id) {
    if (id.isEmpty || id == state) return;
    state = id;
    _save(id);
  }

  void clear() {
    state = null;
    _save(null);
  }

  void _save(String? id) {
    final p = ref.read(sharedPreferencesProvider);
    if (p == null) return;
    () async {
      try {
        id == null ? await p.remove(_lastNoteKey) : await p.setString(_lastNoteKey, id);
      } catch (_) {
        // Không lưu được thì chỉ mất việc mở lại ghi chú lần sau.
      }
    }();
  }
}

final lastEditedNoteProvider = NotifierProvider<LastEditedNoteNotifier, String?>(LastEditedNoteNotifier.new);
