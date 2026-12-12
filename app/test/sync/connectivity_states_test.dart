import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/sync/connectivity_states.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:best_note/l10n/flows_l10n.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

OfflineAction act(String id) => offlineActions.firstWhere((a) => a.id == id);

/// SCR-SYNC-NEEDNET, SCR-SYNC-LOADING, SCR-SYNC-OFFLINE: logic thuần.
void main() {
  group('danh mục thao tác', () {
    test('có cả thao tác cần mạng và làm được ngay; mã không trùng', () {
      expect(offlineActions.where((a) => a.need == NetNeed.needsNetwork), isNotEmpty);
      expect(offlineActions.where((a) => a.need == NetNeed.immediate), isNotEmpty);
      expect({for (final a in offlineActions) a.id}.length, offlineActions.length);
    });
    test('đúng các thao tác của thiết kế: cần mạng (7) và làm được ngay (5)', () {
      expect(offlineActions.where((a) => a.need == NetNeed.needsNetwork).map((a) => a.id), unorderedEquals(['ws-create', 'ws-delete', 'invite', 'invite-link', 'search-remote', 'gcal', 'delete-account']));
      expect(offlineActions.where((a) => a.need == NetNeed.immediate).map((a) => a.id), unorderedEquals(['read', 'edit', 'event', 'comment', 'trash-restore']));
    });
    test('mỗi thao tác có nhãn và động từ để ghép câu "Cần mạng để …"', () {
      for (final a in offlineActions) {
        expect(vi.offlineActionLabel(a), isNotEmpty);
        expect(vi.offlineActionVerb(a), isNotEmpty);
      }
    });
    test('quyền tối thiểu: xóa không gian = chủ sở hữu; mời = quản trị viên; sửa = người chỉnh sửa; bình luận = người bình luận', () {
      expect(act('ws-delete').minRole, WorkspaceRole.owner);
      expect(act('invite').minRole, WorkspaceRole.admin);
      expect(act('invite-link').minRole, WorkspaceRole.admin);
      expect(act('edit').minRole, WorkspaceRole.editor);
      expect(act('trash-restore').minRole, WorkspaceRole.editor);
      expect(act('comment').minRole, WorkspaceRole.commenter);
      expect(act('read').minRole, WorkspaceRole.viewer);
    });
  });

  group('gateAction: báo về quyền trước, rồi mới về mạng', () {
    test('có mạng: mọi thao tác trong quyền đều được', () {
      for (final a in offlineActions) {
        expect(gateAction(a, WorkspaceRole.owner, offline: false), GateReason.allowed, reason: a.id);
      }
    });
    test('ngoại tuyến: thao tác cần mạng → needsNetwork; thao tác làm được ngay → allowed', () {
      expect(gateAction(act('ws-create'), WorkspaceRole.owner, offline: true), GateReason.needsNetwork);
      expect(gateAction(act('gcal'), WorkspaceRole.viewer, offline: true), GateReason.needsNetwork);
      expect(gateAction(act('edit'), WorkspaceRole.editor, offline: true), GateReason.allowed);
      expect(gateAction(act('read'), WorkspaceRole.viewer, offline: true), GateReason.allowed);
    });
    test('thiếu quyền thì báo thiếu quyền, kể cả khi ngoại tuyến và thao tác cần mạng (không báo về mạng)', () {
      expect(gateAction(act('ws-delete'), WorkspaceRole.editor, offline: true), GateReason.noPermission);
      expect(gateAction(act('invite'), WorkspaceRole.commenter, offline: true), GateReason.noPermission);
      expect(gateAction(act('invite'), WorkspaceRole.commenter, offline: false), GateReason.noPermission);
      expect(gateAction(act('edit'), WorkspaceRole.viewer, offline: true), GateReason.noPermission);
    });
    test('người xem ngoại tuyến vẫn đọc được dữ liệu đã tải; không sửa/bình luận được', () {
      expect(gateAction(act('read'), WorkspaceRole.viewer, offline: true), GateReason.allowed);
      expect(gateAction(act('comment'), WorkspaceRole.viewer, offline: true), GateReason.noPermission);
      expect(gateAction(act('event'), WorkspaceRole.viewer, offline: true), GateReason.noPermission);
    });
    test('quyền cao hơn mức tối thiểu vẫn được', () {
      expect(gateAction(act('edit'), WorkspaceRole.owner, offline: true), GateReason.allowed);
      expect(gateAction(act('invite'), WorkspaceRole.owner, offline: false), GateReason.allowed);
    });
  });

  group('loadPhase (khung chờ khi mở app)', () {
    test('lần đầu: chưa có dữ liệu trên máy và đang tải → firstLaunch (khung xương + giải thích)', () => expect(loadPhase(hasCache: false, loading: true, offline: false), LoadPhase.firstLaunch));
    test('đã có dữ liệu đã lưu: hiện ngay, mạng cập nhật sau → cachedUpdating', () => expect(loadPhase(hasCache: true, loading: true, offline: false), LoadPhase.cachedUpdating));
    test('đã có dữ liệu và ngoại tuyến: hiện dữ liệu đã lưu, không chờ mạng → cachedOffline', () {
      expect(loadPhase(hasCache: true, loading: true, offline: true), LoadPhase.cachedOffline);
      expect(loadPhase(hasCache: true, loading: false, offline: true), LoadPhase.cachedOffline);
    });
    test('có dữ liệu, không tải, có mạng → ready', () => expect(loadPhase(hasCache: true, loading: false, offline: false), LoadPhase.ready));
    test('lỗi mà chưa có dữ liệu → error; lỗi nhưng đã có dữ liệu thì vẫn hiện dữ liệu', () {
      expect(loadPhase(hasCache: false, loading: false, offline: false, error: true), LoadPhase.error);
      expect(loadPhase(hasCache: true, loading: false, offline: false, error: true), LoadPhase.ready);
    });
    test('chưa có dữ liệu, không tải, không lỗi (danh sách rỗng thật) → ready', () => expect(loadPhase(hasCache: false, loading: false, offline: false), LoadPhase.ready));
    test('lần đầu mà ngoại tuyến: vẫn khung xương nếu còn tải; hết tải thì ready (rỗng)', () {
      expect(loadPhase(hasCache: false, loading: true, offline: true), LoadPhase.firstLaunch);
    });
  });

  group('bannerKind', () {
    test('ngoại tuyến → offline (dù đang đồng bộ hay không)', () {
      expect(bannerKind(offline: true, syncing: false), BannerKind.offline);
      expect(bannerKind(offline: true, syncing: true), BannerKind.offline);
    });
    test('có mạng và đang cập nhật → updating ("Đã có mạng — đang cập nhật…")', () => expect(bannerKind(offline: false, syncing: true), BannerKind.updating));
    test('có mạng, không đồng bộ → none', () => expect(bannerKind(offline: false, syncing: false), BannerKind.none));
  });
}
