# Flow ứng dụng & cấu trúc source — Best Note

> Đề xuất v0.1, dựa trên `design/prototype` (162 màn, 14 nhóm chức năng) và `docs/ARCHITECTURE.md`. Chỉ là thiết kế, chưa cài đặt.
> Quy tắc bắt buộc cho mọi màn: một bộ theme dùng chung, **cấm hardcode** màu/bóng/kích thước (`CLAUDE.md`, `.claude/skills/theme-consistency`).
> Mã màn hình prototype chỉ để tra cứu. Khi mâu thuẫn, mã SCR chính thức (`docs/ux/SCREENS.md` trên nhánh `main`) thắng (xem `design/prototype/MAPPING.md`).

## 1. Phạm vi

| Nhóm | Số màn | Ghi chú |
|---|---|---|
| Trong app 1.0 | 149 (đã gồm 6 màn OS ở dưới; trừ 7 màn cài đặt mở rộng `CS-xx` đang xếp ngoài 1.0, xem mục 7) | Auth, workspace, notes, editor, calendar, notifications, sync, plans, settings, sharing |
| Họp trực tiếp (`live`) | 12 | **Ngoài 1.0** (D-73) — để sau, giữ chỗ trong cấu trúc |
| Web ngoài Flutter | 1 | `auth-web-delete` → `web/public/delete-account.html` |
| Do hệ điều hành vẽ (tính trong 149) | 6 | SPLASH, NOTIF-OSPROMPT, NOTIF-PUSH, PLAN-STORE, NOTE-WIDGET, CAL-WIDGET (widget cần code native/`home_widget`, không có màn Flutter) |

## 2. Điều hướng tổng

Ba tab đáy (đã có trong `core/router/app_shell.dart`): **Ghi chú · Lịch · Cài đặt**. Tìm kiếm là màn con của Ghi chú. Chuyển không gian làm việc nằm ở thanh trên của tab Ghi chú.

```mermaid
flowchart TD
  START([Mở app]) --> SESSION{Có phiên đăng nhập?}
  SESSION -- chưa --> ONB[Onboarding]
  SESSION -- rồi --> SHELL
  ONB --> AUTHF[Đăng nhập] --> CONSENT[Đồng ý quyền riêng tư] --> INTRO[Giới thiệu] --> CHOOSE{Tạo hay tham gia?}
  CHOOSE -- tạo --> WSC[Tạo không gian] --> SHELL
  CHOOSE -- tham gia --> JOIN[Dán liên kết mời] --> SHELL
  subgraph SHELL[Khung 3 tab]
    NOTES[Tab Ghi chú]
    CAL[Tab Lịch]
    SET[Tab Cài đặt]
  end
  DL([Deep link: mời / chia sẻ / thông báo]) --> LINKOPEN[Mở liên kết] --> SESSION
```

### 2.1 Tab Ghi chú
```mermaid
flowchart LR
  LIST[Danh sách ghi chú] --> NEW[Tạo mới / mẫu]
  LIST --> SRCH[Tìm kiếm]
  LIST --> FOLD[Thư mục & thẻ]
  LIST --> TRASH[Thùng rác]
  LIST --> ACT[Menu hành động]
  LIST --> EDIT[Trình soạn thảo]
  LIST --> WSW[Chuyển không gian] --> WSS[Cài đặt không gian]
  WSS --> MEM[Thành viên] --> MDET[Chi tiết + đổi vai trò / xóa]
  WSS --> INV[Mời] --> LINKS[Liên kết mời]
  WSS --> TRANSF[Chuyển quyền chủ sở hữu]
  WSS --> WSDEL[Xóa / rời không gian]
  EDIT --> ATT[Đính kèm / ảnh]
  EDIT --> CMT[Bình luận → thread / @nhắc / mồ côi]
  EDIT --> VER[Phiên bản → xem / so sánh / khôi phục / đặt tên]
  EDIT --> PRES[Ai đang xem]
  EDIT --> SHARE[Chia sẻ ghi chú]
```

