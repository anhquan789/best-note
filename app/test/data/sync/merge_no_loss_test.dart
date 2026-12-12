import 'dart:convert';
import 'dart:math';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/data/sync/three_way_merge.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q60: vì tự gộp gửi lên không hỏi người dùng, chứng minh bằng test ngẫu nhiên (hạt giống cố định) rằng gộp ba bên không mất chữ.
/// Mỗi ca: bản gốc ngẫu nhiên; bản máy và bản máy chủ sinh từ các phép sửa, xóa, thêm, đổi thứ tự khối và đổi tiêu đề.
/// Ca thất bại in hạt giống (`seed=N`) để dựng lại bằng `_Case(N)`.
const _pureCases = 800;
const _engineCases = 200;

class _Case {
  _Case(this.seed) {
    final r = Random(seed * 7919 + 13);
    final n = 1 + r.nextInt(6);
    base = [
      for (var i = 0; i < n; i++)
        DocBlock(
          id: 'b$i',
          kind: DocBlockKind.values[r.nextInt(3)],
          text: 'b$i@0',
          done: r.nextBool(),
        ),
    ];
    mine = _derive(r, 'm');
    theirs = _derive(r, 't');
    baseTitle = 'Tiêu đề gốc';
    mineTitle = r.nextInt(5) == 0 ? 'Tiêu đề của tôi' : baseTitle;
    theirsTitle = r.nextInt(5) == 0
        ? (r.nextBool() ? 'Tiêu đề của tôi' : 'Tiêu đề của họ')
        : baseTitle;
  }

  final int seed;
  late final List<DocBlock> base, mine, theirs;
  late final String baseTitle, mineTitle, theirsTitle;

  NoteDocument doc(List<DocBlock> blocks, String title) =>
      NoteDocument(id: 'n1', title: title, blocks: blocks, revision: 1);
  NoteDocument get baseDoc => doc(base, baseTitle);
  NoteDocument get mineDoc => doc(mine, mineTitle);
  NoteDocument get theirsDoc => doc(theirs, theirsTitle);

  /// Mô tả để dựng lại.
  String get describe =>
      'seed=$seed base=${_fmt(base)} mine=${_fmt(mine)} theirs=${_fmt(theirs)} titles=($baseTitle|$mineTitle|$theirsTitle)';

  List<DocBlock> _derive(Random r, String side) {
    final out = [...base];
    final ops = 1 + r.nextInt(5);
    for (var k = 0; k < ops; k++) {
      switch (r.nextInt(6)) {
        case 0 || 4: // sửa chữ (và có thể đổi trạng thái xong)
          if (out.isEmpty) continue;
          final i = r.nextInt(out.length);
          out[i] = out[i].copyWith(
            text: '${out[i].id}@$side$k',
            done: r.nextBool() ? !out[i].done : out[i].done,
          );
        case 1: // xóa
          if (out.isEmpty) continue;
          out.removeAt(r.nextInt(out.length));
        case 2: // thêm khối mới ở vị trí ngẫu nhiên
          out.insert(
            r.nextInt(out.length + 1),
            DocBlock(
              id: '$side-new$k',
              kind: DocBlockKind.paragraph,
              text: '$side-new$k',
            ),
          );
        case 3 || 5: // đổi thứ tự: nhấc một khối và chèn lại chỗ khác
          if (out.length < 2) continue;
          final b = out.removeAt(r.nextInt(out.length));
          out.insert(r.nextInt(out.length + 1), b);
      }
    }
    return out;
  }
}

String _fmt(List<DocBlock> l) =>
    '[${l.map((b) => '${b.id}:${b.text}${b.done ? '✓' : ''}').join(', ')}]';

DocBlock? _by(List<DocBlock> l, String id) =>
    l.where((b) => b.id == id).firstOrNull;

bool _chg(DocBlock? a, DocBlock? base) =>
    (a == null) != (base == null) || (a != null && !a.sameContentAs(base!));

