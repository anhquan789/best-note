import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/errors/err_code.dart';
import 'package:best_note/data/errors/redact_route.dart';
import 'package:best_note/data/fake/fake_workspace_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/invite.dart';
import 'package:best_note/data/providers/share_link_providers.dart' show ShareLinkError, ShareLinkException;
import 'package:best_note/data/share/share_links.dart';
import 'package:best_note/data/workspace/cloud_invites.dart';
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_functions_gateway.dart';

final _now = DateTime.utc(2026, 5, 1);
const _token = 'w1.Abc_def-ghiJKLmnopQRStuvwxyz0123456789ABCDE';

void main() {
  late FakeFunctionsGateway fn;
  late InMemoryDocStore store;
  setUp(() {
    fn = FakeFunctionsGateway();
    store = InMemoryDocStore();
  });

  test('mã dán vào: mã trần hoặc liên kết /join/, bỏ khoảng trắng', () {
    expect(inviteCodeFrom('  $_token \n'), _token);
    expect(inviteCodeFrom('https://x.example/join/$_token'), _token);
    expect(inviteCodeFrom('   '), '');
  });

  test('nhật ký không bao giờ chứa mã mời', () {
    for (final location in ['/join/$_token', '/join/${Uri.encodeComponent(_token)}?x=1']) {
      expect(redactRoute(location), isNot(contains('Abc_def')));
      expect(redactRoute(location), startsWith('/join/'));
    }
    expect(redactRoute('/notes/n1'), '/notes/n1');
  });

  group('CloudShareLinkGateway', () {
    CloudShareLinkGateway gw() => CloudShareLinkGateway(store: store, functions: fn, wid: 'w1', now: () => _now);

    test('tạo: gọi createInvite với vai và số ngày; bản ghi chỉ giữ băm của phần bí mật', () async {
      fn.replies['createInvite'] = {'inviteId': 'i1', 'token': _token, 'expiresAt': _now.add(const Duration(days: 7)).millisecondsSinceEpoch};
      final issued = await gw().issue(kind: LinkKind.invite, targetId: 'workspace', role: WorkspaceRole.viewer, ttl: LinkTtl.week.duration);
      expect(fn.calls.single.$2, {'workspaceId': 'w1', 'role': 'viewer', 'expiresInDays': 7});
      expect(issued.token, _token);
      expect(issued.record.id, 'i1');
      expect(issued.record.tokenHash, hashLinkToken(_token.split('.').last));
      expect(issued.record.expiresAtUtc, _now.add(const Duration(days: 7)));
    });

    test('liệt kê từ invites (mới nhất trước) và thu hồi qua revokeInvite', () async {
      await store.commit([
        DocWrite.set('workspaces/w1/invites/a', {'tokenHash': 'aaaa1111', 'role': 'editor', 'createdAt': _now}),
        DocWrite.set('workspaces/w1/invites/b', {'tokenHash': 'bbbb2222', 'role': 'viewer', 'createdAt': _now.add(const Duration(hours: 1)), 'revokedAt': _now}),
      ]);
      final list = await gw().list();
      expect([for (final r in list) (r.id, r.role, r.revokedAtUtc != null)], [('b', WorkspaceRole.viewer, true), ('a', WorkspaceRole.editor, false)]);
      expect(await gw().revoke('a'), isTrue);
      expect(fn.calls.single.$2, {'workspaceId': 'w1', 'inviteId': 'a'});
    });

    test('lỗi hàm → lỗi chia sẻ, không lộ mã', () async {
      for (final (code, message, want) in [
        ('permission-denied', '', ShareLinkError.forbidden),
        ('unavailable', '', ShareLinkError.needsNetwork),
        ('resource-exhausted', '', ShareLinkError.limitReached),
        ('failed-precondition', 'pendingDeletion', ShareLinkError.pendingDeletion),
        ('internal', '', ShareLinkError.failed),
      ]) {
        fn.failure = FunctionsFailure(code, message);
        await expectLater(gw().issue(kind: LinkKind.invite, targetId: 'w', role: WorkspaceRole.editor), throwsA(isA<ShareLinkException>().having((e) => e.error, 'error', want)));
      }
    });
  });

  group('CloudInviteRepository', () {
    var joined = 0;
    CloudInviteRepository repo() => CloudInviteRepository(local: FakeWorkspaceRepository(), functions: fn, onJoined: () async => joined++);
    setUp(() => joined = 0);

    test('xem trước: tên và vai thật, không bịa người mời hay số thành viên', () async {
      fn.replies['previewInvite'] = {'workspaceName': 'Studio', 'role': 'commenter'};
      final inv = await repo().loadInvite(_token, signedIn: true);
      expect((inv.status, inv.workspaceName, inv.role), (InviteStatus.valid, 'Studio', WorkspaceRole.commenter));
      expect((inv.inviterName, inv.memberCount, inv.sentTo), ('', 0, ''));
      expect(fn.calls.single.$2, {'token': _token});
    });

    test('chưa đăng nhập: cần đăng nhập, không gọi hàm', () async {
      expect((await repo().loadInvite(_token, signedIn: false)).status, InviteStatus.needLogin);
      expect(fn.calls, isEmpty);
      fn.failure = const FunctionsFailure('unauthenticated');
      expect((await repo().loadInvite(_token, signedIn: true)).status, InviteStatus.needLogin);
    });

    test('sai, hết hạn, thu hồi: cùng một trạng thái; lỗi khác ném thông báo không chứa mã', () async {
      fn.failure = const FunctionsFailure('not-found', 'x');
      expect((await repo().loadInvite(_token, signedIn: true)).status, InviteStatus.notFound);
      for (final (code, want) in [('unavailable', ErrCode.serverUnreachable), ('resource-exhausted', ErrCode.inviteJoinBlocked), ('internal', ErrCode.actionFailed)]) {
        fn.failure = FunctionsFailure(code, _token);
        await expectLater(repo().loadInvite(_token, signedIn: true), throwsA(isA<WorkspaceException>().having((e) => e.message, 'm', want.msg)));
      }
    });

    test('nhận: gọi acceptInvite rồi kéo không gian về; lỗi thì không kéo', () async {
      await repo().acceptInvite(_token);
      expect(fn.calls.single.$1, 'acceptInvite');
      expect(joined, 1);
      for (final (code, want) in [('not-found', ErrCode.inviteInvalid), ('resource-exhausted', ErrCode.inviteJoinBlocked), ('unavailable', ErrCode.serverUnreachable)]) {
        fn.failure = FunctionsFailure(code);
        await expectLater(repo().acceptInvite(_token), throwsA(isA<WorkspaceException>().having((e) => e.message, 'm', want.msg)));
      }
      expect(joined, 1);
    });
  });
}
