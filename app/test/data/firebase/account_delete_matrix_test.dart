import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/sync/account_deletion.dart';
import 'package:flutter_test/flutter_test.dart';

/// `firebase/permissions.json` mục `accountDelete` là nguồn chung của Rules (xóa `p_<uid>` khi có cờ) và app: tên cờ, các bộ sưu tập, cỡ lô.
void main() {
  final a = (jsonDecode(File('../firebase/permissions.json').readAsStringSync()) as Map<String, dynamic>)['accountDelete'] as Map<String, dynamic>;

  test('tên cờ, tên đánh dấu đã dọn, danh sách bộ sưu tập và cỡ lô của app khớp tệp ma trận', () {
    expect(AccountDeletionService.flagField, a['flagField']);
    expect(AccountDeletionService.dataClearedField, a['dataClearedField']);
    expect(AccountDeletionService.collections, (a['collections'] as List).cast<String>());
    expect(AccountDeletionService.defaultBatchSize, a['batchSize']);
  });
}