/// Kỳ vọng độc lập với mã gộp: số chữ mỗi khối PHẢI còn lại và số chỗ trùng.
({List<String> mustHaveTexts, List<String> mustNotHaveTexts, int conflicts})
_expect(_Case c) {
  final ids = {
    ...c.base.map((b) => b.id),
    ...c.mine.map((b) => b.id),
    ...c.theirs.map((b) => b.id),
  };
  final must = <String>[], mustNot = <String>[];
  var conflicts = 0;
  for (final id in ids) {
    final b = _by(c.base, id), m = _by(c.mine, id), t = _by(c.theirs, id);
    if (b == null) {
      // thêm mới ở một bên (id mới là duy nhất theo bên): phải còn
      for (final x in [m, t]) {
        if (x != null) must.add(x.text);
      }
      continue;
    }
    final mChanged = _chg(m, b), tChanged = _chg(t, b);
    if (!mChanged && !tChanged) {
      must.add(b.text);
    } else if (mChanged && !tChanged) {
      if (m != null) {
        must.add(m.text); // (1) chỉ một bên sửa → còn
      } else {
        mustNot.add(b.text); // một bên xóa, bên kia không đụng → xóa thật
      }
    } else if (!mChanged && tChanged) {
      if (t != null) {
        must.add(t.text);
      } else {
        mustNot.add(b.text);
      }
    } else {
      // cả hai đụng tới
      if (m != null) must.add(m.text); // (2) một bên xóa một bên sửa → giữ khối đã sửa; cả hai sửa → giữ cả hai (lựa chọn mặc định)
      if (t != null) must.add(t.text);
      if (m != null && t != null && !m.sameContentAs(t)) conflicts++;
    }
  }
  if (c.mineTitle != c.baseTitle &&
      c.theirsTitle != c.baseTitle &&
      c.mineTitle != c.theirsTitle) {
    conflicts++;
  }
  return (mustHaveTexts: must, mustNotHaveTexts: mustNot, conflicts: conflicts);
}