### 2.2 Tab Lịch
```mermaid
flowchart LR
  MONTH[Tháng] <--> WEEK[Tuần] <--> DAY[Ngày] <--> AGENDA[Danh sách]
  MONTH --> QUICK[Tạo nhanh]
  WEEK --> EDITEV[Tạo / sửa sự kiện]
  EDITEV --> REP[Lặp] & TZ[Múi giờ] & TIME[Giờ] & COL[Màu] & PPL[Người tham gia] & LOC[Địa điểm]
  MONTH --> EVT[Chi tiết sự kiện]
  EVT --> EVNOTE[Tờ họp gắn sự kiện]
  EVT --> SCOPE[Phạm vi: chỉ lần này / từ đây / tất cả]
  EVT --> SHAREE[Chia sẻ sự kiện]
  DAY --> DAILY[Ghi chú ngày] --> TASK[Việc cần làm: gán / hạn / xong]
  MONTH --> GCAL[Lớp lịch Google]
```

### 2.3 Tab Cài đặt
```mermaid
flowchart LR
  SETHOME[Cài đặt] --> PROF[Hồ sơ → đăng xuất]
  SETHOME --> ACCT[Tài khoản → thiết bị / bảo mật / khóa app]
  SETHOME --> LOOK[Giao diện: ngôn ngữ · sáng/tối · cỡ chữ · bố cục · vùng với tới]
  SETHOME --> NTF[Thông báo]
  SETHOME --> SYNCS[Đồng bộ & ngoại tuyến]
  SETHOME --> PLAN[Gói & thanh toán]
  SETHOME --> GC[Google Calendar]
  SETHOME --> PRIV[Quyền riêng tư & dữ liệu]
  SETHOME --> HELP[Trợ giúp · Có gì mới · Giới thiệu · Xuất dữ liệu]
  ACCT --> DEL[Xóa tài khoản: hậu quả → chủ sở hữu → xác nhận → xong]
```

### 2.4 Các luồng người dùng chính (từ `flows.js`)
| Luồng | Chuỗi màn |
|---|---|
| FLOW-01 Lần đầu | Splash → Welcome → Login → Consent → Intro → Choose → Tạo không gian → Ghi chú |
| FLOW-02 Nhận lời mời | Link preview → Link web (chưa cài) / Link open (đã cài, cần đăng nhập) → Join → Danh sách ghi chú |
| FLOW-03 Mời thành viên | Members → Invite → Share-invite → Invite-links (thu hồi) |
| FLOW-04 Cùng sửa | Note list → Edit → Comment → Thread → Version |
| FLOW-05 Họp từ lịch | Month → Week → Quick → Event note → Task |
| FLOW-06 Mất mạng | Offline banner → Edit offline → Sync need-net → Sync pending → Sync status |
| FLOW-07 Thông báo | Notif primer → OS prompt → Push → mở đúng sự kiện/ghi chú |
| FLOW-08 Xóa tài khoản chủ sở hữu | Settings → Info → Owner → Transfer → Confirm → Done |
| FLOW-09 Nâng gói | Plan limit → Upgrade → Store → Current |
| FLOW-10 Google Calendar | Connect → Overlay → Error → Disconnect |
| FLOW-11 Chia sẻ qua liên kết | Share note → Link preview → Link web → Link public |
| FLOW-12..14 Tùy biến, bảo mật | Settings → Lang / Appearance / Text / Layout; Account → Devices → Security |

## 3. Route (go_router)

Mỗi route có thể mở bằng deep link. Màn dạng sheet/dialog (ghi `sheet`) mở bằng `showModalBottomSheet`/`showDialog` chứ không phải route đầy đủ.

```
/welcome  /login  /consent  /intro  /choose
/join/:token                         deep link mời (cần đăng nhập → quay lại)
/s/:token                            liên kết chia sẻ công khai
/ (shell, 3 branch)
  /notes                             danh sách ghi chú
    /notes/search  /notes/folders  /notes/tags  /notes/trash  /notes/templates  /notes/new
    /notes/:id                       trình soạn thảo (?mode=read)
      /notes/:id/comments  /notes/:id/versions  /notes/:id/versions/:vid  /notes/:id/compare
  /calendar                          (?view=month|week|day|agenda)
    /calendar/event/:id  /calendar/event/:id/edit  /calendar/new
    /calendar/day/:date              ghi chú ngày + việc
  /settings
    /settings/profile  /settings/account  /settings/account/delete/{info,owner,confirm,done}
    /settings/{appearance,language,text,layout,reach,notifications,sync,offline,privacy,plan,google,help,about}
    /settings/workspace              cài đặt không gian
    /settings/workspace/{members,members/:uid,invite,invite/links,roles,transfer,delete}
/plan/{upgrade,limit}  /sync/status
```

