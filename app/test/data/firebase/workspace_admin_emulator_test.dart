@Tags(['emulator'])
library;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/local/local_workspace_admin_repository.dart';
import 'package:best_note/data/local/local_workspace_store.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/workspace/cloud_workspace_repositories.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import '../../support/emulator_functions_gateway.dart';

/// Q187: kho quản trị của app chạy với Cloud Functions và Security Rules THẬT trên Emulator.
void main() {
  final skip = functionsEmulatorSkipReason;

  CloudWorkspaceAdminRepository admin(String uid, {String? name}) => CloudWorkspaceAdminRepository(
        local: LocalWorkspaceAdminRepository(const LocalWorkspaceStore(null)),
        store: EmulatorDocStore(asUid: uid),
        functions: EmulatorFunctionsGateway(uid: uid, name: name),
        uid: uid,
        wipe: (_) async {},
        now: DateTime.now,
      );
  CloudMembersRepository members(String uid, String wid) => CloudMembersRepository(
        store: EmulatorDocStore(asUid: uid),
        functions: EmulatorFunctionsGateway(uid: uid),
        wid: wid,
        local: _NoMembers(),
      );
  Matcher adminError(WorkspaceAdminError e) => throwsA(isA<WorkspaceAdminException>().having((x) => x.error, 'error', e));

  test('tạo → liệt kê → đổi vai → chuyển quyền → hẹn xóa → hoàn tác → đuổi → rời', () async {
    final run = DateTime.now().microsecondsSinceEpoch;
    final o = 'o$run', e = 'e$run', x = 'x$run';
    final wid = await admin(o, name: 'Lan Anh').create('Nhóm thử');
    // Lời mời thật là lát A4: ở đây thêm thẳng thành viên bằng quyền quản trị của Emulator.
    final root = EmulatorDocStore();
    await root.commit([DocWrite.set('workspaces/$wid', {'memberCount': 3})]);
    for (final uid in [e, x]) {
      await root.commit([
        DocWrite.set('workspaces/$wid/members/$uid', {'role': 'editor'}),
        DocWrite.set('users/$uid/memberships/$wid', {'wid': wid, 'role': 'editor'}),
      ]);
    }

    final mine = await admin(o).loadAll();
    expect([for (final w in mine) (w.id, w.name, w.role)], [(wid, 'Nhóm thử', WorkspaceRole.owner)]);
    expect((await members(o, wid).load()).firstWhere((m) => m.id == o).name, 'Lan Anh');

    await members(o, wid).setRole(e, expected: WorkspaceRole.editor, to: WorkspaceRole.admin);
    await expectLater(members(x, wid).remove(e), throwsA(isA<MemberException>()));
    await expectLater(admin(e).scheduleDelete(wid, typedName: 'Nhóm thử'), adminError(WorkspaceAdminError.forbidden));
    await expectLater(admin(o).leave(wid, wipeLocal: false), adminError(WorkspaceAdminError.ownerMustTransfer));

    await admin(o).transferOwnership(wid, e);
    expect((await admin(e).loadAll()).single.role, WorkspaceRole.owner);

    await expectLater(admin(e).scheduleDelete(wid, typedName: 'sai'), adminError(WorkspaceAdminError.nameMismatch));
    final plan = await admin(e).scheduleDelete(wid, typedName: 'Nhóm thử');
    expect((await admin(o).loadAll()).single.deletionUndoUntilUtc, plan.undoUntilUtc);
    await expectLater(members(e, wid).setRole(x, expected: WorkspaceRole.editor, to: WorkspaceRole.viewer), throwsA(isA<MemberException>()));
    await admin(e).undoDelete(wid);
    expect((await admin(o).loadAll()).single.deletionUndoUntilUtc, isNull);

    // Q190: đổi tên/màu; máy khác thấy ngay. Người không đủ quyền bị từ chối.
    await expectLater(admin(x).updateInfo(wid, name: 'x', colorIndex: 0), adminError(WorkspaceAdminError.forbidden));
    await admin(e).updateInfo(wid, name: 'Tên mới', colorIndex: 5);
    final renamed = (await admin(o).loadAll()).single;
    expect((renamed.name, renamed.colorIndex), ('Tên mới', 5));
    // Đổi tên hiển thị: token mang tên mới rồi mới đồng bộ vào không gian chung.
    await EmulatorFunctionsGateway(uid: o, name: 'Lan Mới').call('syncMemberProfile', const {});
    expect((await members(e, wid).load()).firstWhere((m) => m.id == o).name, 'Lan Mới');

    await members(e, wid).remove(x);
    expect(await admin(x).loadAll(), isEmpty);
    await admin(o).leave(wid, wipeLocal: false);
    expect(await admin(o).loadAll(), isEmpty);
    expect((await members(e, wid).load()).map((m) => m.id), [e]);
  }, skip: skip);
}

class _NoMembers implements MembersRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
