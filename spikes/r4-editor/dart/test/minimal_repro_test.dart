import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:yjs_dart/yjs_dart.dart';

/// Ca nhỏ nhất: hai máy chỉ dùng MỘT văn bản gốc, sửa đồng thời rồi đổi phần còn thiếu.
void main() {
  Doc peer(int id) => Doc(DocOpts(clientID: id));
  void sync(Doc a, Doc b) {
    final ab = encodeStateAsUpdate(a, encodeStateVector(b));
    final ba = encodeStateAsUpdate(b, encodeStateVector(a));
    applyUpdate(b, ab);
    applyUpdate(a, ba);
  }

  String run(void Function(YText a, YText b) edit) {
    final a = peer(1), b = peer(2);
    // Khai báo kiểu gốc ở CẢ HAI máy trước khi nhận gì (xem ca "nhận trước, khai báo sau").
    a.getText('t');
    b.getText('t');
    a.getText('t')!.insert(0, 'xin chao ban');
    sync(a, b);
    edit(a.getText('t')!, b.getText('t')!);
    sync(a, b);
    return '${a.getText('t')}|${b.getText('t')}';
  }

  void report(String name, void Function(YText a, YText b) edit) {
    test(name, () {
      String result;
      try {
        result = run(edit);
      } catch (e) {
        result = 'NÉM $e';
      }
      print('$name => $result');
    });
  }

  report('chèn đồng thời hai chỗ', (a, b) {
    a.insert(0, 'A ');
    b.insert(b.toString().length, ' B');
  });
  report('chèn đồng thời cùng chỗ', (a, b) {
    a.insert(3, 'AA');
    b.insert(3, 'BB');
  });
  report('xóa và chèn chồng nhau', (a, b) {
    a.delete(2, 5);
    b.insert(4, 'BB');
  });
  report('xóa chồng nhau', (a, b) {
    a.delete(2, 5);
    b.delete(4, 5);
  });

  test('nhận trước, khai báo kiểu gốc sau', () {
    final a = peer(1), b = peer(2);
    a.getText('t')!.insert(0, 'xin chao');
    applyUpdate(b, encodeStateAsUpdate(a));
    String result;
    try {
      result = '${b.getText('t')}';
    } catch (e) {
      result = 'NÉM $e';
    }
    print('nhận trước, khai báo sau => $result');
  });

  // Cho thư viện thêm cơ hội: đổi TOÀN BỘ trạng thái, và chỉ chuyển bản cập nhật tăng dần (đúng thứ tự, không lặp).
  test('đổi toàn bộ trạng thái', () {
    final a = peer(1), b = peer(2);
    a.getText('t');
    b.getText('t');
    a.getText('t')!.insert(0, 'xin chao ban');
    applyUpdate(b, encodeStateAsUpdate(a));
    a.getText('t')!.insert(3, 'AA');
    b.getText('t')!.insert(3, 'BB');
    String result;
    try {
      final ua = encodeStateAsUpdate(a), ub = encodeStateAsUpdate(b);
      applyUpdate(b, ua);
      applyUpdate(a, ub);
      result = '${a.getText('t')}|${b.getText('t')}';
    } catch (e) {
      result = 'NÉM $e';
    }
    print('đổi toàn bộ trạng thái => $result');
  });
  test('chỉ bản cập nhật tăng dần', () {
    final a = peer(1), b = peer(2);
    a.getText('t');
    b.getText('t');
    final fromA = <Uint8List>[], fromB = <Uint8List>[];
    a.on('update', (Uint8List u, Object? origin, Object? d, Object? tr) {
      if (origin != 'remote') fromA.add(u);
    });
    b.on('update', (Uint8List u, Object? origin, Object? d, Object? tr) {
      if (origin != 'remote') fromB.add(u);
    });
    String result;
    try {
      a.getText('t')!.insert(0, 'xin chao ban');
      for (final u in fromA) {
        applyUpdate(b, u, 'remote');
      }
      fromA.clear();
      a.getText('t')!.insert(3, 'AA');
      b.getText('t')!.insert(3, 'BB');
      for (final u in fromA) {
        applyUpdate(b, u, 'remote');
      }
      for (final u in fromB) {
        applyUpdate(a, u, 'remote');
      }
      result = '${a.getText('t')}|${b.getText('t')}';
    } catch (e) {
      result = 'NÉM $e';
    }
    print('chỉ bản cập nhật tăng dần => $result');
  });
}
