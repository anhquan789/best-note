# Báo cáo spike R4: trình soạn cộng tác (Q196)

> 2026-12-25. Mã ở `spikes/r4-editor/` trên nhánh `test/r4-editor-spike` (PR nháp, **không merge**). Không đụng `app/`. Nối tiếp `docs/R4-DESIGN.md`.
> Mọi số "đo" dưới đây đo trên **máy build Linux x86_64, 4 nhân** (Dart chạy JIT), **không phải điện thoại**. Chỗ ghi **chưa đo** nghĩa là chưa có số.

## 1. Kết luận và khuyến nghị

| Phương án | Kết luận |
|---|---|
| 1a. Yjs trên Dart thuần (`yjs_dart` 1.1.15) | **Loại.** Không hội tụ ngay ở ca nhỏ nhất |
| 1b. Yjs trên Dart qua `y_crdt` 0.2.0 (lõi Rust, WASM) | Hội tụ đúng khi giao đúng thứ tự, nhưng **không build được APK release arm64**. Chưa dùng được |
| 2. Yjs trong WebView (Quill + y-quill) | Dựng được, lõi hội tụ tốt. Giá phải trả: viết lại cả trình soạn bằng web |
| 3. OT tối giản quanh Firestore | Hội tụ trong phạm vi đã thử (2, 3, 5 máy), không tăng cỡ app. Phải tự viết và tự nuôi mã biến đổi |
| 4. Lõi Yjs JS chạy ẩn (`flutter_js`), giữ `TextField` Flutter | Hội tụ 200/200 ở mọi chế độ; build release được **với một dòng đường vòng**; **chưa chạy trên máy thật** |

**Khuyến nghị (đã đổi sau khi đo phương án 4): chọn phương án 4, với một cổng chặn ở lát đầu tiên**: app thử ở `spikes/r4-editor` phải chạy được trên một máy Android và một máy iOS thật (mục 5, "Chạy thử phương án 4"). Không chạy được thì quay về phương án 3. Cả hai đặt sau giao diện `CollabDoc` (R4-DESIGN §1).

Vì sao hơn phương án 3: lõi `yjs` đã chín thay cho mã biến đổi tự viết (spike OT còn thiếu bỏ đậm, nghiêng, di chuyển khối, bảng); ngoại tuyến gộp được mà không cần giữ nhật ký; `compactUpdates` trên Function dùng đúng thư viện đó; giữ nguyên trình soạn như phương án 3. `R4-DESIGN.md` không phải đổi mô hình dữ liệu.

Đổi lại:
- **Build:** `flutter_js` 0.8.7 không build được ở cấu hình mặc định của Flutter 3.47.9 (Java 11 và Kotlin 1.8 lệch đích). Phải thêm `kotlin.jvm.target.validation.mode=warning` vào `android/gradle.properties`, tức là **nới kiểm tra này cho cả app**.
- **Chuỗi cung ứng:** trên Android gói kéo thư viện QuickJS dựng sẵn từ JitPack (`fastdev-jsruntimes-quickjs:0.3.6`), không tự build từ mã nguồn.
- **Hai bộ máy JS:** QuickJS trên Android, JavaScriptCore trên iOS; phải thử cả hai. QuickJS bản Linux của gói thiếu `BigInt` (spike chèn một chỗ giữ tên); bản Android chưa biết.
- **Mã nối:** phải cấp số ngẫu nhiên an toàn cho `clientID` từ Dart (spike dùng `Math.random`, không được mang sang bản thật), và đổi thay đổi của `TextField` thành thao tác Yjs.
- Gọi vào JS là đồng bộ trên luồng giao diện: một thao tác vài trăm µs thì ổn, nạp ghi chú rất lớn cần đo trên máy thật.

## 2. Hội tụ (đo, 200 ca ngẫu nhiên mỗi ô, seed 1–200)

Mỗi ca: 3 khối gốc có emoji, 4 vòng × 25 thao tác chia ngẫu nhiên cho hai máy; chữ Việt dựng sẵn và tổ hợp, tiếng Nhật, emoji ghép. Sau mỗi vòng hai máy phải giống hệt (chữ, đậm, cờ việc, thứ tự khối).

| Cặp máy | Trực tuyến, đảo thứ tự + lặp | Trực tuyến, đúng thứ tự + lặp | Ngoại tuyến rồi gộp |
|---|---|---|---|
| Yjs JS ↔ Yjs JS (mốc; cũng là lõi phương án 2) | 200/200 | 200/200 | 200/200 |
| `yjs_dart` ↔ `yjs_dart` | 0/200 | 0/200 | 0/200 |
| `yjs_dart` ↔ Yjs JS | 0/200 | 0/200 | 0/200 |
| `y_crdt` ↔ `y_crdt` (mô hình phẳng) | **0/200** | 200/200 | 200/200 |
| `y_crdt` ↔ Yjs JS (mô hình phẳng) | **0/200** | 200/200 | 200/200 |
| Yjs JS ↔ Yjs JS (mô hình phẳng, mốc) | 200/200 | 200/200 | 200/200 |
| **Phương án 4**: QuickJS ↔ QuickJS | 200/200 | 200/200 | 200/200 |
| **Phương án 4**: QuickJS ↔ Yjs JS (Node) | 200/200 | 200/200 | 200/200 |

