import 'dart:convert';
import 'dart:typed_data';

/// Một tệp trong gói xuất: đường dẫn tương đối (dùng `/`) và nội dung.
class ArchiveFile {
  const ArchiveFile(this.path, this.bytes);
  final String path;
  final Uint8List bytes;
}

final List<int> _table = () {
  final t = List<int>.filled(256, 0);
  for (var n = 0; n < 256; n++) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? (0xedb88320 ^ (c >> 1)) : (c >> 1);
    }
    t[n] = c;
  }
  return t;
}();

/// CRC-32 (IEEE) như tệp zip dùng.
int crc32(Uint8List data) {
  var c = 0xffffffff;
  for (final b in data) {
    c = _table[(c ^ b) & 0xff] ^ (c >> 8);
  }
  return (c ^ 0xffffffff) & 0xffffffff;
}

/// Tạo tệp zip KHÔNG nén (phương thức "stored"): mở được bằng mọi công cụ, tên tệp UTF-8. Tệp xuất là văn bản nhỏ nên không cần nén.
Uint8List zipStore(List<ArchiveFile> files) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  void u16(BytesBuilder b, int v) => b.add([v & 0xff, (v >> 8) & 0xff]);
  void u32(BytesBuilder b, int v) => b.add([v & 0xff, (v >> 8) & 0xff, (v >> 16) & 0xff, (v >> 24) & 0xff]);
  for (final f in files) {
    final name = utf8.encode(f.path);
    final crc = crc32(f.bytes);
    final offset = out.length;
    u32(out, 0x04034b50);
    u16(out, 20);
    u16(out, 0x0800); // tên tệp UTF-8
    u16(out, 0); // stored
    u16(out, 0);
    u16(out, 0x21); // 1980-01-01
    u32(out, crc);
    u32(out, f.bytes.length);
    u32(out, f.bytes.length);
    u16(out, name.length);
    u16(out, 0);
    out
      ..add(name)
      ..add(f.bytes);
    u32(central, 0x02014b50);
    u16(central, 20);
    u16(central, 20);
    u16(central, 0x0800);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0x21);
    u32(central, crc);
    u32(central, f.bytes.length);
    u32(central, f.bytes.length);
    u16(central, name.length);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u16(central, 0);
    u32(central, 0);
    u32(central, offset);
    central.add(name);
  }
  final cdOffset = out.length;
  final cd = central.toBytes();
  out.add(cd);
  u32(out, 0x06054b50);
  u16(out, 0);
  u16(out, 0);
  u16(out, files.length);
  u16(out, files.length);
  u32(out, cd.length);
  u32(out, cdOffset);
  u16(out, 0);
  return out.toBytes();
}

/// Đọc lại zip do [zipStore] tạo (dùng cho kiểm tra). Tệp không hợp lệ ném [FormatException].
List<ArchiveFile> unzipStore(Uint8List zip) {
  if (zip.length < 22) throw const FormatException('Tệp zip quá ngắn');
  final bd = ByteData.sublistView(zip);
  final end = zip.length - 22;
  if (bd.getUint32(end, Endian.little) != 0x06054b50) throw const FormatException('Không tìm thấy phần cuối của zip');
  final count = bd.getUint16(end + 10, Endian.little);
  var p = bd.getUint32(end + 16, Endian.little);
  final out = <ArchiveFile>[];
  for (var i = 0; i < count; i++) {
    if (p + 46 > zip.length || bd.getUint32(p, Endian.little) != 0x02014b50) throw const FormatException('Mục zip hỏng');
    final size = bd.getUint32(p + 24, Endian.little);
    final nameLen = bd.getUint16(p + 28, Endian.little);
    final extra = bd.getUint16(p + 30, Endian.little);
    final comment = bd.getUint16(p + 32, Endian.little);
    final local = bd.getUint32(p + 42, Endian.little);
    final name = utf8.decode(zip.sublist(p + 46, p + 46 + nameLen));
    final dataStart = local + 30 + bd.getUint16(local + 26, Endian.little) + bd.getUint16(local + 28, Endian.little);
    final data = Uint8List.fromList(zip.sublist(dataStart, dataStart + size));
    if (crc32(data) != bd.getUint32(p + 16, Endian.little)) throw const FormatException('Sai CRC');
    out.add(ArchiveFile(name, data));
    p += 46 + nameLen + extra + comment;
  }
  return out;
}
