import 'dart:ui' show Locale;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/workspace/danger_policy.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

Member m(String id, String name, WorkspaceRole r) => Member(id: id, name: name, initial: name.substring(0, 1), colorIndex: 0, role: r);

final t0 = DateTime.utc(2026, 12, 5, 9);

/// SCR-WS-DELETE, SCR-WS-TRANSFER-CONFIRM, SCR-WS-LEAVE: quy tắc thuần.
void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));
  group('xóa không gian: hoàn tác trong thời hạn', () {
    test('lên lịch: hạn hoàn tác là 7 ngày sau (UTC)', () {
      final p = scheduleDeletion(t0);
      expect(p.requestedAtUtc, t0);
      expect(p.undoUntilUtc, t0.add(const Duration(days: 7)));
    });
    test('thời hạn tùy chỉnh và giờ địa phương vẫn quy về UTC', () {
      final p = scheduleDeletion(DateTime(2026, 12, 5, 16), window: const Duration(days: 1));
      expect(p.undoUntilUtc.isUtc, isTrue);
      expect(p.undoUntilUtc.difference(p.requestedAtUtc), const Duration(days: 1));
    });
    test('còn hoàn tác được trước hạn, hết ngay đúng hạn và sau hạn', () {
      final p = scheduleDeletion(t0);
      expect(canUndoDeletion(p, t0), isTrue);
      expect(canUndoDeletion(p, p.undoUntilUtc.subtract(const Duration(milliseconds: 1))), isTrue);
      expect(canUndoDeletion(p, p.undoUntilUtc), isFalse);
      expect(canUndoDeletion(p, p.undoUntilUtc.add(const Duration(days: 1))), isFalse);
    });
    test('đến hạn thì xóa thật, trước hạn thì chưa', () {
      final p = scheduleDeletion(t0);
      expect(purgeDue(p, p.undoUntilUtc.subtract(const Duration(seconds: 1))), isFalse);
      expect(purgeDue(p, p.undoUntilUtc), isTrue);
    });
    test('không bao giờ vừa hoàn tác được vừa xóa thật', () {
      final p = scheduleDeletion(t0);
      for (var h = 0; h <= 24 * 9; h += 6) {
        final now = t0.add(Duration(hours: h));
        expect(canUndoDeletion(p, now) && purgeDue(p, now), isFalse, reason: '$h giờ');
        expect(canUndoDeletion(p, now) || purgeDue(p, now), isTrue, reason: '$h giờ');
      }
    });
    test('thời gian còn lại không âm; nhãn theo ngày, giờ, phút', () {
      final p = scheduleDeletion(t0);
      expect(undoRemaining(p, t0.add(const Duration(days: 10))), Duration.zero);
      expect(vi.undoRemainingText(const Duration(days: 6, hours: 23)), 'còn 6 ngày');
      expect(vi.undoRemainingText(const Duration(hours: 5, minutes: 30)), 'còn 5 giờ');
      expect(vi.undoRemainingText(const Duration(minutes: 12)), 'còn 12 phút');
      expect(vi.undoRemainingText(const Duration(seconds: 30)), 'sắp hết hạn');
      expect(vi.undoRemainingText(Duration.zero), 'sắp hết hạn');
    });
    test('không gian đang chờ xóa: có cờ và bị loại khỏi nơi chuyển sang được', () {
      final ok = WorkspaceSummary(id: 'a', name: 'A', initial: 'A', colorIndex: 0, role: WorkspaceRole.owner);
      final pending = ok.copyWith(deletionUndoUntilUtc: t0.add(const Duration(days: 7)));
      expect(ok.pendingDeletion, isFalse);
      expect(pending.pendingDeletion, isTrue);
      expect(switchable([ok, pending]).map((w) => w.id), ['a'], reason: 'chỉ còn một nơi vì nơi chờ xóa bị bỏ');
      expect(pending.copyWith(clearDeletion: true).pendingDeletion, isFalse);
    });
  });

  group('giữ để xác nhận chuyển quyền', () {
    test('tiến độ từ 0 đến 1 và không vượt', () {
      expect(holdProgress(Duration.zero), 0);
      expect(holdProgress(const Duration(milliseconds: 750)), closeTo(0.5, 1e-9));
      expect(holdProgress(const Duration(milliseconds: 1500)), 1);
      expect(holdProgress(const Duration(seconds: 9)), 1);
      expect(holdProgress(const Duration(milliseconds: -5)), 0);
    });
    test('chỉ hoàn tất khi giữ đủ 1,5 giây; thả sớm thì không', () {
      expect(holdCompleted(const Duration(milliseconds: 1499)), isFalse);
      expect(holdCompleted(const Duration(milliseconds: 1500)), isTrue);
      expect(holdCompleted(Duration.zero), isFalse);
    });
  });

  group('rời không gian', () {
    final all = [m('o', 'Quân', WorkspaceRole.owner), m('a', 'An', WorkspaceRole.admin), m('e', 'Bình', WorkspaceRole.editor)];
    test('thành viên thường rời được ngay', () {
      expect(leaveBlockFor(all, 'e'), LeaveBlock.none);
      expect(leaveBlockFor(all, 'a'), LeaveBlock.none);
    });
    test('chủ sở hữu phải chuyển quyền trước', () => expect(leaveBlockFor(all, 'o'), LeaveBlock.ownerMustTransfer));
    test('chủ sở hữu là người duy nhất: chỉ có thể xóa', () => expect(leaveBlockFor([m('o', 'Quân', WorkspaceRole.owner)], 'o'), LeaveBlock.onlyMember));
    test('đã không còn là thành viên', () => expect(leaveBlockFor(all, 'x'), LeaveBlock.notMember));
  });

  group('người nhận quyền chủ sở hữu', () {
    final all = [m('e', 'Đặng', WorkspaceRole.editor), m('o', 'Quân', WorkspaceRole.owner), m('v', 'Hà', WorkspaceRole.viewer), m('a', 'Bình', WorkspaceRole.admin), m('e2', 'An', WorkspaceRole.editor)];
    test('mọi người trừ mình; vai trò mạnh trước, cùng vai trò theo tên bỏ dấu', () {
      expect(transferCandidates(all, 'o').map((x) => x.id).toList(), ['a', 'e2', 'e', 'v']);
    });
    test('không có ai khác: danh sách rỗng', () => expect(transferCandidates([m('o', 'Quân', WorkspaceRole.owner)], 'o'), isEmpty));
    test('không đổi danh sách gốc', () {
      final before = all.map((x) => x.id).toList();
      transferCandidates(all, 'o');
      expect(all.map((x) => x.id).toList(), before);
    });
    test('người nhận hợp lệ: đang là thành viên và khác mình', () {
      expect(isValidTransferTarget(all, 'o', 'a'), isTrue);
      expect(isValidTransferTarget(all, 'o', 'o'), isFalse);
      expect(isValidTransferTarget(all, 'o', 'đã-bị-gỡ'), isFalse);
    });
    test('chỉ chủ sở hữu dùng được xóa và chuyển quyền', () {
      expect(canUseDanger(WorkspaceRole.owner), isTrue);
      for (final r in WorkspaceRole.values.where((r) => r != WorkspaceRole.owner)) {
        expect(canUseDanger(r), isFalse, reason: '$r');
      }
    });
  });
}
