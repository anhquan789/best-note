import 'package:drift/drift.dart';

import '../../../core/models/workspace_role.dart';
import '../../models/member.dart';
import '../app_database.dart';

class MembersDao {
  MembersDao(this._db);
  final AppDatabase _db;

  /// Thêm hoặc ghi đè theo id. `online` không được lưu (hiện diện chỉ có trong phiên).
  Future<void> upsert(Member m) => _db.into(_db.memberRows).insertOnConflictUpdate(MemberRowsCompanion.insert(id: m.id, name: m.name, initial: m.initial, colorIndex: Value(m.colorIndex), email: Value(m.email), role: m.role.index));

  /// Chủ sở hữu → người xem, cùng vai trò thì theo tên.
  Future<List<Member>> all() async {
    final rows = await (_db.select(_db.memberRows)..orderBy([(t) => OrderingTerm.asc(t.role), (t) => OrderingTerm.asc(t.name)])).get();
    return [for (final r in rows) Member(id: r.id, name: r.name, initial: r.initial, colorIndex: r.colorIndex, email: r.email, role: r.role >= 0 && r.role < WorkspaceRole.values.length ? WorkspaceRole.values[r.role] : WorkspaceRole.viewer)];
  }

  Future<void> setRole(String id, WorkspaceRole role) => (_db.update(_db.memberRows)..where((t) => t.id.equals(id))).write(MemberRowsCompanion(role: Value(role.index)));

  /// Đổi tên hiển thị và chữ cái đầu; trả số dòng đã đổi (0 nếu không có người đó).
  Future<int> setName(String id, String name, String initial) => (_db.update(_db.memberRows)..where((t) => t.id.equals(id))).write(MemberRowsCompanion(name: Value(name), initial: Value(initial)));

  Future<int> delete(String id) => (_db.delete(_db.memberRows)..where((t) => t.id.equals(id))).go();
}
