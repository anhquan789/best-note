import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake/fake_workspace_admin_repository.dart';
import '../repositories/workspace_admin_repository.dart';
import '../workspace/workspace_policy.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO M1) nên null → giao diện báo "chưa khả dụng".
final workspaceAdminRepositoryProvider = Provider<WorkspaceAdminRepository?>((ref) => ref.watch(releaseModeProvider) ? null : FakeWorkspaceAdminRepository());

/// Id không gian đang mở.
class CurrentWorkspaceIdNotifier extends Notifier<String> {
  @override
  String build() => throw UnimplementedError();
  void set(String id) => state = id;
}

final currentWorkspaceIdProvider = NotifierProvider<CurrentWorkspaceIdNotifier, String>(CurrentWorkspaceIdNotifier.new);

class WorkspacesNotifier extends AsyncNotifier<List<WorkspaceSummary>> {
  @override
  Future<List<WorkspaceSummary>> build() => throw UnimplementedError();

  /// Đổi tên/màu không gian đang mở. Lỗi thì giữ nguyên tên cũ.
  Future<void> updateInfo({required String name, required int colorIndex}) => throw UnimplementedError();

  /// Chuyển sang không gian [id]; không vào được nơi đã bị gỡ hay không tồn tại.
  Future<void> switchTo(String id) => throw UnimplementedError();
}

final workspacesProvider = AsyncNotifierProvider<WorkspacesNotifier, List<WorkspaceSummary>>(WorkspacesNotifier.new, retry: (_, _) => null);

/// Không gian đang mở trong danh sách (null khi chưa tải hay không có).
final currentWorkspaceProvider = Provider<WorkspaceSummary?>((ref) => throw UnimplementedError());
