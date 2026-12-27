import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Chạy [op] trên notifier của [provider] sau khi trang gọi nó có thể đã đóng (nút Hoàn tác trên thông báo): provider tự hủy
/// thì được dựng lại, giữ sống và chờ nạp xong rồi mới thao tác.
Future<T> withLoaded<N extends AsyncNotifier<D>, D, T>(ProviderContainer container, AsyncNotifierProvider<N, D> provider, Future<T> Function(N notifier) op) async {
  final hold = container.listen(provider, (_, _) {});
  try {
    await container.read(provider.future);
    return await op(container.read(provider.notifier));
  } finally {
    hold.close();
  }
}