| OT tối giản | Trực tuyến | Ngoại tuyến |
|---|---|---|
| 2 máy qua một máy chủ cấp thứ tự | 200/200 | 200/200 |
| 3 máy | 200/200 | 200/200 |
| 5 máy | 200/200 | 200/200 |

OT không có cột "đảo thứ tự": mô hình của nó là máy khách đọc nhật ký **theo đúng số thứ tự**. Hai thư viện CRDT và OT được thử bằng hai bộ chạy khác nhau (cùng bộ sinh thao tác), nên đừng so thời gian chạy giữa hai bảng.

**Lỗi tìm được:**
- `yjs_dart` (`test/minimal_repro_test.dart`): một văn bản, hai máy sửa đồng thời rồi đổi phần thiếu → hai máy ra hai kết quả, **chữ gốc bị chép đôi**; chỉ chuyển bản cập nhật tăng dần đúng thứ tự cũng vậy; `YText.toDelta()` sập; nhận dữ liệu trước khi khai báo kiểu gốc thì `getText` sập. Yjs JS chạy đúng cả bốn ca đối chiếu (`js/repro.js`).
- `y_crdt` (`dart_ycrdt/test/incremental_test.dart`): nhận bản cập nhật **đảo thứ tự** thì thiếu chữ cho tới khi xin bù theo state vector (xin bù thì đủ). Dùng được nếu app áp đúng thứ tự từng người gửi **và** định kỳ xin bù.
- `y_crdt`: API Dart chỉ chèn được giá trị nguyên thủy vào `Array`/`Map`, **không lồng được `Text` trong `Map`** (mô hình ở R4-DESIGN §3.2 phải đổi thành phẳng); chưa có sự kiện "có bản cập nhật" (lấy từ giao dịch ghi); phải ghim `flutter_rust_bridge` 2.12.0, để mặc định thì thư viện không khởi động.

## 3. Độ trễ và cỡ bản cập nhật (đo trên máy build)

Kịch bản: một khối, gõ 2.000 ký tự (mỗi ký tự một thao tác) rồi xóa 200 lần.

| | Yjs JS (Node) | `y_crdt` (Dart JIT + WASM) | OT (Dart JIT, JSON) | Yjs trong QuickJS (phương án 4) |
|---|---:|---:|---:|---:|
| Cỡ một thao tác (trung bình) | 11,7 B | 11,7 B | 37,5 B | 11,7 B |
| Gói bù "10 thao tác cuối" theo state vector | 522 B | 522 B | 344 B (nhật ký) | 522 B |
| Gộp 10 bản cuối (`mergeUpdates`) | 33 B | chưa đo | — | chưa đo |
| Trạng thái đầy đủ sau 2.200 thao tác | 4,6 KB | 4,6 KB | 2,4 KB (chỉ nội dung; chưa kể nhật ký) | 4,6 KB |
| Áp một thao tác cục bộ | ~25 µs | ~390 µs | ~7 µs | ~320 µs |
| Phát lại 2.200 bản | ~14 ms | ~290 ms | ~3 ms | ~830 ms |
| Nạp từ trạng thái đầy đủ | 0,6 ms | 5,5 ms (khởi động WASM thêm ~150 ms) | — | 21 ms (khởi động máy JS ~20 ms) |

Phương án 4 đo qua `flutter test` với QuickJS bản Linux của `flutter_js`; mỗi lần gọi gồm đổi JSON và base64 qua ranh giới Dart–JS. Số trên điện thoại (nhất là iOS dùng JavaScriptCore): **chưa đo**.
OT: biến đổi 100 thao tác chờ qua 100 thao tác của người khác mất ~8 ms.
WebView: gọi `applyRemote` trong Chromium máy build qua DevTools: trung vị ~1,8 ms, p95 ~2,6 ms. **Độ trễ cầu nối trên WebView điện thoại: chưa đo.**
**Độ trễ mạng (người này gõ, người kia thấy) qua Firestore: chưa đo** cho cả ba; phần lớn do khoảng gom `T` (R4-DESIGN §3.3) và listener, không do thư viện.

## 4. Cỡ app (APK release arm64, so với app trống cùng khung; `tool/size.sh`)

