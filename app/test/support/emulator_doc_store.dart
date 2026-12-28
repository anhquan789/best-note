// Kho tài liệu nói chuyện với Firestore Emulator qua REST (thuần Dart, không cần plugin nên chạy được trong `flutter test`).
// Dùng "Bearer owner" của Emulator để bỏ qua Rules: kiểm hành vi cổng đồng bộ; Rules được kiểm riêng ở firebase/rules-tests.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/firebase/doc_store.dart';

String? get emulatorHost => Platform.environment['FIRESTORE_EMULATOR_HOST'];

/// Lý do bỏ qua khi chưa có Emulator (để test gắn tag `emulator` tự bỏ qua ở `flutter test` thường).
String? get emulatorSkipReason => emulatorHost == null ? 'cần FIRESTORE_EMULATOR_HOST (chạy bằng firebase emulators:exec)' : null;

class EmulatorDocStore implements LiveDocStore, PagedDocStore {
  /// [asUid] null: "Bearer owner" (bỏ qua Rules). Có giá trị: gửi thẻ đăng nhập không ký của người dùng đó nên Emulator ÁP DỤNG Rules như máy thật.
  EmulatorDocStore({String? host, this.project = 'demo-best-note', this.asUid, this.idToken}) : _host = host ?? emulatorHost! {
    // flutter_test chặn mọi HttpClient (trả 400); Emulator là máy cục bộ nên gỡ chặn cho riêng nhóm test gắn tag `emulator`.
    HttpOverrides.global = null;
    _client = HttpClient();
  }
  final String _host, project;
  final String? asUid;

  /// Thẻ của tài khoản thật trên Auth Emulator (thay cho thẻ không ký của [asUid]).
  final String? idToken;

