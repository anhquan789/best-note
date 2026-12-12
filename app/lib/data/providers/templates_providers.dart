import 'stored_texts_provider.dart';
import 'dart:ui' show Locale;

import '../../core/state/prefs.dart';
import '../errors/err_code.dart';
import '../../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../drift/drift_templates_repository.dart';
import 'database_providers.dart';
import '../fake/fake_templates_repository.dart';
import '../models/builtin_templates.dart';
import '../models/note_template.dart';
import '../repositories/templates_repository.dart';

/// Bản release phải nối repository thật (M2); chỉ debug/test dùng bản giả.
final templatesRepositoryProvider = Provider<TemplatesRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) return DriftTemplatesRepository(ref.watch(appDatabaseProvider), actorName: () => lookupAppLocalizations(ref.read(effectiveLocaleProvider)).commentsMe, outbox: ref.watch(outboxRecorderProvider), texts: () => ref.read(storedTextsProvider));
  return FakeTemplatesRepository();
});

const maxTemplateName = 40;

/// Kiểm tên mẫu: không rỗng, tối đa [maxTemplateName] ký tự (đếm theo ký tự), không trùng tên mẫu khác (không phân biệt hoa thường).
String? validateTemplateName(String raw, List<NoteTemplate> existing, {String? exceptId}) {
  final n = raw.trim();
  final len = n.runes.length;
  if (len == 0) return ErrCode.templateNameEmpty.msg;
  if (len > maxTemplateName) return lookupAppLocalizations(const Locale('vi')).wsfNameTooLong(maxTemplateName, len - maxTemplateName);
  final lower = n.toLowerCase();
  if (existing.any((t) => t.id != exceptId && t.name.trim().toLowerCase() == lower)) return ErrCode.templateNameTaken.msg;
  return null;
}

/// Danh sách mẫu (có sẵn + của team). Cùng quy ước với folders/tags: cập nhật lạc quan và hoàn lại khi lỗi,
/// kiểm tên và quyền (editor+) trong notifier; mẫu có sẵn không đổi tên/xóa được.
class TemplatesNotifier extends AsyncNotifier<List<NoteTemplate>> {
  @override
  Future<List<NoteTemplate>> build() async {
    // Theo ngôn ngữ đang chọn: đổi ngôn ngữ ở Cài đặt thì tên và nội dung mẫu có sẵn đổi theo. Đọc trước khi chờ để theo dõi đúng.
    final locale = ref.watch(effectiveLocaleProvider);
    final custom = await ref.watch(templatesRepositoryProvider).load();
    // Mẫu có sẵn là nội dung sản phẩm: luôn ở đầu danh sách, dù repository là thật hay giả.
    final builtIn = builtInTemplatesFor(lookupAppLocalizations(locale));
    return [...builtIn, ...custom.where((t) => t.custom)];
  }

  List<NoteTemplate> get _items => state.asData?.value ?? const [];
  TemplatesRepository get _repo => ref.read(templatesRepositoryProvider);

  void _requireEdit() {
    if (!ref.read(currentRoleProvider).canEdit) throw TemplateException(ErrCode.noPermEditTemplate.msg);
  }

  NoteTemplate _custom(String id) {
    final t = _items.where((x) => x.id == id).firstOrNull;
    if (t == null || !t.custom) throw TemplateException(ErrCode.onlyTeamTemplates.msg);
    return t;
  }

  Future<T> _guard<T>(List<NoteTemplate> rollback, Future<T> Function() op) async {
    try {
      return await op();
    } on TemplateException {
      state = AsyncData(rollback);
      rethrow;
    } catch (_) {
      state = AsyncData(rollback);
      throw TemplateException(ErrCode.actionFailed.msg);
    }
  }

  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) async {
    _requireEdit();
    final err = validateTemplateName(name, _items);
    if (err != null) throw TemplateException(err);
    final created = await _guard(_items, () => _repo.create(name.trim(), blocks));
    state = AsyncData([..._items, created]);
    return created;
  }

  Future<void> rename(String id, String name) async {
    _requireEdit();
    _custom(id);
    final err = validateTemplateName(name, _items, exceptId: id);
    if (err != null) throw TemplateException(err);
    final before = _items;
    state = AsyncData([for (final t in before) t.id == id ? t.copyWith(name: name.trim()) : t]);
    await _guard(before, () => _repo.rename(id, name.trim()));
  }

  /// Xóa mẫu của team; trả về mẫu đã xóa và vị trí cũ để giao diện đưa vào nút "Hoàn tác".
  Future<({NoteTemplate template, int index})> delete(String id) async {
    _requireEdit();
    final t = _custom(id);
    final before = _items;
    final index = before.indexWhere((x) => x.id == id);
    state = AsyncData([for (final x in before) if (x.id != id) x]);
    await _guard(before, () => _repo.delete(id));
    return (template: t, index: index);
  }

  /// Chèn lại mẫu vừa xóa đúng vị trí cũ ([index] tính trên cả danh sách, gồm mẫu có sẵn).
  Future<void> undoDelete(NoteTemplate t, int index) async {
    _requireEdit();
    final before = _items;
    final after = [...before]..insert(index.clamp(builtInTemplates.length, before.length), t);
    state = AsyncData(after);
    final customIndex = after.where((x) => x.custom).toList().indexWhere((x) => x.id == t.id);
    await _guard(before, () => _repo.restore(t, index: customIndex));
  }
}

final templatesProvider = AsyncNotifierProvider.autoDispose<TemplatesNotifier, List<NoteTemplate>>(TemplatesNotifier.new, retry: (_, _) => null);