Quy tắc redirect (một chỗ duy nhất, `core/router/guards.dart`):
1. Chưa đăng nhập → `/welcome`. Đã đăng nhập chưa đồng ý → `/consent`. Chưa có không gian → `/choose`.
2. Phiên hết hạn → `/login?expired=1` rồi quay lại route cũ.
3. Deep link lúc chưa đăng nhập: lưu đích, đăng nhập xong mới đi tiếp.
4. Vai trò (owner/admin/editor/commenter/viewer) điều khiển nút hiển thị trong màn, không tạo route riêng. Quyền thật kiểm bằng Security Rules.

## 4. Cấu trúc source

```
app/lib/
├── main.dart                         khởi tạo Firebase, ProviderScope, MaterialApp.router
├── core/
│   ├── theme/                        tokens.dart · app_theme.dart · brand_colors.dart  ← nguồn màu duy nhất
│   ├── router/                       app_router.dart · app_shell.dart · guards.dart · deep_links.dart
│   ├── widgets/                      thành phần dùng chung: app_icon, app_button, app_sheet, app_dialog,
│   │                                 app_list_tile, avatar, empty_state, error_state, skeleton, banner_offline,
│   │                                 role_badge, scope_badge, toast
│   ├── i18n/                         ARB vi/en/ja, locale_provider
│   ├── a11y/                         font_scale, touch_target (≥ 44 dp), reduced_motion
│   ├── responsive/                   breakpoints compact/medium/expanded, adaptive_scaffold (rail ở ≥ 600 dp)
│   ├── errors/                       AppException, mapper lỗi Firebase → thông điệp người dùng
│   └── utils/                        date_format, rrule, debounce
├── data/
│   ├── local/                        Drift: tables, DAOs, outbox
│   ├── remote/                       Firestore, Storage, Functions (datasource, không chứa UI)
│   ├── sync/                         sync_engine, outbox_worker, conflict_resolver, connectivity
│   ├── models/                       entity bất biến (freezed): User, Workspace, Member, Note, Event, Task, Comment, Version…
│   ├── repositories/                 AuthRepo, WorkspaceRepo, NoteRepo, EventRepo, CommentRepo, ShareRepo, PlanRepo… (giao diện)
│   ├── providers/                    provider/notifier Riverpod DÙNG CHUNG ≥ 2 feature: notes, trash, folders…
│   └── fake/                         bản giả của repository (dữ liệu mẫu, kịch bản lỗi/rỗng); chỉ debug/test
├── features/
│   ├── onboarding/   welcome · consent · intro · choose
│   ├── auth/         login · session_expired · logout · profile
│   ├── account/      account_home · devices · security · applock · delete/{info,owner,confirm,done}
│   ├── workspace/    create · switcher · settings · members · member_detail · invite · invite_links · roles · transfer · leave · delete · join
│   ├── notes/        list · new · templates · folders · tags · trash · actions · quick · attach · image · share_in · search
│   ├── editor/       editor_page · toolbar · presence · readonly · offline · long_note
│   │   ├── comments/ list · new · thread · mention · orphan
│   │   └── versions/ list · view · compare · restore · name · scrub
│   ├── calendar/     month · week · day · agenda · quick · event_detail · event_edit · repeat · timezone · time · color · people · location · scope · delete
│   │   ├── day_notes/ daily · assign · due · done · canvas
│   │   ├── event_notes/ event_note · series · previous · access · deleted · offline
│   │   └── google/   connect · overlay · error · disconnect
│   ├── notifications/ primer · denied · list · settings · reminder
│   ├── sync/         status · pending · conflict · rejected · need_net · offline · loading
│   ├── privacy/      consent · manage · crash · killswitch
│   ├── plans/        current · upgrade · limit · manage · restore
│   ├── sharing/      share_note · share_event · share_invite · link_open · link_public
│   ├── settings/     home · appearance · language · text · layout · reach · gestures · personalize · setup ·
│   │                 region · calendar · notes · quick · storage · scopes · log · help · whatsnew · about · export · report · shortcuts
│   └── live/         (ngoài 1.0) host · start · join · board · minutes · people · replay · end
└── test/             widget test theo feature + golden (sáng/tối, cỡ chữ 100%/200%) + test lint theme
```