| Phương án | APK | Tăng thêm |
|---|---:|---:|
| App trống | 15.044.026 B | — |
| 3. OT (`ot.dart`) | 15.044.022 B | ≈ 0 |
| 2. `webview_flutter` + trang Quill/Yjs (288 KB, nén 85 KB) | 15.313.620 B | **+270 KB** |
| 4. `flutter_js` + Yjs (81 KB), cần một dòng đường vòng | 18.317.945 B | **+3,3 MB** ở APK này; phát hành tách theo kiến trúc thì ước **~1,4 MB** cho arm64 (APK thử còn kèm thư viện của hai kiến trúc khác, 1,9 MB) |
| 1b. `y_crdt` | **không build được** | chưa đo |

Lỗi của 1b: bước build của `wasm_run` 0.2.0 xin `wasm_run_dart-static-aarch64-linux-android`, gói chỉ kèm bản động nên dừng (`Sha256 hash for the asset … was not provided`). Flutter 3.47.9, NDK 28.2. Bản **debug** build được, chưa chạy trên máy. Tham khảo từ APK debug (không phải cỡ release): `libwasm_run_dart.so` arm64 7,4 MB, hai tệp WASM cần thiết mỗi tệp ~0,8 MB (chưa nén). Ngoài ra thư viện gốc được **tải từ GitHub Releases của tác giả lúc build** (rủi ro chuỗi cung ứng và CI mất mạng).
Phương án 4: thư viện `.so` arm64 xuất đủ các hàm mã Dart gọi ở cấu hình mặc định (chỉ thiếu `jsSetMemoryLimit`, chỉ gọi khi đặt giới hạn bộ nhớ) và đã căn trang 64 KB. Đó mới là kiểm tĩnh, **chưa chạy**.
iOS: **chưa đo** cho mọi phương án (không có macOS).

## 5. IME: Telex, VNI, tiếng Nhật

| Ca | Máy thật | Mô phỏng |
|---|---|---|
| Ô Flutter (phương án 1, 3, 4), hoãn chữ từ xa khi đang soạn | **chưa đo** | Đúng cả 3 chuỗi (`ime/test`, kênh nhập giả của `flutter_test`): chỉ chứng minh phần ghép vị trí, **không** chứng minh hành vi bàn phím thật |
| Ô Flutter (1, 3, 4), áp chữ từ xa ngay giữa lúc soạn | **chưa đo** | chưa mô phỏng được có ý nghĩa |
| WebView, không có chữ từ xa (đối chứng) | **chưa đo** | Đúng cả 3 (Chromium, `Input.imeSetComposition`) |
| WebView, áp chữ từ xa ngay | **chưa đo** | **Lặp chữ cả 3**: ví dụ Telex ra `titietiêtiêntiêngtiếngtiếng` |
| WebView, hoãn tới `compositionend` | **chưa đo** | Đúng cả 3 |

Rút ra cho mọi phương án: **không áp thay đổi từ xa vào ô đang soạn dở**. Với tiếng Nhật, một lần soạn có thể kéo dài nhiều giây, người dùng sẽ thấy chữ người kia đến trễ.

### Chạy thử phương án 4 (làm trước tiên, ~10 phút mỗi máy)
Chạy `spikes/r4-editor/tool/size.sh <thư-mục>` rồi `cd <thư-mục>/embed && flutter run` trên máy Android thật; với iOS thêm `flutter create --platforms=ios .` trước. **Đạt:** màn hình hiện `{"canon":[{"id":"x",…"tiếng Việt 漢字 😀"…}]}`. **Hỏng** (sập, màn hình lỗi): gửi lại nhật ký; khi đó chọn phương án 3.

### Kết quả chạy thử phương án 4 trên trình giả lập (2026-12-25, Q200)
**Đây là trình GIẢ LẬP, không phải máy thật**: chưa thay cho cổng "một máy Android và một máy iOS thật" ở trên. Bàn phím Telex/VNI/tiếng Nhật chưa thử (chỉ kịch bản tay mới thử được).

| | iOS | Android |
|---|---|---|
| Máy | iPhone 17 Pro, iOS 26.5 (Simulator) | Pixel 7a AVD (`sdk_gphone64_arm64`, arm64-v8a), Android 13 |
| Flutter | 3.47.9, bản debug | 3.47.9, bản debug |
| Bộ máy JS | JavaScriptCore | QuickJS (`flutter_js` 0.8.7) |
| Build mặc định | Đạt | **Hỏng** đúng như mục 1: `Inconsistent JVM Target Compatibility ... 'compileDebugJavaWithJavac' (11) and 'compileDebugKotlin' (1.8)` |
| Build với `kotlin.jvm.target.validation.mode=warning` | không cần | Đạt |
| Màn hình | `{"canon":[{"id":"x","done":false,"runs":[["tiếng Việt 漢字 😀",0]]}]}` | giống hệt (chữ Việt, Nhật, emoji đúng) |
| Nạp bộ máy JS + `yjs_embed.js` (80.832 B) | 50 ms | 78 ms |
| Áp một thao tác (`addBlock`) | 2,6 ms | 0,9 ms |
| Sập / nhật ký lỗi | không | không (`logcat` không có `FATAL`) |