void main() {
  test('gộp ba bên: không mất chữ, đúng chỗ trùng, tất định (800 ca, hạt giống 0..799)', () {
    final failures = <String>[];
    for (var seed = 0; seed < _pureCases; seed++) {
      final c = _Case(seed);
      final e = _expect(c);
      final r = mergeThreeWay(c.baseDoc, c.mineDoc, c.theirsDoc);
      final merged = applyMerge(r, const {});
      final texts = merged.blocks.map((b) => b.text).toList();
      final problems = <String>[];

      // (1)(2) mọi khối phải còn (số lần xuất hiện của mỗi chữ cần giữ >= 1); khối bị xóa thật không còn
      for (final t in e.mustHaveTexts) {
        if (!texts.contains(t)) problems.add('MẤT CHỮ "$t"');
      }
      for (final t in e.mustNotHaveTexts) {
        if (texts.contains(t)) problems.add('khối đã bị xóa vẫn còn "$t"');
      }
      // không có khối lạ: mọi khối gộp đến từ gốc/máy/máy chủ
      final known = {
        ...c.base,
        ...c.mine,
        ...c.theirs,
      }.map((b) => b.text).toSet();
      for (final t in texts) {
        if (!known.contains(t)) problems.add('khối lạ "$t"');
      }
      // id duy nhất
      if (merged.blocks.map((b) => b.id).toSet().length !=
          merged.blocks.length) {
        problems.add('id khối trùng');
      }
      // số chỗ trùng khớp kỳ vọng độc lập
      if (r.conflictCount != e.conflicts) {
        problems.add(
          'conflictCount=${r.conflictCount}, kỳ vọng ${e.conflicts}',
        );
      }
      // tiêu đề: bên nào đổi thì lấy; hai bên đổi giống nhau thì lấy; xung đột thì ghép cả hai (không mất)
      final mt = c.mineTitle, tt = c.theirsTitle;
      final okTitle = mt == c.baseTitle
          ? merged.title == tt
          : tt == c.baseTitle || mt == tt
          ? merged.title == mt
          : (merged.title.contains(mt) && merged.title.contains(tt));
      if (!okTitle) problems.add('tiêu đề "${merged.title}"');
      // (4) tất định: gọi lại cho cùng kết quả
      final again = applyMerge(
        mergeThreeWay(c.baseDoc, c.mineDoc, c.theirsDoc),
        const {},
      );
      if (_fmt(again.blocks) != _fmt(merged.blocks) ||
          again.title != merged.title) {
        problems.add('không tất định');
      }
      // (4) idempotent: gộp tiếp bản đã gộp với bản máy chủ (không còn chỗ trùng ban đầu) không đổi gì
      if (r.conflictCount == 0) {
        final r2 = mergeThreeWay(c.baseDoc, merged, c.theirsDoc);
        final merged2 = applyMerge(r2, const {});
        if (r2.conflictCount != 0 ||
            _fmt(
                  merged2.blocks.toList()..sort((a, b) => a.id.compareTo(b.id)),
                ) !=
                _fmt(
                  merged.blocks.toList()..sort((a, b) => a.id.compareTo(b.id)),
                )) {
          problems.add(
            'gộp lần hai đổi kết quả: ${_fmt(merged2.blocks)} != ${_fmt(merged.blocks)}',
          );
        }
      }
      if (problems.isNotEmpty) {
        failures.add('${c.describe}\n   → ${problems.join('; ')}');
      }
    }
    expect(
      failures,
      isEmpty,
      reason:
          '${failures.length}/$_pureCases ca hỏng; ca đầu:\n${failures.take(5).join('\n')}',
    );
  });

  group('tryAutoMerge qua bộ đồng bộ (200 ca)', () {
    test('chỉ tự gộp khi conflictCount == 0 và bản gộp đúng; ngược lại giữ nguyên xung đột và bản của tôi', () async {
      final failures = <String>[];
      var autoMerged = 0, conflicted = 0, skipped = 0;
      for (var seed = 0; seed < _engineCases; seed++) {
        final c = _Case(10000 + seed);
        final e = _expect(c);
        final db = AppDatabase(NativeDatabase.memory());
        var seq = 0;
        final rec = OutboxRecorder(
          db,
          now: () => t0,
          newOpId: () => 'op-${seq++}',
        );
        final g = FakeRemoteGateway();
        final notes = DriftNoteDocumentsRepository(
          db,
          now: () => t0,
          actorId: () => 'u1',
          newId: () => 'auto',
          outbox: rec,
        );
        final resolver = ConflictResolver(db, recorder: rec, now: () => t0);
        final engine = SyncEngine(
          db: db,
          gateway: g,
          now: () => t0,
          jitter: () => 1,
          autoMerge: resolver.tryAutoMerge,
        );
        try {
          await notes.create(
            NoteDocument(id: 'n1', title: c.baseTitle, blocks: c.base),
          ); // revision 0 = ghi chú mới
          await engine.syncOnce();
          g.setServer(
            'note',
            'n1',
            revision: 2,
            payload: jsonEncode(documentPayload(c.theirsDoc)),
          );
          final cur = await notes.load('n1');
          await notes.save(cur.copyWith(title: c.mineTitle, blocks: c.mine));
          final pending = await db.outbox.byStatus(OutboxStatus.pending);
          if (pending.isEmpty) {
            skipped++;
            continue;
          }
          final r = await engine.syncOnce();
          final local = await notes.load('n1');
          final conflictOps = await db.outbox.byStatus(OutboxStatus.conflict);
          final problems = <String>[];
          if (e.conflicts == 0) {
            autoMerged++;
            if (r.autoMerged != 1 || conflictOps.isNotEmpty) {
              problems.add(
                'đáng lẽ tự gộp: autoMerged=${r.autoMerged}, conflictOps=${conflictOps.length}',
              );
            }
            final texts = local.blocks.map((b) => b.text).toList();
            for (final t in e.mustHaveTexts) {
              if (!texts.contains(t)) problems.add('MẤT CHỮ "$t" sau tự gộp');
            }
            for (final t in e.mustNotHaveTexts) {
              if (texts.contains(t)) problems.add('khối đã xóa vẫn còn "$t"');
            }
          } else {
            conflicted++;
            if (r.autoMerged != 0 || conflictOps.length != 1) {
              problems.add(
                'không được tự gộp (còn ${e.conflicts} chỗ trùng): autoMerged=${r.autoMerged}, conflictOps=${conflictOps.length}',
              );
            }
            if (_fmt(local.blocks) != _fmt(c.mine)) {
              problems.add(
                'bản của tôi bị đổi khi chưa gộp: ${_fmt(local.blocks)}',
              );
            }
          }
          if (problems.isNotEmpty) {
            failures.add('${c.describe}\n   → ${problems.join('; ')}');
          }
        } finally {
          await db.close();
        }
      }
      // ignore: avoid_print
      print(
        'Q60 engine: tự gộp $autoMerged ca, giữ xung đột $conflicted ca, bỏ qua $skipped ca (không có thao tác chờ)',
      );
      expect(
        autoMerged,
        greaterThan(20),
        reason: 'bộ sinh phải tạo đủ ca tự gộp',
      );
      expect(
        conflicted,
        greaterThan(20),
        reason: 'bộ sinh phải tạo đủ ca xung đột',
      );
      expect(
        failures,
        isEmpty,
        reason:
            '${failures.length} ca hỏng; ca đầu:\n${failures.take(5).join('\n')}',
      );
    }, timeout: const Timeout(Duration(minutes: 5)));
  });
}
