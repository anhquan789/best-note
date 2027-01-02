/// Q247: ảnh golden không được phụ thuộc đồng hồ thật (đã từng làm CI đỏ khi qua nửa đêm VN, xem #638).
///
/// Luật: tệp test có `matchesGoldenFile` mà màn chụp đọc `clockProvider` thì phải ghim đồng hồ
/// (`clockProvider.overrideWithValue(() => DateTime(...))`), trừ khi có tên trong [allowed] kèm lý do.
///
/// "Màn chụp đọc đồng hồ" được suy ra tĩnh: đi theo `import` từ tệp test qua `lib/features`, `lib/core`
/// và `test/`; dừng khi gặp tệp nhắc `clockProvider`. Provider trong `lib/data/providers` chỉ xét
/// đúng tệp được import (không đi tiếp, vì các provider import lẫn nhau sẽ kéo theo gần cả app).
/// Vì vậy bộ quét không bắt được đường gián tiếp qua hai provider, hay mã gọi thẳng `DateTime.now()`.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Ngoại lệ: tệp → vì sao ảnh không đổi theo giờ chạy. Thêm mục mới phải nêu lý do kiểm được.
const allowed = <String, String>{
  'test/settings/local_data_page_test.dart': 'Ảnh không có bản giữ lại nên không vẽ giờ; đồng hồ chỉ tới qua provider cứu dữ liệu (đặt ngày cho tệp lưu ra).',
  'test/folders/folders_page_test.dart': 'Màn không vẽ giờ; đồng hồ chỉ tới qua provider không gian (import kèm từ sync_text).',
  'test/settings/logout_sheet_test.dart': 'Màn không vẽ giờ; đồng hồ chỉ tới qua provider không gian (import kèm từ sync_text).',
  'test/sync/sync_pending_page_test.dart': 'Màn không vẽ giờ; đồng hồ chỉ tới qua provider không gian (import kèm từ sync_text).',
  'test/auth/delete_account_shared_test.dart': 'Ngày xóa lấy từ deleteAt cố định; đồng hồ chỉ dùng để lên lịch thông báo.',
  'test/calendar/reminder_permission_flow_test.dart': 'Đồng hồ chỉ dùng để lên lịch thông báo; màn chụp không vẽ giờ.',
  'test/editor/editor_page_test.dart': 'Trình soạn chỉ đọc đồng hồ khi bấm giao việc; ảnh không mở bảng đó.',
  'test/golden/screens_golden_test.dart': 'Đồng hồ chỉ dùng khi ghi lựa chọn đồng ý; các màn khởi đầu và hồ sơ không vẽ giờ.',
  'test/note_new/note_new_pages_test.dart': 'Đồng hồ chỉ dùng khi ghi nhật ký đổi cài đặt; màn tạo ghi chú và mẫu không vẽ giờ.',
  'test/notes/notes_page_test.dart': 'Dữ liệu giả dùng nhãn giờ cố định (NoteTime const), không tính từ đồng hồ.',
  'test/search/search_page_test.dart': 'Kết quả từ dữ liệu giả dùng nhãn giờ cố định; đồng hồ chỉ dùng cho hạn hoàn tác.',
  'test/sync/keep_rejected_personal_test.dart': 'Dữ liệu dùng mốc cố định (t0); màn thay đổi bị từ chối không đọc "bây giờ".',
  'test/sync/reject_reason_test.dart': 'Màn thay đổi bị từ chối không vẽ giờ; đồng hồ chỉ dùng cho hạn hoàn tác xóa không gian.',
  'test/sync/sync_rejected_page_test.dart': 'Màn thay đổi bị từ chối không vẽ giờ; đồng hồ chỉ dùng cho hạn hoàn tác xóa không gian.',
  'test/sync/sync_shared_rejected_test.dart': 'Không có lastSyncedAt nên dòng cuối là "chưa đồng bộ", không phụ thuộc giờ.',
  'test/sync/sync_status_page_test.dart': 'Ảnh golden không đặt lastSyncedAt nên dòng cuối là "chưa đồng bộ", không phụ thuộc giờ.',
  'test/tags/tags_page_test.dart': 'Màn thẻ không vẽ giờ; đồng hồ chỉ nằm ở thùng rác được import kèm.',
  'test/trash/trash_page_test.dart': 'Dữ liệu giả lùi ngày từ chính đồng hồ đang chạy nên số ngày còn lại không đổi.',
  'test/workspace/cloud_invite_ui_test.dart': 'Đồng hồ chỉ dùng cho hạn hoàn tác xóa không gian; màn chụp không vẽ giờ.',
  'test/workspace/cloud_workspace_ui_test.dart': 'Ảnh thành viên không có lời mời đang chờ (chỗ duy nhất vẽ theo giờ).',
  'test/workspace/invite_deep_link_ui_test.dart': 'Đồng hồ chỉ dùng khi gọi máy chủ tạo liên kết; ảnh không vẽ giờ.',
  'test/workspace/join_view_test.dart': 'JoinView nhận sẵn trạng thái lời mời; không tính gì theo giờ.',
  'test/workspace/workspace_info_ui_test.dart': 'Đồng hồ chỉ dùng cho hạn hoàn tác xóa không gian; màn chụp không vẽ giờ.',
};

final _directive = RegExp(r'''^(?:import|export|part)\s+['"]([^'"]+)['"]''', multiLine: true);
final _golden = RegExp(r'matchesGoldenFile\s*\(');
final _pin = RegExp(r'clockProvider\s*\.\s*overrideWith(?:Value)?\s*\(');
final _realPin = RegExp(r'clockProvider\s*\.\s*overrideWith(?:Value)?\s*\(\s*(?:\(\s*\w*\s*\)\s*=>\s*)?(?:\(\s*\)\s*=>\s*)?DateTime\.now\b');