Mỗi feature có cùng bộ khung:
```
features/<tên>/
├── <tên>_page.dart        màn hình
├── widgets/               widget chỉ dùng trong feature
├── providers.dart         Riverpod (state, controller)
└── <tên>_routes.dart      GoRoute của feature, gom vào app_router
```
Quy tắc phụ thuộc: `features → data/providers → data/repositories → data/local|remote`. Feature **không** import feature khác, chỉ qua `core` hoặc `data`. Widget dùng ≥ 2 feature thì đưa lên `core/widgets`.

Quy ước provider (đã áp dụng cho notes, trash, folders):
- State chỉ một feature dùng: `features/<tên>/providers.dart`. State hai feature trở lên cùng đọc hoặc ghi (ví dụ danh sách thư mục dùng ở Thư mục, Ghi chú, Tìm kiếm, Thùng rác): đặt ở `data/providers/<tên>_providers.dart`.
- Provider repository mặc định trả bản giả ở debug/test và **ném `UnimplementedError` ở release** cho tới khi nối bản thật; bản giả nằm trong `data/fake/`, không lẫn trong `features/`.
- Notifier tự kiểm quyền (`currentRoleProvider`) và ngoại tuyến, hoàn lại state khi repository lỗi rồi ném exception của miền; giao diện chỉ hiển thị. Security Rules vẫn là kiểm soát thật.
- Thao tác làm đổi dữ liệu của provider khác (xóa thư mục → ghi chú, thùng rác) gọi `ref.invalidate` sau khi thành công và khai báo `dependencies`.
- Kịch bản thử trạng thái (`?state=empty|loading|error`) chỉ có tác dụng ở `kDebugMode`, qua provider override, không đi qua giao diện repository.

Mapping trình soạn thảo: UI do `flutter_quill`/AppFlowy, nội dung là Yjs doc (`data/sync`), theo mục 5 của `ARCHITECTURE.md`.

## 5. Quản lý state & dữ liệu

| Lớp | Công nghệ | Quy ước |
|---|---|---|
| UI | Widget Flutter, màu từ `context.tokens` | Không truy cập Firestore trực tiếp |
| State | Riverpod (`AsyncNotifier`, `StreamProvider`) | Mỗi màn có 3 trạng thái: loading (skeleton), empty, error (có nút thử lại) |
| Domain | Repository | Trả `Stream<T>` từ Drift; ghi vào Drift + outbox |
| Đồng bộ | `sync_engine` | Trạng thái chờ/xung đột/bị từ chối hiển thị ở nhóm `sync/` |
| Phiên | `authStateProvider` | Router lắng nghe để redirect |
| Không gian hiện tại | `currentWorkspaceProvider` | Mọi repository lọc theo `wid` |
| Vai trò | `currentRoleProvider` | Dùng để ẩn/khóa nút; không thay Security Rules |

## 6. Thứ tự làm đề xuất

| Mốc | Nội dung | Màn |
|---|---|---|
| M0 Nền | Theme + brand_colors, router + guards, i18n, responsive, widget chung, CI, test lint theme | — |
| M1 Vào app | onboarding, auth, consent, tạo/tham gia không gian, hồ sơ | ~14 |
| M2 Ghi chú | notes list/new/folders/tags/trash/search, editor cơ bản offline | ~25 |
| M3 Cộng tác | presence, comments, versions, đồng bộ & trạng thái sync | ~30 |
| M4 Lịch | month/week/day, sự kiện, lặp, múi giờ, ghi chú gắn sự kiện, việc | ~32 |
| M5 Không gian | thành viên, vai trò, mời, chuyển quyền, rời/xóa, liên kết chia sẻ | ~25 |
| M6 Thông báo & gói | notifications, privacy, plans, Google Calendar | ~20 |
| M7 Cài đặt & xóa tài khoản | settings (30), account, delete flow | ~34 |
| Sau 1.0 | live meeting (12), widget native | 12 |

