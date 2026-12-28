/// Vai trò trong không gian làm việc (docs/ARCHITECTURE.md mục 4).
enum WorkspaceRole {
  owner,
  admin,
  editor,
  commenter,
  viewer;

  /// Vai máy chủ ghi. Vai do bản app MỚI HƠN thêm vào thì tính là quyền thấp nhất (Q388): không đoán quyền cao hơn, cũng không làm không gian
  /// biến mất. Không phải chữ thì `null`: dữ liệu hỏng. Quyền ghi thật vẫn do Rules quyết.
  static WorkspaceRole? fromCloud(Object? raw) => raw is String ? values.asNameMap()[raw] ?? viewer : null;
}
