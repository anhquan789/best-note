// Kho tài liệu nói chuyện với Firestore Emulator qua REST (thuần Dart, không cần plugin nên chạy được trong `flutter test`).
// Dùng "Bearer owner" của Emulator để bỏ qua Rules: kiểm hành vi cổng đồng bộ; Rules được kiểm riêng ở firebase/rules-tests.
import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/firebase/doc_store.dart';

String? get emulatorHost => Platform.environment['FIRESTORE_EMULATOR_HOST'];

/// Lý do bỏ qua khi chưa có Emulator (để test gắn tag `emulator` tự bỏ qua ở `flutter test` thường).
String? get emulatorSkipReason => emulatorHost == null ? 'cần FIRESTORE_EMULATOR_HOST (chạy bằng firebase emulators:exec)' : null;

class EmulatorDocStore implements DocStore {
  EmulatorDocStore({String? host, this.project = 'demo-best-note'}) : _host = host ?? emulatorHost! {
    // flutter_test chặn mọi HttpClient (trả 400); Emulator là máy cục bộ nên gỡ chặn cho riêng nhóm test gắn tag `emulator`.
    HttpOverrides.global = null;
    _client = HttpClient();
  }
  final String _host, project;
  late final HttpClient _client;

  String get _docs => 'projects/$project/databases/(default)/documents';
  Uri _url(String suffix) => Uri.parse('http://$_host/v1/$_docs$suffix');

  Future<Map<String, Object?>> _post(Uri url, Object body) async {
    final req = await _client.postUrl(url);
    req.headers
      ..set('Authorization', 'Bearer owner')
      ..contentType = ContentType.json;
    req.write(jsonEncode(body));
    final res = await req.close();
    final text = await utf8.decodeStream(res);
    if (res.statusCode == 403) throw const DocPermissionDenied();
    if (res.statusCode >= 500) throw const DocUnavailable();
    if (res.statusCode != 200) throw StateError('Emulator ${res.statusCode}: $text');
    final v = jsonDecode(text);
    return {'_': v};
  }

  @override
  Future<Map<String, Object?>?> get(String path) async {
    final req = await _client.getUrl(_url('/$path'));
    req.headers.set('Authorization', 'Bearer owner');
    final res = await req.close();
    final text = await utf8.decodeStream(res);
    if (res.statusCode == 404) return null;
    if (res.statusCode == 403) throw const DocPermissionDenied();
    if (res.statusCode != 200) throw StateError('Emulator ${res.statusCode}: $text');
    return _decodeFields((jsonDecode(text) as Map)['fields'] as Map?);
  }

  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) async {
    final i = collectionPath.lastIndexOf('/');
    final parent = collectionPath.substring(0, i), coll = collectionPath.substring(i + 1);
    final r = await _post(Uri.parse('http://$_host/v1/$_docs/$parent:runQuery'), {
      'structuredQuery': {
        'from': [{'collectionId': coll}],
        'where': isEqualTo == null
            ? {'unaryFilter': {'field': {'fieldPath': field}, 'op': 'IS_NULL'}}
            : {'fieldFilter': {'field': {'fieldPath': field}, 'op': 'EQUAL', 'value': _encode(isEqualTo)}},
      },
    });
    return [
      for (final row in r['_'] as List)
        if ((row as Map)['document'] != null)
          DocSnap(
            path: ((row['document'] as Map)['name'] as String).split('/documents/').last,
            data: _decodeFields((row['document'] as Map)['fields'] as Map?),
          ),
    ];
  }

  @override
  Future<void> commit(List<DocWrite> writes) async {
    final out = <Map<String, Object?>>[];
    for (final w in writes) {
      final plain = <String, Object?>{}, stamps = <String>[];
      w.data.forEach((k, v) => identical(v, serverTimestamp) ? stamps.add(k) : plain[k] = v);
      out.add({
        'update': {'name': '$_docs/${w.path}', 'fields': {for (final e in plain.entries) e.key: _encode(e.value)}},
        if (w.merge) 'updateMask': {'fieldPaths': [for (final k in plain.keys) '`$k`']},
        if (stamps.isNotEmpty) 'updateTransforms': [for (final k in stamps) {'fieldPath': '`$k`', 'setToServerValue': 'REQUEST_TIME'}],
      });
    }
    await _post(_url(':commit'), {'writes': out});
  }

  void close() => _client.close(force: true);

  static Object _encode(Object? v) {
    if (v == null) return {'nullValue': null};
    if (v is bool) return {'booleanValue': v};
    if (v is int) return {'integerValue': '$v'};
    if (v is double) return {'doubleValue': v};
    if (v is String) return {'stringValue': v};
    if (v is DateTime) return {'timestampValue': v.toUtc().toIso8601String()};
    if (v is List) return {'arrayValue': {'values': [for (final e in v) _encode(e)]}};
    if (v is Map) return {'mapValue': {'fields': {for (final e in v.entries) '${e.key}': _encode(e.value)}}};
    throw ArgumentError('Không mã hóa được ${v.runtimeType}');
  }

  static Object? _decode(Map v) {
    if (v.containsKey('nullValue')) return null;
    if (v.containsKey('booleanValue')) return v['booleanValue'];
    if (v.containsKey('integerValue')) return int.parse('${v['integerValue']}');
    if (v.containsKey('doubleValue')) return (v['doubleValue'] as num).toDouble();
    if (v.containsKey('stringValue')) return v['stringValue'];
    if (v.containsKey('timestampValue')) return DateTime.parse(v['timestampValue'] as String).toUtc();
    if (v.containsKey('arrayValue')) return [for (final e in ((v['arrayValue'] as Map)['values'] as List? ?? const [])) _decode(e as Map)];
    if (v.containsKey('mapValue')) return _decodeFields((v['mapValue'] as Map)['fields'] as Map?);
    throw ArgumentError('Kiểu giá trị lạ: ${v.keys}');
  }

  static Map<String, Object?> _decodeFields(Map? f) => {for (final e in (f ?? const {}).entries) '${e.key}': _decode(e.value as Map)};
}
