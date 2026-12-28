#!/usr/bin/env bash
# Q369: chạy integration_test/file_flows_test.dart trên MỘT máy ảo dành riêng cho việc thử (app bị gỡ rồi cài lại nhiều lần,
# mọi dữ liệu của bản staging trên máy đó mất). Cách dùng, từ thư mục app/:
#   scripts/device_file_flows.sh ios <UDID simulator đã boot>
#   scripts/device_file_flows.sh android <serial emulator, ví dụ emulator-5554>
set -euo pipefail
platform=${1:?ios|android}; device=${2:?thiếu mã máy ảo}
cd "$(dirname "$0")/.."
work=$(mktemp -d)
target=integration_test/file_flows_test.dart

case $platform in
  ios)
    id=com.bestnote.bestNote.staging
    flutter build ios --simulator --debug --flavor staging -t $target
    bin=build/ios/iphonesimulator/Runner.app
    docs() { echo "$(xcrun simctl get_app_container "$device" $id data)/Documents"; }
    install() { xcrun simctl install "$device" $bin; }
    uninstall() { xcrun simctl uninstall "$device" $id >/dev/null 2>&1 || true; }
    write_phase() { mkdir -p "$(docs)"; echo "$1" > "$(docs)/qa_phase.txt"; }
    start() { xcrun simctl launch "$device" $id >/dev/null; }
    stop() { xcrun simctl terminate "$device" $id >/dev/null 2>&1 || true; }
    get() { cat "$(docs)/$1" 2>/dev/null || true; }
    put() { mkdir -p "$(docs)"; cp "$work/$1" "$(docs)/$1"; }
    ;;
  android)
    id=com.bestnote.best_note.staging
    adb=${ADB:-$HOME/Library/Android/sdk/platform-tools/adb}
    [[ $device == emulator-* ]] || { echo "chỉ chạy trên emulator" >&2; exit 2; }
    flutter build apk --debug --flavor staging -t $target
    bin=build/app/outputs/flutter-apk/app-staging-debug.apk
    as() { "$adb" -s "$device" shell "run-as $id sh -c '$1'" </dev/null; }
    install() { "$adb" -s "$device" install -r $bin >/dev/null; }
    uninstall() { "$adb" -s "$device" uninstall $id >/dev/null 2>&1 || true; }
    write_phase() { as "mkdir -p app_flutter; echo $1 > app_flutter/qa_phase.txt"; }
    start() { "$adb" -s "$device" shell am start -W -n $id/com.bestnote.best_note.MainActivity >/dev/null; }
    stop() { "$adb" -s "$device" shell am force-stop $id; }
    get() { "$adb" -s "$device" exec-out run-as $id cat "app_flutter/$1" 2>/dev/null || true; }
    put() { "$adb" -s "$device" push "$work/$1" "/data/local/tmp/$1" >/dev/null; as "mkdir -p app_flutter; cp /data/local/tmp/$1 app_flutter/$1"; }
    ;;
  *) echo "nền tảng lạ: $platform" >&2; exit 2 ;;
esac

failed=0
run() { # một bước; đạt khi báo cáo trong app kết thúc bằng XONG
  write_phase "$1"
  get "qa_report_$1.txt" >/dev/null
  start
  for _ in $(seq 60); do
    get "qa_report_$1.txt" | grep -q '^XONG' && break
    sleep 2
  done
  stop
  echo "=== $1"; get "qa_report_$1.txt"
  get "qa_report_$1.txt" | grep -q '^XONG' || { echo "KHÔNG ĐẠT: $1 (xem nhật ký thiết bị)"; failed=1; }
}

uninstall; install; run seed
for f in qa_export.zip qa_snapshot.json; do get $f > "$work/$f"; done
install; run upgrade            # cài đè, giữ dữ liệu
uninstall; install; put qa_export.zip; put qa_snapshot.json; run import   # bản cài sạch
run corrupt
uninstall
exit $failed
