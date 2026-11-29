import 'package:best_note/core/router/guards.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

String? r(SessionState s, String path, {List<String>? saved}) =>
    guardRedirect(s, Uri.parse(path), onDeferred: saved?.add);

void main() {
  const out = SessionState();
  const noConsent = SessionState(signedIn: true);
  const noWs = SessionState(signedIn: true, consented: true);
  const ready = SessionState(signedIn: true, consented: true, workspaceChosen: true);

  test('chưa đăng nhập → /welcome, trừ màn công khai và lời mời', () {
    expect(r(out, '/notes'), '/welcome');
    expect(r(out, '/settings/profile'), '/welcome');
    for (final p in ['/welcome', '/login', '/legal', '/session-expired', '/join/abc']) {
      expect(r(out, p), isNull, reason: p);
    }
  });

  test('deep link bị chặn lúc chưa đăng nhập được lưu lại', () {
    final saved = <String>[];
    r(out, '/notes?x=1', saved: saved);
    expect(saved, ['/notes?x=1']);
    final none = <String>[];
    r(out, '/join/abc', saved: none);
    expect(none, isEmpty, reason: 'màn lời mời tự xử lý, không cần lưu hộ');
  });

  test('đã đăng nhập chưa đồng ý → /consent, lời mời được lưu', () {
    expect(r(noConsent, '/notes'), '/consent');
    expect(r(noConsent, '/consent'), isNull);
    expect(r(noConsent, '/legal'), isNull);
    final saved = <String>[];
    expect(r(noConsent, '/join/abc', saved: saved), '/consent');
    expect(saved, ['/join/abc']);
  });

  test('đã đồng ý chưa có không gian → /choose, cho phép intro/tạo/tham gia', () {
    expect(r(noWs, '/notes'), '/choose');
    expect(r(noWs, '/calendar'), '/choose');
    for (final p in ['/consent', '/intro', '/choose', '/workspace/create', '/join/abc', '/legal']) {
      expect(r(noWs, p), isNull, reason: p);
    }
  });

  test('xong hết thì màn mở đầu đẩy về /notes, còn lại giữ nguyên', () {
    for (final p in ['/welcome', '/login', '/consent', '/intro', '/choose']) {
      expect(r(ready, p), '/notes', reason: p);
    }
    for (final p in ['/notes', '/calendar', '/settings/profile', '/join/abc', '/workspace/create']) {
      expect(r(ready, p), isNull, reason: p);
    }
  });

  test('takePending trả đích đã lưu một lần', () {
    final n = SessionNotifier()..pendingLocation = '/join/x';
    expect(n.takePending('/intro'), '/join/x');
    expect(n.takePending('/intro'), '/intro');
  });

  test('signOut xóa đích đã lưu, trừ khi keepPending', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final n = container.read(sessionProvider.notifier);
    n
      ..signIn()
      ..pendingLocation = '/join/old'
      ..signOut();
    expect(n.pendingLocation, isNull, reason: 'phiên sau không được dùng đích của phiên trước');
    expect(container.read(sessionProvider).signedIn, isFalse);

    n.pendingLocation = '/join/keep';
    n.signOut(keepPending: true);
    expect(n.pendingLocation, '/join/keep');
  });
}
