import 'dart:async';

import 'package:best_note/data/fake/in_memory_doc_store.dart';

import '../../flutter_test_config.dart' as base;
import '../../support/rules_check.dart';

/// Q393: mọi kho trong bộ nhớ ở thư mục này kiểm như Rules. Bài cố ý dựng dữ liệu sai dùng `InMemoryDocStore(checked: false)`.
Future<void> testExecutable(FutureOr<void> Function() testMain) => base.testExecutable(() {
      InMemoryDocStore.defaultCheck = RulesCheck.load().check;
      return testMain();
    });
