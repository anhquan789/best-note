import 'dart:convert';
import 'dart:io' show ZLibDecoder;
import 'dart:typed_data';

/// Đọc zip TRONG BỘ NHỚ cho việc nhập (Q286): không bao giờ ghi gì ra đĩa. Nội dung là dữ liệu không tin cậy.
/// Hỗ trợ "stored" (app xuất) và deflate (người dùng nén lại). Tệp hỏng hoặc kiểu khác (zip64, nén lạ) ném [FormatException].
class ZipEntry {
  ZipEntry(this.name, this.method, this.encrypted, this._packed);
  final String name;
  final int method;
  final bool encrypted;
  final Uint8List _packed;

  /// Nội dung đã giải nén, tối đa [limit] byte THỰC TẾ (không tin kích thước khai trong tệp); vượt thì ném [ZipTooBig].
  Uint8List read(int limit) {
    if (method == 0) {
      if (_packed.length > limit) throw const ZipTooBig();
      return _packed;
    }
    if (method != 8) throw const FormatException('unsupported zip method');
    final out = _Capped(limit);
    final sink = ZLibDecoder(raw: true).startChunkedConversion(out);
    const step = 4096; // đưa từng khúc nhỏ để dừng sớm khi nở quá giới hạn
    for (var i = 0; i < _packed.length; i += step) {
      sink.add(Uint8List.sublistView(_packed, i, i + step > _packed.length ? _packed.length : i + step));
    }
    sink.close();
    return out.bytes.toBytes();
  }
}

class ZipTooBig implements Exception {
  const ZipTooBig();
}

class _Capped implements Sink<List<int>> {
  _Capped(this.limit);
  final int limit;
  final bytes = BytesBuilder(copy: false);

  @override
  void add(List<int> data) {
    if (bytes.length + data.length > limit) throw const ZipTooBig();
    bytes.add(data);
  }

  @override
  void close() {}
}

/// Đường dẫn trong zip có an toàn không: tương đối, không có `..`, không có ổ đĩa.
bool isSafeZipPath(String name) {
  final p = name.replaceAll('\\', '/');
  return !p.startsWith('/') && !p.contains(':') && !p.split('/').contains('..');
}

/// Danh sách mục theo thư mục trung tâm của zip.
List<ZipEntry> readZipEntries(Uint8List zip, {required int maxEntries, required void Function() onTooMany}) {
  final data = ByteData.sublistView(zip);
  int u16(int at) => data.getUint16(at, Endian.little);
  int u32(int at) => data.getUint32(at, Endian.little);
  var end = zip.length - 22;
  final lowest = end - 65535 > 0 ? end - 65535 : 0;
  while (end >= lowest && u32(end) != 0x06054b50) {
    end--;
  }
  if (end < lowest || end < 0) throw const FormatException('not a zip');
  final count = u16(end + 10);
  if (count > maxEntries) onTooMany();
  var at = u32(end + 16);
  final out = <ZipEntry>[];
  for (var i = 0; i < count; i++) {
    if (at + 46 > zip.length || u32(at) != 0x02014b50) throw const FormatException('bad zip entry');
    final flags = u16(at + 8), method = u16(at + 10), packed = u32(at + 20);
    final nameLength = u16(at + 28), local = u32(at + 42);
    final name = utf8.decode(zip.sublist(at + 46, at + 46 + nameLength), allowMalformed: true);
    if (local + 30 > zip.length || u32(local) != 0x04034b50) throw const FormatException('bad zip entry');
    final start = local + 30 + u16(local + 26) + u16(local + 28);
    if (start + packed > zip.length) throw const FormatException('truncated zip entry');
    out.add(ZipEntry(name, method, flags & 1 != 0, Uint8List.sublistView(zip, start, start + packed)));
    at += 46 + nameLength + u16(at + 30) + u16(at + 32);
  }
  return out;
}
