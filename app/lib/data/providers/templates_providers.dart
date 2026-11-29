import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_templates_repository.dart';
import '../models/note_template.dart';
import '../repositories/templates_repository.dart';

/// Bản release phải nối repository thật (M2); chỉ debug/test dùng bản giả.
final templatesRepositoryProvider = Provider<TemplatesRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('TemplatesRepository thật chưa được nối (M2). Ghi đè templatesRepositoryProvider.');
  return FakeTemplatesRepository();
});

const maxTemplateName = 40;

/// Kiểm tên mẫu: không rỗng, tối đa [maxTemplateName] ký tự (đếm theo ký tự), không trùng tên mẫu khác (không phân biệt hoa thường).
String? validateTemplateName(String raw, List<NoteTemplate> existing, {String? exceptId}) {
  final n = raw.trim();
  final len = n.runes.length;
  if (len == 0) return 'Hãy nhập tên mẫu';
  if (len > maxTemplateName) return 'Tên tối đa $maxTemplateName ký tự, đang dư ${len - maxTemplateName}';
  final lower = n.toLowerCase();
  if (existing.any((t) => t.id != exceptId && t.name.trim().toLowerCase() == lower)) return 'Đã có mẫu tên này';
  return null;
}

/// Danh sách mẫu (có sẵn + của team). Cùng quy ước với folders/tags: cập nhật lạc quan và hoàn lại khi lỗi,
/// kiểm tên và quyền (editor+) trong notifier; mẫu có sẵn không đổi tên/xóa được.
class TemplatesNotifier extends AsyncNotifier<List<NoteTemplate>> {
  @override
  Future<List<NoteTemplate>> build() => ref.watch(templatesRepositoryProvider).load();

  List<NoteTemplate> get _items => state.asData?.value ?? const [];
  TemplatesRepository get _repo => ref.read(templatesRepositoryProvider);

  void _requireEdit() {
    if (!ref.read(currentRoleProvider).canEdit) throw const TemplateException('Bạn không có quyền sửa mẫu');
  }

  NoteTemplate _custom(String id) {
    final t = _items.where((x) => x.id == id).firstOrNull;
    if (t == null || !t.custom) throw const TemplateException('Chỉ sửa được mẫu của team');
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
      throw const TemplateException('Không thực hiện được. Kiểm tra mạng rồi thử lại.');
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

  /// Xóa mẫu của team; trả về mẫu đã xóa để giao diện đưa vào nút "Hoàn tác".
  Future<NoteTemplate> delete(String id) async {
    _requireEdit();
    final t = _custom(id);
    final before = _items;
    state = AsyncData([for (final x in before) if (x.id != id) x]);
    await _guard(before, () => _repo.delete(id));
    return t;
  }

  Future<void> undoDelete(NoteTemplate t) async {
    _requireEdit();
    final before = _items;
    state = AsyncData([...before, t]);
    await _guard(before, () => _repo.restore(t));
  }
}

final templatesProvider = AsyncNotifierProvider.autoDispose<TemplatesNotifier, List<NoteTemplate>>(TemplatesNotifier.new, retry: (_, _) => null);
