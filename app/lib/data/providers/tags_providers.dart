import 'dart:async';
import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/err_code.dart';
import '../../core/state/app_state.dart';
import '../drift/drift_tags_repository.dart';
import 'database_providers.dart';
import '../fake/fake_tags_repository.dart';
import '../models/tag.dart';
import '../repositories/tags_repository.dart';
import 'notes_providers.dart';

/// Release dùng repository Drift (dữ liệu thật trong máy); debug/test dùng bản giả.
final tagsRepositoryProvider = Provider<TagsRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) return DriftTagsRepository(ref.watch(appDatabaseProvider), outbox: ref.watch(outboxRecorderProvider));
  return FakeTagsRepository();
});

const maxTagName = 24;

/// Chuẩn hóa tên thẻ: bỏ mọi '#' đầu, khoảng trắng/gạch dưới → '-', gộp '-' liên tiếp, cắt '-' ở hai đầu, chữ thường.
/// Kết quả rỗng nghĩa là tên vô nghĩa (ví dụ "__", "#", " - ").
String normalizeTagName(String raw) => raw.trim().replaceFirst(RegExp(r'^#+'), '').replaceAll(RegExp(r'[\s_]+'), '-').replaceAll(RegExp(r'-{2,}'), '-').replaceAll(RegExp(r'^-+|-+$'), '').toLowerCase();

/// Kiểm tên thẻ (đã chuẩn hóa): không rỗng, tối đa [maxTagName] ký tự (đếm theo ký tự), không trùng. null = hợp lệ.
String? validateTagName(String raw, List<Tag> existing, {String? exceptId}) {
  final n = normalizeTagName(raw);
  final len = n.runes.length;
  if (len == 0) return ErrCode.tagNameEmpty.msg;
  if (len > maxTagName) return lookupAppLocalizations(const Locale('vi')).wsfNameTooLong(maxTagName, len - maxTagName);
  if (existing.any((t) => t.id != exceptId && t.name == n)) return ErrCode.tagTaken.msg;
  return null;
}

/// Danh sách thẻ, NGUỒN DUY NHẤT cho màn Thẻ, bộ lọc ở Ghi chú/Tìm kiếm. Cùng quy ước với FoldersNotifier:
/// cập nhật lạc quan, hoàn lại khi repository lỗi, kiểm tên và quyền (editor+) ngay trong notifier.
class TagsNotifier extends AsyncNotifier<List<Tag>> {
  /// Số lần tải lại đã bắt đầu: chỉ kết quả của lần mới nhất được dùng.
  int _reloads = 0;

  @override
  Future<List<Tag>> build() {
    // Ghi cục bộ hay kéo từ máy chủ: đọc lại NGẦM (không dựng lại provider nên không quay về trạng thái đang tải).
    // Số ghi được tăng từ zone gốc (ngoài giao dịch Drift); đọc lại phải chạy ở zone của provider, như `notesProvider` dựng lại.
    final zone = Zone.current;
    ref.listen(localWriteTickProvider, (_, _) => zone.scheduleMicrotask(() => unawaited(_reload())));
    return ref.watch(tagsRepositoryProvider).load();
  }

  Future<void> _reload() async {
    final mine = ++_reloads;
    try {
      // Lần tải đầu còn dở thì chờ xong, tránh bị kết quả cũ đè.
      await future;
      final list = await _repo.load();
      if (ref.mounted && mine == _reloads) state = AsyncData(list);
    } catch (_) {
      // Đọc lại hỏng thì giữ danh sách đang có.
    }
  }

  List<Tag> get _items => state.asData?.value ?? const [];
  TagsRepository get _repo => ref.read(tagsRepositoryProvider);

  void _requireEdit() {
    if (!ref.read(currentRoleProvider).canEdit) throw TagException(ErrCode.noPermEditTag.msg);
  }

  Future<T> _guard<T>(List<Tag> rollback, Future<T> Function() op) async {
    final before = _reloads;
    void restore() {
      state = AsyncData(rollback);
      if (_reloads != before) unawaited(_reload()); // đã đọc lại giữa chừng: bản chụp cũ có thể thiếu dữ liệu mới
    }

    try {
      return await op();
    } on TagException {
      restore();
      rethrow;
    } catch (_) {
      restore();
      throw TagException(ErrCode.actionFailed.msg);
    }
  }

  /// Tạo thẻ, trả về thẻ đã tạo (để giao diện mở sheet chọn màu).
  Future<Tag> create(String rawName, [int? colorIndex]) async {
    _requireEdit();
    final err = validateTagName(rawName, _items);
    if (err != null) throw TagException(err);
    final color = colorIndex ?? _items.length % 8;
    final created = await _guard(_items, () => _repo.create(normalizeTagName(rawName), color));
    state = AsyncData([..._items.where((x) => x.id != created.id), created]); // có thể đã được đọc lại trong lúc chờ
    return created;
  }

  Future<void> edit(String id, String rawName, int colorIndex) async {
    _requireEdit();
    final err = validateTagName(rawName, _items, exceptId: id);
    if (err != null) throw TagException(err);
    final before = _items;
    final name = normalizeTagName(rawName);
    state = AsyncData([for (final t in before) t.id == id ? t.copyWith(name: name, colorIndex: colorIndex) : t]);
    await _guard(before, () => _repo.update(id, name: name, colorIndex: colorIndex));
  }

  /// Gộp thẻ [fromId] vào [toId]: ghi chú chuyển sang thẻ đích, thẻ nguồn bị xóa. Hoàn lại khi lỗi; làm mới ghi chú khi thành công.
  Future<void> merge(String fromId, String toId) async {
    _requireEdit();
    final before = _items;
    final from = before.where((t) => t.id == fromId).firstOrNull;
    final to = before.where((t) => t.id == toId).firstOrNull;
    if (fromId == toId || from == null || to == null) throw TagException(ErrCode.tagMergeFailed.msg);
    state = AsyncData([for (final t in before) if (t.id != fromId) t.id == toId ? t.copyWith(count: t.count + from.count) : t]);
    await _guard(before, () => _repo.merge(fromId, toId));
    ref.invalidate(notesProvider);
  }

  Future<void> delete(String id) async {
    _requireEdit();
    final before = _items;
    state = AsyncData([for (final t in before) if (t.id != id) t]);
    await _guard(before, () => _repo.delete(id));
    // Thẻ đã được gỡ khỏi ghi chú: danh sách ghi chú phải tải lại.
    ref.invalidate(notesProvider);
  }
}

/// `dependencies` vì notifier làm mới notesProvider (provider này có thể bị ghi đè trong ProviderScope lồng nhau).
final tagsProvider = AsyncNotifierProvider.autoDispose<TagsNotifier, List<Tag>>(TagsNotifier.new, retry: (_, _) => null, dependencies: [notesProvider]);
