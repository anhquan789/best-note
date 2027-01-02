import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/plans/plans.dart';
import 'package:flutter_test/flutter_test.dart';

PlanLimits lim({int ws = 3, int m = 10, int gb = 1}) => PlanLimits(workspaces: ws, members: m, storageBytes: gb * bytesPerGb, historyDays: 30);

/// SCR-PLAN-CURRENT / SCR-PLAN-LIMIT / SCR-PLAN-UPGRADE: mô hình gói và giới hạn.
void main() {
  group('danh mục gói', () {
    test('gói Team cao hơn gói Miễn phí ở mọi giới hạn; số liệu còn là minh họa', () {
      final f = planLimits(PlanId.free), t = planLimits(PlanId.team);
      expect(t.members, greaterThan(f.members));
      expect(t.storageBytes, greaterThan(f.storageBytes));
      expect(t.workspaces, greaterThan(f.workspaces));
      expect(t.historyDays, greaterThan(f.historyDays));
      expect(planFiguresFinal, isFalse);
    });
    test('mọi giới hạn dương', () {
      for (final id in PlanId.values) {
        final l = planLimits(id);
        expect([l.workspaces, l.members, l.storageBytes, l.historyDays].every((v) => v > 0), isTrue, reason: id.name);
      }
    });
    test('usedOf / limitOf đúng loại', () {
      const u = PlanUsage(workspaces: 2, members: 7, storageBytes: 123);
      final l = lim();
      expect([for (final k in LimitKind.values) usedOf(u, k)], [2, 7, 123]);
      expect([for (final k in LimitKind.values) limitOf(l, k)], [3, 10, bytesPerGb]);
    });
  });

  group('mức độ gần giới hạn', () {
    test('ok dưới 80%, near từ 80%, full đúng giới hạn, over vượt', () {
      expect(levelFor(7, 10), LimitLevel.ok);
      expect(levelFor(8, 10), LimitLevel.near);
      expect(levelFor(9, 10), LimitLevel.near);
      expect(levelFor(10, 10), LimitLevel.full);
      expect(levelFor(11, 10), LimitLevel.over);
    });
    test('mốc 80% của giới hạn nhỏ: 3 không gian → 2/3 ok, 3/3 full', () {
      expect(levelFor(0, 3), LimitLevel.ok);
      expect(levelFor(2, 3), LimitLevel.ok);
      expect(levelFor(3, 3), LimitLevel.full);
    });
    test('giới hạn 0 hoặc âm: coi là đã đầy (không chia cho 0)', () {
      expect(levelFor(0, 0), LimitLevel.full);
      expect(levelFor(1, 0), LimitLevel.over);
    });
  });

  group('thêm mới ở mốc −1 / đúng / +1 cho từng loại', () {
    final l = lim();
    test('thành viên: 9/10 thêm 1 được; 10/10 không; 11/10 không', () {
      expect(canAdd(LimitKind.members, const PlanUsage(members: 9), l), isTrue);
      expect(canAdd(LimitKind.members, const PlanUsage(members: 10), l), isFalse);
      expect(canAdd(LimitKind.members, const PlanUsage(members: 11), l), isFalse);
    });
    test('không gian: 2/3 thêm 1 được; 3/3 không; 4/3 không', () {
      expect(canAdd(LimitKind.workspaces, const PlanUsage(workspaces: 2), l), isTrue);
      expect(canAdd(LimitKind.workspaces, const PlanUsage(workspaces: 3), l), isFalse);
      expect(canAdd(LimitKind.workspaces, const PlanUsage(workspaces: 4), l), isFalse);
    });
    test('dung lượng: còn đúng 1 byte thì thêm 1 byte được, 2 byte không; đầy thì không', () {
      final u = PlanUsage(storageBytes: bytesPerGb - 1);
      expect(canAdd(LimitKind.storage, u, l), isTrue);
      expect(canAdd(LimitKind.storage, u, l, by: 2), isFalse);
      expect(canAdd(LimitKind.storage, PlanUsage(storageBytes: bytesPerGb), l), isFalse);
      expect(canAdd(LimitKind.storage, PlanUsage(storageBytes: bytesPerGb + 1), l), isFalse);
    });
    test('thêm nhiều: 8/10 thêm 2 được, thêm 3 không; thêm 0 luôn được khi chưa vượt', () {
      expect(canAdd(LimitKind.members, const PlanUsage(members: 8), l, by: 2), isTrue);
      expect(canAdd(LimitKind.members, const PlanUsage(members: 8), l, by: 3), isFalse);
      expect(canAdd(LimitKind.members, const PlanUsage(members: 10), l, by: 0), isTrue);
    });
    test('mỗi loại độc lập: đầy thành viên không chặn thêm không gian', () {
      const u = PlanUsage(members: 10, workspaces: 1);
      expect(canAdd(LimitKind.workspaces, u, l), isTrue);
      expect(canAdd(LimitKind.members, u, l), isFalse);
    });
  });

  group('vượt giới hạn và hạ gói', () {
    final team = planLimits(PlanId.team), free = planLimits(PlanId.free);
    test('overLimitKinds liệt kê đúng các loại vượt, không liệt kê loại đúng giới hạn', () {
      final u = PlanUsage(workspaces: free.workspaces, members: free.members + 1, storageBytes: free.storageBytes + 1);
      expect(overLimitKinds(u, free), [LimitKind.members, LimitKind.storage]);
      expect(overLimitKinds(const PlanUsage(), free), isEmpty);
    });
    test('đọc, sửa, bình luận, xuất, khôi phục luôn được dù vượt mọi giới hạn', () {
      final u = PlanUsage(workspaces: 99, members: 99, storageBytes: 99 * bytesPerGb);
      for (final a in [PlanAction.read, PlanAction.edit, PlanAction.comment, PlanAction.export, PlanAction.restoreVersion]) {
        expect(actionAllowed(a, u, free), isTrue, reason: a.name);
      }
    });
    test('thêm mới bị chặn khi chạm hoặc vượt giới hạn của đúng loại đó', () {
      final full = PlanUsage(members: free.members, workspaces: 1, storageBytes: 10);
      expect(actionAllowed(PlanAction.inviteMember, full, free), isFalse);
      expect(actionAllowed(PlanAction.createWorkspace, full, free), isTrue);
      expect(actionAllowed(PlanAction.uploadFile, full, free, uploadBytes: 100), isTrue);
      final stoFull = PlanUsage(storageBytes: free.storageBytes - 5);
      expect(actionAllowed(PlanAction.uploadFile, stoFull, free, uploadBytes: 5), isTrue);
      expect(actionAllowed(PlanAction.uploadFile, stoFull, free, uploadBytes: 6), isFalse);
      expect(actionAllowed(PlanAction.createWorkspace, PlanUsage(workspaces: free.workspaces), free), isFalse);
    });
    test('hạ gói Team → Miễn phí: không xóa dữ liệu, chỉ báo loại đang vượt', () {
      final u = PlanUsage(members: 12, workspaces: 2, storageBytes: 2 * bytesPerGb);
      final r = downgrade(PlanId.team, PlanId.free, u);
      expect(r.deletesData, isFalse);
      expect(r.overKinds, [LimitKind.members, LimitKind.storage]);
    });
    test('hạ gói khi mức dùng vẫn vừa: không loại nào vượt; nâng gói: không vượt', () {
      expect(downgrade(PlanId.team, PlanId.free, const PlanUsage(members: 3)).overKinds, isEmpty);
      final up = downgrade(PlanId.free, PlanId.team, PlanUsage(members: free.members + 5));
      expect(up.overKinds, isEmpty);
      expect(up.deletesData, isFalse);
      expect(planLimits(PlanId.team).members, greaterThan(free.members + 5), reason: 'Team còn chỗ cho mức dùng này');
      expect(team.members, greaterThan(0));
    });
  });

  group('quyền xem và quản lý gói', () {
    test('chỉ Chủ sở hữu mua/quản lý', () => expect([for (final r in WorkspaceRole.values) canManagePlan(r)], [true, false, false, false, false]));
    test('Chủ sở hữu và Quản trị viên thấy mức dùng', () => expect([for (final r in WorkspaceRole.values) canSeeUsage(r)], [true, true, false, false, false]));
  });

  group('mục tạo khi ngoại tuyến vượt giới hạn lúc đồng bộ', () {
    test('đếm đúng số mục vượt (không âm), không mất mục nào', () {
      expect(offlineOverflow(pendingCreates: 5, used: 8, limit: 10), 3);
      expect(offlineOverflow(pendingCreates: 2, used: 8, limit: 10), 0);
      expect(offlineOverflow(pendingCreates: 1, used: 10, limit: 10), 1);
      expect(offlineOverflow(pendingCreates: 0, used: 12, limit: 10), 0);
      expect(offlineOverflow(pendingCreates: 3, used: 20, limit: 10), 3, reason: 'đã vượt sẵn: mọi mục mới đều vượt, nhưng không quá số mục chờ');
    });
  });
}