String _read(String root, String path) => File('$root/$path').readAsStringSync();

List<String> _imports(String root, String path) {
  final out = <String>[];
  for (final m in _directive.allMatches(_read(root, path))) {
    final uri = m.group(1)!;
    final String target;
    if (uri.startsWith('package:best_note/')) {
      target = 'lib/${uri.substring('package:best_note/'.length)}';
    } else if (uri.contains(':')) {
      continue;
    } else {
      target = Uri.parse(path).resolve(uri).path;
    }
    if (File('$root/$target').existsSync()) out.add(target);
  }
  return out;
}

/// Các tệp `test/` mà [test] dùng (gồm chính nó).
Set<String> _testSources(String root, String test) {
  final seen = <String>{};
  final todo = [test];
  while (todo.isNotEmpty) {
    final f = todo.removeLast();
    if (seen.add(f)) todo.addAll(_imports(root, f).where((i) => i.startsWith('test/')));
  }
  return seen;
}

/// Tệp đầu tiên trên đường import của [test] có đọc đồng hồ, hoặc null.
String? _clockReader(String root, String test) {
  final seen = <String>{};
  final todo = [test];
  while (todo.isNotEmpty) {
    final f = todo.removeLast();
    if (!seen.add(f)) continue;
    // app_state.dart là nơi khai báo clockProvider, không phải nơi đọc.
    if (f.startsWith('lib/') && f != 'lib/core/state/app_state.dart' && _read(root, f).contains('clockProvider')) return f;
    if (f.startsWith('lib/data/providers/')) continue;
    todo.addAll(_imports(root, f).where((i) => i.startsWith('lib/features/') || i.startsWith('lib/core/') || i.startsWith('lib/data/providers/') || i.startsWith('test/')));
  }
  return null;
}

/// Tệp golden chưa ghim đồng hồ mà màn chụp có đọc: tệp test → tệp đọc đồng hồ.
Map<String, String> unpinned(String root) {
  final out = <String, String>{};
  final tests = Directory('$root/test')
      .listSync(recursive: true)
      .whereType<File>()
      .map((f) => f.path.substring(root.length + 1).replaceAll(r'\', '/'))
      .where((p) => p.endsWith('_test.dart') && p != 'test/no_wall_clock_test.dart')
      .toList()
    ..sort();
  for (final t in tests) {
    final sources = _testSources(root, t).map((f) => _read(root, f)).toList();
    if (!sources.any(_golden.hasMatch)) continue;
    if (sources.any(_pin.hasMatch) && !sources.any(_realPin.hasMatch)) continue;
    final reader = _clockReader(root, t);
    if (reader != null) out[t] = reader;
  }
  return out;
}

void main() {
  group('bộ quét', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('wall_clock'));
    tearDown(() => dir.deleteSync(recursive: true));

    void write(String path, String body) => File('${dir.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(body);

    const shot = "void main() { matchesGoldenFile('a.png'); }";

    Map<String, String> scan(String test, {String page = 'ref.watch(clockProvider)();'}) {
      write('lib/features/x/page.dart', page);
      write('test/x/page_test.dart', test);
      return unpinned(dir.path);
    }

    const import = "import 'package:best_note/features/x/page.dart';\n";

    test('báo tệp golden chụp màn đọc đồng hồ mà không ghim', () {
      expect(scan('$import$shot'), {'test/x/page_test.dart': 'lib/features/x/page.dart'});
    });

    test('bỏ qua khi đã ghim', () {
      expect(scan('$import$shot\nfinal o = clockProvider.overrideWithValue(() => DateTime(2026));'), isEmpty);
    });

    test('ghim bằng DateTime.now không tính là ghim', () {
      expect(scan('$import$shot\nfinal o = clockProvider.overrideWithValue(DateTime.now);'), hasLength(1));
    });

    test('bỏ qua màn không đọc đồng hồ và tệp không chụp ảnh', () {
      expect(scan('$import$shot', page: 'const x = 1;'), isEmpty);
      expect(scan('${import}void main() {}'), isEmpty);
    });

    test('đi theo import tương đối và provider được import trực tiếp', () {
      write('lib/data/providers/p.dart', 'ref.read(clockProvider)();');
      write('lib/features/x/part.dart', "import '../../data/providers/p.dart';");
      expect(scan('$import$shot', page: "import 'part.dart';"), {'test/x/page_test.dart': 'lib/data/providers/p.dart'});
    });

    test('ảnh chụp và chỗ ghim nằm trong tệp hỗ trợ của test cũng được tính', () {
      write('test/x/shoot.dart', shot);
      expect(scan("${import}import 'shoot.dart';"), hasLength(1));
      write('test/x/shoot.dart', '$shot\nfinal o = clockProvider.overrideWithValue(() => DateTime(2026));');
      expect(unpinned(dir.path), isEmpty);
    });
  });

  test('mọi ảnh golden của màn đọc đồng hồ đều ghim đồng hồ hoặc có lý do ngoại lệ', () {
    final found = unpinned('.');
    final missing = {for (final e in found.entries) if (!allowed.containsKey(e.key)) e.key: e.value};
    expect(missing, isEmpty, reason: 'Ghim clockProvider trong các test này (hoặc thêm vào allowed kèm lý do), xem docs/AGENT-PLAYBOOK.md');
  });

  test('danh sách ngoại lệ không có mục thừa và mục nào cũng có lý do', () {
    final found = unpinned('.');
    expect(allowed.keys.where((k) => !found.containsKey(k)), isEmpty, reason: 'Tệp đã ghim đồng hồ, đã đổi tên hoặc không còn chụp màn đọc giờ: xóa khỏi allowed');
    expect(allowed.values.where((v) => v.trim().length < 20), isEmpty);
  });
}
