# Icon BestMemo — bộ file nguồn

> Tóm tắt: icon chữ B (phương án R1) ghép từ hai tờ giấy, nền mực, vòng hổ phách "hôm nay".
> `svg/` là nguồn duy nhất do team lead cung cấp. `png/` do script sinh ra, không sửa tay.
> Ngày: 2026-11-27. Trạng thái: đã chốt (Quan chọn R1).

## Màu

| Tên | Mã | Dùng cho |
|---|---|---|
| Mực | `#1F2A37` | nền icon bản thật |
| Giấy | `#F6F1E7` | chữ B |
| Hổ phách | `#E0A33A` | vòng "hôm nay" |
| Xanh mòng két | `#2F5D62` | nền bản `dev` (cố ý nằm ngoài bảng màu thương hiệu) |

## File trong `svg/`

| File | Khung | Nền | Dùng cho |
|---|---|---|---|
| `bestmemo-icon.svg` | 1024 vuông, tràn viền, không bo góc | mực, không trong suốt | iOS AppIcon, App Store 1024, Google Play 512, Android icon cũ (trước API 26) |
| `bestmemo-icon-dev.svg` | như trên | xanh mòng két | các vị trí trên, flavor `dev` |
| `ios-dark.svg` | 1024 | trong suốt | iOS giao diện tối (iOS 18+); vạch chữ là phần khoét |
| `ios-tinted.svg` | 1024 | trong suốt | iOS tinted (iOS 18+); chữ B xám sáng, vòng và vạch là phần khoét |
| `android-foreground.svg` | 108 dp (xuất 432 px) | trong suốt | lớp tiền cảnh adaptive icon, dùng chung cho `prod` và `dev` |
| `android-background.svg` | 108 dp | mực | lớp nền adaptive icon, `prod` |
| `android-background-dev.svg` | 108 dp | xanh mòng két | lớp nền adaptive icon, `dev` |
| `android-monochrome.svg` | 108 dp | trong suốt | lớp đơn sắc cho themed icon (Android 13+) |

## Quy tắc

- Không sửa hình trong `svg/`. Mọi thay đổi thiết kế đi qua team lead hoặc Quan và một dòng DECISIONS.
- Icon iOS không có góc bo và không trong suốt: hệ thống tự cắt góc.
- Chữ B trên lớp tiền cảnh Android nằm trong vùng an toàn đường kính 66 dp (đo được: bán kính xa nhất 32,4 dp, giới hạn 33).
- Phần khoét dùng `fill-rule="evenodd"`, không dùng `mask`, để mọi công cụ chuyển SVG sang PNG cho cùng kết quả.
