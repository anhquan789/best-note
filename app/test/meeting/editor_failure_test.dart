import 'package:best_note/data/notes/editor_failure.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-EVN-OFFLINE / SCR-EVN-ACCESS: phân loại vì sao không mở được ghi chú.
void main() {
  const denied = DocumentException('không có quyền', noAccess: true);
  const other = DocumentException('lỗi');

  test('không có quyền luôn là noAccess, dù đang ngoại tuyến hay trực tuyến', () {
    expect(classifyEditorFailure(denied, offline: false), EditorFailure.noAccess);
    expect(classifyEditorFailure(denied, offline: true), EditorFailure.noAccess);
  });
  test('ngoại tuyến mà không mở được: chưa tải về máy (không hiện ghi chú trống)', () {
    expect(classifyEditorFailure(other, offline: true), EditorFailure.notDownloaded);
    expect(classifyEditorFailure(Exception('mạng'), offline: true), EditorFailure.notDownloaded);
  });
  test('trực tuyến mà lỗi: lỗi chung', () {
    expect(classifyEditorFailure(other, offline: false), EditorFailure.generic);
    expect(classifyEditorFailure(StateError('x'), offline: false), EditorFailure.generic);
  });
  test('isAccessDenied chỉ đúng với DocumentException noAccess', () {
    expect(isAccessDenied(denied), isTrue);
    expect(isAccessDenied(other), isFalse);
    expect(isAccessDenied(Exception('x')), isFalse);
  });
}