Cổng nghiệm thu mỗi mốc: hai lệnh `grep` trong skill theme rỗng · golden sáng/tối · cỡ chữ 200% không vỡ · vùng chạm ≥ 44 dp · mỗi màn đủ loading/empty/error.

## 7. Việc cần chốt trước khi làm
1. Mã SCR chính thức (`docs/ux/SCREENS.md`) chưa có trong nhánh này. Cần lấy từ `main` để đặt tên route/file theo mã chính thức thay vì mã prototype.
2. 18 màn chính thức chỉ là "một phần" của màn prototype khác (ví dụ INV-HOME/INV-EMAIL/INV-PENDING gộp trong `ws-invite`) — quyết định tách sheet nào.
3. Spike Yjs trên Dart và IME tiếng Việt/Nhật (rủi ro lớn nhất của editor, theo ARCHITECTURE mục 3).
4. Bộ cài đặt mở rộng (`CS-xx`, ~17 màn `set-*`) có thuộc 1.0 hay không — hiện MAPPING xếp "ngoài 1.0" cho 7 màn.

## Phụ lục — Bảng tra cứu 162 màn theo feature
Mã prototype → feature chứa nó trong cấu trúc ở mục 4. Tạo tự động từ `design/prototype/assets/js/manifest.js`.

### `account_delete` — 4 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-AUTH-DELETE-CONFIRM` | Xác nhận xóa tài khoản | Must |
| `SCR-AUTH-DELETE-DONE` | Đã xóa tài khoản | Must |
| `SCR-AUTH-DELETE-INFO` | Xóa tài khoản: hậu quả | Must |
| `SCR-AUTH-DELETE-OWNER` | Chủ sở hữu: chuyển quyền hoặc xóa | Must |

### `auth` — 5 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-AUTH-LEGAL` | Chính sách, điều khoản và hỗ trợ | Must |
| `SCR-AUTH-LOGIN` | Đăng nhập | Must |
| `SCR-AUTH-LOGOUT` | Đăng xuất | Must |
| `SCR-AUTH-PROFILE` | Hồ sơ | Must |
| `SCR-AUTH-SESSION-EXPIRED` | Phiên hết hạn | Must |

### `calendar` — 32 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-CAL-AGENDA` | Lịch dạng danh sách | Must |
| `SCR-CAL-COLOR` | Màu sự kiện | Should |
| `SCR-CAL-DAY` | Lịch ngày | Must |
| `SCR-CAL-DELETE` | Xóa sự kiện (lặp / không lặp) | Must |
| `SCR-CAL-EDIT` | Tạo / sửa sự kiện | Must |
| `SCR-CAL-EVENT` | Chi tiết sự kiện | Must |
| `SCR-CAL-INVITEES` | Người tham gia sự kiện | Must |
| `SCR-CAL-LOCATION` | Địa điểm sự kiện | Should |
| `SCR-CAL-MONTH` | Lịch tháng | Must |
| `SCR-CAL-OFFLINE` | Tạo / sửa sự kiện khi ngoại tuyến | Must |
| `SCR-CAL-QUICK` | Tạo sự kiện nhanh | Must |
| `SCR-CAL-REPEAT` | Chọn kiểu lặp lại | Must |
| `SCR-CAL-TIME` | Chọn giờ (bước 15 phút) | Must |
| `SCR-CAL-TZ` | Chọn múi giờ | Must |
| `SCR-CAL-WEEK` | Lịch tuần | Must |
| `SCR-CAL-WIDGET` | Widget lịch trên màn hình chính | Could |
| `SCR-DAY-ASSIGN` | Giao việc và đặt hạn trong ghi chú | Should |
| `SCR-DAY-CANVAS` | Một ngày: ghi chú + sự kiện + việc đến hạn | Should |
| `SCR-DAY-DAILY` | Ghi chú hằng ngày (dùng chung) | Should |
| `SCR-DAY-DONE` | Đánh dấu hoàn thành ở cả lịch và ghi chú | Should |
| `SCR-DAY-DUE` | Công việc có hạn trên lịch | Should |
| `SCR-EVN-ACCESS` | Ai xem và sửa ghi chú sự kiện | Must |
| `SCR-EVN-DELETED` | Sự kiện đã xóa, ghi chú vẫn còn | Should |
| `SCR-EVN-MEETING` | Chế độ họp: bấm giờ chương trình, ghi nhanh quyết định và việc | Should |
| `SCR-EVN-NOTE` | Ghi chú sự kiện — tờ họp | Must |
| `SCR-EVN-OFFLINE` | Ghi chú sự kiện khi ngoại tuyến | Must |
| `SCR-EVN-PREVIOUS` | Ghi chú lần họp trước cạnh lần này | Should |
| `SCR-EVN-SERIES` | Các lần họp của chuỗi lặp — mỗi lần một ghi chú | Should |
| `SCR-GCAL-CONNECT` | Kết nối Lịch Google | Should |
| `SCR-GCAL-DISCONNECT` | Ngắt kết nối Lịch Google và thu hồi quyền | Must |
| `SCR-GCAL-ERROR` | Kết nối Lịch Google hết hạn hoặc lỗi | Should |
| `SCR-GCAL-OVERLAY` | Lịch có lớp Google (chỉ mình tôi thấy) | Should |

