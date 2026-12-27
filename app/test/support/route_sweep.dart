import 'package:best_note/core/router/guards.dart';
import 'package:go_router/go_router.dart';

/// Dùng chung cho các test duyệt mọi route của app (Q57, Q347).
class FixedSession extends SessionNotifier {
  FixedSession(this.s);
  final SessionState s;
  @override
  SessionState build() => s;
}

const routeSweepSessions = [
  SessionState(signedIn: true, consented: true, workspaceChosen: true),
  SessionState(signedIn: true, consented: true),
  SessionState(signedIn: true),
  SessionState(),
];

/// Giá trị mẫu cho tham số đường dẫn (id có trong dữ liệu giả; id không có vẫn cho ra trạng thái "không tìm thấy").
const routeSweepSample = {'id': 'n2', 'token': 'valid', 'opId': 'op1', 'vid': 'n2-v2', 'eventId': 'budget', 'd': '20261207'};

/// Đường dẫn đầy đủ của mọi GoRoute trong cây route.
List<String> routePaths(List<RouteBase> routes, [String base = '']) {
  final out = <String>[];
  for (final r in routes) {
    if (r is GoRoute) {
      final full = r.path.startsWith('/') ? r.path : '${base == '/' ? '' : base}/${r.path}';
      out.add(full);
      out.addAll(routePaths(r.routes, full));
    } else if (r is StatefulShellRoute) {
      for (final b in r.branches) {
        out.addAll(routePaths(b.routes, base));
      }
    } else {
      out.addAll(routePaths(r.routes, base));
    }
  }
  return out;
}

String fillRoute(String path) => path.replaceAllMapped(RegExp(r':(\w+)'), (m) => routeSweepSample[m.group(1)] ?? 'x');