Ghi chú: thời gian đo ở bản **debug** trên giả lập (CPU máy build), lần chạy đầu sau khi mở app, một mẫu mỗi bên; chỉ để so cỡ, không thay cho số trên máy thật. `BigInt` trong QuickJS Android: màn hình đúng nên không thấy thiếu ở ca này (chưa thử ca ngẫu nhiên hội tụ trên Android). Kết luận: cổng chặn chưa thể đóng bằng giả lập, nhưng chưa có dấu hiệu phải quay về phương án 3; vẫn cần một máy Android và một máy iOS thật.

### Kịch bản tay cho chủ dự án (Android và iOS)
Mở màn thử (`spikes/r4-editor/README.md`, mục "Chạy tay"), đặt con trỏ cuối dòng.
1. Tắt "máy kia". Gõ Telex `tieengs Vieetj dduwowngf phoos`; kết quả phải là `tiếng Việt đường phố`.
2. Bật "máy kia" và "hoãn". Gõ lại câu trên chậm rãi: không mất, không lặp chữ; các dấu `•` chỉ xuất hiện ở đầu.
3. Lặp bước 1–2 với VNI (`tie6ng1 Vie6t5 d9u7o7ng2 pho61`).
4. Lặp với bàn phím tiếng Nhật: gõ `kanji`, chọn `漢字`; gõ `nihongo`, chuyển ứng viên vài lần rồi chọn.
5. Tắt "hoãn", làm lại bước 2 và 4: ghi lại có lặp hay không (cho biết việc hoãn có bắt buộc trên máy đó).
6. Thử gợi ý từ, vuốt để gõ, xóa lùi giữa từ đang soạn.

Ghi cho mỗi bước: máy, hệ điều hành, bàn phím, đúng/sai, chụp màn hình khi sai.

## 6. Giấy phép và tình trạng bảo trì (tra ngày 2026-12-25)

| Thư viện | Giấy phép | Tình trạng |
|---|---|---|
| `yjs` 13.6.33 (npm) | MIT | Đang bảo trì (cập nhật 2026-09) |
| `quill` 2.0.3 / `y-quill` 1.0.0 | BSD-3 / MIT | Cập nhật gần nhất 2025-01 / 2024-04 |
| `webview_flutter` 4.14.1 | BSD-3 | Gói chính thức của Flutter (2026-07) |
| `y_crdt` 0.2.0 | MIT | 2 bản (2024-03, 2026-07), một tác giả, ~80 lượt tải/30 ngày |
| `yjs_dart` 1.1.15 | BSD-3 | 12 bản trong 4 ngày (2026-02), một tác giả |
| `flutter_js` 0.8.7 | MIT | Bản mới 2026-01, 40 bản, ~55.000 lượt tải/30 ngày; thư viện Android lấy từ JitPack của bên thứ ba |
| `ydart` 0.0.1 | MIT | Một bản từ 2023-12; không thử |
| OT tự viết | của dự án | Tự bảo trì |

## 7. Chưa làm
- Không thử tự viết FFI tới `yrs` (cần dựng và ký thư viện gốc cho Android và iOS): quá khung spike.
- Không thử `crdt_lf` (CRDT Dart khác): không tương thích Yjs, ngoài ba phương án của Q196.
- Không nối Firestore thật hay Emulator: độ trễ, chi phí giao dịch của OT, và giới hạn ghi một ghi chú còn **chưa đo**; lát đầu của phương án được chọn phải đo trước.
- Mô hình OT trong spike chỉ chạy trong bộ nhớ, chưa có lưu trữ.
- Phương án 4: chưa chạy trên thiết bị; chưa nối `TextField`; chưa thử WebView ẩn (đường lùi khác nếu `flutter_js` hỏng trên máy, **chưa đo**).

## 8. Ảnh hưởng lên `R4-DESIGN.md`
Phương án 4: giữ nguyên thiết kế (`yjsV1`, `updates/`, `compactUpdates` bằng `yjs`).
Nếu phải về phương án 3: `updates/` chứa thao tác có số thứ tự (`format: opsV1`); `state/base` là `blocks[]` kèm số thứ tự đã gộp; `compactUpdates` không cần `yjs`; Rules thêm ràng buộc số thứ tự tăng đúng 1 trong giao dịch; giữ nhật ký đủ lâu cho máy ngoại tuyến. Quyền, hiện diện, bình luận, phiên bản, chuyển dạng và quay lui giữ nguyên.
