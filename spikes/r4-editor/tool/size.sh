#!/usr/bin/env bash
# Đo cỡ APK release (arm64) của một app Flutter trống so với app có thêm từng phương án.
# Cần: flutter, Android SDK (ANDROID_HOME), đã chạy `npm install` và esbuild trong ../js. Dùng: tool/size.sh <thư-mục-làm-việc-mới>
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
work="${1:?cần thư mục làm việc (ngoài repo)}"
mkdir -p "$work" && cd "$work"

build() { # tên
  (cd "$1" && flutter build apk --release --target-platform android-arm64 >build.log 2>&1) || { tail -30 "$1/build.log"; return 1; }
  echo "$1 $(stat -c%s "$1/build/app/outputs/flutter-apk/app-release.apk")"
}
new() { flutter create --platforms=android --org dev.spike "$1" >/dev/null; }

new base
# Cùng khung giao diện với các biến thể (MaterialApp + Text), không phải app đếm số mẫu.
cat > base/lib/main.dart <<'D'
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: Text('hi')));
D
build base

new ot
mkdir -p ot/lib/spike && cp "$here/dart/lib/ot.dart" ot/lib/spike/
cat > ot/lib/main.dart <<'D'
import 'package:flutter/material.dart';
import 'spike/ot.dart';

void main() {
  final a = Client(1, Server())..local([const Op(K.ins, blocksKey, s: 'x'), const Op(K.ins, 'x', s: 'hi')]);
  a.push();
  runApp(MaterialApp(home: Text('${a.doc.canon()}')));
}
D
build ot

new ycrdt
(cd ycrdt && flutter pub add y_crdt:0.2.0 wasm_run:^0.2.0 'override:flutter_rust_bridge:2.12.0' >/dev/null)
python3 - <<'P'
p='ycrdt/pubspec.yaml'
s=open(p).read().replace('  uses-material-design: true\n','  uses-material-design: true\n  assets:\n    - packages/y_crdt/assets/y_crdt_wasm.wasm\n')
open(p,'w').write(s)
P
cat > ycrdt/lib/main.dart <<'D'
import 'package:flutter/material.dart';
import 'package:y_crdt/y_crdt.dart';

Future<void> main() async {
  final api = await ycrdtApi();
  final t = api.newDoc().text(name: 't')..insert(index: 0, chunk: 'hi');
  runApp(MaterialApp(home: Text('$t')));
}
D
build ycrdt || echo 'ycrdt KHÔNG BUILD ĐƯỢC (xem ycrdt/build.log)'

new webview
(cd webview && flutter pub add webview_flutter >/dev/null)
mkdir -p webview/assets && cp "$here/js/webview/index.html" "$here/js/webview/editor.bundle.js" webview/assets/
python3 - <<'P'
p='webview/pubspec.yaml'
s=open(p).read().replace('  uses-material-design: true\n','  uses-material-design: true\n  assets:\n    - assets/index.html\n    - assets/editor.bundle.js\n')
open(p,'w').write(s)
P
cat > webview/lib/main.dart <<'D'
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final c = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..addJavaScriptChannel('Bridge', onMessageReceived: (_) {})
    ..loadFlutterAsset('assets/index.html');
  runApp(MaterialApp(home: WebViewWidget(controller: c)));
}
D
build webview

# Phương án 4: Yjs trong bộ máy JS nhúng (flutter_js). Cần đã đóng gói ../embed/assets/yjs_embed.js.
new embed
(cd embed && flutter pub add flutter_js:0.8.7 >/dev/null)
mkdir -p embed/assets && cp "$here/embed/assets/yjs_embed.js" embed/assets/
python3 - <<'P'
p='embed/pubspec.yaml'
s=open(p).read().replace('  uses-material-design: true\n','  uses-material-design: true\n  assets:\n    - assets/yjs_embed.js\n')
open(p,'w').write(s)
P
cat > embed/lib/main.dart <<'D'
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_js/flutter_js.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final js = getJavascriptRuntime(xhr: false);
  js.evaluate(await rootBundle.loadString('assets/yjs_embed.js'));
  // Chạy thử trên máy thật: phải hiện {"canon":[{"id":"x",...,"runs":[["tiếng Việt 漢字 😀",0]]}]}.
  String r4(String json) => js.evaluate('r4(${jsonEncode(json)})').stringResult;
  r4(jsonEncode({'cmd': 'new', 'doc': 0, 'client': 1}));
  r4(jsonEncode({'cmd': 'op', 'doc': 0, 'op': {'t': 'addBlock', 'at': 0, 'id': 'x', 'text': 'tiếng Việt 漢字 😀'}}));
  runApp(MaterialApp(home: Scaffold(body: SafeArea(child: Text(r4(jsonEncode({'cmd': 'canon', 'doc': 0})))))));
}
D
# Mặc định KHÔNG build được: flutter_js 0.8.7 đặt Java 11 và Kotlin 1.8 lệch nhau. Đường vòng: hạ kiểm tra này thành cảnh báo.
build embed || { echo 'embed không build được ở cấu hình mặc định; thử lại với kotlin.jvm.target.validation.mode=warning'
  cp embed/build.log embed/build-default.log
  echo 'kotlin.jvm.target.validation.mode=warning' >> embed/android/gradle.properties
  build embed || echo 'embed KHÔNG BUILD ĐƯỢC (xem embed/build.log)'; }
