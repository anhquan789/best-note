import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';

/// Kho giả cho bài đo kéo lần đầu (Q362): mỗi bộ sưu tập là một danh sách đã sắp sẵn theo (updatedAt, mã), để thời gian của "máy chủ"
/// không lẫn vào phép đo. Đếm số tài liệu đã trả về (lượt đọc Firestore tính theo tài liệu).
class BigWorkspaceStore extends InMemoryDocStore {
  final collections = <String, List<DocSnap>>{};
  var reads = 0;

  /// Trang thứ mấy (đếm từ 1) thì mất mạng; 0 = không.
  var failAtPage = 0;
  var pages = 0;

  /// Gọi trước khi trả mỗi trang (đường dẫn bộ sưu tập): để test chen một việc vào giữa lượt kéo.
  Future<void> Function(String path)? beforePage;

  /// Thêm [count] tài liệu vào `workspaces/[wid]/[name]`.
  void fill(String name, int count, Map<String, Object?> Function(int i) data, {String Function(int i)? id, String wid = 'p_u1'}) {
    final base = 'workspaces/$wid/$name';
    final list = collections[base] ??= [];
    final start = list.length;
    for (var i = 0; i < count; i++) {
      list.add(DocSnap(path: '$base/${id?.call(i) ?? '$name-${(start + i).toString().padLeft(6, '0')}'}', data: {...data(i), 'updatedAt': DateTime.utc(2026, 1, 1).add(Duration(seconds: start + i)), 'updatedBy': 'u1'}));
    }
  }

  @override
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    await beforePage?.call(collectionPath);
    final list = collections[collectionPath] ?? const [];
    var from = 0;
    if (after != null) {
      var high = list.length;
      while (from < high) {
        final mid = (from + high) >> 1;
        final at = list[mid].data['updatedAt']! as DateTime;
        final c = at.compareTo(after.updatedAt);
        if (c < 0 || (c == 0 && list[mid].id.compareTo(after.docId) <= 0)) {
          from = mid + 1;
        } else {
          high = mid;
        }
      }
    }
    if (list.isNotEmpty && ++pages == failAtPage) throw const DocUnavailable();
    final out = list.sublist(from, from + limit > list.length ? list.length : from + limit);
    reads += out.length;
    return out;
  }
}
