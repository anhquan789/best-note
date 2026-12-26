# Q81: gợi ý thiết lập lần đầu một lần sau đăng nhập

> Nhánh: `feat/wire-setup-offer` · Ngày: 2026-12-11 · Gói: WP-15 · Màn: `SCR-SET-SETUP` (prototype `12-settings-more/set-setup.html`; luồng ở `flows.js`). Prototype không có màn gợi ý riêng nên bảng gợi ý dùng lại khung bảng đáy chung (`showEventSheet`).

## Thay đổi
- Mới `SetupOfferHost` (`core/widgets/setup_offer.dart`) bọc khung điều hướng chính trong router. Ngay khi khung hiện ra (tức đã đăng nhập, đồng ý, chọn không gian) và **vừa đăng nhập trong lần chạy này**, nếu `shouldOfferSetup` thì hiện bảng "Tùy chỉnh nhanh cho bạn" với **Thiết lập ngay** (mở `/settings/setup`) và **Để sau**.
- Hỏi đúng một lần: ghi nhận ngay lúc hỏi (`setup_offered`, phạm vi máy này), nên "Để sau", vuốt đóng, chạm ra ngoài hay bỏ dở màn thiết lập đều không hỏi lại. Hoàn tất hoặc "Bỏ qua tất cả" ở màn thiết lập (`setup_done`) cũng không hỏi. "Làm lại" trong màn thiết lập không làm gợi ý hiện lại. Vẫn làm sau được ở Cài đặt › Tùy chỉnh lần đầu.
- `shouldOfferSetup` giờ là `!setupDone && !offered` (nối hàm, gỡ 2 dòng allowlist: `shouldOfferSetup`, `setupDoneProvider`).
- `SessionNotifier.signedInThisRun`: chỉ `signIn()` bật cờ, `signOut()` tắt; phiên được khôi phục hay màn dựng sẵn trong test không bị gợi ý.
- ARB mới (vi/en/ja): `setupOfferTitle/Text/Start/Later`, `settingsMoreLabelSetupOffered` (tên cài đặt trong nhật ký).
- Một bài kiểm router cũ (`note_lock_router_test`) gọi `signIn()` nên được đánh dấu "đã gợi ý" trước khi chạy.

## Kiểm thử (`test/settings_more2/setup_offer_test.dart`, viết trước)
Logic `shouldOfferSetup` (offered, done, làm lại); lần đầu hiện bảng; "Thiết lập ngay" mở màn thiết lập và mở lại app thì không hiện; "Để sau" không chuyển màn và lần sau không hiện; chạm ra ngoài cũng tính; đã xong từ trước thì không hiện; không phải vừa đăng nhập thì không hiện; ja/en; Semantics; 200% + nền tối; và trong ứng dụng thật (`BestNoteApp`) vừa đăng nhập vào Ghi chú thì được gợi ý và bấm Thiết lập ngay vào đúng màn.

## Ảnh chụp
Tab Ghi chú ngay sau khi mở khóa, iPhone 17 Pro:
| | Sáng | Tối |
|---|---|---|
| vi | ![vi sáng](screenshots/offer-vi-light.png) | ![vi tối](screenshots/offer-vi-dark.png) |
| ja | ![ja sáng](screenshots/offer-ja-light.png) | ![ja tối](screenshots/offer-ja-dark.png) |

## Giới hạn
Vì Firebase Auth chưa nối, "vừa đăng nhập" dựa vào lần gọi `signIn()` của luồng đăng nhập hiện có. Cài đặt `setup_offered` thuộc phạm vi máy này nên đổi thiết bị sẽ được gợi ý lại một lần (giống `setup_done`). Bảng gợi ý chưa có trong prototype, dùng khung bảng đáy chung.
