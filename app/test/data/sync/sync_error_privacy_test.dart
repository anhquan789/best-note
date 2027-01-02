import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q166: bản release không in/hiển thị uid hay đường dẫn đầy đủ; bản debug giữ nguyên để chẩn đoán.
void main() {
  const uid = 'Xk3j9QmZ2LpR7vN1aB5cD8eF0gH4';
  final denied = DocPermissionDenied(op: 'get', path: 'workspaces/p_$uid');

  group('describeSyncError', () {
    test('redact: giữ kiểu lỗi và thao tác, cắt uid', () {
      final s = describeSyncError(denied, redact: true);
      expect(s, contains('DocPermissionDenied'));
      expect(s, contains('get'));
      expect(s, contains('workspaces/p_…'));
      expect(s, isNot(contains(uid)));
    });

    test('không redact: giữ nguyên đường dẫn đầy đủ (debug)', () {
      expect(describeSyncError(denied, redact: false), contains('workspaces/p_$uid'));
    });

    test('redact: cắt mã dài có chữ số và email trong thông điệp, không đụng tên kiểu lỗi dài', () {
      final s = describeSyncError(StateError('lỗi users/$uid/notes/0f8fad5b-d9cb-469f-a165-70867728950e của quan@example.com'), redact: true);
      expect(s, contains('StateError'));
      expect(s, isNot(contains(uid)));
      expect(s, isNot(contains('0f8fad5b')));
      expect(s, isNot(contains('quan@example.com')));
      expect(describeSyncError(const FormatException('FirebaseAuthMultiFactorException'), redact: true), contains('FirebaseAuthMultiFactorException'));
    });

    test('mặc định theo chế độ build: test chạy ở debug nên không cắt', () {
      expect(describeSyncError(denied), contains(uid));
    });
  });

  group('syncErrorLogLine', () {
    test('release: không in gì', () {
      expect(syncErrorLogLine(denied, release: true), isNull);
    });

    test('debug: in đầy đủ để người chạy flutter run thấy nguyên nhân', () {
      final s = syncErrorLogLine(denied, release: false)!;
      expect(s, startsWith('[sync] sync error: '));
      expect(s, contains(uid));
    });
  });
}