### `editor` — 17 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-CMT-LIST` | Danh sách bình luận của ghi chú | Must |
| `SCR-CMT-MENTION` | @nhắc đến thành viên | Should |
| `SCR-CMT-NEW` | Thêm bình luận vào đoạn | Must |
| `SCR-CMT-ORPHAN` | Bình luận khi đoạn bị xóa / khôi phục bản | Must |
| `SCR-CMT-THREAD` | Luồng bình luận | Must |
| `SCR-EDIT-IME` | Gõ tiếng Việt / Nhật (bộ gõ) | Must |
| `SCR-EDIT-LONG` | Ghi chú dài mượt + mục lục nhảy | Must |
| `SCR-EDIT-NOTE` | Trình soạn thảo ghi chú | Must |
| `SCR-EDIT-OFFLINE` | Sửa ngoại tuyến rồi gộp | Must |
| `SCR-EDIT-PRESENCE` | Ai đang xem ghi chú | Must |
| `SCR-EDIT-READONLY` | Ghi chú chỉ đọc theo vai trò | Must |
| `SCR-VER-COMPARE` | So sánh hai phiên bản | Should |
| `SCR-VER-LIST` | Lịch sử phiên bản | Must |
| `SCR-VER-NAME` | Đặt tên phiên bản | Should |
| `SCR-VER-RESTORE` | Khôi phục phiên bản (xác nhận) | Must |
| `SCR-VER-SCRUB` | Thanh trượt dòng thời gian | Could |
| `SCR-VER-VIEW` | Xem nội dung một phiên bản cũ | Must |

### `live (ngoài 1.0)` — 12 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-LIVE-BOARD` | Bảng vẽ họp trực tiếp (Vẽ & ghi) | Should |
| `SCR-LIVE-END` | Kết thúc họp: tóm tắt tự sinh và lưu | Should |
| `SCR-LIVE-HOST` | Ngăn điều khiển của điều phối | Should |
| `SCR-LIVE-JOIN` | Sảnh vào phòng họp (chọn chế độ) | Should |
| `SCR-LIVE-MINUTES` | Biên bản trực tiếp | Must |
| `SCR-LIVE-MODES` | Vai trò × Chế độ × Làn (giải thích tương tác) | Should |
| `SCR-LIVE-OFFLINE` | Rớt mạng giữa họp (lưu cục bộ, gộp khi có lại) | Must |
| `SCR-LIVE-PEOPLE` | Người trong phòng họp | Should |
| `SCR-LIVE-REPLAY` | Phát lại bảng họp | Could |
| `SCR-LIVE-START` | Bắt đầu họp trực tiếp (điều phối) | Should |
| `SCR-LIVE-TYPE` | Gõ nhanh (họp trực tiếp) | Must |
| `SCR-LIVE-WATCH` | Chỉ xem và theo dõi (họp trực tiếp) | Should |

