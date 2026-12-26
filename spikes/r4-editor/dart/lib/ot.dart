/// Phương án 3: OT tối giản quanh MỘT máy chủ cấp thứ tự (giao dịch Firestore trên bộ đếm của ghi chú).
/// Mọi thứ là "dãy": chữ của một khối (vị trí UTF-16) và dãy id khối ([blocksKey]).
library;

const blocksKey = '@';

enum K { ins, del, fmt, done }

class Op {
  const Op(this.k, this.target, {this.pos = 0, this.n = 0, this.s = '', this.value = false});
  final K k;

  /// [blocksKey] hoặc id khối.
  final String target;
  final int pos, n;

  /// Chữ chèn, hoặc id khối được chèn vào dãy khối.
  final String s;
  final bool value;

  int get insLength => target == blocksKey ? 1 : s.length;
  Op copy({int? pos, int? n}) => Op(k, target, pos: pos ?? this.pos, n: n ?? this.n, s: s, value: value);
  Map<String, Object?> toJson() => {
    'k': k.name,
    't': target,
    if (k != K.done) 'p': pos,
    if (k == K.del || k == K.fmt) 'n': n,
    if (k == K.ins) 's': s,
    if (k == K.done) 'v': value,
  };
}

/// Biến đổi [a] để áp SAU [b] (cả hai cùng sinh trên một trạng thái). [aFirst]: thứ tự khi hai bên chèn cùng chỗ.
/// Trả danh sách vì một lần xóa/định dạng có thể bị một lần chèn chẻ đôi.
List<Op> transform(Op a, Op b, {required bool aFirst}) {
  if (a.target != b.target) return [a];
  if (a.k == K.done || b.k == K.done) {
    // Hai bên cùng đặt cờ: bên đứng sau trong thứ tự máy chủ thắng.
    return a.k == K.done && b.k == K.done && aFirst ? [] : [a];
  }
  switch (b.k) {
    case K.ins:
      final len = b.insLength;
      if (a.k == K.ins) return [a.pos < b.pos || (a.pos == b.pos && aFirst) ? a : a.copy(pos: a.pos + len)];
      if (b.pos <= a.pos) return [a.copy(pos: a.pos + len)];
      if (b.pos >= a.pos + a.n) return [a];
      // Chèn vào giữa khoảng xóa/định dạng: chẻ đôi, chừa phần mới chèn.
      final head = b.pos - a.pos;
      final tail = a.copy(pos: b.pos + len, n: a.n - head);
      // Với xóa: áp phần đầu trước thì phần đuôi dịch trái đúng bằng phần đầu.
      return [a.copy(n: head), a.k == K.del ? tail.copy(pos: a.pos + len) : tail];
    case K.del:
      final bEnd = b.pos + b.n;
      if (a.k == K.ins) {
        if (a.pos <= b.pos) return [a];
        return [a.copy(pos: a.pos >= bEnd ? a.pos - b.n : b.pos)];
      }
      final overlap = _overlap(a.pos, a.pos + a.n, b.pos, bEnd);
      final shift = _overlap(0, a.pos, b.pos, bEnd);
      final n = a.n - overlap;
      return n <= 0 ? [] : [a.copy(pos: a.pos - shift, n: n)];
    case K.fmt:
    case K.done:
      return [a];
  }
}

int _overlap(int a0, int a1, int b0, int b1) {
  final lo = a0 > b0 ? a0 : b0, hi = a1 < b1 ? a1 : b1;
  return hi > lo ? hi - lo : 0;
}

/// Biến đổi hai dãy thao tác đồng thời: trả (as áp sau bs, bs áp sau as).
(List<Op>, List<Op>) transformLists(List<Op> a, List<Op> b, {required bool aFirst}) {
  if (a.isEmpty || b.isEmpty) return (a, b);
  if (a.length == 1 && b.length == 1) return (transform(a[0], b[0], aFirst: aFirst), transform(b[0], a[0], aFirst: !aFirst));
  if (a.length > 1) {
    final (head, b1) = transformLists([a.first], b, aFirst: aFirst);
    final (tail, b2) = transformLists(a.sublist(1), b1, aFirst: aFirst);
    return ([...head, ...tail], b2);
  }
  final (b0, a1) = transformLists([b.first], a, aFirst: !aFirst);
  final (b1, a2) = transformLists(b.sublist(1), a1, aFirst: !aFirst);
  return (a2, [...b0, ...b1]);
}

class _Block {
  String text = '';
  List<bool> bold = [];
  bool done = false;
}

/// Bản sao tài liệu của một máy.
class Doc {
  final ids = <String>[];
  final _blocks = <String, _Block>{};
  _Block _b(String id) => _blocks.putIfAbsent(id, _Block.new);

  void apply(Op op) {
    if (op.target == blocksKey) {
      if (op.k == K.ins) ids.insert(op.pos, op.s);
      if (op.k == K.del) ids.removeRange(op.pos, op.pos + op.n);
      return;
    }
    final b = _b(op.target);
    switch (op.k) {
      case K.ins:
        b.text = b.text.replaceRange(op.pos, op.pos, op.s);
        b.bold.insertAll(op.pos, List.filled(op.s.length, false));
      case K.del:
        b.text = b.text.replaceRange(op.pos, op.pos + op.n, '');
        b.bold.removeRange(op.pos, op.pos + op.n);
      case K.fmt:
        b.bold.fillRange(op.pos, op.pos + op.n, true);
      case K.done:
        b.done = op.value;
    }
  }

  /// Cùng dạng chuẩn với hai phương án CRDT.
  List<Object?> canon() => [
    for (final id in ids) {'id': id, 'done': _b(id).done, 'runs': _runs(_b(id))},
  ];

  List<List<Object>> _runs(_Block b) {
    final runs = <List<Object>>[];
    for (var i = 0; i < b.text.length; i++) {
      final bold = b.bold[i] ? 1 : 0;
      if (runs.isNotEmpty && runs.last[1] == bold) {
        runs.last[0] = (runs.last[0] as String) + b.text[i];
      } else {
        runs.add([b.text[i], bold]);
      }
    }
    return runs;
  }
}

/// Nhật ký của máy chủ: thứ tự duy nhất.
class Server {
  final log = <(int client, List<Op> ops)>[];
}

/// Máy khách: thao tác chưa gửi được biến đổi dần theo những gì máy chủ nhận trước.
class Client {
  Client(this.id, this.server);
  final int id;
  final Server server;
  final doc = Doc();
  var pending = <Op>[];
  var rev = 0;

  void local(List<Op> ops) {
    for (final op in ops) {
      doc.apply(op);
    }
    pending = [...pending, ...ops];
  }

  /// Kéo MỘT mục của nhật ký (nếu còn).
  bool pullOne() {
    if (rev >= server.log.length) return false;
    final (from, ops) = server.log[rev++];
    if (from == id) return true;
    final (incoming, rebased) = transformLists(ops, pending, aFirst: true);
    pending = rebased;
    for (final op in incoming) {
      doc.apply(op);
    }
    return true;
  }

  /// Giao dịch: chỉ ghi được khi đã kéo hết.
  void push() {
    while (pullOne()) {}
    if (pending.isEmpty) return;
    server.log.add((id, pending));
    pending = [];
    rev = server.log.length;
  }
}
