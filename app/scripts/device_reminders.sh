#!/usr/bin/env bash
# Q374: chạy một bước thử lời nhắc trên iOS Simulator hoặc Android Emulator (bản staging, dữ liệu giả, không đăng nhập).
# Dùng:  scripts/device_reminders.sh ios <UDID>|android <serial> <bước>
# Bước:  build | install | grant (chỉ Android) | ask | denied | fire | later | check | move | wait | tz | tapped (chỉ ghi bước, rồi TỰ BẤM thông báo)
#        kill (tắt app như hệ điều hành) | report <bước>
# Dùng máy ảo riêng cho việc thử: `install` gỡ app cũ cùng dữ liệu của nó.
set -euo pipefail
cd "$(dirname "$0")/.."
os=${1:?ios|android}; dev=${2:?UDID hoặc serial}; step=${3:?bước}
ADB=${ADB:-$HOME/Library/Android/sdk/platform-tools/adb}
a() { "$ADB" -s "$dev" "$@"; }
case $os in
  ios) id=com.bestnote.bestNote.staging ;;
  android) id=com.bestnote.best_note.staging ;;
  *) echo "hệ điều hành: ios hoặc android" >&2; exit 2 ;;
esac
case $os:$dev in
  android:emulator-*|ios:*) ;;
  *) echo "chỉ chạy trên máy ảo" >&2; exit 2 ;;
esac

docs() { echo "$(xcrun simctl get_app_container "$dev" $id data)/Documents"; }
put_phase() {
  if [ $os = ios ]; then mkdir -p "$(docs)"; echo "$1" > "$(docs)/qa_phase.txt"; rm -f "$(docs)/qa_report_$1.txt"
  else a shell "run-as $id sh -c 'mkdir -p app_flutter; echo $1 > app_flutter/qa_phase.txt; rm -f app_flutter/qa_report_$1.txt'"; fi
}
report() {
  if [ $os = ios ]; then cat "$(docs)/qa_report_$1.txt" 2>/dev/null || true
  else a shell "run-as $id cat app_flutter/qa_report_$1.txt" 2>/dev/null || true; fi
}
launch() {
  if [ $os = ios ]; then xcrun simctl launch "$dev" $id >/dev/null
  else a shell am start -n $id/com.bestnote.best_note.MainActivity >/dev/null; fi
}
quit() {
  # Android: `am kill` sau khi về màn chính (giống bị hệ điều hành dọn). `force-stop` sẽ hủy luôn báo thức nên không dùng.
  if [ $os = ios ]; then xcrun simctl terminate "$dev" $id >/dev/null 2>&1 || true
  else a shell input keyevent HOME; sleep 2; a shell am kill $id; fi
}

case $step in
  build)
    if [ $os = ios ]; then flutter build ios --simulator --debug --flavor staging -t integration_test/reminders_test.dart
    else flutter build apk --debug --flavor staging -t integration_test/reminders_test.dart; fi ;;
  install)
    if [ $os = ios ]; then xcrun simctl uninstall "$dev" $id 2>/dev/null || true; xcrun simctl install "$dev" build/ios/iphonesimulator/Runner.app
    else a uninstall $id >/dev/null 2>&1 || true; a install build/app/outputs/flutter-apk/app-staging-debug.apk; fi ;;
  grant) [ $os = android ] || { echo "iOS: bấm Allow sau bước ask" >&2; exit 2; }; a shell pm grant $id android.permission.POST_NOTIFICATIONS ;;
  kill) quit ;;
  report) report "${4:?bước}" ;;
  tapped) quit; put_phase tapped; echo "App đã tắt. Bấm một thông báo, đợi khoảng 15 giây rồi chạy: $0 $os $dev report tapped" ;;
  ask|denied|fire|later|check|move|wait|tz)
    quit; put_phase "$step"; launch
    for _ in $(seq 270); do report "$step" | grep -q '^XONG' && break; sleep 2; done
    report "$step"
    report "$step" | grep -q '^XONG' ;;
  *) echo "bước không rõ: $step" >&2; exit 2 ;;
esac