### `notes` — 13 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-NOTE-ACTIONS` | Thao tác ghi chú | Must |
| `SCR-NOTE-ATTACH` | Tệp đính kèm | Could |
| `SCR-NOTE-FOLDERS` | Thư mục | Must |
| `SCR-NOTE-IMAGE` | Chèn và xem ảnh | Should |
| `SCR-NOTE-LIST` | Danh sách ghi chú | Must |
| `SCR-NOTE-NEW` | Tạo ghi chú mới | Must |
| `SCR-NOTE-QUICK` | Ghi chú nhanh | Must |
| `SCR-NOTE-SHARE-IN` | Chia sẻ vào ghi chú | Could |
| `SCR-NOTE-TAGS` | Thẻ | Must |
| `SCR-NOTE-TEMPLATES` | Mẫu ghi chú | Could |
| `SCR-NOTE-TRASH` | Thùng rác | Must |
| `SCR-NOTE-WIDGET` | Widget ghi chú nhanh | Could |
| `SCR-SRCH-HOME` | Tìm kiếm chung (hai tab: Ghi chú, Sự kiện) | Must |

### `notifications` — 11 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-NOTIF-DENIED` | Bật lại thông báo trong cài đặt máy | Must |
| `SCR-NOTIF-LIST` | Thông báo | Should |
| `SCR-NOTIF-OSPROMPT` | Hộp thoại quyền của hệ điều hành | Must |
| `SCR-NOTIF-PRIMER` | Giải thích thông báo | Must |
| `SCR-NOTIF-PUSH` | Màn hình khóa: thông báo đẩy | Must |
| `SCR-NOTIF-REMINDER` | Lời nhắc trước sự kiện | Must |
| `SCR-NOTIF-SETTINGS` | Cài đặt thông báo | Must |
| `SCR-PRIV-CONSENT` | Chia sẻ dữ liệu sử dụng (đồng ý đo lường; trong luồng mở đầu: sau Đăng nhập, trước Giới thiệu) | Must |
| `SCR-PRIV-CRASH` | Báo lỗi không lộ nội dung | Must |
| `SCR-PRIV-KILLSWITCH` | Tính năng tạm thời tắt | Must |
| `SCR-PRIV-MANAGE` | Quyền riêng tư và dữ liệu sử dụng | Must |

### `onboarding` — 4 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-AUTH-INTRO` | Giới thiệu | Must |
| `SCR-AUTH-LANG` | Chào mừng (có nút đổi ngôn ngữ) | Must |
| `SCR-AUTH-SPLASH` | Khởi động (màn của hệ điều hành, không thiết kế) | Must |
| `SCR-AUTH-WELCOME-CHOICE` | Bắt đầu: tạo hay tham gia | Must |

### `plans` — 6 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-PLAN-CURRENT` | Gói hiện tại và giới hạn | Should |
| `SCR-PLAN-LIMIT` | Chạm giới hạn gói | Should |
| `SCR-PLAN-MANAGE` | Điều khoản và quản lý đăng ký | Should |
| `SCR-PLAN-RESTORE` | Khôi phục giao dịch mua | Should |
| `SCR-PLAN-STORE` | Thanh toán qua cửa hàng | Should |
| `SCR-PLAN-UPGRADE` | So sánh và chọn gói | Should |

