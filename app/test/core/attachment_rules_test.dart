import 'package:best_note/core/utils/attachment_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const mb = 1024 * 1024;

  group('attachmentExtension / attachmentKindOf', () {
    test('phần mở rộng viết thường, lấy sau dấu chấm cuối', () {
      expect(attachmentExtension('Bao-gia.PDF'), 'pdf');
      expect(attachmentExtension('a.tar.gz'), 'gz');
      expect(attachmentExtension('議事録_10月.docx'), 'docx');
    });
    test('không có phần mở rộng hoặc chỉ có dấu chấm cuối: null', () {
      expect(attachmentExtension('README'), isNull);
      expect(attachmentExtension('ten.'), isNull);
      expect(attachmentExtension(''), isNull);
    });
    test('phân loại: ảnh, pdf, văn bản, bảng tính, trình chiếu, chữ', () {
      expect(attachmentKindOf('a.jpg'), AttachmentKind.image);
      expect(attachmentKindOf('a.JPEG'), AttachmentKind.image);
      expect(attachmentKindOf('a.png'), AttachmentKind.image);
      expect(attachmentKindOf('a.webp'), AttachmentKind.image);
      expect(attachmentKindOf('a.heic'), AttachmentKind.image);
      expect(attachmentKindOf('a.pdf'), AttachmentKind.pdf);
      expect(attachmentKindOf('a.doc'), AttachmentKind.document);
      expect(attachmentKindOf('a.docx'), AttachmentKind.document);
      expect(attachmentKindOf('a.xls'), AttachmentKind.spreadsheet);
      expect(attachmentKindOf('a.xlsx'), AttachmentKind.spreadsheet);
      expect(attachmentKindOf('a.csv'), AttachmentKind.spreadsheet);
      expect(attachmentKindOf('a.ppt'), AttachmentKind.presentation);
      expect(attachmentKindOf('a.pptx'), AttachmentKind.presentation);
      expect(attachmentKindOf('a.txt'), AttachmentKind.text);
      expect(attachmentKindOf('a.md'), AttachmentKind.text);
    });
    test('loại không được phép: chương trình, nén, video, SVG (có thể chứa mã)', () {
      for (final n in ['a.exe', 'a.apk', 'a.dmg', 'a.zip', 'a.mov', 'a.mp4', 'a.svg', 'a.html', 'a.js', 'a.sh', 'a.bat']) {
        expect(attachmentKindOf(n), isNull, reason: n);
      }
    });
    test('đuôi kép lấy đuôi cuối: a.pdf.exe bị từ chối', () => expect(attachmentKindOf('a.pdf.exe'), isNull));
    test('isImageName', () {
      expect(isImageName('anh.png'), isTrue);
      expect(isImageName('a.pdf'), isFalse);
    });
  });

  group('cleanAttachmentName', () {
    test('bỏ đường dẫn kiểu Unix và Windows, giữ tên cuối', () {
      expect(cleanAttachmentName('/var/mobile/tmp/Bao-gia.pdf'), 'Bao-gia.pdf');
      expect(cleanAttachmentName(r'C:\Users\an\Tai lieu\bao cao.docx'), 'bao cao.docx');
      expect(cleanAttachmentName('../../etc/passwd.txt'), 'passwd.txt');
    });
    test('bỏ ký tự điều khiển, gộp khoảng trắng, cắt hai đầu', () {
      expect(cleanAttachmentName('  Kế   hoạch \t Q4\n.pdf  '), 'Kế hoạch Q4 .pdf');
      expect(cleanAttachmentName('a\u0000b.pdf'), 'ab.pdf');
    });
    test('giữ nguyên tiếng Nhật và tiếng Việt có dấu', () {
      expect(cleanAttachmentName('デザイン案_v3.pdf'), 'デザイン案_v3.pdf');
      expect(cleanAttachmentName('Hợp-đồng-scan.pdf'), 'Hợp-đồng-scan.pdf');
    });
    test('chuỗi rỗng hoặc chỉ khoảng trắng: rỗng', () {
      expect(cleanAttachmentName('   '), '');
      expect(cleanAttachmentName('/'), '');
    });
  });

  group('checkAttachment', () {
    test('tệp hợp lệ: null', () {
      expect(checkAttachment(name: 'Ke-hoach-Q4.xlsx', sizeBytes: 1100000), isNull);
      expect(checkAttachment(name: '議事録_10月.docx', sizeBytes: 180000), isNull);
    });
    test('đúng 25 MB được, hơn 1 byte thì quá cỡ', () {
      expect(checkAttachment(name: 'a.pdf', sizeBytes: 25 * mb), isNull);
      expect(checkAttachment(name: 'a.pdf', sizeBytes: 25 * mb + 1), AttachmentProblem.tooLarge);
      expect(checkAttachment(name: 'a.pdf', sizeBytes: 86 * mb), AttachmentProblem.tooLarge);
    });
    test('tệp rỗng 0 byte bị từ chối; số âm cũng vậy', () {
      expect(checkAttachment(name: 'a.pdf', sizeBytes: 0), AttachmentProblem.empty);
      expect(checkAttachment(name: 'a.pdf', sizeBytes: -1), AttachmentProblem.empty);
    });
    test('loại không cho phép', () {
      expect(checkAttachment(name: 'installer.exe', sizeBytes: 12 * mb), AttachmentProblem.typeNotAllowed);
      expect(checkAttachment(name: 'demo.mov', sizeBytes: 86 * mb), AttachmentProblem.typeNotAllowed, reason: 'loại được xét trước cỡ');
      expect(checkAttachment(name: 'README', sizeBytes: 10), AttachmentProblem.typeNotAllowed);
    });
    test('tên không hợp lệ: rỗng, quá dài, ký tự cấm, tên ẩn', () {
      expect(checkAttachment(name: '', sizeBytes: 10), AttachmentProblem.badName);
      expect(checkAttachment(name: '   ', sizeBytes: 10), AttachmentProblem.badName);
      expect(checkAttachment(name: '${'a' * 118}.pdf', sizeBytes: 10), AttachmentProblem.badName, reason: '122 ký tự');
      expect(checkAttachment(name: '${'a' * 116}.pdf', sizeBytes: 10), isNull, reason: 'đúng 120 ký tự');
      for (final n in ['a:b.pdf', 'a*b.pdf', 'a?b.pdf', 'a"b.pdf', 'a<b.pdf', 'a>b.pdf', 'a|b.pdf']) {
        expect(checkAttachment(name: n, sizeBytes: 10), AttachmentProblem.badName, reason: n);
      }
      expect(checkAttachment(name: '.hidden.pdf', sizeBytes: 10), AttachmentProblem.badName);
      expect(checkAttachment(name: '.pdf', sizeBytes: 10), AttachmentProblem.badName);
    });
    test('đường dẫn trong tên được làm sạch trước khi kiểm', () {
      expect(checkAttachment(name: '/tmp/x/Bao-gia.pdf', sizeBytes: 10), isNull);
      expect(checkAttachment(name: '../../etc/passwd', sizeBytes: 10), AttachmentProblem.typeNotAllowed);
    });
    test('thứ tự: tên sai thắng loại sai thắng rỗng thắng quá cỡ', () {
      expect(checkAttachment(name: 'a:b.exe', sizeBytes: 0), AttachmentProblem.badName);
      expect(checkAttachment(name: 'a.exe', sizeBytes: 0), AttachmentProblem.typeNotAllowed);
      expect(checkAttachment(name: 'a.pdf', sizeBytes: 0), AttachmentProblem.empty);
    });
  });

  group('uniqueAttachmentName', () {
    test('chưa trùng: giữ nguyên', () => expect(uniqueAttachmentName('a.pdf', ['b.pdf']), 'a.pdf'));
    test('trùng: thêm (2), rồi (3)…', () {
      expect(uniqueAttachmentName('a.pdf', ['a.pdf']), 'a (2).pdf');
      expect(uniqueAttachmentName('a.pdf', ['a.pdf', 'a (2).pdf']), 'a (3).pdf');
    });
    test('so không phân biệt hoa thường', () => expect(uniqueAttachmentName('A.PDF', ['a.pdf']), 'A (2).PDF'));
    test('tên nhiều dấu chấm: chèn trước đuôi cuối', () => expect(uniqueAttachmentName('bao.cao.v2.pdf', ['bao.cao.v2.pdf']), 'bao.cao.v2 (2).pdf'));
    test('tiếng Nhật', () => expect(uniqueAttachmentName('議事録.docx', ['議事録.docx']), '議事録 (2).docx'));
  });
}
