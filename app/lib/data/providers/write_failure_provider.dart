import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lần ghi vào máy gần nhất hỏng mà không màn nào bắt (xem `AnnouncingReporter`); `WorkspaceNoticeHost` nghe để báo.
class WriteFailureNotifier extends Notifier<({int count, Object? error})> {
  @override
  ({int count, Object? error}) build() => (count: 0, error: null);

  void report(Object error) => state = (count: state.count + 1, error: error);
}

final writeFailureProvider = NotifierProvider<WriteFailureNotifier, ({int count, Object? error})>(WriteFailureNotifier.new);
