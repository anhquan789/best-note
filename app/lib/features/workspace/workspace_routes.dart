import 'package:go_router/go_router.dart';

import 'create_page.dart';
import 'join_page.dart';

/// Route của luồng vào không gian làm việc: /workspace/create, /join/:token.
final workspaceRoutes = <RouteBase>[
  GoRoute(path: '/workspace/create', builder: (_, state) => CreatePage(limit: state.uri.queryParameters['state'] == 'limit')),
  GoRoute(path: '/join/:token', builder: (_, state) => JoinPage(token: state.pathParameters['token'] ?? '')),
];