  String get _bearer {
    if (idToken != null) return 'Bearer $idToken';
    final uid = asUid;
    if (uid == null) return 'Bearer owner';
    String b64(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
    return 'Bearer ${b64({'alg': 'none', 'typ': 'JWT'})}.${b64({'user_id': uid, 'sub': uid, 'iss': 'https://securetoken.google.com/$project', 'aud': project, 'firebase': {'sign_in_provider': 'password'}})}.';
  }
  late final HttpClient _client;

  String get _docs => 'projects/$project/databases/(default)/documents';
  Uri _url(String suffix) => Uri.parse('http://$_host/v1/$_docs$suffix');

  /// Đường dẫn tài liệu trong URL: mã hóa từng đoạn (mã tài liệu có thể chứa `%`, `|`), còn trong thân JSON thì dùng tên thô.
  static String _seg(String path) => path.split('/').map(Uri.encodeComponent).join('/');

  Future<Map<String, Object?>> _post(Uri url, Object body) async {
    final req = await _client.postUrl(url);
    req.headers
      ..set('Authorization', _bearer)
      ..contentType = ContentType.json;
    req.write(jsonEncode(body));
    final res = await req.close();
    final text = await utf8.decodeStream(res);
    if (res.statusCode == 403) throw DocPermissionDenied(op: req.method, path: req.uri.path);
    if (res.statusCode >= 500) throw const DocUnavailable();
    if (res.statusCode == 400 && text.contains('INVALID_ARGUMENT')) throw DocInvalid(text); // như SDK: `invalid-argument`
    if (res.statusCode != 200) throw StateError('Emulator ${res.statusCode}: $text');
    final v = jsonDecode(text);
    return {'_': v};
  }

  @override
  Future<Map<String, Object?>?> get(String path) async {
    final req = await _client.getUrl(_url('/${_seg(path)}'));
    req.headers.set('Authorization', _bearer);
    final res = await req.close();
    final text = await utf8.decodeStream(res);
    if (res.statusCode == 404) return null;
    if (res.statusCode == 403) throw DocPermissionDenied(op: req.method, path: req.uri.path);
    if (res.statusCode != 200) throw StateError('Emulator ${res.statusCode}: $text');
    return _decodeFields((jsonDecode(text) as Map)['fields'] as Map?);
  }

  @override
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo) async {
    final i = collectionPath.lastIndexOf('/');
    final parent = collectionPath.substring(0, i), coll = collectionPath.substring(i + 1);
    final r = await _post(Uri.parse('http://$_host/v1/$_docs/${_seg(parent)}:runQuery'), {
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
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit}) async {
    final i = collectionPath.lastIndexOf('/');
    final parent = collectionPath.substring(0, i), coll = collectionPath.substring(i + 1);
    final r = await _post(Uri.parse('http://$_host/v1/$_docs/${_seg(parent)}:runQuery'), {
      'structuredQuery': {
        'from': [{'collectionId': coll}],
        'orderBy': [
          {'field': {'fieldPath': 'updatedAt'}, 'direction': 'ASCENDING'},
          {'field': {'fieldPath': '__name__'}, 'direction': 'ASCENDING'},
        ],
        if (after != null)
          'startAt': {
            'values': [
              _encode(after.updatedAt),
              {'referenceValue': '$_docs/$collectionPath/${after.docId}'},
            ],
            'before': false,
          },
        'limit': limit,
      },
    });
    return [
      for (final row in r['_'] as List)
        if ((row as Map)['document'] != null)
          DocSnap(path: ((row['document'] as Map)['name'] as String).split('/documents/').last, data: _decodeFields((row['document'] as Map)['fields'] as Map?)),
    ];
  }

  @override
  Future<List<DocSnap>> pageById(String collectionPath, {String? afterId, required int limit}) async {
    final i = collectionPath.lastIndexOf('/');
    final parent = collectionPath.substring(0, i), coll = collectionPath.substring(i + 1);
    final r = await _post(Uri.parse('http://$_host/v1/$_docs/${_seg(parent)}:runQuery'), {
      'structuredQuery': {
        'from': [{'collectionId': coll}],
        'orderBy': [
          {'field': {'fieldPath': '__name__'}, 'direction': 'ASCENDING'},
        ],
        if (afterId != null)
          'startAt': {
            'values': [
              {'referenceValue': '$_docs/$collectionPath/$afterId'},
            ],
            'before': false,
          },
        'limit': limit,
      },
    });
    return [
      for (final row in r['_'] as List)
        if ((row as Map)['document'] != null)
          DocSnap(path: ((row['document'] as Map)['name'] as String).split('/documents/').last, data: _decodeFields((row['document'] as Map)['fields'] as Map?)),
    ];
  }

  /// Emulator REST không có luồng nghe: hỏi lại đều đặn (vẫn qua Rules thật). Bản dùng plugin nghe thật.
  @override
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit}) {
    Timer? timer;
    late final StreamController<List<DocSnap>> out;
    Future<void> poll() async {
      try {
        final docs = await list(collectionPath, limit: limit);
        if (!out.isClosed) out.add(docs);
      } catch (e) {
        if (!out.isClosed) out.addError(e);
      }
      if (!out.isClosed) timer = Timer(const Duration(milliseconds: 100), poll);
    }

    out = StreamController<List<DocSnap>>(
      onListen: poll,
      onCancel: () {
        timer?.cancel();
        unawaited(out.close());
      },
    );
    return out.stream;
  }

  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) async {
    final i = collectionPath.lastIndexOf('/');
    final parent = collectionPath.substring(0, i), coll = collectionPath.substring(i + 1);
    final r = await _post(Uri.parse('http://$_host/v1/$_docs/${_seg(parent)}:runQuery'), {
      'structuredQuery': {
        'from': [{'collectionId': coll}],
        'limit': limit,
      },
    });
    return [
      for (final row in r['_'] as List)
        if ((row as Map)['document'] != null)
          DocSnap(path: ((row['document'] as Map)['name'] as String).split('/documents/').last, data: _decodeFields((row['document'] as Map)['fields'] as Map?)),
    ];
  }

  @override
  Future<void> commit(List<DocWrite> writes) async {
    await _post(_url(':commit'), {'writes': _encodeWrites(writes)});
  }

  List<Map<String, Object?>> _encodeWrites(List<DocWrite> writes) {
    final out = <Map<String, Object?>>[];
    for (final w in writes) {
      if (w.isDelete) {
        out.add({'delete': '$_docs/${w.path}'});
        continue;
      }
      final plain = <String, Object?>{}, stamps = <String>[];
      w.data.forEach((k, v) => v is ServerTimestamp ? stamps.add(k) : plain[k] = v);
      out.add({
        'update': {'name': '$_docs/${w.path}', 'fields': {for (final e in plain.entries) e.key: _encode(e.value)}},
        if (w.merge) 'updateMask': {'fieldPaths': [for (final k in plain.keys) '`$k`']},
        if (stamps.isNotEmpty) 'updateTransforms': [for (final k in stamps) {'fieldPath': '`$k`', 'setToServerValue': 'REQUEST_TIME'}],
      });
    }
    return out;
  }

  /// Đọc trong giao dịch bằng batchGet (GET kèm `transaction` treo ở Emulator).
  Future<Map<String, Object?>?> _getInTxn(String path, String txnId) async {
    final r = await _post(_url(':batchGet'), {'documents': ['$_docs/$path'], 'transaction': txnId});
    final row = (r['_'] as List).first as Map;
    final found = row['found'] as Map?;
    return found == null ? null : _decodeFields(found['fields'] as Map?);
  }

  @override
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body) async {
    String? aborted;
    for (var attempt = 1;; attempt++) {
      final begin = await _post(_url(':beginTransaction'), <String, Object?>{if (aborted != null) 'options': {'readWrite': {'retryTransaction': aborted}}});
      final id = ((begin['_'] as Map)['transaction']) as String;
      final txn = _EmuTxn(this, id);
      try {
        final out = await body(txn);
        await _post(_url(':commit'), {'writes': _encodeWrites(txn.writes), 'transaction': id});
        return out;
      } catch (e) {
        // Emulator khóa các tài liệu đã đọc tới khi giao dịch kết thúc: phải hủy, nếu không các lần ghi sau chờ hết hạn khóa.
        try {
          await _post(_url(':rollback'), {'transaction': id});
        } catch (_) {}
        // Như SDK: giao dịch bị hủy vì tranh chấp (409 ABORTED) thì chạy lại thân, có giới hạn.
        if (e is! StateError || !e.message.startsWith('Emulator 409') || attempt >= 5) rethrow;
        aborted = id;
      }
    }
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

class _EmuTxn implements DocTxn {
  _EmuTxn(this._store, this._id);
  final EmulatorDocStore _store;
  final String _id;
  final writes = <DocWrite>[];

  @override
  Future<Map<String, Object?>?> get(String path) => _store._getInTxn(path, _id);

  @override
  void set(String path, Map<String, Object?> data, {bool merge = true}) => writes.add(DocWrite.set(path, data, merge: merge));
}
