import 'package:best_note/data/notes/attachment_policy.dart';
import 'package:flutter_test/flutter_test.dart';

const mb = 1024 * 1024;

void main() {
  const policy = AttachmentPolicy();

  group('sanitizeFileName: tên tệp an toàn', () {
    // (đầu vào, kỳ vọng)
    final cases = <(String, String)>[
      ('bao-gia-q4.pdf', 'bao-gia-q4.pdf'),
      ('Báo giá quý 4.pdf', 'Báo giá quý 4.pdf'),
      ('顧客インタビュー.docx', '顧客インタビュー.docx'),
      ('ảnh 🎯.png', 'ảnh 🎯.png'),
      ('../../etc/passwd', 'passwd'),
      (r'..\..\windows\system32\cmd.exe', 'cmd.exe'),
      ('a/b\\c.pdf', 'c.pdf'),
      ('  khoảng trắng.pdf  ', 'khoảng trắng.pdf'),
      ('chấm.cuối.', 'chấm.cuối'),
      ('...', 'tệp'),
      ('', 'tệp'),
      ('   ', 'tệp'),
      ('ký\u0000tự\u0007điều khiển.txt', 'kýtựđiều khiển.txt'),
      ('xuống\ndòng.txt', 'xuốngdòng.txt'),
      (r'cấm:*?"<>|.txt', 'cấm.txt'),
      ('CON.txt', '_CON.txt'),
      ('nul', '_nul'),
      ('com1.pdf', '_com1.pdf'),
      ('.env', '.env'),
      ('.', 'tệp'),
    ];
    for (final (input, want) in cases) {
      test('"${input.replaceAll('\n', r'\n')}" → "$want"', () => expect(sanitizeFileName(input), want));
    }

    test('tên quá dài bị cắt ở 120 ký tự nhưng GIỮ phần mở rộng; cắt theo ký tự (không cắt đôi emoji)', () {
      final long = '${'a' * 300}.pdf';
      final out = sanitizeFileName(long);
      expect(out.length, lessThanOrEqualTo(120));
      expect(out, endsWith('.pdf'));
      final emoji = '${'🎯' * 200}.png';
      final e = sanitizeFileName(emoji);
      expect(e.runes.length, lessThanOrEqualTo(120));
      expect(e, endsWith('.png'));
      expect(() => String.fromCharCodes(e.runes), returnsNormally);
      expect(e.contains('�'), isFalse);
    });

    test('kết quả luôn không rỗng, không chứa dấu phân cách đường dẫn, không bắt đầu bằng ".."', () {
      for (final input in ['/', r'\', '//', '..', '../', '/..', 'a/..', '\u0000', ':::']) {
        final out = sanitizeFileName(input);
        expect(out, isNotEmpty, reason: input);
        expect(out.contains('/') || out.contains(r'\'), isFalse, reason: input);
        expect(out.startsWith('..'), isFalse, reason: input);
      }
    });
  });

  group('uniqueFileName: không trùng tên trong cùng ghi chú', () {
    test('chưa trùng thì giữ nguyên; trùng thì thêm " (2)", " (3)" trước phần mở rộng', () {
      expect(uniqueFileName('a.pdf', const []), 'a.pdf');
      expect(uniqueFileName('a.pdf', ['a.pdf']), 'a (2).pdf');
      expect(uniqueFileName('a.pdf', ['a.pdf', 'a (2).pdf']), 'a (3).pdf');
      expect(uniqueFileName('ghi chú', ['ghi chú']), 'ghi chú (2)');
      expect(uniqueFileName('.env', ['.env']), '.env (2)');
    });

    test('không phân biệt hoa thường (hệ tệp macOS/Windows)', () {
      expect(uniqueFileName('Anh.PNG', ['anh.png']), 'Anh (2).PNG');
    });

    test('vẫn trong giới hạn độ dài khi tên đã dài sẵn', () {
      final long = '${'x' * 118}.pdf';
      expect(uniqueFileName(long, [long]).length, lessThanOrEqualTo(120));
      expect(uniqueFileName(long, [long]), endsWith(' (2).pdf'));
    });
  });

  group('validate: kích thước và loại tệp', () {
    test('tệp hợp lệ: PDF, ảnh, văn bản, Office', () {
      for (final n in ['a.pdf', 'a.PNG', 'a.jpg', 'a.jpeg', 'a.heic', 'a.txt', 'a.docx', 'a.xlsx', 'a.pptx', 'a.mov', 'a.mp4', 'a.csv', 'a.zip']) {
        expect(policy.validate(name: n, sizeBytes: 1 * mb), isA<AttachmentOk>(), reason: n);
      }
    });

    test('quá kích thước tối đa (25 MB) bị từ chối với lý do kích thước; đúng bằng ngưỡng thì được', () {
      final r = policy.validate(name: 'a.pdf', sizeBytes: 25 * mb + 1);
      expect(r, isA<AttachmentRejected>());
      expect((r as AttachmentRejected).reason, AttachmentProblem.tooLarge);
      expect(policy.validate(name: 'a.pdf', sizeBytes: 25 * mb), isA<AttachmentOk>());
    });

    test('tệp rỗng hoặc kích thước âm bị từ chối', () {
      expect((policy.validate(name: 'a.pdf', sizeBytes: 0) as AttachmentRejected).reason, AttachmentProblem.empty);
      expect((policy.validate(name: 'a.pdf', sizeBytes: -5) as AttachmentRejected).reason, AttachmentProblem.empty);
    });

    test('loại tệp thực thi/nguy hiểm bị chặn kể cả viết hoa hoặc đuôi kép', () {
      for (final n in ['a.exe', 'a.EXE', 'a.bat', 'a.cmd', 'a.sh', 'a.app', 'a.apk', 'a.ipa', 'a.msi', 'a.dmg', 'a.jar', 'a.js', 'a.vbs', 'a.ps1', 'tai-lieu.pdf.exe', 'x.scr', 'x.com', 'x.dll']) {
        final r = policy.validate(name: n, sizeBytes: mb);
        expect(r, isA<AttachmentRejected>(), reason: n);
        expect((r as AttachmentRejected).reason, AttachmentProblem.blockedType, reason: n);
      }
    });

    test('không có phần mở rộng vẫn được (ghi chú, README)', () {
      expect(policy.validate(name: 'README', sizeBytes: mb), isA<AttachmentOk>());
    });

    test('tên có đường dẫn lén được làm sạch rồi mới kiểm loại (../../a.exe vẫn bị chặn)', () {
      expect((policy.validate(name: '../../a.exe', sizeBytes: mb) as AttachmentRejected).reason, AttachmentProblem.blockedType);
    });

    test('kết quả hợp lệ mang TÊN ĐÃ LÀM SẠCH để dùng khi lưu', () {
      final r = policy.validate(name: '../Báo giá:q4.pdf', sizeBytes: mb) as AttachmentOk;
      expect(r.safeName, 'Báo giáq4.pdf');
    });

    test('mỗi lý do từ chối có thông báo tiếng Việt cho người dùng', () {
      for (final p in AttachmentProblem.values) {
        expect(attachmentMessage(p), isNotEmpty);
      }
      expect(attachmentMessage(AttachmentProblem.tooLarge), contains('25 MB'));
    });

    test('ngưỡng và danh sách chặn cấu hình được', () {
      const small = AttachmentPolicy(maxBytes: 1 * mb, blockedExtensions: {'pdf'});
      expect((small.validate(name: 'a.png', sizeBytes: 2 * mb) as AttachmentRejected).reason, AttachmentProblem.tooLarge);
      expect((small.validate(name: 'a.pdf', sizeBytes: 1) as AttachmentRejected).reason, AttachmentProblem.blockedType);
    });
  });
}
