import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';
import 'stored_texts_provider.dart';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/utils/ids.dart';
import 'notes_providers.dart';

import '../models/note.dart';
import '../notes/note_views.dart';

enum SmartFolderError {
  forbidden,
  noRules,
  nameTooLong,
  badRange,
  badDays,
  notFound,
  limit,
}

class SmartFolderException implements Exception {
  const SmartFolderException(this.error);
  final SmartFolderError error;
  @override
  String toString() => 'SmartFolderException($error)';
}

const smartFolderMax = 20;

/// Thư mục thông minh của máy này (lưu cục bộ). Chưa lưu gì thì có hai thư mục gợi ý (Việc cần làm, Mới sửa tuần này).
/// Tạo/xóa cần quyền sửa; thư mục chỉ gom để xem, không chuyển ghi chú đi. TODO(chờ chủ dự án): lưu theo không gian.
const _foldersKey = 'pref.smartFolders';
const _sortKey = 'pref.gallerySort';

/// Hai thư mục gợi ý mang tên tiếng Việt từ ARB `vi`; giao diện đổi sang ngôn ngữ đang chọn khi hiển thị (`smartFolderName`).
final _vi = lookupAppLocalizations(const Locale('vi'));

final _defaults = [
  SmartFolder(
    id: 'sf-todo',
    name: _vi.smartDefaultTodo,
    icon: 'checklist',
    rules: [ChecklistRule()],
  ),
  SmartFolder(
    id: 'sf-week',
    name: _vi.smartDefaultWeek,
    icon: 'clock',
    rules: [EditedWithinRule(7)],
  ),
];

class SmartFoldersNotifier extends Notifier<List<SmartFolder>> {
  @override
  List<SmartFolder> build() {
    String? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.getString(_foldersKey);
    } catch (_) {}
    if (raw == null) return _defaults;
    try {
      final j = jsonDecode(raw);
      if (j is! List) return _defaults;
      return [for (final e in j) ?smartFolderFromJson(e)];
    } catch (_) {
      return _defaults;
    }
  }

  void _need() {
    if (!ref.read(currentRoleProvider).canEdit) {
      throw const SmartFolderException(SmartFolderError.forbidden);
    }
  }

  void _commit(List<SmartFolder> next) {
    state = next;
    final p = ref.read(sharedPreferencesProvider);
    if (p == null) return;
    () async {
      try {
        await p.setString(
          _foldersKey,
          jsonEncode([for (final f in next) smartFolderToJson(f)]),
        );
      } catch (_) {}
    }();
  }

  /// Tạo thư mục; trả thư mục mới. Ném [SmartFolderException] khi không hợp lệ hoặc không có quyền.
  SmartFolder add({
    required String name,
    required List<SmartRule> rules,
    bool matchAll = true,
  }) {
    _need();
    final issue = validateSmartFolder(name: name, rules: rules);
    if (issue != null) {
      throw SmartFolderException(switch (issue) {
        SmartFolderIssue.noRules => SmartFolderError.noRules,
        SmartFolderIssue.nameTooLong => SmartFolderError.nameTooLong,
        SmartFolderIssue.badRange => SmartFolderError.badRange,
        SmartFolderIssue.badDays => SmartFolderError.badDays,
      });
    }
    if (state.length >= smartFolderMax) {
      throw const SmartFolderException(SmartFolderError.limit);
    }
    final f = SmartFolder(
      id: newUuid(),
      name: smartFolderName(name, fallback: ref.read(storedTextsProvider).smartFolderFallback),
      rules: List.of(rules),
      matchAll: matchAll,
    );
    _commit([...state, f]);
    return f;
  }

  void remove(String id) {
    _need();
    if (!state.any((f) => f.id == id)) {
      throw const SmartFolderException(SmartFolderError.notFound);
    }
    _commit([
      for (final f in state)
        if (f.id != id) f,
    ]);
  }
}

final smartFoldersProvider =
    NotifierProvider<SmartFoldersNotifier, List<SmartFolder>>(
      SmartFoldersNotifier.new,
    );

/// Ghi chú khớp một thư mục thông minh (theo giờ hiện tại và múi giờ người xem). Ghi chú khóa ẩn nội dung giữ nguyên chế độ che.
final smartFolderNotesProvider = FutureProvider.autoDispose
    .family<List<NoteItem>, String>((ref, id) async {
      final folder = ref
          .watch(smartFoldersProvider)
          .where((f) => f.id == id)
          .firstOrNull;
      if (folder == null) return const [];
      final snap = await ref.watch(notesProvider.future);
      return runSmartFolder(
        snap.notes,
        folder,
        nowUtc: ref.read(clockProvider)().toUtc(),
        tz: ref.watch(viewerTzProvider),
      );
    }, dependencies: [notesProvider]);

class GallerySortNotifier extends Notifier<GallerySort> {
  @override
  GallerySort build() {
    String? raw;
    try {
      raw = ref.read(sharedPreferencesProvider)?.getString(_sortKey);
    } catch (_) {}
    return GallerySort.values.where((g) => g.name == raw).firstOrNull ??
        GallerySort.edited;
  }

  void set(GallerySort s) {
    state = s;
    final p = ref.read(sharedPreferencesProvider);
    if (p == null) return;
    () async {
      try {
        await p.setString(_sortKey, s.name);
      } catch (_) {}
    }();
  }
}

/// Cách sắp xếp của chế độ thư viện, nhớ trên máy này.
final gallerySortProvider = NotifierProvider<GallerySortNotifier, GallerySort>(
  GallerySortNotifier.new,
);