### `settings` — 30 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-SET-ABOUT` | Trợ giúp và phiên bản | Must |
| `SCR-SET-ACCOUNT` | Tài khoản (trung tâm tài khoản) | Should |
| `SCR-SET-APPEARANCE` | Giao diện sáng/tối | Should |
| `SCR-SET-APPLOCK` | Thiết lập khóa ứng dụng | Could |
| `SCR-SET-CALENDAR` | Cài đặt lịch | Should |
| `SCR-SET-DEVICES` | Thiết bị đã đăng nhập | Should |
| `SCR-SET-EXPORT` | Xuất dữ liệu không gian | Could |
| `SCR-SET-GESTURES` | Cử chỉ và phản hồi | Could |
| `SCR-SET-HELP` | Hỗ trợ (liên hệ, phiên bản app, điều khoản) | Must |
| `SCR-SET-HOME` | Cài đặt | Must |
| `SCR-SET-LANG` | Ngôn ngữ | Must |
| `SCR-SET-LAYOUT` | Bố cục và xoay màn hình | Must |
| `SCR-SET-LOG` | Nhật ký cài đặt | Could |
| `SCR-SET-NOTES` | Cài đặt ghi chú | Could |
| `SCR-SET-OFFLINE` | Dùng khi không có mạng | Should |
| `SCR-SET-PERSONALIZE` | Studio giao diện | Could |
| `SCR-SET-PRIVACY` | Quyền riêng tư và dữ liệu (đồng ý, chính sách, xem lại giới thiệu) | Must |
| `SCR-SET-QUICK` | Bảng cài đặt nhanh | Could |
| `SCR-SET-REACH` | Hiệu chỉnh vùng với tới của ngón cái | Could |
| `SCR-SET-REGION` | Ngôn ngữ và khu vực | Should |
| `SCR-SET-REPORT` | Báo cáo nội dung lạm dụng | Should |
| `SCR-SET-SCOPES` | Phạm vi cài đặt | Should |
| `SCR-SET-SECURITY` | Bảo mật | Could |
| `SCR-SET-SETUP` | Tùy chỉnh lần đầu | Could |
| `SCR-SET-SHORTCUTS` | Phím tắt iPad | Could |
| `SCR-SET-STORAGE` | Dung lượng trên máy | Should |
| `SCR-SET-SYNC` | Cài đặt đồng bộ | Should |
| `SCR-SET-TEXT` | Cỡ chữ và trợ năng | Must |
| `SCR-SET-WHATSNEW` | Có gì mới | Should |
| `SCR-SET-WSADMIN` | Cài đặt không gian (quản trị) | Should |

### `sharing` — 7 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-LINK-OPEN` | App mở liên kết | Must |
| `SCR-LINK-PREVIEW` | Xem trước liên kết trong chat Zalo/LINE | Must |
| `SCR-LINK-PUBLIC` | Trang liên kết công khai chỉ đọc | Could |
| `SCR-LINK-WEB` | Trang đích web khi chưa cài app | Must |
| `SCR-SHARE-EVENT` | Chia sẻ sự kiện | Must |
| `SCR-SHARE-INVITE` | Gửi liên kết mời qua Zalo, LINE | Must |
| `SCR-SHARE-NOTE` | Chia sẻ ghi chú | Must |

### `sync` — 7 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-SYNC-CONFLICT` | Gộp thay đổi (xung đột) | Must |
| `SCR-SYNC-LOADING` | Mở app thấy ngay dữ liệu đã lưu | Must |
| `SCR-SYNC-NEEDNET` | Thao tác nào cần mạng | Should |
| `SCR-SYNC-OFFLINE` | Xem dữ liệu đã tải khi ngoại tuyến | Must |
| `SCR-SYNC-PENDING` | Thay đổi chưa đồng bộ | Must |
| `SCR-SYNC-REJECTED` | Thay đổi bị từ chối | Must |
| `SCR-SYNC-STATUS` | Trung tâm đồng bộ | Must |

### `web (ngoài Flutter)` — 1 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-AUTH-WEB-DELETE` | Trang web yêu cầu xóa tài khoản | Must |

### `workspace` — 13 màn

| Mã prototype | Tên | Ưu tiên |
|---|---|---|
| `SCR-WS-CREATE` | Tạo không gian làm việc | Must |
| `SCR-WS-DELETE` | Xóa không gian làm việc | Must |
| `SCR-WS-INVITE` | Mời thành viên (liên kết và email) | Must |
| `SCR-WS-INVITE-LINKS` | Liên kết mời, hạn dùng, thu hồi | Must |
| `SCR-WS-JOIN` | Tham gia từ lời mời | Must |
| `SCR-WS-LEAVE` | Rời không gian làm việc | Must |
| `SCR-WS-MEMBER-DETAIL` | Chi tiết thành viên: đổi vai trò, xóa | Must |
| `SCR-WS-MEMBERS` | Danh sách thành viên và vai trò | Must |
| `SCR-WS-ROLES` | Vai trò và quyền (ma trận tương tác) | Must |
| `SCR-WS-SETTINGS` | Cài đặt không gian làm việc | Must |
| `SCR-WS-SWITCHER` | Chuyển nhanh không gian làm việc | Must |
| `SCR-WS-TRANSFER` | Chuyển quyền chủ sở hữu — chọn người nhận | Must |
| `SCR-WS-TRANSFER-CONFIRM` | Xác nhận chuyển quyền chủ sở hữu (giữ để xác nhận) | Must |