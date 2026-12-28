# Bảng duyệt bản dịch en/ja

> Tệp này SINH RA từ `app/lib/l10n/app_{vi,en,ja}.arb` bằng `python3 tool/i18n_review_sheet.py`; đừng sửa tay ở đây.

## Cách duyệt

1. Đọc từng dòng: cột **vi** là bản gốc, cột **en** và **ja** là bản cần duyệt; cột **Ngữ cảnh** cho biết chuỗi hiện ở đâu (nếu trống thì dùng nhóm theo tiền tố khóa).
2. Giữ nguyên mọi tham số dạng `{ten}` và cú pháp số nhiều/chọn `{n, plural, one{...} other{...}}`; chỉ dịch phần chữ.
3. Cột **Ghi chú** đánh dấu dòng cần nhìn kỹ: `thiếu en/ja`, `en/ja giống vi` (có thể chưa dịch), `tham số lệch` (tham số khác bản vi).
4. Chỗ cần sửa: ghi lại khóa và bản đề xuất, rồi gửi bằng PR sửa `app/lib/l10n/app_en.arb` hoặc `app_ja.arb` (hoặc gửi danh sách khóa + bản đề xuất cho dev để tạo PR). Sau khi ARB đổi, chạy lại script để làm mới bảng.
5. Nhóm **Văn bản pháp lý** (điều khoản, quyền riêng tư, xóa dữ liệu) cần luật sư hoặc người bản ngữ có chuyên môn rà, không chỉ rà ngôn ngữ thường.

Tổng: 3879 chuỗi; pháp lý 53; có tham số/số nhiều 380; còn lại 3446; cần nhìn kỹ (có ghi chú) 46.

## Văn bản pháp lý (cần chuyên gia) (53)

| Khóa | Nhóm | Ngữ cảnh | vi | en | ja | Tham số | Ghi chú |
|---|---|---|---|---|---|---|---|
| `privacyLegal` | privacy | (nhóm: privacy) | Chính sách riêng tư và điều khoản | Privacy policy and terms | プライバシーポリシーと利用規約 |  |  |
| `authDelInfo0Title` | auth | (nhóm: auth) | Ghi chú, lịch và việc của riêng bạn bị xóa | Your own notes, calendar and tasks are deleted | あなた個人のノート、予定、タスクが削除されます |  |  |
| `authDelInfo0Text` | auth | (nhóm: auth) | Ghi chú, sự kiện, việc, thẻ, mẫu và thư mục trong không gian cá nhân của bạn trên máy chủ bị xóa vĩnh viễn, không khôi phục được. Muốn giữ bản sao, hãy chọn “Xuất dữ liệu trước” bên dưới. | Notes, events, tasks, tags, templates and folders in your personal workspace on the server are permanently deleted and cannot be restored. To keep a copy, choose “Export data first” below. | サーバー上の個人ワークスペースにあるノート、予定、タスク、タグ、テンプレート、フォルダは完全に削除され、元に戻せません。コピーを残すには、下の「先にデータをエクスポート」を選んでください。 |  |  |
| `authDelInfo1Title` | auth | (nhóm: auth) | Hồ sơ, ảnh và email của bạn bị xóa | Your profile, photo and email are deleted | プロフィール、写真、メールが削除されます |  |  |
| `authDelInfo1Text` | auth | (nhóm: auth) | Tên, ảnh đại diện, email và cài đặt cá nhân bị xóa khỏi hệ thống. Bạn không đăng nhập lại được bằng tài khoản này. | Your name, avatar, email and personal settings are removed from the system. You can't sign in with this account again. | 名前、アイコン、メール、個人設定がシステムから削除されます。このアカウントで再ログインすることはできません。 |  |  |
| `authDelInfo2Title` | auth | (nhóm: auth) | Bạn bị loại khỏi mọi không gian làm việc | You're removed from every workspace | すべてのワークスペースから外されます |  |  |
| `authDelInfo2Text` | auth | (nhóm: auth) | Bạn rời mọi không gian chung. Không gian bạn làm chủ phải chuyển quyền hoặc xóa trước (bước tiếp theo). | You leave every shared workspace. Workspaces you own must be transferred or deleted first (next step). | すべての共有ワークスペースから退出します。あなたがオーナーのワークスペースは、先にオーナー権限の移譲か削除が必要です（次のステップ）。 |  |  |
| `authDelInfo3Title` | auth | (nhóm: auth) | Nội dung bạn tạo ở lại cho team | What you created stays for your team | あなたが作成した内容はチームに残ります |  |  |
| `authDelInfo3Text` | auth | (nhóm: auth) | Ghi chú, bình luận bạn đã viết trong không gian chung vẫn ở lại để team không mất việc. Tên bạn hiển thị là “Thành viên cũ”. | Notes and comments you wrote in shared workspaces stay so your team doesn't lose work. Your name shows as “Former member”. | 共有ワークスペースで書いたノートとコメントは、チームの作業が失われないよう残ります。あなたの名前は「元メンバー」と表示されます。 |  |  |
| `authDelInfo4Title` | auth | (nhóm: auth) | Cách đăng nhập của bạn mất hiệu lực | Your sign-in stops working | このログイン方法は使えなくなります |  |  |
| `authDelInfo4Text` | auth | (nhóm: auth) | Nếu bạn đăng nhập bằng Apple, quyền Sign in with Apple đã cấp cho app bị thu hồi; nếu thu hồi lỗi, việc xóa dừng lại để bạn thử lại. Đăng nhập Google chỉ mất vì tài khoản bị xóa. | If you sign in with Apple, the Sign in with Apple access you granted the app is revoked; if revoking fails, deletion stops so you can retry. Google sign-in simply ends because the account is deleted. | Appleでログインしている場合、アプリに付与したAppleでサインインの権限は取り消されます。取り消しに失敗すると削除は中断され、再試行できます。Googleログインはアカウント削除により使えなくなるだけです。 |  |  |
| `authDelInfo5Title` | auth | (nhóm: auth) | Bạn bị đăng xuất, dữ liệu trên máy được giữ | You're signed out; data on this device is kept | ログアウトされますが、端末のデータは残ります |  |  |
| `authDelInfo5Text` | auth | (nhóm: auth) | Bạn bị đăng xuất khỏi thiết bị này. Dữ liệu đang có trên máy KHÔNG bị xóa; chỉ dữ liệu trên máy chủ bị xóa. Thời hạn xóa hoàn toàn trên máy chủ theo Chính sách quyền riêng tư. | You're signed out of this device. Data currently on the device is NOT erased; only server data is deleted. Complete deletion on the server follows the Privacy Policy. | この端末からログアウトされます。端末にあるデータは消去されません。削除されるのはサーバー上のデータだけです。サーバーでの完全削除はプライバシーポリシーに従います。 |  |  |
| `authDelInfoTitle` | auth | (nhóm: auth) | Xóa tài khoản | Delete account | アカウントを削除 |  |  |
| `authDelInfoKeep` | auth | (nhóm: auth) | Giữ tài khoản | Keep my account | アカウントを残す |  |  |
| `authDelInfoContinue` | auth | (nhóm: auth) | Tiếp tục xóa | Continue deleting | 削除を続ける |  |  |
| `authDelInfoHeading` | auth | (nhóm: auth) | Trước khi xóa, bạn nên biết | Before you delete, know this | 削除する前にご確認ください |  |  |
| `authDelInfoLead` | auth | (nhóm: auth) | Việc này không hoàn tác được. Chạm từng mục để xem chi tiết. | This can't be undone. Tap each item for details. | この操作は元に戻せません。各項目をタップして詳細を確認してください。 |  |  |
| `authDelInfoExportAsk` | auth | (nhóm: auth) | Muốn giữ bản sao dữ liệu? | Want to keep a copy of your data? | データのコピーを残しますか？ |  |  |
| `authDelInfoExport` | auth | (nhóm: auth) | Xuất dữ liệu trước | Export data first | 先にデータをエクスポート |  |  |
| `authDelInfoAccount` | auth | (nhóm: auth) | Bạn đang xóa tài khoản {email}. | You are deleting the account {email}. | アカウント {email} を削除しようとしています。 | {email} |  |
| `authLegalTabPrivacy` | auth | (nhóm: auth) | Quyền riêng tư | Privacy | プライバシー |  |  |
| `authLegalTabTerms` | auth | (nhóm: auth) | Điều khoản | Terms | 利用規約 |  |  |
| `authLegalTabSupport` | auth | (nhóm: auth) | Hỗ trợ | Support | サポート |  |  |
| `authLegalP1Title` | auth | (nhóm: auth) | Chúng tôi thu thập gì | What we collect | 収集する情報 |  |  |
| `authLegalP1Text` | auth | (nhóm: auth) | Tên, email và ảnh từ tài khoản Google/Apple khi bạn cho phép; nội dung ghi chú, lịch bạn tạo; thông tin thiết bị cần để đồng bộ. | Name, email and photo from your Google/Apple account when you allow it; the notes and events you create; device information needed for sync. | 許可した場合のGoogle/Appleアカウントの名前・メール・写真、作成したノートと予定、同期に必要な端末情報。 |  |  |
| `authLegalP2Title` | auth | (nhóm: auth) | Dùng dữ liệu để làm gì | How we use data | データの利用目的 |  |  |
| `authLegalP2Text` | auth | (nhóm: auth) | Chỉ để vận hành app: đăng nhập, đồng bộ, thông báo. Không bán dữ liệu và không dùng nội dung ghi chú để quảng cáo. | Only to run the app: sign-in, sync, notifications. We don't sell data or use note content for advertising. | アプリの運用（ログイン、同期、通知）のみに使用します。データを販売したり、ノートの内容を広告に使うことはありません。 |  |  |
| `authLegalP3Title` | auth | (nhóm: auth) | Chia sẻ với ai | Who we share with | 共有先 |  |  |
| `authLegalP3Text` | auth | (nhóm: auth) | Thành viên cùng không gian làm việc thấy nội dung theo vai trò. Nhà cung cấp hạ tầng chỉ xử lý theo hợp đồng. | Members of the same workspace see content according to their role. Infrastructure providers process data only under contract. | 同じワークスペースのメンバーは、ロールに応じて内容を閲覧できます。インフラ事業者は契約の範囲でのみデータを処理します。 |  |  |
| `authLegalP4Title` | auth | (nhóm: auth) | Quyền của bạn và xóa dữ liệu | Your rights and deleting data | あなたの権利とデータの削除 |  |  |
| `authLegalP4Text` | auth | (nhóm: auth) | Bạn có thể xuất dữ liệu và xóa tài khoản ngay trong app. Thời hạn xóa hoàn tất theo Chính sách quyền riêng tư. | You can export your data and delete your account in the app. The deletion period follows the Privacy Policy. | データのエクスポートとアカウント削除は、アプリで行えます。削除完了までの期間はプライバシーポリシーに従います。 |  |  |
| `authLegalT1Title` | auth | (nhóm: auth) | Chấp nhận điều khoản | Accepting the terms | 規約への同意 |  |  |
| `authLegalT1Text` | auth | (nhóm: auth) | Khi đăng nhập và dùng app, bạn đồng ý với các điều khoản này. Nếu không đồng ý, vui lòng không dùng app. | By signing in and using the app you agree to these terms. If you don't agree, please don't use the app. | ログインしてアプリを利用すると、本規約に同意したものとみなされます。同意しない場合は、アプリを利用しないでください。 |  |  |
| `authLegalT2Title` | auth | (nhóm: auth) | Tài khoản và không gian | Accounts and workspaces | アカウントとワークスペース |  |  |
| `authLegalT2Text` | auth | (nhóm: auth) | Bạn chịu trách nhiệm về tài khoản của mình. Chủ sở hữu quản lý thành viên và quyền trong không gian làm việc. | You're responsible for your account. Owners manage members and permissions in a workspace. | アカウントの管理はご自身の責任です。オーナーがワークスペースのメンバーと権限を管理します。 |  |  |
| `authLegalT3Title` | auth | (nhóm: auth) | Nội dung của bạn | Your content | あなたのコンテンツ |  |  |
| `authLegalT3Text` | auth | (nhóm: auth) | Nội dung thuộc về bạn và team của bạn. Không đăng nội dung vi phạm pháp luật hoặc lạm dụng người khác. | Content belongs to you and your team. Don't post anything unlawful or abusive toward others. | コンテンツはあなたとチームのものです。違法な内容や他人への嫌がらせとなる内容を投稿しないでください。 |  |  |
| `authLegalT4Title` | auth | (nhóm: auth) | Chấm dứt và thay đổi | Ending and changes | 終了と変更 |  |  |
| `authLegalT4Text` | auth | (nhóm: auth) | Bạn có thể xóa tài khoản bất cứ lúc nào. Khi điều khoản thay đổi quan trọng, app sẽ thông báo trước. | You can delete your account at any time. When the terms change significantly, the app tells you in advance. | アカウントはいつでも削除できます。規約に重要な変更がある場合は、事前にアプリでお知らせします。 |  |  |
| `authLegalS1Title` | auth | (nhóm: auth) | Liên hệ hỗ trợ | Contact support | サポートへの連絡 |  |  |
| `authLegalS1Text` | auth | (nhóm: auth) | Gửi email và kèm số phiên bản bên dưới để chúng tôi hỗ trợ nhanh hơn. Hỗ trợ bằng tiếng Việt, English, 日本語 (giờ làm việc). | Email us and include the version number below so we can help faster. Support in Tiếng Việt, English and 日本語 (business hours). | 下記のバージョン番号を添えてメールをお送りください。対応が早くなります。ベトナム語、英語、日本語に対応（営業時間内）。 |  |  |
| `authLegalS1TextNoEmail` | auth | (nhóm: auth) | Bản này chưa có địa chỉ email hỗ trợ. Khi có, địa chỉ sẽ hiện ở đây; hãy gửi kèm số phiên bản bên dưới. | This version doesn't have a support email yet. When it does, the address will appear here; include the version number below when you write. | このバージョンにはまだサポート用メールアドレスがありません。用意でき次第ここに表示します。ご連絡の際は下記のバージョン番号を添えてください。 |  |  |
| `authLegalS2Title` | auth | (nhóm: auth) | Báo cáo nội dung lạm dụng | Report abusive content | 不適切なコンテンツの報告 |  |  |
| `authLegalS2Text` | auth | (nhóm: auth) | Gặp nội dung hoặc người dùng lạm dụng? Gửi báo cáo từ trong app chưa mở ở bản này. | Seen abusive content or users? Sending a report from inside the app is not available in this version. | 不適切なコンテンツやユーザーを見つけましたか？アプリ内からの報告送信は、このバージョンではまだ利用できません。 |  |  |
| `authLegalS3Text` | auth | (nhóm: auth) | Xóa trong app (Hồ sơ › Xóa tài khoản). Nếu không còn thiết bị, cài lại app trên máy khác, đăng nhập rồi xóa; gửi yêu cầu xóa qua web chưa mở. | Delete in the app (Profile › Delete account). If you no longer have the device, reinstall the app on another one, sign in, then delete; sending a deletion request on the web is not available yet. | アプリ（プロフィール › アカウントを削除）で削除します。端末がない場合は、別の端末にアプリを入れ直してログインしてから削除してください。Webからの削除リクエストはまだ利用できません。 |  |  |
| `authLegalTitle` | auth | (nhóm: auth) | Pháp lý và hỗ trợ | Legal and support | 法務とサポート |  |  |
| `authLegalDraftNote` | auth | (nhóm: auth) | Đây là bản nháp, chưa phải văn bản chính thức. Khi có bản chính thức, nội dung này sẽ được thay. Trang mở theo ngôn ngữ giao diện của bạn. | This is a draft, not the official text yet. When the official version is ready, this content will be replaced. The page opens in your interface language. | これは草案であり、正式な文書ではありません。正式版ができたら、この内容は差し替えられます。ページはアプリの表示言語で開きます。 |  |  |
| `authLegalUpdated` | auth | (nhóm: auth) | Cập nhật lần cuối: 25/10/2026 (bản nháp) | Last updated: 25/10/2026 (draft) | 最終更新：2026年10月25日（草案） |  |  |
| `authLegalAddressNote` | auth | (nhóm: auth) | Địa chỉ thử — chờ tên miền thật | Test address — waiting for the real domain | テスト用アドレス — 本番ドメイン待ち |  |  |
| `authLegalCopyEmail` | auth | (nhóm: auth) | Sao chép email | Copy email | メールアドレスをコピー |  |  |
| `authLegalCopyVersion` | auth | (nhóm: auth) | Sao chép phiên bản: {v} | Copy version: {v} | バージョンをコピー：{v} | {v} |  |
| `authLegalCopiedVersion` | auth | (nhóm: auth) | Đã sao chép phiên bản {v} | Copied version {v} | バージョン {v} をコピーしました | {v} |  |

## Chuỗi có tham số hoặc số nhiều (380)

| Khóa | Nhóm | Ngữ cảnh | vi | en | ja | Tham số | Ghi chú |
|---|---|---|---|---|---|---|---|
| `aboutVersionLine` | about | (nhóm: about) | Phiên bản {version} | Version {version} | バージョン {version} | {version} |  |
| `aboutCopyright` | about | (nhóm: about) | © 2026 {app} | © 2026 {app} | © 2026 {app} | {app} | en giống vi; ja giống vi |
| `languageFormatLine` | language | (nhóm: language) | Ngày: {date} · Số: {number} | Date: {date} · Number: {number} | 日付：{date} · 数値：{number} | {date}, {number} |  |
| `noteActLockedLabel` | note | (nhóm: note) | {title}, đã khóa | {title}, locked | {title}、ロック中 | {title} |  |
| `noteActToastMoved` | note | (nhóm: note) | Đã chuyển vào “{folder}” | Moved to “{folder}” | 「{folder}」に移動しました | {folder} |  |
| `noteActSemanticsMore` | note | (nhóm: note) | Thao tác ghi chú: {title} | Note actions: {title} | ノートの操作：{title} | {title} |  |
| `pinnedOpenLabel` | pinned | (nhóm: pinned) | Mở ghi chú {title} | Open note {title} | ノート「{title}」を開く | {title} |  |
| `quickStats` | quick | (nhóm: quick) | {chars} ký tự · {words} từ | {chars} characters · {words} words | {chars}文字 · {words}語 | {chars}, {words} |  |
| `quickSavedIn` | quick | (nhóm: quick) | “{first}” | “{first}” | 「{first}」 | {first} | en giống vi |
| `noteViewsPinned` | note | (nhóm: note) | {title}, đã ghim | {title}, pinned | {title}、ピン留め中 | {title} |  |
| `noteViewsMatches` | note | (nhóm: note) | {n} ghi chú khớp | {n} notes match | {n}件のノートが一致 | {n} |  |
| `noteViewsCreated` | note | (nhóm: note) | Đã tạo “{name}” | Created “{name}” | 「{name}」を作成しました | {name} |  |
| `noteViewsDeleteTitle` | note | (nhóm: note) | Xóa “{name}”? | Delete “{name}”? | 「{name}」を削除しますか？ | {name} |  |
| `noteViewsDeleteLabel` | note | (nhóm: note) | Xóa thư mục {name} | Delete folder {name} | フォルダー「{name}」を削除 | {name} |  |
| `pinnedPinLabel` | pinned | (nhóm: pinned) | Ghim {title} | Pin {title} | 「{title}」をピン留め | {title} |  |
| `pinnedUnpinLabel` | pinned | (nhóm: pinned) | Bỏ ghim {title} | Unpin {title} | 「{title}」のピン留めを外す | {title} |  |
| `noteStyleColorLabel` | note | (nhóm: note) | Màu {name} | Color {name} | 色：{name} | {name} |  |
| `noteStyleIconLabel` | note | (nhóm: note) | Biểu tượng {name} | Icon {name} | アイコン：{name} | {name} |  |
| `noteViewsSortedBy` | note | (nhóm: note) | Sắp theo: {name} | Sorted by: {name} | 並べ替え：{name} | {name} |  |
| `noteViewsRuleEditedWithin` | note | (nhóm: note) | Sửa trong {days} ngày | Edited in the last {days} days | 過去{days}日以内に編集 | {days} |  |
| `noteViewsRuleEditedBetween` | note | (nhóm: note) | Sửa từ {from} đến {to} | Edited {from} to {to} | {from}〜{to}に編集 | {from}, {to} |  |
| `newNoteViewOnlyText` | new | (nhóm: new) | Vai trò hiện tại của bạn ở {name} chưa cho tạo ghi chú. Nhờ Quản trị viên nâng quyền, hoặc chuyển sang không gian làm việc khác. | Your current role in {name} can’t create notes. Ask an admin to raise your access, or switch to another workspace. | {name}での現在の役割ではノートを作成できません。管理者に権限の変更を依頼するか、別のワークスペースに切り替えてください。 | {name} |  |
| `tplSaveNote` | tpl | (nhóm: tpl) | Mẫu mới lấy nội dung của mẫu “{name}” và dùng chung cho cả không gian làm việc. | The new template copies “{name}” and is shared with the whole workspace. | 新しいテンプレートは「{name}」の内容を引き継ぎ、ワークスペース全体で共有されます。 | {name} |  |
| `tplSaved` | tpl | (nhóm: tpl) | Đã lưu mẫu “{name}” | Template “{name}” saved | テンプレート「{name}」を保存しました | {name} |  |
| `tplDeleted` | tpl | (nhóm: tpl) | Đã xóa mẫu “{name}” | Template “{name}” deleted | テンプレート「{name}」を削除しました | {name} |  |
| `tplActions` | tpl | (nhóm: tpl) | Thao tác mẫu {name} | Template actions: {name} | テンプレートの操作：{name} | {name} |  |
| `notesCount` | notes | (nhóm: notes) | {n} ghi chú | {n} notes | {n}件のノート | {n} |  |
| `notesClearFilter` | notes | (nhóm: notes) | Bỏ lọc #{label} | Clear filter #{label} | フィルター #{label} を解除 | {label} |  |
| `calTzStartAt` | cal | (nhóm: cal) | Giờ bắt đầu ở {zone}: {time} | Start time in {zone}: {time} | {zone}での開始時刻: {time} | {zone}, {time} |  |
| `calShownUpTo` | cal | (nhóm: cal) | Đã hiện đến {date} | Showing up to {date} | {date}まで表示 | {date} |  |
| `calEventLabel` | cal | (nhóm: cal) | {title}, {time} | {title}, {time} | {title}、{time} | {title}, {time} | en giống vi |
| `calTimeRange` | cal | (nhóm: cal) | {start} đến {end} | {start} to {end} | {start}〜{end} | {start}, {end} |  |
| `calQuickCreated` | cal | (nhóm: cal) | Đã tạo “{title}” | Created “{title}” | 「{title}」を作成しました | {title} |  |
| `calStartsIn` | cal | (nhóm: cal) | Bắt đầu sau {d} | Starts in {d} | {d}後に開始 | {d} |  |
| `calRemaining` | cal | (nhóm: cal) | Đang diễn ra · còn {d} | Happening now · {d} left | 進行中 · 残り{d} | {d} |  |
| `calDeleted` | cal | (nhóm: cal) | Đã xóa “{title}” | Deleted “{title}” | 「{title}」を削除しました | {title} |  |
| `calDeleteNotifies` | cal | (nhóm: cal) | {n} người tham gia sẽ nhận thông báo hủy. | {n} attendees will be notified of the cancellation. | 参加者{n}人にキャンセルが通知されます。 | {n} |  |
| `calConflictText` | cal | (nhóm: cal) | Bản mới có tên “{remoteTitle}”. Bạn muốn giữ bản nào? | The new version is named “{remoteTitle}”. Which one do you want to keep? | 新しい版の名前は「{remoteTitle}」です。どちらを残しますか？ | {remoteTitle} |  |
| `calDeleteConflict` | cal | (nhóm: cal) | Sự kiện vừa được sửa ở nơi khác (“{remoteTitle}”). Bạn vẫn muốn xóa bản mới này? | The event was just edited elsewhere (“{remoteTitle}”). Do you still want to delete this newer version? | 予定が別の場所で編集されました（「{remoteTitle}」）。この新しい版を削除しますか？ | {remoteTitle} |  |
| `calRepeatOnWeekday` | cal | (nhóm: cal) | Vào {dow} | On {dow} | {dow} | {dow} |  |
| `calRepeatOnDay` | cal | (nhóm: cal) | Vào ngày {day} mỗi tháng | On day {day} of every month | 毎月{day}日 | {day} |  |
| `calInviteeRemove` | cal | (nhóm: cal) | Bỏ {name} | Remove {name} | {name}を外す | {name} |  |
| `calPeopleCount` | cal | (nhóm: cal) | {n} người | {n} people | {n}人 | {n} |  |
| `colorSheetPreview` | color | (nhóm: color) | {range} · {name} | {range} · {name} | {range} · {name} | {range}, {name} | en giống vi; ja giống vi |
| `dayDailyNoneReadOnly` | day | (nhóm: day) | Chưa có ghi chú cho {dm} | No note yet for {dm} | {dm}のノートはまだありません | {dm} |  |
| `dayDailyNone` | day | (nhóm: day) | Chưa có — chạm để viết ghi chú cho {dm} | None yet — tap to write a note for {dm} | まだありません — タップして{dm}のノートを書く | {dm} |  |
| `dayOverdueMore` | day | (nhóm: day) | và {n} việc quá hạn khác | and {n} more overdue tasks | ほか{n}件の期限切れタスク | {n} |  |
| `daySummary` | day | (nhóm: day) | {events} sự kiện · {open}/{total} việc còn lại | {events} events · {open}/{total} tasks left | 予定{events}件 · タスク残り{open}/{total} | {events}, {open}, {total} |  |
| `dayAddTaskFor` | day | (nhóm: day) | Hạn: {day} | Due: {day} | 期限：{day} | {day} |  |
| `dayTaskDone` | day | (nhóm: day) | Hoàn thành: {title} | Completed: {title} | 完了：{title} | {title} |  |
| `dayTaskOpen` | day | (nhóm: day) | Chưa xong: {title} | Not done: {title} | 未完了：{title} | {title} |  |
| `meetFindFiltersWithCount` | meet | (nhóm: meet) | Bộ lọc · {n} | Filters · {n} | フィルター · {n} | {n} |  |
| `meetFindSummary` | meet | (nhóm: meet) | {n} cuộc họp có ghi chú khớp | {n} meetings with matching notes | 一致するノートのある会議：{n}件 | {n} |  |
| `meetFindShow` | meet | (nhóm: meet) | Xem {n} cuộc họp | View {n} meetings | {n}件の会議を見る | {n} |  |
| `meetFindRemoveFilter` | meet | (nhóm: meet) | Bỏ lọc {what} | Clear filter {what} | フィルター「{what}」を解除 | {what} |  |
| `meetFindResultLabel` | meet | (nhóm: meet) | {title}, {when} | {title}, {when} | {title}、{when} | {title}, {when} | en giống vi |
| `meetingAll` | meeting | (nhóm: meeting) | Tất cả {n} | All {n} | すべて {n} | {n} |  |
| `meetingWithNote` | meeting | (nhóm: meeting) | Có ghi chú {n} | With notes {n} | ノートあり {n} | {n} |  |
| `meetingWithoutNote` | meeting | (nhóm: meeting) | Chưa có ghi chú {n} | Without notes {n} | ノートなし {n} | {n} |  |
| `meetingOpenTasks` | meeting | (nhóm: meeting) | {n} việc mở | {n} open tasks | 未完了のタスク{n}件 | {n} |  |
| `meetingSaved` | meeting | (nhóm: meeting) | Đã lưu ghi chú cho “{title}” | Saved the note for “{title}” | 「{title}」のノートを保存しました | {title} |  |
| `meetTasksPersonChip` | meet | (nhóm: meet) | {name} ({count}) | {name} ({count}) | {name} ({count}) | {name}, {count} | en giống vi; ja giống vi |
| `meetTasksPersonEmpty` | meet | (nhóm: meet) | {name} không có việc nào đang mở | {name} has no open tasks | {name}さんの未完了のタスクはありません | {name} |  |
| `meetTasksProgress` | meet | (nhóm: meet) | {done}/{total} việc xong | {done}/{total} tasks done | {done}/{total}件のタスクが完了 | {done}, {total} |  |
| `meetTasksOverdueDays` | meet | (nhóm: meet) | Quá hạn {n} ngày | Overdue by {n} days | {n}日超過 | {n} |  |
| `meetTasksGroupCount` | meet | (nhóm: meet) | {label} · {n} | {label} · {n} | {label} · {n} | {label}, {n} | en giống vi; ja giống vi |
| `meetTasksDoneToast` | meet | (nhóm: meet) | Đã xong · ghi chú họp “{title}” sẽ cập nhật khi bạn mở | Done · the meeting note “{title}” updates when you open it | 完了 · 会議ノート「{title}」は開いたときに更新されます | {title} |  |
| `meetTasksOpenMeeting` | meet | (nhóm: meet) | Mở ghi chú họp {title} | Open meeting note {title} | 会議ノート「{title}」を開く | {title} |  |
| `calOfflineOfflinePill` | cal | (nhóm: cal) | Ngoại tuyến · {n} thay đổi chờ đồng bộ | Offline · {n} changes waiting to sync | オフライン · 同期待ちの変更{n}件 | {n} |  |
| `calOfflinePendingPill` | cal | (nhóm: cal) | {n} thay đổi chờ đồng bộ | {n} changes waiting to sync | 同期待ちの変更{n}件 | {n} |  |
| `timeSheetDstGap` | time | (nhóm: time) | Giờ {picked} không có vào ngày này (đồng hồ nhảy giờ), sẽ lưu thành {actual}. | {picked} doesn’t exist on this day (clocks jump), so it will be saved as {actual}. | この日は{picked}が存在しない（時計が進む）ため、{actual}として保存されます。 | {picked}, {actual} |  |
| `timeSheetAmbiguous` | time | (nhóm: time) | Giờ {picked} xảy ra hai lần vào ngày này (đồng hồ lùi), sẽ lưu theo lần đầu ({offset}). | {picked} happens twice on this day (clocks go back), so the first one ({offset}) will be saved. | この日は{picked}が2回ある（時計が戻る）ため、1回目（{offset}）として保存されます。 | {picked}, {offset} |  |
| `taskDoneDone` | task | (nhóm: task) | {by} hoàn thành lúc {at} | {by} completed at {at} | {by}が{at}に完了 | {by}, {at} |  |
| `taskDoneHistDone` | task | (nhóm: task) | {n} hoàn thành lúc {at} | {n} completed at {at} | {n}が{at}に完了 | {n}, {at} |  |
| `taskDoneHistUndone` | task | (nhóm: task) | {n} bỏ dấu lúc {at} | {n} unchecked at {at} | {n}が{at}に解除 | {n}, {at} |  |
| `calTzDiffHours` | cal | (nhóm: cal) | {sign}{hours}{minutes} giờ | {sign}{hours}{minutes} h | {sign}{hours}{minutes}時間 | {sign}, {hours}, {minutes} |  |
| `meetTasksReopenLabel` | meet | (nhóm: meet) | Mở lại việc {task} | Reopen task {task} | タスク「{task}」を再開 | {task} |  |
| `meetTasksTickLabel` | meet | (nhóm: meet) | Đánh dấu xong việc {task} | Mark task {task} as done | タスク「{task}」を完了にする | {task} |  |
| `calOfflineCacheSameYear` | cal | (nhóm: cal) | Dữ liệu đã tải trên máy: tháng {m1} – tháng {m2}/{year}. Ngoài khoảng này báo “chưa có dữ liệu”. | Data downloaded on this device: month {m1} – month {m2}/{year}. Outside this range it shows “no data yet”. | 端末に読み込み済みのデータ：{year}年{m1}月〜{m2}月。この範囲外は「データなし」と表示されます。 | {m1}, {m2}, {year} |  |
| `calOfflineCacheDiffYear` | cal | (nhóm: cal) | Dữ liệu đã tải trên máy: tháng {m1}/{y1} – tháng {m2}/{y2}. Ngoài khoảng này báo “chưa có dữ liệu”. | Data downloaded on this device: month {m1}/{y1} – month {m2}/{y2}. Outside this range it shows “no data yet”. | 端末に読み込み済みのデータ：{y1}年{m1}月〜{y2}年{m2}月。この範囲外は「データなし」と表示されます。 | {m1}, {y1}, {m2}, {y2} |  |
| `calOfflineRejectedWith` | cal | (nhóm: cal) | Không áp dụng được: {error}. Nội dung bạn nhập vẫn được giữ để xem hoặc sao chép. | Couldn’t apply: {error}. What you entered is kept so you can view or copy it. | 適用できませんでした：{error}。入力した内容は、確認やコピーのために保持されています。 | {error} |  |
| `timeSheetMinutes` | time | (nhóm: time) | {m} phút | {m} min | {m}分 | {m} |  |
| `timeSheetHours` | time | (nhóm: time) | {h} giờ | {h} h | {h}時間 | {h} |  |
| `timeSheetHoursMinutes` | time | (nhóm: time) | {h} giờ {m} phút | {h} h {m} min | {h}時間{m}分 | {h}, {m} |  |
| `timeSheetSummary` | time | (nhóm: time) | Từ {from} đến {to} · {duration} | From {from} to {to} · {duration} | {from}〜{to} · {duration} | {from}, {to}, {duration} |  |
| `calWeekNumber` | cal | (nhóm: cal) | Tuần {n} | Week {n} | 第{n}週 | {n} |  |
| `calEventsCount` | cal | (nhóm: cal) | {n} sự kiện | {n} events | 予定{n}件 | {n} |  |
| `calEventsAllDayCount` | cal | (nhóm: cal) | {n} cả ngày | {n} all-day | うち終日{n}件 | {n} |  |
| `calConflictUpdated` | cal | (nhóm: cal) | {message}. Đã cập nhật theo bản mới. | {message}. Updated to the new version. | {message}。新しい版に更新しました。 | {message} |  |
| `notifFilterUnread` | notif | (nhóm: notif) | Chưa đọc · {n} | Unread · {n} | 未読 · {n} | {n} |  |
| `planOverflow` | plan | (nhóm: plan) | {n} mục bạn tạo khi ngoại tuyến vượt giới hạn lúc đồng bộ. Chúng không mất: app giữ lại cho bạn. Dọn bớt hoặc nâng cấp rồi đồng bộ lại. | {n, plural, =1{1 item} other{{n} items}} you created while offline went over the limit during sync. Nothing is lost: the app is keeping them for you. Free up space or upgrade, then sync again. | オフライン中に作成した{n}件が同期時に上限を超えました。失われてはいません。アプリが保管しています。整理するかアップグレードしてから、もう一度同期してください。 | {n} |  |
| `planHistoryYears` | plan | (nhóm: plan) | giữ {n} năm gần nhất | {n, plural, =1{keeps the last year} other{keeps the last {n} years}} | 直近{n}年分を保持 | {n} |  |
| `planHistoryDays` | plan | (nhóm: plan) | giữ {n} ngày gần nhất | {n, plural, =1{keeps the last day} other{keeps the last {n} days}} | 直近{n}日分を保持 | {n} |  |
| `shareMembers` | share | (nhóm: share) | Thành viên của {ws} | Members of {ws} | {ws}のメンバー | {ws} |  |
| `shareRoleHelp` | share | (nhóm: share) | Mỗi người mở với đúng vai trò của mình trong {ws}. Thử xem từng vai trò thấy gì: | Everyone opens it with their own role in {ws}. See what each role can see: | {ws}でのそれぞれのロールで開きます。ロールごとに見える内容を確認できます: | {ws} |  |
| `reminderLeadMinutes` | reminder | (nhóm: reminder) | {n} phút | {n} min | {n}分 | {n} |  |
| `reminderLeadHours` | reminder | (nhóm: reminder) | {n} giờ | {n, plural, =1{1 hour} other{{n} hours}} | {n}時間 | {n} |  |
| `reminderLeadDays` | reminder | (nhóm: reminder) | {n} ngày | {n, plural, =1{1 day} other{{n} days}} | {n}日 | {n} |  |
| `reminderLeadWeeks` | reminder | (nhóm: reminder) | {n} tuần | {n, plural, =1{1 week} other{{n} weeks}} | {n}週間 | {n} |  |
| `settingsSyncOfflinePending` | settings | (nhóm: settings) | Ngoại tuyến · {n} chờ | Offline · {n} pending | オフライン · {n}件保留 | {n} |  |
| `settingsAboutName` | settings | (nhóm: settings) | {app} | {app} | {app} | {app} | en giống vi; ja giống vi |
| `settingsTextSourceSystem` | settings | (nhóm: settings) | Đang theo cỡ chữ của máy ({p}%). | Following the device text size ({p}%). | 端末の文字サイズに従っています（{p}%）。 | {p} |  |
| `settingsTextSourceCustom` | settings | (nhóm: settings) | Cỡ riêng, thay cỡ chữ của máy (máy đang đặt {p}%). | Custom size, overriding the device text size (device is set to {p}%). | 独自のサイズで、端末の文字サイズを上書きしています（端末は{p}%）。 | {p} |  |
| `settingsUsageHistoryLine` | settings | (nhóm: settings) | {when} · chia sẻ {share} · báo lỗi {crash} | {when} · sharing {share} · crash reports {crash} | {when} · 共有 {share} · クラッシュ報告 {crash} | {when}, {share}, {crash} |  |
| `settingsCalMinutes` | settings | (nhóm: settings) | {m} phút | {m} min | {m}分 | {m} |  |
| `settingsCalHours` | settings | (nhóm: settings) | {h} giờ | {h} h | {h}時間 | {h} |  |
| `settingsCalHoursMinutes` | settings | (nhóm: settings) | {h} giờ {m} phút | {h} h {m} min | {h}時間{m}分 | {h}, {m} |  |
| `settingsReachReach` | settings | (nhóm: settings) | Tầm với của bạn: khoảng {dp} dp (≈ {cm} cm) | Your reach: about {dp} dp (≈ {cm} cm) | あなたの届く範囲: 約{dp} dp（≈ {cm} cm） | {dp}, {cm} |  |
| `editSimImeComposing` | edit | (nhóm: edit) | Đang soạn [{a}–{b}] | Composing [{a}–{b}] | 変換中 [{a}–{b}] | {a}, {b} |  |
| `editSimMergedAuto` | edit | (nhóm: edit) | Đã tự gộp {n} khối chỉ một bên sửa. | Auto-merged {n, plural, =1{1 block} other{{n} blocks}} that only one side edited. | 片方だけが編集した{n}ブロックを自動で統合しました。 | {n} |  |
| `settingsAboutReport` | settings | (nhóm: settings) | {name} {label}<br>Bản dựng: {build}<br>Nền tảng: {platform} | {name} {label}<br>Build: {build}<br>Platform: {platform} | {name} {label}<br>ビルド: {build}<br>プラットフォーム: {platform} | {name}, {label}, {build}, {platform} |  |
| `settingsMoreMonths` | settings | (nhóm: settings) | {n} tháng | {n, plural, =1{1 month} other{{n} months}} | {n}か月 | {n} |  |
| `settingsMoreNavChoice` | settings | (nhóm: settings) | {n} mục | {n} items | {n}項目 | {n} |  |
| `settingsMoreScopeWorkspaceNamed` | settings | (nhóm: settings) | Không gian: {name} | Workspace: {name} | ワークスペース: {name} | {name} |  |
| `importCount` | import | (nhóm: import) | {count} ghi chú sẽ được nhập | {count, plural, one{1 note will be imported} other{{count} notes will be imported}} | {count}件のノートを読み込みます | {count} |  |
| `importMore` | import | (nhóm: import) | … và {count} ghi chú nữa | … and {count} more | ほか{count}件 | {count} |  |
| `importSkipTrashed` | import | (nhóm: import) | {count} ghi chú trong thùng rác | {count} notes in the trash | ゴミ箱のノート {count}件 | {count} |  |
| `importSkipLocked` | import | (nhóm: import) | {count} ghi chú đã khóa (tệp không chứa nội dung) | {count} locked notes (the file has no content for them) | ロックされたノート {count}件（内容は含まれていません） | {count} |  |
| `importSkipTooLarge` | import | (nhóm: import) | {count} ghi chú quá lớn (hơn 900 KB) | {count} notes that are too large (over 900 KB) | 大きすぎるノート {count}件（900KB超） | {count} |  |
| `importSkipBlocks` | import | (nhóm: import) | {count} khối nội dung không đọc được | {count} content blocks that could not be read | 読み取れないブロック {count}件 | {count} |  |
| `importSkipImages` | import | (nhóm: import) | {count} hình ảnh | {count} images | 画像 {count}件 | {count} |  |
| `importAlso` | import | (nhóm: import) | {events} sự kiện, {tasks} việc, {templates} mẫu sẽ được nhập | Also importing: {events} events, {tasks} tasks, {templates} templates | 予定{events}件、タスク{tasks}件、テンプレート{templates}件も読み込みます | {events}, {tasks}, {templates} |  |
| `importNewFolders` | import | (nhóm: import) | {count} thư mục mới sẽ được tạo | {count, plural, =1{1 new folder will be created} other{{count} new folders will be created}} | 新しいフォルダーを{count}件作成します | {count} |  |
| `importConfirm` | import | (nhóm: import) | Nhập {count} ghi chú | {count, plural, one{Import 1 note} other{Import {count} notes}} | {count}件を読み込む | {count} |  |
| `importSkipItems` | import | (nhóm: import) | {count} sự kiện, việc hoặc mẫu không dùng được | {count, plural, one{1 event, task or template that can't be used} other{{count} events, tasks or templates that can't be used}} | 使用できない予定・タスク・テンプレート {count}件 | {count} |  |
| `importDoneItems` | import | (nhóm: import) | Đã nhập {notes} ghi chú, {events} sự kiện, {tasks} việc, {templates} mẫu | Imported: {notes} notes, {events} events, {tasks} tasks, {templates} templates | ノート{notes}件、予定{events}件、タスク{tasks}件、テンプレート{templates}件を読み込みました | {notes}, {events}, {tasks}, {templates} |  |
| `importDone` | import | (nhóm: import) | Đã nhập {count} ghi chú | {count, plural, one{Imported 1 note} other{Imported {count} notes}} | {count}件のノートを読み込みました | {count} |  |
| `importUndoneTrash` | import | (nhóm: import) | {count, plural, other{Đã hoàn tác lượt nhập: {count} ghi chú vào thùng rác, phần còn lại đã xóa.}} | {count, plural, one{Import undone: 1 note moved to the trash, the rest deleted.} other{Import undone: {count} notes moved to the trash, the rest deleted.}} | 読み込みを取り消しました。{count}件のノートをゴミ箱に移し、残りは削除しました。 | {count} (số nhiều/chọn) |  |
| `importErrTooMany` | import | (nhóm: import) | Tệp có hơn {max} ghi chú nên chưa nhập được. Hãy tách thành nhiều tệp. | The file has more than {max} notes, so nothing was imported. Split it into smaller files. | ファイルのノートが{max}件を超えるため読み込めません。ファイルを分割してください。 | {max} |  |
| `settingsM2SetupStepOf` | settings | (nhóm: settings) | Bước {i}/{n} | Step {i}/{n} | ステップ {i}/{n} | {i}, {n} |  |
| `settingsM2AccentName` | settings | (nhóm: settings) | Màu {n} | Color {n} | 色{n} | {n} |  |
| `settingsSecSignOutLabel` | settings | (nhóm: settings) | Đăng xuất {name} | Sign out {name} | {name}をサインアウト | {name} |  |
| `settingsSecLastActiveMinutes` | settings | (nhóm: settings) | Dùng {n} phút trước | Used {n, plural, =1{1 minute} other{{n} minutes}} ago | {n}分前に使用 | {n} |  |
| `settingsSecLastActiveHours` | settings | (nhóm: settings) | Dùng {n} giờ trước | Used {n, plural, =1{1 hour} other{{n} hours}} ago | {n}時間前に使用 | {n} |  |
| `settingsSecLastActiveDays` | settings | (nhóm: settings) | Dùng {n} ngày trước | Used {n, plural, =1{1 day} other{{n} days}} ago | {n}日前に使用 | {n} |  |
| `settingsSecConfirmOneTitle` | settings | (nhóm: settings) | Đăng xuất {name}? | Sign out {name}? | {name}をサインアウトしますか？ | {name} |  |
| `settingsPrefsExportNoPermText` | settings | (nhóm: settings) | Bạn không phải Chủ sở hữu của {ws} nên không có lệnh Xuất dữ liệu. | You aren't the Owner of {ws}, so there's no Export data command. | あなたは{ws}のオーナーではないため、「データをエクスポート」は使えません。 | {ws} |  |
| `settingsPrefsExportLead` | settings | (nhóm: settings) | Tải về toàn bộ dữ liệu của {ws} ở dạng đọc được, để có bản của riêng bạn hoặc để rời đi khi cần. | Download all of {ws} data in a readable form, to have your own copy or to leave when you need to. | {ws}のすべてのデータを読める形式でダウンロードします。自分用のコピーとして、または必要なときに移行するために使えます。 | {ws} |  |
| `wsAdminRemoveTitle` | ws | (nhóm: ws) | Xóa {name} khỏi không gian? | Remove {name} from the workspace? | {name}をワークスペースから削除しますか？ | {name} |  |
| `wsAdminRemoveText` | ws | (nhóm: ws) | {name} sẽ không còn xem được không gian này. Ghi chú họ đã tạo vẫn ở lại cho team. | {name} will no longer be able to view this workspace. The notes they created stay with the team. | {name}はこのワークスペースを閲覧できなくなります。作成したノートはチームに残ります。 | {name} |  |
| `wsAdminRemoved` | ws | (nhóm: ws) | Đã xóa {name} | {name} removed | {name}を削除しました | {name} |  |
| `wsAdminUnread` | ws | (nhóm: ws) | {n} chưa đọc | {n} unread | 未読{n}件 | {n} |  |
| `wsAdminRemovedFrom` | ws | (nhóm: ws) | Bạn đã bị gỡ khỏi “{name}” | You were removed from “{name}” | 「{name}」から削除されました | {name} |  |
| `wsAdminRoleOf` | ws | (nhóm: ws) | Vai trò của {name} | {name}'s role | {name}のロール | {name} |  |
| `wsAdminErrNameTooLong` | ws | (nhóm: ws) | Tên dài quá {max} ký tự | The name is longer than {max} characters | 名前が{max}文字を超えています | {max} |  |
| `membersPageCount` | members | (nhóm: members) | Thành viên · {n} | Members · {n} | メンバー · {n} | {n} |  |
| `membersPageRoleFor` | members | (nhóm: members) | Vai trò của {name} | {name}'s role | {name}のロール | {name} |  |
| `membersPageChangeRoleOf` | members | (nhóm: members) | Đổi vai trò của {name} | Change {name}'s role | {name}のロールを変更 | {name} |  |
| `membersPageRoleChanged` | members | (nhóm: members) | Đã đổi {name} thành {role} | Changed {name} to {role} | {name}を{role}に変更しました | {name}, {role} |  |
| `membersPageViewerWarn` | members | (nhóm: members) | Nếu đang mở ghi chú, {name} sẽ chuyển sang chỉ đọc nhưng không mất chữ đã gõ. | If they have a note open, {name} will switch to read-only but won't lose what they typed. | ノートを開いている場合、{name}は閲覧のみに切り替わりますが、入力済みの文字は失われません。 | {name} |  |
| `membersPageSentMinutes` | members | (nhóm: members) | Gửi {n} phút trước | Sent {n, plural, =1{1 minute} other{{n} minutes}} ago | {n}分前に送信 | {n} |  |
| `membersPageSentHours` | members | (nhóm: members) | Gửi {n} giờ trước | Sent {n, plural, =1{1 hour} other{{n} hours}} ago | {n}時間前に送信 | {n} |  |
| `membersPageSentDays` | members | (nhóm: members) | Gửi {n} ngày trước | Sent {n, plural, =1{1 day} other{{n} days}} ago | {n}日前に送信 | {n} |  |
| `trashPurgeTitle` | trash | (nhóm: trash) | Xóa vĩnh viễn “{title}”? | Delete “{title}” permanently? | 「{title}」を完全に削除しますか？ | {title} |  |
| `trashEmptyConfirmTitle` | trash | (nhóm: trash) | Dọn thùng rác ({n})? | Empty the trash ({n})? | ゴミ箱を空にしますか？（{n}件） | {n} |  |
| `trashEmptyAllCount` | trash | (nhóm: trash) | Dọn thùng rác ({n}) | Empty trash ({n}) | ゴミ箱を空にする（{n}） | {n} |  |
| `trashDaysLeft` | trash | (nhóm: trash) | Còn {n} ngày | {n, plural, =1{1 day left} other{{n} days left}} | 残り{n}日 | {n} |  |
| `trashDeletedBy` | trash | (nhóm: trash) | {name} đã xóa · {when} | {name} deleted · {when} | {name}が削除 · {when} | {name}, {when} |  |
| `trashDaysAgo` | trash | (nhóm: trash) | {n} ngày trước | {n, plural, =1{1 day ago} other{{n} days ago}} | {n}日前 | {n} |  |
| `trashRestoredMany` | trash | (nhóm: trash) | Đã khôi phục {n} ghi chú | Restored {n} notes | {n}件のノートを復元しました | {n} |  |
| `trashRestoredOne` | trash | (nhóm: trash) | Đã khôi phục về {where}{gone} cùng lịch sử phiên bản | Restored to {where}{gone} with its version history | {where}{gone}に版の履歴ごと復元しました | {where}, {gone} |  |
| `searchNoResultTitle` | search | (nhóm: search) | Không có kết quả cho “{q}” | No results for “{q}” | 「{q}」の結果はありません | {q} |  |
| `searchResultCount` | search | (nhóm: search) | {n} KẾT QUẢ | {n, plural, =1{1 RESULT} other{{n} RESULTS}} | {n}件の結果 | {n} |  |
| `searchPrivacyScope` | search | (nhóm: search) | Chỉ tìm trong ghi chú bạn có quyền xem ở {workspace}. | Only searches notes you can view in {workspace}. | {workspace}で閲覧できるメモだけを検索します。 | {workspace} |  |
| `searchRecentRemove` | search | (nhóm: search) | Xóa “{q}” khỏi lịch sử tìm | Remove “{q}” from search history | 「{q}」を検索履歴から削除 | {q} |  |
| `tagsCreated` | tags | (nhóm: tags) | Đã tạo thẻ #{name} | Created tag #{name} | タグ #{name} を作成しました | {name} |  |
| `tagsMerged` | tags | (nhóm: tags) | Đã gộp #{from} vào #{into} | Merged #{from} into #{into} | #{from} を #{into} に統合しました | {from}, {into} |  |
| `tagsDeleted` | tags | (nhóm: tags) | Đã xóa thẻ #{name} | Deleted tag #{name} | タグ #{name} を削除しました | {name} |  |
| `tagsCreateTag` | tags | (nhóm: tags) | Tạo thẻ #{q} | Create tag #{q} | タグ #{q} を作成 | {q} |  |
| `tagsCountLabel` | tags | (nhóm: tags) | #{name}, {count} ghi chú | #{name}, {count, plural, =1{1 note} other{{count} notes}} | #{name}、{count}件のノート | {name}, {count} |  |
| `tagsEditLabel` | tags | (nhóm: tags) | Sửa thẻ #{name} | Edit tag #{name} | タグ #{name} を編集 | {name} |  |
| `tagsMore` | tags | (nhóm: tags) | … và {n} ghi chú khác | … and {n, plural, =1{1 more note} other{{n} more notes}} | …ほか{n}件のノート | {n} |  |
| `tagsFilterBy` | tags | (nhóm: tags) | Lọc danh sách theo #{name} | Filter the list by #{name} | #{name} で一覧を絞り込む | {name} |  |
| `tagsMergeInto` | tags | (nhóm: tags) | Gộp #{from} vào #{into} | Merge #{from} into #{into} | #{from} を #{into} に統合 | {from}, {into} |  |
| `tagsColorN` | tags | (nhóm: tags) | Màu {n} | Color {n} | 色{n} | {n} |  |
| `tagsMergeTitle` | tags | (nhóm: tags) | Gộp #{from} vào #{into}? | Merge #{from} into #{into}? | #{from} を #{into} に統合しますか？ | {from}, {into} |  |
| `tagsMergeText` | tags | (nhóm: tags) | {count} ghi chú của #{from} sẽ chuyển sang #{into}, rồi thẻ #{from} bị xóa. | {count, plural, =1{1 note} other{{count} notes}} tagged #{from} will move to #{into}, then tag #{from} is deleted. | #{from} の{count}件のノートが #{into} に移り、タグ #{from} は削除されます。 | {count}, {from}, {into} |  |
| `tagsDeleteTitle` | tags | (nhóm: tags) | Xóa thẻ #{name}? | Delete tag #{name}? | タグ #{name} を削除しますか？ | {name} |  |
| `tagsDeleteText` | tags | (nhóm: tags) | Thẻ sẽ được gỡ khỏi {count} ghi chú. Ghi chú vẫn còn nguyên. | The tag will be removed from {count, plural, =1{1 note} other{{count} notes}}. The notes themselves stay intact. | このタグは{count}件のノートから外されます。ノート自体はそのまま残ります。 | {count} |  |
| `foldersCreated` | folders | (nhóm: folders) | Đã tạo thư mục “{name}” | Created folder “{name}” | フォルダ「{name}」を作成しました | {name} |  |
| `foldersDeleted` | folders | (nhóm: folders) | Đã xóa thư mục “{name}” | Deleted folder “{name}” | フォルダ「{name}」を削除しました | {name} |  |
| `foldersNoteCount` | folders | (nhóm: folders) | {count} ghi chú | {count, plural, =1{1 note} other{{count} notes}} | {count}件のノート | {count} |  |
| `foldersActionsLabel` | folders | (nhóm: folders) | Thao tác thư mục {name} | Folder actions for {name} | フォルダ{name}の操作 | {name} |  |
| `foldersColorN` | folders | (nhóm: folders) | Màu {n} | Color {n} | 色{n} | {n} |  |
| `foldersDeleteTitle` | folders | (nhóm: folders) | Xóa thư mục “{name}”? | Delete folder “{name}”? | フォルダ「{name}」を削除しますか？ | {name} |  |
| `foldersDeleteText` | folders | (nhóm: folders) | Thư mục có {count} ghi chú. Bạn muốn xử lý ghi chú bên trong thế nào? | The folder has {count, plural, =1{1 note} other{{count} notes}}. What do you want to do with the notes inside? | このフォルダには{count}件のノートがあります。中のノートをどうしますか？ | {count} |  |
| `notifFlowPrimerLead` | notif | (nhóm: notif) | {app} chỉ nhắn khi có việc thật sự cần bạn: lời nhắc sự kiện, việc được giao và bình luận nhắc đến bạn. Bạn tắt được bất cứ lúc nào. | {app} only notifies you when something really needs you: event reminders, tasks assigned to you and comments that mention you. You can turn it off any time. | {app}は、本当に必要なときだけ通知します: 予定のリマインダー、割り当てられたタスク、あなたへのメンションです。いつでもオフにできます。 | {app} |  |
| `notifFlowDeniedStep2` | notif | (nhóm: notif) | Chọn {app} › Thông báo | Choose {app} › Notifications | {app} › 通知 を選ぶ | {app} |  |
| `notifFlowPreviewApp` | notif | (nhóm: notif) | {app} · bây giờ | {app} · now | {app} · 今 | {app} |  |
| `notifFlowOsTitle` | notif | (nhóm: notif) | "{app}" muốn gửi thông báo cho bạn | "{app}" Would Like to Send You Notifications | 「{app}」は通知を送信します。よろしいですか？ | {app} |  |
| `wsDangerConfirmDeleteTitle` | ws | (nhóm: ws) | Xóa “{name}”? | Delete “{name}”? | 「{name}」を削除しますか？ | {name} |  |
| `seriesSummary` | series | (nhóm: series) | {held} lần đã họp · {upcoming} lần sắp tới | {held} held · {upcoming} upcoming | 開催済み{held}回 · 今後{upcoming}回 | {held}, {upcoming} |  |
| `seriesOrdinal` | series | (nhóm: series) | Lần {n} | Meeting {n} | 第{n}回 | {n} |  |
| `seriesCarry` | series | (nhóm: series) | Mang {n} việc chưa xong sang lần này | Carry {n, plural, =1{1 unfinished task} other{{n} unfinished tasks}} to this meeting | 未完了の{n}件のタスクを今回に引き継ぐ | {n} |  |
| `seriesCarried` | series | (nhóm: series) | Đã mang {n} việc sang lần này | Carried {n, plural, =1{1 task} other{{n} tasks}} over to this meeting | {n}件のタスクを今回に引き継ぎました | {n} |  |
| `connectivityNeedTitle` | connectivity | (nhóm: connectivity) | Cần mạng để {verb} | You need a connection to {verb} | {verb}にはネットワーク接続が必要です | {verb} |  |
| `connectivityNeedRole` | connectivity | (nhóm: connectivity) | Cần quyền {role} trở lên | {role} permission or higher is required | {role}以上の権限が必要です | {role} |  |
| `wsDangerBecomesOwner` | ws | (nhóm: ws) | {name} trở thành Chủ sở hữu | {name} becomes the Owner | {name}が新しいオーナーになります | {name} |  |
| `wsDangerTransferred` | ws | (nhóm: ws) | Đã chuyển quyền cho {name} | Ownership transferred to {name} | {name}にオーナー権限を移譲しました | {name} |  |
| `wsDangerMembersCount` | ws | (nhóm: ws) | {n} thành viên | {n, plural, =1{1 member} other{{n} members}} | {n}人のメンバー | {n} |  |
| `wsDangerDeletedTitle` | ws | (nhóm: ws) | Đã xóa “{name}” | Deleted “{name}” | 「{name}」を削除しました | {name} |  |
| `wsDangerUndoLeft` | ws | (nhóm: ws) | Hoàn tác được trong thời hạn: {label}. | You can undo within: {label}. | 元に戻せる期限: {label} | {label} |  |
| `wsDangerLeaveHead` | ws | (nhóm: ws) | Rời khỏi “{name}”? | Leave “{name}”? | 「{name}」から退出しますか？ | {name} |  |
| `privacyFeaturesSub` | privacy | (nhóm: privacy) | {n} tính năng đang tắt từ xa | {n, plural, =1{1 feature is} other{{n} features are}} turned off remotely | {n}件の機能がリモートでオフになっています | {n} |  |
| `privacyCount` | privacy | (nhóm: privacy) | {n} báo lỗi trên máy | {n, plural, =1{1 crash report} other{{n} crash reports}} on this device | この端末に{n}件のクラッシュ報告 | {n} |  |
| `featureOffTitle` | feature | (nhóm: feature) | {name} tạm thời tắt | {name} is temporarily off | {name}は一時的にオフです | {name} |  |
| `logoutUnsynced` | logout | (nhóm: logout) | {n} thay đổi chưa đồng bộ | {n, plural, =1{1 unsynced change} other{{n} unsynced changes}} | 未同期の変更が{n}件 | {n} |  |
| `logoutNeedsReview` | logout | (nhóm: logout) | {n} thay đổi bị từ chối hoặc xung đột, cần xem ở Trung tâm đồng bộ | {n, plural, =1{1 change was rejected or in conflict; review it in the Sync center} other{{n} changes were rejected or in conflict; review them in the Sync center}} | {n} 件の変更が拒否または競合しています。同期センターで確認してください | {n} |  |
| `logoutKeepOut` | logout | (nhóm: logout) | Đăng xuất, giữ {n} thay đổi trên máy | {n, plural, =1{Sign out, keep 1 change on this device} other{Sign out, keep {n} changes on this device}} | {n} 件を端末に残してログアウト | {n} |  |
| `commentsCountOpen` | comments | (nhóm: comments) | Đang mở · {n} | Open · {n} | 未解決 · {n} | {n} |  |
| `commentsCountResolved` | comments | (nhóm: comments) | Đã xử lý · {n} | Resolved · {n} | 解決済み · {n} | {n} |  |
| `commentsMeta` | comments | (nhóm: comments) | {n} bình luận · {when} | {n, plural, =1{1 comment} other{{n} comments}} · {when} | コメント{n}件 · {when} | {n}, {when} |  |
| `imagePermText` | image | (nhóm: image) | {app} chỉ dùng máy ảnh và thư viện khi bạn chèn ảnh vào ghi chú. Ảnh không được tải lên nếu bạn không chèn. Bật quyền trong Cài đặt hệ thống rồi quay lại — ghi chú của bạn vẫn nguyên. | {app} only uses the camera and library when you insert an image into a note. Nothing is uploaded unless you insert it. Turn on access in system Settings, then come back — your note is untouched. | {app}は、ノートに画像を挿入するときだけカメラとライブラリを使います。挿入しない限りアップロードされません。システム設定でアクセスをオンにしてから戻ってください — ノートはそのままです。 | {app} |  |
| `commentsReplies` | comments | (nhóm: comments) | {n} trả lời | {n, plural, =1{1 reply} other{{n} replies}} | 返信{n}件 | {n} |  |
| `commentsResolvedBy` | comments | (nhóm: comments) | Đã xử lý bởi {name} | Resolved by {name} | {name}が解決しました | {name} |  |
| `attachmentCount` | attachment | (nhóm: attachment) | {n} tệp · {size} | {n, plural, =1{1 file} other{{n} files}} · {size} | {n}件のファイル · {size} | {n}, {size} |  |
| `attachmentRemoveLabel` | attachment | (nhóm: attachment) | Gỡ tệp {name} | Remove file {name} | ファイル{name}を削除 | {name} |  |
| `attachmentRetryLabel` | attachment | (nhóm: attachment) | Thử lại tải lên {name} | Retry uploading {name} | {name}のアップロードを再試行 | {name} |  |
| `attachmentProblemTooLarge` | attachment | (nhóm: attachment) | Tệp “{name}” quá lớn: tối đa 25 MB mỗi tệp. | The file “{name}” is too large: up to 25 MB per file. | ファイル「{name}」は大きすぎます。1ファイル最大25 MBです。 | {name} |  |
| `attachmentProblemTypeNotAllowed` | attachment | (nhóm: attachment) | Loại tệp “{name}” chưa được hỗ trợ. Hãy chọn PDF, Word, Excel, PowerPoint, ảnh hoặc văn bản. | The type of “{name}” isn't supported yet. Choose PDF, Word, Excel, PowerPoint, an image or text. | 「{name}」の種類にはまだ対応していません。PDF、Word、Excel、PowerPoint、画像、テキストを選んでください。 | {name} |  |
| `attachmentProblemEmpty` | attachment | (nhóm: attachment) | Tệp “{name}” đang trống (0 byte). | The file “{name}” is empty (0 bytes). | ファイル「{name}」は空です（0バイト）。 | {name} |  |
| `imageCount` | image | (nhóm: image) | {n} ảnh | {n, plural, =1{1 image} other{{n} images}} | 画像{n}枚 | {n} |  |
| `imageOpen` | image | (nhóm: image) | Xem ảnh {name} | View image {name} | 画像{name}を表示 | {name} |  |
| `imageNotImage` | image | (nhóm: image) | Chỉ thêm được ảnh ở đây: “{name}” không phải ảnh. | Only images can be added here: “{name}” isn't an image. | ここには画像のみ追加できます。「{name}」は画像ではありません。 | {name} |  |
| `authConsentTitle` | auth | (nhóm: auth) | Bạn có muốn giúp cải thiện {app}? | Would you like to help improve {app}? | {app} の改善にご協力いただけますか？ | {app} |  |
| `authDelDoneLead` | auth | (nhóm: auth) | Bạn đã được đăng xuất khỏi thiết bị này. Cảm ơn bạn đã dùng {app}. | You were signed out of this device. Thanks for using {app}. | この端末からログアウトしました。{app} をご利用いただきありがとうございました。 | {app} |  |
| `authDelDoneLeadTrial` | auth | (nhóm: auth) | Bản thử không có máy chủ nên chưa có tài khoản nào bị xóa. Bạn chỉ được đăng xuất khỏi thiết bị này. Cảm ơn bạn đã dùng {app}. | The trial build has no server, so no account was deleted. You were only signed out of this device. Thanks for using {app}. | 試用版にはサーバーがないため、アカウントは削除されていません。この端末からログアウトしただけです。{app} をご利用いただきありがとうございました。 | {app} |  |
| `authWelcomeTitle` | auth | (nhóm: auth) | Chào mừng đến {app} | Welcome to {app} | {app} へようこそ | {app} |  |
| `authDelOwnerRemain` | auth | (nhóm: auth) | Còn {n} việc cần xử lý | {n, plural, =1{1 task left to handle} other{{n} tasks left to handle}} | 対応が必要なもの：{n}件 | {n} |  |
| `authConsentIncluded` | auth | (nhóm: auth) | {label}: có | {label}: included | {label}：あり | {label} |  |
| `authConsentNotIncluded` | auth | (nhóm: auth) | {label}: không có | {label}: not included | {label}：なし | {label} |  |
| `syncRejTitle` | sync | (nhóm: sync) | Thay đổi “{title}” không được áp dụng | The change “{title}” wasn't applied | 変更「{title}」は適用されませんでした | {title} |  |
| `syncRejTechDetail` | sync | (nhóm: sync) | Chi tiết kỹ thuật: {code} | Technical detail: {code} | 技術情報：{code} | {code} |  |
| `authDelSharedBlocked` | auth | (nhóm: auth) | Bạn còn làm chủ: {names}. Hãy chuyển quyền hoặc xóa các không gian này rồi mới xóa được tài khoản. | You still own: {names}. Transfer ownership or delete these workspaces before deleting your account. | あなたがオーナーのワークスペース：{names}。アカウントを削除する前に、オーナー権限を譲渡するか削除してください。 | {names} |  |
| `authDelSharedPending` | auth | (nhóm: auth) | Đang chờ xóa: {names}. Sau khi xóa tài khoản, không ai hoàn tác được việc xóa này nữa. | Waiting to be deleted: {names}. Once your account is deleted, nobody can undo this. | 削除待ち：{names}。アカウントを削除すると、この削除は誰も取り消せません。 | {names} |  |
| `syncOpRoleChangeTo` | sync | (nhóm: sync) | Đổi vai trò thành {role} | Change role to {role} | ロールを{role}に変更 | {role} |  |
| `syncOpCreateNoun` | sync | (nhóm: sync) | Tạo {noun} | Create {noun} | {noun}を作成 | {noun} |  |
| `syncOpEditNoun` | sync | (nhóm: sync) | Sửa {noun} | Edit {noun} | {noun}を編集 | {noun} |  |
| `syncOpDeleteNoun` | sync | (nhóm: sync) | Xóa {noun} | Delete {noun} | {noun}を削除 | {noun} |  |
| `syncHeadConflicts` | sync | (nhóm: sync) | {n} xung đột | {n, plural, =1{1 conflict} other{{n} conflicts}} | 競合{n}件 | {n} |  |
| `syncHeadRejected` | sync | (nhóm: sync) | {n} thay đổi bị từ chối | {n, plural, =1{1 change rejected} other{{n} changes rejected}} | 拒否された変更{n}件 | {n} |  |
| `syncHeadBoth` | sync | (nhóm: sync) | {c} và {r} đang chờ bạn xử lý. | {c} and {r} are waiting for you to handle. | {c}と{r}の対応をお待ちしています。 | {c}, {r} |  |
| `syncHeadConflictsOnly` | sync | (nhóm: sync) | {c} đang chờ bạn xử lý. | {c} waiting for you to handle. | {c}の対応をお待ちしています。 | {c} |  |
| `syncHeadRejectedOnly` | sync | (nhóm: sync) | {r} đang chờ bạn xem. | {r} waiting for you to review. | {r}の確認をお待ちしています。 | {r} |  |
| `syncHeadPending` | sync | (nhóm: sync) | {n} thay đổi chờ gửi | {n, plural, =1{1 change waiting to send} other{{n} changes waiting to send}} | 送信待ちの変更{n}件 | {n} |  |
| `syncHeadOfflineWaiting` | sync | (nhóm: sync) | Thay đổi sẽ được đồng bộ khi có mạng. Đang chờ {n} thay đổi. | Changes will sync when you're online. {n, plural, =1{1 change is waiting.} other{{n} changes are waiting.}} | オンラインになると変更が同期されます。待機中の変更：{n}件。 | {n} |  |
| `syncLastToday` | sync | (nhóm: sync) | {label} hôm nay | {label} today | 今日 {label} | {label} |  |
| `syncLastSynced` | sync | (nhóm: sync) | Đồng bộ lần cuối: {when} | Last synced: {when} | 最終同期：{when} | {when} |  |
| `syncPHeadOffline` | sync | (nhóm: sync) | {n} thay đổi đang chờ mạng | {n, plural, =1{1 change waiting for network} other{{n} changes waiting for network}} | ネットワーク待ちの変更{n}件 | {n} |  |
| `syncAttemptsSuffix` | sync | (nhóm: sync) | {subtitle} · đã thử {n} lần | {subtitle} · tried {n, plural, =1{1 time} other{{n} times}} | {subtitle} · {n}回試行 | {subtitle}, {n} |  |
| `syncConflictIntro` | sync | (nhóm: sync) | Bạn và đồng đội cùng sửa “{title}” khi một người ngoại tuyến. Không chữ nào bị mất — chỉ cần chọn cách gộp ở {n} chỗ trùng. | You and a teammate both edited “{title}” while one of you was offline. Nothing is lost — just choose how to merge the {n, plural, =1{1 overlap} other{{n} overlaps}}. | あなたとチームメイトが、どちらかがオフラインの間に「{title}」を編集しました。失われた文字はありません。重複している{n}か所のマージ方法を選ぶだけです。 | {title}, {n} |  |
| `gcalScopeNote` | gcal | (nhóm: gcal) | Quyền xin: chỉ đọc lịch · {scope} | Permission requested: read-only calendar access · {scope} | 要求する権限：カレンダーの読み取りのみ · {scope} | {scope} |  |
| `gcalSelectedCount` | gcal | (nhóm: gcal) | Đang hiện {n}/{total} lịch | Showing {n}/{total} calendars | {n}/{total}件のカレンダーを表示中 | {n}, {total} |  |
| `gcalConnectedSince` | gcal | (nhóm: gcal) | Kết nối từ {d}/{m}/{y} · chỉ đọc | Connected since {d}/{m}/{y} · read-only | {y}/{m}/{d}から接続 · 読み取り専用 | {d}, {m}, {y} |  |
| `gcalDayLabel` | gcal | (nhóm: gcal) | {wd}, {d}/{m} | {wd}, {d}/{m} | {m}/{d}（{wd}） | {wd}, {d}, {m} | en giống vi |
| `wsfNameTooLong` | wsf | (nhóm: wsf) | Tên tối đa {max} ký tự, đang dư {over} | Name can be at most {max} characters, {over} over | 名前は最大{max}文字です（{over}文字超過） | {max}, {over} |  |
| `wsfJoinedPlain` | wsf | (nhóm: wsf) | Bạn vào với vai trò {role}. | You joined as {role}. | {role}として参加しました。 | {role} |  |
| `wsfInviteExpiredText` | wsf | (nhóm: wsf) | Liên kết mời này hết hạn cách đây 2 ngày. Hãy xin {name} một liên kết mới. | This invite link expired 2 days ago. Ask {name} for a new link. | この招待リンクは2日前に期限切れになりました。{name}に新しいリンクを依頼してください。 | {name} |  |
| `wsfAskNewLink` | wsf | (nhóm: wsf) | Nhắn {name} xin liên kết mới | Message {name} for a new link | {name}に新しいリンクを依頼 | {name} |  |
| `wsfAskNewInvite` | wsf | (nhóm: wsf) | Nhắn {name} xin lời mời mới | Message {name} for a new invitation | {name}に新しい招待を依頼 | {name} |  |
| `wsfAlreadyMember` | wsf | (nhóm: wsf) | Bạn đã ở trong {name} | You're already in {name} | すでに{name}のメンバーです | {name} |  |
| `wsfAlreadyMemberText` | wsf | (nhóm: wsf) | Vai trò hiện tại của bạn: {role}. Không cần dùng lời mời này nữa. | Your current role: {role}. You don't need this invitation anymore. | 現在のロール：{role}。この招待はもう必要ありません。 | {role} |  |
| `wsfWrongAccountText` | wsf | (nhóm: wsf) | Lời mời gửi tới {sent}, còn bạn đang đăng nhập bằng {current}. Hãy đăng nhập đúng tài khoản. | The invitation was sent to {sent}, but you're signed in as {current}. Sign in with the right account. | 招待は{sent}宛てですが、現在は{current}でログインしています。正しいアカウントでログインしてください。 | {sent}, {current} |  |
| `wsfSlideToJoinName` | wsf | (nhóm: wsf) | Trượt để tham gia {name} | Slide to join {name} | スライドして{name}に参加 | {name} |  |
| `wsfWelcomeTo` | wsf | (nhóm: wsf) | Chào mừng đến {name}! | Welcome to {name}! | {name}へようこそ！ | {name} |  |
| `wsfJoinedText` | wsf | (nhóm: wsf) | Bạn là {role}. {inviter} đã được báo là bạn vào. | You're {role}. {inviter} has been told you joined. | あなたは{role}です。{inviter}に参加を通知しました。 | {role}, {inviter} |  |
| `wsfInvitedYou` | wsf | (nhóm: wsf) | {inviter} đã mời bạn | {inviter} invited you | {inviter}があなたを招待しました | {inviter} |  |
| `wsfMemberCount` | wsf | (nhóm: wsf) | {n} thành viên | {n, plural, =1{1 member} other{{n} members}} | メンバー{n}人 | {n} |  |
| `edVerRestoredFrom` | ed | (nhóm: ed) | Khôi phục từ {when} | Restored from {when} | {when}から復元 | {when} |  |
| `edVerSummaryAdded` | ed | (nhóm: ed) | thêm {n} | {n} added | {n}件追加 | {n} |  |
| `edVerSummaryRemoved` | ed | (nhóm: ed) | xóa {n} | {n} removed | {n}件削除 | {n} |  |
| `edVerSummaryChanged` | ed | (nhóm: ed) | sửa {n} | {n} edited | {n}件編集 | {n} |  |
| `edVerRowLabel` | ed | (nhóm: ed) | {when}, {author}, {summary} | {when}, {author}, {summary} | {when}、{author}、{summary} | {when}, {author}, {summary} | en giống vi |
| `edVerRowLabelCurrent` | ed | (nhóm: ed) | Bản hiện tại, {when}, {author}, {summary} | Current version, {when}, {author}, {summary} | 現在のバージョン、{when}、{author}、{summary} | {when}, {author}, {summary} |  |
| `edVerDiffSummary` | ed | (nhóm: ed) | So với bản hiện tại: thêm {a}, xóa {r}, sửa {c} | Compared with current: {a} added, {r} removed, {c} edited | 現在との比較：追加{a}、削除{r}、編集{c} | {a}, {r}, {c} |  |
| `edVerBlockAdded` | ed | (nhóm: ed) | Thêm: {text} | Added: {text} | 追加：{text} | {text} |  |
| `edVerBlockRemoved` | ed | (nhóm: ed) | Xóa: {text} | Removed: {text} | 削除：{text} | {text} |  |
| `edVerDoneHeadline` | ed | (nhóm: ed) | Đã tạo bản mới từ {when} | New version created from {when} | {when}から新しいバージョンを作成しました | {when} |  |
| `edVerDoneText` | ed | (nhóm: ed) | Bản trước khi khôi phục ({when}) vẫn nằm trong lịch sử. Khôi phục nhầm? Mở lịch sử và khôi phục lại bản đó. | The version before restoring ({when}) is still in the history. Restored by mistake? Open the history and restore that version again. | 復元前のバージョン（{when}）は履歴に残っています。間違えて復元しましたか？履歴を開いて、そのバージョンをもう一度復元してください。 | {when} |  |
| `edVerCompareSummary` | ed | (nhóm: ed) | +{a} thêm · −{r} xóa · ~{c} sửa | +{a} added · −{r} removed · ~{c} edited | +{a}追加 · −{r}削除 · ~{c}編集 | {a}, {r}, {c} |  |
| `edVerScrubPosition` | ed | (nhóm: ed) | Bản {i}/{n} | Version {i}/{n} | バージョン {i}/{n} | {i}, {n} |  |
| `edVerScrubDeltaFirst` | ed | (nhóm: ed) | Bản đầu tiên · {d} khối | First version · {d} blocks | 最初のバージョン · {d}ブロック | {d} |  |
| `edVerScrubDelta` | ed | (nhóm: ed) | {d} khối thay đổi | {d} blocks changed | {d}ブロック変更 | {d} |  |
| `edFmtHighlightLabel` | ed | (nhóm: ed) | Tô màu {color} | Highlight {color} | {color}でハイライト | {color} |  |
| `edFmtSize` | ed | (nhóm: ed) | {rows} hàng × {cols} cột | {rows} rows × {cols} columns | {rows}行 × {cols}列 | {rows}, {cols} |  |
| `edFmtCellLabel` | ed | (nhóm: ed) | Hàng {row}, cột {col} | Row {row}, column {col} | {row}行目、{col}列目 | {row}, {col} |  |
| `edFmtTableLabel` | ed | (nhóm: ed) | Bảng {rows} hàng {cols} cột | Table with {rows} rows and {cols} columns | {rows}行{cols}列の表 | {rows}, {cols} |  |
| `edDueChipCount` | ed | (nhóm: ed) | Việc có hạn · {n} | Due tasks · {n} | 期限付きタスク · {n} | {n} |  |
| `edDueTotal` | ed | (nhóm: ed) | {n} việc | {n, plural, =1{1 task} other{{n} tasks}} | {n}件 | {n} |  |
| `edDueToday` | ed | (nhóm: ed) | {n} hôm nay | {n} today | 今日{n}件 | {n} |  |
| `edDueOverdue` | ed | (nhóm: ed) | {n} quá hạn | {n} overdue | 期限切れ{n}件 | {n} |  |
| `edDueDone` | ed | (nhóm: ed) | {n} đã xong | {n} done | 完了{n}件 | {n} |  |
| `edDueRemindMinutes` | ed | (nhóm: ed) | nhắc trước {m} phút | remind {m} minutes before | {m}分前にリマインド | {m} |  |
| `edDueRowLabel` | ed | (nhóm: ed) | {title}, hạn {due}, {state} | {title}, due {due}, {state} | {title}、期限{due}、{state} | {title}, {due}, {state} |  |
| `edDueRowLabelRemind` | ed | (nhóm: ed) | {title}, hạn {due}, {state}, {remind} | {title}, due {due}, {state}, {remind} | {title}、期限{due}、{state}、{remind} | {title}, {due}, {state}, {remind} |  |
| `edMeetItemOf` | ed | (nhóm: ed) | Mục {i}/{n} | Item {i}/{n} | 項目 {i}/{n} | {i}, {n} |  |
| `edMeetPlanned` | ed | (nhóm: ed) | Kế hoạch {minutes} phút | Planned {minutes} min | 予定 {minutes}分 | {minutes} |  |
| `edMeetOver` | ed | (nhóm: ed) | Quá giờ {clock} | Over time {clock} | 超過 {clock} | {clock} |  |
| `edMeetCounts` | ed | (nhóm: ed) | Đã ghi {d} quyết định · {t} việc | {d, plural, =1{1 decision} other{{d} decisions}} · {t, plural, =1{1 task} other{{t} tasks}} recorded | 決定事項{d}件 · タスク{t}件を記録 | {d}, {t} |  |
| `edMeetAssigneeChip` | ed | (nhóm: ed) | Giao cho {name} | Assign to {name} | {name}に割り当て | {name} |  |
| `edMeetCreatedEvent` | ed | (nhóm: ed) | Đã tạo sự kiện “{title}” | Event “{title}” created | 予定「{title}」を作成しました | {title} |  |
| `edMeetHitLabel` | ed | (nhóm: ed) | Tạo sự kiện từ “{text}” | Create an event from “{text}” | 「{text}」から予定を作成 | {text} |  |
| `edMeetMinutesHours` | ed | (nhóm: ed) | {h} giờ | {h} hours | {h}時間 | {h} |  |
| `edMeetMinutesMin` | ed | (nhóm: ed) | {m} phút | {m} min | {m}分 | {m} |  |
| `edEvnOrdinal` | ed | (nhóm: ed) | Lần {n} của chuỗi | Occurrence {n} of the series | シリーズの{n}回目 | {n} |  |
| `edEvnAttendees` | ed | (nhóm: ed) | {n} người được mời | {n, plural, =1{1 person invited} other{{n} people invited}} | {n}人を招待 | {n} |  |
| `edEvnRowLabel` | ed | (nhóm: ed) | {name}, {role}: {perms} | {name}, {role}: {perms} | {name}、{role}：{perms} | {name}, {role}, {perms} | en giống vi |
| `edViewCountLabel` | ed | (nhóm: ed) | Kết quả {i} trên {total} | Result {i} of {total} | {total}件中{i}件目 | {i}, {total} |  |
| `edViewHidden` | ed | (nhóm: ed) | {n} dòng ẩn | {n, plural, =1{1 line hidden} other{{n} lines hidden}} | {n}行を非表示 | {n} |  |
| `edViewCollapseSection` | ed | (nhóm: ed) | Gập mục {title} | Collapse section {title} | セクション「{title}」を折りたたむ | {title} |  |
| `edViewExpandSection` | ed | (nhóm: ed) | Mở mục {title} | Expand section {title} | セクション「{title}」を展開 | {title} |  |
| `edLinksBackTitle` | ed | (nhóm: ed) | Được nhắc ở {n} | Mentioned in {n} | 言及元 {n} | {n} |  |
| `edLinksOpen` | ed | (nhóm: ed) | Mở ghi chú {title} | Open note {title} | ノート「{title}」を開く | {title} |  |
| `edLinksGoneLabel` | ed | (nhóm: ed) | Liên kết tới {title}: ghi chú không còn | Link to {title}: the note no longer exists | {title}へのリンク：ノートは存在しません | {title} |  |
| `edLinksBackLabel` | ed | (nhóm: ed) | Được nhắc ở {title}: {snippet} | Mentioned in {title}: {snippet} | {title}で言及：{snippet} | {title}, {snippet} |  |
| `edPresTitle` | ed | (nhóm: ed) | Đang xem · {total} | Viewing · {total} | 閲覧中 · {total} | {total} |  |
| `edPresBarMany` | ed | (nhóm: ed) | Thanh ghi chú chỉ đủ chỗ cho vài ảnh — số “+{n}” là người còn lại. Danh sách dưới đây có đủ tên. | The note bar only has room for a few avatars — “+{n}” is everyone else. The list below shows every name. | ノートのバーにはアバターが数個しか入らないため、「+{n}」は残りの人数です。下の一覧にすべての名前が表示されます。 | {n} |  |
| `edEdSectionNow` | ed | (nhóm: ed) | Đang ở mục {title} | In section {title} | 現在のセクション：{title} | {title} |  |
| `edEdWords` | ed | (nhóm: ed) | {n} từ | {n, plural, =1{1 word} other{{n} words}} | {n}語 | {n} |  |
| `edEdReadMinutes` | ed | (nhóm: ed) | ~{m} phút đọc | ~{m} min read | 読了目安 約{m}分 | {m} |  |
| `edEdOutlineItem` | ed | (nhóm: ed) | Đến mục {title} | Go to section {title} | セクション「{title}」へ移動 | {title} |  |
| `edEdAttachmentsChip` | ed | (nhóm: ed) | Tệp đính kèm · {n} | Attachments · {n} | 添付ファイル · {n} | {n} |  |
| `edEdImagesChip` | ed | (nhóm: ed) | Ảnh · {n} | Photos · {n} | 写真 · {n} | {n} |  |
| `edEdCommentsChip` | ed | (nhóm: ed) | Bình luận · {n} | Comments · {n} | コメント · {n} | {n} |  |
| `edEdBlockComments` | ed | (nhóm: ed) | Đoạn có {n} bình luận | {n, plural, =1{Paragraph has 1 comment} other{Paragraph has {n} comments}} | この段落にコメントが{n}件あります | {n} |  |
| `edEdCommentsUnresolved` | ed | (nhóm: ed) | Bình luận, {n} chưa xử lý | Comments, {n} unresolved | コメント、未解決{n}件 | {n} |  |
| `edPageSaveStatus` | ed | (nhóm: ed) | Trạng thái lưu: {label} | Save status: {label} | 保存状態：{label} | {label} |  |
| `edPageTasksProgress` | ed | (nhóm: ed) | {done}/{total} việc | {done}/{total} tasks | タスク {done}/{total} | {done}, {total} |  |
| `edPageRemoteTitleAsk` | ed | (nhóm: ed) | Bản mới có tiêu đề “{remoteTitle}”. Bạn muốn giữ bản nào? | The new version is titled “{remoteTitle}”. Which one do you want to keep? | 新しい版のタイトルは「{remoteTitle}」です。どちらを残しますか？ | {remoteTitle} |  |
| `errRoleChangedElsewhere` | err | (nhóm: err) | Vai trò của {name} vừa được đổi thành {role} | {name}'s role was just changed to {role} | {name}のロールが{role}に変更されました | {name}, {role} |  |
| `repEveryNDays` | rep | (nhóm: rep) | Mỗi {n} ngày | Every {n} days | {n}日ごと | {n} |  |
| `repEveryNWeeks` | rep | (nhóm: rep) | Mỗi {n} tuần vào {names} | Every {n} weeks on {names} | {n}週間ごとの{names} | {n}, {names} |  |
| `repEveryWeek` | rep | (nhóm: rep) | Mỗi {names} | Every {names} | 毎週{names} | {names} |  |
| `repEveryNMonths` | rep | (nhóm: rep) | Mỗi {n} tháng vào ngày {day} | Every {n} months on day {day} | {n}か月ごと{day}日 | {n}, {day} |  |
| `repEveryMonth` | rep | (nhóm: rep) | Mỗi tháng vào ngày {day} | Every month on day {day} | 毎月{day}日 | {day} |  |
| `repUntil` | rep | (nhóm: rep) | , đến {date} | , until {date} | 、{date}まで | {date} |  |
| `repCount` | rep | (nhóm: rep) | , {n} lần | , {n} times | 、{n}回 | {n} |  |
| `settingsLogDays` | settings | (nhóm: settings) | {n} ngày | {n, plural, =1{1 day} other{{n} days}} | {n}日 | {n} |  |
| `wsUndoLeftDays` | ws | (nhóm: ws) | còn {n} ngày | {n, plural, one{{n} day left} other{{n} days left}} | 残り{n}日 | {n} |  |
| `wsUndoLeftHours` | ws | (nhóm: ws) | còn {n} giờ | {n, plural, one{{n} hour left} other{{n} hours left}} | 残り{n}時間 | {n} |  |
| `wsUndoLeftMinutes` | ws | (nhóm: ws) | còn {n} phút | {n, plural, one{{n} minute left} other{{n} minutes left}} | 残り{n}分 | {n} |  |
| `authReasonUnlockApp` | auth | (nhóm: auth) | Mở khóa {app} | Unlock {app} | {app}のロックを解除 | {app} |  |
| `errEventLocationTooLong` | err | (nhóm: err) | Địa điểm tối đa {max} ký tự. | Location can be at most {max} characters. | 場所は最大{max}文字です。 | {max} |  |
| `routeNotFound` | route | (nhóm: route) | Không tìm thấy: {uri} | Not found: {uri} | 見つかりません: {uri} | {uri} |  |
| `presenceLabelOne` | presence | (nhóm: presence) | Đang xem: {names} | Viewing: {names} | 閲覧中: {names} | {names} |  |
| `presenceLabelMore` | presence | (nhóm: presence) | Đang xem: {names} và {extra} người khác | Viewing: {names} and {extra, plural, one{1 other} other{{extra} others}} | 閲覧中: {names}ほか{extra}人 | {names}, {extra} |  |
| `unreadBadgeLabel` | unread | (nhóm: unread) | {count} chưa đọc | {count, plural, =1{1 unread} other{{count} unread}} | 未読{count}件 | {count} |  |
| `unreadElsewhereLabel` | unread | (nhóm: unread) | {count} chưa đọc ở không gian khác | {count} unread in other workspaces | 他のワークスペースに未読{count}件 | {count} |  |
| `dailyGhostTitle` | daily | (nhóm: daily) | Chưa có ghi chú cho {dm} | No note for {dm} yet | {dm}のノートはまだありません | {dm} |  |
| `localMigCounts` | local | (nhóm: local) | {notes} ghi chú · {tasks} việc · {events} sự kiện | {notes, plural, =1{1 note} other{{notes} notes}} · {tasks, plural, =1{1 task} other{{tasks} tasks}} · {events, plural, =1{1 event} other{{events} events}} | メモ{notes}件 · タスク{tasks}件 · 予定{events}件 | {notes}, {tasks}, {events} |  |
| `localMigProgress` | local | (nhóm: local) | {done}/{total} | {done}/{total} | {done}/{total} | {done}, {total} | en giống vi; ja giống vi |
| `localMigDoneText` | local | (nhóm: local) | Đã đưa {notes} ghi chú, {tasks} việc, {events} sự kiện vào tài khoản. | Moved {notes, plural, =1{1 note} other{{notes} notes}}, {tasks, plural, =1{1 task} other{{tasks} tasks}} and {events, plural, =1{1 event} other{{events} events}} into your account. | メモ{notes}件、タスク{tasks}件、予定{events}件をアカウントに移しました。 | {notes}, {tasks}, {events} |  |
| `localMigLockedNote` | local | (nhóm: local) | {n} ghi chú khóa vẫn chỉ ở máy này, không đồng bộ. | {n, plural, =1{1 locked note stays} other{{n} locked notes stay}} on this device only and won't sync. | ロックしたメモ{n}件はこの端末にだけ残り、同期されません。 | {n} |  |
| `localMigBroken` | local | (nhóm: local) | {n} mục không đọc được nên đã bỏ qua. | Skipped {n, plural, =1{1 item} other{{n} items}} that couldn't be read. | 読み取れない項目が{n}件あり、スキップしました。 | {n} |  |
| `localDataUndoInfo` | local | (nhóm: local) | Bạn có thể hoàn tác trong {days, plural, other{{days} ngày}} nữa. Chỉ gỡ bản ghi do lần đưa tạo mà bạn chưa sửa. | You can undo for {days, plural, =1{1 more day} other{{days} more days}}. Only records the move created and you haven't edited are removed. | あと{days}日以内なら元に戻せます。移行で作られ、まだ編集していない項目だけが削除されます。 | {days} (số nhiều/chọn) |  |
| `localDataUndoResult` | local | (nhóm: local) | Đã gỡ {removed, plural, other{{removed} bản ghi}} khỏi tài khoản. | Removed {removed, plural, =1{1 record} other{{removed} records}} from your account. | アカウントから{removed}件を削除しました。 | {removed} (số nhiều/chọn) |  |
| `localDataUndoKept` | local | (nhóm: local) | Giữ lại {kept, plural, other{{kept} bản ghi}} bạn đã sửa hoặc còn đang dùng. | Kept {kept, plural, =1{1 record} other{{kept} records}} you edited or that are still in use. | 編集済みまたは使用中の{kept}件は残しました。 | {kept} (số nhiều/chọn) |  |
| `wsLostNotice` | ws | (nhóm: ws) | Bạn không còn ở “{name}” nên đã chuyển về không gian cá nhân | You are no longer in “{name}”, so we switched you to your personal space | 「{name}」から外れたため、個人用スペースに切り替えました | {name} |  |
| `inviteLinkShareText` | invite | (nhóm: invite) | Lời mời vào không gian trong {app} | Invitation to a workspace in {app} | {app} のスペースへの招待 | {app} |  |
| `findReplaced` | find | (nhóm: find) | Đã thay {n} chỗ | Replaced {n} | {n}件置換しました | {n} |  |
| `trashDeletedAt` | trash | (nhóm: trash) | Đã xóa · {when} | Deleted · {when} | 削除済み · {when} | {when} |  |
| `wsLostNoticeUnsent` | ws | (nhóm: ws) | Bạn không còn ở “{name}” nên đã chuyển về không gian cá nhân. {n} thay đổi chưa gửi không được giữ lại. | You are no longer in “{name}”, so you are back in your personal space. {n, plural, one{1 unsent change was not kept.} other{{n} unsent changes were not kept.}} | 「{name}」のメンバーではなくなったため、個人スペースに戻りました。未送信の変更{n}件は保存されませんでした。 | {name}, {n} |  |
| `wsLostNoticeUnknownUnsent` | ws | (nhóm: ws) | Bạn không còn ở không gian vừa mở nên đã chuyển về không gian cá nhân. {n} thay đổi chưa gửi không được giữ lại. | You are no longer in the space you had open, so you are back in your personal space. {n, plural, one{1 unsent change was not kept.} other{{n} unsent changes were not kept.}} | 開いていたスペースのメンバーではなくなったため、個人スペースに戻りました。未送信の変更{n}件は保存されませんでした。 | {n} |  |
| `wsLostUnsentElsewhere` | ws | (nhóm: ws) | Bạn không còn ở một không gian chung. {n} thay đổi chưa gửi ở đó không được giữ lại. | You are no longer in a shared space. {n, plural, one{1 unsent change there was not kept.} other{{n} unsent changes there were not kept.}} | 共有スペースのメンバーではなくなりました。そのスペースの未送信の変更{n}件は保存されませんでした。 | {n} |  |
| `importProgress` | import | (nhóm: import) | Đang nhập {done}/{total} | Importing {done}/{total} | 読み込み中 {done}/{total} | {done}, {total} |  |
| `settingsPrefsExportTooBig` | settings | (nhóm: settings) | Bản này lớn hơn {mb} MB nên app chưa nhập lại được. Hãy bỏ bớt phần dữ liệu. | This export is larger than {mb} MB, so the app cannot import it back yet. Leave some data out. | このエクスポートは{mb}MBを超えるため、アプリに再び読み込めません。一部のデータを除いてください。 | {mb} |  |
| `dbRescueDone` | db | (nhóm: db) | Đã đóng gói {notes} ghi chú, {events} sự kiện, {tasks} việc. Tệp đính kèm không có trong bản này. | Packed {notes} notes, {events} events and {tasks} tasks. Attachments are not included. | ノート{notes}件、予定{events}件、タスク{tasks}件をまとめました。添付ファイルは含まれていません。 | {notes}, {events}, {tasks} |  |
| `dbRescueLost` | db | (nhóm: db) | {count} mục không đọc được. | Items that could not be read: {count}. | 読み取れなかった項目：{count}件。 | {count} |  |
| `dbRescuePartial` | db | (nhóm: db) | {count} ghi chú chỉ lấy được một phần. | Notes only partly recovered: {count}. | 一部だけ復元できたノート：{count}件。 | {count} |  |
| `dbRescueLocked` | db | (nhóm: db) | {count} mục của ghi chú đang khóa không được đưa vào. | Items from locked notes left out: {count}. | ロック中のノートの項目は含めていません：{count}件。 | {count} |  |
| `dbFreshUnsent` | db | (nhóm: db) | {count} thay đổi chưa gửi sẽ không lên máy chủ. | Changes not yet sent that will not reach the server: {count}. | 未送信の変更{count}件はサーバーに送られません。 | {count} |  |
| `dbFreshLocked` | db | (nhóm: db) | {count} mục của ghi chú đang khóa không có trong tệp đã lưu và sẽ không hiện lại. | Items from locked notes that are not in the saved file and will not come back: {count}. | ロック中のノートの{count}件は保存したファイルに含まれず、元に戻りません。 | {count} |  |
| `exportLimitNotes` | export | (nhóm: export) | Có {count} ghi chú, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được. | {count} notes, over the limit of {max} per import: this file can’t be imported back. | ノートが{count}件あり、1回の読み込み上限{max}件を超えています。このファイルは読み込み直せません。 | {count}, {max} |  |
| `exportLimitEvents` | export | (nhóm: export) | Có {count} sự kiện, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được. | {count} events, over the limit of {max} per import: this file can’t be imported back. | 予定が{count}件あり、1回の読み込み上限{max}件を超えています。このファイルは読み込み直せません。 | {count}, {max} |  |
| `exportLimitTasks` | export | (nhóm: export) | Có {count} việc, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được. | {count} tasks, over the limit of {max} per import: this file can’t be imported back. | タスクが{count}件あり、1回の読み込み上限{max}件を超えています。このファイルは読み込み直せません。 | {count}, {max} |  |
| `exportLimitTemplates` | export | (nhóm: export) | Có {count} mẫu, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được. | {count} templates, over the limit of {max} per import: this file can’t be imported back. | テンプレートが{count}件あり、1回の読み込み上限{max}件を超えています。このファイルは読み込み直せません。 | {count}, {max} |  |
| `exportLimitFiles` | export | (nhóm: export) | Gói có {count} tệp, quá mức {max} mỗi lần nhập: tệp này sẽ không nhập lại được. | The archive has {count} files, over the limit of {max} per import: it can’t be imported back. | ファイル数が{count}件で、1回の読み込み上限{max}件を超えています。このファイルは読み込み直せません。 | {count}, {max} |  |
| `exportLimitHuge` | export | (nhóm: export) | {count} ghi chú lớn hơn {max} KB sẽ bị bỏ qua khi nhập lại. | Notes larger than {max} KB will be skipped on import: {count}. | {max} KBを超えるノート{count}件は、読み込み直すときに除外されます。 | {count}, {max} |  |
| `exportLimitUnzipped` | export | (nhóm: export) | Dữ liệu trong tệp nặng {count} MB khi giải nén, quá mức {max} MB: tệp này sẽ không nhập lại được. | The data in this file is {count} MB unpacked, over the {max} MB limit: it can’t be imported back. | 展開後のデータは{count} MBで、上限の{max} MBを超えています。このファイルは読み込み直せません。 | {count}, {max} |  |
| `syncQueueMore` | sync | (nhóm: sync) | Còn {count} thay đổi nữa | {count} more changes | ほか{count}件の変更 | {count} |  |

## Còn lại (3446)

| Khóa | Nhóm | Ngữ cảnh | vi | en | ja | Tham số | Ghi chú |
|---|---|---|---|---|---|---|---|
| `settingsTitle` | settings | (nhóm: settings) | Cài đặt | Settings | 設定 |  |  |
| `commonBack` | common | (nhóm: common) | Quay lại | Back | 戻る |  |  |
| `settingsSearchHint` | settings | (nhóm: settings) | Tìm cài đặt | Search settings | 設定を検索 |  |  |
| `aboutTitle` | about | (nhóm: about) | Trợ giúp và phiên bản | Help and version | ヘルプとバージョン |  |  |
| `aboutVersion` | about | (nhóm: about) | Phiên bản | Version | バージョン |  |  |
| `aboutBuild` | about | (nhóm: about) | Bản dựng | Build | ビルド |  |  |
| `aboutPlatform` | about | (nhóm: about) | Nền tảng | Platform | プラットフォーム |  |  |
| `aboutOffline` | about | (nhóm: about) | Ngoại tuyến — liên kết web (trang hỗ trợ, chính sách) chưa mở được | Offline — web links (support page, policies) can’t be opened yet | オフライン — Webリンク（サポートページ、ポリシー）はまだ開けません |  |  |
| `aboutSupport` | about | (nhóm: about) | Hỗ trợ | Support | サポート |  |  |
| `aboutMail` | about | (nhóm: about) | Gửi email cho hỗ trợ | Email support | サポートにメールする |  |  |
| `aboutCopiedMail` | about | (nhóm: about) | Đã sao chép địa chỉ email hỗ trợ | Support email address copied | サポートのメールアドレスをコピーしました |  |  |
| `aboutLangs` | about | (nhóm: about) | Hỗ trợ bằng | Available in | 対応言語 |  |  |
| `aboutLangsSub` | about | (nhóm: about) | Tiếng Việt · 日本語 · English | Tiếng Việt · 日本語 · English | Tiếng Việt · 日本語 · English |  | en giống vi; ja giống vi |
| `aboutInfoTitle` | about | (nhóm: about) | Thông tin để kèm khi báo lỗi | Details to include when reporting a problem | 不具合を報告するときに添える情報 |  |  |
| `aboutCopyInfo` | about | (nhóm: about) | Sao chép thông tin | Copy details | 情報をコピー |  |  |
| `aboutCopiedInfo` | about | (nhóm: about) | Đã sao chép thông tin phiên bản | Version details copied | バージョン情報をコピーしました |  |  |
| `aboutLegal` | about | (nhóm: about) | Pháp lý | Legal | 法的情報 |  |  |
| `aboutPrivacy` | about | (nhóm: about) | Chính sách quyền riêng tư | Privacy policy | プライバシーポリシー |  |  |
| `aboutTerms` | about | (nhóm: about) | Điều khoản sử dụng | Terms of use | 利用規約 |  |  |
| `helpTitle` | help | (nhóm: help) | Trợ giúp | Help | ヘルプ |  |  |
| `helpFaq` | help | (nhóm: help) | Câu hỏi thường gặp | Frequently asked questions | よくある質問 |  |  |
| `faq1Q` | faq1 | (nhóm: faq1) | App có dùng được khi không có mạng không? | Does the app work without a connection? | ネットに接続していなくても使えますか？ |  |  |
| `faq1A` | faq1 | (nhóm: faq1) | Có. Ghi chú và lịch được lưu ngay trên máy nên bạn xem và sửa được mà không cần mạng. | Yes. Notes and the calendar are stored on your device, so you can read and edit them without a connection. | はい。ノートとカレンダーは端末に保存されるため、接続なしで閲覧・編集できます。 |  |  |
| `faq2Q` | faq2 | (nhóm: faq2) | Ghi chú đã xóa có lấy lại được không? | Can I get a deleted note back? | 削除したノートは元に戻せますか？ |  |  |
| `faq2A` | faq2 | (nhóm: faq2) | Có. Ghi chú nằm trong thùng rác một thời gian trước khi bị xóa hẳn; bạn khôi phục từ đó. | Yes. Deleted notes stay in the trash for a while before they are removed for good; restore them from there. | はい。削除したノートはしばらくゴミ箱に残ってから完全に削除されます。ゴミ箱から復元できます。 |  |  |
| `faq3Q` | faq3 | (nhóm: faq3) | Tuần của tôi bắt đầu từ Chủ Nhật, đổi thế nào? | My week starts on Sunday — how do I change it? | 週の開始日を日曜日に変えるには？ |  |  |
| `faq3A` | faq3 | (nhóm: faq3) | Vào Cài đặt › Ngôn ngữ và khu vực › Tuần bắt đầu từ, rồi chọn ngày bạn muốn. | Go to Settings › Language and region › Week starts on, then pick the day you want. | 設定 › 言語と地域 › 週の開始日 を開き、希望の曜日を選びます。 |  |  |
| `faq4Q` | faq4 | (nhóm: faq4) | Chữ trong app quá nhỏ, làm sao phóng to? | The text is too small — how do I enlarge it? | 文字が小さすぎます。大きくするには？ |  |  |
| `faq4A` | faq4 | (nhóm: faq4) | Vào Cài đặt › Cỡ chữ và trợ năng, rồi chọn cỡ chữ bạn muốn hoặc để app theo cỡ chữ của máy. | Go to Settings › Text size and accessibility, then choose a size or let the app follow your device. | 設定 › 文字サイズとアクセシビリティ を開き、サイズを選ぶか端末の設定に合わせます。 |  |  |
| `faq5Q` | faq5 | (nhóm: faq5) | Làm sao đổi giữa giao diện sáng và tối? | How do I switch between light and dark? | ライトとダークを切り替えるには？ |  |  |
| `faq5A` | faq5 | (nhóm: faq5) | Vào Cài đặt › Giao diện, rồi chọn Sáng, Tối hoặc Theo hệ thống. | Go to Settings › Appearance, then choose Light, Dark or Follow system. | 設定 › 外観 を開き、ライト・ダーク・システムに合わせる から選びます。 |  |  |
| `languageTitle` | language | (nhóm: language) | Ngôn ngữ | Language | 言語 |  |  |
| `languageLead` | language | (nhóm: language) | Chọn ngôn ngữ ưu tiên. Đổi ngay, không cần cài lại hay đăng nhập lại. | Choose your preferred language. It changes immediately — no reinstall or sign-in needed. | 優先する言語を選びます。すぐに切り替わり、再インストールや再ログインは不要です。 |  |  |
| `languageOffline` | language | (nhóm: language) | Ngoại tuyến — đổi ngôn ngữ vẫn áp dụng ngay (chuỗi nằm sẵn trong app) | Offline — the language still changes instantly (the text is built into the app) | オフライン — 言語はすぐに切り替わります（文言はアプリ内に入っています） |  |  |
| `languageSystem` | language | (nhóm: language) | Theo ngôn ngữ của máy | Follow device language | 端末の言語に合わせる |  |  |
| `languageNameVi` | language | (nhóm: language) | Tiếng Việt | Vietnamese | ベトナム語 |  |  |
| `languageNameEn` | language | (nhóm: language) | English | English | 英語 |  | en giống vi |
| `languageNameJa` | language | (nhóm: language) | 日本語 | Japanese | 日本語 |  | ja giống vi |
| `languagePreview` | language | (nhóm: language) | Xem trước | Preview | プレビュー |  |  |
| `languagePreviewKept` | language | (nhóm: language) | Nội dung bạn viết giữ nguyên, không bị dịch | What you write stays as it is and is never translated | あなたが書いた内容はそのままで、翻訳されません |  |  |
| `noteActPin` | note | (nhóm: note) | Ghim | Pin | ピン留め |  |  |
| `noteActUnpin` | note | (nhóm: note) | Bỏ ghim | Unpin | ピン留めを外す |  |  |
| `noteActPinSub` | note | (nhóm: note) | Chỉ bạn thấy ghim này | Only you see this pin | このピン留めは自分だけに表示されます |  |  |
| `noteActMoveFolder` | note | (nhóm: note) | Di chuyển vào thư mục | Move to folder | フォルダーに移動 |  |  |
| `noteActNoFolder` | note | (nhóm: note) | Không thư mục | No folder | フォルダーなし |  |  |
| `noteActAddTags` | note | (nhóm: note) | Gắn thẻ | Add tags | タグを付ける |  |  |
| `noteActNoTags` | note | (nhóm: note) | Chưa có thẻ | No tags yet | タグはまだありません |  |  |
| `noteActLockedPreview` | note | (nhóm: note) | Ghi chú đã khóa | Locked note | ロックされたノート |  |  |
| `noteActStyle` | note | (nhóm: note) | Màu và biểu tượng | Color and icon | 色とアイコン |  |  |
| `noteActStyleSub` | note | (nhóm: note) | Hiện ở danh sách và thẻ ghi chú | Shown in the list and on note cards | リストとノートカードに表示されます |  |  |
| `noteActDuplicate` | note | (nhóm: note) | Nhân đôi | Duplicate | 複製 |  |  |
| `noteActDuplicateSub` | note | (nhóm: note) | Tạo bản sao để sửa riêng | Make a copy to edit separately | コピーを作って別に編集します |  |  |
| `noteActDelete` | note | (nhóm: note) | Xóa | Delete | 削除 |  |  |
| `noteActDeleteSub` | note | (nhóm: note) | Vào thùng rác, hoàn tác được | Goes to the trash, can be undone | ゴミ箱に移動し、元に戻せます |  |  |
| `noteActViewOnlyHint` | note | (nhóm: note) | Bạn chỉ có quyền xem nên chỉ Ghim được. Di chuyển, Gắn thẻ, Nhân đôi và Xóa dành cho Người chỉnh sửa trở lên. | You have view-only access, so only Pin is available. Move, Add tags, Duplicate and Delete need the Editor role or higher. | 閲覧のみの権限のため、使えるのはピン留めだけです。移動・タグ付け・複製・削除は編集者以上の権限が必要です。 |  |  |
| `noteActTagsTitle` | note | (nhóm: note) | Gắn thẻ | Add tags | タグを付ける |  |  |
| `noteActFolderTitle` | note | (nhóm: note) | Di chuyển vào thư mục | Move to folder | フォルダーに移動 |  |  |
| `noteActDone` | note | (nhóm: note) | Xong | Done | 完了 |  |  |
| `noteActUndo` | note | (nhóm: note) | Hoàn tác | Undo | 元に戻す |  |  |
| `noteActToastPinned` | note | (nhóm: note) | Đã ghim — chỉ bạn thấy | Pinned — only you see it | ピン留めしました（自分だけに表示） |  |  |
| `noteActToastUnpinned` | note | (nhóm: note) | Đã bỏ ghim | Unpinned | ピン留めを外しました |  |  |
| `noteActToastPinLimit` | note | (nhóm: note) | Đã ghim đủ 5 ghi chú. Bỏ ghim một ghi chú để ghim thêm. | You have pinned 5 notes. Unpin one to pin another. | ピン留めは5件までです。追加するには1件外してください。 |  |  |
| `noteActToastOutOfFolder` | note | (nhóm: note) | Đã chuyển ra ngoài thư mục | Moved out of the folder | フォルダーから出しました |  |  |
| `noteActToastTags` | note | (nhóm: note) | Đã cập nhật thẻ | Tags updated | タグを更新しました |  |  |
| `noteActToastDuplicated` | note | (nhóm: note) | Đã nhân đôi ghi chú | Note duplicated | ノートを複製しました |  |  |
| `noteActToastTrashed` | note | (nhóm: note) | Đã chuyển vào thùng rác | Moved to trash | ゴミ箱に移動しました |  |  |
| `noteActToastFailed` | note | (nhóm: note) | Chưa thực hiện được. Thử lại sau. | Couldn’t do that. Try again later. | 実行できませんでした。後でもう一度お試しください。 |  |  |
| `pinnedTitle` | pinned | (nhóm: pinned) | Ghim và Gần đây | Pinned and Recent | ピン留めと最近 |  |  |
| `pinnedBack` | pinned | (nhóm: pinned) | Quay lại | Back | 戻る |  |  |
| `pinnedPinned` | pinned | (nhóm: pinned) | Đã ghim | Pinned | ピン留め済み |  |  |
| `pinnedRecent` | pinned | (nhóm: pinned) | Mở gần đây | Recently opened | 最近開いた |  |  |
| `pinnedAll` | pinned | (nhóm: pinned) | Tất cả ghi chú | All notes | すべてのノート |  |  |
| `pinnedNonePinned` | pinned | (nhóm: pinned) | Chưa ghim ghi chú nào. | No pinned notes yet. | ピン留めしたノートはまだありません。 |  |  |
| `pinnedHint` | pinned | (nhóm: pinned) | Chạm biểu tượng ghim trên thẻ để ghim hoặc bỏ ghim. Ghim tối đa 5 ghi chú. | Tap the pin icon on a card to pin or unpin. You can pin up to 5 notes. | カードのピンアイコンをタップしてピン留め／解除します。最大5件まで。 |  |  |
| `pinnedEmptyTitle` | pinned | (nhóm: pinned) | Chưa có ghi chú nào gần đây | No recent notes | 最近のノートはありません |  |  |
| `pinnedEmptyText` | pinned | (nhóm: pinned) | Các ghi chú bạn mở sẽ hiện ở đây để quay lại nhanh. | Notes you open will show here for quick return. | 開いたノートがここに表示され、すぐ戻れます。 |  |  |
| `pinnedEmptyAction` | pinned | (nhóm: pinned) | Về danh sách | Back to list | リストに戻る |  |  |
| `pinnedToastPinned` | pinned | (nhóm: pinned) | Đã ghim | Pinned | ピン留めしました |  |  |
| `pinnedErrorTitle` | pinned | (nhóm: pinned) | Chưa tải được ghi chú | Couldn’t load notes | ノートを読み込めませんでした |  |  |
| `pinnedRetry` | pinned | (nhóm: pinned) | Thử lại | Retry | 再試行 |  |  |
| `quickTitle` | quick | (nhóm: quick) | Ghi chú nhanh | Quick note | クイックノート |  |  |
| `quickClose` | quick | (nhóm: quick) | Đóng | Close | 閉じる |  |  |
| `quickCloseKept` | quick | (nhóm: quick) | Đã giữ nội dung cho lần sau | Your text is kept for next time | 入力内容は次回のために保存されました |  |  |
| `quickExpand` | quick | (nhóm: quick) | Mở rộng | Expand | 拡大 |  |  |
| `quickOffline` | quick | (nhóm: quick) | Ngoại tuyến — lưu trên máy, đồng bộ khi có mạng | Offline — saved on this device, syncs when online | オフライン — 端末に保存され、接続後に同期します |  |  |
| `quickHint` | quick | (nhóm: quick) | Gõ ý tưởng, địa chỉ, lời nhắc… | Type an idea, address, reminder… | アイデア、住所、リマインダーなどを入力… |  |  |
| `quickField` | quick | (nhóm: quick) | Nội dung ghi chú nhanh | Quick note text | クイックノートの内容 |  |  |
| `quickFolderChip` | quick | (nhóm: quick) | Ghi chú nhanh | Quick note | クイックノート |  |  |
| `quickSaving` | quick | (nhóm: quick) | Đang lưu… | Saving… | 保存中… |  |  |
| `quickSaved` | quick | (nhóm: quick) | Đã lưu tự động | Saved automatically | 自動保存しました |  |  |
| `quickTask` | quick | (nhóm: quick) | ☐ Công việc | ☐ Task | ☐ タスク |  |  |
| `quickTime` | quick | (nhóm: quick) | Giờ | Time | 時刻 |  |  |
| `quickDate` | quick | (nhóm: quick) | Ngày | Date | 日付 |  |  |
| `quickBullet` | quick | (nhóm: quick) | • Gạch đầu dòng | • Bullet | • 箇条書き |  |  |
| `quickClear` | quick | (nhóm: quick) | Xóa nội dung | Clear text | 内容を消去 |  |  |
| `quickCleared` | quick | (nhóm: quick) | Đã xóa nội dung | Text cleared | 内容を消去しました |  |  |
| `quickSave` | quick | (nhóm: quick) | Lưu | Save | 保存 |  |  |
| `quickSaveFailed` | quick | (nhóm: quick) | Chưa lưu được. Nội dung vẫn được giữ. | Couldn’t save. Your text is kept. | 保存できませんでした。入力内容は保持されます。 |  |  |
| `quickDoneTitle` | quick | (nhóm: quick) | Đã lưu | Saved | 保存しました |  |  |
| `quickDoneToast` | quick | (nhóm: quick) | Đã lưu ghi chú nhanh | Quick note saved | クイックノートを保存しました |  |  |
| `quickSyncLater` | quick | (nhóm: quick) | Sẽ đồng bộ khi có mạng. | Will sync when you’re online. | 接続後に同期します。 |  |  |
| `quickAgain` | quick | (nhóm: quick) | Ghi thêm | Add more | 続けて書く |  |  |
| `quickOpenNote` | quick | (nhóm: quick) | Mở ghi chú để sửa tiếp | Open the note to keep editing | ノートを開いて編集を続ける |  |  |
| `quickFinish` | quick | (nhóm: quick) | Xong | Done | 完了 |  |  |
| `quickBlockedTitle` | quick | (nhóm: quick) | Không gian này chỉ cho xem | This space is view-only | このスペースは閲覧専用です |  |  |
| `quickBlockedText` | quick | (nhóm: quick) | Bạn chỉ có quyền xem nên chưa thể ghi nhanh. Hãy nhờ quản trị viên cấp quyền sửa. | You have view-only access, so you can’t take quick notes. Ask an admin for edit access. | 閲覧のみの権限のためクイックノートは使えません。管理者に編集権限を依頼してください。 |  |  |
| `quickBackToList` | quick | (nhóm: quick) | Về danh sách | Back to list | リストに戻る |  |  |
| `noteStyleTitle` | note | (nhóm: note) | Màu và biểu tượng | Color and icon | 色とアイコン |  |  |
| `noteStyleBack` | note | (nhóm: note) | Quay lại | Back | 戻る |  |  |
| `noteStyleColorSection` | note | (nhóm: note) | Màu | Color | 色 |  |  |
| `noteStyleIconSection` | note | (nhóm: note) | Biểu tượng | Icon | アイコン |  |  |
| `noteStyleReset` | note | (nhóm: note) | Đặt lại | Reset | リセット |  |  |
| `noteStyleApply` | note | (nhóm: note) | Áp dụng | Apply | 適用 |  |  |
| `noteStyleHint` | note | (nhóm: note) | Màu và biểu tượng hiện ở danh sách và thẻ ghi chú. Màu hiển thị đúng ở giao diện sáng và tối. | Color and icon show in the list and on note cards. Colors read correctly in both light and dark themes. | 色とアイコンはリストとノートカードに表示されます。色はライト・ダークの両方で見やすく表示されます。 |  |  |
| `noteStyleApplied` | note | (nhóm: note) | Đã cập nhật màu và biểu tượng | Color and icon updated | 色とアイコンを更新しました |  |  |
| `noteStyleFailed` | note | (nhóm: note) | Không lưu được. Thử lại sau. | Couldn’t save. Try again later. | 保存できませんでした。後でもう一度お試しください。 |  |  |
| `noteStyleNotFoundTitle` | note | (nhóm: note) | Không tìm thấy ghi chú | Note not found | ノートが見つかりません |  |  |
| `noteStyleNotFoundText` | note | (nhóm: note) | Ghi chú có thể đã bị xóa hoặc chuyển vào thùng rác. | The note may have been deleted or moved to the trash. | ノートは削除されたかゴミ箱に移動された可能性があります。 |  |  |
| `noteStyleLoadError` | note | (nhóm: note) | Không mở được ghi chú | Couldn’t open the note | ノートを開けませんでした |  |  |
| `noteStyleRetry` | note | (nhóm: note) | Thử lại | Retry | 再試行 |  |  |
| `noteStyleNoPermission` | note | (nhóm: note) | Chỉ người chỉnh sửa trở lên mới đổi được màu và biểu tượng. | Only editors and above can change color and icon. | 色とアイコンを変更できるのは編集者以上です。 |  |  |
| `noteViewsBack` | note | (nhóm: note) | Quay lại | Back | 戻る |  |  |
| `noteViewsRetry` | note | (nhóm: note) | Thử lại | Retry | 再試行 |  |  |
| `noteViewsErrorTitle` | note | (nhóm: note) | Chưa tải được ghi chú | Couldn’t load notes | ノートを読み込めませんでした |  |  |
| `noteViewsLocked` | note | (nhóm: note) | Ghi chú đã khóa | Locked note | ロックされたノート |  |  |
| `noteViewsGalleryTitle` | note | (nhóm: note) | Chế độ thư viện | Gallery view | ギャラリー表示 |  |  |
| `noteViewsListView` | note | (nhóm: note) | Dạng danh sách | List view | リスト表示 |  |  |
| `noteViewsGalleryView` | note | (nhóm: note) | Dạng thư viện | Gallery view | ギャラリー表示 |  |  |
| `noteViewsSortLabel` | note | (nhóm: note) | Sắp xếp | Sort | 並べ替え |  |  |
| `noteViewsEmptyTitle` | note | (nhóm: note) | Chưa có ghi chú nào | No notes yet | ノートはまだありません |  |  |
| `noteViewsEmptyText` | note | (nhóm: note) | Ghi chú bạn tạo sẽ hiện ở đây dưới dạng thẻ. | Notes you create will show here as cards. | 作成したノートがカードとしてここに表示されます。 |  |  |
| `noteViewsSmartTitle` | note | (nhóm: note) | Thư mục thông minh | Smart folders | スマートフォルダー |  |  |
| `noteViewsSmartLead` | note | (nhóm: note) | Thư mục thông minh tự cập nhật theo điều kiện. Ghi chú không bị chuyển đi, chỉ được gom để xem. | Smart folders update automatically by rule. Notes aren’t moved — just grouped for viewing. | スマートフォルダーは条件に応じて自動更新されます。ノートは移動されず、表示用にまとめられます。 |  |  |
| `noteViewsSmartNew` | note | (nhóm: note) | Tạo thư mục thông minh | Create smart folder | スマートフォルダーを作成 |  |  |
| `noteViewsSmartEmptyTitle` | note | (nhóm: note) | Chưa có thư mục thông minh | No smart folders yet | スマートフォルダーはまだありません |  |  |
| `noteViewsSmartEmptyText` | note | (nhóm: note) | Tạo thư mục để gom ghi chú theo thẻ, việc cần làm, ngày sửa… | Create a folder to group notes by tag, tasks, edit date… | タグ、タスク、編集日などでノートをまとめるフォルダーを作成します… |  |  |
| `noteViewsSheetTitle` | note | (nhóm: note) | Thư mục thông minh mới | New smart folder | 新しいスマートフォルダー |  |  |
| `noteViewsNameLabel` | note | (nhóm: note) | Tên | Name | 名前 |  |  |
| `noteViewsNameHint` | note | (nhóm: note) | Ví dụ: Việc cần làm | For example: To-dos | 例：やること |  |  |
| `noteViewsGatherHead` | note | (nhóm: note) | Gom các ghi chú thỏa | Gather notes that match | 次に一致するノートをまとめる |  |  |
| `noteViewsModeAll` | note | (nhóm: note) | Tất cả điều kiện | All conditions | すべての条件 |  |  |
| `noteViewsModeAny` | note | (nhóm: note) | Một trong các điều kiện | Any condition | いずれかの条件 |  |  |
| `noteViewsRulesHead` | note | (nhóm: note) | Điều kiện | Conditions | 条件 |  |  |
| `noteViewsPickRule` | note | (nhóm: note) | Chọn ít nhất một điều kiện | Pick at least one condition | 条件を1つ以上選んでください |  |  |
| `noteViewsCancel` | note | (nhóm: note) | Hủy | Cancel | キャンセル |  |  |
| `noteViewsCreate` | note | (nhóm: note) | Tạo thư mục | Create folder | フォルダーを作成 |  |  |
| `noteViewsDeleteText` | note | (nhóm: note) | Chỉ xóa thư mục thông minh. Ghi chú vẫn còn nguyên. | Only the smart folder is deleted. Your notes stay. | スマートフォルダーだけが削除されます。ノートはそのまま残ります。 |  |  |
| `noteViewsDelete` | note | (nhóm: note) | Xóa | Delete | 削除 |  |  |
| `noteViewsResultEmptyTitle` | note | (nhóm: note) | Chưa có ghi chú nào khớp | No matching notes | 一致するノートはありません |  |  |
| `noteViewsResultEmptyText` | note | (nhóm: note) | Khi có ghi chú thỏa điều kiện, chúng sẽ hiện ở đây. | When notes meet the conditions, they’ll show here. | 条件に合うノートがここに表示されます。 |  |  |
| `noteViewsMissingTitle` | note | (nhóm: note) | Không tìm thấy thư mục này | Folder not found | フォルダーが見つかりません |  |  |
| `noteViewsMissingText` | note | (nhóm: note) | Thư mục thông minh có thể đã bị xóa. | The smart folder may have been deleted. | スマートフォルダーは削除された可能性があります。 |  |  |
| `noteViewsBackToList` | note | (nhóm: note) | Về danh sách | Back to list | リストに戻る |  |  |
| `noteViewsCreateFailed` | note | (nhóm: note) | Chưa tạo được thư mục. Hãy kiểm tra lại tên và điều kiện. | Couldn’t create the folder. Check the name and conditions. | フォルダーを作成できませんでした。名前と条件を確認してください。 |  |  |
| `noteStyleColor0` | note | (nhóm: note) | Xanh dương | Blue | 青 |  |  |
| `noteStyleColor1` | note | (nhóm: note) | Xanh lá | Green | 緑 |  |  |
| `noteStyleColor2` | note | (nhóm: note) | Cam | Orange | オレンジ |  |  |
| `noteStyleColor3` | note | (nhóm: note) | Hồng | Pink | ピンク |  |  |
| `noteStyleColor4` | note | (nhóm: note) | Tím | Purple | 紫 |  |  |
| `noteStyleColor5` | note | (nhóm: note) | Vàng | Yellow | 黄 |  |  |
| `noteStyleColor6` | note | (nhóm: note) | Đỏ | Red | 赤 |  |  |
| `noteStyleColor7` | note | (nhóm: note) | Xám | Gray | グレー |  |  |
| `noteStyleIconNote` | note | (nhóm: note) | Ghi chú | Note | ノート |  |  |
| `noteStyleIconStar` | note | (nhóm: note) | Ngôi sao | Star | 星 |  |  |
| `noteStyleIconFolder` | note | (nhóm: note) | Thư mục | Folder | フォルダー |  |  |
| `noteStyleIconTag` | note | (nhóm: note) | Thẻ | Tag | タグ |  |  |
| `noteStyleIconSparkle` | note | (nhóm: note) | Lấp lánh | Sparkle | きらめき |  |  |
| `noteStyleIconCalendar` | note | (nhóm: note) | Lịch | Calendar | カレンダー |  |  |
| `noteStyleIconChecklist` | note | (nhóm: note) | Danh sách việc | Checklist | チェックリスト |  |  |
| `noteStyleIconFlag` | note | (nhóm: note) | Cờ | Flag | 旗 |  |  |
| `noteStyleIconMapPin` | note | (nhóm: note) | Địa điểm | Place | 場所 |  |  |
| `noteStyleIconMail` | note | (nhóm: note) | Thư | Mail | メール |  |  |
| `noteStyleIconImage` | note | (nhóm: note) | Ảnh | Image | 画像 |  |  |
| `noteStyleIconGlobe` | note | (nhóm: note) | Địa cầu | Globe | 地球 |  |  |
| `noteViewsSortEdited` | note | (nhóm: note) | Ngày sửa | Date edited | 編集日 |  |  |
| `noteViewsSortName` | note | (nhóm: note) | Tên (A–Z) | Name (A–Z) | 名前（A–Z） |  |  |
| `noteViewsGroupToday` | note | (nhóm: note) | Hôm nay | Today | 今日 |  |  |
| `noteViewsGroupWeek` | note | (nhóm: note) | 7 ngày qua | Past 7 days | 過去7日間 |  |  |
| `noteViewsGroupOlder` | note | (nhóm: note) | Cũ hơn | Older | それ以前 |  |  |
| `noteViewsGroupAll` | note | (nhóm: note) | Tất cả | All | すべて |  |  |
| `noteViewsRuleTag` | note | (nhóm: note) | Thẻ | Tag | タグ |  |  |
| `noteViewsRulePinned` | note | (nhóm: note) | Đã ghim | Pinned | ピン留め済み |  |  |
| `noteViewsRuleChecklist` | note | (nhóm: note) | Có checklist | Has checklist | チェックリストあり |  |  |
| `notesLoadErrorText` | notes | (nhóm: notes) | Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng. | Data saved on this device still works. Try again when you’re online. | 端末に保存されたデータは引き続き使えます。接続後にもう一度お試しください。 |  |  |
| `notesRetrying` | notes | (nhóm: notes) | Đang thử lại… | Retrying… | 再試行中… |  |  |
| `notesEmptyText` | notes | (nhóm: notes) | Ghi lại ý tưởng, biên bản họp, danh sách việc — cả team cùng xem và sửa. | Capture ideas, meeting minutes and to-do lists — the whole team can view and edit. | アイデア、議事録、やることリストを記録 — チーム全員で閲覧・編集できます。 |  |  |
| `notesEmptyTextSolo` | notes | (nhóm: notes) | Ghi lại ý tưởng, biên bản họp, danh sách việc. | Capture ideas, meeting minutes and to-do lists. | アイデア、議事録、やることリストを記録できます。 |  |  |
| `notesCreate` | notes | (nhóm: notes) | Tạo ghi chú | Create note | ノートを作成 |  |  |
| `notesFabHint` | notes | (nhóm: notes) | Giữ để chọn mẫu | Hold to pick a template | 長押しでテンプレート |  |  |
| `notesFabHintClose` | notes | (nhóm: notes) | Đóng gợi ý | Dismiss tip | ヒントを閉じる |  |  |
| `notesFabPickTemplate` | notes | (nhóm: notes) | Chọn mẫu | Pick a template | テンプレートを選ぶ |  |  |
| `notesViewOnlyCreate` | notes | (nhóm: notes) | Bạn chỉ có quyền xem nên chưa thể tạo ghi chú. | You have view-only access, so you can’t create notes. | 閲覧のみの権限のため、ノートは作成できません。 |  |  |
| `notesNoneInFilter` | notes | (nhóm: notes) | Không có ghi chú nào trong mục này. | No notes in this section. | このセクションにノートはありません。 |  |  |
| `notesTitle` | notes | (nhóm: notes) | Ghi chú | Notes | ノート |  |  |
| `newNoteTitle` | new | (nhóm: new) | Ghi chú mới | New note | 新しいノート |  |  |
| `newNoteViewOnlyTitle` | new | (nhóm: new) | Bạn chỉ có quyền xem | You have view-only access | 閲覧のみの権限です |  |  |
| `notesSwitchWorkspace` | notes | (nhóm: notes) | Chuyển không gian làm việc | Switch workspace | ワークスペースを切り替え |  |  |
| `newNoteSaveIn` | new | (nhóm: new) | Lưu vào | Save to | 保存先 |  |  |
| `newNoteStartFrom` | new | (nhóm: new) | Bắt đầu từ | Start from | 開始方法 |  |  |
| `newNoteBlank` | new | (nhóm: new) | Ghi chú trống | Blank note | 空のノート |  |  |
| `newNoteBlankSub` | new | (nhóm: new) | Con trỏ nằm sẵn ở tiêu đề | Cursor starts in the title | カーソルはタイトルに置かれます |  |  |
| `newNoteChecklist` | new | (nhóm: new) | Checklist | Checklist | チェックリスト |  | en giống vi |
| `newNoteChecklistSub` | new | (nhóm: new) | Tích khi xong từng mục | Tick items as you finish them | 項目ごとに完了をチェック |  |  |
| `newNoteQuickSub` | new | (nhóm: new) | Gõ ngay, một chạm để lưu | Type right away, one tap to save | すぐ入力、ワンタップで保存 |  |  |
| `newNoteFromTemplate` | new | (nhóm: new) | Từ mẫu | From a template | テンプレートから |  |  |
| `newNoteTemplateBadge` | new | (nhóm: new) | Mẫu | Templates | テンプレート |  |  |
| `newNoteTemplatesLoading` | new | (nhóm: new) | Đang tải mẫu | Loading templates | テンプレートを読み込み中 |  |  |
| `newNoteTemplatesError` | new | (nhóm: new) | Chưa tải được mẫu. | Couldn’t load templates. | テンプレートを読み込めませんでした。 |  |  |
| `newNoteSeeAll` | new | (nhóm: new) | Xem tất cả mẫu | See all templates | すべてのテンプレートを見る |  |  |
| `newNoteExitHint` | new | (nhóm: new) | Thoát khi chưa gõ gì thì ghi chú trống không được lưu. | If you leave before typing anything, the empty note isn’t saved. | 何も入力せずに閉じると、空のノートは保存されません。 |  |  |
| `newNoteOffline` | new | (nhóm: new) | Ngoại tuyến — ghi chú lưu trên máy, đồng bộ khi có mạng | Offline — notes are saved on this device and sync when you’re online | オフライン — ノートは端末に保存され、接続後に同期します |  |  |
| `tplSaveAs` | tpl | (nhóm: tpl) | Lưu thành mẫu | Save as template | テンプレートとして保存 |  |  |
| `tplNameHint` | tpl | (nhóm: tpl) | Ví dụ: Họp 1-1 với khách | For example: 1:1 with a client | 例：顧客との1対1ミーティング |  |  |
| `tplRenameTitle` | tpl | (nhóm: tpl) | Đổi tên mẫu | Rename template | テンプレート名を変更 |  |  |
| `tplRenamed` | tpl | (nhóm: tpl) | Đã đổi tên mẫu | Template renamed | テンプレート名を変更しました |  |  |
| `tplLoadError` | tpl | (nhóm: tpl) | Chưa tải được mẫu | Couldn’t load templates | テンプレートを読み込めませんでした |  |  |
| `tplLoadErrorText` | tpl | (nhóm: tpl) | Thử lại khi có mạng. | Try again when you’re online. | 接続後にもう一度お試しください。 |  |  |
| `tplEmptyTitle` | tpl | (nhóm: tpl) | Chưa có mẫu nào | No templates yet | テンプレートはまだありません |  |  |
| `tplEmptyText` | tpl | (nhóm: tpl) | Lưu một ghi chú hay dùng thành mẫu để cả không gian làm việc dùng lại. | Save a note you use often as a template so the whole workspace can reuse it. | よく使うノートをテンプレートとして保存すると、ワークスペース全体で再利用できます。 |  |  |
| `tplHint` | tpl | (nhóm: tpl) | Vuốt ngang để xem trước. Mẫu sinh ra ghi chú mới, bạn sửa tự do. | Swipe sideways to preview. A template creates a new note you can edit freely. | 横にスワイプしてプレビュー。テンプレートから新しいノートが作られ、自由に編集できます。 |  |  |
| `tplPrev` | tpl | (nhóm: tpl) | Mẫu trước | Previous template | 前のテンプレート |  |  |
| `tplNext` | tpl | (nhóm: tpl) | Mẫu sau | Next template | 次のテンプレート |  |  |
| `tplTitle` | tpl | (nhóm: tpl) | Mẫu ghi chú | Note templates | ノートのテンプレート |  |  |
| `tplOffline` | tpl | (nhóm: tpl) | Ngoại tuyến — dùng được các mẫu đã tải | Offline — downloaded templates still work | オフライン — 読み込み済みのテンプレートは使えます |  |  |
| `tplUse` | tpl | (nhóm: tpl) | Dùng mẫu này | Use this template | このテンプレートを使う |  |  |
| `tplTeam` | tpl | (nhóm: tpl) | Mẫu của team | Team template | チームのテンプレート |  |  |
| `tplBuiltin` | tpl | (nhóm: tpl) | Mẫu có sẵn | Built-in template | 標準テンプレート |  |  |
| `tplRename` | tpl | (nhóm: tpl) | Đổi tên | Rename | 名前を変更 |  |  |
| `tplDelete` | tpl | (nhóm: tpl) | Xóa mẫu | Delete template | テンプレートを削除 |  |  |
| `tplNameLabel` | tpl | (nhóm: tpl) | Tên mẫu | Template name | テンプレート名 |  |  |
| `tplSave` | tpl | (nhóm: tpl) | Lưu mẫu | Save template | テンプレートを保存 |  |  |
| `notesSearch` | notes | (nhóm: notes) | Tìm kiếm | Search | 検索 |  |  |
| `notesNotifications` | notes | (nhóm: notes) | Thông báo | Notifications | 通知 |  |  |
| `notesMore` | notes | (nhóm: notes) | Thêm | More | その他 |  |  |
| `notesMenuFolders` | notes | (nhóm: notes) | Thư mục | Folders | フォルダー |  |  |
| `notesMenuTrash` | notes | (nhóm: notes) | Thùng rác | Trash | ゴミ箱 |  |  |
| `notesMenuMembers` | notes | (nhóm: notes) | Thành viên | Members | メンバー |  |  |
| `notesOffline` | notes | (nhóm: notes) | Ngoại tuyến | Offline | オフライン |  |  |
| `notesSynced` | notes | (nhóm: notes) | Đã đồng bộ | Synced | 同期済み |  |  |
| `notesGridView` | notes | (nhóm: notes) | Dạng lưới | Grid view | グリッド表示 |  |  |
| `calNoAccessTitle` | cal | (nhóm: cal) | Bạn chưa có quyền xem lịch | You don’t have access to the calendar | カレンダーを見る権限がありません |  |  |
| `calNoAccessText` | cal | (nhóm: cal) | Hãy nhờ chủ sở hữu hoặc quản trị viên của không gian làm việc cấp quyền. | Ask the workspace owner or an admin to grant access. | ワークスペースのオーナーまたは管理者に権限を依頼してください。 |  |  |
| `calErrorTitle` | cal | (nhóm: cal) | Chưa tải được lịch | Couldn’t load the calendar | カレンダーを読み込めませんでした |  |  |
| `calErrorFallback` | cal | (nhóm: cal) | Thử lại khi có mạng. | Try again when you’re online. | 接続後にもう一度お試しください。 |  |  |
| `calRetry` | cal | (nhóm: cal) | Thử lại | Retry | 再試行 |  |  |
| `calEmptyTitle` | cal | (nhóm: cal) | Chưa có sự kiện nào | No events yet | 予定はまだありません |  |  |
| `calEmptyText` | cal | (nhóm: cal) | Tạo cuộc họp đầu tiên — cả team sẽ thấy trên lịch. | Create the first meeting — the whole team will see it on the calendar. | 最初の会議を作成 — チーム全員のカレンダーに表示されます。 |  |  |
| `calEmptyTextSolo` | cal | (nhóm: cal) | Tạo cuộc họp đầu tiên để thấy trên lịch. | Create your first meeting to see it on the calendar. | 最初の会議を作成すると、カレンダーに表示されます。 |  |  |
| `calCreateEvent` | cal | (nhóm: cal) | Tạo sự kiện | Create event | 予定を作成 |  |  |
| `calLoadEarlier` | cal | (nhóm: cal) | Tải các ngày trước | Load earlier days | 前の日を読み込む |  |  |
| `calBackToToday` | cal | (nhóm: cal) | Về hôm nay | Back to today | 今日に戻る |  |  |
| `calAllDay` | cal | (nhóm: cal) | Cả ngày | All day | 終日 |  |  |
| `calOfflineTail` | cal | (nhóm: cal) | Chỉ hiện sự kiện đã tải trên máy ·  | Showing only events downloaded on this device ·  | 端末に読み込み済みの予定のみ表示 ·  |  |  |
| `calQuickTitle` | cal | (nhóm: cal) | Sự kiện mới | New event | 新しい予定 |  |  |
| `calQuickOffline` | cal | (nhóm: cal) | Ngoại tuyến — sự kiện lưu trên máy, đồng bộ khi có mạng | Offline — events are saved on this device and sync when you’re online | オフライン — 予定は端末に保存され、接続後に同期します |  |  |
| `calQuickLocked` | cal | (nhóm: cal) | Bạn chỉ có quyền xem lịch nên chưa thể tạo sự kiện. | You have view-only access to the calendar, so you can’t create events. | カレンダーは閲覧のみの権限のため、予定は作成できません。 |  |  |
| `calQuickField` | cal | (nhóm: cal) | Gõ tự nhiên — app tự hiểu giờ và ngày | Type naturally — the app understands time and date | 自然に入力 — 日時はアプリが読み取ります |  |  |
| `calQuickHint` | cal | (nhóm: cal) | Họp 3pm mai | Meeting 3pm tomorrow | 明日15時に会議 |  |  |
| `calQuickTry` | cal | (nhóm: cal) | Thử: | Try: | 例： |  |  |
| `calQuickExample1` | cal | (nhóm: cal) | Họp 3pm mai | Meeting 3pm tomorrow | 明日15時に会議 |  |  |
| `calQuickExample2` | cal | (nhóm: cal) | 明日15時 会議 | 明日15時 会議 | 明日15時 会議 |  | en giống vi; ja giống vi |
| `calQuickEndsAfter` | cal | (nhóm: cal) | Kết thúc sau | Ends after | 終了まで |  |  |
| `calQuickMore` | cal | (nhóm: cal) | Thêm chi tiết | More details | 詳細を追加 |  |  |
| `calQuickSave` | cal | (nhóm: cal) | Lưu | Save | 保存 |  |  |
| `calEventTitle` | cal | (nhóm: cal) | Sự kiện | Event | 予定 |  |  |
| `calEventOpenError` | cal | (nhóm: cal) | Chưa mở được sự kiện | Couldn’t open the event | 予定を開けませんでした |  |  |
| `calEventNotFound` | cal | (nhóm: cal) | Sự kiện này không còn nữa hoặc chưa tải về máy. | This event no longer exists or hasn’t been downloaded to this device. | この予定は存在しないか、まだ端末に読み込まれていません。 |  |  |
| `calBack` | cal | (nhóm: cal) | Quay lại | Back | 戻る |  |  |
| `calEdit` | cal | (nhóm: cal) | Sửa | Edit | 編集 |  |  |
| `calDelete` | cal | (nhóm: cal) | Xóa | Delete | 削除 |  |  |
| `calShare` | cal | (nhóm: cal) | Chia sẻ sự kiện | Share event | 予定を共有 |  |  |
| `calMore` | cal | (nhóm: cal) | Thêm | More | その他 |  |  |
| `calDuplicated` | cal | (nhóm: cal) | Đã nhân bản sự kiện | Event duplicated | 予定を複製しました |  |  |
| `calDeleteEvent` | cal | (nhóm: cal) | Xóa sự kiện | Delete event | 予定を削除 |  |  |
| `calOfflineViewing` | cal | (nhóm: cal) | Ngoại tuyến — đang xem bản đã tải | Offline — viewing the downloaded copy | オフライン — 読み込み済みのコピーを表示中 |  |  |
| `calViewOnlyEvent` | cal | (nhóm: cal) | Bạn chỉ xem được sự kiện này — không có lệnh Sửa hoặc Xóa. | You can only view this event — there’s no Edit or Delete. | この予定は閲覧のみです — 編集・削除はできません。 |  |  |
| `calNoNote` | cal | (nhóm: cal) | Sự kiện này chưa có ghi chú. | This event has no note yet. | この予定にはまだノートがありません。 |  |  |
| `calOpenNote` | cal | (nhóm: cal) | Mở ghi chú sự kiện | Open event note | 予定のノートを開く |  |  |
| `calYourTime` | cal | (nhóm: cal) | Giờ theo múi giờ của bạn ·  | Time in your time zone ·  | あなたのタイムゾーンでの時刻 ·  |  |  |
| `calOriginalZone` | cal | (nhóm: cal) | Múi giờ gốc:  | Original time zone:  | 元のタイムゾーン： |  |  |
| `calEnded` | cal | (nhóm: cal) | Đã kết thúc | Ended | 終了 |  |  |
| `calDeleteViewOnly` | cal | (nhóm: cal) | Bạn chỉ có quyền xem nên không xóa được sự kiện. | You have view-only access, so you can’t delete the event. | 閲覧のみの権限のため、予定は削除できません。 |  |  |
| `calCancel` | cal | (nhóm: cal) | Hủy | Cancel | キャンセル |  |  |
| `calUndo` | cal | (nhóm: cal) | Hoàn tác | Undo | 元に戻す |  |  |
| `calEditTitle` | cal | (nhóm: cal) | Sửa sự kiện | Edit event | 予定を編集 |  |  |
| `calClose` | cal | (nhóm: cal) | Đóng | Close | 閉じる |  |  |
| `calEventName` | cal | (nhóm: cal) | Tên sự kiện | Event name | 予定の名前 |  |  |
| `calAllDayLabel` | cal | (nhóm: cal) | Cả ngày | All day | 終日 |  |  |
| `calDate` | cal | (nhóm: cal) | Ngày | Date | 日付 |  |  |
| `calStarts` | cal | (nhóm: cal) | Bắt đầu | Start | 開始 |  |  |
| `calEnds` | cal | (nhóm: cal) | Kết thúc | End | 終了 |  |  |
| `calEndAfterStart` | cal | (nhóm: cal) | Giờ kết thúc phải sau giờ bắt đầu. | The end time must be after the start time. | 終了時刻は開始時刻より後にしてください。 |  |  |
| `calColor` | cal | (nhóm: cal) | Màu | Color | 色 |  |  |
| `calDeleteKeepsNote` | cal | (nhóm: cal) | Ghi chú của sự kiện vẫn được giữ lại. | The event’s note is kept. | 予定のノートは残ります。 |  |  |
| `calNoTitle` | cal | (nhóm: cal) | (Chưa đặt tên) | (Untitled) | （名前なし） |  |  |
| `calRecreateEvent` | cal | (nhóm: cal) | Tạo lại thành sự kiện mới | Create again as a new event | 新しい予定として作り直す |  |  |
| `calSaveEvent` | cal | (nhóm: cal) | Lưu sự kiện | Save event | 予定を保存 |  |  |
| `calSavedChanges` | cal | (nhóm: cal) | Đã lưu thay đổi | Changes saved | 変更を保存しました |  |  |
| `calEditLocked` | cal | (nhóm: cal) | Bạn chỉ có quyền xem lịch nên các ô bên dưới bị khóa. | You have view-only access, so the fields below are locked. | 閲覧のみの権限のため、以下の項目はロックされています。 |  |  |
| `calDiscardTitle` | cal | (nhóm: cal) | Bỏ thay đổi? | Discard changes? | 変更を破棄しますか？ |  |  |
| `calDiscardText` | cal | (nhóm: cal) | Các thay đổi chưa lưu sẽ mất. | Unsaved changes will be lost. | 保存していない変更は失われます。 |  |  |
| `calKeepEditing` | cal | (nhóm: cal) | Tiếp tục sửa | Keep editing | 編集を続ける |  |  |
| `calDiscard` | cal | (nhóm: cal) | Bỏ thay đổi | Discard changes | 変更を破棄 |  |  |
| `calConflictTitle` | cal | (nhóm: cal) | Sự kiện đã được sửa ở nơi khác | The event was edited elsewhere | 予定は別の場所で編集されました |  |  |
| `calKeepMine` | cal | (nhóm: cal) | Giữ bản của tôi | Keep mine | 自分の版を残す |  |  |
| `calUseRemote` | cal | (nhóm: cal) | Dùng bản mới | Use the new version | 新しい版を使う |  |  |
| `calLater` | cal | (nhóm: cal) | Để sau | Later | 後で |  |  |
| `calDeleteAnyway` | cal | (nhóm: cal) | Vẫn xóa | Delete anyway | 削除する |  |  |
| `calRepeatTitle` | cal | (nhóm: cal) | Lặp lại | Repeat | 繰り返し |  |  |
| `calRepeatNone` | cal | (nhóm: cal) | Không lặp | Does not repeat | 繰り返さない |  |  |
| `calRepeatDaily` | cal | (nhóm: cal) | Hằng ngày | Daily | 毎日 |  |  |
| `calRepeatWeekly` | cal | (nhóm: cal) | Hằng tuần | Weekly | 毎週 |  |  |
| `calRepeatMonthly` | cal | (nhóm: cal) | Hằng tháng | Monthly | 毎月 |  |  |
| `calRepeatCustom` | cal | (nhóm: cal) | Tùy chỉnh | Custom | カスタム |  |  |
| `calRepeatCustomHint` | cal | (nhóm: cal) | Mỗi 2 tuần, thứ Hai và thứ Tư… | Every 2 weeks, Monday and Wednesday… | 2週間ごと、月曜と水曜… |  |  |
| `calRepeatEvery` | cal | (nhóm: cal) | Mỗi | Every | 毎 |  |  |
| `calRepeatUnitDay` | cal | (nhóm: cal) | Ngày | Day | 日 |  |  |
| `calRepeatUnitWeek` | cal | (nhóm: cal) | Tuần | Week | 週 |  |  |
| `calRepeatUnitMonth` | cal | (nhóm: cal) | Tháng | Month | 月 |  |  |
| `calRepeatDecrease` | cal | (nhóm: cal) | Giảm | Decrease | 減らす |  |  |
| `calRepeatIncrease` | cal | (nhóm: cal) | Tăng | Increase | 増やす |  |  |
| `calRepeatEnds` | cal | (nhóm: cal) | Kết thúc | End | 終了 |  |  |
| `calRepeatEndNever` | cal | (nhóm: cal) | Không bao giờ | Never | なし |  |  |
| `calRepeatEndDate` | cal | (nhóm: cal) | Đến ngày | On date | 指定日まで |  |  |
| `calRepeatEndCount` | cal | (nhóm: cal) | Sau số lần | After count | 回数で |  |  |
| `calRepeatEndDateField` | cal | (nhóm: cal) | Ngày kết thúc | End date | 終了日 |  |  |
| `calRepeatPlus1Month` | cal | (nhóm: cal) | +1 tháng | +1 month | +1か月 |  |  |
| `calRepeatPlus3Months` | cal | (nhóm: cal) | +3 tháng | +3 months | +3か月 |  |  |
| `calRepeatYearEnd` | cal | (nhóm: cal) | Hết năm | End of year | 年末 |  |  |
| `calRepeatTimes` | cal | (nhóm: cal) | lần | times | 回 |  |  |
| `calRepeatNext` | cal | (nhóm: cal) | Các lần kế tiếp | Next occurrences | 今後の予定 |  |  |
| `calRepeatDone` | cal | (nhóm: cal) | Xong | Done | 完了 |  |  |
| `calRepeatLocked` | cal | (nhóm: cal) | Bạn chỉ có quyền xem nên không đổi được kiểu lặp. | You have view-only access, so you can’t change the repeat. | 閲覧のみの権限のため、繰り返しは変更できません。 |  |  |
| `calRepeatRawKept` | cal | (nhóm: cal) | Luật lặp này được giữ nguyên. Chọn một kiểu bên dưới để thay thế. | This repeat rule is kept as is. Pick an option below to replace it. | この繰り返しルールはそのまま保持されます。置き換えるには下から選んでください。 |  |  |
| `calScopeEditTitle` | cal | (nhóm: cal) | Áp dụng thay đổi cho… | Apply changes to… | 変更の適用範囲… |  |  |
| `calScopeThis` | cal | (nhóm: cal) | Chỉ sự kiện này | This event only | この予定のみ |  |  |
| `calScopeFuture` | cal | (nhóm: cal) | Sự kiện này và các lần sau | This and following events | この予定以降すべて |  |  |
| `calScopeAll` | cal | (nhóm: cal) | Tất cả các lần | All events | すべての予定 |  |  |
| `calScopeSave` | cal | (nhóm: cal) | Lưu | Save | 保存 |  |  |
| `calDeleteRepeatTitle` | cal | (nhóm: cal) | Xóa sự kiện lặp lại? | Delete repeating event? | 繰り返しの予定を削除しますか？ |  |  |
| `calLocationTitle` | cal | (nhóm: cal) | Địa điểm | Location | 場所 |  |  |
| `calLocationHint` | cal | (nhóm: cal) | Phòng họp, địa chỉ hoặc liên kết họp | Meeting room, address or meeting link | 会議室、住所、または会議リンク |  |  |
| `calLocationLocked` | cal | (nhóm: cal) | Bạn xem được địa điểm nhưng không sửa. | You can see the location but not edit it. | 場所は閲覧のみで、編集はできません。 |  |  |
| `calLocationNote` | cal | (nhóm: cal) | Địa điểm chỉ là chữ (chưa có bản đồ). App chưa mở được liên kết web, nên liên kết chỉ được lưu lại. | The location is plain text (no map yet). The app cannot open web links yet, so a link is only saved. | 場所はテキストのみです（地図は未対応）。アプリはまだWebリンクを開けないため、リンクは保存されるだけです。 |  |  |
| `calLocationLink` | cal | (nhóm: cal) | Liên kết họp trực tuyến | Online meeting link | オンライン会議のリンク |  |  |
| `calClear` | cal | (nhóm: cal) | Xóa | Clear | 消去 |  |  |
| `calInviteesTitle` | cal | (nhóm: cal) | Người tham gia | Attendees | 参加者 |  |  |
| `calInviteesSearch` | cal | (nhóm: cal) | Tìm thành viên | Search members | メンバーを検索 |  |  |
| `calInviteesAll` | cal | (nhóm: cal) | Chọn tất cả | Select all | すべて選択 |  |  |
| `calInviteesNone` | cal | (nhóm: cal) | Bỏ chọn tất cả | Deselect all | すべて選択解除 |  |  |
| `calInviteesEmpty` | cal | (nhóm: cal) | Không tìm thấy thành viên nào. | No members found. | メンバーが見つかりません。 |  |  |
| `calInviteesOrganizer` | cal | (nhóm: cal) | Người tổ chức | Organizer | 主催者 |  |  |
| `calInviteesLocked` | cal | (nhóm: cal) | Bạn xem được danh sách người tham gia nhưng không sửa. | You can see the attendee list but not edit it. | 参加者リストは閲覧のみで、編集はできません。 |  |  |
| `calTzTitle` | cal | (nhóm: cal) | Múi giờ | Time zone | タイムゾーン |  |  |
| `calTzSearch` | cal | (nhóm: cal) | Tìm thành phố (Tokyo, 東京, Hà Nội…) | Search city (Tokyo, 東京, Hà Nội…) | 都市を検索（Tokyo、東京、Hà Nội…） |  |  |
| `calTzEmpty` | cal | (nhóm: cal) | Không tìm thấy múi giờ nào. | No time zones found. | タイムゾーンが見つかりません。 |  |  |
| `calTzYourTime` | cal | (nhóm: cal) | giờ của bạn | your time | あなたの時刻 |  |  |
| `calTzSame` | cal | (nhóm: cal) | Cùng giờ | Same time | 同じ時刻 |  |  |
| `calTzDst` | cal | (nhóm: cal) | giờ mùa hè/đổi giờ | daylight saving time | 夏時間 |  |  |
| `calTzNextDay` | cal | (nhóm: cal) | hôm sau | next day | 翌日 |  |  |
| `calTzPrevDay` | cal | (nhóm: cal) | hôm trước | previous day | 前日 |  |  |
| `calTzSameDay` | cal | (nhóm: cal) | cùng ngày | same day | 同じ日 |  |  |
| `calTzLocked` | cal | (nhóm: cal) | Bạn xem được múi giờ nhưng không sửa. | You can see the time zone but not edit it. | タイムゾーンは閲覧のみで、編集はできません。 |  |  |
| `calTzRuleShifted` | cal | (nhóm: cal) | Ngày lặp trong tuần đã dời theo múi giờ mới. | Repeat weekdays moved to match the new time zone. | 繰り返しの曜日を新しいタイムゾーンに合わせて移しました。 |  |  |
| `calTzOccurrencesMoved` | cal | (nhóm: cal) | Giờ mùa hè khác nhau nên một số lần lặp sẽ lệch giờ so với trước. | Daylight saving differs, so some repeats will shift in time. | 夏時間の違いにより、一部の繰り返しの時刻がずれます。 |  |  |
| `calEventLocation` | cal | (nhóm: cal) | Địa điểm | Location | 場所 |  |  |
| `calEventAttendees` | cal | (nhóm: cal) | Người tham gia | Attendees | 参加者 |  |  |
| `calEventTimeZone` | cal | (nhóm: cal) | Múi giờ | Time zone | タイムゾーン |  |  |
| `calNoneYet` | cal | (nhóm: cal) | Chưa có | None yet | まだありません |  |  |
| `calNoInvitees` | cal | (nhóm: cal) | Chưa mời ai | No one invited | まだ誰も招待していません |  |  |
| `calReminderTitle` | cal | (nhóm: cal) | Lời nhắc | Reminders | リマインダー |  |  |
| `calReminderBefore` | cal | (nhóm: cal) | Nhắc tôi trước | Remind me before | 事前に通知 |  |  |
| `calReminderAdd` | cal | (nhóm: cal) | Thêm | Add | 追加 |  |  |
| `calReminderUnitMin` | cal | (nhóm: cal) | phút | min | 分 |  |  |
| `calReminderUnitHour` | cal | (nhóm: cal) | giờ | hr | 時間 |  |  |
| `calReminderUnitDay` | cal | (nhóm: cal) | ngày | days | 日 |  |  |
| `calReminderRemove` | cal | (nhóm: cal) | Bỏ | Remove | 削除 |  |  |
| `calReminderPreview` | cal | (nhóm: cal) | Sẽ nhắc lúc | Will remind at | 通知する時刻 |  |  |
| `calReminderPast` | cal | (nhóm: cal) | Đã qua | Past | 過去 |  |  |
| `calReminderLimit` | cal | (nhóm: cal) | Tối đa 5 lời nhắc cho mỗi sự kiện. | Up to 5 reminders per event. | 1つの予定につきリマインダーは最大5件です。 |  |  |
| `calReminderLocked` | cal | (nhóm: cal) | Bạn xem được lời nhắc nhưng không sửa. | You can see reminders but not edit them. | リマインダーは閲覧のみで、編集はできません。 |  |  |
| `calReminderFoot` | cal | (nhóm: cal) | Nếu sự kiện đổi giờ, lời nhắc dời theo. Nếu bị hủy, lời nhắc tự hủy. | If the event time changes, reminders move with it. If it’s cancelled, reminders are cancelled too. | 予定の時刻が変わるとリマインダーも移動し、予定が中止されると自動的に取り消されます。 |  |  |
| `calEventReminders` | cal | (nhóm: cal) | Lời nhắc | Reminders | リマインダー |  |  |
| `calNoReminders` | cal | (nhóm: cal) | Không nhắc | No reminder | 通知なし |  |  |
| `calRemindersUnavailable` | cal | (nhóm: cal) | Chưa khả dụng | Not available yet | まだ利用できません |  |  |
| `calCreateNote` | cal | (nhóm: cal) | Tạo ghi chú họp | Create meeting note | 会議ノートを作成 |  |  |
| `calNoteCreating` | cal | (nhóm: cal) | Đang tạo… | Creating… | 作成中… |  |  |
| `calOpenOccurrenceNote` | cal | (nhóm: cal) | Mở ghi chú buổi này | Open this session’s note | この回のノートを開く |  |  |
| `calCreateOccurrenceNote` | cal | (nhóm: cal) | Tạo ghi chú buổi này | Create this session’s note | この回のノートを作成 |  |  |
| `calOpenPreviousNote` | cal | (nhóm: cal) | Mở ghi chú buổi trước | Open previous session’s note | 前回のノートを開く |  |  |
| `calOpenSeriesNote` | cal | (nhóm: cal) | Mở ghi chú cả chuỗi | Open series note | シリーズのノートを開く |  |  |
| `calCreateSeriesNote` | cal | (nhóm: cal) | Tạo ghi chú cả chuỗi | Create series note | シリーズのノートを作成 |  |  |
| `calNoteCreateFailed` | cal | (nhóm: cal) | Không tạo được ghi chú. Kiểm tra mạng rồi thử lại. | Couldn’t create the note. Check your connection and try again. | ノートを作成できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `calQuickSavedOffline` | cal | (nhóm: cal) | Đã lưu trên máy — sẽ đồng bộ khi có mạng | Saved on this device — will sync when you’re online | 端末に保存しました — 接続後に同期します |  |  |
| `calDeleteTitle` | cal | (nhóm: cal) | Xóa sự kiện? | Delete event? | 予定を削除しますか？ |  |  |
| `colorSheetTitle` | color | (nhóm: color) | Màu sự kiện | Event color | 予定の色 |  |  |
| `colorSheetGroup` | color | (nhóm: color) | Màu | Color | 色 |  |  |
| `colorSheetLocked` | color | (nhóm: color) | Bạn thấy màu nhưng không đổi được. | You can see the color but not change it. | 色は閲覧のみで、変更はできません。 |  |  |
| `colorSheetHint` | color | (nhóm: color) | Mỗi màu có kèm tên và hình riêng, nên vẫn phân biệt được khi không nhìn rõ màu. | Each color comes with its own name and shape, so you can tell them apart even if you can’t see color well. | 各色には名前と形が付いているため、色が見分けにくくても区別できます。 |  |  |
| `dayToday` | day | (nhóm: day) | Hôm nay | Today | 今日 |  |  |
| `dayPrevDay` | day | (nhóm: day) | Ngày trước | Previous day | 前の日 |  |  |
| `dayNextDay` | day | (nhóm: day) | Ngày sau | Next day | 次の日 |  |  |
| `dayMore` | day | (nhóm: day) | Thêm | More | その他 |  |  |
| `dayMonthView` | day | (nhóm: day) | Xem theo tháng | Month view | 月表示 |  |  |
| `dayListView` | day | (nhóm: day) | Dạng danh sách | List view | リスト表示 |  |  |
| `dayBack` | day | (nhóm: day) | Quay lại | Back | 戻る |  |  |
| `dayAddToDay` | day | (nhóm: day) | Thêm vào ngày này | Add to this day | この日に追加 |  |  |
| `dayNewEvent` | day | (nhóm: day) | Sự kiện mới | New event | 新しい予定 |  |  |
| `dayNewTask` | day | (nhóm: day) | Việc có hạn | Task with due date | 期限付きタスク |  |  |
| `dayDailyNote` | day | (nhóm: day) | Ghi chú hằng ngày | Daily note | デイリーノート |  |  |
| `dayShared` | day | (nhóm: day) | chung | shared | 共有 |  |  |
| `dayTasksDue` | day | (nhóm: day) | Việc đến hạn | Tasks due | 期限のタスク |  |  |
| `dayOverdue` | day | (nhóm: day) | Quá hạn | Overdue | 期限切れ |  |  |
| `dayNoTasks` | day | (nhóm: day) | Không có công việc nào đến hạn ngày này. | No tasks due on this day. | この日が期限のタスクはありません。 |  |  |
| `dayEvents` | day | (nhóm: day) | Sự kiện | Events | 予定 |  |  |
| `dayAllDay` | day | (nhóm: day) | Cả ngày | All day | 終日 |  |  |
| `dayNoEvents` | day | (nhóm: day) | Chưa có sự kiện nào trong ngày này. | No events on this day yet. | この日の予定はまだありません。 |  |  |
| `dayLive` | day | (nhóm: day) | Đang diễn ra | Happening now | 進行中 |  |  |
| `daySetTime` | day | (nhóm: day) | Đặt giờ | Set time | 時刻を設定 |  |  |
| `daySetTimeTitle` | day | (nhóm: day) | Đặt giờ cho công việc | Set a time for the task | タスクの時刻を設定 |  |  |
| `dayRecreateTask` | day | (nhóm: day) | Tạo lại thành việc mới | Create again as a new task | 新しいタスクとして作り直す |  |  |
| `dayOpenNote` | day | (nhóm: day) | Mở ghi chú | Open note | ノートを開く |  |  |
| `dayTaskFromNote` | day | (nhóm: day) | Tên việc lấy từ ghi chú. | The task name comes from the note. | タスク名はノートから取得しています。 |  |  |
| `dayTaskDeleted` | day | (nhóm: day) | Đã xóa việc | Task deleted | タスクを削除しました |  |  |
| `dayDeleteTask` | day | (nhóm: day) | Xóa việc | Delete task | タスクを削除 |  |  |
| `daySaveTask` | day | (nhóm: day) | Lưu việc | Save task | 保存 |  |  |
| `dayTaskDate` | day | (nhóm: day) | Ngày | Date | 日付 |  |  |
| `dayTaskName` | day | (nhóm: day) | Tên việc | Task name | タスク名 |  |  |
| `dayEditTaskTitle` | day | (nhóm: day) | Sửa việc | Edit task | タスクを編集 |  |  |
| `dayTaskBlockGone` | day | (nhóm: day) | Dòng tạo ra việc này không còn trong ghi chú. | The line that created this task is no longer in the note. | このタスクを作った行はノートにありません。 |  |  |
| `dayTaskNoteGone` | day | (nhóm: day) | Ghi chú của việc này không còn trên máy này. | The note for this task is no longer on this device. | このタスクのノートはこの端末にありません。 |  |  |
| `dayOtherTime` | day | (nhóm: day) | Giờ khác | Other time | その他の時刻 |  |  |
| `dayRemoveTime` | day | (nhóm: day) | Bỏ giờ (chỉ giữ ngày hạn) | Remove time (keep only the due date) | 時刻を外す（期限日のみ残す） |  |  |
| `dayAddTaskTitle` | day | (nhóm: day) | Thêm việc có hạn | Add task with due date | 期限付きタスクを追加 |  |  |
| `dayTaskHint` | day | (nhóm: day) | Ví dụ: Gửi báo giá | For example: Send the quote | 例：見積書を送る |  |  |
| `dayAdd` | day | (nhóm: day) | Thêm | Add | 追加 |  |  |
| `dayTasksFailedTitle` | day | (nhóm: day) | Chưa tải được danh sách việc | Couldn’t load the task list | タスク一覧を読み込めませんでした |  |  |
| `dayRetry` | day | (nhóm: day) | Thử lại | Retry | 再試行 |  |  |
| `daySaving` | day | (nhóm: day) | Đang lưu | Saving | 保存中 |  |  |
| `meetFindTitle` | meet | (nhóm: meet) | Tìm trong ghi chú họp | Search meeting notes | 会議ノートを検索 |  |  |
| `meetFindBack` | meet | (nhóm: meet) | Quay lại | Back | 戻る |  |  |
| `meetFindOffline` | meet | (nhóm: meet) | Ngoại tuyến — chỉ tìm trong ghi chú đã tải trên máy | Offline — searching only notes downloaded on this device | オフライン — 端末に読み込み済みのノートのみ検索します |  |  |
| `meetFindHint` | meet | (nhóm: meet) | Tìm nội dung họp, ví dụ: ngân sách | Search meeting content, e.g. budget | 会議の内容を検索（例：予算） |  |  |
| `meetFindField` | meet | (nhóm: meet) | Tìm trong ghi chú họp | Search meeting notes | 会議ノートを検索 |  |  |
| `meetFindClear` | meet | (nhóm: meet) | Xóa từ khóa | Clear search | キーワードを消去 |  |  |
| `meetFindRecent` | meet | (nhóm: meet) | Tìm gần đây | Recent searches | 最近の検索 |  |  |
| `meetFindAll` | meet | (nhóm: meet) | Tất cả ghi chú họp, mới nhất trước | All meeting notes, newest first | すべての会議ノート（新しい順） |  |  |
| `meetFindEmptyTitle` | meet | (nhóm: meet) | Không thấy cuộc họp nào | No meetings found | 会議が見つかりません |  |  |
| `meetFindEmptyText` | meet | (nhóm: meet) | Thử từ khóa khác hoặc nới bộ lọc. Chỉ tìm trong những cuộc họp đã có ghi chú. | Try another keyword or loosen the filters. Only meetings that have notes are searched. | 別のキーワードを試すか、フィルターを緩めてください。ノートのある会議のみ検索されます。 |  |  |
| `meetFindNoNotesTitle` | meet | (nhóm: meet) | Chưa có ghi chú họp nào | No meeting notes yet | 会議ノートはまだありません |  |  |
| `meetFindNoNotesText` | meet | (nhóm: meet) | Ghi chú gắn vào cuộc họp sẽ tìm được ở đây. | Notes attached to meetings can be found here. | 会議に付けたノートはここで検索できます。 |  |  |
| `meetFindClearFilters` | meet | (nhóm: meet) | Xóa bộ lọc | Clear filters | フィルターを解除 |  |  |
| `meetFindErrorTitle` | meet | (nhóm: meet) | Chưa tải được ghi chú họp | Couldn’t load meeting notes | 会議ノートを読み込めませんでした |  |  |
| `meetFindRetry` | meet | (nhóm: meet) | Thử lại | Retry | 再試行 |  |  |
| `meetFindFilters` | meet | (nhóm: meet) | Bộ lọc | Filters | フィルター |  |  |
| `meetFindFiltersGroup` | meet | (nhóm: meet) | Bộ lọc đang bật | Active filters | 適用中のフィルター |  |  |
| `meetFindSheetDate` | meet | (nhóm: meet) | Thời gian | Time | 期間 |  |  |
| `meetFindSheetPeople` | meet | (nhóm: meet) | Người tham dự | Attendees | 出席者 |  |  |
| `meetFindSheetTags` | meet | (nhóm: meet) | Thẻ / dự án | Tag / project | タグ／プロジェクト |  |  |
| `meetFindSheetType` | meet | (nhóm: meet) | Loại họp | Meeting type | 会議の種類 |  |  |
| `meetFindRecurringOnly` | meet | (nhóm: meet) | Chỉ họp lặp | Recurring only | 繰り返しのみ |  |  |
| `meetFindRecurring` | meet | (nhóm: meet) | Họp lặp | Recurring | 繰り返し |  |  |
| `meetFindClearSheet` | meet | (nhóm: meet) | Xóa lọc | Clear filter | 解除 |  |  |
| `meetFindAnyTime` | meet | (nhóm: meet) | Mọi lúc | Any time | いつでも |  |  |
| `meetFindDays7` | meet | (nhóm: meet) | 7 ngày | 7 days | 7日間 |  |  |
| `meetFindDays30` | meet | (nhóm: meet) | 30 ngày | 30 days | 30日間 |  |  |
| `meetFindLastWeek` | meet | (nhóm: meet) | Tuần trước | Last week | 先週 |  |  |
| `meetFindNoPeople` | meet | (nhóm: meet) | Chưa có người tham dự nào được ghi trong các cuộc họp này. | No attendees are recorded in these meetings yet. | これらの会議には出席者の記録がまだありません。 |  |  |
| `meetFindNoTags` | meet | (nhóm: meet) | Chưa có thẻ nào ở các ghi chú họp. | No tags on meeting notes yet. | 会議ノートにタグはまだありません。 |  |  |
| `meetingTitle` | meeting | (nhóm: meeting) | Họp và ghi chú | Meetings and notes | 会議とノート |  |  |
| `meetingBack` | meeting | (nhóm: meeting) | Quay lại | Back | 戻る |  |  |
| `meetingOffline` | meeting | (nhóm: meeting) | Ngoại tuyến — chỉ hiện ghi chú đã tải | Offline — showing only downloaded notes | オフライン — 読み込み済みのノートのみ表示 |  |  |
| `meetingWeekGroup` | meeting | (nhóm: meeting) | Tuần này | This week | 今週 |  |  |
| `meetingFilterGroup` | meeting | (nhóm: meeting) | Lọc theo ghi chú | Filter by notes | ノートで絞り込み |  |  |
| `meetingPreview` | meeting | (nhóm: meeting) | Xem trước | Preview | プレビュー |  |  |
| `meetingToday` | meeting | (nhóm: meeting) | Hôm nay | Today | 今日 |  |  |
| `meetingYesterday` | meeting | (nhóm: meeting) | Hôm qua | Yesterday | 昨日 |  |  |
| `meetingTomorrow` | meeting | (nhóm: meeting) | Ngày mai | Tomorrow | 明日 |  |  |
| `meetingNote` | meeting | (nhóm: meeting) | Ghi chú | Note | ノート |  |  |
| `meetingNoNote` | meeting | (nhóm: meeting) | Chưa ghi | Not written | 未記入 |  |  |
| `meetingQuick` | meeting | (nhóm: meeting) | Ghi nhanh | Quick note | クイックメモ |  |  |
| `meetingLegendHas` | meeting | (nhóm: meeting) | Có ghi chú | Has note | ノートあり |  |  |
| `meetingLegendMissed` | meeting | (nhóm: meeting) | Đã họp, chưa ghi | Met, no note | 開催済み・ノートなし |  |  |
| `meetingLegendUpcoming` | meeting | (nhóm: meeting) | Sắp tới | Upcoming | 今後 |  |  |
| `meetingEmptyTitle` | meeting | (nhóm: meeting) | Không có cuộc họp nào | No meetings | 会議はありません |  |  |
| `meetingNoMatch` | meeting | (nhóm: meeting) | Không có cuộc họp nào khớp | No matching meetings | 一致する会議はありません |  |  |
| `meetingNoMeetingThatDay` | meeting | (nhóm: meeting) | Ngày này chưa có cuộc họp | No meetings on this day | この日に会議はありません |  |  |
| `meetingErrorTitle` | meeting | (nhóm: meeting) | Chưa tải được lịch | Couldn’t load the calendar | カレンダーを読み込めませんでした |  |  |
| `meetingRetry` | meeting | (nhóm: meeting) | Thử lại | Retry | 再試行 |  |  |
| `meetingQuickTitle` | meeting | (nhóm: meeting) | Ghi nhanh cho cuộc họp | Quick note for the meeting | 会議のクイックメモ |  |  |
| `meetingQuickHint` | meeting | (nhóm: meeting) | Quyết định, việc cần làm, ý chính… | Decisions, to-dos, key points… | 決定事項、やること、要点… |  |  |
| `meetingQuickField` | meeting | (nhóm: meeting) | Nội dung ghi nhanh | Quick note text | クイックメモの内容 |  |  |
| `meetingLater` | meeting | (nhóm: meeting) | Để sau | Later | 後で |  |  |
| `meetingSave` | meeting | (nhóm: meeting) | Lưu vào cuộc họp | Save to meeting | 会議に保存 |  |  |
| `meetingSaving` | meeting | (nhóm: meeting) | Đang lưu… | Saving… | 保存中… |  |  |
| `meetingFindEntry` | meeting | (nhóm: meeting) | Tìm trong ghi chú họp | Search meeting notes | 会議ノートを検索 |  |  |
| `meetingTasksEntry` | meeting | (nhóm: meeting) | Việc từ cuộc họp | Tasks from meetings | 会議からのタスク |  |  |
| `meetTasksTitle` | meet | (nhóm: meet) | Việc từ cuộc họp | Tasks from meetings | 会議からのタスク |  |  |
| `meetTasksBack` | meet | (nhóm: meet) | Quay lại | Back | 戻る |  |  |
| `meetTasksOffline` | meet | (nhóm: meet) | Ngoại tuyến — thay đổi lưu trên máy, đồng bộ khi có mạng | Offline — changes are saved on this device and sync when you’re online | オフライン — 変更は端末に保存され、接続後に同期します |  |  |
| `meetTasksByMeeting` | meet | (nhóm: meet) | Theo cuộc họp | By meeting | 会議別 |  |  |
| `meetTasksByDue` | meet | (nhóm: meet) | Theo hạn | By due date | 期限別 |  |  |
| `meetTasksEveryone` | meet | (nhóm: meet) | Tất cả | Everyone | 全員 |  |  |
| `meetTasksMine` | meet | (nhóm: meet) | Của tôi | Mine | 自分の |  |  |
| `meetTasksPersonEmptyText` | meet | (nhóm: meet) | Bật “Hiện việc đã xong” để xem các việc đã hoàn thành. | Turn on “Show completed tasks” to see finished ones. | 「完了したタスクを表示」をオンにすると、完了済みのタスクを確認できます。 |  |  |
| `meetTasksShowDone` | meet | (nhóm: meet) | Hiện việc đã xong | Show completed tasks | 完了したタスクを表示 |  |  |
| `meetTasksGroupLabel` | meet | (nhóm: meet) | Cách nhóm việc | Group tasks by | タスクのグループ化 |  |  |
| `meetTasksWhoLabel` | meet | (nhóm: meet) | Lọc theo người nhận | Filter by assignee | 担当者で絞り込み |  |  |
| `meetTasksEmptyTitle` | meet | (nhóm: meet) | Không còn việc từ họp | No tasks left from meetings | 会議からのタスクは残っていません |  |  |
| `meetTasksEmptyText` | meet | (nhóm: meet) | Mọi việc phát sinh từ cuộc họp đã xong. | All tasks from meetings are done. | 会議から生じたタスクはすべて完了しました。 |  |  |
| `meetTasksNoneTitle` | meet | (nhóm: meet) | Chưa có việc nào từ họp | No tasks from meetings yet | 会議からのタスクはまだありません |  |  |
| `meetTasksNoneText` | meet | (nhóm: meet) | Việc trong ghi chú họp sẽ hiện ở đây. | Tasks in meeting notes will show here. | 会議ノート内のタスクがここに表示されます。 |  |  |
| `meetTasksErrorTitle` | meet | (nhóm: meet) | Chưa tải được việc | Couldn’t load tasks | タスクを読み込めませんでした |  |  |
| `meetTasksRetry` | meet | (nhóm: meet) | Thử lại | Retry | 再試行 |  |  |
| `meetTasksUndo` | meet | (nhóm: meet) | Hoàn tác | Undo | 元に戻す |  |  |
| `meetTasksToday` | meet | (nhóm: meet) | Hôm nay | Today | 今日 |  |  |
| `meetTasksTomorrow` | meet | (nhóm: meet) | Ngày mai | Tomorrow | 明日 |  |  |
| `meetTasksOverdue` | meet | (nhóm: meet) | Quá hạn | Overdue | 期限切れ |  |  |
| `meetTasksWeek` | meet | (nhóm: meet) | Trong tuần | This week | 今週中 |  |  |
| `meetTasksLater` | meet | (nhóm: meet) | Sau đó | Later | それ以降 |  |  |
| `meetTasksDone` | meet | (nhóm: meet) | Đã xong | Done | 完了 |  |  |
| `meetTasksReopened` | meet | (nhóm: meet) | Đã mở lại việc | Task reopened | タスクを再開しました |  |  |
| `meetTasksViewOnly` | meet | (nhóm: meet) | Bạn chỉ có quyền xem nên không đổi được trạng thái việc | You have view-only access, so you can’t change a task’s status | 閲覧のみの権限のため、タスクの状態は変更できません |  |  |
| `calOfflineTitle` | cal | (nhóm: cal) | Lịch khi ngoại tuyến | Calendar offline | オフライン時のカレンダー |  |  |
| `calOfflineBack` | cal | (nhóm: cal) | Quay lại | Back | 戻る |  |  |
| `calOfflineQueue` | cal | (nhóm: cal) | Hàng đợi đồng bộ | Sync queue | 同期キュー |  |  |
| `calOfflineDeletedFallback` | cal | (nhóm: cal) | Sự kiện đã xóa | Deleted event | 削除された予定 |  |  |
| `calOfflineOfflineHint` | cal | (nhóm: cal) | Hiện ngay trên lịch của bạn, gửi lên khi có mạng. | Shows on your calendar right away and is sent when you’re online. | カレンダーにすぐ表示され、接続後に送信されます。 |  |  |
| `calOfflineSyncingHint` | cal | (nhóm: cal) | Bạn cứ dùng lịch bình thường. | Keep using the calendar as usual. | いつもどおりカレンダーをお使いください。 |  |  |
| `calOfflineOkHint` | cal | (nhóm: cal) | Mọi thay đổi lịch đã được gửi. | All calendar changes have been sent. | カレンダーの変更はすべて送信されました。 |  |  |
| `calOfflineEmpty` | cal | (nhóm: cal) | Không có thay đổi lịch nào đang chờ. | No calendar changes are waiting. | 待機中のカレンダーの変更はありません。 |  |  |
| `calOfflineCreate` | cal | (nhóm: cal) | Tạo sự kiện (ngoại tuyến) | Create event (offline) | 予定を作成（オフライン） |  |  |
| `calOfflineWaitNetwork` | cal | (nhóm: cal) | Chờ có mạng | Waiting for connection | 接続待ち |  |  |
| `calOfflineSending` | cal | (nhóm: cal) | Đang gửi… | Sending… | 送信中… |  |  |
| `calOfflineSyncNow` | cal | (nhóm: cal) | Đồng bộ ngay | Sync now | 今すぐ同期 |  |  |
| `calOfflineViewOnly` | cal | (nhóm: cal) | Bạn chỉ có quyền xem nên không tạo được sự kiện khi ngoại tuyến. | You have view-only access, so you can’t create events while offline. | 閲覧のみの権限のため、オフライン中は予定を作成できません。 |  |  |
| `calOfflineFoot` | cal | (nhóm: cal) | Thay đổi lưu trên máy, không mất khi tắt và mở lại app. Nếu người khác đã xóa sự kiện bạn sửa, app báo rõ và giữ nội dung của bạn. | Changes are stored on this device and survive closing and reopening the app. If someone else deleted an event you edited, the app tells you and keeps your content. | 変更は端末に保存され、アプリを閉じて開き直しても失われません。他の人が編集中の予定を削除した場合は、アプリが知らせてあなたの内容を保持します。 |  |  |
| `calOfflineSyncing` | cal | (nhóm: cal) | Đang đồng bộ… | Syncing… | 同期中… |  |  |
| `calOfflineAllSynced` | cal | (nhóm: cal) | Đã đồng bộ xong | Sync complete | 同期が完了しました |  |  |
| `timeSheetTitle` | time | (nhóm: time) | Chọn giờ | Pick a time | 時刻を選択 |  |  |
| `timeSheetStep` | time | (nhóm: time) | Bước 15 phút | 15-minute steps | 15分刻み |  |  |
| `timeSheetHourGroup` | time | (nhóm: time) | Giờ và phút | Hours and minutes | 時と分 |  |  |
| `timeSheetHour` | time | (nhóm: time) | Giờ | Hour | 時 |  |  |
| `timeSheetMinute` | time | (nhóm: time) | Phút | Minute | 分 |  |  |
| `timeSheetEndsAfter` | time | (nhóm: time) | Kết thúc sau | Ends after | 終了まで |  |  |
| `taskDoneTitle` | task | (nhóm: task) | Hoàn thành công việc | Complete tasks | タスクの完了 |  |  |
| `taskDoneOffline` | task | (nhóm: task) | Ngoại tuyến — đánh dấu áp dụng trên máy, đồng bộ sau | Offline — marks apply on this device and sync later | オフライン — 完了マークは端末に反映され、後で同期します |  |  |
| `taskDoneLead` | task | (nhóm: task) | Một công việc, hai nơi: tick ở lịch hoặc ở ghi chú đều được, nơi kia cập nhật ngay. | One task, two places: tick it in the calendar or in the note and the other updates right away. | 1つのタスクを2か所で：カレンダーでもノートでもチェックでき、もう一方にすぐ反映されます。 |  |  |
| `taskDoneCalHead` | task | (nhóm: task) | Trên lịch · Việc đến hạn | On the calendar · Tasks due | カレンダー · 期限のタスク |  |  |
| `taskDoneNoteHead` | task | (nhóm: task) | Trong ghi chú sự kiện | In the event note | 予定のノート内 |  |  |
| `taskDoneNoteTitle` | task | (nhóm: task) | Việc cần làm | To-dos | やること |  |  |
| `taskDoneTaskTitle` | task | (nhóm: task) | Gửi báo giá cho Kuma | Send the quote to Kuma | Kumaに見積書を送る |  |  |
| `taskDoneTaskSub` | task | (nhóm: task) | 09:30 · Họp kế hoạch quý 4 | 09:30 · Q4 planning meeting | 09:30 · 第4四半期の計画会議 |  |  |
| `taskDoneOpen` | task | (nhóm: task) | Chưa hoàn thành | Not done yet | 未完了 |  |  |
| `taskDoneAssignee` | task | (nhóm: task) | Người được giao: Linh Trần · mọi người có quyền sửa đều tick được | Assignee: Linh Trần · anyone who can edit may tick | 担当者：Linh Trần · 編集権限のある人なら誰でも完了にできます |  |  |
| `taskDoneViewer` | task | (nhóm: task) | Bạn chỉ có quyền xem hoặc bình luận nên ô hoàn thành bị khóa. Người có quyền chỉnh sửa tick được, kể cả khi không phải người được giao. | You have view or comment access only, so the checkbox is locked. People with edit access can tick it, even if they’re not the assignee. | 閲覧またはコメントのみの権限のため、完了チェックはロックされています。編集権限のある人は、担当者でなくてもチェックできます。 |  |  |
| `taskDoneSaving` | task | (nhóm: task) | Đang lưu | Saving | 保存中 |  |  |
| `taskDoneError` | task | (nhóm: task) | Không lưu được, đã hoàn tác. Kiểm tra mạng rồi thử lại. | Couldn’t save — undone. Check your connection and try again. | 保存できなかったため元に戻しました。接続を確認してもう一度お試しください。 |  |  |
| `taskDoneUndo` | task | (nhóm: task) | Hoàn tác | Undo | 元に戻す |  |  |
| `taskDoneHistHead` | task | (nhóm: task) | Lịch sử gần đây | Recent history | 最近の履歴 |  |  |
| `taskDoneHistEmpty` | task | (nhóm: task) | Chưa có lịch sử — thử tick. | No history yet — try ticking. | 履歴はまだありません — チェックしてみましょう。 |  |  |
| `taskDoneLabHead` | task | (nhóm: task) | Phòng thử | Playground | お試し |  |  |
| `taskDoneRemote` | task | (nhóm: task) | Hà tick ở máy khác | Hà ticks on another device | Hàが別の端末でチェック |  |  |
| `taskDoneFailNext` | task | (nhóm: task) | Lần lưu tới sẽ lỗi | Next save will fail | 次の保存を失敗にする |  |  |
| `taskDoneReset` | task | (nhóm: task) | Đặt lại công việc | Reset task | タスクをリセット |  |  |
| `taskDoneMe` | task | (nhóm: task) | Bạn | You | あなた |  |  |
| `taskDoneHa` | task | (nhóm: task) | Hà | Hà | Hà |  | en giống vi; ja giống vi |
| `calColor0` | cal | (nhóm: cal) | Xanh ngọc | Teal | ティール |  |  |
| `calColor1` | cal | (nhóm: cal) | Xanh dương | Blue | 青 |  |  |
| `calColor2` | cal | (nhóm: cal) | Tím | Purple | 紫 |  |  |
| `calColor3` | cal | (nhóm: cal) | Hồng | Pink | ピンク |  |  |
| `calColor4` | cal | (nhóm: cal) | Cam | Orange | オレンジ |  |  |
| `calColor5` | cal | (nhóm: cal) | Vàng | Yellow | 黄 |  |  |
| `calColor6` | cal | (nhóm: cal) | Xanh lá | Green | 緑 |  |  |
| `calColor7` | cal | (nhóm: cal) | Xám | Gray | グレー |  |  |
| `dayCheckedOn` | day | (nhóm: day) | Bỏ đánh dấu hoàn thành | Unmark as done | 完了を解除 |  |  |
| `dayCheckedOff` | day | (nhóm: day) | Đánh dấu hoàn thành | Mark as done | 完了にする |  |  |
| `calOfflineAll` | cal | (nhóm: cal) | Mọi sự kiện đã lưu trên máy này đều xem được khi ngoại tuyến. | All events saved on this device can be viewed offline. | この端末に保存されたすべての予定はオフラインで表示できます。 |  |  |
| `calOfflineKindCreate` | cal | (nhóm: cal) | Tạo mới | Created | 作成 |  |  |
| `calOfflineKindUpdate` | cal | (nhóm: cal) | Đã sửa | Edited | 編集 |  |  |
| `calOfflineKindDelete` | cal | (nhóm: cal) | Đã xóa | Deleted | 削除 |  |  |
| `calOfflineStateWaiting` | cal | (nhóm: cal) | Chờ đồng bộ | Waiting to sync | 同期待ち |  |  |
| `calOfflineStateConflict` | cal | (nhóm: cal) | Cần gộp | Needs merging | 統合が必要 |  |  |
| `calOfflineStateRejected` | cal | (nhóm: cal) | Bị từ chối | Rejected | 拒否されました |  |  |
| `calOfflineRejectedWithout` | cal | (nhóm: cal) | Không áp dụng được. Nội dung bạn nhập vẫn được giữ để xem hoặc sao chép. | Couldn’t apply. What you entered is kept so you can view or copy it. | 適用できませんでした。入力した内容は、確認やコピーのために保持されています。 |  |  |
| `calDayNotLoaded` | cal | (nhóm: cal) | Ngày này chưa được tải về máy. Cần mạng để xem. | This day hasn’t been downloaded to this device. You need a connection to view it. | この日はまだ端末に読み込まれていません。表示には接続が必要です。 |  |  |
| `calDayEmptyHint` | cal | (nhóm: cal) | Ngày này còn trống — chạm một khung giờ hoặc nút + để tạo sự kiện. | This day is empty — tap a time slot or the + button to create an event. | この日は空いています — 時間枠か＋ボタンをタップして予定を作成します。 |  |  |
| `calMonthHint` | cal | (nhóm: cal) | Vuốt ngang để đổi tháng · chạm ngày để xem trước | Swipe sideways to change month · tap a day to preview | 横にスワイプで月を切り替え · 日をタップでプレビュー |  |  |
| `calRangeNotLoaded` | cal | (nhóm: cal) | Khoảng thời gian này chưa được tải về máy. Cần mạng để xem. | This period hasn’t been downloaded to this device. You need a connection to view it. | この期間はまだ端末に読み込まれていません。表示には接続が必要です。 |  |  |
| `calNoEventsLabel` | cal | (nhóm: cal) | không có sự kiện | no events | 予定なし |  |  |
| `calNoEvents` | cal | (nhóm: cal) | Không có sự kiện | No events | 予定なし |  |  |
| `calOpenDay` | cal | (nhóm: cal) | Mở ngày | Open day | 日を開く |  |  |
| `calAddEvent` | cal | (nhóm: cal) | Thêm sự kiện | Add event | 予定を追加 |  |  |
| `calNoDataDay` | cal | (nhóm: cal) | Chưa có dữ liệu ngày này trên máy. | No data for this day on this device yet. | この日のデータはまだ端末にありません。 |  |  |
| `calEmptyAdd` | cal | (nhóm: cal) | Lịch còn trống — chạm “Thêm” để tạo sự kiện đầu tiên. | The calendar is empty — tap “Add” to create the first event. | カレンダーは空です — 「追加」をタップして最初の予定を作成します。 |  |  |
| `calDayEmptyShort` | cal | (nhóm: cal) | Ngày này chưa có sự kiện. | No events on this day yet. | この日の予定はまだありません。 |  |  |
| `calWeekNotLoaded` | cal | (nhóm: cal) | Tuần này chưa được tải về máy. Cần mạng để xem. | This week hasn’t been downloaded to this device. You need a connection to view it. | 今週はまだ端末に読み込まれていません。表示には接続が必要です。 |  |  |
| `calWeekEmpty` | cal | (nhóm: cal) | Tuần này chưa có sự kiện — chạm nút + để tạo. | No events this week — tap + to create one. | 今週の予定はまだありません — ＋をタップして作成します。 |  |  |
| `calWeekDragHint` | cal | (nhóm: cal) | Kéo trên lưới để tạo sự kiện. Giữ rồi kéo một sự kiện để dời giờ. | Drag on the grid to create an event. Press and hold an event, then drag to move it. | グリッドをドラッグして予定を作成します。予定を長押ししてドラッグすると時間を移動できます。 |  |  |
| `calWeekDragHintClose` | cal | (nhóm: cal) | Đóng gợi ý | Dismiss tip | ヒントを閉じる |  |  |
| `calViewOnlyBadge` | cal | (nhóm: cal) | Chỉ xem | View only | 閲覧のみ |  |  |
| `calSearch` | cal | (nhóm: cal) | Tìm sự kiện | Search events | 予定を検索 |  |  |
| `calOfflineViewable` | cal | (nhóm: cal) | Ngoại tuyến — xem được sự kiện đã tải | Offline — downloaded events are viewable | オフライン — 読み込み済みの予定を表示できます |  |  |
| `calDetails` | cal | (nhóm: cal) | Chi tiết | Details | 詳細 |  |  |
| `calPrevMonth` | cal | (nhóm: cal) | Tháng trước | Previous month | 前の月 |  |  |
| `calNextMonth` | cal | (nhóm: cal) | Tháng sau | Next month | 次の月 |  |  |
| `calViewDay` | cal | (nhóm: cal) | Ngày | Day | 日 |  |  |
| `calViewWeek` | cal | (nhóm: cal) | Tuần | Week | 週 |  |  |
| `calViewMonth` | cal | (nhóm: cal) | Tháng | Month | 月 |  |  |
| `calViewList` | cal | (nhóm: cal) | Danh sách | List | リスト |  |  |
| `calGoogle` | cal | (nhóm: cal) | Lịch Google | Google Calendar | Googleカレンダー |  |  |
| `calOfflineView` | cal | (nhóm: cal) | Xem khi ngoại tuyến | View offline | オフライン表示 |  |  |
| `calDuplicate` | cal | (nhóm: cal) | Nhân bản | Duplicate | 複製 |  |  |
| `planBack` | plan | (nhóm: plan) | Quay lại | Back | 戻る |  |  |
| `planFree` | plan | (nhóm: plan) | Miễn phí | Free | 無料 |  |  |
| `planTeam` | plan | (nhóm: plan) | Team | Team | Team |  | en giống vi; ja giống vi |
| `planG1` | plan | (nhóm: plan) | Chưa bán gói nào. Giới hạn hiển thị chỉ để minh họa. | No plan is on sale. The limits shown are only illustrative. | 販売中のプランはありません。表示している上限は説明用の例です。 |  |  |
| `planCurrentTitle` | plan | (nhóm: plan) | Gói | Plan | プラン |  |  |
| `planCurrentPlan` | plan | (nhóm: plan) | Gói hiện tại | Current plan | 現在のプラン |  |  |
| `planPlanLimits` | plan | (nhóm: plan) | Giới hạn gói | Plan limits | プランの上限 |  |  |
| `planOffline` | plan | (nhóm: plan) | Ngoại tuyến — đang hiện thông tin gói đã tải lần gần nhất, có thể chưa mới | Offline — showing plan info from the last load, it may be out of date | オフライン — 前回取得したプラン情報を表示中です。最新でない可能性があります |  |  |
| `planOverBanner` | plan | (nhóm: plan) | Team đang vượt giới hạn của gói Miễn phí (do hạ gói). Dữ liệu vẫn nguyên và đọc được; chỉ việc thêm mới bị chặn. | Team is over the Free plan limits (after a downgrade). Your data is intact and readable; only adding new items is blocked. | チームは無料プランの上限を超えています（ダウングレードのため）。データはそのまま読めます。新規追加のみブロックされます。 |  |  |
| `planNoUsage` | plan | (nhóm: plan) | Bạn chỉ xem được tên gói của team. Mức đang dùng chỉ Chủ sở hữu và Quản trị viên thấy. Cần biết thêm thì hỏi họ. | You can only see the team's plan name. Usage is visible to the Owner and Admins only. Ask them if you need to know more. | チームのプラン名のみ表示されます。使用量はオーナーと管理者だけが確認できます。詳しくは彼らに尋ねてください。 |  |  |
| `planOwnerOnly` | plan | (nhóm: plan) | Chỉ Chủ sở hữu mới mua hoặc quản lý gói. Bạn xem được giới hạn và mức dùng. | Only the Owner can buy or manage the plan. You can see the limits and usage. | プランの購入と管理ができるのはオーナーだけです。上限と使用量は確認できます。 |  |  |
| `planUpgrade` | plan | (nhóm: plan) | Nâng cấp | Upgrade | アップグレード |  |  |
| `planErrorTitle` | plan | (nhóm: plan) | Chưa tải được thông tin gói | Couldn't load plan info | プラン情報を読み込めませんでした |  |  |
| `planErrorText` | plan | (nhóm: plan) | Dữ liệu trong app vẫn an toàn. Thử lại khi có mạng. | Your data in the app is safe. Try again when you're online. | アプリ内のデータは安全です。オンラインのときにもう一度お試しください。 |  |  |
| `planRetry` | plan | (nhóm: plan) | Thử lại | Try again | 再試行 |  |  |
| `planUnavailableTitle` | plan | (nhóm: plan) | Gói chưa khả dụng | Plans unavailable | プランは利用できません |  |  |
| `planUnavailableText` | plan | (nhóm: plan) | Gói và thanh toán chưa khả dụng ở bản này. Dữ liệu của bạn không bị giới hạn. | Plans and billing aren't available in this version. Your data isn't limited. | このバージョンではプランと課金は利用できません。データは制限されません。 |  |  |
| `planTryInvite` | plan | (nhóm: plan) | Mời thêm một thành viên | Invite one more member | メンバーをもう1人招待 |  |  |
| `planTryInviteHint` | plan | (nhóm: plan) | Thanh giới hạn đầy dần; chạm giới hạn thì app chặn và giải thích. | The limit bar fills up; at the limit the app blocks and explains. | 上限バーが少しずつ埋まり、上限に達するとアプリがブロックして理由を説明します。 |  |  |
| `planRoomLeft` | plan | (nhóm: plan) | Còn chỗ để mời thêm | Room to invite more | まだ招待できます |  |  |
| `planMeterOk` | plan | (nhóm: plan) | Còn thoải mái | Plenty left | 余裕あり |  |  |
| `planMeterNear` | plan | (nhóm: plan) | Sắp đạt giới hạn | Close to the limit | 上限に近づいています |  |  |
| `planMeterFull` | plan | (nhóm: plan) | Đã đạt giới hạn — chặn thêm mới | Limit reached — new items blocked | 上限に達しました — 新規追加はブロックされます |  |  |
| `planMembers` | plan | (nhóm: plan) | Thành viên | Members | メンバー |  |  |
| `planWorkspaces` | plan | (nhóm: plan) | Không gian làm việc | Workspaces | ワークスペース |  |  |
| `planStorage` | plan | (nhóm: plan) | Dung lượng | Storage | ストレージ |  |  |
| `planHistory` | plan | (nhóm: plan) | Lịch sử phiên bản | Version history | バージョン履歴 |  |  |
| `planUpgradeTitle` | plan | (nhóm: plan) | Nâng cấp gói | Upgrade plan | プランをアップグレード |  |  |
| `planUpgradeOffline` | plan | (nhóm: plan) | Ngoại tuyến — cần có mạng để nâng cấp | Offline — you need a connection to upgrade | オフライン — アップグレードにはネットワーク接続が必要です |  |  |
| `planUpgradeOwnerOnly` | plan | (nhóm: plan) | Chỉ Chủ sở hữu mới nâng cấp được. Hãy nhờ Chủ sở hữu nâng cấp gói giúp team. | Only the Owner can upgrade. Ask the Owner to upgrade the plan for the team. | アップグレードできるのはオーナーだけです。オーナーにチームのプランのアップグレードを依頼してください。 |  |  |
| `planBackToSettings` | plan | (nhóm: plan) | Quay lại Cài đặt | Back to Settings | 設定に戻る |  |  |
| `planUpgradeUnavailable` | plan | (nhóm: plan) | Bản này chưa bán gói nào và chưa có thanh toán. | This version doesn't sell any plan and has no billing. | このバージョンではプランを販売しておらず、支払い機能もありません。 |  |  |
| `planUpgradeIntro` | plan | (nhóm: plan) | Một gói trả phí cho cả team. Giới hạn cao hơn; dữ liệu đã có không bao giờ bị khóa. | One paid plan for the whole team. Higher limits; existing data is never locked. | チーム全体で1つの有料プラン。上限が上がり、既存のデータがロックされることはありません。 |  |  |
| `planCompare` | plan | (nhóm: plan) | Bảng so sánh | Comparison | 比較表 |  |  |
| `planAlwaysFree` | plan | (nhóm: plan) | Đọc, xuất và khôi phục luôn miễn phí | Reading, exporting and restoring are always free | 閲覧・エクスポート・復元は常に無料 |  |  |
| `planRecommended` | plan | (nhóm: plan) | Khuyên dùng | Recommended | おすすめ |  |  |
| `planChooseTeam` | plan | (nhóm: plan) | Chọn gói Team | Choose the Team plan | Teamプランを選ぶ |  |  |
| `planSwitched` | plan | (nhóm: plan) | Đã chuyển sang gói Team | Switched to the Team plan | Teamプランに切り替えました |  |  |
| `planPriceTbd` | plan | (nhóm: plan) | Giá chưa công bố | Price not announced | 価格は未発表 |  |  |
| `planLimitOffline` | plan | (nhóm: plan) | Ngoại tuyến — nội dung bạn tạo vẫn được giữ trên máy và đồng bộ khi có mạng | Offline — what you create stays on this device and syncs when you're online | オフライン — 作成した内容はこの端末に保存され、オンラインになると同期されます |  |  |
| `planYourData` | plan | (nhóm: plan) | Dữ liệu của bạn | Your data | あなたのデータ |  |  |
| `planNoLoss` | plan | (nhóm: plan) | Không mất gì cả. | Nothing is lost. | 失われるものはありません。 |  |  |
| `planStillThere` | plan | (nhóm: plan) | Mọi ghi chú, sự kiện, bình luận vẫn nguyên. | All notes, events and comments are intact. | すべてのノート、予定、コメントはそのままです。 |  |  |
| `planStillWorks` | plan | (nhóm: plan) | Vẫn đọc, sửa, bình luận và xuất dữ liệu như bình thường. | You can still read, edit, comment and export as usual. | 閲覧、編集、コメント、エクスポートはこれまでどおりできます。 |  |  |
| `planYouCan` | plan | (nhóm: plan) | Bạn có thể | You can | できること |  |  |
| `planUpgradeTeam` | plan | (nhóm: plan) | Nâng cấp gói Team | Upgrade to Team | Teamにアップグレード |  |  |
| `planCleanup` | plan | (nhóm: plan) | Dọn bớt để có chỗ | Free up some space | 整理して空きを作る |  |  |
| `planAskOwner` | plan | (nhóm: plan) | Hãy nhờ Chủ sở hữu hoặc Quản trị viên | Ask the Owner or an Admin | オーナーまたは管理者に依頼 |  |  |
| `planCopyMessage` | plan | (nhóm: plan) | Sao chép lời nhắn | Copy message | メッセージをコピー |  |  |
| `planCopied` | plan | (nhóm: plan) | Đã sao chép lời nhắn | Message copied | メッセージをコピーしました |  |  |
| `planOwnerMessage` | plan | (nhóm: plan) | Team mình đã chạm giới hạn gói. Nhờ Chủ sở hữu nâng cấp gói giúp mình nhé. | Our team hit the plan limit. Could you upgrade the plan for us? | チームがプランの上限に達しました。プランのアップグレードをお願いできますか？ |  |  |
| `planLimitOwnerOnly` | plan | (nhóm: plan) | Chỉ Chủ sở hữu mới nâng cấp được. Bạn có thể dọn bớt hoặc nhờ Chủ sở hữu. | Only the Owner can upgrade. You can free up space or ask the Owner. | アップグレードできるのはオーナーだけです。整理するか、オーナーに依頼してください。 |  |  |
| `notifTitle` | notif | (nhóm: notif) | Thông báo | Notifications | 通知 |  |  |
| `notifBack` | notif | (nhóm: notif) | Quay lại | Back | 戻る |  |  |
| `notifMarkAll` | notif | (nhóm: notif) | Đánh dấu tất cả đã đọc | Mark all as read | すべて既読にする |  |  |
| `notifOffline` | notif | (nhóm: notif) | Đang xem thông báo đã tải. Thông báo mới sẽ đến khi có mạng. | Showing loaded notifications. New ones will arrive when you're online. | 読み込み済みの通知を表示中です。新しい通知はオンラインになると届きます。 |  |  |
| `notifPushOff` | notif | (nhóm: notif) | Thông báo đẩy đang tắt trên máy — bạn vẫn thấy chúng ở đây. | Push notifications are off on this device — you still see them here. | この端末ではプッシュ通知がオフです — 通知はここで確認できます。 |  |  |
| `notifHowToEnable` | notif | (nhóm: notif) | Cách bật | How to turn on | オンにする方法 |  |  |
| `notifErrorTitle` | notif | (nhóm: notif) | Chưa tải được thông báo | Couldn't load notifications | 通知を読み込めませんでした |  |  |
| `notifErrorText` | notif | (nhóm: notif) | Các thông báo đã tải vẫn xem được. Thử lại khi có mạng. | Notifications already loaded are still viewable. Try again when you're online. | 読み込み済みの通知は引き続き表示できます。オンラインのときにもう一度お試しください。 |  |  |
| `notifUnavailable` | notif | (nhóm: notif) | Hộp thông báo chưa khả dụng ở bản này. | The notification inbox isn't available in this version. | このバージョンでは通知ボックスは利用できません。 |  |  |
| `notifRetry` | notif | (nhóm: notif) | Thử lại | Try again | 再試行 |  |  |
| `notifEmptyTitle` | notif | (nhóm: notif) | Chưa có thông báo nào | No notifications yet | 通知はまだありません |  |  |
| `notifEmptyText` | notif | (nhóm: notif) | Lời mời họp, đổi giờ, @nhắc đến và công việc được giao sẽ hiện ở đây. | Meeting invites, time changes, @mentions and assigned tasks will show up here. | 会議の招待、時間の変更、@メンション、割り当てられたタスクがここに表示されます。 |  |  |
| `notifHint` | notif | (nhóm: notif) | Vuốt sang phải để đánh dấu đã đọc, hoặc chạm chấm xanh. | Swipe right to mark as read, or tap the blue dot. | 右にスワイプして既読にするか、青い点をタップします。 |  |  |
| `notifFilterAll` | notif | (nhóm: notif) | Tất cả | All | すべて |  |  |
| `notifCaughtUpTitle` | notif | (nhóm: notif) | Bạn đã đọc hết | You’re all caught up | すべて既読です |  |  |
| `notifCaughtUpText` | notif | (nhóm: notif) | Thông báo mới sẽ hiện ở đây. | New notifications will show up here. | 新しい通知はここに表示されます。 |  |  |
| `notifUnderstood` | notif | (nhóm: notif) | Đã hiểu | Got it | 了解 |  |  |
| `notifLoading` | notif | (nhóm: notif) | Đang tải thông báo | Loading notifications | 通知を読み込み中 |  |  |
| `notifToday` | notif | (nhóm: notif) | Hôm nay | Today | 今日 |  |  |
| `notifYesterday` | notif | (nhóm: notif) | Hôm qua | Yesterday | 昨日 |  |  |
| `notifEarlier` | notif | (nhóm: notif) | Trước đó | Earlier | それ以前 |  |  |
| `notifNew` | notif | (nhóm: notif) | Mới | New | 新着 |  |  |
| `notifNoAccess` | notif | (nhóm: notif) | Không có quyền | No access | 権限なし |  |  |
| `shareShare` | share | (nhóm: share) | Chia sẻ | Share | 共有 |  |  |
| `shareSheetTitle` | share | (nhóm: share) | Chia sẻ ghi chú | Share note | ノートを共有 |  |  |
| `shareWhoCanOpen` | share | (nhóm: share) | Ai có thể mở | Who can open | 開ける人 |  |  |
| `shareLink` | share | (nhóm: share) | Liên kết | Link | リンク |  |  |
| `sharePublicOn` | share | (nhóm: share) | Liên kết công khai đang bật | Public link is on | 公開リンクはオンです |  |  |
| `sharePublicOnText` | share | (nhóm: share) | Chỉ xem, không bình luận, không cần tài khoản. Tắt là ngừng dùng ngay. | View only, no comments, no account needed. Turn it off to stop it working right away. | 閲覧のみ、コメント不可、アカウント不要。オフにするとすぐに使えなくなります。 |  |  |
| `sharePublicOption` | share | (nhóm: share) | Bất kỳ ai có liên kết | Anyone with the link | リンクを知っている全員 |  |  |
| `sharePublicOptionText` | share | (nhóm: share) | Chỉ xem, không cần tài khoản | View only, no account needed | 閲覧のみ、アカウント不要 |  |  |
| `shareAdminOnly` | share | (nhóm: share) | Quản trị viên trở lên | Admins and above | 管理者以上 |  |  |
| `shareWarnTitle` | share | (nhóm: share) | Ai có liên kết đều xem được | Anyone with the link can view | リンクを知っている人は誰でも閲覧できます |  |  |
| `shareWarnText` | share | (nhóm: share) | Kể cả người ngoài team và người không có tài khoản. Bạn tắt được bất cứ lúc nào, liên kết ngừng dùng ngay. | Including people outside the team and people without an account. You can turn it off any time and the link stops working right away. | チーム外の人やアカウントを持たない人も含みます。いつでもオフにでき、リンクはすぐに使えなくなります。 |  |  |
| `shareWarnYes` | share | (nhóm: share) | Bật liên kết công khai | Turn on public link | 公開リンクをオンにする |  |  |
| `shareCancel` | share | (nhóm: share) | Hủy | Cancel | キャンセル |  |  |
| `shareNoExtra` | share | (nhóm: share) | Liên kết không cấp thêm quyền | The link grants no extra permissions | リンクで追加の権限は付与されません |  |  |
| `shareCapView` | share | (nhóm: share) | Xem | View | 閲覧 |  |  |
| `shareCapComment` | share | (nhóm: share) | Bình luận | Comment | コメント |  |  |
| `shareCapEdit` | share | (nhóm: share) | Sửa | Edit | 編集 |  |  |
| `shareRoleViewer` | share | (nhóm: share) | Người xem | Viewer | 閲覧者 |  |  |
| `shareRoleCommenter` | share | (nhóm: share) | Bình luận | Commenter | コメント可 |  |  |
| `shareRoleEditor` | share | (nhóm: share) | Chỉnh sửa | Editor | 編集者 |  |  |
| `shareAnatomy` | share | (nhóm: share) | Tên miền của app + mã ngẫu nhiên. Liên kết không chứa tiêu đề hay nội dung ghi chú. | The app's domain plus a random code. The link doesn't contain the note's title or content. | アプリのドメインとランダムなコードで構成されます。リンクにノートのタイトルや内容は含まれません。 |  |  |
| `shareCopy` | share | (nhóm: share) | Sao chép liên kết | Copy link | リンクをコピー |  |  |
| `shareCopied` | share | (nhóm: share) | Đã sao chép | Copied | コピーしました |  |  |
| `shareCopiedToast` | share | (nhóm: share) | Đã sao chép liên kết | Link copied | リンクをコピーしました |  |  |
| `shareSend` | share | (nhóm: share) | Gửi… | Send… | 送信… |  |  |
| `shareNoLinkYet` | share | (nhóm: share) | Chưa có liên kết — cần mạng để tạo | No link yet — you need a connection to create one | リンクはまだありません — 作成にはネットワーク接続が必要です |  |  |
| `shareUnavailableText` | share | (nhóm: share) | Chia sẻ bằng liên kết chưa khả dụng ở bản này. | Sharing by link isn't available in this version. | このバージョンではリンクでの共有は利用できません。 |  |  |
| `shareOfflineNoLink` | share | (nhóm: share) | Ngoại tuyến — cần mạng để tạo liên kết cho ghi chú này. | Offline — you need a connection to create a link for this note. | オフライン — このノートのリンクを作成するにはネットワーク接続が必要です。 |  |  |
| `shareOfflineHasLink` | share | (nhóm: share) | Ngoại tuyến — liên kết đã tạo sẵn vẫn chia sẻ được. | Offline — an already created link can still be shared. | オフライン — 作成済みのリンクは引き続き共有できます。 |  |  |
| `shareNeedNetPublic` | share | (nhóm: share) | Cần mạng để bật liên kết công khai | You need a connection to turn on the public link | 公開リンクをオンにするにはネットワーク接続が必要です |  |  |
| `shareTrashTitle` | share | (nhóm: share) | Ghi chú đang trong thùng rác | This note is in the trash | このノートはゴミ箱にあります |  |  |
| `shareTrashText` | share | (nhóm: share) | Khôi phục ghi chú trước khi chia sẻ. | Restore the note before sharing it. | 共有する前にノートを復元してください。 |  |  |
| `shareNoAccessTitle` | share | (nhóm: share) | Bạn không có quyền xem ghi chú này | You don't have access to this note | このノートを閲覧する権限がありません |  |  |
| `shareNoAccessText` | share | (nhóm: share) | Chỉ người xem được ghi chú mới chia sẻ được liên kết. | Only people who can view the note can share its link. | リンクを共有できるのは、ノートを閲覧できる人だけです。 |  |  |
| `shareClose` | share | (nhóm: share) | Đóng | Close | 閉じる |  |  |
| `shareRetry` | share | (nhóm: share) | Thử lại | Try again | 再試行 |  |  |
| `shareLoading` | share | (nhóm: share) | Đang tải trạng thái chia sẻ | Loading sharing status | 共有状況を読み込み中 |  |  |
| `shareMembersText` | share | (nhóm: share) | Mỗi người mở với đúng vai trò của mình | Everyone opens it with their own role | それぞれ自分のロールで開きます |  |  |
| `linkShareCopy` | link | (nhóm: link) | Sao chép | Copy | コピー |  |  |
| `linkShareCopied` | link | (nhóm: link) | Đã sao chép liên kết | Link copied | リンクをコピーしました |  |  |
| `linkShareSend` | link | (nhóm: link) | Gửi… | Send… | 送信… |  |  |
| `linkShareSendLink` | link | (nhóm: link) | Gửi liên kết… | Send link… | リンクを送信… |  |  |
| `linkShareRetry` | link | (nhóm: link) | Thử lại | Try again | 再試行 |  |  |
| `linkShareBack` | link | (nhóm: link) | Quay lại | Back | 戻る |  |  |
| `linkShareUnavailable` | link | (nhóm: link) | Chia sẻ bằng liên kết chưa khả dụng ở bản này | Sharing by link isn't available in this version | このバージョンではリンクでの共有は利用できません |  |  |
| `linkShareNeedNet` | link | (nhóm: link) | Cần mạng để tạo liên kết | You need a connection to create a link | リンクの作成にはネットワーク接続が必要です |  |  |
| `linkShareFailed` | link | (nhóm: link) | Không tạo được liên kết. Kiểm tra mạng rồi thử lại. | Couldn't create the link. Check your connection and try again. | リンクを作成できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `linkShareLink` | link | (nhóm: link) | Liên kết | Link | リンク |  |  |
| `linkSharePreviewTitle` | link | (nhóm: link) | Xem trước trong chat | Preview in chat | チャットでのプレビュー |  |  |
| `linkSharePreviewShow` | link | (nhóm: link) | Xem thẻ | Show card | カードを表示 |  |  |
| `linkSharePreviewNote` | link | (nhóm: link) | Trong chat chỉ hiện thẻ chung, không lộ giờ hay địa điểm. | In chat only a generic card shows, without time or place. | チャットには汎用カードのみ表示され、時間や場所は表示されません。 |  |  |
| `linkSharePreviewWhatShows` | link | (nhóm: link) | Cái gì hiện, cái gì không | What shows and what doesn't | 表示される内容とされない内容 |  |  |
| `linkSharePreviewExplain` | link | (nhóm: link) | Nhóm chat có thể có người ngoài team. Thẻ chỉ mang thông tin chung — như nhau cho ghi chú, sự kiện và lời mời. | A chat group may include people outside the team. The card carries only generic information — the same for notes, events and invites. | チャットグループにはチーム外の人がいる場合があります。カードには汎用的な情報のみが載ります — ノート、予定、招待で共通です。 |  |  |
| `linkShareShows` | link | (nhóm: link) | Hiện: tên app và tên miền | Shown: app name and domain | 表示: アプリ名とドメイン |  |  |
| `linkShareHides` | link | (nhóm: link) | Không hiện: tiêu đề, giờ, địa điểm, tên không gian, nội dung | Not shown: title, time, place, workspace name, content | 非表示: タイトル、時間、場所、ワークスペース名、内容 |  |  |
| `linkShareZalo` | link | (nhóm: link) | Zalo | Zalo | Zalo |  | en giống vi; ja giống vi |
| `linkShareLine` | link | (nhóm: link) | LINE | LINE | LINE |  | en giống vi; ja giống vi |
| `linkShareEventTitle` | link | (nhóm: link) | Chia sẻ sự kiện | Share event | 予定を共有 |  |  |
| `linkShareEventOpensThis` | link | (nhóm: link) | Liên kết mở đúng lần họp này | The link opens exactly this meeting | リンクはこの会議をそのまま開きます |  |  |
| `linkShareEventSeries` | link | (nhóm: link) | Chuỗi lặp hằng tuần — người nhận thấy đúng ngày được chia sẻ, không phải cả chuỗi. | Weekly recurring series — the recipient sees exactly the shared day, not the whole series. | 毎週の繰り返し — 受け取った人には共有した日だけが表示され、シリーズ全体は表示されません。 |  |  |
| `linkShareRecipientSees` | link | (nhóm: link) | Người nhận sẽ thấy | The recipient will see | 受け取った人に表示される内容 |  |  |
| `linkShareOwnTimezone` | link | (nhóm: link) | Giờ theo múi giờ của từng người | Time in each person's own time zone | 各自のタイムゾーンでの時刻 |  |  |
| `linkShareNeedLogin` | link | (nhóm: link) | Cần đăng nhập và là thành viên. Từ sự kiện, họ vào được ghi chú sự kiện theo quyền của mình. | Sign-in and membership required. From the event they reach the event note according to their own permissions. | サインインとメンバーであることが必要です。予定から、自分の権限に応じて予定のノートに入れます。 |  |  |
| `linkShareInviteTitle` | link | (nhóm: link) | Gửi liên kết mời | Send invite link | 招待リンクを送信 |  |  |
| `linkShareOnlyAdmin` | link | (nhóm: link) | Chỉ Chủ sở hữu và Quản trị viên mới gửi được liên kết mời | Only the Owner and Admins can send invite links | 招待リンクを送れるのはオーナーと管理者だけです |  |  |
| `linkShareOnlyAdminHint` | link | (nhóm: link) | Bạn có thể nhờ họ mời đồng đội, hoặc xem ai đang ở trong không gian. | You can ask them to invite teammates, or see who is in the workspace. | 彼らにチームメイトの招待を依頼するか、ワークスペースにいる人を確認できます。 |  |  |
| `linkShareViewMembers` | link | (nhóm: link) | Xem thành viên | View members | メンバーを見る |  |  |
| `linkShareInviteHeadline` | link | (nhóm: link) | Mời đồng đội vào bằng một liên kết | Invite teammates with a single link | リンク1つでチームメイトを招待 |  |  |
| `linkShareRoleLabel` | link | (nhóm: link) | Vai trò khi vào | Role on joining | 参加時のロール |  |  |
| `linkShareRoleNoAdmin` | link | (nhóm: link) | Quản trị viên chỉ cấp qua lời mời email hoặc đổi vai trò — không qua liên kết, vì liên kết có thể bị chuyển tiếp. | Admin is only granted via an email invite or a role change — not through a link, because links can be forwarded. | 管理者はメール招待またはロール変更でのみ付与されます — リンクは転送される可能性があるため、リンクでは付与されません。 |  |  |
| `linkShareRoleNoAdminCode` | link | (nhóm: link) | Quản trị viên được cấp bằng cách đổi vai trò sau khi người đó đã tham gia, không qua mã mời. | Make someone an admin by changing their role after they join, not with an invite code. | 管理者は、参加後にロールを変更して任命します。招待コードでは任命できません。 |  |  |
| `linkShareMessageNoNameCode` | link | (nhóm: link) | Lời nhắn không nêu tên không gian, để người nhận nhầm cũng không biết. | Keep the workspace name out of the note, so a wrong recipient learns nothing. | 宛先を間違えても分からないよう、メッセージにワークスペース名を入れないでください。 |  |  |
| `linkShareTtlLabel` | link | (nhóm: link) | Hạn dùng | Expires after | 有効期限 |  |  |
| `linkShareTtlDay` | link | (nhóm: link) | 24 giờ | 24 hours | 24時間 |  |  |
| `linkShareTtlWeek` | link | (nhóm: link) | 7 ngày | 7 days | 7日間 |  |  |
| `linkShareTtlMonth` | link | (nhóm: link) | 30 ngày | 30 days | 30日間 |  |  |
| `linkShareMessageLabel` | link | (nhóm: link) | Lời nhắn gửi kèm | Attached message | 添えるメッセージ |  |  |
| `linkShareMessageHint` | link | (nhóm: link) | Ví dụ: Vào nhóm mình nhé | e.g. Join our group | 例: 私たちのグループに参加してね |  |  |
| `linkShareMessageNoName` | link | (nhóm: link) | Lời nhắn không nêu tên không gian — thẻ xem trước trong chat cũng không lộ. | The message doesn't name the workspace — the chat preview card doesn't reveal it either. | メッセージにワークスペース名は含まれません — チャットのプレビューカードにも表示されません。 |  |  |
| `linkShareMessageLeaks` | link | (nhóm: link) | Lời nhắn đang nêu tên không gian. Hãy bỏ tên đi. | The message names the workspace. Please remove the name. | メッセージにワークスペース名が含まれています。名前を削除してください。 |  |  |
| `linkShareForwardedHint` | link | (nhóm: link) | Nếu liên kết bị chuyển tiếp, hạn dùng và thu hồi giúp bạn kiểm soát. | If the link is forwarded, expiry and revoking keep you in control. | リンクが転送されても、有効期限と取り消しで管理できます。 |  |  |
| `linkShareManage` | link | (nhóm: link) | Quản lý và thu hồi liên kết | Manage and revoke links | リンクの管理と取り消し |  |  |
| `linkShareNoLinks` | link | (nhóm: link) | Chưa có liên kết nào | No links yet | リンクはまだありません |  |  |
| `linkShareRevoke` | link | (nhóm: link) | Thu hồi | Revoke | 取り消す |  |  |
| `linkShareRevoked` | link | (nhóm: link) | Đã thu hồi | Revoked | 取り消し済み |  |  |
| `linkShareWhatNonUsersSee` | link | (nhóm: link) | Người chưa cài app sẽ thấy gì? | What do people without the app see? | アプリを入れていない人には何が見える？ |  |  |
| `linkShareCreateLink` | link | (nhóm: link) | Tạo liên kết | Create link | リンクを作成 |  |  |
| `linkShareShownOnce` | link | (nhóm: link) | Liên kết chỉ hiện một lần. Hãy sao chép hoặc gửi ngay. | The link is shown only once. Copy or send it now. | リンクが表示されるのは1回だけです。今すぐコピーまたは送信してください。 |  |  |
| `inviteCodeTitle` | invite | (nhóm: invite) | Gửi mã mời | Send an invite code | 招待コードを送る |  |  |
| `inviteCodeManage` | invite | (nhóm: invite) | Quản lý và thu hồi mã | Manage and revoke codes | コードの管理と取り消し |  |  |
| `linkShareForbidden` | link | (nhóm: link) | Bạn không có quyền thực hiện thao tác này | You don't have permission to do this | この操作を行う権限がありません |  |  |
| `linkShareOpenTitle` | link | (nhóm: link) | Mở liên kết | Open link | リンクを開く |  |  |
| `linkShareOpenEvent` | link | (nhóm: link) | Mở sự kiện | Open event | 予定を開く |  |  |
| `linkShareViewInvite` | link | (nhóm: link) | Xem lời mời | View invite | 招待を見る |  |  |
| `linkShareExpiredTitle` | link | (nhóm: link) | Liên kết đã hết hạn | This link has expired | このリンクは期限切れです |  |  |
| `linkShareExpiredText` | link | (nhóm: link) | Nhờ người gửi cho bạn một liên kết mới. | Ask the sender for a new link. | 送信者に新しいリンクを依頼してください。 |  |  |
| `linkShareRevokedTitle` | link | (nhóm: link) | Liên kết đã bị thu hồi | This link was revoked | このリンクは取り消されました |  |  |
| `linkShareRevokedText` | link | (nhóm: link) | Người gửi đã thu hồi liên kết này. Nhờ họ gửi liên kết mới. | The sender revoked this link. Ask them to send a new one. | 送信者がこのリンクを取り消しました。新しいリンクを送ってもらってください。 |  |  |
| `linkShareExhaustedTitle` | link | (nhóm: link) | Liên kết đã hết lượt dùng | This link has no uses left | このリンクは使用回数の上限に達しました |  |  |
| `linkShareExhaustedText` | link | (nhóm: link) | Liên kết này chỉ dùng được một số lần nhất định. Nhờ người gửi tạo liên kết mới. | This link can only be used a limited number of times. Ask the sender to create a new link. | このリンクは使用できる回数が限られています。送信者に新しいリンクの作成を依頼してください。 |  |  |
| `linkShareNotFoundTitle` | link | (nhóm: link) | Không tìm thấy liên kết | Link not found | リンクが見つかりません |  |  |
| `linkShareNotFoundText` | link | (nhóm: link) | Liên kết có thể đã bị gõ sai. Kiểm tra lại với người gửi. | The link may have been mistyped. Check with the sender. | リンクが誤って入力された可能性があります。送信者に確認してください。 |  |  |
| `linkShareValidTitleEvent` | link | (nhóm: link) | Bạn được chia sẻ một sự kiện | An event was shared with you | 予定が共有されました |  |  |
| `linkShareValidTitleInvite` | link | (nhóm: link) | Bạn được mời vào một không gian | You were invited to a workspace | ワークスペースに招待されました |  |  |
| `linkShareValidText` | link | (nhóm: link) | Đăng nhập bằng tài khoản của bạn để xem. Nội dung chỉ hiện khi bạn là thành viên. | Sign in with your account to view. Content shows only when you are a member. | アカウントでサインインして表示します。内容はメンバーの場合のみ表示されます。 |  |  |
| `linkShareLoading` | link | (nhóm: link) | Đang mở liên kết | Opening link | リンクを開いています |  |  |
| `planLimitTitleMembers` | plan | (nhóm: plan) | Đã đạt giới hạn thành viên | Member limit reached | メンバー数の上限に達しました |  |  |
| `planLimitTitleWorkspaces` | plan | (nhóm: plan) | Đã đạt giới hạn không gian | Workspace limit reached | ワークスペース数の上限に達しました |  |  |
| `planLimitTitleStorage` | plan | (nhóm: plan) | Đã đạt giới hạn dung lượng | Storage limit reached | ストレージの上限に達しました |  |  |
| `planInviteMore` | plan | (nhóm: plan) | Mời thêm | Invite more | さらに招待 |  |  |
| `planLimitPageTitle` | plan | (nhóm: plan) | Chạm giới hạn gói | Plan limit reached | プランの上限に達しました |  |  |
| `inboxLockedNoteTitle` | inbox | (nhóm: inbox) | Ghi chú này đang khóa | This note is locked | このノートはロックされています |  |  |
| `inboxLockedNoteBody` | inbox | (nhóm: inbox) | Nội dung được ẩn khỏi thông báo để bảo vệ ghi chú. Mở khóa ghi chú để xem. | The content is hidden from notifications to protect the note. Unlock the note to view it. | 通知の内容は、ノートを保護するために非表示になっています。ロックを解除すると表示できます。 |  |  |
| `inboxNoAccessTitle` | inbox | (nhóm: inbox) | Bạn không còn quyền xem mục này | You no longer have access to this item | この項目を閲覧する権限がなくなりました |  |  |
| `inboxNoAccessBody` | inbox | (nhóm: inbox) | Nội dung đã được ẩn để bảo vệ không gian làm việc. Liên hệ quản trị viên nếu bạn cần xem lại. | The content has been hidden to protect the workspace. Contact an admin if you need to see it again. | 内容はワークスペースを保護するため非表示になっています。再度確認が必要な場合は管理者に連絡してください。 |  |  |
| `reminderLockedTitle` | reminder | (nhóm: reminder) | Nhắc việc trong ghi chú đã khóa | Reminder in a locked note | ロックされたノート内のリマインダー |  |  |
| `reminderLeadStart` | reminder | (nhóm: reminder) | Khi bắt đầu | At start | 開始時 |  |  |
| `roleNameOwner` | role | (nhóm: role) | Chủ sở hữu | Owner | オーナー |  |  |
| `roleNameAdmin` | role | (nhóm: role) | Quản trị viên | Admin | 管理者 |  |  |
| `roleNameEditor` | role | (nhóm: role) | Người chỉnh sửa | Editor | 編集者 |  |  |
| `roleNameCommenter` | role | (nhóm: role) | Người bình luận | Commenter | コメント可 |  |  |
| `roleNameViewer` | role | (nhóm: role) | Người xem | Viewer | 閲覧者 |  |  |
| `settingsOfflineBanner` | settings | (nhóm: settings) | Ngoại tuyến — cài đặt trên máy vẫn dùng được, mục cần mạng sẽ báo rõ | Offline — on-device settings still work; items that need a connection will say so | オフライン — 端末内の設定は引き続き使えます。接続が必要な項目はその旨が表示されます |  |  |
| `settingsClearSearch` | settings | (nhóm: settings) | Xóa tìm kiếm | Clear search | 検索をクリア |  |  |
| `settingsSignedOutTitle` | settings | (nhóm: settings) | Bạn chưa đăng nhập | You're not signed in | サインインしていません |  |  |
| `settingsSignedOutText` | settings | (nhóm: settings) | Chỉ có Ngôn ngữ, Giao diện, Chính sách và Hỗ trợ. Đăng nhập để dùng đủ cài đặt. | Only Language, Appearance, Policy and Support are available. Sign in to use all settings. | 言語、外観、ポリシー、サポートのみ利用できます。すべての設定を使うにはサインインしてください。 |  |  |
| `settingsSignIn` | settings | (nhóm: settings) | Đăng nhập | Sign in | サインイン |  |  |
| `settingsQuick` | settings | (nhóm: settings) | Cài đặt nhanh | Quick settings | クイック設定 |  |  |
| `settingsQuickLargeText` | settings | (nhóm: settings) | Chữ lớn | Large text | 大きい文字 |  |  |
| `settingsQuickDark` | settings | (nhóm: settings) | Tối | Dark | ダーク |  |  |
| `settingsQuickPlan` | settings | (nhóm: settings) | Gói | Plan | プラン |  |  |
| `settingsQuickExport` | settings | (nhóm: settings) | Xuất dữ liệu | Export data | データをエクスポート |  |  |
| `settingsAllSettings` | settings | (nhóm: settings) | Mọi cài đặt | All settings | すべての設定 |  |  |
| `settingsSyncTitle` | settings | (nhóm: settings) | Đồng bộ | Sync | 同期 |  |  |
| `settingsSyncOffline` | settings | (nhóm: settings) | Ngoại tuyến | Offline | オフライン |  |  |
| `settingsProfileWorkspace` | settings | (nhóm: settings) | Không gian làm việc | Workspace | ワークスペース |  |  |
| `settingsProfilePlan` | settings | (nhóm: settings) | Gói | Plan | プラン |  |  |
| `settingsProfileSwitch` | settings | (nhóm: settings) | Chuyển không gian | Switch workspace | ワークスペースを切り替え |  |  |
| `settingsYourAccount` | settings | (nhóm: settings) | Tài khoản của bạn | Your account | あなたのアカウント |  |  |
| `settingsSignOut` | settings | (nhóm: settings) | Đăng xuất | Sign out | サインアウト |  |  |
| `settingsDeleteAccount` | settings | (nhóm: settings) | Xóa tài khoản | Delete account | アカウントを削除 |  |  |
| `settingsNoResultTitle` | settings | (nhóm: settings) | Không thấy cài đặt phù hợp | No matching settings | 一致する設定がありません |  |  |
| `settingsNoResultText` | settings | (nhóm: settings) | Thử từ khác, ví dụ “ngôn ngữ”, “gói”, “tối”. | Try other words, e.g. “language”, “plan”, “dark”. | 別の言葉をお試しください。例:「言語」「プラン」「ダーク」。 |  |  |
| `settingsOpenHelp` | settings | (nhóm: settings) | Mở Trợ giúp | Open Help | ヘルプを開く |  |  |
| `settingsThemeSystem` | settings | (nhóm: settings) | Theo hệ thống | Match system | システムに合わせる |  |  |
| `settingsThemeLight` | settings | (nhóm: settings) | Sáng | Light | ライト |  |  |
| `settingsThemeDark` | settings | (nhóm: settings) | Tối | Dark | ダーク |  |  |
| `settingsVersion` | settings | (nhóm: settings) | 1.0.0 | 1.0.0 | 1.0.0 |  |  |
| `settingsA11yHead` | settings | (nhóm: settings) | Trợ năng | Accessibility | アクセシビリティ |  |  |
| `settingsA11yMotion` | settings | (nhóm: settings) | Giảm chuyển động | Reduce motion | モーションを減らす |  |  |
| `settingsA11yMotionHint` | settings | (nhóm: settings) | Tắt hoạt ảnh chuyển màn hình và hiệu ứng. Cộng với cài đặt của máy. | Turns off screen transitions and effects. Added to the device setting. | 画面遷移とエフェクトをオフにします。端末の設定に加えて適用されます。 |  |  |
| `settingsA11yContrast` | settings | (nhóm: settings) | Tăng độ tương phản | Increase contrast | コントラストを上げる |  |  |
| `settingsA11yContrastHint` | settings | (nhóm: settings) | Chữ phụ và đường viền rõ hơn. Cộng với cài đặt của máy. | Clearer secondary text and borders. Added to the device setting. | 補助テキストと枠線をはっきりさせます。端末の設定に加えて適用されます。 |  |  |
| `settingsA11yBold` | settings | (nhóm: settings) | Chữ đậm | Bold text | 太字 |  |  |
| `settingsA11yBoldHint` | settings | (nhóm: settings) | Làm đậm chữ cho dễ đọc. Cộng với cài đặt của máy. | Makes text bolder for easier reading. Added to the device setting. | 文字を太くして読みやすくします。端末の設定に加えて適用されます。 |  |  |
| `settingsTextTitle` | settings | (nhóm: settings) | Cỡ chữ và trợ năng | Text size and accessibility | 文字サイズとアクセシビリティ |  |  |
| `settingsTextLead` | settings | (nhóm: settings) | Kéo để xem trước, nhả tay để áp dụng cho cả app. Cài đặt này nằm trên máy, dùng được cả khi ngoại tuyến. | Drag to preview, release to apply across the app. This setting lives on the device and works offline. | ドラッグしてプレビューし、離すとアプリ全体に適用されます。この設定は端末に保存され、オフラインでも使えます。 |  |  |
| `settingsTextLabel` | settings | (nhóm: settings) | Cỡ chữ | Text size | 文字サイズ |  |  |
| `settingsTextUseSystem` | settings | (nhóm: settings) | Theo hệ thống | Match system | システムに合わせる |  |  |
| `settingsTextDefault` | settings | (nhóm: settings) | Chuẩn | Standard | 標準 |  |  |
| `settingsTextMax` | settings | (nhóm: settings) | Tối đa 200% | Max 200% | 最大200% |  |  |
| `settingsTextSliderLabel` | settings | (nhóm: settings) | Cỡ chữ, phần trăm | Text size, percent | 文字サイズ（パーセント） |  |  |
| `settingsTextPreviewTitle` | settings | (nhóm: settings) | Xem trước một ghi chú | Preview a note | ノートのプレビュー |  |  |
| `settingsTextTierSmall` | settings | (nhóm: settings) | Nhỏ hơn chuẩn — chữ gọn hơn, hiện được nhiều nội dung hơn. | Smaller than standard — tighter text, more content fits. | 標準より小さい — 文字が小さく、多くの内容が表示されます。 |  |  |
| `settingsTextTierNormal` | settings | (nhóm: settings) | Gần cỡ chuẩn của app. | Close to the app's standard size. | アプリの標準サイズに近いです。 |  |  |
| `settingsTextTierLarge` | settings | (nhóm: settings) | Lớn — dễ đọc hơn, một số dòng sẽ xuống dòng. | Large — easier to read, some lines will wrap. | 大 — 読みやすく、一部の行は折り返されます。 |  |  |
| `settingsTextTierHuge` | settings | (nhóm: settings) | Rất lớn — nhiều màn sẽ xuống dòng và cuộn dài hơn. | Very large — many screens will wrap and scroll longer. | 特大 — 多くの画面で折り返しが増え、スクロールが長くなります。 |  |  |
| `settingsTextOffline` | settings | (nhóm: settings) | Ngoại tuyến — mọi cài đặt ở đây là cục bộ, vẫn dùng được | Offline — every setting here is local and still works | オフライン — ここにある設定はすべて端末内のもので、引き続き使えます |  |  |
| `settingsTextPreviewNoteTitle` | settings | (nhóm: settings) | Họp kế hoạch quý 4 | Q4 planning meeting | 第4四半期の計画会議 |  |  |
| `settingsTextPreviewBody` | settings | (nhóm: settings) | Mục tiêu: ra bản beta trước 15/12. 田中さん：オフラインでも使えることが最重要。 | Goal: ship the beta before 12/15. 田中さん：オフラインでも使えることが最重要。 | 目標: 12/15までにベータ版をリリース。田中さん：オフラインでも使えることが最重要。 |  |  |
| `settingsTextPreviewTask` | settings | (nhóm: settings) | Chốt phạm vi bản beta cùng Linh | Finalize the beta scope with Linh | Linhとベータ版の範囲を確定する |  |  |
| `settingsTextPreviewTagA` | settings | (nhóm: settings) | kế-hoạch | planning | 計画 |  |  |
| `settingsTextPreviewTagB` | settings | (nhóm: settings) | 設計 | 設計 | 設計 |  | en giống vi; ja giống vi |
| `settingsTextPreviewSave` | settings | (nhóm: settings) | Lưu nháp | Save draft | 下書きを保存 |  |  |
| `settingsTextPreviewShare` | settings | (nhóm: settings) | Chia sẻ | Share | 共有 |  |  |
| `settingsUsageTitle` | settings | (nhóm: settings) | Quyền riêng tư | Privacy | プライバシー |  |  |
| `settingsUsageShare` | settings | (nhóm: settings) | Chia sẻ dữ liệu sử dụng ẩn danh | Share anonymous usage data | 匿名の利用データを共有 |  |  |
| `settingsUsageShareOn` | settings | (nhóm: settings) | Đang bật: chỉ gửi màn hình bạn mở, nút bạn chạm, mẫu máy và mã ẩn danh. | On: only the screens you open, buttons you tap, device model and an anonymous ID are sent. | オン: 開いた画面、タップしたボタン、端末モデル、匿名IDのみ送信されます。 |  |  |
| `settingsUsageShareOff` | settings | (nhóm: settings) | Đang tắt: app không gửi gì cả. | Off: the app sends nothing. | オフ: アプリは何も送信しません。 |  |  |
| `settingsUsageCrash` | settings | (nhóm: settings) | Báo lỗi khi app gặp sự cố | Report crashes | クラッシュを報告 |  |  |
| `settingsUsageCrashSub` | settings | (nhóm: settings) | Không chứa nội dung ghi chú. Cần bật chia sẻ dữ liệu. | Contains no note content. Requires usage data sharing to be on. | ノートの内容は含まれません。利用データの共有をオンにする必要があります。 |  |  |
| `settingsUsageHistory` | settings | (nhóm: settings) | Lịch sử lựa chọn | Choice history | 選択の履歴 |  |  |
| `settingsUsageHistoryEmpty` | settings | (nhóm: settings) | Bạn chưa chọn lần nào. | You haven't made any choice yet. | まだ選択していません。 |  |  |
| `settingsUsageMore` | settings | (nhóm: settings) | Tìm hiểu thêm | Learn more | 詳しく見る |  |  |
| `settingsUsagePolicy` | settings | (nhóm: settings) | Chính sách quyền riêng tư | Privacy policy | プライバシーポリシー |  |  |
| `settingsUsageFoot` | settings | (nhóm: settings) | Lựa chọn này áp dụng cho thiết bị, không cần đăng nhập. Ngoại tuyến vẫn đổi được và có hiệu lực ngay. | This choice applies to the device and needs no sign-in. You can change it offline and it takes effect right away. | この選択は端末に適用され、サインインは不要です。オフラインでも変更でき、すぐに反映されます。 |  |  |
| `settingsAboutVersion` | settings | (nhóm: settings) | Phiên bản | Version | バージョン |  |  |
| `settingsWhatsNewTitle` | settings | (nhóm: settings) | Có gì mới | What's new | 新機能 |  |  |
| `settingsWhatsNewCurrent` | settings | (nhóm: settings) | Bạn đang dùng | You're using | 使用中 |  |  |
| `settingsNotifTitle` | settings | (nhóm: settings) | Thông báo | Notifications | 通知 |  |  |
| `settingsNotifEvents` | settings | (nhóm: settings) | Sự kiện | Events | 予定 |  |  |
| `settingsNotifCollab` | settings | (nhóm: settings) | Cộng tác | Collaboration | コラボレーション |  |  |
| `settingsNotifQuiet` | settings | (nhóm: settings) | Giờ yên lặng | Quiet hours | おやすみ時間 |  |  |
| `settingsNotifInvited` | settings | (nhóm: settings) | Được mời vào sự kiện | Invited to an event | 予定への招待 |  |  |
| `settingsNotifInvitedSub` | settings | (nhóm: settings) | Tên sự kiện, giờ theo múi giờ của bạn, người mời | Event name, time in your time zone, who invited you | 予定名、あなたのタイムゾーンでの時刻、招待した人 |  |  |
| `settingsNotifChanged` | settings | (nhóm: settings) | Sự kiện đổi giờ hoặc bị hủy | Event rescheduled or canceled | 予定の時間変更またはキャンセル |  |  |
| `settingsNotifChangedSub` | settings | (nhóm: settings) | Giờ cũ → giờ mới, hoặc báo hủy | Old time → new time, or a cancellation notice | 旧時刻 → 新時刻、またはキャンセルのお知らせ |  |  |
| `settingsNotifReminder` | settings | (nhóm: settings) | Lời nhắc trước sự kiện | Reminders before events | 予定前のリマインダー |  |  |
| `settingsNotifReminderSub` | settings | (nhóm: settings) | Nhắc theo mốc bạn chọn, cả khi ngoại tuyến | Reminds you at the times you choose, even offline | 選んだタイミングでお知らせします。オフラインでも動作します |  |  |
| `settingsNotifMention` | settings | (nhóm: settings) | Được @nhắc đến | @mentioned | @メンションされたとき |  |  |
| `settingsNotifMentionSub` | settings | (nhóm: settings) | Mở thẳng đúng bình luận | Opens straight to the comment | コメントに直接移動します |  |  |
| `settingsNotifTask` | settings | (nhóm: settings) | Được giao công việc | Assigned a task | タスクの割り当て |  |  |
| `settingsNotifTaskSub` | settings | (nhóm: settings) | Người giao, nội dung và hạn | Who assigned it, the content and the due date | 割り当てた人、内容、期限 |  |  |
| `settingsNotifReply` | settings | (nhóm: settings) | Trả lời bình luận của bạn | Replies to your comments | あなたのコメントへの返信 |  |  |
| `settingsNotifReplySub` | settings | (nhóm: settings) | Gộp lại để không bị làm phiền | Grouped so you aren't disturbed | まとめて通知し、邪魔にならないようにします |  |  |
| `settingsNotifQuietTitle` | settings | (nhóm: settings) | Không âm thanh, không rung | No sound, no vibration | 音もバイブレーションもなし |  |  |
| `settingsNotifQuietSub` | settings | (nhóm: settings) | Thông báo vẫn vào danh sách | Notifications still go to the list | 通知は引き続きリストに入ります |  |  |
| `settingsNotifQuietFrom` | settings | (nhóm: settings) | Từ | From | 開始 |  |  |
| `settingsNotifQuietTo` | settings | (nhóm: settings) | Đến | To | 終了 |  |  |
| `settingsNotifFoot` | settings | (nhóm: settings) | Lựa chọn lưu trên máy này. Khi nối tài khoản, cài đặt sẽ áp dụng cho mọi thiết bị của bạn. | This choice is saved on this device. Once an account is connected, settings will apply to all your devices. | この選択はこの端末に保存されます。アカウントを接続すると、設定はすべての端末に適用されます。 |  |  |
| `settingsNotifPermOn` | settings | (nhóm: settings) | Đang bật trên máy này | On for this device | この端末ではオン |  |  |
| `settingsNotifPermOnSub` | settings | (nhóm: settings) | Bạn quản lý từng loại bên dưới. | You manage each type below. | 下で種類ごとに管理できます。 |  |  |
| `settingsNotifPermOff` | settings | (nhóm: settings) | Thông báo đang tắt trên máy này | Notifications are off on this device | この端末では通知がオフです |  |  |
| `settingsNotifPermOffSub` | settings | (nhóm: settings) | App chưa đẩy được thông báo lên màn hình. Bạn vẫn thấy chúng trong danh sách. | The app can't push notifications to the screen. You still see them in the list. | アプリは通知を画面に表示できません。リストでは引き続き確認できます。 |  |  |
| `settingsNotifPermUnknown` | settings | (nhóm: settings) | Chưa cấp quyền thông báo | Notification permission not granted | 通知の許可がありません |  |  |
| `settingsNotifPermHow` | settings | (nhóm: settings) | Xem cách bật lại | See how to turn back on | オンに戻す方法を見る |  |  |
| `settingsNotifPermEnable` | settings | (nhóm: settings) | Bật thông báo | Turn on notifications | 通知をオンにする |  |  |
| `settingsNotifPermGuide` | settings | (nhóm: settings) | Hướng dẫn 3 bước | 3-step guide | 3ステップのガイド |  |  |
| `settingsNotifPermUnavailable` | settings | (nhóm: settings) | Thông báo hệ điều hành chưa khả dụng ở bản này. Lời nhắc vẫn được ghi trong app. | System notifications aren't available in this version. Reminders are still recorded in the app. | このバージョンではシステム通知は利用できません。リマインダーはアプリ内に記録されます。 |  |  |
| `settingsSyncLead` | settings | (nhóm: settings) | Quyết định khi nào app gửi và nhận thay đổi. Dù chọn gì, thay đổi của bạn luôn được giữ trên máy cho tới khi gửi được: không bao giờ mất. | Decide when the app sends and receives changes. Whatever you choose, your changes stay on the device until they can be sent: never lost. | アプリが変更を送受信するタイミングを決めます。どれを選んでも、変更は送信できるまで端末に保持され、失われることはありません。 |  |  |
| `settingsSyncWhen` | settings | (nhóm: settings) | Khi nào đồng bộ | When to sync | 同期するタイミング |  |  |
| `settingsSyncWifiOnly` | settings | (nhóm: settings) | Chỉ đồng bộ qua Wi-Fi | Sync over Wi-Fi only | Wi-Fiでのみ同期 |  |  |
| `settingsSyncWifiOnlySub` | settings | (nhóm: settings) | Trên mạng di động, giữ lại mọi thay đổi và chờ Wi-Fi. | On mobile data, keep all changes and wait for Wi-Fi. | モバイルデータ通信では、すべての変更を保持してWi-Fiを待ちます。 |  |  |
| `settingsSyncLowData` | settings | (nhóm: settings) | Tiết kiệm dữ liệu di động | Save mobile data | モバイルデータを節約 |  |  |
| `settingsSyncLowDataSub` | settings | (nhóm: settings) | Gửi chữ ngay; ảnh và tệp lớn chờ Wi-Fi. | Send text right away; photos and large files wait for Wi-Fi. | テキストはすぐに送信し、写真や大きなファイルはWi-Fiを待ちます。 |  |  |
| `settingsSyncPause` | settings | (nhóm: settings) | Tạm dừng 1 giờ | Pause for 1 hour | 1時間一時停止 |  |  |
| `settingsSyncPauseHint` | settings | (nhóm: settings) | Cần yên tĩnh một lúc, ví dụ đang họp qua điện thoại? Thay đổi vẫn được giữ. | Need quiet for a while, e.g. on a phone call? Changes are still kept. | しばらく静かにしたいとき（通話中など）に。変更は保持されます。 |  |  |
| `settingsSyncPausedTitle` | settings | (nhóm: settings) | Đang tạm dừng đồng bộ | Sync is paused | 同期は一時停止中です |  |  |
| `settingsSyncPausedSub` | settings | (nhóm: settings) | Thay đổi vẫn được giữ trên máy và sẽ gửi khi tiếp tục. | Changes stay on the device and are sent when you resume. | 変更は端末に保持され、再開時に送信されます。 |  |  |
| `settingsSyncResume` | settings | (nhóm: settings) | Tiếp tục ngay | Resume now | 今すぐ再開 |  |  |
| `settingsSyncRules` | settings | (nhóm: settings) | Quy tắc đang áp dụng | Rules in effect | 適用中のルール |  |  |
| `settingsSyncNetWifi` | settings | (nhóm: settings) | Wi-Fi | Wi-Fi | Wi-Fi |  | en giống vi; ja giống vi |
| `settingsSyncNetCellular` | settings | (nhóm: settings) | Mạng di động | Mobile data | モバイルデータ |  |  |
| `settingsSyncNetNone` | settings | (nhóm: settings) | Không có mạng | No connection | 接続なし |  |  |
| `settingsSyncRuleWifi` | settings | (nhóm: settings) | Gửi và nhận mọi thứ ngay. | Send and receive everything right away. | すべてをすぐに送受信します。 |  |  |
| `settingsSyncRuleCellularNormal` | settings | (nhóm: settings) | Gửi và nhận bình thường (tốn dữ liệu di động). | Send and receive normally (uses mobile data). | 通常どおり送受信します（モバイルデータを使用）。 |  |  |
| `settingsSyncRuleCellularLow` | settings | (nhóm: settings) | Tiết kiệm dữ liệu: gửi chữ ngay; ảnh và tệp lớn chờ Wi-Fi. | Data saver: send text right away; photos and large files wait for Wi-Fi. | データ節約: テキストはすぐに送信し、写真や大きなファイルはWi-Fiを待ちます。 |  |  |
| `settingsSyncRuleCellularWifiOnly` | settings | (nhóm: settings) | Chỉ Wi-Fi đang bật: giữ lại mọi thay đổi, chờ Wi-Fi. | Wi-Fi only is on: keep all changes and wait for Wi-Fi. | Wi-Fiのみがオン: すべての変更を保持してWi-Fiを待ちます。 |  |  |
| `settingsSyncRuleNone` | settings | (nhóm: settings) | Giữ lại trên máy, tự gửi khi có mạng. | Keep on the device and send automatically when online. | 端末に保持し、接続されたら自動的に送信します。 |  |  |
| `settingsSyncRelated` | settings | (nhóm: settings) | Liên quan | Related | 関連 |  |  |
| `settingsSyncCenter` | settings | (nhóm: settings) | Trung tâm đồng bộ | Sync center | 同期センター |  |  |
| `settingsCalTitle` | settings | (nhóm: settings) | Cài đặt lịch | Calendar settings | カレンダー設定 |  |  |
| `settingsCalNewEvents` | settings | (nhóm: settings) | Sự kiện mới | New events | 新しい予定 |  |  |
| `settingsCalDuration` | settings | (nhóm: settings) | Thời lượng mặc định | Default duration | 既定の長さ |  |  |
| `settingsCalDurationHint` | settings | (nhóm: settings) | Dùng khi tạo nhanh một sự kiện mà bạn chưa chọn giờ kết thúc. | Used when you quickly create an event without choosing an end time. | 終了時刻を選ばずに予定をすばやく作成するときに使われます。 |  |  |
| `settingsCalWork` | settings | (nhóm: settings) | Giờ làm việc | Working hours | 勤務時間 |  |  |
| `settingsCalWorkHint` | settings | (nhóm: settings) | Lịch Ngày và Tuần tô nền khung giờ này. | Day and week views shade these hours. | 日表示と週表示でこの時間帯に色を付けます。 |  |  |
| `settingsCalWorkFrom` | settings | (nhóm: settings) | Từ | From | 開始 |  |  |
| `settingsCalWorkTo` | settings | (nhóm: settings) | Đến | To | 終了 |  |  |
| `settingsCalWorkStartEarlier` | settings | (nhóm: settings) | Bắt đầu sớm hơn 30 phút | Start 30 minutes earlier | 開始を30分早める |  |  |
| `settingsCalWorkStartLater` | settings | (nhóm: settings) | Bắt đầu muộn hơn 30 phút | Start 30 minutes later | 開始を30分遅らせる |  |  |
| `settingsCalWorkEndEarlier` | settings | (nhóm: settings) | Kết thúc sớm hơn 30 phút | End 30 minutes earlier | 終了を30分早める |  |  |
| `settingsCalWorkEndLater` | settings | (nhóm: settings) | Kết thúc muộn hơn 30 phút | End 30 minutes later | 終了を30分遅らせる |  |  |
| `settingsCalDisplay` | settings | (nhóm: settings) | Hiển thị | Display | 表示 |  |  |
| `settingsCalWeekNum` | settings | (nhóm: settings) | Hiện số tuần | Show week numbers | 週番号を表示 |  |  |
| `settingsCalWeekNumHint` | settings | (nhóm: settings) | Thêm cột số tuần (theo ISO) bên trái lịch tháng. | Adds an ISO week-number column to the left of the month calendar. | 月カレンダーの左にISO週番号の列を追加します。 |  |  |
| `settingsStorageTitle` | settings | (nhóm: settings) | Dung lượng trên máy | Storage on device | 端末のストレージ |  |  |
| `settingsStorageTotal` | settings | (nhóm: settings) | Cơ sở dữ liệu trên máy này | Database on this device | この端末のデータベース |  |  |
| `settingsStorageKinds` | settings | (nhóm: settings) | Loại dữ liệu | Data types | データの種類 |  |  |
| `settingsStorageNotes` | settings | (nhóm: settings) | Ghi chú | Notes | ノート |  |  |
| `settingsStorageTrashed` | settings | (nhóm: settings) | Ghi chú trong thùng rác | Notes in trash | ゴミ箱のノート |  |  |
| `settingsStorageEvents` | settings | (nhóm: settings) | Sự kiện | Events | 予定 |  |  |
| `settingsStorageTasks` | settings | (nhóm: settings) | Việc | Tasks | タスク |  |  |
| `settingsStoragePending` | settings | (nhóm: settings) | Thay đổi chưa đồng bộ | Unsynced changes | 未同期の変更 |  |  |
| `settingsStorageNoCache` | settings | (nhóm: settings) | Ảnh, tệp đính kèm và bộ nhớ đệm chưa có ở bản này nên chưa có gì để xóa. | Photos, attachments and cache aren't in this version yet, so there's nothing to clear. | このバージョンには写真、添付ファイル、キャッシュがまだないため、削除するものはありません。 |  |  |
| `settingsStorageError` | settings | (nhóm: settings) | Chưa đọc được dung lượng. Thử lại sau. | Couldn't read storage usage. Try again later. | ストレージ使用量を読み取れませんでした。後でもう一度お試しください。 |  |  |
| `settingsStorageRetry` | settings | (nhóm: settings) | Thử lại | Try again | 再試行 |  |  |
| `settingsAccountTitle` | settings | (nhóm: settings) | Tài khoản và đăng nhập | Account and sign-in | アカウントとサインイン |  |  |
| `settingsAccountSignedOut` | settings | (nhóm: settings) | Bạn chưa đăng nhập. | You're not signed in. | サインインしていません。 |  |  |
| `settingsAccountViaGoogle` | settings | (nhóm: settings) | Đăng nhập bằng Google | Signed in with Google | Googleでサインイン中 |  |  |
| `settingsAccountViaApple` | settings | (nhóm: settings) | Đăng nhập bằng Apple | Signed in with Apple | Appleでサインイン中 |  |  |
| `settingsAccountLocal` | settings | (nhóm: settings) | Tài khoản trên máy này | Account on this device | この端末のアカウント |  |  |
| `settingsAccountNoPassword` | settings | (nhóm: settings) | Tài khoản đăng nhập qua Google hoặc Apple nên không có mật khẩu riêng để đổi. | You signed in with Google or Apple, so there's no separate password to change. | GoogleまたはAppleでサインインしているため、変更できる別のパスワードはありません。 |  |  |
| `settingsRegionTitle` | settings | (nhóm: settings) | Ngôn ngữ và khu vực | Language and region | 言語と地域 |  |  |
| `settingsRegionLanguage` | settings | (nhóm: settings) | Ngôn ngữ giao diện | Interface language | 表示言語 |  |  |
| `settingsRegionFirstDay` | settings | (nhóm: settings) | Tuần bắt đầu từ | Week starts on | 週の開始日 |  |  |
| `settingsRegionAuto` | settings | (nhóm: settings) | Theo ngôn ngữ | Match language | 言語に合わせる |  |  |
| `settingsRegionMonday` | settings | (nhóm: settings) | Thứ Hai | Monday | 月曜日 |  |  |
| `settingsRegionSunday` | settings | (nhóm: settings) | Chủ Nhật | Sunday | 日曜日 |  |  |
| `settingsRegionSaturday` | settings | (nhóm: settings) | Thứ Bảy | Saturday | 土曜日 |  |  |
| `settingsRegionTimeFormat` | settings | (nhóm: settings) | Định dạng giờ | Time format | 時刻の形式 |  |  |
| `settingsRegionTime24` | settings | (nhóm: settings) | 24 giờ | 24-hour | 24時間 |  |  |
| `settingsRegionTime12` | settings | (nhóm: settings) | 12 giờ | 12-hour | 12時間 |  |  |
| `settingsRegionExample` | settings | (nhóm: settings) | Ví dụ: | Example: | 例: |  |  |
| `settingsRegionNote` | settings | (nhóm: settings) | Áp dụng cho mọi màn lịch (tháng, tuần, ngày). Sự kiện vẫn lưu theo múi giờ gốc; đổi cài đặt này không đổi giờ của sự kiện nào. | Applies to every calendar screen (month, week, day). Events are still stored in their original time zone; changing this doesn't change any event's time. | すべてのカレンダー画面（月・週・日）に適用されます。予定は元のタイムゾーンで保存され、この設定を変えても予定の時刻は変わりません。 |  |  |
| `settingsLockTitle` | settings | (nhóm: settings) | Khóa ứng dụng | App lock | アプリロック |  |  |
| `settingsLockSwitch` | settings | (nhóm: settings) | Khóa ứng dụng | App lock | アプリロック |  |  |
| `settingsLockSwitchSub` | settings | (nhóm: settings) | Hỏi Face ID, vân tay hoặc mật mã máy khi mở app. | Ask for Face ID, fingerprint or device passcode when opening the app. | アプリを開くときにFace ID、指紋、または端末のパスコードを求めます。 |  |  |
| `settingsLockWhen` | settings | (nhóm: settings) | Khóa lại sau | Lock again after | 再ロックまでの時間 |  |  |
| `settingsLockAuthFailed` | settings | (nhóm: settings) | Xác thực chưa thành công. Khóa ứng dụng chưa được đổi. | Authentication failed. App lock wasn't changed. | 認証に失敗しました。アプリロックは変更されていません。 |  |  |
| `settingsLockUnavailable` | settings | (nhóm: settings) | Khóa ứng dụng chưa khả dụng trên bản này. | App lock isn't available in this version. | このバージョンではアプリロックは利用できません。 |  |  |
| `settingsLockLimitsTitle` | settings | (nhóm: settings) | Hãy biết giới hạn | Know the limits | 制限を知っておきましょう |  |  |
| `settingsAppearanceTitle` | settings | (nhóm: settings) | Giao diện | Appearance | 外観 |  |  |
| `settingsAppearanceLead` | settings | (nhóm: settings) | Chạm một thẻ để đổi ngay. Lựa chọn được giữ khi mở lại app. | Tap a card to change right away. Your choice is kept when you reopen the app. | カードをタップするとすぐに変更されます。選択はアプリを再起動しても保持されます。 |  |  |
| `settingsAppearanceOffline` | settings | (nhóm: settings) | Ngoại tuyến — đổi giao diện vẫn áp dụng ngay | Offline — changing the appearance still applies right away | オフライン — 外観の変更はすぐに反映されます |  |  |
| `settingsStatusTitle` | settings | (nhóm: settings) | Thông tin không chỉ dựa vào màu | Information isn't conveyed by color alone | 情報は色だけで伝えません |  |  |
| `settingsStatusSynced` | settings | (nhóm: settings) | Đã đồng bộ | Synced | 同期済み |  |  |
| `settingsStatusOffline` | settings | (nhóm: settings) | Ngoại tuyến | Offline | オフライン |  |  |
| `settingsStatusError` | settings | (nhóm: settings) | Lỗi đồng bộ | Sync error | 同期エラー |  |  |
| `settingsStatusSyncing` | settings | (nhóm: settings) | Đang đồng bộ | Syncing | 同期中 |  |  |
| `settingsStatusNote` | settings | (nhóm: settings) | Cả giao diện sáng và tối đều đạt độ tương phản chữ ≥ 4,5:1; trạng thái luôn có biểu tượng và chữ đi kèm. | Both light and dark appearances meet a text contrast of ≥ 4.5:1; statuses always come with an icon and text. | ライトとダークの両方でテキストのコントラスト比 4.5:1 以上を満たします。状態には常にアイコンと文字が付きます。 |  |  |
| `settingsSystemLanguage` | settings | (nhóm: settings) | Theo ngôn ngữ của máy | Match device language | 端末の言語に合わせる |  |  |
| `settingsReachTitle` | settings | (nhóm: settings) | Vùng với tới của ngón cái | Thumb reach zone | 親指の届く範囲 |  |  |
| `settingsReachHandHead` | settings | (nhóm: settings) | 1 · Bạn cầm máy bằng tay nào? | 1 · Which hand do you hold the phone with? | 1 · どちらの手で持ちますか？ |  |  |
| `settingsReachHandLead` | settings | (nhóm: settings) | Cầm máy như lúc bạn dùng bình thường, chỉ dùng ngón cái. Đổi tay sẽ đo lại từ đầu. | Hold the phone as you normally do, using only your thumb. Switching hands measures again from the start. | いつもどおりに持ち、親指だけを使ってください。手を変えると最初から測り直します。 |  |  |
| `settingsReachRight` | settings | (nhóm: settings) | Tay phải | Right hand | 右手 |  |  |
| `settingsReachLeft` | settings | (nhóm: settings) | Tay trái | Left hand | 左手 |  |  |
| `settingsReachTapHead` | settings | (nhóm: settings) | 2 · Chạm các điểm xa nhất | 2 · Tap the farthest points | 2 · いちばん遠い点をタップ |  |  |
| `settingsReachCanvasLabel` | settings | (nhóm: settings) | Khung điện thoại vẽ đúng tỉ lệ để chạm các điểm xa nhất | Phone frame drawn to scale for tapping the farthest points | いちばん遠い点をタップするための、実寸比のスマートフォン枠 |  |  |
| `settingsReachUndo` | settings | (nhóm: settings) | Bỏ chạm cuối | Undo last tap | 最後のタップを取り消す |  |  |
| `settingsReachRedo` | settings | (nhóm: settings) | Làm lại | Redo | やり直す |  |  |
| `settingsReachSave` | settings | (nhóm: settings) | Xong, lưu kết quả | Done, save result | 完了して結果を保存 |  |  |
| `settingsReachSample` | settings | (nhóm: settings) | Không muốn đo? Dùng cỡ tay trung bình | Don't want to measure? Use an average hand size | 測りたくない場合は平均的な手のサイズを使う |  |  |
| `settingsReachPrivacy` | settings | (nhóm: settings) | Kết quả đo chỉ lưu trên máy này, không gửi đi và không đồng bộ sang máy khác. | The result is saved only on this device. It isn't sent anywhere or synced to other devices. | 結果はこの端末にのみ保存され、送信も他の端末への同期もされません。 |  |  |
| `settingsReachHintTitle` | settings | (nhóm: settings) | Chạm ít nhất 3 điểm để xem kết quả | Tap at least 3 points to see the result | 結果を見るには3か所以上タップしてください |  |  |
| `settingsReachHintText` | settings | (nhóm: settings) | Chạm ở các hướng khác nhau: sát mép, giữa, và xa lên trên. | Tap in different directions: near the edge, in the middle, and far up. | 端の近く、中央、上の方など、いろいろな方向をタップしてください。 |  |  |
| `settingsReachResultHead` | settings | (nhóm: settings) | 3 · Kết quả | 3 · Result | 3 · 結果 |  |  |
| `settingsReachSavedHint` | settings | (nhóm: settings) | Đang dùng kết quả đã lưu. Chạm lại để đo mới. | Using the saved result. Tap again to measure anew. | 保存した結果を使用中です。もう一度タップすると測り直します。 |  |  |
| `settingsReachZoneHead` | settings | (nhóm: settings) | Điều khiển chính của app | The app's main controls | アプリの主な操作部 |  |  |
| `settingsReachToolbar` | settings | (nhóm: settings) | Thanh công cụ | Toolbar | ツールバー |  |  |
| `settingsReachFab` | settings | (nhóm: settings) | Nút + | + button | ＋ボタン |  |  |
| `settingsReachNav` | settings | (nhóm: settings) | Thanh điều hướng | Navigation bar | ナビゲーションバー |  |  |
| `settingsReachStudio` | settings | (nhóm: settings) | Tinh chỉnh trong Studio | Fine-tune in Studio | スタジオで微調整 |  |  |
| `settingsReachReset` | settings | (nhóm: settings) | Dùng mặc định (xóa kết quả đo) | Use defaults (clear measurement) | 既定を使う（測定結果を削除） |  |  |
| `editSimImeTitle` | edit | (nhóm: edit) | Thử gõ tiếng Việt và tiếng Nhật | Try typing Vietnamese and Japanese | ベトナム語と日本語の入力を試す |  |  |
| `editSimImeOffline` | edit | (nhóm: edit) | Ngoại tuyến — gõ vẫn đúng như khi có mạng | Offline — typing works just as it does online | オフライン — 入力はオンラインのときと同じように動作します |  |  |
| `editSimImeLead` | edit | (nhóm: edit) | Bật Telex/VNI hoặc 日本語 trên bàn phím máy, chạm vào ô và gõ như bình thường. Chữ đang soạn có gạch chân; nhật ký bên dưới ghi lại từng thay đổi của bộ gõ. | Turn on Telex/VNI or 日本語 on your keyboard, tap the field and type as usual. Text being composed is underlined; the log below records each change from the input method. | キーボードでTelex/VNIまたは日本語を有効にし、欄をタップしていつもどおり入力してください。変換中の文字には下線が付き、下のログに入力方式による変更が記録されます。 |  |  |
| `editSimImeFieldLabel` | edit | (nhóm: edit) | Ô thử gõ | Typing test field | 入力テスト欄 |  |  |
| `editSimImeHint` | edit | (nhóm: edit) | Gõ thử ở đây | Type here to test | ここに入力して試す |  |  |
| `editSimImeViewerOnly` | edit | (nhóm: edit) | Bạn chỉ có quyền xem nên ô này không mở bàn phím, giống như trong ghi chú. | You can only view, so this field doesn't open the keyboard, just like in a note. | 閲覧のみの権限のため、この欄ではキーボードが開きません（ノートと同じです）。 |  |  |
| `editSimImeInsert` | edit | (nhóm: edit) | Linh gõ chen vào trước | Linh types in before | Linhが前に割り込んで入力 |  |  |
| `editSimImeInsertText` | edit | (nhóm: edit) | Linh:  | Linh:  | Linh:  |  | en giống vi; ja giống vi |
| `editSimImeClear` | edit | (nhóm: edit) | Xóa nhật ký | Clear log | ログを消去 |  |  |
| `editSimImeLogHead` | edit | (nhóm: edit) | Nhật ký bộ gõ | Input method log | 入力方式のログ |  |  |
| `editSimImeLogEmpty` | edit | (nhóm: edit) | Chưa có sự kiện nào. Gõ thử để xem. | No events yet. Type to see. | まだイベントはありません。入力して確認してください。 |  |  |
| `editSimImeDone` | edit | (nhóm: edit) | Soạn xong, chữ đã chốt | Composition finished, text committed | 変換が完了し、文字が確定しました |  |  |
| `editSimImeDeferred` | edit | (nhóm: edit) | Hoãn sửa của Linh vì đụng vào vùng đang soạn | Linh's edit deferred because it touches the composing region | Linhの編集は変換中の範囲に触れるため保留されました |  |  |
| `editSimImeApplied` | edit | (nhóm: edit) | Linh chèn chữ phía trước, vùng đang soạn giữ nguyên | Linh inserted text before; the composing region is unchanged | Linhが前に文字を挿入しました。変換中の範囲は変わりません |  |  |
| `editSimImeNote` | edit | (nhóm: edit) | Khi đồng đội sửa ngay trước hoặc sau đoạn bạn đang soạn, đoạn gạch chân vẫn nguyên vị trí và không bị cắt hay chèn lẫn. Khi đang soạn, app không tự định dạng, không lưu tự động và không tách bước hoàn tác. | When a teammate edits right before or after the part you're composing, the underlined part stays in place and isn't cut or mixed with the insertion. While composing, the app doesn't auto-format, auto-save or split the undo step. | チームメイトが変換中の部分の直前または直後を編集しても、下線部分は位置が変わらず、切れたり挿入と混ざったりしません。変換中は、アプリは自動整形、自動保存、元に戻す操作の分割を行いません。 |  |  |
| `editSimMergeTitle` | edit | (nhóm: edit) | Thử sửa ngoại tuyến rồi gộp | Try offline edits and merging | オフライン編集とマージを試す |  |  |
| `editSimMergeOffline` | edit | (nhóm: edit) | Ngoại tuyến — thay đổi lưu trên máy, gộp khi có mạng | Offline — changes are saved on the device and merged when you're online | オフライン — 変更は端末に保存され、オンラインになるとマージされます |  |  |
| `editSimMergeLead` | edit | (nhóm: edit) | Chọn một tình huống: bạn và Linh cùng sửa ghi chú khi mất mạng, rồi có mạng lại và app gộp theo từng khối, không mất chữ của bên nào. | Pick a scenario: you and Linh both edit a note while offline, then reconnect and the app merges block by block, losing nobody's text. | シナリオを選んでください: あなたとLinhがオフライン中に同じノートを編集し、再接続するとアプリがブロックごとにマージします。どちらの文字も失われません。 |  |  |
| `editSimMergeBaseHead` | edit | (nhóm: edit) | Bản gốc lúc mất mạng | Original when you went offline | オフラインになったときの元の内容 |  |  |
| `editSimMergeScenarioDiff` | edit | (nhóm: edit) | Sửa hai khối khác nhau | Edit two different blocks | 異なる2つのブロックを編集 |  |  |
| `editSimMergeScenarioSame` | edit | (nhóm: edit) | Sửa cùng một khối | Edit the same block | 同じブロックを編集 |  |  |
| `editSimMergeMineHead` | edit | (nhóm: edit) | Máy của bạn | Your device | あなたの端末 |  |  |
| `editSimMergeTheirsHead` | edit | (nhóm: edit) | Máy của Linh | Linh's device | Linhの端末 |  |  |
| `editSimMergeQueue` | edit | (nhóm: edit) | Hàng đợi: 1 thay đổi chờ gộp | Queue: 1 change waiting to merge | キュー: マージ待ちの変更が1件 |  |  |
| `editSimMergeOnline` | edit | (nhóm: edit) | Có mạng — gộp | Online — merge | オンライン — マージ |  |  |
| `editSimMergeConflictHead` | edit | (nhóm: edit) | Cả hai sửa cùng một chỗ | Both edited the same spot | 両方が同じ箇所を編集しました |  |  |
| `editSimMergeConflictText` | edit | (nhóm: edit) | Chọn giữ bản nào cho khối này; chọn "Giữ cả hai" thì không mất chữ nào. | Choose which version to keep for this block; choose "Keep both" and nothing is lost. | このブロックで残す版を選んでください。「両方残す」を選ぶと何も失われません。 |  |  |
| `editSimMergeKeepMine` | edit | (nhóm: edit) | Giữ của tôi | Keep mine | 自分の版を残す |  |  |
| `editSimMergeKeepTheirs` | edit | (nhóm: edit) | Giữ của Linh | Keep Linh's | Linhの版を残す |  |  |
| `editSimMergeKeepBoth` | edit | (nhóm: edit) | Giữ cả hai | Keep both | 両方残す |  |  |
| `editSimMergeApply` | edit | (nhóm: edit) | Hoàn tất gộp | Finish merge | マージを完了 |  |  |
| `editSimMergedHead` | edit | (nhóm: edit) | Bản đã gộp — không mất chữ nào | Merged version — nothing lost | マージ済みの版 — 失われた文字はありません |  |  |
| `editSimMergeAgain` | edit | (nhóm: edit) | Thử lại từ đầu | Start over | 最初からやり直す |  |  |
| `editSimMergeIdle` | edit | (nhóm: edit) | Chọn một tình huống ở trên để bắt đầu. | Pick a scenario above to start. | 上のシナリオを選んで開始してください。 |  |  |
| `editSimBlockMine` | edit | (nhóm: edit) | Của bạn | Yours | あなたの |  |  |
| `editSimBlockTheirs` | edit | (nhóm: edit) | Của Linh | Linh's | Linhの |  |  |
| `settingsUsageOn` | settings | (nhóm: settings) | bật | on | オン |  |  |
| `settingsUsageOff` | settings | (nhóm: settings) | tắt | off | オフ |  |  |
| `settingsLockLimit1` | settings | (nhóm: settings) | Chỉ che app trên máy này, không mã hóa dữ liệu. | Only hides the app on this device; it does not encrypt data. | この端末でアプリを隠すだけで、データは暗号化されません。 |  |  |
| `settingsLockLimit2` | settings | (nhóm: settings) | Không thay cho khóa màn hình của điện thoại — hãy giữ cả hai. | It doesn't replace your phone's screen lock — keep both. | スマートフォンの画面ロックの代わりにはなりません。両方を使ってください。 |  |  |
| `settingsLockLimit3` | settings | (nhóm: settings) | Mỗi máy có lựa chọn riêng; máy khác của bạn không bị ảnh hưởng. | Each device has its own choice; your other devices are not affected. | 設定は端末ごとに独立しており、他の端末には影響しません。 |  |  |
| `settingsLockLimit4` | settings | (nhóm: settings) | Vào màn hình đa nhiệm, nội dung được che. | In the app switcher, the content is hidden. | アプリスイッチャーでは内容が隠されます。 |  |  |
| `settingsReachZoneGreen` | settings | (nhóm: settings) | xanh (dễ) | green (easy) | 緑（簡単） |  |  |
| `settingsReachZoneYellow` | settings | (nhóm: settings) | vàng (hơi vươn) | yellow (a slight stretch) | 黄（やや伸ばす） |  |  |
| `settingsReachZoneRed` | settings | (nhóm: settings) | đỏ (khó) | red (hard) | 赤（難しい） |  |  |
| `editSimMergedAutoNone` | edit | (nhóm: edit) | Không cần gộp tự động. | No automatic merge needed. | 自動マージは不要です。 |  |  |
| `settingsMoreOfflineTitle` | settings | (nhóm: settings) | Dùng khi không có mạng | Use without a connection | ネットワークなしで使う |  |  |
| `settingsMoreOfflineLead` | settings | (nhóm: settings) | Khi đồng bộ, app tải về máy toàn bộ ghi chú, sự kiện và việc của mọi không gian bạn tham gia. Phần đã tải đọc và sửa được khi không có mạng; có mạng lại thì thay đổi tự gửi đi. | While syncing, the app downloads all notes, events and tasks from every workspace you belong to. What has been downloaded can be read and edited offline; your changes are sent when you are back online. | 同期中、参加しているすべてのワークスペースのノート、予定、タスクがこの端末にダウンロードされます。ダウンロード済みの内容はオフラインでも閲覧・編集でき、再接続すると変更が送信されます。 |  |  |
| `settingsMoreOfflineWait` | settings | (nhóm: settings) | Ngoại tuyến — việc tải xuống sẽ chờ đến khi có mạng. | Offline — downloads will wait until you're online. | オフライン — ダウンロードはオンラインになるまで待機します。 |  |  |
| `settingsMoreOfflineStorage` | settings | (nhóm: settings) | Xem dữ liệu đã tải | View downloaded data | ダウンロード済みのデータを見る |  |  |
| `settingsMoreOfflineStorageSub` | settings | (nhóm: settings) | Dung lượng và số bản ghi trên máy | Storage and number of records on the device | 端末内のストレージとレコード数 |  |  |
| `settingsMoreLayoutTitle` | settings | (nhóm: settings) | Bố cục và xoay màn hình | Layout and rotation | レイアウトと画面の回転 |  |  |
| `settingsMoreLayoutLead` | settings | (nhóm: settings) | App tự đổi bố cục theo bề rộng cửa sổ (đơn vị dp), không theo loại máy. | The app changes its layout by window width (in dp), not by device type. | アプリはデバイスの種類ではなく、ウィンドウの幅（dp）に応じてレイアウトを切り替えます。 |  |  |
| `settingsMoreLayoutNow` | settings | (nhóm: settings) | Cửa sổ thật của bạn lúc này | Your actual window right now | 現在の実際のウィンドウ |  |  |
| `settingsMoreLayoutSizesHead` | settings | (nhóm: settings) | Ba cỡ bố cục | Three layout sizes | 3つのレイアウトサイズ |  |  |
| `settingsMoreRotateHead` | settings | (nhóm: settings) | Xoay màn hình không mất việc đang làm | Rotating the screen doesn't lose what you're doing | 画面を回転しても作業内容は失われません |  |  |
| `settingsMoreDemoField` | settings | (nhóm: settings) | Gõ thử rồi xoay máy | Type something, then rotate | 入力してから回転してみる |  |  |
| `settingsMoreDemoDialog` | settings | (nhóm: settings) | Mở hộp thoại | Open dialog | ダイアログを開く |  |  |
| `settingsMoreDemoDialogTitle` | settings | (nhóm: settings) | Hộp thoại thử | Test dialog | テスト用ダイアログ |  |  |
| `settingsMoreDemoDialogText` | settings | (nhóm: settings) | Hộp thoại này vẫn ở đây sau khi bạn xoay màn hình. | This dialog is still here after you rotate the screen. | このダイアログは画面を回転してもそのまま残ります。 |  |  |
| `settingsMoreClose` | settings | (nhóm: settings) | Đóng | Close | 閉じる |  |  |
| `settingsMoreNavHead` | settings | (nhóm: settings) | Thanh điều hướng | Navigation bar | ナビゲーションバー |  |  |
| `settingsMoreNavLead` | settings | (nhóm: settings) | Chọn 3 hay 4 mục ở thanh dưới (thanh bên trên máy bảng). | Choose 3 or 4 items in the bottom bar (a side bar on tablets). | 下部バー（タブレットでは側面バー）に表示する項目を3つか4つ選びます。 |  |  |
| `settingsMoreNavHint` | settings | (nhóm: settings) | 4 mục thêm Thông báo cạnh Ghi chú, Lịch, Cài đặt. | 4 items adds Notifications next to Notes, Calendar and Settings. | 4つにすると、ノート、カレンダー、設定に加えて通知が表示されます。 |  |  |
| `settingsMoreScopesTitle` | settings | (nhóm: settings) | Phạm vi cài đặt | Setting scopes | 設定の範囲 |  |  |
| `settingsMoreScopesLead` | settings | (nhóm: settings) | Mỗi cài đặt chỉ có hiệu lực ở một phạm vi: Tài khoản, Máy này hoặc Không gian làm việc. | Each setting takes effect in one scope only: Account, This device or Workspace. | 各設定は1つの範囲でのみ有効です: アカウント、この端末、またはワークスペース。 |  |  |
| `settingsMoreScopesOffline` | settings | (nhóm: settings) | Ngoại tuyến — cài đặt Máy này đổi được; cài đặt Tài khoản và Không gian sẽ đồng bộ khi có mạng. | Offline — This-device settings can be changed; Account and Workspace settings sync when you're online. | オフライン — 「この端末」の設定は変更できます。「アカウント」と「ワークスペース」の設定はオンラインになると同期されます。 |  |  |
| `settingsMoreChangedHead` | settings | (nhóm: settings) | Mọi cài đặt đã đổi khác mặc định | All settings changed from the default | 既定から変更された設定 |  |  |
| `settingsMoreChangedNone` | settings | (nhóm: settings) | Chưa có gì đổi khác mặc định | Nothing changed from the default | 既定から変更された設定はありません |  |  |
| `settingsMoreChangedNoneSub` | settings | (nhóm: settings) | Mặc định đã được chọn để hợp với đa số người dùng. | Defaults were chosen to suit most people. | 既定値はほとんどの人に合うように選ばれています。 |  |  |
| `settingsMoreResetDevice` | settings | (nhóm: settings) | Đặt lại cài đặt Máy này | Reset This-device settings | 「この端末」の設定をリセット |  |  |
| `settingsMorePrecedence` | settings | (nhóm: settings) | Khi quy tắc của không gian và cài đặt của bạn xung đột (ví dụ ghi chú hằng ngày), quy tắc của không gian được ưu tiên và có chú thích. | When a workspace rule conflicts with your setting (e.g. the daily note), the workspace rule wins and is labeled. | ワークスペースのルールとあなたの設定が競合する場合（デイリーノートなど）は、ワークスペースのルールが優先され、その旨が表示されます。 |  |  |
| `settingsMoreRangeCompact` | settings | (nhóm: settings) | dưới 600dp | under 600dp | 600dp未満 |  |  |
| `settingsMoreRangeMedium` | settings | (nhóm: settings) | 600–839dp | 600–839dp | 600–839dp |  | en giống vi; ja giống vi |
| `settingsMoreRangeExpanded` | settings | (nhóm: settings) | ≥ 840dp | ≥ 840dp | ≥ 840dp |  | en giống vi; ja giống vi |
| `settingsMoreRotatePoint1` | settings | (nhóm: settings) | Hộp thoại đang mở vẫn ở đó sau khi xoay. | An open dialog is still there after rotating. | 開いているダイアログは回転後もそのまま残ります。 |  |  |
| `settingsMoreRotatePoint2` | settings | (nhóm: settings) | Vị trí con trỏ và chữ đang gõ được giữ nguyên. | The cursor position and the text you are typing are kept. | カーソルの位置と入力中の文字は保持されます。 |  |  |
| `settingsMoreRotatePoint3` | settings | (nhóm: settings) | Chữ đang soạn bằng bộ gõ tiếng Việt/Nhật không mất, không lặp. | Text being composed with a Vietnamese/Japanese input method is neither lost nor duplicated. | ベトナム語・日本語の入力方式で変換中の文字は、失われたり重複したりしません。 |  |  |
| `settingsMoreRotatePoint4` | settings | (nhóm: settings) | Vị trí cuộn được giữ nguyên. Máy khóa xoay thì app theo hệ điều hành. | The scroll position is kept. If the device has rotation lock on, the app follows the operating system. | スクロール位置は保持されます。端末の回転ロックがオンの場合、アプリはOSに従います。 |  |  |
| `settingsMoreScopeAccount` | settings | (nhóm: settings) | Tài khoản của bạn | Your account | あなたのアカウント |  |  |
| `settingsMoreScopeDevice` | settings | (nhóm: settings) | Máy này | This device | この端末 |  |  |
| `settingsMoreScopeWorkspaceOpen` | settings | (nhóm: settings) | Không gian đang mở | Open workspace | 開いているワークスペース |  |  |
| `settingsMoreScopeSubAccount` | settings | (nhóm: settings) | Theo bạn trên mọi máy | Follows you on every device | すべての端末であなたに追従 |  |  |
| `settingsMoreScopeSubDevice` | settings | (nhóm: settings) | Chỉ trên máy đang cầm | Only on the device in your hand | 手元の端末のみ |  |  |
| `settingsMoreScopeSubWorkspace` | settings | (nhóm: settings) | Cho mọi thành viên của không gian này | For every member of this workspace | このワークスペースの全メンバー向け |  |  |
| `settingsMoreLabelLanguage` | settings | (nhóm: settings) | Ngôn ngữ | Language | 言語 |  |  |
| `settingsMoreLabelDarkTheme` | settings | (nhóm: settings) | Giao diện tối | Dark appearance | ダークテーマ |  |  |
| `settingsMoreLabelTrashDays` | settings | (nhóm: settings) | Giữ thùng rác (ngày) | Keep trash (days) | ゴミ箱の保持（日数） |  |  |
| `settingsMoreLabelNavItems` | settings | (nhóm: settings) | Số mục thanh điều hướng | Navigation bar items | ナビゲーション項目数 |  |  |
| `settingsMoreLabelOfflineMonths` | settings | (nhóm: settings) | Tháng lịch giữ sẵn | Calendar months kept ready | 事前読み込みする月数 |  |  |
| `settingsMoreLabelOfflineWorkspaces` | settings | (nhóm: settings) | Không gian giữ sẵn | Workspaces kept ready | 事前読み込みするワークスペース |  |  |
| `settingsMoreOn` | settings | (nhóm: settings) | Bật | On | オン |  |  |
| `settingsMoreOff` | settings | (nhóm: settings) | Tắt | Off | オフ |  |  |
| `settingsCatGroupAccountTitle` | settings | (nhóm: settings) | Tài khoản | Account | アカウント |  |  |
| `settingsCatGroupAccountDesc` | settings | (nhóm: settings) | Hồ sơ, đăng nhập, bảo mật | Profile, sign-in, security | プロフィール、サインイン、セキュリティ |  |  |
| `settingsCatItemProfileTitle` | settings | (nhóm: settings) | Hồ sơ | Profile | プロフィール |  |  |
| `settingsCatItemProfileDesc` | settings | (nhóm: settings) | Tên, ảnh đại diện, ngôn ngữ | Name, avatar, language | 名前、アバター、言語 |  |  |
| `settingsCatItemAccountTitle` | settings | (nhóm: settings) | Tài khoản và đăng nhập | Account and sign-in | アカウントとサインイン |  |  |
| `settingsCatItemAccountDesc` | settings | (nhóm: settings) | Đăng nhập đã liên kết, bảo mật tài khoản | Linked sign-ins, account security | 連携済みのサインイン、アカウントのセキュリティ |  |  |
| `settingsCatItemApplockTitle` | settings | (nhóm: settings) | Khóa ứng dụng | App lock | アプリロック |  |  |
| `settingsCatItemApplockDesc` | settings | (nhóm: settings) | Hỏi xác thực khi mở app | Ask for authentication when opening the app | アプリを開くときに認証を求める |  |  |
| `settingsCatItemDevicesTitle` | settings | (nhóm: settings) | Thiết bị đã đăng nhập | Signed-in devices | サインイン済みの端末 |  |  |
| `settingsCatItemDevicesDesc` | settings | (nhóm: settings) | Đăng xuất từ xa, máy lạ | Remote sign-out, unknown devices | リモートサインアウト、見覚えのない端末 |  |  |
| `settingsCatItemSecurityTitle` | settings | (nhóm: settings) | Bảo mật | Security | セキュリティ |  |  |
| `settingsCatItemSecurityDesc` | settings | (nhóm: settings) | Khóa ứng dụng, đăng nhập máy mới | App lock, sign-in on a new device | アプリロック、新しい端末でのサインイン |  |  |
| `settingsCatGroupWsTitle` | settings | (nhóm: settings) | Không gian làm việc | Workspace | ワークスペース |  |  |
| `settingsCatGroupWsDesc` | settings | (nhóm: settings) | Quản trị, thành viên, vai trò, xuất dữ liệu | Administration, members, roles, data export | 管理、メンバー、ロール、データのエクスポート |  |  |
| `settingsCatItemWsSettingsTitle` | settings | (nhóm: settings) | Cài đặt của không gian | Workspace settings | ワークスペースの設定 |  |  |
| `settingsCatItemWsSettingsDesc` | settings | (nhóm: settings) | Tên, màu, chuyển quyền | Name, color, transfer ownership | 名前、色、オーナー権限の移譲 |  |  |
| `settingsCatItemMembersTitle` | settings | (nhóm: settings) | Thành viên | Members | メンバー |  |  |
| `settingsCatItemImportTitle` | settings | (nhóm: settings) | Nhập ghi chú | Import notes | ノートを読み込む |  |  |
| `settingsCatItemImportDesc` | settings | (nhóm: settings) | Từ tệp Markdown hoặc JSON đã xuất | From a Markdown file or an exported JSON | Markdownまたは書き出したJSONから |  |  |
| `importTitle` | import | (nhóm: import) | Nhập ghi chú | Import notes | ノートを読み込む |  |  |
| `importLead` | import | (nhóm: import) | Chọn gói zip xuất từ ứng dụng, một tệp Markdown (.md) hoặc tệp du-lieu.json. Ghi chú nhập vào là ghi chú mới, không ghi đè ghi chú đang có. | Choose a zip exported by the app, a Markdown (.md) file, or du-lieu.json. Imported notes are new notes; existing notes are not overwritten. | アプリが書き出したzip、Markdown（.md）ファイル、またはdu-lieu.jsonを選んでください。読み込んだノートは新規作成され、既存のノートは上書きされません。 |  |  |
| `importPick` | import | (nhóm: import) | Chọn tệp | Choose a file | ファイルを選ぶ |  |  |
| `importViewOnly` | import | (nhóm: import) | Bạn chỉ có quyền xem nên không nhập được ghi chú. | You can only view, so you cannot import notes. | 閲覧のみの権限のため、ノートを読み込めません。 |  |  |
| `importSkipHead` | import | (nhóm: import) | KHÔNG ĐƯỢC NHẬP | NOT IMPORTED | 読み込まれないもの |  |  |
| `importConfirmItems` | import | (nhóm: import) | Nhập | Import | 読み込む |  |  |
| `importErrTooManyItems` | import | (nhóm: import) | Tệp có quá nhiều sự kiện, việc hoặc mẫu nên chưa nhập được. | This file has too many events, tasks or templates to import. | 予定、タスク、テンプレートが多すぎるため読み込めません。 |  |  |
| `importCancel` | import | (nhóm: import) | Hủy | Cancel | キャンセル |  |  |
| `importUndo` | import | (nhóm: import) | Hoàn tác | Undo | 元に戻す |  |  |
| `importUndoneAll` | import | (nhóm: import) | Đã hoàn tác lượt nhập: mọi thứ vừa nhập đã xóa. Tệp gốc của bạn vẫn còn. | Import undone: everything it created was deleted. Your original file is untouched. | 読み込みを取り消しました。読み込んだものはすべて削除しました。元のファイルは残っています。 |  |  |
| `importErrTooLarge` | import | (nhóm: import) | Tệp quá lớn nên không nhập được (tối đa 50 MB, gói zip tối đa 100 MB sau khi giải nén). | The file is too large to import (50 MB at most, or 100 MB after unzipping a zip). | ファイルが大きすぎるため読み込めません（最大50MB、zipは解凍後100MBまで）。 |  |  |
| `importErrType` | import | (nhóm: import) | Chỉ nhập được tệp .zip, .md, .markdown hoặc .json. | Only .zip, .md, .markdown or .json files can be imported. | 読み込めるのは .zip、.md、.markdown、.json ファイルのみです。 |  |  |
| `importErrBroken` | import | (nhóm: import) | Không đọc được tệp này (bị hỏng hoặc không phải tệp do ứng dụng xuất). Chưa có gì được tạo. | This file could not be read (damaged, or not exported by this app). Nothing was created. | このファイルを読み取れません（破損しているか、このアプリの書き出しではありません）。何も作成されていません。 |  |  |
| `importErrEncrypted` | import | (nhóm: import) | Gói zip có mật khẩu nên không đọc được. Chưa có gì được tạo. | This zip is password protected, so it cannot be read. Nothing was created. | パスワード付きのzipは読み取れません。何も作成されていません。 |  |  |
| `importErrEmpty` | import | (nhóm: import) | Tệp không có ghi chú nào để nhập. | The file has no notes to import. | 読み込めるノートがありません。 |  |  |
| `importErrFailed` | import | (nhóm: import) | Chưa nhập được. Chưa có gì được tạo; hãy thử lại. | The import failed. Nothing was created; please try again. | 読み込めませんでした。何も作成されていません。もう一度お試しください。 |  |  |
| `settingsCatItemExportTitle` | settings | (nhóm: settings) | Xuất dữ liệu | Export data | データをエクスポート |  |  |
| `settingsCatItemExportDesc` | settings | (nhóm: settings) | Chỉ Chủ sở hữu | Owner only | オーナーのみ |  |  |
| `settingsCatItemWsLeaveTitle` | settings | (nhóm: settings) | Rời không gian | Leave workspace | ワークスペースから退出 |  |  |
| `settingsCatItemWsDeleteTitle` | settings | (nhóm: settings) | Xóa không gian | Delete workspace | ワークスペースを削除 |  |  |
| `settingsCatGroupNotifTitle` | settings | (nhóm: settings) | Thông báo | Notifications | 通知 |  |  |
| `settingsCatGroupNotifDesc` | settings | (nhóm: settings) | Theo từng loại, lời nhắc | By type, reminders | 種類別、リマインダー |  |  |
| `settingsCatItemNotifTitle` | settings | (nhóm: settings) | Thông báo | Notifications | 通知 |  |  |
| `settingsCatItemNotifDesc` | settings | (nhóm: settings) | Theo từng loại, lời nhắc | By type, reminders | 種類別、リマインダー |  |  |
| `settingsCatGroupLookTitle` | settings | (nhóm: settings) | Giao diện và ngôn ngữ | Appearance and language | 外観と言語 |  |  |
| `settingsCatGroupLookDesc` | settings | (nhóm: settings) | Ngôn ngữ, sáng/tối, cỡ chữ, định dạng ngày giờ | Language, light/dark, text size, date and time format | 言語、ライト/ダーク、文字サイズ、日付と時刻の形式 |  |  |
| `settingsCatItemLangTitle` | settings | (nhóm: settings) | Ngôn ngữ | Language | 言語 |  |  |
| `settingsCatItemThemeTitle` | settings | (nhóm: settings) | Giao diện | Appearance | 外観 |  |  |
| `settingsCatItemTextTitle` | settings | (nhóm: settings) | Cỡ chữ và trợ năng | Text size and accessibility | 文字サイズとアクセシビリティ |  |  |
| `settingsCatItemNotesTitle` | settings | (nhóm: settings) | Ghi chú | Notes | ノート |  |  |
| `settingsCatItemNotesDesc` | settings | (nhóm: settings) | Cỡ chữ soạn thảo, checklist, chính tả | Editor text size, checklists, spelling | エディタの文字サイズ、チェックリスト、スペルチェック |  |  |
| `settingsCatItemGesturesTitle` | settings | (nhóm: settings) | Cử chỉ và phản hồi | Gestures and feedback | ジェスチャーとフィードバック |  |  |
| `settingsCatItemGesturesDesc` | settings | (nhóm: settings) | Vuốt, nhấn giữ, rung, âm thanh | Swipe, long-press, haptics, sound | スワイプ、長押し、触覚、サウンド |  |  |
| `settingsCatItemShortcutsTitle` | settings | (nhóm: settings) | Phím tắt iPad | iPad shortcuts | iPadのショートカット |  |  |
| `settingsCatItemShortcutsDesc` | settings | (nhóm: settings) | Dành cho bàn phím rời | For external keyboards | 外付けキーボード用 |  |  |
| `settingsCatItemStudioTitle` | settings | (nhóm: settings) | Studio giao diện | Appearance studio | 外観スタジオ |  |  |
| `settingsCatItemStudioDesc` | settings | (nhóm: settings) | Màu nhấn, mật độ, bo góc, vùng chạm | Accent color, density, corner radius, touch targets | アクセントカラー、密度、角の丸み、タップ領域 |  |  |
| `settingsCatItemReachTitle` | settings | (nhóm: settings) | Vùng với tới của ngón cái | Thumb reach zone | 親指の届く範囲 |  |  |
| `settingsCatItemReachDesc` | settings | (nhóm: settings) | Đo bàn tay để đặt nút trong tầm với | Measure your hand to place buttons within reach | 手を測って、届く範囲にボタンを配置 |  |  |
| `settingsCatItemQuickTitle` | settings | (nhóm: settings) | Cài đặt nhanh | Quick settings | クイック設定 |  |  |
| `settingsCatItemQuickDesc` | settings | (nhóm: settings) | Bật/tắt nhanh các mục hay dùng | Quickly toggle frequently used items | よく使う項目をすばやく切り替え |  |  |
| `settingsCatItemSetupTitle` | settings | (nhóm: settings) | Tùy chỉnh lần đầu | First-time setup | 初回セットアップ |  |  |
| `settingsCatItemSetupDesc` | settings | (nhóm: settings) | Ngôn ngữ, giao diện, cỡ chữ | Language, appearance, text size | 言語、外観、文字サイズ |  |  |
| `settingsCatItemRegionTitle` | settings | (nhóm: settings) | Ngôn ngữ và khu vực | Language and region | 言語と地域 |  |  |
| `settingsCatItemLayoutTitle` | settings | (nhóm: settings) | Bố cục và xoay màn hình | Layout and rotation | レイアウトと画面の回転 |  |  |
| `settingsCatItemLayoutDesc` | settings | (nhóm: settings) | Cỡ cửa sổ, thanh điều hướng 3 hay 4 mục | Window size, 3 or 4 navigation items | ウィンドウサイズ、ナビゲーション項目の数（3または4） |  |  |
| `settingsCatItemScopesTitle` | settings | (nhóm: settings) | Phạm vi cài đặt | Setting scopes | 設定の範囲 |  |  |
| `settingsCatItemScopesDesc` | settings | (nhóm: settings) | Tài khoản, Máy này hay Không gian | Account, this device or workspace | アカウント、この端末、またはワークスペース |  |  |
| `settingsCatGroupCalendarTitle` | settings | (nhóm: settings) | Lịch | Calendar | カレンダー |  |  |
| `settingsCatGroupCalendarDesc` | settings | (nhóm: settings) | Kiểu xem, thời lượng, lời nhắc | View style, duration, reminders | 表示形式、長さ、リマインダー |  |  |
| `settingsCatItemCalTitle` | settings | (nhóm: settings) | Cài đặt lịch | Calendar settings | カレンダー設定 |  |  |
| `settingsCatItemCalDesc` | settings | (nhóm: settings) | Kiểu xem, thời lượng, lời nhắc, giờ làm việc | View style, duration, reminders, working hours | 表示形式、長さ、リマインダー、勤務時間 |  |  |
| `settingsCatItemGcalTitle` | settings | (nhóm: settings) | Lịch Google | Google Calendar | Googleカレンダー |  |  |
| `settingsCatItemGcalDesc` | settings | (nhóm: settings) | Chỉ mình bạn thấy | Only you can see it | 自分だけが見られます |  |  |
| `settingsCatGroupDataTitle` | settings | (nhóm: settings) | Dữ liệu và ngoại tuyến | Data and offline | データとオフライン |  |  |
| `settingsCatGroupDataDesc` | settings | (nhóm: settings) | Dung lượng, dùng ngoại tuyến, chỉ Wi-Fi, trạng thái đồng bộ | Storage, offline use, Wi-Fi only, sync status | ストレージ、オフライン利用、Wi-Fiのみ、同期状況 |  |  |
| `settingsCatItemStorageTitle` | settings | (nhóm: settings) | Dung lượng trên máy | Storage on device | 端末のストレージ |  |  |
| `settingsCatItemStorageDesc` | settings | (nhóm: settings) | Dữ liệu đã lưu trên máy | Data saved on this device | この端末に保存されたデータ |  |  |
| `settingsCatItemOfflineTitle` | settings | (nhóm: settings) | Dùng khi không có mạng | Offline use | オフライン利用 |  |  |
| `settingsCatItemOfflineDesc` | settings | (nhóm: settings) | Dữ liệu nào có sẵn trên máy | What is available on this device | この端末で使えるデータ |  |  |
| `settingsCatItemSyncTitle` | settings | (nhóm: settings) | Đồng bộ và tiết kiệm dữ liệu | Sync and data saver | 同期とデータ節約 |  |  |
| `settingsCatItemSyncDesc` | settings | (nhóm: settings) | Chỉ Wi-Fi, tiết kiệm dữ liệu di động | Wi-Fi only, mobile data saver | Wi-Fiのみ、モバイルデータの節約 |  |  |
| `settingsCatItemOfflineActionsTitle` | settings | (nhóm: settings) | Cần mạng hay không? | Needs a connection? | 接続は必要？ |  |  |
| `settingsCatItemOfflineActionsDesc` | settings | (nhóm: settings) | Thao tác nào làm được khi ngoại tuyến | Which actions work offline | オフラインでできる操作 |  |  |
| `settingsCatItemLogTitle` | settings | (nhóm: settings) | Nhật ký cài đặt | Settings log | 設定ログ |  |  |
| `settingsCatItemLogDesc` | settings | (nhóm: settings) | Đã đổi gì, lúc nào, hoàn tác | What changed, when, undo | 何がいつ変わったか、元に戻す |  |  |
| `settingsCatItemSyncStatusTitle` | settings | (nhóm: settings) | Trạng thái đồng bộ | Sync status | 同期状況 |  |  |
| `settingsCatItemSyncStatusDesc` | settings | (nhóm: settings) | Hàng đợi, xung đột | Queue, conflicts | キュー、競合 |  |  |
| `settingsCatGroupPlanTitle` | settings | (nhóm: settings) | Gói | Plan | プラン |  |  |
| `settingsCatGroupPlanDesc` | settings | (nhóm: settings) | Gói hiện tại, giới hạn, nâng cấp, khôi phục | Current plan, limits, upgrade, restore | 現在のプラン、上限、アップグレード、復元 |  |  |
| `settingsCatItemPlanTitle` | settings | (nhóm: settings) | Gói | Plan | プラン |  |  |
| `settingsCatItemPlanDesc` | settings | (nhóm: settings) | Miễn phí | Free | 無料 |  |  |
| `settingsCatGroupPrivacyTitle` | settings | (nhóm: settings) | Quyền riêng tư | Privacy | プライバシー |  |  |
| `settingsCatGroupPrivacyDesc` | settings | (nhóm: settings) | Đồng ý đo lường, chính sách, xem lại giới thiệu | Analytics consent, policy, review the intro | 分析への同意、ポリシー、紹介の再表示 |  |  |
| `settingsCatItemPrivacyTitle` | settings | (nhóm: settings) | Quyền riêng tư | Privacy | プライバシー |  |  |
| `settingsCatItemPrivacyDesc` | settings | (nhóm: settings) | Chia sẻ dữ liệu sử dụng, báo lỗi, chính sách | Usage sharing, crash reports, policy | 利用データの共有、クラッシュ報告、ポリシー |  |  |
| `settingsCatItemUsageTitle` | settings | (nhóm: settings) | Chia sẻ dữ liệu sử dụng | Share usage data | 利用データを共有 |  |  |
| `settingsCatItemLegalTitle` | settings | (nhóm: settings) | Chính sách và điều khoản | Policies and terms | ポリシーと利用規約 |  |  |
| `settingsCatGroupHelpTitle` | settings | (nhóm: settings) | Hỗ trợ | Support | サポート |  |  |
| `settingsCatGroupHelpDesc` | settings | (nhóm: settings) | Trợ giúp, phiên bản app, điều khoản, có gì mới | Help, app version, terms, what's new | ヘルプ、アプリのバージョン、利用規約、新機能 |  |  |
| `settingsCatItemHelpTitle` | settings | (nhóm: settings) | Trợ giúp | Help | ヘルプ |  |  |
| `settingsCatItemHelpDesc` | settings | (nhóm: settings) | Câu hỏi thường gặp | FAQ | よくある質問 |  |  |
| `settingsCatItemImeLabTitle` | settings | (nhóm: settings) | Thử gõ tiếng Việt và tiếng Nhật | Try typing Vietnamese and Japanese | ベトナム語と日本語の入力を試す |  |  |
| `settingsCatItemImeLabDesc` | settings | (nhóm: settings) | Kiểm tra bộ gõ khi soạn ghi chú | Test the input method when writing notes | ノート作成時の入力方式をテスト |  |  |
| `settingsCatItemMergeLabTitle` | settings | (nhóm: settings) | Thử sửa ngoại tuyến rồi gộp | Try offline edits and merging | オフライン編集とマージを試す |  |  |
| `settingsCatItemMergeLabDesc` | settings | (nhóm: settings) | Hai người sửa khi mất mạng, gộp khi có mạng | Two people edit while offline, merge when online | 2人がオフライン中に編集し、オンラインでマージ |  |  |
| `settingsCatItemDayDoneTitle` | settings | (nhóm: settings) | Thử hoàn thành công việc | Try completing a task | タスクの完了を試す |  |  |
| `settingsCatItemDayDoneDesc` | settings | (nhóm: settings) | Tick ở lịch và ghi chú, nơi kia theo ngay | Tick in the calendar and in a note; the other follows right away | カレンダーとノートでチェックすると、もう一方もすぐに反映 |  |  |
| `settingsCatItemAboutTitle` | settings | (nhóm: settings) | Về ứng dụng và phiên bản | About the app and version | アプリについてとバージョン |  |  |
| `settingsCatItemWhatsnewTitle` | settings | (nhóm: settings) | Có gì mới | What's new | 新機能 |  |  |
| `settingsCatItemWhatsnewDesc` | settings | (nhóm: settings) | Ghi chú phát hành | Release notes | リリースノート |  |  |
| `settingsCatItemReportTitle` | settings | (nhóm: settings) | Báo cáo nội dung lạm dụng | Report abusive content | 不正なコンテンツを報告 |  |  |
| `settingsMoreValueSystem` | settings | (nhóm: settings) | Theo máy | Match device | 端末に合わせる |  |  |
| `settingsM2LogTitle` | settings | (nhóm: settings) | Nhật ký cài đặt | Settings log | 設定ログ |  |  |
| `settingsM2LogOffline` | settings | (nhóm: settings) | Ngoại tuyến — hoàn tác cài đặt Máy này dùng được; thay đổi Tài khoản và Không gian sẽ đồng bộ khi có mạng | Offline — undoing This-device settings works; Account and Workspace changes sync when you're online | オフライン — 「この端末」の設定は元に戻せます。「アカウント」と「ワークスペース」の変更はオンラインになると同期されます |  |  |
| `settingsM2LogEmptyTitle` | settings | (nhóm: settings) | Chưa có thay đổi nào | No changes yet | 変更はまだありません |  |  |
| `settingsM2LogEmptyText` | settings | (nhóm: settings) | Khi bạn đổi một cài đặt, nó hiện ở đây: đã đổi gì, lúc nào, từ giá trị nào — và bạn hoàn tác được. | When you change a setting it shows up here: what changed, when, from which value — and you can undo it. | 設定を変更すると、ここに表示されます。何が、いつ、どの値から変わったかを確認でき、元に戻せます。 |  |  |
| `settingsM2LogLead` | settings | (nhóm: settings) | Mọi thay đổi cài đặt của bạn, mới nhất ở trên. Chạm một dòng để quay về mốc đó. | All your setting changes, newest on top. Tap a row to go back to that point. | これまでの設定変更を新しい順に表示します。行をタップすると、その時点に戻ります。 |  |  |
| `settingsM2LogPrivacy` | settings | (nhóm: settings) | Nhật ký chỉ lưu tên cài đặt, giờ và giá trị cũ/mới của cài đặt an toàn — không có nội dung ghi chú. | The log stores only the setting name, time and the old/new value of safe settings — no note content. | ログに保存されるのは、設定名、時刻、安全な設定の旧値と新値のみです。ノートの内容は含まれません。 |  |  |
| `settingsM2LogHidden` | settings | (nhóm: settings) | Giá trị không được ghi | Value not recorded | 値は記録されていません |  |  |
| `settingsM2LogRevert` | settings | (nhóm: settings) | Quay về mốc này | Go back to this point | この時点に戻す |  |  |
| `settingsM2LogRevertNo` | settings | (nhóm: settings) | Dòng này không lưu giá trị nên không hoàn tác được | This row doesn't store a value, so it can't be undone | この行は値を保存していないため、元に戻せません |  |  |
| `settingsM2LogRevertNet` | settings | (nhóm: settings) | Cần có mạng để hoàn tác cài đặt này | You need a connection to undo this setting | この設定を元に戻すにはネットワーク接続が必要です |  |  |
| `settingsM2LogClose` | settings | (nhóm: settings) | Đóng | Close | 閉じる |  |  |
| `settingsM2LogReset` | settings | (nhóm: settings) | Đặt lại về mặc định | Reset to defaults | 既定に戻す |  |  |
| `settingsM2LogResetSub` | settings | (nhóm: settings) | Xác nhận hai bước, hoàn tác được ngay sau đó. Dữ liệu của bạn không bị đụng tới. | Two-step confirmation, undoable right after. Your data isn't touched. | 2段階の確認があり、直後なら元に戻せます。データには手を付けません。 |  |  |
| `settingsM2LogResetNot` | settings | (nhóm: settings) | KHÔNG bị đặt lại | NOT reset | リセットされないもの |  |  |
| `settingsM2LogResetContinue` | settings | (nhóm: settings) | Tiếp tục | Continue | 続ける |  |  |
| `settingsM2LogResetStep2` | settings | (nhóm: settings) | Bước cuối. Sau khi đặt lại, bạn vẫn hoàn tác được ngay bằng nút ở dưới. | Last step. After resetting, you can still undo right away with the button below. | 最後のステップです。リセット後も、下のボタンですぐに元に戻せます。 |  |  |
| `settingsM2LogResetNow` | settings | (nhóm: settings) | Đặt lại ngay | Reset now | 今すぐリセット |  |  |
| `settingsM2Cancel` | settings | (nhóm: settings) | Hủy | Cancel | キャンセル |  |  |
| `settingsM2LogResetDone` | settings | (nhóm: settings) | Đã đặt lại mọi cài đặt về mặc định | All settings reset to defaults | すべての設定を既定に戻しました |  |  |
| `settingsM2Undo` | settings | (nhóm: settings) | Hoàn tác | Undo | 元に戻す |  |  |
| `settingsM2QuickTitle` | settings | (nhóm: settings) | Cài đặt nhanh | Quick settings | クイック設定 |  |  |
| `settingsM2QuickLead` | settings | (nhóm: settings) | Chạm để bật/tắt · nhấn giữ một ô để mở trang chi tiết. Chấm màu = khác mặc định. Chỉ áp dụng cho máy này. | Tap to toggle · long-press a tile to open its detail page. A colored dot = differs from default. Applies to this device only. | タップで切り替え · タイルを長押しで詳細ページを開く。色付きの点 = 既定と異なる。この端末のみに適用されます。 |  |  |
| `settingsM2QuickProposal` | settings | (nhóm: settings) | Đề xuất CS-14 — chờ chủ dự án duyệt ở G1 (GQ-33) | Proposal CS-14 — awaiting owner approval at G1 (GQ-33) | 提案 CS-14 — G1（GQ-33）でオーナーの承認待ち |  |  |
| `settingsM2QuickReset` | settings | (nhóm: settings) | Đặt lại về mặc định | Reset to defaults | 既定に戻す |  |  |
| `settingsM2QuickTheme` | settings | (nhóm: settings) | Giao diện tối | Dark appearance | ダークテーマ |  |  |
| `settingsM2QuickLowData` | settings | (nhóm: settings) | Tiết kiệm dữ liệu | Data saver | データ節約 |  |  |
| `settingsM2QuickBigText` | settings | (nhóm: settings) | Chữ lớn | Large text | 大きい文字 |  |  |
| `settingsM2QuickHaptics` | settings | (nhóm: settings) | Rung phản hồi | Haptic feedback | 触覚フィードバック |  |  |
| `settingsM2On` | settings | (nhóm: settings) | Bật | On | オン |  |  |
| `settingsM2Off` | settings | (nhóm: settings) | Tắt | Off | オフ |  |  |
| `settingsM2QuickBigTextOn` | settings | (nhóm: settings) | Bật · 130% | On · 130% | オン · 130% |  |  |
| `settingsM2QuickBigTextOff` | settings | (nhóm: settings) | Theo hệ thống | Match system | システムに合わせる |  |  |
| `settingsM2QuickDetail` | settings | (nhóm: settings) | Mở trang chi tiết | Open detail page | 詳細ページを開く |  |  |
| `settingsM2QuickChanged` | settings | (nhóm: settings) | khác mặc định | differs from default | 既定と異なる |  |  |
| `settingsM2SetupTitle` | settings | (nhóm: settings) | Tùy chỉnh lần đầu | First-time setup | 初回セットアップ |  |  |
| `setupOfferTitle` | setup | (nhóm: setup) | Tùy chỉnh nhanh cho bạn | Quick setup for you | かんたん設定 |  |  |
| `setupOfferText` | setup | (nhóm: setup) | Chọn ngôn ngữ, giao diện và cỡ chữ trong ba bước ngắn. Bạn có thể đổi lại bất cứ lúc nào trong Cài đặt. | Pick a language, theme and text size in three short steps. You can change them any time in Settings. | 言語・テーマ・文字サイズを3つの簡単なステップで選べます。あとから設定でいつでも変更できます。 |  |  |
| `setupOfferStart` | setup | (nhóm: setup) | Thiết lập ngay | Set up now | 今すぐ設定 |  |  |
| `setupOfferLater` | setup | (nhóm: setup) | Để sau | Later | あとで |  |  |
| `settingsM2SetupProposal` | settings | (nhóm: settings) | Đề xuất CS-14 — chờ chủ dự án duyệt ở G1 (GQ-33) | Proposal CS-14 — awaiting owner approval at G1 (GQ-33) | 提案 CS-14 — G1（GQ-33）でオーナーの承認待ち |  |  |
| `settingsM2SetupSkipAll` | settings | (nhóm: settings) | Bỏ qua tất cả | Skip all | すべてスキップ |  |  |
| `settingsM2SetupSkipStep` | settings | (nhóm: settings) | Bỏ qua bước này | Skip this step | このステップをスキップ |  |  |
| `settingsM2SetupBack` | settings | (nhóm: settings) | Quay lại | Back | 戻る |  |  |
| `settingsM2SetupNext` | settings | (nhóm: settings) | Tiếp tục | Continue | 続ける |  |  |
| `settingsM2SetupFinish` | settings | (nhóm: settings) | Xem tóm tắt | See summary | 概要を見る |  |  |
| `settingsM2SetupDone` | settings | (nhóm: settings) | Xong | Done | 完了 |  |  |
| `settingsM2SetupRestart` | settings | (nhóm: settings) | Làm lại từ đầu | Start over | 最初からやり直す |  |  |
| `settingsM2SetupSummaryTitle` | settings | (nhóm: settings) | Mọi thứ đã sẵn sàng | You're all set | 準備が整いました |  |  |
| `settingsM2SetupSummaryText` | settings | (nhóm: settings) | Bạn đổi lại được bất cứ lúc nào trong Cài đặt. | You can change this any time in Settings. | 設定からいつでも変更できます。 |  |  |
| `settingsM2ThemeSystem` | settings | (nhóm: settings) | Theo hệ thống | Match system | システムに合わせる |  |  |
| `settingsM2ThemeLight` | settings | (nhóm: settings) | Sáng | Light | ライト |  |  |
| `settingsM2ThemeDark` | settings | (nhóm: settings) | Tối | Dark | ダーク |  |  |
| `settingsM2TextSystem` | settings | (nhóm: settings) | Theo hệ thống | Match system | システムに合わせる |  |  |
| `settingsM2StudioTitle` | settings | (nhóm: settings) | Studio giao diện | Appearance studio | 外観スタジオ |  |  |
| `settingsM2StudioOffline` | settings | (nhóm: settings) | Ngoại tuyến — màu nhấn sẽ đồng bộ sang máy khác khi có mạng; phần còn lại chỉ ở máy này nên vẫn đổi được | Offline — the accent color will sync to other devices when you're online; the rest is only on this device so it can still be changed | オフライン — アクセントカラーはオンラインになると他の端末に同期されます。それ以外はこの端末のみなので変更できます |  |  |
| `settingsM2StudioPreview` | settings | (nhóm: settings) | Xem trước sống | Live preview | ライブプレビュー |  |  |
| `settingsM2StudioPreviewTitle` | settings | (nhóm: settings) | Họp kế hoạch quý 4 | Q4 planning meeting | 第4四半期の計画会議 |  |  |
| `settingsM2StudioPreviewText` | settings | (nhóm: settings) | Mục tiêu: ra bản beta trước 15/12. | Goal: ship the beta before 12/15. | 目標: 12/15までにベータ版をリリース。 |  |  |
| `settingsM2StudioPresets` | settings | (nhóm: settings) | Bộ chủ đề đặt sẵn | Preset themes | プリセットテーマ |  |  |
| `settingsM2StudioPresetsHint` | settings | (nhóm: settings) | Một chạm đổi cả bộ: màu nhấn, mật độ, bo góc. Chưa ưng thì Hoàn tác. | One tap changes the whole set: accent color, density, corner radius. Not happy? Undo. | ワンタップでアクセントカラー、密度、角の丸みをまとめて変更します。気に入らなければ元に戻せます。 |  |  |
| `settingsM2StudioAccent` | settings | (nhóm: settings) | Màu nhấn | Accent color | アクセントカラー |  |  |
| `settingsM2StudioAccentDefault` | settings | (nhóm: settings) | Mặc định | Default | 既定 |  |  |
| `settingsM2StudioAccentNote` | settings | (nhóm: settings) | Chỉ chọn trong bảng màu của app, không nhập màu tùy ý. | Choose only from the app's palette; custom colors can't be entered. | アプリのパレットからのみ選べます。任意の色は入力できません。 |  |  |
| `settingsM2StudioDensity` | settings | (nhóm: settings) | Mật độ | Density | 密度 |  |  |
| `settingsM2StudioRadius` | settings | (nhóm: settings) | Độ bo góc | Corner radius | 角の丸み |  |  |
| `settingsM2StudioTouch` | settings | (nhóm: settings) | Vùng chạm tối thiểu | Minimum touch target | 最小タップ領域 |  |  |
| `settingsM2StudioHand` | settings | (nhóm: settings) | Cầm một tay | One-handed use | 片手操作 |  |  |
| `settingsM2StudioLeftHand` | settings | (nhóm: settings) | Tay thuận — nút + nằm cùng bên | Dominant hand — the + button sits on the same side | 利き手 — ＋ボタンを同じ側に配置 |  |  |
| `settingsM2StudioLeftHandHint` | settings | (nhóm: settings) | Bật nếu bạn thuận tay trái. | Turn on if you're left-handed. | 左利きの場合はオンにしてください。 |  |  |
| `settingsM2StudioScope` | settings | (nhóm: settings) | Màu nhấn theo tài khoản; các mục còn lại chỉ ở máy này. Mọi thay đổi có trong Nhật ký cài đặt. | The accent color follows your account; everything else is only on this device. Every change appears in the settings log. | アクセントカラーはアカウントに従い、それ以外はこの端末のみです。すべての変更は設定ログに記録されます。 |  |  |
| `settingsM2StudioApplyNote` | settings | (nhóm: settings) | Hiện chỉ xem trước; áp dụng cho cả app ở bước sau. | Preview only for now; it will apply to the whole app in a later step. | 現在はプレビューのみです。アプリ全体への適用は次のステップで行われます。 |  |  |
| `settingsM2StudioReset` | settings | (nhóm: settings) | Đặt lại Studio | Reset Studio | スタジオをリセット |  |  |
| `settingsSecDevicesTitle` | settings | (nhóm: settings) | Thiết bị đã đăng nhập | Signed-in devices | サインイン済みの端末 |  |  |
| `settingsSecDevicesLead` | settings | (nhóm: settings) | Những máy đang đăng nhập tài khoản của bạn. Không nhận ra máy nào? Đăng xuất nó ngay — thông báo của tài khoản sẽ ngừng gửi tới máy đó. | Devices currently signed in to your account. Don't recognize one? Sign it out right away — account notifications will stop going to it. | あなたのアカウントにサインインしている端末です。見覚えのない端末は今すぐサインアウトしてください。アカウントの通知はその端末に送られなくなります。 |  |  |
| `settingsSecDevicesOffline` | settings | (nhóm: settings) | Ngoại tuyến — đang xem danh sách đã lưu. Đăng xuất máy khác cần mạng. | Offline — showing the saved list. Signing out other devices needs a connection. | オフライン — 保存済みの一覧を表示中です。他の端末のサインアウトにはネットワーク接続が必要です。 |  |  |
| `settingsSecDevicesUnavailable` | settings | (nhóm: settings) | Danh sách thiết bị chưa khả dụng ở bản này. | The device list isn't available in this version. | このバージョンでは端末の一覧は利用できません。 |  |  |
| `settingsSecDevicesFailed` | settings | (nhóm: settings) | Chưa tải được danh sách thiết bị. Thử lại sau. | Couldn't load the device list. Try again later. | 端末の一覧を読み込めませんでした。後でもう一度お試しください。 |  |  |
| `settingsSecDevicesRetry` | settings | (nhóm: settings) | Thử lại | Try again | 再試行 |  |  |
| `settingsSecThisDevice` | settings | (nhóm: settings) | Máy này | This device | この端末 |  |  |
| `settingsSecOtherDevices` | settings | (nhóm: settings) | Máy khác | Other devices | 他の端末 |  |  |
| `settingsSecCurrentBadge` | settings | (nhóm: settings) | Đang dùng | In use | 使用中 |  |  |
| `settingsSecNoOthers` | settings | (nhóm: settings) | Không có máy nào khác đang đăng nhập. | No other devices are signed in. | サインインしている他の端末はありません。 |  |  |
| `settingsSecNoOthersSub` | settings | (nhóm: settings) | Tài khoản của bạn chỉ đang dùng trên máy này. | Your account is only in use on this device. | あなたのアカウントはこの端末でのみ使用されています。 |  |  |
| `settingsSecSignOut` | settings | (nhóm: settings) | Đăng xuất | Sign out | サインアウト |  |  |
| `settingsSecSignOutAll` | settings | (nhóm: settings) | Đăng xuất tất cả máy khác | Sign out all other devices | 他のすべての端末をサインアウト |  |  |
| `settingsSecConfirmNo` | settings | (nhóm: settings) | Hủy | Cancel | キャンセル |  |  |
| `settingsSecConfirmYes` | settings | (nhóm: settings) | Đăng xuất | Sign out | サインアウト |  |  |
| `settingsSecConfirmOneText` | settings | (nhóm: settings) | Máy đó sẽ ngừng nhận thông báo và không mở được ghi chú, lịch của bạn. Dữ liệu vẫn an toàn trên máy chủ. Đăng nhập lại trên máy đó là dùng được. | That device will stop receiving notifications and won't be able to open your notes or calendar. Your data stays safe on the server. Signing in again on that device works. | その端末は通知を受け取らなくなり、あなたのノートやカレンダーを開けなくなります。データはサーバー上で安全に保たれます。その端末で再度サインインすれば使えます。 |  |  |
| `settingsSecConfirmAllTitle` | settings | (nhóm: settings) | Đăng xuất tất cả máy khác? | Sign out all other devices? | 他のすべての端末をサインアウトしますか？ |  |  |
| `settingsSecConfirmAllText` | settings | (nhóm: settings) | Mọi máy khác sẽ bị đăng xuất. Thay đổi chưa đồng bộ trên các máy đó có thể không gửi được. | Every other device will be signed out. Unsynced changes on those devices may not be sent. | 他のすべての端末がサインアウトされます。それらの端末の未同期の変更は送信できない場合があります。 |  |  |
| `settingsSecSignedOutOne` | settings | (nhóm: settings) | Đã đăng xuất máy đó. | That device was signed out. | その端末をサインアウトしました。 |  |  |
| `settingsSecSignedOutAll` | settings | (nhóm: settings) | Đã đăng xuất các máy khác. | The other devices were signed out. | 他の端末をサインアウトしました。 |  |  |
| `settingsSecNeedsNetwork` | settings | (nhóm: settings) | Cần có mạng để đăng xuất máy khác. | You need a connection to sign out other devices. | 他の端末をサインアウトするにはネットワーク接続が必要です。 |  |  |
| `settingsSecSignOutFailed` | settings | (nhóm: settings) | Chưa đăng xuất được. Thử lại nhé. | Couldn't sign out. Please try again. | サインアウトできませんでした。もう一度お試しください。 |  |  |
| `settingsSecWhyHead` | settings | (nhóm: settings) | Điều gì xảy ra khi đăng xuất từ xa | What happens when you sign out remotely | リモートでサインアウトするとどうなるか |  |  |
| `settingsSecPlaceNote` | settings | (nhóm: settings) | Địa điểm chỉ là ước tính từ địa chỉ mạng, không phải vị trí chính xác. | The location is only an estimate from the network address, not an exact position. | 場所はネットワークアドレスからの推定で、正確な位置ではありません。 |  |  |
| `settingsSecSecurityTitle` | settings | (nhóm: settings) | Bảo mật | Security | セキュリティ |  |  |
| `settingsSecHeroOnTitle` | settings | (nhóm: settings) | Ứng dụng đang được khóa | The app is locked | アプリはロックされています |  |  |
| `settingsSecHeroOnText` | settings | (nhóm: settings) | Ai cầm máy mở khóa của bạn cũng phải xác thực mới đọc được ghi chú. | Anyone who holds your unlocked phone must authenticate to read your notes. | ロック解除済みのスマートフォンを持った人も、ノートを読むには認証が必要です。 |  |  |
| `settingsSecHeroOffTitle` | settings | (nhóm: settings) | Ứng dụng chưa có khóa | The app has no lock | アプリにロックはありません |  |  |
| `settingsSecHeroOffText` | settings | (nhóm: settings) | Ai cầm máy đang mở khóa của bạn đều mở được app và đọc ghi chú. | Anyone who holds your unlocked phone can open the app and read your notes. | ロック解除済みのスマートフォンを持った人は、アプリを開いてノートを読めます。 |  |  |
| `settingsSecLockUnavailable` | settings | (nhóm: settings) | Khóa ứng dụng chưa khả dụng ở bản này. | App lock isn't available in this version. | このバージョンではアプリロックは利用できません。 |  |  |
| `settingsSecLockHead` | settings | (nhóm: settings) | Khóa ứng dụng | App lock | アプリロック |  |  |
| `settingsSecLockRow` | settings | (nhóm: settings) | Khóa ứng dụng | App lock | アプリロック |  |  |
| `settingsSecLockRowOn` | settings | (nhóm: settings) | Đang bật | On | オン |  |  |
| `settingsSecLockRowOff` | settings | (nhóm: settings) | Đang tắt | Off | オフ |  |  |
| `settingsSecLockWhen` | settings | (nhóm: settings) | Khóa lại sau | Lock again after | 再ロックまでの時間 |  |  |
| `settingsSecLimits` | settings | (nhóm: settings) | Khóa chỉ che app trên máy này. Nó không mã hóa dữ liệu và không thay khóa màn hình của điện thoại. | The lock only hides the app on this device. It doesn't encrypt data and doesn't replace your phone's screen lock. | ロックはこの端末でアプリを隠すだけです。データは暗号化されず、スマートフォンの画面ロックの代わりにもなりません。 |  |  |
| `settingsSecAccountHead` | settings | (nhóm: settings) | Tài khoản | Account | アカウント |  |  |
| `settingsSecNewDeviceTitle` | settings | (nhóm: settings) | Đăng nhập trên máy mới | Signing in on a new device | 新しい端末でのサインイン |  |  |
| `settingsSecNewDeviceBadge` | settings | (nhóm: settings) | Luôn bật | Always on | 常にオン |  |  |
| `settingsSecNewDeviceText` | settings | (nhóm: settings) | Máy chưa từng đăng nhập phải xác minh qua Google hoặc Apple. Bạn sẽ thấy nó trong danh sách thiết bị và có thể đăng xuất từ xa. | A device that has never signed in must verify via Google or Apple. You'll see it in the device list and can sign it out remotely. | 一度もサインインしたことのない端末は、GoogleまたはAppleで確認する必要があります。端末の一覧に表示され、リモートでサインアウトできます。 |  |  |
| `settingsSecNewDeviceTextNoList` | settings | (nhóm: settings) | Máy chưa từng đăng nhập phải xác minh qua Google hoặc Apple. | A device that has never signed in must verify via Google or Apple. | 一度もサインインしたことのない端末は、GoogleまたはAppleで確認する必要があります。 |  |  |
| `settingsSecNewDeviceFixed` | settings | (nhóm: settings) | Không tắt được — đây là nền tảng của bảo mật tài khoản. | Can't be turned off — this is the foundation of account security. | オフにできません — アカウントのセキュリティの土台です。 |  |  |
| `settingsSecDevicesRow` | settings | (nhóm: settings) | Thiết bị đã đăng nhập | Signed-in devices | サインイン済みの端末 |  |  |
| `settingsSecDevicesRowSub` | settings | (nhóm: settings) | Xem và đăng xuất máy lạ | View and sign out unfamiliar devices | 見覚えのない端末を確認してサインアウト |  |  |
| `settingsSecReportTitle` | settings | (nhóm: settings) | Báo cáo nội dung lạm dụng | Report abusive content | 不正なコンテンツを報告 |  |  |
| `settingsSecReportOffline` | settings | (nhóm: settings) | Ngoại tuyến — cần có mạng để gửi báo cáo. | Offline — you need a connection to send a report. | オフライン — 報告の送信にはネットワーク接続が必要です。 |  |  |
| `settingsSecReportUnavailable` | settings | (nhóm: settings) | Báo cáo chưa khả dụng ở bản này. | Reporting isn't available in this version. | このバージョンでは報告機能は利用できません。 |  |  |
| `settingsSecReportError` | settings | (nhóm: settings) | Chưa gửi được báo cáo. Nội dung bạn nhập vẫn còn, thử lại nhé. | Couldn't send the report. What you typed is still here, please try again. | 報告を送信できませんでした。入力した内容は残っています。もう一度お試しください。 |  |  |
| `settingsSecReportLead` | settings | (nhóm: settings) | Cho hỗ trợ biết nội dung hoặc người dùng nào đang gây hại. Chỉ mã nội dung và mã không gian được đính kèm — không kèm tiêu đề hay nội dung. | Tell support which content or user is causing harm. Only the content ID and workspace ID are attached — no title or content. | どのコンテンツまたはユーザーが問題かをサポートに伝えてください。添付されるのはコンテンツIDとワークスペースIDのみで、タイトルや内容は含まれません。 |  |  |
| `settingsSecKindNote` | settings | (nhóm: settings) | Ghi chú | Note | ノート |  |  |
| `settingsSecKindComment` | settings | (nhóm: settings) | Bình luận | Comment | コメント |  |  |
| `settingsSecKindMember` | settings | (nhóm: settings) | Thành viên | Member | メンバー |  |  |
| `settingsSecCodeLabel` | settings | (nhóm: settings) | Mã nội dung | Content ID | コンテンツID |  |  |
| `settingsSecCodeHint` | settings | (nhóm: settings) | Dán mã nội dung cần báo cáo | Paste the ID of the content to report | 報告するコンテンツのIDを貼り付け |  |  |
| `settingsSecContextHead` | settings | (nhóm: settings) | Nội dung được báo cáo | Reported content | 報告対象のコンテンツ |  |  |
| `settingsSecReasonHead` | settings | (nhóm: settings) | Lý do | Reason | 理由 |  |  |
| `settingsSecNoteLabel` | settings | (nhóm: settings) | Ghi chú thêm (không bắt buộc, bắt buộc với "Lý do khác") | Additional note (optional, required for "Other") | 補足（任意、「その他」の場合は必須） |  |  |
| `settingsSecNoteHint` | settings | (nhóm: settings) | Điều gì đang xảy ra? | What's happening? | 何が起きていますか？ |  |  |
| `settingsSecAnonymous` | settings | (nhóm: settings) | Người bị báo cáo không biết ai đã gửi. | The person reported doesn't know who sent it. | 報告された人には、誰が送ったかは伝わりません。 |  |  |
| `settingsSecSend` | settings | (nhóm: settings) | Gửi tới hỗ trợ | Send to support | サポートに送信 |  |  |
| `settingsSecSending` | settings | (nhóm: settings) | Đang gửi tới hỗ trợ… | Sending to support… | サポートに送信中… |  |  |
| `settingsSecDoneTitle` | settings | (nhóm: settings) | Đã gửi tới hỗ trợ | Sent to support | サポートに送信しました |  |  |
| `settingsSecDoneText` | settings | (nhóm: settings) | Chúng tôi đã nhận báo cáo của bạn. Hỗ trợ sẽ xem xét và xử lý; bạn không cần làm gì thêm. | We received your report. Support will review and handle it; you don't need to do anything else. | 報告を受け付けました。サポートが確認して対応します。これ以上の操作は不要です。 |  |  |
| `settingsSecDoneCode` | settings | (nhóm: settings) | Mã báo cáo | Report ID | 報告ID |  |  |
| `settingsSecAnother` | settings | (nhóm: settings) | Gửi báo cáo khác | Send another report | 別の報告を送る |  |  |
| `settingsM2LogResetKeep1` | settings | (nhóm: settings) | Ghi chú, sự kiện, bình luận và tệp đính kèm của bạn | Your notes, events, comments and attachments | ノート、予定、コメント、添付ファイル |  |  |
| `settingsM2LogResetKeep2` | settings | (nhóm: settings) | Tài khoản đăng nhập, hồ sơ và các máy đã đăng nhập | Your sign-in account, profile and signed-in devices | サインインアカウント、プロフィール、サインイン済みの端末 |  |  |
| `settingsM2LogResetKeep3` | settings | (nhóm: settings) | Thành viên, vai trò và gói đăng ký | Members, roles and subscription plan | メンバー、ロール、サブスクリプションプラン |  |  |
| `settingsM2LogResetKeep4` | settings | (nhóm: settings) | Quyền thông báo và cài đặt của hệ điều hành | Notification permission and operating system settings | 通知の許可とOSの設定 |  |  |
| `settingsM2LogScopeDevice` | settings | (nhóm: settings) | Máy này | This device | この端末 |  |  |
| `settingsM2LogScopeAccount` | settings | (nhóm: settings) | Tài khoản | Account | アカウント |  |  |
| `settingsM2LogScopeWorkspace` | settings | (nhóm: settings) | Không gian | Workspace | ワークスペース |  |  |
| `settingsM2StepLanguage` | settings | (nhóm: settings) | Chọn ngôn ngữ | Choose a language | 言語を選ぶ |  |  |
| `settingsM2StepTheme` | settings | (nhóm: settings) | Chọn giao diện | Choose an appearance | 外観を選ぶ |  |  |
| `settingsM2StepTextSize` | settings | (nhóm: settings) | Chọn cỡ chữ | Choose a text size | 文字サイズを選ぶ |  |  |
| `settingsM2PresetFocus` | settings | (nhóm: settings) | Tập trung | Focus | 集中 |  |  |
| `settingsM2PresetAiry` | settings | (nhóm: settings) | Thoáng | Airy | ゆったり |  |  |
| `settingsM2PresetDefault` | settings | (nhóm: settings) | Mặc định | Default | 既定 |  |  |
| `settingsM2DensityCompact` | settings | (nhóm: settings) | Gọn | Compact | コンパクト |  |  |
| `settingsM2DensityComfortable` | settings | (nhóm: settings) | Vừa | Comfortable | 標準 |  |  |
| `settingsM2DensitySpacious` | settings | (nhóm: settings) | Thoáng | Spacious | ゆったり |  |  |
| `settingsM2CornersSharp` | settings | (nhóm: settings) | Vuông | Sharp | 角張った |  |  |
| `settingsM2CornersSoft` | settings | (nhóm: settings) | Mềm | Soft | やわらか |  |  |
| `settingsM2CornersRound` | settings | (nhóm: settings) | Tròn | Round | 丸い |  |  |
| `settingsSecLastActiveNow` | settings | (nhóm: settings) | Vừa dùng | Just used | たった今使用 |  |  |
| `settingsSecPlatformApple` | settings | (nhóm: settings) | iPhone/iPad | iPhone/iPad | iPhone/iPad |  | en giống vi; ja giống vi |
| `settingsSecPlatformAndroid` | settings | (nhóm: settings) | Android | Android | Android |  | en giống vi; ja giống vi |
| `settingsSecPlatformWeb` | settings | (nhóm: settings) | Trình duyệt | Browser | ブラウザ |  |  |
| `settingsSecWhy1` | settings | (nhóm: settings) | Máy đó ngừng nhận thông báo của tài khoản bạn. | That device stops receiving your account notifications. | その端末はあなたのアカウントの通知を受け取らなくなります。 |  |  |
| `settingsSecWhy2` | settings | (nhóm: settings) | Ghi chú và lịch của bạn không còn mở được trên máy đó. Dữ liệu vẫn an toàn trên máy chủ. | Your notes and calendar can no longer be opened on that device. Your data stays safe on the server. | その端末ではノートとカレンダーを開けなくなります。データはサーバー上で安全に保たれます。 |  |  |
| `settingsSecWhy3` | settings | (nhóm: settings) | Thay đổi chưa đồng bộ trên máy đó có thể không gửi được. | Unsynced changes on that device may not be sent. | その端末の未同期の変更は送信できない場合があります。 |  |  |
| `settingsSecWhy4` | settings | (nhóm: settings) | Đăng xuất nhầm cũng không sao: đăng nhập lại trên máy đó là được. | Signed out by mistake? No problem: just sign in again on that device. | 誤ってサインアウトしても問題ありません。その端末で再度サインインしてください。 |  |  |
| `settingsSecReason1Title` | settings | (nhóm: settings) | Spam hoặc quảng cáo | Spam or advertising | スパムまたは広告 |  |  |
| `settingsSecReason1Desc` | settings | (nhóm: settings) | Liên kết lừa đảo, tin rác lặp lại | Scam links, repeated junk messages | 詐欺リンク、繰り返される迷惑メッセージ |  |  |
| `settingsSecReason2Title` | settings | (nhóm: settings) | Quấy rối hoặc lăng mạ | Harassment or abuse | 嫌がらせまたは中傷 |  |  |
| `settingsSecReason2Desc` | settings | (nhóm: settings) | Đe dọa, xúc phạm một người hoặc nhóm | Threatening or insulting a person or group | 個人やグループへの脅迫・侮辱 |  |  |
| `settingsSecReason3Title` | settings | (nhóm: settings) | Nội dung không phù hợp | Inappropriate content | 不適切なコンテンツ |  |  |
| `settingsSecReason3Desc` | settings | (nhóm: settings) | Bạo lực, khiêu dâm, nội dung gây hại | Violence, sexual or harmful content | 暴力的・性的・有害な内容 |  |  |
| `settingsSecReason4Title` | settings | (nhóm: settings) | Lộ thông tin cá nhân | Exposed personal information | 個人情報の漏えい |  |  |
| `settingsSecReason4Desc` | settings | (nhóm: settings) | Số điện thoại, địa chỉ, giấy tờ của người khác | Someone else's phone number, address or documents | 他人の電話番号、住所、書類 |  |  |
| `settingsSecReason5Title` | settings | (nhóm: settings) | Lý do khác | Other reason | その他の理由 |  |  |
| `settingsSecReason5Desc` | settings | (nhóm: settings) | Mô tả ngắn ở ô ghi chú bên dưới | Describe briefly in the note box below | 下のメモ欄に簡単に説明してください |  |  |
| `settingsPrefsReset` | settings | (nhóm: settings) | Đặt lại nhóm này | Reset this group | このグループをリセット |  |  |
| `settingsPrefsNotesTitle` | settings | (nhóm: settings) | Ghi chú | Notes | ノート |  |  |
| `settingsPrefsNotesLead` | settings | (nhóm: settings) | Cách trình soạn thảo hoạt động. Lưu theo tài khoản, đổi ngoại tuyến vẫn được. | How the editor works. Saved per account; changing it offline still works. | エディタの動作を設定します。アカウントごとに保存され、オフラインでも変更できます。 |  |  |
| `settingsPrefsNotesTryHead` | settings | (nhóm: settings) | Thử ngay | Try it now | 今すぐ試す |  |  |
| `settingsPrefsNotesTryHint` | settings | (nhóm: settings) | Gõ [] hoặc [x] ở đầu dòng để thử | Type [] or [x] at the start of a line to try | 行頭に [] または [x] と入力して試してください |  |  |
| `settingsPrefsNotesTryFallback` | settings | (nhóm: settings) | [] Gửi báo giá<br>[x] Đặt phòng họp<br>Ghi chú thường | [] Send the quote<br>[x] Book the meeting room<br>A regular note | [] 見積もりを送る<br>[x] 会議室を予約<br>通常のノート |  |  |
| `settingsPrefsNotesSizeHead` | settings | (nhóm: settings) | Cỡ chữ trong trình soạn thảo | Text size in the editor | エディタの文字サイズ |  |  |
| `settingsPrefsNotesSizeNote` | settings | (nhóm: settings) | Chỉ đổi chữ trong ghi chú. Cỡ chữ cả app chỉnh ở Cỡ chữ và trợ năng. | Only changes text inside notes. The app-wide text size is set in Text size and accessibility. | ノート内の文字だけが変わります。アプリ全体の文字サイズは「文字サイズとアクセシビリティ」で設定します。 |  |  |
| `settingsPrefsNotesLineHead` | settings | (nhóm: settings) | Giãn dòng | Line spacing | 行間 |  |  |
| `settingsPrefsNotesAutoChecklist` | settings | (nhóm: settings) | Gõ [] tự thành checklist | Typing [] becomes a checklist | [] と入力するとチェックリストに |  |  |
| `settingsPrefsNotesAutoChecklistHint` | settings | (nhóm: settings) | Dòng bắt đầu bằng [] hoặc [x] thành việc cần làm. | A line that starts with [] or [x] becomes a to-do. | [] または [x] で始まる行がToDoになります。 |  |  |
| `settingsPrefsNotesSpell` | settings | (nhóm: settings) | Kiểm tra chính tả | Spell check | スペルチェック |  |  |
| `settingsPrefsNotesSpellHint` | settings | (nhóm: settings) | Gạch chân từ sai khi bạn gõ. | Underlines misspelled words as you type. | 入力中に誤った単語に下線を引きます。 |  |  |
| `settingsPrefsNotesOpenLast` | settings | (nhóm: settings) | Mở lại ghi chú đang sửa dở | Reopen the note you were editing | 編集中のノートを再度開く |  |  |
| `settingsPrefsNotesOpenLastHint` | settings | (nhóm: settings) | Khi vào app, quay lại đúng ghi chú bạn đang sửa. | When you open the app, go back to the note you were editing. | アプリを開いたとき、編集中だったノートに戻ります。 |  |  |
| `settingsPrefsNotesFolderHead` | settings | (nhóm: settings) | Thư mục mặc định cho ghi chú mới | Default folder for new notes | 新しいノートの既定のフォルダ |  |  |
| `settingsPrefsNotesFolderNone` | settings | (nhóm: settings) | Không có | None | なし |  |  |
| `settingsPrefsGestTitle` | settings | (nhóm: settings) | Cử chỉ và phản hồi | Gestures and feedback | ジェスチャーとフィードバック |  |  |
| `settingsPrefsGestLead` | settings | (nhóm: settings) | Cử chỉ là tùy chọn trợ giúp, không phải cách duy nhất: mọi việc vẫn làm được bằng menu. Chỉ lưu trên máy này. | Gestures are an optional help, not the only way: everything can still be done from the menu. Saved on this device only. | ジェスチャーは補助的な選択肢であり、唯一の方法ではありません。すべての操作はメニューからも行えます。この端末にのみ保存されます。 |  |  |
| `settingsPrefsGestViewerNote` | settings | (nhóm: settings) | Bạn đang là Người xem hoặc Người bình luận: cử chỉ Xóa và Chuyển thư mục bị khóa vì đây là ghi chú chung. Ghim vẫn dùng được và chỉ lưu riêng cho bạn. | You are a Viewer or Commenter: the Delete and Move to folder gestures are locked because this is a shared note. Pin still works and is saved just for you. | あなたは閲覧者またはコメント可のため、共有ノートの「削除」と「フォルダへ移動」のジェスチャーはロックされています。ピン留めは使え、あなただけに保存されます。 |  |  |
| `settingsPrefsGestSwipeLeft` | settings | (nhóm: settings) | Vuốt trái trên ghi chú | Swipe left on a note | ノートを左にスワイプ |  |  |
| `settingsPrefsGestSwipeRight` | settings | (nhóm: settings) | Vuốt phải trên ghi chú | Swipe right on a note | ノートを右にスワイプ |  |  |
| `settingsPrefsGestLong` | settings | (nhóm: settings) | Nhấn giữ một ghi chú | Long-press a note | ノートを長押し |  |  |
| `settingsPrefsGestFab` | settings | (nhóm: settings) | Nút + chạm một lần | Tap the + button once | ＋ボタンを1回タップ |  |  |
| `settingsPrefsGestUndo` | settings | (nhóm: settings) | Xóa luôn có Hoàn tác — không tắt được. | Delete always has Undo — it can't be turned off. | 削除には常に「元に戻す」があり、オフにできません。 |  |  |
| `settingsPrefsGestFeedbackHead` | settings | (nhóm: settings) | Rung và âm thanh | Haptics and sound | 触覚とサウンド |  |  |
| `settingsPrefsGestHaptics` | settings | (nhóm: settings) | Rung phản hồi | Haptic feedback | 触覚フィードバック |  |  |
| `settingsPrefsGestHapticsHint` | settings | (nhóm: settings) | Rung nhẹ khi vuốt chạm ngưỡng, khi xong việc và khi xóa. | A light tap when a swipe hits its threshold, when a task is done and when deleting. | スワイプがしきい値に達したとき、タスク完了時、削除時に軽く振動します。 |  |  |
| `settingsPrefsGestHapticsTry` | settings | (nhóm: settings) | Thử rung | Try haptics | 振動を試す |  |  |
| `settingsPrefsGestSounds` | settings | (nhóm: settings) | Âm thanh thao tác | Action sounds | 操作音 |  |  |
| `settingsPrefsGestSoundsHint` | settings | (nhóm: settings) | Tiếng “tích” rất nhỏ khi vuốt, xong và xóa. Tôn trọng chế độ im lặng của máy. | A very quiet “tick” on swipe, done and delete. Respects the device's silent mode. | スワイプ、完了、削除時にごく小さな「カチッ」という音が鳴ります。端末のサイレントモードに従います。 |  |  |
| `settingsPrefsGestLocked` | settings | (nhóm: settings) | Bị khóa theo vai trò | Locked by role | ロールによりロック |  |  |
| `settingsPrefsGestReset` | settings | (nhóm: settings) | Đặt lại cử chỉ về mặc định | Reset gestures to defaults | ジェスチャーを既定に戻す |  |  |
| `settingsPrefsKeysTitle` | settings | (nhóm: settings) | Phím tắt iPad | iPad shortcuts | iPadのショートカット |  |  |
| `settingsPrefsKeysLead` | settings | (nhóm: settings) | Dành cho iPad có bàn phím rời. Giữ phím ⌘ trong app để hệ điều hành hiện danh sách này bằng ngôn ngữ đang chọn. | For iPads with an external keyboard. Hold the ⌘ key in the app and the system shows this list in the selected language. | 外付けキーボード付きのiPad向けです。アプリで⌘キーを長押しすると、OSが選択した言語でこの一覧を表示します。 |  |  |
| `settingsPrefsKeysTryHead` | settings | (nhóm: settings) | Thử phím tắt | Try shortcuts | ショートカットを試す |  |  |
| `settingsPrefsKeysTryHint` | settings | (nhóm: settings) | Nhấn tổ hợp phím trên bàn phím (⌘ hoặc Ctrl), hoặc chạm bàn phím ảo bên dưới. | Press a key combination on the keyboard (⌘ or Ctrl), or tap the on-screen keyboard below. | キーボードでキーの組み合わせ（⌘またはCtrl）を押すか、下の画面上のキーボードをタップしてください。 |  |  |
| `settingsPrefsKeysNeedMeta` | settings | (nhóm: settings) | Cần giữ ⌘ cùng phím này | You need to hold ⌘ with this key | このキーには⌘も同時に押す必要があります |  |  |
| `settingsPrefsKeysNone` | settings | (nhóm: settings) | Chưa có phím tắt này | This shortcut doesn't exist | このショートカットはありません |  |  |
| `settingsPrefsKeysNoPerm` | settings | (nhóm: settings) | Không có gì chạy: bạn chỉ có quyền xem hoặc bình luận | Nothing runs: you can only view or comment | 何も実行されません。閲覧またはコメントのみの権限です |  |  |
| `settingsPrefsKeysOffline` | settings | (nhóm: settings) | Ngoại tuyến — phím tắt vẫn chạy với mọi thao tác hỗ trợ ngoại tuyến | Offline — shortcuts still run for every action that supports offline | オフライン — オフライン対応の操作では、ショートカットが引き続き動作します |  |  |
| `settingsPrefsExportTitle` | settings | (nhóm: settings) | Xuất dữ liệu | Export data | データをエクスポート |  |  |
| `settingsPrefsExportNoPermTitle` | settings | (nhóm: settings) | Chỉ Chủ sở hữu mới xuất được dữ liệu | Only the Owner can export data | データをエクスポートできるのはオーナーだけです |  |  |
| `settingsPrefsExportBack` | settings | (nhóm: settings) | Quay lại Cài đặt | Back to Settings | 設定に戻る |  |  |
| `settingsPrefsExportIncludeHead` | settings | (nhóm: settings) | Bao gồm | Includes | 含まれるもの |  |  |
| `settingsPrefsExportNotes` | settings | (nhóm: settings) | Ghi chú | Notes | ノート |  |  |
| `settingsPrefsExportEvents` | settings | (nhóm: settings) | Sự kiện | Events | 予定 |  |  |
| `settingsPrefsExportAttach` | settings | (nhóm: settings) | Bình luận và tệp đính kèm chưa đưa vào bản xuất này | Comments and attachments aren't in this export yet | コメントと添付ファイルはこのエクスポートにまだ含まれません |  |  |
| `settingsPrefsExportFormatHead` | settings | (nhóm: settings) | Định dạng | Format | 形式 |  |  |
| `settingsPrefsExportReadable` | settings | (nhóm: settings) | Dễ đọc (khuyên dùng) | Easy to read (recommended) | 読みやすい形式（おすすめ） |  |  |
| `settingsPrefsExportReadableHint` | settings | (nhóm: settings) | Ghi chú dạng Markdown, lịch dạng .ics — mở được bằng mọi app. | Notes as Markdown, calendar as .ics — opens in any app. | ノートはMarkdown、カレンダーは.ics — どのアプリでも開けます。 |  |  |
| `settingsPrefsExportJson` | settings | (nhóm: settings) | Dữ liệu thô (JSON) | Raw data (JSON) | 生データ（JSON） |  |  |
| `settingsPrefsExportJsonHint` | settings | (nhóm: settings) | Dành cho người muốn chuyển sang dịch vụ khác. | For people who want to move to another service. | 別のサービスへ移行したい人向けです。 |  |  |
| `settingsPrefsExportBoth` | settings | (nhóm: settings) | Cả hai | Both | 両方 |  |  |
| `settingsPrefsExportBothHint` | settings | (nhóm: settings) | Tệp lớn hơn. | Larger file. | ファイルが大きくなります。 |  |  |
| `settingsPrefsExportLocked` | settings | (nhóm: settings) | Ghi chú đang khóa và ẩn xem trước sẽ không được đưa nội dung vào tệp. | Locked notes with hidden previews won't have their content put in the file. | ロックされ、プレビューが非表示のノートは、内容がファイルに含まれません。 |  |  |
| `settingsPrefsExportLog` | settings | (nhóm: settings) | Bạn chỉ nhận dữ liệu của không gian bạn làm chủ. | You only receive data from workspaces you own. | 受け取れるのは、あなたがオーナーのワークスペースのデータだけです。 |  |  |
| `settingsPrefsExportCreate` | settings | (nhóm: settings) | Tạo tệp xuất | Create export file | エクスポートファイルを作成 |  |  |
| `settingsPrefsExportOffline` | settings | (nhóm: settings) | Ngoại tuyến — cần có mạng để tạo tệp xuất | Offline — you need a connection to create the export file | オフライン — エクスポートファイルの作成にはネットワーク接続が必要です |  |  |
| `settingsPrefsExportRunning` | settings | (nhóm: settings) | Đang tạo tệp… | Creating the file… | ファイルを作成中… |  |  |
| `settingsPrefsExportDoneTitle` | settings | (nhóm: settings) | Tệp xuất đã sẵn sàng | Your export file is ready | エクスポートファイルの準備ができました |  |  |
| `settingsPrefsExportShare` | settings | (nhóm: settings) | Lưu hoặc chia sẻ | Save or share | 保存または共有 |  |  |
| `settingsPrefsExportAgain` | settings | (nhóm: settings) | Xuất lại | Export again | もう一度エクスポート |  |  |
| `settingsPrefsExportKeep` | settings | (nhóm: settings) | Tệp chỉ nằm trên máy bạn. Hãy cất ở nơi an toàn: trong đó có nội dung của cả team. | The file only lives on your device. Keep it somewhere safe: it contains the whole team's content. | ファイルはあなたの端末にのみ保存されます。安全な場所に保管してください。チーム全体の内容が含まれています。 |  |  |
| `settingsPrefsExportError` | settings | (nhóm: settings) | Tạo tệp bị gián đoạn. Chưa có dữ liệu nào bị đổi, hãy thử lại. | Creating the file was interrupted. No data was changed, please try again. | ファイルの作成が中断されました。データは変更されていません。もう一度お試しください。 |  |  |
| `settingsPrefsExportRetry` | settings | (nhóm: settings) | Thử lại | Try again | 再試行 |  |  |
| `settingsPrefsExportShared` | settings | (nhóm: settings) | Đã lưu hoặc chia sẻ tệp | File saved or shared | ファイルを保存または共有しました |  |  |
| `settingsPrefsExportNotShared` | settings | (nhóm: settings) | Chưa lưu tệp | File not saved | ファイルは保存されていません |  |  |
| `settingsPrefsExportUnavailable` | settings | (nhóm: settings) | Chưa chia sẻ được tệp ở bản này. | Sharing the file isn't available in this version. | このバージョンではファイルの共有は利用できません。 |  |  |
| `settingsPrefsExportNothing` | settings | (nhóm: settings) | Hãy chọn ít nhất một mục để xuất | Choose at least one item to export | エクスポートする項目を1つ以上選んでください |  |  |
| `settingsPrefsLineCompact` | settings | (nhóm: settings) | Gọn | Compact | コンパクト |  |  |
| `settingsPrefsLineComfortable` | settings | (nhóm: settings) | Vừa | Comfortable | 標準 |  |  |
| `settingsPrefsLineSpacious` | settings | (nhóm: settings) | Thoáng | Spacious | ゆったり |  |  |
| `settingsPrefsSwipeTrash` | settings | (nhóm: settings) | Xóa | Delete | 削除 |  |  |
| `settingsPrefsSwipePin` | settings | (nhóm: settings) | Ghim / bỏ ghim | Pin / unpin | ピン留め / 解除 |  |  |
| `settingsPrefsSwipeMove` | settings | (nhóm: settings) | Chuyển thư mục | Move to folder | フォルダへ移動 |  |  |
| `settingsPrefsSwipeNone` | settings | (nhóm: settings) | Giữ nguyên | Do nothing | 何もしない |  |  |
| `settingsPrefsLongSelect` | settings | (nhóm: settings) | Chọn nhiều | Select multiple | 複数選択 |  |  |
| `settingsPrefsLongMenu` | settings | (nhóm: settings) | Mở menu | Open menu | メニューを開く |  |  |
| `settingsPrefsLongPreview` | settings | (nhóm: settings) | Xem nhanh | Quick look | クイックルック |  |  |
| `settingsPrefsFabNote` | settings | (nhóm: settings) | Ghi chú mới | New note | 新規ノート |  |  |
| `settingsPrefsFabChecklist` | settings | (nhóm: settings) | Danh sách việc | Checklist | チェックリスト |  |  |
| `settingsPrefsFabEvent` | settings | (nhóm: settings) | Sự kiện mới | New event | 新規予定 |  |  |
| `settingsPrefsFabQuick` | settings | (nhóm: settings) | Ghi nhanh | Quick note | クイックメモ |  |  |
| `settingsPrefsGroupNotes` | settings | (nhóm: settings) | Ghi chú | Notes | ノート |  |  |
| `settingsPrefsGroupCalendar` | settings | (nhóm: settings) | Lịch | Calendar | カレンダー |  |  |
| `settingsPrefsGroupEditing` | settings | (nhóm: settings) | Khi soạn ghi chú | While writing a note | ノート編集中 |  |  |
| `settingsPrefsGroupGeneral` | settings | (nhóm: settings) | Chung | General | 一般 |  |  |
| `settingsPrefsShortcutNameNew` | settings | (nhóm: settings) | Tạo ghi chú | Create note | ノートを作成 |  |  |
| `settingsPrefsShortcutResultNew` | settings | (nhóm: settings) | Đã tạo ghi chú mới | New note created | 新しいノートを作成しました |  |  |
| `settingsPrefsShortcutNameQuick` | settings | (nhóm: settings) | Ghi chú nhanh | Quick note | クイックメモ |  |  |
| `settingsPrefsShortcutResultQuick` | settings | (nhóm: settings) | Mở ghi chú nhanh | Opened quick note | クイックメモを開きました |  |  |
| `settingsPrefsShortcutNameSearch` | settings | (nhóm: settings) | Tìm kiếm | Search | 検索 |  |  |
| `settingsPrefsShortcutResultSearch` | settings | (nhóm: settings) | Mở tìm kiếm | Opened search | 検索を開きました |  |  |
| `settingsPrefsShortcutNameToday` | settings | (nhóm: settings) | Tới hôm nay | Go to today | 今日へ移動 |  |  |
| `settingsPrefsShortcutResultToday` | settings | (nhóm: settings) | Về hôm nay | Back to today | 今日に戻りました |  |  |
| `settingsPrefsShortcutNamePrev` | settings | (nhóm: settings) | Ngày hoặc tuần trước | Previous day or week | 前の日または週 |  |  |
| `settingsPrefsShortcutResultPrev` | settings | (nhóm: settings) | Lùi một ngày hoặc tuần | Moved back a day or week | 1日または1週間戻りました |  |  |
| `settingsPrefsShortcutNameNext` | settings | (nhóm: settings) | Ngày hoặc tuần sau | Next day or week | 次の日または週 |  |  |
| `settingsPrefsShortcutResultNext` | settings | (nhóm: settings) | Tiến một ngày hoặc tuần | Moved forward a day or week | 1日または1週間進みました |  |  |
| `settingsPrefsShortcutNameViewDay` | settings | (nhóm: settings) | Xem theo ngày | Day view | 日表示 |  |  |
| `settingsPrefsShortcutResultViewDay` | settings | (nhóm: settings) | Chuyển sang xem theo ngày | Switched to day view | 日表示に切り替えました |  |  |
| `settingsPrefsShortcutNameViewWeek` | settings | (nhóm: settings) | Xem theo tuần | Week view | 週表示 |  |  |
| `settingsPrefsShortcutResultViewWeek` | settings | (nhóm: settings) | Chuyển sang xem theo tuần | Switched to week view | 週表示に切り替えました |  |  |
| `settingsPrefsShortcutNameViewMonth` | settings | (nhóm: settings) | Xem theo tháng | Month view | 月表示 |  |  |
| `settingsPrefsShortcutResultViewMonth` | settings | (nhóm: settings) | Chuyển sang xem theo tháng | Switched to month view | 月表示に切り替えました |  |  |
| `settingsPrefsShortcutNameNewEvent` | settings | (nhóm: settings) | Tạo sự kiện | Create event | 予定を作成 |  |  |
| `settingsPrefsShortcutResultNewEvent` | settings | (nhóm: settings) | Mở tạo sự kiện | Opened new event | 新規予定を開きました |  |  |
| `settingsPrefsShortcutNameBold` | settings | (nhóm: settings) | Chữ đậm | Bold | 太字 |  |  |
| `settingsPrefsShortcutResultBold` | settings | (nhóm: settings) | Đã bật chữ đậm | Bold turned on | 太字をオンにしました |  |  |
| `settingsPrefsShortcutNameItalic` | settings | (nhóm: settings) | Chữ nghiêng | Italic | 斜体 |  |  |
| `settingsPrefsShortcutResultItalic` | settings | (nhóm: settings) | Đã bật chữ nghiêng | Italic turned on | 斜体をオンにしました |  |  |
| `settingsPrefsShortcutNameUnderline` | settings | (nhóm: settings) | Gạch chân | Underline | 下線 |  |  |
| `settingsPrefsShortcutResultUnderline` | settings | (nhóm: settings) | Đã bật gạch chân | Underline turned on | 下線をオンにしました |  |  |
| `settingsPrefsShortcutNameUndo` | settings | (nhóm: settings) | Hoàn tác | Undo | 元に戻す |  |  |
| `settingsPrefsShortcutResultUndo` | settings | (nhóm: settings) | Đã hoàn tác | Undone | 元に戻しました |  |  |
| `settingsPrefsShortcutNameRedo` | settings | (nhóm: settings) | Làm lại | Redo | やり直し |  |  |
| `settingsPrefsShortcutResultRedo` | settings | (nhóm: settings) | Đã làm lại | Redone | やり直しました |  |  |
| `settingsPrefsShortcutNameSettings` | settings | (nhóm: settings) | Mở Cài đặt | Open Settings | 設定を開く |  |  |
| `settingsPrefsShortcutResultSettings` | settings | (nhóm: settings) | Mở Cài đặt | Opened Settings | 設定を開きました |  |  |
| `settingsPrefsShortcutNameBack` | settings | (nhóm: settings) | Quay lại | Back | 戻る |  |  |
| `settingsPrefsShortcutResultBack` | settings | (nhóm: settings) | Quay lại màn trước | Went back to the previous screen | 前の画面に戻りました |  |  |
| `settingsPrefsExportWorkspaceFallback` | settings | (nhóm: settings) | Không gian | Workspace | ワークスペース |  |  |
| `releaseNote010Item1` | release | (nhóm: release) | Lịch ngày, tuần, tháng và danh sách; sự kiện lặp lại, kéo trên lưới để tạo hoặc dời giờ. | Day, week, month and list calendars; repeating events, and drag on the grid to create or move. | 日・週・月・リストのカレンダー。繰り返し予定に対応し、グリッドをドラッグして作成や移動ができます。 |  |  |
| `releaseNote010Item2` | release | (nhóm: release) | Ghi chú có định dạng chữ, bảng và danh sách việc có hạn. | Notes with text styles, tables and checklists with due dates. | 文字の装飾、表、期限付きのチェックリストが使えるノート。 |  |  |
| `releaseNote010Item3` | release | (nhóm: release) | Sắp xếp bằng thư mục, thẻ và ghim; tìm được cả khi gõ không dấu; có thùng rác. | Organise with folders, tags and pins; search matches even without accents; there is a trash. | フォルダ、タグ、ピン留めで整理。声調記号なしでも検索でき、ゴミ箱もあります。 |  |  |
| `releaseNote010Item4` | release | (nhóm: release) | Nhận thông báo nhắc sự kiện và việc ngay trên máy. | Get event and task reminders as notifications on your device. | 予定とタスクのリマインダーを端末の通知でお知らせします。 |  |  |
| `releaseNote010Item5` | release | (nhóm: release) | Khóa ứng dụng hoặc từng ghi chú, và xuất ghi chú ra tệp. | Lock the app or single notes, and export a note to a file. | アプリやノートごとのロックと、ノートのファイル書き出し。 |  |  |
| `releaseNote010Item6` | release | (nhóm: release) | Dùng được khi không có mạng: dữ liệu lưu ngay trên máy. | Works offline: your data is stored on your device. | オフラインで使えます。データは端末に保存されます。 |  |  |
| `releaseNote010Item7` | release | (nhóm: release) | Có tiếng Việt, tiếng Anh, tiếng Nhật; giao diện sáng, tối và chữ lớn. | Vietnamese, English and Japanese; light and dark themes and larger text. | ベトナム語・英語・日本語に対応。ライトとダークのテーマ、大きな文字も選べます。 |  |  |
| `settingsLockTimeoutImmediately` | settings | (nhóm: settings) | Ngay lập tức | Immediately | すぐに |  |  |
| `settingsLockTimeoutOneMinute` | settings | (nhóm: settings) | Sau 1 phút | After 1 minute | 1分後 |  |  |
| `settingsLockTimeoutFiveMinutes` | settings | (nhóm: settings) | Sau 5 phút | After 5 minutes | 5分後 |  |  |
| `settingsLockTimeoutFifteenMinutes` | settings | (nhóm: settings) | Sau 15 phút | After 15 minutes | 15分後 |  |  |
| `wsAdminBack` | ws | (nhóm: ws) | Quay lại | Back | 戻る |  |  |
| `wsAdminNeedNet` | ws | (nhóm: ws) | Cần có mạng để thực hiện thao tác này | You need a connection to do this | この操作にはネットワーク接続が必要です |  |  |
| `wsAdminUnavailable` | ws | (nhóm: ws) | Tính năng này chưa khả dụng ở bản này | This feature isn't available in this version | この機能はこのバージョンでは利用できません |  |  |
| `wsAdminCancel` | ws | (nhóm: ws) | Hủy | Cancel | キャンセル |  |  |
| `wsAdminSettingsTitle` | ws | (nhóm: ws) | Cài đặt không gian làm việc | Workspace settings | ワークスペースの設定 |  |  |
| `wsAdminOfflineSettings` | ws | (nhóm: ws) | Ngoại tuyến — chưa thể đổi tên hay màu | Offline — the name and color can't be changed yet | オフライン — 名前と色はまだ変更できません |  |  |
| `wsAdminNameLabel` | ws | (nhóm: ws) | Tên không gian làm việc | Workspace name | ワークスペース名 |  |  |
| `wsAdminColorLabel` | ws | (nhóm: ws) | Màu | Color | 色 |  |  |
| `wsAdminOnlyAdminEdits` | ws | (nhóm: ws) | Chỉ Chủ sở hữu và Quản trị viên đổi được tên và màu. | Only the Owner and Admins can change the name and color. | 名前と色を変更できるのは、オーナーと管理者だけです。 |  |  |
| `wsAdminSave` | ws | (nhóm: ws) | Lưu thay đổi | Save changes | 変更を保存 |  |  |
| `wsAdminSaved` | ws | (nhóm: ws) | Đã lưu | Saved | 保存しました |  |  |
| `wsAdminPeople` | ws | (nhóm: ws) | Mọi người | People | メンバー関連 |  |  |
| `wsAdminMembers` | ws | (nhóm: ws) | Thành viên | Members | メンバー |  |  |
| `wsAdminInviteLinks` | ws | (nhóm: ws) | Liên kết mời | Invite links | 招待リンク |  |  |
| `wsAdminInviteLinksSub` | ws | (nhóm: ws) | Hạn dùng, thu hồi | Expiry, revoking | 有効期限、取り消し |  |  |
| `wsAdminRolesRow` | ws | (nhóm: ws) | Vai trò và quyền | Roles and permissions | ロールと権限 |  |  |
| `wsAdminRolesSub` | ws | (nhóm: ws) | Ai làm được gì | Who can do what | 誰が何をできるか |  |  |
| `wsAdminData` | ws | (nhóm: ws) | Dữ liệu | Data | データ |  |  |
| `wsAdminExport` | ws | (nhóm: ws) | Xuất dữ liệu | Export data | データをエクスポート |  |  |
| `wsAdminExportSub` | ws | (nhóm: ws) | Tải bản sao ghi chú | Download a copy of the notes | ノートのコピーをダウンロード |  |  |
| `wsAdminLeaveMemberSub` | ws | (nhóm: ws) | Rời khỏi không gian này | Leave this workspace | このワークスペースから退出 |  |  |
| `wsAdminOwnership` | ws | (nhóm: ws) | Quyền sở hữu | Ownership | オーナー権限 |  |  |
| `wsAdminTransfer` | ws | (nhóm: ws) | Chuyển quyền chủ sở hữu | Transfer ownership | オーナー権限を移譲 |  |  |
| `wsAdminTransferSub` | ws | (nhóm: ws) | Bạn trở thành Quản trị viên | You become an Admin | あなたは管理者になります |  |  |
| `wsAdminLeave` | ws | (nhóm: ws) | Rời khỏi | Leave | 退出 |  |  |
| `wsAdminLeaveSub` | ws | (nhóm: ws) | Cần chuyển quyền trước | Transfer ownership first | 先にオーナー権限を移譲してください |  |  |
| `wsAdminDeleteWs` | ws | (nhóm: ws) | Xóa không gian làm việc | Delete workspace | ワークスペースを削除 |  |  |
| `wsAdminDeleteSub` | ws | (nhóm: ws) | Cần gõ tên để xác nhận | Type the name to confirm | 確認のため名前を入力 |  |  |
| `wsAdminNoOwnerRows` | ws | (nhóm: ws) | Bạn không có mục chuyển quyền hay xóa vì chỉ Chủ sở hữu mới có. | You don't see the transfer or delete options because only the Owner has them. | 移譲と削除の項目はオーナーだけが持つため、表示されません。 |  |  |
| `wsAdminNoOwnerTitle` | ws | (nhóm: ws) | Không gian này đang gặp lỗi quyền sở hữu | This workspace has an ownership error | このワークスペースにはオーナー権限のエラーがあります |  |  |
| `wsAdminNoOwnerText` | ws | (nhóm: ws) | Không tìm thấy chủ sở hữu của không gian này. Đây là lỗi bất thường, không phải trạng thái bình thường của app. Bạn vẫn xem được nội dung theo quyền hiện có. Hãy liên hệ hỗ trợ để được khôi phục; app không cho phép tự nhận quyền chủ sở hữu. | We couldn't find an owner for this workspace. This is an unusual error, not a normal state of the app. You can still view the content with your current permissions. Contact support to have it restored; the app doesn't allow claiming ownership yourself. | このワークスペースのオーナーが見つかりません。これは通常の状態ではなく、異常なエラーです。現在の権限で内容は引き続き閲覧できます。復旧にはサポートに連絡してください。アプリでは自分でオーナー権限を取得することはできません。 |  |  |
| `wsAdminContactSupport` | ws | (nhóm: ws) | Liên hệ hỗ trợ | Contact support | サポートに連絡 |  |  |
| `wsAdminViewMembersReadOnly` | ws | (nhóm: ws) | Xem thành viên (chỉ đọc) | View members (read-only) | メンバーを見る（閲覧のみ） |  |  |
| `wsAdminSwitchWs` | ws | (nhóm: ws) | Chuyển không gian làm việc | Switch workspace | ワークスペースを切り替え |  |  |
| `wsAdminLoadErrorTitle` | ws | (nhóm: ws) | Chưa tải được không gian | Couldn't load the workspace | ワークスペースを読み込めませんでした |  |  |
| `wsAdminRolesTitle` | ws | (nhóm: ws) | Vai trò và quyền | Roles and permissions | ロールと権限 |  |  |
| `wsAdminRolesIntro` | ws | (nhóm: ws) | Chạm một vai trò để xem họ làm được gì. Vai trò cao có đủ quyền của vai trò thấp. | Tap a role to see what they can do. Higher roles have all the permissions of lower roles. | ロールをタップすると、できることを確認できます。上位のロールは下位のロールの権限をすべて持ちます。 |  |  |
| `wsAdminYes` | ws | (nhóm: ws) | Có | Yes | あり |  |  |
| `wsAdminConditional` | ws | (nhóm: ws) | Có điều kiện | Conditional | 条件付き |  |  |
| `wsAdminNo` | ws | (nhóm: ws) | Không | No | なし |  |  |
| `wsAdminLegend` | ws | (nhóm: ws) | Có · Có điều kiện (chạm dòng để xem) · Không | Yes · Conditional (tap the row to see) · No | あり · 条件付き（行をタップして確認） · なし |  |  |
| `wsAdminMemberTitle` | ws | (nhóm: ws) | Thành viên | Member | メンバー |  |  |
| `wsAdminRoleSection` | ws | (nhóm: ws) | Vai trò | Role | ロール |  |  |
| `wsAdminChangeRole` | ws | (nhóm: ws) | Đổi vai trò | Change role | ロールを変更 |  |  |
| `wsAdminDangerZone` | ws | (nhóm: ws) | Vùng cần cẩn thận | Be careful | 注意が必要な操作 |  |  |
| `wsAdminKeepNotes` | ws | (nhóm: ws) | Ghi chú họ đã tạo vẫn ở lại cho team. | The notes they created stay with the team. | 作成したノートはチームに残ります。 |  |  |
| `wsAdminRemoveMember` | ws | (nhóm: ws) | Xóa thành viên | Remove member | メンバーを削除 |  |  |
| `wsAdminMine` | ws | (nhóm: ws) | Của bạn | Yours | あなたの |  |  |
| `wsAdminUndo` | ws | (nhóm: ws) | Hoàn tác | Undo | 元に戻す |  |  |
| `wsAdminOfflineMember` | ws | (nhóm: ws) | Cần có mạng — đổi vai trò và xóa là thay đổi quyền | You need a connection — changing a role or removing someone changes permissions | ネットワーク接続が必要です — ロールの変更と削除は権限の変更です |  |  |
| `wsAdminMemberGone` | ws | (nhóm: ws) | Thành viên này không còn trong không gian làm việc | This member is no longer in the workspace | このメンバーはもうワークスペースにいません |  |  |
| `wsAdminLastOwnerCannot` | ws | (nhóm: ws) | Chủ sở hữu không xóa được qua đây. Dùng “Chuyển quyền chủ sở hữu”. | The Owner can't be removed here. Use “Transfer ownership”. | オーナーはここでは削除できません。「オーナー権限を移譲」を使ってください。 |  |  |
| `wsAdminYouCannotChangeSelf` | ws | (nhóm: ws) | Bạn không thể đổi vai trò của chính mình | You can't change your own role | 自分のロールは変更できません |  |  |
| `wsAdminSwitcherTitle` | ws | (nhóm: ws) | Chuyển không gian làm việc | Switch workspace | ワークスペースを切り替え |  |  |
| `wsAdminSwitcherOffline` | ws | (nhóm: ws) | Ngoại tuyến — chỉ mở được mục đã tải trước | Offline — only items loaded earlier can be opened | オフライン — 事前に読み込んだ項目のみ開けます |  |  |
| `wsAdminSingle` | ws | (nhóm: ws) | Bạn mới ở một nơi. Tạo thêm hoặc tham gia bằng lời mời. | You're in just one place. Create another or join with an invite. | 参加しているのは1か所だけです。新しく作成するか、招待で参加してください。 |  |  |
| `wsAdminCreate` | ws | (nhóm: ws) | Tạo mới | Create new | 新規作成 |  |  |
| `wsAdminHaveInvite` | ws | (nhóm: ws) | Có lời mời | I have an invite | 招待を持っている |  |  |
| `wsAdminCurrent` | ws | (nhóm: ws) | Đang mở | Open | 開いています |  |  |
| `membersPageTitle` | members | (nhóm: members) | Thành viên | Members | メンバー |  |  |
| `membersPageBack` | members | (nhóm: members) | Quay lại | Back | 戻る |  |  |
| `membersPageRolesTooltip` | members | (nhóm: members) | Vai trò và quyền | Roles and permissions | ロールと権限 |  |  |
| `membersPageOfflineBanner` | members | (nhóm: members) | Ngoại tuyến — đây là bản đã tải gần nhất, có thể đã cũ | Offline — this is the last loaded copy and may be out of date | オフライン — 最後に読み込んだ内容で、古い可能性があります |  |  |
| `membersPageSearchHint` | members | (nhóm: members) | Tìm tên hoặc email | Search by name or email | 名前またはメールで検索 |  |  |
| `membersPageSearchHintName` | members | (nhóm: members) | Tìm tên | Search by name | 名前で検索 |  |  |
| `membersPageAll` | members | (nhóm: members) | Tất cả | All | すべて |  |  |
| `membersPagePending` | members | (nhóm: members) | Đang chờ phản hồi | Awaiting response | 返信待ち |  |  |
| `membersPageMe` | members | (nhóm: members) | Bạn | You | あなた |  |  |
| `membersPageInvite` | members | (nhóm: members) | Mời | Invite | 招待 |  |  |
| `membersPageNeedNet` | members | (nhóm: members) | Cần có mạng để thực hiện thao tác này | You need a connection to do this | この操作にはネットワーク接続が必要です |  |  |
| `membersPageNoResultTitle` | members | (nhóm: members) | Không tìm thấy ai | No one found | 該当する人がいません |  |  |
| `membersPageNoResultText` | members | (nhóm: members) | Thử tên khác hoặc bỏ lọc vai trò. | Try another name or clear the role filter. | 別の名前を試すか、ロールの絞り込みを解除してください。 |  |  |
| `membersPageAloneTitle` | members | (nhóm: members) | Mới có mình bạn | It's just you so far | まだあなただけです |  |  |
| `membersPageAloneSoloText` | members | (nhóm: members) | Không gian này chỉ dành cho bạn. Để làm việc cùng người khác, hãy dùng không gian chung (cần đăng nhập). | This space is just for you. To work with others, use a shared workspace (sign-in required). | このスペースはあなた専用です。ほかの人と使うには、共有ワークスペースを利用してください（ログインが必要です）。 |  |  |
| `membersPageAloneText` | members | (nhóm: members) | Mời đồng đội để cùng xem và sửa ghi chú. | Invite teammates to view and edit notes together. | チームメイトを招待して、一緒にノートを閲覧・編集しましょう。 |  |  |
| `membersPageErrorTitle` | members | (nhóm: members) | Chưa tải được thành viên | Couldn't load members | メンバーを読み込めませんでした |  |  |
| `membersPageRetry` | members | (nhóm: members) | Thử lại | Try again | 再試行 |  |  |
| `membersPageLoading` | members | (nhóm: members) | Đang tải thành viên | Loading members | メンバーを読み込み中 |  |  |
| `membersPageCancel` | members | (nhóm: members) | Hủy | Cancel | キャンセル |  |  |
| `membersPageSaveRole` | members | (nhóm: members) | Lưu vai trò | Save role | ロールを保存 |  |  |
| `membersPageUndo` | members | (nhóm: members) | Hoàn tác | Undo | 元に戻す |  |  |
| `membersPageLockOwner` | members | (nhóm: members) | Chỉ chuyển được bằng “Chuyển quyền chủ sở hữu” | Can only be transferred with “Transfer ownership” | 「オーナー権限を移譲」でのみ移譲できます |  |  |
| `membersPageLockAdmin` | members | (nhóm: members) | Chỉ Chủ sở hữu mới cấp Quản trị viên | Only the Owner can grant Admin | 管理者を付与できるのはオーナーだけです |  |  |
| `membersPageCapView` | members | (nhóm: members) | Xem | View | 閲覧 |  |  |
| `membersPageCapComment` | members | (nhóm: members) | Bình luận | Comment | コメント |  |  |
| `membersPageCapEdit` | members | (nhóm: members) | Sửa nội dung | Edit content | 内容を編集 |  |  |
| `membersPageCapManage` | members | (nhóm: members) | Quản lý thành viên | Manage members | メンバーを管理 |  |  |
| `sheetCancel` | sheet | (nhóm: sheet) | Hủy | Cancel | キャンセル |  |  |
| `sheetClose` | sheet | (nhóm: sheet) | Đóng | Close | 閉じる |  |  |
| `sheetDone` | sheet | (nhóm: sheet) | Xong | Done | 完了 |  |  |
| `sheetAssignTitle` | sheet | (nhóm: sheet) | Giao việc | Assign task | タスクを割り当て |  |  |
| `sheetAssignTo` | sheet | (nhóm: sheet) | Giao cho | Assign to | 担当者 |  |  |
| `sheetAssignNone` | sheet | (nhóm: sheet) | Chưa giao | Unassigned | 未割り当て |  |  |
| `sheetAssignDue` | sheet | (nhóm: sheet) | Hạn (hiện trên lịch) | Due (shown on the calendar) | 期限（カレンダーに表示） |  |  |
| `sheetAssignToday` | sheet | (nhóm: sheet) | Hôm nay | Today | 今日 |  |  |
| `sheetAssignTomorrow` | sheet | (nhóm: sheet) | Ngày mai | Tomorrow | 明日 |  |  |
| `sheetAssignNextWeek` | sheet | (nhóm: sheet) | Tuần sau | Next week | 来週 |  |  |
| `sheetAssignTime` | sheet | (nhóm: sheet) | Đặt giờ | Set time | 時刻を設定 |  |  |
| `sheetRemindTitle` | sheet | (nhóm: sheet) | Nhắc việc | Reminder | リマインダー |  |  |
| `sheetRemindNone` | sheet | (nhóm: sheet) | Không nhắc | No reminder | リマインドなし |  |  |
| `sheetRemindAtDue` | sheet | (nhóm: sheet) | Đúng hạn | At due time | 期限時 |  |  |
| `sheetRemind15` | sheet | (nhóm: sheet) | Trước 15 phút | 15 minutes before | 15分前 |  |  |
| `sheetRemind60` | sheet | (nhóm: sheet) | Trước 1 giờ | 1 hour before | 1時間前 |  |  |
| `sheetRemindNote` | sheet | (nhóm: sheet) | Việc có hạn tự hiện trong Việc đến hạn của Lịch. Việc chỉ có ngày nhắc lúc 09:00. | Tasks with a due time appear in the calendar's Due tasks. Tasks with only a date remind at 09:00. | 期限時刻のあるタスクは、カレンダーの「期限のタスク」に自動で表示されます。日付のみのタスクは9:00にリマインドします。 |  |  |
| `sheetAssignLocked` | sheet | (nhóm: sheet) | Bạn chỉ có quyền xem hoặc bình luận nên không đổi được người được giao, hạn hay trạng thái. | You can only view or comment, so you can't change the assignee, due date or status. | 閲覧またはコメントのみの権限のため、担当者、期限、状態は変更できません。 |  |  |
| `wsAdminUnreadMore` | ws | (nhóm: ws) | 99+ chưa đọc | 99+ unread | 未読99件以上 |  |  |
| `wsAdminErrForbidden` | ws | (nhóm: ws) | Bạn không có quyền thực hiện thao tác này | You don't have permission to do this | この操作を行う権限がありません |  |  |
| `wsAdminErrEmptyName` | ws | (nhóm: ws) | Hãy nhập tên không gian | Enter a workspace name | ワークスペース名を入力してください |  |  |
| `wsAdminErrNotFound` | ws | (nhóm: ws) | Không tìm thấy không gian này | This workspace wasn't found | このワークスペースが見つかりません |  |  |
| `wsAdminErrRemoved` | ws | (nhóm: ws) | Bạn đã bị gỡ khỏi không gian này | You were removed from this workspace | このワークスペースから削除されました |  |  |
| `wsAdminErrOwnerMustTransfer` | ws | (nhóm: ws) | Hãy chuyển quyền Chủ sở hữu cho người khác trước khi rời | Transfer ownership to someone else before leaving | 退出する前に、オーナー権限を他の人に移譲してください |  |  |
| `wsAdminErrOnlyMember` | ws | (nhóm: ws) | Bạn là thành viên duy nhất. Muốn bỏ không gian này, hãy xóa nó | You're the only member. To get rid of this workspace, delete it | あなたが唯一のメンバーです。このワークスペースをなくすには削除してください |  |  |
| `wsAdminErrNotMember` | ws | (nhóm: ws) | Bạn không còn là thành viên của không gian này | You're no longer a member of this workspace | あなたはもうこのワークスペースのメンバーではありません |  |  |
| `wsAdminErrNameMismatch` | ws | (nhóm: ws) | Tên bạn gõ chưa khớp với tên không gian | The name you typed doesn't match the workspace name | 入力した名前がワークスペース名と一致しません |  |  |
| `wsAdminErrInvalidTarget` | ws | (nhóm: ws) | Người nhận phải đang là thành viên khác của không gian này | The recipient must be another member of this workspace | 受け取る人は、このワークスペースの別のメンバーである必要があります |  |  |
| `wsAdminErrUndoExpired` | ws | (nhóm: ws) | Đã quá hạn hoàn tác | The undo window has passed | 元に戻せる期限が過ぎました |  |  |
| `wsAdminErrPendingDeletion` | ws | (nhóm: ws) | Không gian đang chờ xóa. Hãy hoàn tác việc xóa trước | This workspace is waiting to be deleted. Undo the deletion first | このワークスペースは削除待ちです。先に削除を取り消してください |  |  |
| `wsAdminErrRecentLogin` | ws | (nhóm: ws) | Vì an toàn, cần xác minh lại đăng nhập trước khi làm việc này | For your security, verify your sign-in again before doing this | 安全のため、この操作の前にもう一度ログインの確認が必要です |  |  |
| `wsAdminErrLimit` | ws | (nhóm: ws) | Đã đạt giới hạn của gói miễn phí | You have reached the limit of the free plan | 無料プランの上限に達しました |  |  |
| `errWorkspacePendingDeletion` | err | (nhóm: err) | Không gian đang chờ xóa nên chưa đổi thành viên được. | This workspace is waiting to be deleted, so members can’t be changed. | 削除待ちのため、メンバーは変更できません。 |  |  |
| `wsAdminCreateTitle` | ws | (nhóm: ws) | Tạo không gian chung | Create a shared workspace | 共有ワークスペースを作成 |  |  |
| `wsAdminCreateName` | ws | (nhóm: ws) | Tên không gian | Workspace name | ワークスペース名 |  |  |
| `membersPageNoName` | members | (nhóm: members) | Chưa đặt tên | No name yet | 名前未設定 |  |  |
| `membersPageSentNow` | members | (nhóm: members) | Gửi vừa xong | Sent just now | たった今送信 |  |  |
| `membersPageSentYesterday` | members | (nhóm: members) | Gửi hôm qua | Sent yesterday | 昨日送信 |  |  |
| `trashPurge` | trash | (nhóm: trash) | Xóa vĩnh viễn | Delete permanently | 完全に削除 |  |  |
| `trashCancel` | trash | (nhóm: trash) | Hủy | Cancel | キャンセル |  |  |
| `trashUndo` | trash | (nhóm: trash) | Hoàn tác | Undo | 元に戻す |  |  |
| `trashPurgeText` | trash | (nhóm: trash) | Không thể khôi phục sau khi xóa. | This can't be undone after deleting. | 削除後は復元できません。 |  |  |
| `trashEmptyConfirmText` | trash | (nhóm: trash) | Toàn bộ ghi chú trong thùng rác sẽ bị xóa vĩnh viễn, không thể khôi phục. | Every note in the trash will be deleted permanently and cannot be restored. | ゴミ箱内のすべてのノートが完全に削除され、復元できません。 |  |  |
| `trashErrorTitle` | trash | (nhóm: trash) | Chưa tải được thùng rác | Couldn't load the trash | ゴミ箱を読み込めませんでした |  |  |
| `trashErrorText` | trash | (nhóm: trash) | Thử lại khi có mạng. | Try again when you're online. | オンラインのときにもう一度お試しください。 |  |  |
| `trashRetry` | trash | (nhóm: trash) | Thử lại | Try again | 再試行 |  |  |
| `trashEmptyTitle` | trash | (nhóm: trash) | Thùng rác trống | The trash is empty | ゴミ箱は空です |  |  |
| `trashEmptyText` | trash | (nhóm: trash) | Ghi chú bạn xóa sẽ nằm ở đây 30 ngày trước khi mất hẳn. | Notes you delete stay here for 30 days before they are gone for good. | 削除したノートは、完全に消えるまで30日間ここに残ります。 |  |  |
| `trashEmptyAction` | trash | (nhóm: trash) | Về danh sách ghi chú | Back to notes | ノート一覧に戻る |  |  |
| `trashEmptyAll` | trash | (nhóm: trash) | Dọn thùng rác | Empty trash | ゴミ箱を空にする |  |  |
| `trashBack` | trash | (nhóm: trash) | Quay lại | Back | 戻る |  |  |
| `trashTitle` | trash | (nhóm: trash) | Thùng rác | Trash | ゴミ箱 |  |  |
| `trashRestoreAll` | trash | (nhóm: trash) | Khôi phục tất cả | Restore all | すべて復元 |  |  |
| `trashOffline` | trash | (nhóm: trash) | Ngoại tuyến — khôi phục được; xóa vĩnh viễn cần mạng | Offline — restoring works; deleting permanently needs a connection | オフライン — 復元はできます。完全に削除するにはネットワーク接続が必要です |  |  |
| `trashRetention` | trash | (nhóm: trash) | Ghi chú ở đây được giữ 30 ngày rồi tự xóa hẳn. | Notes here are kept for 30 days and then deleted for good. | ここのノートは30日間保持され、その後自動的に完全に削除されます。 |  |  |
| `trashViewOnly` | trash | (nhóm: trash) | Bạn chỉ có quyền xem: đọc được nhưng không khôi phục hay xóa. | You can only view: you can read but not restore or delete. | 閲覧のみの権限です。読むことはできますが、復元や削除はできません。 |  |  |
| `trashExpiresTomorrow` | trash | (nhóm: trash) | Hết hạn ngày mai | Expires tomorrow | 明日期限切れ |  |  |
| `trashToday` | trash | (nhóm: trash) | hôm nay | today | 今日 |  |  |
| `trashFolderGone` | trash | (nhóm: trash) |  · Thư mục cũ (đã xóa) |  · Old folder (deleted) |  · 元のフォルダ（削除済み） |  |  |
| `trashRestore` | trash | (nhóm: trash) | Khôi phục | Restore | 復元 |  |  |
| `trashRestoredMain` | trash | (nhóm: trash) | danh sách chính | the main list | メインの一覧 |  |  |
| `trashRestoredGone` | trash | (nhóm: trash) |  (thư mục cũ đã mất) |  (the old folder is gone) | （元のフォルダは削除されています） |  |  |
| `searchNoPermTitle` | search | (nhóm: search) | Bạn chưa có quyền tìm kiếm | You don't have permission to search | 検索する権限がありません |  |  |
| `searchNoPermText` | search | (nhóm: search) | Quản trị viên chưa cho phép vai trò của bạn tìm trong không gian này. | An admin has not allowed your role to search in this workspace. | 管理者がこのワークスペースでの検索をあなたのロールに許可していません。 |  |  |
| `searchErrorTitle` | search | (nhóm: search) | Chưa tìm được lúc này | Can't search right now | 今は検索できません |  |  |
| `searchErrorText` | search | (nhóm: search) | Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng. | Data saved on this device still works. Try again when you're online. | 端末に保存されたデータは引き続き使えます。オンラインのときにもう一度お試しください。 |  |  |
| `searchRetry` | search | (nhóm: search) | Thử lại | Try again | 再試行 |  |  |
| `searchEventsEmptyTitle` | search | (nhóm: search) | Tìm sự kiện | Search events | イベントを検索 |  |  |
| `searchEventsEmptyText` | search | (nhóm: search) | Gõ tên sự kiện hoặc địa điểm để tìm trong lịch của không gian này. | Type an event name or place to search this workspace’s calendar. | イベント名か場所を入力すると、このワークスペースのカレンダーから探します。 |  |  |
| `searchEventsNoResultText` | search | (nhóm: search) | Thử từ khóa khác hoặc bỏ dấu. Chỉ tìm trong các sự kiện đã tải về máy. | Try another keyword or drop the accents. Only events already loaded on this device are searched. | 別のキーワードを試してください。端末に読み込み済みのイベントだけが対象です。 |  |  |
| `searchEmptyAllTitle` | search | (nhóm: search) | Chưa có ghi chú nào | No notes yet | ノートはまだありません |  |  |
| `searchEmptyAllText` | search | (nhóm: search) | Thử bỏ bộ lọc thư mục hoặc thẻ. | Try clearing the folder or tag filter. | フォルダまたはタグの絞り込みを解除してみてください。 |  |  |
| `searchNoResultText` | search | (nhóm: search) | Thử từ khóa khác, bỏ dấu hoặc bỏ bớt bộ lọc. | Try another keyword, drop accents or remove some filters. | 別のキーワードを試すか、発音記号を外すか、絞り込みを減らしてください。 |  |  |
| `searchAllNotes` | search | (nhóm: search) | TẤT CẢ GHI CHÚ | ALL NOTES | すべてのノート |  |  |
| `searchBack` | search | (nhóm: search) | Quay lại | Back | 戻る |  |  |
| `searchTitle` | search | (nhóm: search) | Tìm kiếm | Search | 検索 |  |  |
| `searchHint` | search | (nhóm: search) | Tìm ghi chú và sự kiện… | Search notes and events… | ノートと予定を検索… |  |  |
| `searchClearQuery` | search | (nhóm: search) | Xóa từ khóa | Clear search text | 検索語を消去 |  |  |
| `searchOffline` | search | (nhóm: search) | Ngoại tuyến — tìm trong ghi chú và sự kiện đã lưu trên máy này | Offline — searching the notes and events saved on this device | オフライン — この端末に保存されたノートと予定を検索しています |  |  |
| `searchTabNotes` | search | (nhóm: search) | Ghi chú | Notes | ノート |  |  |
| `searchTabEvents` | search | (nhóm: search) | Sự kiện | Events | 予定 |  |  |
| `searchFilterAll` | search | (nhóm: search) | Tất cả | All | すべて |  |  |
| `searchFilterCalendar` | search | (nhóm: search) | Chỉ lịch | Calendar only | カレンダーのみ |  |  |
| `searchRecent` | search | (nhóm: search) | TÌM GẦN ĐÂY | RECENT SEARCHES | 最近の検索 |  |  |
| `searchClearHistory` | search | (nhóm: search) | Xóa lịch sử tìm | Clear search history | 検索履歴を消去 |  |  |
| `searchClear` | search | (nhóm: search) | Xóa | Clear | 消去 |  |  |
| `searchTryNow` | search | (nhóm: search) | THỬ NGAY | TRY IT | 試してみる |  |  |
| `searchTry0Query` | search | (nhóm: search) | hop nhom | hop nhom | hop nhom |  | en giống vi; ja giống vi |
| `searchTry0Hint` | search | (nhóm: search) | Không dấu vẫn ra “Họp nhóm” | No accents still finds “Họp nhóm” | アクセント記号なしでも「Họp nhóm」が見つかります |  |  |
| `searchTry1Query` | search | (nhóm: search) | họp nhóm | họp nhóm | họp nhóm |  | en giống vi; ja giống vi |
| `searchTry1Hint` | search | (nhóm: search) | Có dấu cũng khớp bản viết không dấu | Accents also match unaccented text | アクセント付きでも、なしの文字に一致します |  |  |
| `searchTry2Query` | search | (nhóm: search) | 議事録 | 議事録 | 議事録 |  | en giống vi; ja giống vi |
| `searchTry2Hint` | search | (nhóm: search) | Tiếng Nhật: khớp chuỗi con | Japanese: matches part of a string | 日本語：文字列の一部に一致します |  |  |
| `searchTry3Query` | search | (nhóm: search) | ke hoach 15/12 | ke hoach 15/12 | ke hoach 15/12 |  | en giống vi; ja giống vi |
| `searchTry3Hint` | search | (nhóm: search) | Nhiều từ: ghi chú chứa đủ cả hai | Several words: notes containing all of them | 複数語：すべてを含むメモを探します |  |  |
| `searchFoldedMatch` | search | (nhóm: search) |  · đã bỏ dấu |  · accents ignored |  · 発音記号を無視 |  |  |
| `tagsPickColor` | tags | (nhóm: tags) | Chọn màu | Pick a color | 色を選ぶ |  |  |
| `tagsSaved` | tags | (nhóm: tags) | Đã lưu thẻ | Tag saved | タグを保存しました |  |  |
| `tagsErrorTitle` | tags | (nhóm: tags) | Chưa tải được thẻ | Couldn't load tags | タグを読み込めませんでした |  |  |
| `tagsErrorText` | tags | (nhóm: tags) | Thử lại khi có mạng. | Try again when you're online. | オンラインのときにもう一度お試しください。 |  |  |
| `tagsRetry` | tags | (nhóm: tags) | Thử lại | Try again | 再試行 |  |  |
| `tagsEmptyTitle` | tags | (nhóm: tags) | Chưa có thẻ nào | No tags yet | タグはまだありません |  |  |
| `tagsEmptyText` | tags | (nhóm: tags) | Gõ tên vào ô phía trên để tạo thẻ đầu tiên, rồi gắn vào ghi chú. | Type a name in the box above to create your first tag, then attach it to a note. | 上の欄に名前を入力して最初のタグを作成し、ノートに付けましょう。 |  |  |
| `tagsNoMatchTitle` | tags | (nhóm: tags) | Không có thẻ khớp | No matching tags | 一致するタグはありません |  |  |
| `tagsNoMatchCreate` | tags | (nhóm: tags) | Chạm nút phía trên để tạo thẻ mới. | Tap the button above to create a new tag. | 上のボタンをタップして新しいタグを作成します。 |  |  |
| `tagsNoMatchOther` | tags | (nhóm: tags) | Thử từ khóa khác. | Try another keyword. | 別のキーワードを試してください。 |  |  |
| `tagsBack` | tags | (nhóm: tags) | Quay lại | Back | 戻る |  |  |
| `tagsTitle` | tags | (nhóm: tags) | Thẻ | Tags | タグ |  |  |
| `tagsOffline` | tags | (nhóm: tags) | Ngoại tuyến — thay đổi thẻ sẽ đồng bộ khi có mạng | Offline — tag changes will sync when you're online | オフライン — タグの変更はオンラインになると同期されます |  |  |
| `tagsSearchHint` | tags | (nhóm: tags) | Tìm hoặc tạo thẻ… | Search or create a tag… | タグを検索または作成… |  |  |
| `tagsViewOnlyNote` | tags | (nhóm: tags) | Bạn xem và lọc theo thẻ được, nhưng không thêm hay bỏ thẻ. | You can view and filter by tag, but not add or remove tags. | タグの閲覧と絞り込みはできますが、タグの追加や削除はできません。 |  |  |
| `tagsViewList` | tags | (nhóm: tags) | Dạng danh sách | List view | リスト表示 |  |  |
| `tagsViewCloud` | tags | (nhóm: tags) | Dạng đám mây | Cloud view | クラウド表示 |  |  |
| `tagsCloudHint` | tags | (nhóm: tags) | Thẻ càng dùng nhiều càng lớn. Chạm để lọc danh sách. | The more a tag is used, the bigger it is. Tap to filter the list. | よく使うタグほど大きく表示されます。タップすると一覧を絞り込めます。 |  |  |
| `tagsEditTitle` | tags | (nhóm: tags) | Sửa thẻ | Edit tag | タグを編集 |  |  |
| `tagsNameLabel` | tags | (nhóm: tags) | Tên thẻ | Tag name | タグ名 |  |  |
| `tagsColorLabel` | tags | (nhóm: tags) | Màu | Color | 色 |  |  |
| `tagsPreview` | tags | (nhóm: tags) | Xem trước | Preview | プレビュー |  |  |
| `tagsDeleteTag` | tags | (nhóm: tags) | Xóa thẻ | Delete tag | タグを削除 |  |  |
| `tagsSave` | tags | (nhóm: tags) | Lưu | Save | 保存 |  |  |
| `tagsMergeAction` | tags | (nhóm: tags) | Gộp thẻ | Merge tags | タグを統合 |  |  |
| `tagsCancel` | tags | (nhóm: tags) | Hủy | Cancel | キャンセル |  |  |
| `foldersSaved` | folders | (nhóm: folders) | Đã lưu thư mục | Folder saved | フォルダを保存しました |  |  |
| `foldersAtTop` | folders | (nhóm: folders) | Đã ở vị trí đầu | Already at the top | すでに先頭です |  |  |
| `foldersAtBottom` | folders | (nhóm: folders) | Đã ở vị trí cuối | Already at the bottom | すでに末尾です |  |  |
| `foldersReordered` | folders | (nhóm: folders) | Đã đổi thứ tự thư mục | Folder order changed | フォルダの順序を変更しました |  |  |
| `foldersUndo` | folders | (nhóm: folders) | Hoàn tác | Undo | 元に戻す |  |  |
| `foldersErrorTitle` | folders | (nhóm: folders) | Chưa tải được thư mục | Couldn't load folders | フォルダを読み込めませんでした |  |  |
| `foldersErrorText` | folders | (nhóm: folders) | Thử lại khi có mạng. | Try again when you're online. | オンラインのときにもう一度お試しください。 |  |  |
| `foldersRetry` | folders | (nhóm: folders) | Thử lại | Try again | 再試行 |  |  |
| `foldersSectionDefault` | folders | (nhóm: folders) | Mặc định | Default | 既定 |  |  |
| `foldersAllNotes` | folders | (nhóm: folders) | Tất cả ghi chú | All notes | すべてのノート |  |  |
| `foldersNoFolder` | folders | (nhóm: folders) | Không thư mục | No folder | フォルダなし |  |  |
| `foldersSectionWorkspace` | folders | (nhóm: folders) | Thư mục của không gian | Workspace folders | ワークスペースのフォルダ |  |  |
| `foldersEmptyTitle` | folders | (nhóm: folders) | Chưa có thư mục nào | No folders yet | フォルダはまだありません |  |  |
| `foldersEmptyText` | folders | (nhóm: folders) | Gom ghi chú theo chủ đề hoặc khách hàng để cả team dễ tìm. | Group notes by topic or client so the whole team can find them. | トピックや顧客ごとにノートをまとめて、チーム全員が見つけやすくしましょう。 |  |  |
| `foldersEmptyTextSolo` | folders | (nhóm: folders) | Gom ghi chú theo chủ đề hoặc khách hàng để dễ tìm. | Group notes by topic or client so they are easy to find. | トピックや顧客ごとにノートをまとめると、見つけやすくなります。 |  |  |
| `foldersCreateFirst` | folders | (nhóm: folders) | Tạo thư mục đầu tiên | Create your first folder | 最初のフォルダを作成 |  |  |
| `foldersEmptyViewOnly` | folders | (nhóm: folders) | Bạn chỉ có quyền xem nên chưa thể tạo thư mục. | You can only view, so you can't create folders yet. | 閲覧のみの権限のため、まだフォルダを作成できません。 |  |  |
| `foldersReorderHint` | folders | (nhóm: folders) | Giữ và kéo tay cầm ở cuối dòng để sắp xếp lại. | Press and drag the handle at the end of a row to reorder. | 行末のハンドルを押したままドラッグして並べ替えます。 |  |  |
| `foldersPermNote` | folders | (nhóm: folders) | Một cấp thư mục. Thư mục không có quyền riêng: quyền theo vai trò của bạn trong không gian. | One folder level. Folders have no permissions of their own: access follows your role in the workspace. | フォルダは1階層です。フォルダ独自の権限はなく、ワークスペースでのあなたのロールに従います。 |  |  |
| `foldersBack` | folders | (nhóm: folders) | Quay lại | Back | 戻る |  |  |
| `foldersTitle` | folders | (nhóm: folders) | Thư mục | Folders | フォルダ |  |  |
| `foldersCreateLabel` | folders | (nhóm: folders) | Tạo thư mục | Create folder | フォルダを作成 |  |  |
| `foldersOffline` | folders | (nhóm: folders) | Ngoại tuyến — thay đổi thư mục sẽ đồng bộ khi có mạng | Offline — folder changes will sync when you're online | オフライン — フォルダの変更はオンラインになると同期されます |  |  |
| `foldersViewOnlyNote` | folders | (nhóm: folders) | Bạn chỉ có quyền xem thư mục. | You can only view folders. | フォルダの閲覧のみ可能です。 |  |  |
| `foldersActRename` | folders | (nhóm: folders) | Đổi tên và màu | Rename and recolor | 名前と色を変更 |  |  |
| `foldersActUp` | folders | (nhóm: folders) | Đưa lên | Move up | 上へ移動 |  |  |
| `foldersActDown` | folders | (nhóm: folders) | Đưa xuống | Move down | 下へ移動 |  |  |
| `foldersActDelete` | folders | (nhóm: folders) | Xóa thư mục | Delete folder | フォルダを削除 |  |  |
| `foldersFormNew` | folders | (nhóm: folders) | Thư mục mới | New folder | 新しいフォルダ |  |  |
| `foldersFormEdit` | folders | (nhóm: folders) | Sửa thư mục | Edit folder | フォルダを編集 |  |  |
| `foldersNameLabel` | folders | (nhóm: folders) | Tên thư mục | Folder name | フォルダ名 |  |  |
| `foldersNameHint` | folders | (nhóm: folders) | Ví dụ: Khách hàng Nhật | e.g. Japanese clients | 例: 日本のお客様 |  |  |
| `foldersColorLabel` | folders | (nhóm: folders) | Màu | Color | 色 |  |  |
| `foldersCancel` | folders | (nhóm: folders) | Hủy | Cancel | キャンセル |  |  |
| `foldersSave` | folders | (nhóm: folders) | Lưu | Save | 保存 |  |  |
| `foldersOptMoveOut` | folders | (nhóm: folders) | Chuyển ra ngoài | Move out | フォルダの外へ移動 |  |  |
| `foldersOptMoveOutSub` | folders | (nhóm: folders) | Ghi chú vẫn còn, ở mục “Không thư mục”. | The notes stay, under “No folder”. | ノートは残り、「フォルダなし」に入ります。 |  |  |
| `foldersOptTrash` | folders | (nhóm: folders) | Chuyển vào thùng rác | Move to trash | ゴミ箱へ移動 |  |  |
| `foldersOptTrashSub` | folders | (nhóm: folders) | Giữ 30 ngày rồi tự xóa hẳn. | Kept for 30 days, then deleted for good. | 30日間保持され、その後完全に削除されます。 |  |  |
| `seriesTitle` | series | (nhóm: series) | Các lần họp | Meetings | 会議の一覧 |  |  |
| `seriesMeetTitle` | series | (nhóm: series) | Các lần họp của chuỗi | Meetings in the series | シリーズの会議 |  |  |
| `seriesBack` | series | (nhóm: series) | Quay lại | Back | 戻る |  |  |
| `seriesOfflineBanner` | series | (nhóm: series) | Ngoại tuyến — tạo ghi chú cho một lần vẫn được, sẽ đồng bộ sau | Offline — you can still create a note for one meeting; it will sync later | オフライン — 1回の会議のノートは作成でき、後で同期されます |  |  |
| `seriesLoadError` | series | (nhóm: series) | Chưa tải được chuỗi họp | Couldn't load the meeting series | 会議シリーズを読み込めませんでした |  |  |
| `seriesRetry` | series | (nhóm: series) | Thử lại | Try again | 再試行 |  |  |
| `seriesEmpty` | series | (nhóm: series) | Chuỗi này chưa có lần họp nào | This series has no meetings yet | このシリーズにはまだ会議がありません |  |  |
| `seriesNotInEvent` | series | (nhóm: series) | Ghi chú này không thuộc sự kiện nào | This note doesn't belong to any event | このノートはどの予定にも属していません |  |  |
| `seriesRule` | series | (nhóm: series) | Mỗi lần họp một ghi chú riêng | One note per meeting | 会議ごとに1つのノート |  |  |
| `seriesRuleText` | series | (nhóm: series) | Việc chưa xong của lần trước được mang sang khi tạo ghi chú cho lần sau. | Unfinished tasks from the previous meeting are carried over when you create the note for the next one. | 前回の未完了のタスクは、次回のノートを作成するときに引き継がれます。 |  |  |
| `seriesHeld` | series | (nhóm: series) | Đã họp | Held | 開催済み |  |  |
| `seriesUpcoming` | series | (nhóm: series) | Sắp tới | Upcoming | 今後 |  |  |
| `seriesLive` | series | (nhóm: series) | Đang họp | In progress | 開催中 |  |  |
| `seriesThisNote` | series | (nhóm: series) | Ghi chú này | This note | このノート |  |  |
| `seriesOpenNote` | series | (nhóm: series) | Mở ghi chú | Open note | ノートを開く |  |  |
| `seriesCreateNote` | series | (nhóm: series) | Tạo ghi chú | Create note | ノートを作成 |  |  |
| `seriesPrepareNote` | series | (nhóm: series) | Chuẩn bị tờ họp | Prepare the meeting sheet | 会議シートを準備 |  |  |
| `seriesNoNote` | series | (nhóm: series) | Chưa có ghi chú | No note yet | ノートはまだありません |  |  |
| `seriesCreating` | series | (nhóm: series) | Đang tạo… | Creating… | 作成中… |  |  |
| `seriesCreateFailed` | series | (nhóm: series) | Chưa tạo được ghi chú. Thử lại sau. | Couldn't create the note. Try again later. | ノートを作成できませんでした。後でもう一度お試しください。 |  |  |
| `seriesAllDay` | series | (nhóm: series) | Cả ngày | All day | 終日 |  |  |
| `seriesPrevTitle` | series | (nhóm: series) | So với lần họp trước | Compared with the previous meeting | 前回の会議との比較 |  |  |
| `seriesPrevBack` | series | (nhóm: series) | Quay lại ghi chú | Back to note | ノートに戻る |  |  |
| `seriesTabThis` | series | (nhóm: series) | Lần này | This time | 今回 |  |  |
| `seriesTabPrev` | series | (nhóm: series) | Lần trước | Last time | 前回 |  |  |
| `seriesPrevNoOccurrence` | series | (nhóm: series) | Ghi chú này không thuộc một lần họp cụ thể nên không có lần trước để so. | This note isn't tied to a specific meeting, so there's no previous one to compare. | このノートは特定の会議に紐づいていないため、比較できる前回はありません。 |  |  |
| `seriesPrevNone` | series | (nhóm: series) | Chưa có ghi chú của lần họp trước | No note from the previous meeting | 前回の会議のノートはありません |  |  |
| `seriesPrevNoneText` | series | (nhóm: series) | Khi lần trước có ghi chú, bạn sẽ thấy nó ở đây và mang được việc chưa xong sang. | When the previous meeting has a note, you'll see it here and can carry over unfinished tasks. | 前回の会議にノートがあると、ここに表示され、未完了のタスクを引き継げます。 |  |  |
| `seriesPrevOffline` | series | (nhóm: series) | Cần mạng để tải ghi chú lần trước | You need a connection to load the previous note | 前回のノートの読み込みにはネットワーク接続が必要です |  |  |
| `seriesPrevOfflineText` | series | (nhóm: series) | Ghi chú lần trước chưa có trên máy. Kết nối mạng rồi thử lại. | The previous note isn't on this device. Connect and try again. | 前回のノートはこの端末にありません。接続してもう一度お試しください。 |  |  |
| `seriesPrevError` | series | (nhóm: series) | Chưa mở được ghi chú lần trước | Couldn't open the previous note | 前回のノートを開けませんでした |  |  |
| `seriesPrevEmptyNote` | series | (nhóm: series) | Ghi chú này còn trống | This note is empty | このノートは空です |  |  |
| `seriesCarryNothing` | series | (nhóm: series) | Không có việc chưa xong để mang sang | No unfinished tasks to carry over | 引き継ぐ未完了のタスクはありません |  |  |
| `seriesViewOnly` | series | (nhóm: series) | Bạn chỉ có quyền xem nên chưa mang việc sang được. | You can only view, so you can't carry tasks over yet. | 閲覧のみの権限のため、まだタスクを引き継げません。 |  |  |
| `seriesAllSeries` | series | (nhóm: series) | Các lần họp | Meetings | 会議の一覧 |  |  |
| `seriesDeletedTitle` | series | (nhóm: series) | Sự kiện đã bị xóa — ghi chú vẫn còn | The event was deleted — the note is still here | 予定は削除されました — ノートは残っています |  |  |
| `seriesDeletedText` | series | (nhóm: series) | Ghi chú này không mất. Gắn lại vào một sự kiện khác hoặc giữ làm ghi chú độc lập. | This note isn't lost. Attach it to another event or keep it as a standalone note. | このノートは失われていません。別の予定に紐づけるか、単独のノートとして残せます。 |  |  |
| `seriesAttach` | series | (nhóm: series) | Gắn vào sự kiện khác | Attach to another event | 別の予定に紐づける |  |  |
| `seriesKeep` | series | (nhóm: series) | Giữ làm ghi chú độc lập | Keep as a standalone note | 単独のノートとして残す |  |  |
| `seriesDeletedViewOnly` | series | (nhóm: series) | Bạn chỉ có quyền xem nên chưa thể gắn lại hay đổi ghi chú. | You can only view, so you can't reattach or change the note yet. | 閲覧のみの権限のため、まだ紐づけ直しやノートの変更はできません。 |  |  |
| `seriesPickTitle` | series | (nhóm: series) | Chọn sự kiện | Choose an event | 予定を選択 |  |  |
| `seriesPickNoMatch` | series | (nhóm: series) | Không có sự kiện khớp tên này. | No event matches that name. | 一致する予定はありません。 |  |  |
| `seriesPickSearch` | series | (nhóm: series) | Tìm theo tên sự kiện | Search by event name | 予定名で検索 |  |  |
| `seriesPickEmpty` | series | (nhóm: series) | Không có sự kiện nào chưa có ghi chú. | There are no events without a note. | ノートのない予定はありません。 |  |  |
| `seriesKept` | series | (nhóm: series) | Đã chuyển thành ghi chú độc lập | Turned into a standalone note | 単独のノートにしました |  |  |
| `seriesAttached` | series | (nhóm: series) | Đã gắn ghi chú vào sự kiện | Note attached to the event | ノートを予定に紐づけました |  |  |
| `seriesActionFailed` | series | (nhóm: series) | Chưa thực hiện được. Thử lại sau. | Couldn't do that. Try again later. | 実行できませんでした。後でもう一度お試しください。 |  |  |
| `notifFlowClose` | notif | (nhóm: notif) | Đóng | Close | 閉じる |  |  |
| `notifFlowPrimerTitle` | notif | (nhóm: notif) | Để bạn không lỡ cuộc họp | So you don't miss a meeting | 会議を見逃さないために |  |  |
| `notifFlowPrimerBadge1` | notif | (nhóm: notif) | Chỉ 3 loại | Only 3 kinds | 3種類だけ |  |  |
| `notifFlowPrimerBadge2` | notif | (nhóm: notif) | Không quảng cáo | No ads | 広告なし |  |  |
| `notifFlowPrimerBadge3` | notif | (nhóm: notif) | Tắt từng loại | Turn off each kind | 種類ごとにオフ |  |  |
| `notifFlowPrimerFoot` | notif | (nhóm: notif) | Từ chối cũng không sao — mọi tính năng vẫn dùng được, bạn bật lại ở Cài đặt. | Declining is fine too — every feature still works, and you can turn it on later in Settings. | 許可しなくても問題ありません。すべての機能は使え、あとで設定からオンにできます。 |  |  |
| `notifFlowPrimerYes` | notif | (nhóm: notif) | Bật thông báo | Turn on notifications | 通知をオンにする |  |  |
| `notifFlowPrimerLater` | notif | (nhóm: notif) | Để sau | Later | あとで |  |  |
| `notifFlowDeniedTitle` | notif | (nhóm: notif) | Thông báo đang tắt | Notifications are off | 通知はオフです |  |  |
| `notifFlowDeniedSub` | notif | (nhóm: notif) | Bật lại trong 3 bước | Turn back on in 3 steps | 3ステップでオンに戻す |  |  |
| `notifFlowDeniedLead` | notif | (nhóm: notif) | Bạn vẫn dùng đủ mọi tính năng. Lời nhắc vẫn được ghi trong app, chỉ là máy sẽ không đẩy lên màn hình. | You can still use every feature. Reminders are still recorded in the app; the device just won't push them to the screen. | すべての機能は引き続き使えます。リマインダーはアプリ内に記録されますが、端末が画面に通知を表示しません。 |  |  |
| `notifFlowDeniedStep1` | notif | (nhóm: notif) | Mở Cài đặt của máy | Open the device's Settings | 端末の設定を開く |  |  |
| `notifFlowDeniedStep3` | notif | (nhóm: notif) | Bật "Cho phép thông báo" | Turn on "Allow Notifications" | 「通知を許可」をオンにする |  |  |
| `notifFlowDeniedNote` | notif | (nhóm: notif) | Tên các mục có thể khác chút tùy phiên bản hệ điều hành. | Item names may differ slightly depending on the OS version. | 項目名はOSのバージョンによって少し異なる場合があります。 |  |  |
| `notifFlowDeniedOpen` | notif | (nhóm: notif) | Mở Cài đặt | Open Settings | 設定を開く |  |  |
| `notifFlowDeniedStillOff` | notif | (nhóm: notif) | Thông báo vẫn đang tắt. Hãy bật rồi quay lại app. | Notifications are still off. Turn them on, then come back to the app. | 通知はまだオフです。オンにしてからアプリに戻ってください。 |  |  |
| `notifFlowPreviewHint` | notif | (nhóm: notif) | Chạm một dòng để xem thử thông báo trông thế nào | Tap a row to preview how the notification looks | 行をタップして通知の見た目をプレビュー |  |  |
| `notifFlowPreviewEvent` | notif | (nhóm: notif) | Lời nhắc sự kiện | Event reminder | 予定のリマインダー |  |  |
| `notifFlowPreviewTask` | notif | (nhóm: notif) | Việc được giao | Assigned task | 割り当てられたタスク |  |  |
| `notifFlowPreviewComment` | notif | (nhóm: notif) | Bình luận mới | New comment | 新しいコメント |  |  |
| `notifFlowPreviewEventTitle` | notif | (nhóm: notif) | Họp tuần sản phẩm bắt đầu sau 10 phút | Product weekly starts in 10 minutes | プロダクト週次会議が10分後に始まります |  |  |
| `notifFlowPreviewEventBody` | notif | (nhóm: notif) | Phòng Hà Nội · 09:00 | Hanoi room · 09:00 | ハノイの会議室 · 09:00 |  |  |
| `notifFlowPreviewTaskTitle` | notif | (nhóm: notif) | Linh giao cho bạn: Gửi báo giá cho Kuma | Linh assigned you: Send the quote to Kuma | Linhからの割り当て: Kumaに見積もりを送る |  |  |
| `notifFlowPreviewTaskBody` | notif | (nhóm: notif) | Hạn thứ Sáu | Due Friday | 期限は金曜日 |  |  |
| `notifFlowPreviewCommentTitle` | notif | (nhóm: notif) | Minh nhắc đến bạn trong "Họp ngân sách" | Minh mentioned you in "Budget meeting" | Minhが「予算会議」であなたをメンションしました |  |  |
| `notifFlowPreviewCommentBody` | notif | (nhóm: notif) | "Bạn xem giúp mục chi phí quảng cáo nhé" | "Could you check the ad spend section?" | 「広告費の項目を確認してもらえますか？」 |  |  |
| `notifFlowOsBody` | notif | (nhóm: notif) | Thông báo có thể gồm cảnh báo, âm thanh và nhãn biểu tượng. Bạn chỉnh được trong Cài đặt. | Notifications may include alerts, sounds and icon badges. You can adjust these in Settings. | 通知にはアラート、サウンド、アイコンバッジが含まれる場合があります。設定で変更できます。 |  |  |
| `notifFlowOsAllow` | notif | (nhóm: notif) | Cho phép | Allow | 許可 |  |  |
| `notifFlowOsDeny` | notif | (nhóm: notif) | Không cho phép | Don't Allow | 許可しない |  |  |
| `notifFlowOsNote` | notif | (nhóm: notif) | Đây là hộp thoại của hệ điều hành mô phỏng — bản thật do máy hiển thị, app không sửa được chữ. | This is a simulated OS dialog — the real one is shown by the device and the app can't change its text. | これは模擬のOSダイアログです。本物は端末が表示し、アプリは文言を変更できません。 |  |  |
| `connectivityOfflineBanner` | connectivity | (nhóm: connectivity) | Ngoại tuyến — thay đổi sẽ đồng bộ khi có mạng | Offline — changes will sync when you're online | オフライン — 変更はオンラインになると同期されます |  |  |
| `connectivityUpdatingBanner` | connectivity | (nhóm: connectivity) | Đã có mạng — đang cập nhật… | Back online — updating… | オンラインに復帰 — 更新中… |  |  |
| `connectivityDetails` | connectivity | (nhóm: connectivity) | Chi tiết | Details | 詳細 |  |  |
| `connectivityNeedText` | connectivity | (nhóm: connectivity) | Bạn đang ngoại tuyến nên thao tác này chưa được thực hiện và chưa được ghi nhận. Kết nối mạng rồi thử lại. | You're offline, so this action wasn't carried out and wasn't recorded. Connect and try again. | オフラインのため、この操作は実行されず、記録もされていません。接続してもう一度お試しください。 |  |  |
| `connectivityUnderstood` | connectivity | (nhóm: connectivity) | Đã hiểu | Got it | 了解 |  |  |
| `connectivityRetry` | connectivity | (nhóm: connectivity) | Thử lại | Try again | 再試行 |  |  |
| `connectivityNoDataTitle` | connectivity | (nhóm: connectivity) | Chưa có dữ liệu trên máy, cần mạng | Nothing on this device yet, a connection is needed | 端末にまだデータがなく、ネットワーク接続が必要です |  |  |
| `connectivityNoDataText` | connectivity | (nhóm: connectivity) | Phần này chưa từng được tải về máy. Trang trống ở đây không có nghĩa là không có gì. | This part has never been downloaded to the device. An empty page here doesn't mean there's nothing. | この部分は一度も端末にダウンロードされていません。ここが空でも、何もないという意味ではありません。 |  |  |
| `connectivityNoDataAction` | connectivity | (nhóm: connectivity) | Thử khi có mạng | Try when you're online | オンラインのときに試す |  |  |
| `connectivityFirstLaunchTitle` | connectivity | (nhóm: connectivity) | Lần đầu mở: chưa có dữ liệu trên máy | First launch: no data on this device yet | 初回起動: 端末にまだデータがありません |  |  |
| `connectivityFirstLaunchCaption` | connectivity | (nhóm: connectivity) | Đang tải dữ liệu lần đầu… | Loading data for the first time… | 初回のデータを読み込み中… |  |  |
| `loadPhaseUpdating` | load | (nhóm: load) | Đang cập nhật dữ liệu… | Updating data… | データを更新しています… |  |  |
| `loadPhaseCachedOffline` | load | (nhóm: load) | Đang dùng dữ liệu đã lưu trên máy | Showing data saved on this device | 端末に保存されたデータを表示しています |  |  |
| `loadPhaseDone` | load | (nhóm: load) | Đã tải xong | Finished loading | 読み込みが完了しました |  |  |
| `connectivityFirstLaunchText` | connectivity | (nhóm: connectivity) | Cần tải về một lần. Lần sau dữ liệu đã lưu hiện ngay, mạng cập nhật sau. | It needs to download once. Next time, saved data shows right away and the network updates it later. | 一度ダウンロードが必要です。次回からは保存済みのデータがすぐに表示され、ネットワークで後から更新されます。 |  |  |
| `connectivityHelpTitle` | connectivity | (nhóm: connectivity) | Cần mạng hay không? | Needs a connection? | 接続は必要？ |  |  |
| `connectivityHelpIntro` | connectivity | (nhóm: connectivity) | Chạm thử từng dòng để xem app báo gì. Thao tác cần mạng sẽ không bị ghi nhận như đã làm. | Tap each row to see what the app says. Actions that need a connection are not recorded as done. | 各行をタップすると、アプリの表示を確認できます。接続が必要な操作は、実行されたものとして記録されません。 |  |  |
| `connectivityHelpOnline` | connectivity | (nhóm: connectivity) | Có mạng — mọi thao tác chạy bình thường | Online — everything works normally | オンライン — すべての操作が通常どおり動作します |  |  |
| `connectivityHelpOffline` | connectivity | (nhóm: connectivity) | Ngoại tuyến — chạm thử các thao tác | Offline — try the actions | オフライン — 操作を試す |  |  |
| `connectivityNeedNet` | connectivity | (nhóm: connectivity) | Cần mạng | Needs a connection | 接続が必要 |  |  |
| `connectivityDoNow` | connectivity | (nhóm: connectivity) | Làm được ngay, đồng bộ sau | Works right away, syncs later | すぐにできて、後で同期 |  |  |
| `connectivityBadgeNeed` | connectivity | (nhóm: connectivity) | Cần mạng | Needs a connection | 接続が必要 |  |  |
| `connectivityBadgeNow` | connectivity | (nhóm: connectivity) | Ngay lập tức | Immediate | 即時 |  |  |
| `connectivityPermFirst` | connectivity | (nhóm: connectivity) | Nếu bạn thiếu quyền, app báo về quyền trước, không báo về mạng. | If you lack permission, the app tells you about permission first, not the connection. | 権限が足りない場合、アプリは接続より先に権限について知らせます。 |  |  |
| `connectivityResultNow` | connectivity | (nhóm: connectivity) | Làm được ngay. Thay đổi lưu trên máy và đồng bộ khi có mạng. | Works right away. The change is saved on the device and syncs when you're online. | すぐにできます。変更は端末に保存され、オンラインになると同期されます。 |  |  |
| `connectivityResultOnline` | connectivity | (nhóm: connectivity) | Có mạng nên thao tác này chạy bình thường. | You're online, so this action works normally. | オンラインのため、この操作は通常どおり動作します。 |  |  |
| `wsDangerBack` | ws | (nhóm: ws) | Quay lại | Back | 戻る |  |  |
| `wsDangerOffline` | ws | (nhóm: ws) | Cần có mạng — chưa có gì thay đổi, mọi thứ giữ nguyên. | You need a connection — nothing has changed, everything stays as it was. | ネットワーク接続が必要です — 何も変更されておらず、すべてそのままです。 |  |  |
| `wsDangerForbidden` | ws | (nhóm: ws) | Chỉ Chủ sở hữu mới dùng được mục này. | Only the Owner can use this. | これを使えるのはオーナーだけです。 |  |  |
| `wsDangerTransferTitle` | ws | (nhóm: ws) | Chuyển quyền chủ sở hữu | Transfer ownership | オーナー権限を移譲 |  |  |
| `wsDangerTransferLead` | ws | (nhóm: ws) | Chọn thành viên sẽ trở thành Chủ sở hữu mới. Bạn sẽ trở thành Quản trị viên. | Choose the member who becomes the new Owner. You will become an Admin. | 新しいオーナーになるメンバーを選んでください。あなたは管理者になります。 |  |  |
| `wsDangerTransferEmpty` | ws | (nhóm: ws) | Chưa có thành viên nào khác | No other members yet | 他のメンバーはまだいません |  |  |
| `wsDangerTransferEmptyText` | ws | (nhóm: ws) | Hãy mời ai đó vào không gian trước khi chuyển quyền. | Invite someone to the workspace before transferring ownership. | オーナー権限を移譲する前に、ワークスペースに誰かを招待してください。 |  |  |
| `wsDangerInviteCta` | ws | (nhóm: ws) | Mời thành viên | Invite a member | メンバーを招待 |  |  |
| `wsDangerConfirmTitle` | ws | (nhóm: ws) | Xác nhận chuyển quyền | Confirm the transfer | 移譲の確認 |  |  |
| `wsDangerChangesHead` | ws | (nhóm: ws) | Điều gì sẽ thay đổi | What will change | 変更される内容 |  |  |
| `wsDangerYouBecomeAdmin` | ws | (nhóm: ws) | Bạn trở thành Quản trị viên | You become an Admin | あなたは管理者になります |  |  |
| `wsDangerIrreversible` | ws | (nhóm: ws) | Sau khi chuyển, bạn không tự lấy lại được. Chỉ Chủ sở hữu mới có thể chuyển quyền lại. | After transferring, you can't take it back yourself. Only the Owner can transfer ownership again. | 移譲後は、自分で取り戻すことはできません。再度オーナー権限を移譲できるのはオーナーだけです。 |  |  |
| `wsDangerHold` | ws | (nhóm: ws) | Giữ để chuyển quyền | Hold to transfer | 長押しして移譲 |  |  |
| `wsDangerHolding` | ws | (nhóm: ws) | Tiếp tục giữ… | Keep holding… | そのまま長押し… |  |  |
| `wsDangerHoldHint` | ws | (nhóm: ws) | Giữ khoảng 1,5 giây (hoặc giữ phím Enter). Thả sớm sẽ hủy. | Hold for about 1.5 seconds (or hold the Enter key). Releasing early cancels. | 約1.5秒間押し続けてください（またはEnterキーを押し続けます）。早く離すとキャンセルされます。 |  |  |
| `wsDangerPickOther` | ws | (nhóm: ws) | Chọn người khác | Choose someone else | 別の人を選ぶ |  |  |
| `wsDangerToSettings` | ws | (nhóm: ws) | Về cài đặt | Back to settings | 設定に戻る |  |  |
| `wsDangerInvalidTarget` | ws | (nhóm: ws) | Người này không còn là thành viên khác của không gian. Hãy chọn người khác. | This person is no longer another member of the workspace. Please choose someone else. | この人はもうワークスペースの別のメンバーではありません。別の人を選んでください。 |  |  |
| `wsDangerDeleteTitle` | ws | (nhóm: ws) | Xóa không gian làm việc | Delete workspace | ワークスペースを削除 |  |  |
| `wsDangerWhatHappens` | ws | (nhóm: ws) | Điều gì sẽ xảy ra | What will happen | 何が起こるか |  |  |
| `wsDangerJustLeave` | ws | (nhóm: ws) | Chỉ muốn rời đi? | Just want to leave? | 退出だけしたい？ |  |  |
| `wsDangerJustLeaveText` | ws | (nhóm: ws) | Chuyển quyền chủ sở hữu để team vẫn còn dữ liệu. | Transfer ownership so the team keeps its data. | チームのデータを残すために、オーナー権限を移譲してください。 |  |  |
| `wsDangerTransferCta` | ws | (nhóm: ws) | Chuyển quyền | Transfer ownership | オーナー権限を移譲 |  |  |
| `wsDangerTypeName` | ws | (nhóm: ws) | Gõ đúng tên để xác nhận | Type the exact name to confirm | 確認のため正確な名前を入力 |  |  |
| `wsDangerTypeNameHint` | ws | (nhóm: ws) | Phân biệt hoa thường. | Case-sensitive. | 大文字と小文字を区別します。 |  |  |
| `wsDangerDeleteForever` | ws | (nhóm: ws) | Xóa không gian | Delete workspace | ワークスペースを削除 |  |  |
| `wsDangerDeleteHold` | ws | (nhóm: ws) | Giữ để xóa không gian | Hold to delete workspace | 長押しでワークスペースを削除 |  |  |
| `wsDangerConfirmDeleteText` | ws | (nhóm: ws) | Không gian sẽ bị xóa. Bạn còn 7 ngày để hoàn tác. | The workspace will be deleted. You have 7 days to undo. | ワークスペースは削除されます。7日以内なら元に戻せます。 |  |  |
| `wsDangerUndo` | ws | (nhóm: ws) | Hoàn tác | Undo | 元に戻す |  |  |
| `wsDangerSwitchOther` | ws | (nhóm: ws) | Chọn không gian khác | Choose another workspace | 別のワークスペースを選ぶ |  |  |
| `wsDangerUndone` | ws | (nhóm: ws) | Đã hoàn tác. Không gian vẫn còn nguyên. | Undone. The workspace is intact. | 元に戻しました。ワークスペースはそのままです。 |  |  |
| `wsDangerLeaveTitle` | ws | (nhóm: ws) | Rời không gian làm việc | Leave workspace | ワークスペースから退出 |  |  |
| `wsDangerBlockedTitle` | ws | (nhóm: ws) | Chủ sở hữu chưa thể rời ngay | The Owner can't leave just yet | オーナーはまだ退出できません |  |  |
| `wsDangerBlockedTransfer` | ws | (nhóm: ws) | Chuyển quyền cho thành viên khác | Transfer ownership to another member | 別のメンバーにオーナー権限を移譲 |  |  |
| `wsDangerBlockedTransferSub` | ws | (nhóm: ws) | Khuyên dùng — team vẫn giữ dữ liệu, bạn trở thành Quản trị viên rồi rời. | Recommended — the team keeps its data; you become an Admin and then leave. | おすすめ — チームはデータを保持し、あなたは管理者になってから退出します。 |  |  |
| `wsDangerBlockedDelete` | ws | (nhóm: ws) | Xóa không gian làm việc | Delete workspace | ワークスペースを削除 |  |  |
| `wsDangerBlockedDeleteSub` | ws | (nhóm: ws) | Toàn bộ ghi chú, lịch, thành viên bị xóa. | All notes, calendar and members are deleted. | すべてのノート、カレンダー、メンバーが削除されます。 |  |  |
| `wsDangerBlockedOnly` | ws | (nhóm: ws) | Bạn là thành viên duy nhất nên chỉ có thể xóa không gian này. | You're the only member, so you can only delete this workspace. | あなたが唯一のメンバーなので、このワークスペースは削除のみ可能です。 |  |  |
| `wsDangerWhenLeave` | ws | (nhóm: ws) | Khi bạn rời | When you leave | 退出すると |  |  |
| `wsDangerWipeLocal` | ws | (nhóm: ws) | Xóa dữ liệu đã tải trên máy này | Delete data downloaded to this device | この端末にダウンロードしたデータを削除 |  |  |
| `wsDangerWipeLocalSub` | ws | (nhóm: ws) | Thay đổi chưa đồng bộ cũng sẽ mất. | Unsynced changes will be lost too. | 未同期の変更も失われます。 |  |  |
| `wsDangerUnderstand` | ws | (nhóm: ws) | Tôi hiểu và muốn rời | I understand and want to leave | 理解したうえで退出する |  |  |
| `wsDangerStay` | ws | (nhóm: ws) | Ở lại | Stay | とどまる |  |  |
| `wsDangerLeave` | ws | (nhóm: ws) | Rời khỏi | Leave | 退出 |  |  |
| `wsDangerLeft` | ws | (nhóm: ws) | Đã rời không gian | You left the workspace | ワークスペースから退出しました |  |  |
| `wsDangerNotMember` | ws | (nhóm: ws) | Bạn không còn là thành viên của không gian này. | You're no longer a member of this workspace. | あなたはもうこのワークスペースのメンバーではありません。 |  |  |
| `wsDangerDeleteEffect1` | ws | (nhóm: ws) | Toàn bộ ghi chú, lịch và thành viên bị xóa theo chính sách giữ dữ liệu. | All notes, calendar and members are deleted according to the data retention policy. | すべてのノート、カレンダー、メンバーが、データ保持ポリシーに従って削除されます。 |  |  |
| `wsDangerDeleteEffect2` | ws | (nhóm: ws) | Các thành viên khác sẽ nhận được thông báo; mục này biến khỏi danh sách của họ. | Other members will be notified; this item disappears from their list. | 他のメンバーに通知され、この項目は彼らの一覧から消えます。 |  |  |
| `wsDangerDeleteEffect3` | ws | (nhóm: ws) | Bạn còn hoàn tác được trong 7 ngày kể từ lúc xóa. | You can still undo within 7 days of deleting. | 削除から7日以内なら元に戻せます。 |  |  |
| `wsDangerLeaveEffect1Title` | ws | (nhóm: ws) | Không còn thấy dữ liệu của team | You no longer see the team's data | チームのデータが見えなくなります |  |  |
| `wsDangerLeaveEffect1Text` | ws | (nhóm: ws) | Mục này biến khỏi danh sách của bạn. | This item disappears from your list. | この項目はあなたの一覧から消えます。 |  |  |
| `wsDangerLeaveEffect2Title` | ws | (nhóm: ws) | Ghi chú bạn đã viết vẫn ở lại | Notes you wrote stay | あなたが書いたノートは残ります |  |  |
| `wsDangerLeaveEffect2Text` | ws | (nhóm: ws) | Team vẫn đọc và sửa được. | The team can still read and edit them. | チームは引き続き読み書きできます。 |  |  |
| `wsDangerLeaveEffect3Title` | ws | (nhóm: ws) | Muốn quay lại phải được mời lại | To come back you must be invited again | 戻るには再度招待される必要があります |  |  |
| `wsDangerLeaveEffect3Text` | ws | (nhóm: ws) | Liên kết mời cũ không còn dùng cho bạn. | Old invite links no longer work for you. | 以前の招待リンクはあなたには使えなくなります。 |  |  |
| `offlineActWsCreateLabel` | offline | (nhóm: offline) | Tạo không gian làm việc | Create a workspace | ワークスペースを作成 |  |  |
| `offlineActWsCreateVerb` | offline | (nhóm: offline) | tạo không gian làm việc | create a workspace | ワークスペースを作成する |  |  |
| `offlineActWsDeleteLabel` | offline | (nhóm: offline) | Xóa không gian làm việc | Delete a workspace | ワークスペースを削除 |  |  |
| `offlineActWsDeleteVerb` | offline | (nhóm: offline) | xóa không gian làm việc | delete a workspace | ワークスペースを削除する |  |  |
| `offlineActInviteLabel` | offline | (nhóm: offline) | Mời thành viên | Invite a member | メンバーを招待 |  |  |
| `offlineActInviteVerb` | offline | (nhóm: offline) | mời thành viên | invite a member | メンバーを招待する |  |  |
| `offlineActInviteLinkLabel` | offline | (nhóm: offline) | Tạo hoặc thu hồi liên kết mời | Create or revoke an invite link | 招待リンクの作成または取り消し |  |  |
| `offlineActInviteLinkVerb` | offline | (nhóm: offline) | tạo hoặc thu hồi liên kết mời | create or revoke an invite link | 招待リンクを作成または取り消す |  |  |
| `offlineActSearchRemoteLabel` | offline | (nhóm: offline) | Tìm trong dữ liệu chưa tải | Search data not yet downloaded | 未ダウンロードのデータを検索 |  |  |
| `offlineActSearchRemoteVerb` | offline | (nhóm: offline) | tìm trong dữ liệu chưa tải | search data not yet downloaded | 未ダウンロードのデータを検索する |  |  |
| `offlineActGcalLabel` | offline | (nhóm: offline) | Kết nối Lịch Google | Connect Google Calendar | Googleカレンダーを接続 |  |  |
| `offlineActGcalVerb` | offline | (nhóm: offline) | kết nối Lịch Google | connect Google Calendar | Googleカレンダーを接続する |  |  |
| `offlineActDeleteAccountLabel` | offline | (nhóm: offline) | Xóa tài khoản | Delete account | アカウントを削除 |  |  |
| `offlineActDeleteAccountVerb` | offline | (nhóm: offline) | xóa tài khoản | delete your account | アカウントを削除する |  |  |
| `offlineActReadLabel` | offline | (nhóm: offline) | Đọc ghi chú và lịch đã tải | Read downloaded notes and calendar | ダウンロード済みのノートとカレンダーを読む |  |  |
| `offlineActReadVerb` | offline | (nhóm: offline) | đọc ghi chú và lịch đã tải | read downloaded notes and calendar | ダウンロード済みのノートとカレンダーを読む |  |  |
| `offlineActEditLabel` | offline | (nhóm: offline) | Sửa ghi chú | Edit notes | ノートを編集 |  |  |
| `offlineActEditVerb` | offline | (nhóm: offline) | sửa ghi chú | edit notes | ノートを編集する |  |  |
| `offlineActEventLabel` | offline | (nhóm: offline) | Tạo và sửa sự kiện | Create and edit events | 予定の作成と編集 |  |  |
| `offlineActEventVerb` | offline | (nhóm: offline) | tạo và sửa sự kiện | create and edit events | 予定を作成・編集する |  |  |
| `offlineActCommentLabel` | offline | (nhóm: offline) | Thêm bình luận | Add comments | コメントを追加 |  |  |
| `offlineActCommentVerb` | offline | (nhóm: offline) | thêm bình luận | add comments | コメントを追加する |  |  |
| `offlineActTrashRestoreLabel` | offline | (nhóm: offline) | Khôi phục từ Thùng rác | Restore from Trash | ゴミ箱から復元 |  |  |
| `offlineActTrashRestoreVerb` | offline | (nhóm: offline) | khôi phục từ Thùng rác | restore from Trash | ゴミ箱から復元する |  |  |
| `privacyBack` | privacy | (nhóm: privacy) | Quay lại | Back | 戻る |  |  |
| `privacyTitle` | privacy | (nhóm: privacy) | Quyền riêng tư | Privacy | プライバシー |  |  |
| `privacyLead` | privacy | (nhóm: privacy) | Dữ liệu của bạn thuộc về bạn. Chọn cho app gửi gì, xem lại chính sách và giới thiệu. | Your data belongs to you. Choose what the app sends, and review the policy and the intro. | データはあなたのものです。アプリが送信する内容を選び、ポリシーと紹介を見直せます。 |  |  |
| `privacyUsage` | privacy | (nhóm: privacy) | Chia sẻ dữ liệu sử dụng | Share usage data | 利用データを共有 |  |  |
| `privacyUsageSub` | privacy | (nhóm: privacy) | Xem lại hoặc rút lại đồng ý bất cứ lúc nào | Review or withdraw your consent any time | 同意はいつでも確認・撤回できます |  |  |
| `privacyCrash` | privacy | (nhóm: privacy) | Báo lỗi không lộ nội dung | Crash reports without content | 内容を含まないクラッシュ報告 |  |  |
| `privacyCrashSub` | privacy | (nhóm: privacy) | Xem một báo lỗi gồm những gì | See what a crash report contains | クラッシュ報告に含まれる内容を見る |  |  |
| `privacyIntro` | privacy | (nhóm: privacy) | Xem lại giới thiệu | Review the intro | 紹介をもう一度見る |  |  |
| `privacyIntroSub` | privacy | (nhóm: privacy) | 3 màn giới thiệu ngắn | 3 short intro screens | 短い紹介画面が3枚 |  |  |
| `privacyFeatures` | privacy | (nhóm: privacy) | Tính năng tạm tắt | Features temporarily off | 一時的にオフの機能 |  |  |
| `privacyCrashTitle` | privacy | (nhóm: privacy) | Báo lỗi | Crash reports | クラッシュ報告 |  |  |
| `privacyCrashHead` | privacy | (nhóm: privacy) | Báo lỗi khi app gặp sự cố | Report crashes | クラッシュを報告 |  |  |
| `privacyCrashLead` | privacy | (nhóm: privacy) | Khi app bị đóng đột ngột, một báo lỗi kỹ thuật có thể được gửi để chúng tôi sửa. Nội dung ghi chú không bao giờ nằm trong đó. | When the app closes unexpectedly, a technical crash report can be sent so we can fix it. Note content is never part of it. | アプリが突然終了したときに、修正のための技術的なクラッシュ報告が送信されることがあります。ノートの内容は決して含まれません。 |  |  |
| `privacyCrashNotConsented` | privacy | (nhóm: privacy) | Bạn chưa đồng ý chia sẻ dữ liệu nên báo lỗi chỉ lưu trên máy, chưa gửi. | You haven't agreed to share data, so crash reports are only kept on the device and not sent. | データ共有に同意していないため、クラッシュ報告は端末にのみ保存され、送信されません。 |  |  |
| `privacyCrashWillSend` | privacy | (nhóm: privacy) | Báo lỗi sẽ được gửi khi có mạng. | Crash reports will be sent when you're online. | クラッシュ報告はオンラインになると送信されます。 |  |  |
| `privacyCrashKilled` | privacy | (nhóm: privacy) | Người vận hành đã tạm dừng nhận báo lỗi. Báo lỗi chỉ lưu trên máy. | The operator has paused receiving crash reports. Reports are only kept on the device. | 運営者がクラッシュ報告の受付を一時停止しています。報告は端末にのみ保存されます。 |  |  |
| `privacySendsHead` | privacy | (nhóm: privacy) | Có gửi | What is sent | 送信される内容 |  |  |
| `privacyNeverHead` | privacy | (nhóm: privacy) | Không bao giờ gửi | What is never sent | 決して送信されない内容 |  |  |
| `privacyFilterHead` | privacy | (nhóm: privacy) | Xem bộ lọc làm việc | See the filter at work | フィルターの動作を見る |  |  |
| `privacyRunFilter` | privacy | (nhóm: privacy) | Chạy bộ lọc | Run the filter | フィルターを実行 |  |  |
| `privacyReset` | privacy | (nhóm: privacy) | Đặt lại | Reset | リセット |  |  |
| `privacyBeforeHead` | privacy | (nhóm: privacy) | Lỗi thô (không bao giờ rời máy) | Raw error (never leaves the device) | 生のエラー（端末の外には出ません） |  |  |
| `privacyAfterHead` | privacy | (nhóm: privacy) | Báo lỗi sau khi lọc | Crash report after filtering | フィルター後のクラッシュ報告 |  |  |
| `privacySampleMessage` | privacy | (nhóm: privacy) | Không lưu được "Họp ngân sách quý 1" của quan@example.com, token=eyJhbGciOiJIUzI1NiJ9.abc.def | Couldn't save "Q1 budget meeting" for quan@example.com, token=eyJhbGciOiJIUzI1NiJ9.abc.def | quan@example.com の「第1四半期の予算会議」を保存できませんでした。token=eyJhbGciOiJIUzI1NiJ9.abc.def |  |  |
| `privacySampleStack` | privacy | (nhóm: privacy) | #0      NoteRepo.save (package:best_note/data/note_repo.dart:42:7)<br>#1      EditorState.onSave (package:best_note/features/editor/editor_page.dart:118:5) | #0      NoteRepo.save (package:best_note/data/note_repo.dart:42:7)<br>#1      EditorState.onSave (package:best_note/features/editor/editor_page.dart:118:5) | #0      NoteRepo.save (package:best_note/data/note_repo.dart:42:7)<br>#1      EditorState.onSave (package:best_note/features/editor/editor_page.dart:118:5) |  | en giống vi; ja giống vi |
| `privacyMineHead` | privacy | (nhóm: privacy) | Báo lỗi của bạn | Your crash reports | あなたのクラッシュ報告 |  |  |
| `privacyNone` | privacy | (nhóm: privacy) | Chưa có báo lỗi nào trên máy. | No crash reports on this device. | この端末にクラッシュ報告はありません。 |  |  |
| `privacyViewSample` | privacy | (nhóm: privacy) | Xem một báo lỗi | See a crash report | クラッシュ報告を見る |  |  |
| `privacyClear` | privacy | (nhóm: privacy) | Xóa báo lỗi trên máy | Delete crash reports on this device | この端末のクラッシュ報告を削除 |  |  |
| `privacyClose` | privacy | (nhóm: privacy) | Đóng | Close | 閉じる |  |  |
| `privacyOpenUsage` | privacy | (nhóm: privacy) | Chia sẻ dữ liệu sử dụng | Share usage data | 利用データを共有 |  |  |
| `privacyCrashFoot` | privacy | (nhóm: privacy) | Ngoại tuyến: báo lỗi lưu trên máy (có giới hạn dung lượng) và gửi khi có mạng, nếu bạn đã đồng ý. | Offline: crash reports are kept on the device (with a size limit) and sent when you're online, if you've agreed. | オフライン時: クラッシュ報告は端末に保存され（容量に上限あり）、同意済みであればオンラインになると送信されます。 |  |  |
| `privacyFeaturesTitle` | privacy | (nhóm: privacy) | Tính năng của app | App features | アプリの機能 |  |  |
| `privacyAllOn` | privacy | (nhóm: privacy) | Mọi tính năng đang bật | All features are on | すべての機能がオンです |  |  |
| `privacyAllOnText` | privacy | (nhóm: privacy) | Hiện không có tính năng nào bị người vận hành tạm tắt. | No feature is currently paused by the operator. | 現在、運営者が一時停止している機能はありません。 |  |  |
| `privacySomeOff` | privacy | (nhóm: privacy) | Tính năng tạm thời tắt | Features temporarily off | 一時的にオフの機能 |  |  |
| `privacyOffText` | privacy | (nhóm: privacy) | Người vận hành đã tạm tắt các tính năng này. Chúng sẽ tự bật lại khi sự cố được xử lý. | The operator has paused these features. They turn back on automatically once the issue is fixed. | 運営者がこれらの機能を一時停止しています。問題が解決すると自動的にオンに戻ります。 |  |  |
| `privacyWorking` | privacy | (nhóm: privacy) | Vẫn dùng bình thường | Still working normally | 通常どおり利用できるもの |  |  |
| `privacySyncSafe` | privacy | (nhóm: privacy) | Dữ liệu và các thay đổi đang chờ gửi vẫn an toàn trên máy. Chúng được gửi khi tính năng bật lại. | Your data and changes waiting to be sent are safe on the device. They are sent when the feature turns back on. | データと送信待ちの変更は端末上で安全に保持されます。機能がオンに戻ると送信されます。 |  |  |
| `privacyRecheck` | privacy | (nhóm: privacy) | Kiểm tra lại | Check again | もう一度確認 |  |  |
| `privacyNeedNet` | privacy | (nhóm: privacy) | Cần mạng để kiểm tra lại. | You need a connection to check again. | 再確認にはネットワーク接続が必要です。 |  |  |
| `privacyCheckFailed` | privacy | (nhóm: privacy) | Chưa kiểm tra được. Giữ nguyên trạng thái hiện tại. | Couldn't check. The current state is unchanged. | 確認できませんでした。現在の状態は変わりません。 |  |  |
| `appLockFailed` | app | (nhóm: app) | Xác thực chưa thành công. Hãy thử lại. | Authentication failed. Please try again. | 認証に失敗しました。もう一度お試しください。 |  |  |
| `appLockTooMany` | app | (nhóm: app) | Thử sai quá nhiều lần. Hãy đợi một lúc rồi thử lại. | Too many wrong attempts. Wait a moment and try again. | 失敗が多すぎます。しばらく待ってからもう一度お試しください。 |  |  |
| `appLockUnavailable` | app | (nhóm: app) | Thiết bị chưa bật khóa màn hình hoặc sinh trắc học. | This device has no screen lock or biometrics turned on. | この端末では画面ロックまたは生体認証がオンになっていません。 |  |  |
| `appLockLockedTitle` | app | (nhóm: app) | Ứng dụng đã khóa | The app is locked | アプリはロックされています |  |  |
| `appLockLockedSub` | app | (nhóm: app) | Xác thực để tiếp tục xem ghi chú. | Authenticate to keep viewing your notes. | ノートを見続けるには認証してください。 |  |  |
| `appLockUnlock` | app | (nhóm: app) | Mở khóa | Unlock | ロック解除 |  |  |
| `appLockAuthenticating` | app | (nhóm: app) | Đang xác thực… | Authenticating… | 認証中… |  |  |
| `featureOffText` | feature | (nhóm: feature) | Người vận hành đã tạm tắt tính năng này. Lịch và ghi chú của không gian làm việc vẫn dùng bình thường. | The operator has paused this feature. The workspace's calendar and notes keep working normally. | 運営者がこの機能を一時停止しています。ワークスペースのカレンダーとノートは通常どおり使えます。 |  |  |
| `featureOffRecheck` | feature | (nhóm: feature) | Kiểm tra lại | Check again | もう一度確認 |  |  |
| `featureOffDetails` | feature | (nhóm: feature) | Xem tính năng đang tắt | See features that are off | オフの機能を見る |  |  |
| `featureOffNeedNet` | feature | (nhóm: feature) | Cần mạng để kiểm tra lại. | You need a connection to check again. | 再確認にはネットワーク接続が必要です。 |  |  |
| `featureOffFailed` | feature | (nhóm: feature) | Chưa kiểm tra được. Giữ nguyên trạng thái hiện tại. | Couldn't check. The current state is unchanged. | 確認できませんでした。現在の状態は変わりません。 |  |  |
| `privacyStatusNone` | privacy | (nhóm: privacy) | Bạn chưa chọn. App chưa gửi gì về dữ liệu sử dụng. | You haven't chosen yet. The app hasn't sent any usage data. | まだ選択していません。アプリは利用データを何も送信していません。 |  |  |
| `privacyStatusPolicyChanged` | privacy | (nhóm: privacy) | Chính sách đã đổi. Hãy xem lại lựa chọn của bạn. | The policy has changed. Please review your choice. | ポリシーが変更されました。選択内容を見直してください。 |  |  |
| `privacyStatusOff` | privacy | (nhóm: privacy) | Không chia sẻ dữ liệu sử dụng. App không gửi gì. | Not sharing usage data. The app sends nothing. | 利用データを共有していません。アプリは何も送信しません。 |  |  |
| `privacyStatusBoth` | privacy | (nhóm: privacy) | Đang chia sẻ dữ liệu sử dụng ẩn danh và báo lỗi. | Sharing anonymous usage data and crash reports. | 匿名の利用データとクラッシュ報告を共有中です。 |  |  |
| `privacyStatusUsageOnly` | privacy | (nhóm: privacy) | Đang chia sẻ dữ liệu sử dụng ẩn danh. Báo lỗi tắt. | Sharing anonymous usage data. Crash reports are off. | 匿名の利用データを共有中です。クラッシュ報告はオフです。 |  |  |
| `privacyFeatureGcal` | privacy | (nhóm: privacy) | Lịch Google | Google Calendar | Googleカレンダー |  |  |
| `privacyFeatureSync` | privacy | (nhóm: privacy) | Đồng bộ | Sync | 同期 |  |  |
| `privacyFeatureNotes` | privacy | (nhóm: privacy) | Ghi chú | Notes | ノート |  |  |
| `privacyFeatureCalendar` | privacy | (nhóm: privacy) | Lịch của không gian làm việc | Workspace calendar | ワークスペースのカレンダー |  |  |
| `privacySends1` | privacy | (nhóm: privacy) | Phiên bản app, hệ điều hành, mẫu máy | App version, operating system, device model | アプリのバージョン、OS、端末モデル |  |  |
| `privacySends2` | privacy | (nhóm: privacy) | Dấu vết lỗi: tên hàm và dòng mã | Error trace: function names and lines of code | エラーの記録: 関数名とコードの行 |  |  |
| `privacySends3` | privacy | (nhóm: privacy) | Thời điểm xảy ra, mã thiết bị ẩn danh | When it happened, an anonymous device ID | 発生時刻、匿名の端末ID |  |  |
| `privacyNever1` | privacy | (nhóm: privacy) | Nội dung ghi chú, tiêu đề, bình luận | Note content, titles, comments | ノートの内容、タイトル、コメント |  |  |
| `privacyNever2` | privacy | (nhóm: privacy) | Email, tên, mã đăng nhập (token) | Email, name, sign-in token | メール、名前、サインイン用トークン |  |  |
| `logoutDoneTitle` | logout | (nhóm: logout) | Đã đăng xuất | Signed out | サインアウトしました |  |  |
| `logoutDoneText` | logout | (nhóm: logout) | Dữ liệu của tài khoản vẫn nằm trên máy này; đăng nhập lại để dùng tiếp. | Your account's data stays on this device; sign in again to keep using it. | アカウントのデータはこの端末に残っています。再度サインインすると続けて使えます。 |  |  |
| `logoutCleanText` | logout | (nhóm: logout) | Mọi thay đổi đã được đồng bộ. Dữ liệu của tài khoản vẫn nằm trên máy này; đăng nhập lại là thấy. | All changes are synced. Your account's data stays on this device; sign in again to see it. | すべての変更が同期済みです。アカウントのデータはこの端末に残り、再度サインインすると表示されます。 |  |  |
| `logoutDirtyText` | logout | (nhóm: logout) | Còn thay đổi chưa gửi lên máy chủ. Đăng xuất không xóa chúng, nhưng chúng chỉ nằm trên máy này cho tới khi gửi được. | Some changes have not reached the server. Signing out does not delete them, but they stay only on this device until they are sent. | サーバーに未送信の変更があります。ログアウトしても削除されませんが、送信されるまではこの端末にだけあります。 |  |  |
| `logoutTitle` | logout | (nhóm: logout) | Đăng xuất khỏi thiết bị này? | Sign out of this device? | この端末からサインアウトしますか？ |  |  |
| `logoutAck` | logout | (nhóm: logout) | Tôi hiểu các thay đổi chưa gửi vẫn ở trên máy này và sẽ gửi khi đăng nhập lại | I understand unsent changes stay on this device and will be sent when I sign in again | 未送信の変更はこの端末に残り、再度サインインすると送信されることを理解しました |  |  |
| `logoutSyncing` | logout | (nhóm: logout) | Đang đồng bộ… | Syncing… | 同期中… |  |  |
| `logoutSyncAndOut` | logout | (nhóm: logout) | Đồng bộ rồi đăng xuất | Sync, then sign out | 同期してからサインアウト |  |  |
| `logoutSignOut` | logout | (nhóm: logout) | Đăng xuất | Sign out | サインアウト |  |  |
| `logoutLocalText` | logout | (nhóm: logout) | Bạn đang dùng chỉ trên máy này. Đăng xuất không xóa dữ liệu trên máy. | You are using this device only. Signing out does not delete data on this device. | この端末だけで利用中です。ログアウトしても端末のデータは削除されません。 |  |  |
| `logoutOffText` | logout | (nhóm: logout) | Đồng bộ đang tắt nên dữ liệu chỉ nằm trên máy này. Đăng xuất không xóa gì; đăng nhập lại là thấy. | Sync is off, so your data only lives on this device. Signing out deletes nothing; sign in again to see it. | 同期がオフのため、データはこの端末にだけあります。ログアウトしても削除されません。再ログインすると表示されます。 |  |  |
| `logoutSyncFailed` | logout | (nhóm: logout) | Chưa đồng bộ xong. Bạn vẫn đang đăng nhập: kiểm tra mạng rồi thử lại, hoặc xem Trung tâm đồng bộ. | Sync did not finish. You are still signed in: check the network and try again, or open the Sync center. | 同期が完了しませんでした。ログインしたままです。ネットワークを確認して再試行するか、同期センターを開いてください。 |  |  |
| `settingsSyncDisabled` | settings | (nhóm: settings) | Đồng bộ đang tắt | Sync is off | 同期はオフです |  |  |
| `settingsSyncLocalOnly` | settings | (nhóm: settings) | Chỉ trên máy này | This device only | この端末のみ |  |  |
| `logoutCancel` | logout | (nhóm: logout) | Hủy | Cancel | キャンセル |  |  |
| `skeletonCaption` | skeleton | (nhóm: skeleton) | Đang hiện dữ liệu đã lưu trên máy… | Showing the data saved on this device… | 端末に保存されたデータを表示中… |  |  |
| `skeletonLoadingNotes` | skeleton | (nhóm: skeleton) | Đang tải ghi chú | Loading notes | ノートを読み込み中 |  |  |
| `commentsTitle` | comments | (nhóm: comments) | Bình luận | Comments | コメント |  |  |
| `commentsBack` | comments | (nhóm: comments) | Quay lại ghi chú | Back to note | ノートに戻る |  |  |
| `commentsBackToList` | comments | (nhóm: comments) | Quay lại danh sách bình luận | Back to the comment list | コメント一覧に戻る |  |  |
| `commentsRetry` | comments | (nhóm: comments) | Thử lại | Try again | 再試行 |  |  |
| `commentsOffline` | comments | (nhóm: comments) | Ngoại tuyến — bình luận được giữ trên máy và gửi khi có mạng | Offline — comments are kept on the device and sent when you're online | オフライン — コメントは端末に保持され、オンラインになると送信されます |  |  |
| `commentsUnavailableTitle` | comments | (nhóm: comments) | Bình luận chưa khả dụng ở bản này | Comments aren't available in this version | このバージョンではコメントは利用できません |  |  |
| `commentsUnavailableText` | comments | (nhóm: comments) | Ghi chú vẫn dùng bình thường. Bình luận hiện chỉ có ở không gian chung; không gian cá nhân và ghi chú đang khóa chưa hỗ trợ. | Your notes work as usual. Comments are only available in shared workspaces for now; personal workspaces and locked notes are not supported yet. | ノートはこれまでどおり使えます。コメントは現在、共有ワークスペースでのみ利用できます。個人のワークスペースとロック中のノートにはまだ対応していません。 |  |  |
| `commentsLoadError` | comments | (nhóm: comments) | Không tải được bình luận | Couldn't load comments | コメントを読み込めませんでした |  |  |
| `commentsLoadErrorText` | comments | (nhóm: comments) | Kiểm tra kết nối rồi thử lại. | Check your connection and try again. | 接続を確認してもう一度お試しください。 |  |  |
| `commentsNoAccessTitle` | comments | (nhóm: comments) | Không có quyền truy cập | No access | アクセス権がありません |  |  |
| `commentsNoAccessText` | comments | (nhóm: comments) | Bạn không có quyền xem ghi chú này nên bình luận không được hiển thị. | You don't have permission to view this note, so its comments aren't shown. | このノートを閲覧する権限がないため、コメントは表示されません。 |  |  |
| `commentsToNotes` | comments | (nhóm: comments) | Về danh sách ghi chú | Back to notes | ノート一覧に戻る |  |  |
| `commentsFilterAll` | comments | (nhóm: comments) | Tất cả | All | すべて |  |  |
| `commentsFilterMine` | comments | (nhóm: comments) | Tôi đã viết | Written by me | 自分が書いた |  |  |
| `commentsFilterMentions` | comments | (nhóm: comments) | @ Nhắc tôi | @ Mentions me | @ 自分宛て |  |  |
| `commentsFilterOrphan` | comments | (nhóm: comments) | Mất neo | Orphaned | アンカー切れ |  |  |
| `commentsEmptyScope` | comments | (nhóm: comments) | Không có luồng nào khớp bộ lọc này. | No threads match this filter. | このフィルターに一致するスレッドはありません。 |  |  |
| `commentsOrphanBadge` | comments | (nhóm: comments) | Mất neo | Orphaned | アンカー切れ |  |  |
| `commentsEmptyTitle` | comments | (nhóm: comments) | Chưa có bình luận | No comments yet | コメントはまだありません |  |  |
| `commentsEmptyText` | comments | (nhóm: comments) | Thêm bình luận vào một đoạn để góp ý đúng chỗ. | Add a comment to a paragraph to give feedback right where it matters. | 段落にコメントを追加して、該当箇所に直接意見を伝えましょう。 |  |  |
| `commentsEmptyResolved` | comments | (nhóm: comments) | Chưa có bình luận nào đã xử lý. | No resolved comments yet. | 解決済みのコメントはまだありません。 |  |  |
| `commentsOrphans` | comments | (nhóm: comments) | Bình luận của đoạn đã xóa | Comments on deleted paragraphs | 削除された段落へのコメント |  |  |
| `commentsOrphansHint` | comments | (nhóm: comments) | Đoạn gốc đã bị xóa nhưng bình luận không mất: vẫn đọc, trả lời và xử lý được. | The original paragraph was deleted but the comments aren't lost: you can still read, reply and resolve them. | 元の段落は削除されましたが、コメントは失われていません。引き続き読み、返信し、解決できます。 |  |  |
| `commentsNewComment` | comments | (nhóm: comments) | Thêm bình luận | Add comment | コメントを追加 |  |  |
| `commentsViewerHint` | comments | (nhóm: comments) | Bạn chỉ xem được bình luận. Người bình luận trở lên mới thêm và trả lời được. | You can only view comments. Commenters and above can add and reply. | コメントの閲覧のみ可能です。コメント可以上のロールが追加・返信できます。 |  |  |
| `commentsResolvedBadge` | comments | (nhóm: comments) | Đã xử lý | Resolved | 解決済み |  |  |
| `commentsDeletedComment` | comments | (nhóm: comments) | Bình luận đã xóa | Comment deleted | コメントは削除されました |  |  |
| `commentsUnknownAuthor` | comments | (nhóm: comments) | Thành viên cũ | Former member | 元メンバー |  |  |
| `commentsMe` | comments | (nhóm: comments) | Bạn | You | あなた |  |  |
| `commentsEdited` | comments | (nhóm: comments) | đã sửa | edited | 編集済み |  |  |
| `commentsNewTitle` | comments | (nhóm: comments) | Thêm bình luận | Add comment | コメントを追加 |  |  |
| `commentsPickBlock` | comments | (nhóm: comments) | Chọn đoạn để bình luận | Choose a paragraph to comment on | コメントする段落を選択 |  |  |
| `commentsChangeBlock` | comments | (nhóm: comments) | Gắn vào đoạn khác | Attach to another paragraph | 別の段落に紐づける |  |  |
| `commentsNoBlocks` | comments | (nhóm: comments) | Ghi chú chưa có đoạn nào để bình luận. | The note has no paragraph to comment on yet. | コメントできる段落がまだありません。 |  |  |
| `commentsEmptyBlock` | comments | (nhóm: comments) | (đoạn trống) | (empty paragraph) | （空の段落） |  |  |
| `commentsBodyHint` | comments | (nhóm: comments) | Viết bình luận… | Write a comment… | コメントを書く… |  |  |
| `commentsSend` | comments | (nhóm: comments) | Gửi bình luận | Send comment | コメントを送信 |  |  |
| `commentsSending` | comments | (nhóm: comments) | Đang gửi… | Sending… | 送信中… |  |  |
| `commentsInvalid` | comments | (nhóm: comments) | Hãy viết nội dung bình luận. | Please write the comment text. | コメントの内容を入力してください。 |  |  |
| `commentsFailed` | comments | (nhóm: comments) | Chưa gửi được. Thử lại sau. | Couldn't send. Try again later. | 送信できませんでした。後でもう一度お試しください。 |  |  |
| `commentsForbidden` | comments | (nhóm: comments) | Bạn không có quyền bình luận. | You don't have permission to comment. | コメントする権限がありません。 |  |  |
| `commentsThreadTitle` | comments | (nhóm: comments) | Bình luận | Comments | コメント |  |  |
| `commentsThreadNotFound` | comments | (nhóm: comments) | Không tìm thấy luồng bình luận | Comment thread not found | コメントスレッドが見つかりません |  |  |
| `commentsThreadNotFoundText` | comments | (nhóm: comments) | Luồng này không còn trong ghi chú. | This thread is no longer in the note. | このスレッドはもうノートにありません。 |  |  |
| `commentsOrphanBanner` | comments | (nhóm: comments) | Đoạn gốc đã bị xóa — bình luận vẫn còn | The original paragraph was deleted — the comment is still here | 元の段落は削除されました — コメントは残っています |  |  |
| `commentsAttach` | comments | (nhóm: comments) | Gắn vào đoạn khác | Attach to another paragraph | 別の段落に紐づける |  |  |
| `commentsResolve` | comments | (nhóm: comments) | Đánh dấu đã xử lý | Mark as resolved | 解決済みにする |  |  |
| `commentsReopen` | comments | (nhóm: comments) | Mở lại | Reopen | 再度開く |  |  |
| `commentsReply` | comments | (nhóm: comments) | Gửi trả lời | Send reply | 返信を送信 |  |  |
| `commentsReplyHint` | comments | (nhóm: comments) | Trả lời… | Reply… | 返信… |  |  |
| `commentsEdit` | comments | (nhóm: comments) | Sửa | Edit | 編集 |  |  |
| `commentsDelete` | comments | (nhóm: comments) | Xóa | Delete | 削除 |  |  |
| `commentsSave` | comments | (nhóm: comments) | Lưu | Save | 保存 |  |  |
| `commentsCancel` | comments | (nhóm: comments) | Hủy | Cancel | キャンセル |  |  |
| `commentsEditTitle` | comments | (nhóm: comments) | Sửa bình luận | Edit comment | コメントを編集 |  |  |
| `commentsDeleteTitle` | comments | (nhóm: comments) | Xóa bình luận này? | Delete this comment? | このコメントを削除しますか？ |  |  |
| `commentsDeleteText` | comments | (nhóm: comments) | Bình luận được thay bằng "Bình luận đã xóa"; các trả lời khác vẫn còn. | The comment is replaced with "Comment deleted"; other replies stay. | コメントは「コメントは削除されました」に置き換わり、他の返信は残ります。 |  |  |
| `attachmentTitle` | attachment | (nhóm: attachment) | Tệp đính kèm | Attachments | 添付ファイル |  |  |
| `attachmentBack` | attachment | (nhóm: attachment) | Quay lại | Back | 戻る |  |  |
| `attachmentAdd` | attachment | (nhóm: attachment) | Thêm tệp | Add file | ファイルを追加 |  |  |
| `attachmentOffline` | attachment | (nhóm: attachment) | Ngoại tuyến — tệp mới xếp hàng, tự tải lên khi có mạng | Offline — new files are queued and upload automatically when you're online | オフライン — 新しいファイルはキューに入り、オンラインになると自動でアップロードされます |  |  |
| `attachmentLimits` | attachment | (nhóm: attachment) | Tối đa 25 MB mỗi tệp · PDF, Word, Excel, PowerPoint, ảnh, văn bản. | Up to 25 MB per file · PDF, Word, Excel, PowerPoint, images, text. | 1ファイル最大25 MB · PDF、Word、Excel、PowerPoint、画像、テキスト。 |  |  |
| `attachmentViewOnly` | attachment | (nhóm: attachment) | Bạn chỉ có quyền xem: xem được tệp, không thêm hay gỡ. | You can only view: you can open files but not add or remove them. | 閲覧のみの権限です。ファイルは開けますが、追加や削除はできません。 |  |  |
| `attachmentEmptyTitle` | attachment | (nhóm: attachment) | Chưa có tệp đính kèm | No attachments yet | 添付ファイルはまだありません |  |  |
| `attachmentEmptyText` | attachment | (nhóm: attachment) | Đính kèm PDF, Word, Excel, ảnh… để cả team cùng xem (tối đa 25 MB mỗi tệp). | Attach PDF, Word, Excel, images… so the whole team can see them (up to 25 MB per file). | PDF、Word、Excel、画像などを添付して、チーム全員で共有しましょう（1ファイル最大25 MB）。 |  |  |
| `attachmentEmptyTextSolo` | attachment | (nhóm: attachment) | Đính kèm PDF, Word, Excel, ảnh… (tối đa 25 MB mỗi tệp). | Attach PDF, Word, Excel, images… (up to 25 MB per file). | PDF、Word、Excel、画像などを添付できます（1ファイル最大25 MB）。 |  |  |
| `attachmentEmptyViewOnly` | attachment | (nhóm: attachment) | Ghi chú này chưa có tệp đính kèm. | This note has no attachments yet. | このノートには添付ファイルがまだありません。 |  |  |
| `attachmentErrorTitle` | attachment | (nhóm: attachment) | Chưa tải được tệp đính kèm | Couldn't load attachments | 添付ファイルを読み込めませんでした |  |  |
| `attachmentRetry` | attachment | (nhóm: attachment) | Thử lại | Try again | 再試行 |  |  |
| `attachmentWaiting` | attachment | (nhóm: attachment) | Chờ mạng để tải lên | Waiting for a connection to upload | アップロードのためネットワーク接続を待機中 |  |  |
| `attachmentFailed` | attachment | (nhóm: attachment) | Tải lên thất bại — ghi chú không bị ảnh hưởng | Upload failed — the note is not affected | アップロードに失敗しました — ノートには影響ありません |  |  |
| `attachmentPickerUnavailable` | attachment | (nhóm: attachment) | Chọn tệp chưa khả dụng trên bản này. | Picking files isn't available in this version. | このバージョンではファイルの選択は利用できません。 |  |  |
| `attachmentPermDenied` | attachment | (nhóm: attachment) | Chưa được phép truy cập tệp. Hãy cho phép trong Cài đặt của máy rồi thử lại. | File access isn't allowed yet. Allow it in your device Settings and try again. | ファイルへのアクセスが許可されていません。端末の設定で許可してからもう一度お試しください。 |  |  |
| `imageCameraUnsupported` | image | (nhóm: image) | Chụp ảnh trực tiếp chưa có ở bản này. Hãy chọn ảnh từ thư viện. | Taking a photo isn't available in this version yet. Pick a photo from your library instead. | このバージョンではまだ写真を撮影できません。ライブラリから写真を選んでください。 |  |  |
| `attachmentNoteFallback` | attachment | (nhóm: attachment) | Ghi chú | Note | ノート |  |  |
| `imageTitle` | image | (nhóm: image) | Ảnh trong ghi chú | Images in the note | ノート内の画像 |  |  |
| `imageLibrary` | image | (nhóm: image) | Thư viện | Library | ライブラリ |  |  |
| `imageCamera` | image | (nhóm: image) | Chụp ảnh | Take photo | 写真を撮る |  |  |
| `imageOffline` | image | (nhóm: image) | Ngoại tuyến — ảnh hiện trên máy bạn, người khác thấy sau khi tải lên | Offline — the image shows on your device; others see it after it uploads | オフライン — 画像はあなたの端末に表示され、アップロード後に他の人にも表示されます |  |  |
| `imageHint` | image | (nhóm: image) | Chạm ảnh để xem toàn màn hình · nhấn đúp hoặc chụm hai ngón để phóng. | Tap an image for full screen · double-tap or pinch to zoom. | 画像をタップで全画面表示 · ダブルタップまたはピンチで拡大。 |  |  |
| `imageViewOnly` | image | (nhóm: image) | Bạn chỉ có quyền xem: xem được ảnh nhưng không thêm hay xóa. | You can only view: you can see images but not add or delete them. | 閲覧のみの権限です。画像は見られますが、追加や削除はできません。 |  |  |
| `imageEmptyTitle` | image | (nhóm: image) | Chưa có ảnh nào | No images yet | 画像はまだありません |  |  |
| `imageEmptyText` | image | (nhóm: image) | Thêm ảnh từ thư viện hoặc chụp mới để cả team cùng xem (tối đa 25 MB mỗi ảnh). | Add an image from the library or take a new photo so the whole team can see it (up to 25 MB per image). | ライブラリから画像を追加するか新しく撮影して、チーム全員で共有しましょう（1枚最大25 MB）。 |  |  |
| `imageEmptyTextSolo` | image | (nhóm: image) | Thêm ảnh từ thư viện hoặc chụp mới (tối đa 25 MB mỗi ảnh). | Add an image from the library or take a new photo (up to 25 MB per image). | ライブラリから画像を追加するか、新しく撮影できます（1枚最大25 MB）。 |  |  |
| `imageEmptyViewOnly` | image | (nhóm: image) | Ghi chú này chưa có ảnh. | This note has no images yet. | このノートには画像がまだありません。 |  |  |
| `imageErrorTitle` | image | (nhóm: image) | Chưa tải được ảnh | Couldn't load images | 画像を読み込めませんでした |  |  |
| `imagePermTitle` | image | (nhóm: image) | Cần quyền truy cập máy ảnh và ảnh | Camera and photos access needed | カメラと写真へのアクセスが必要です |  |  |
| `imageLater` | image | (nhóm: image) | Để sau | Later | あとで |  |  |
| `imageHowToEnable` | image | (nhóm: image) | Xem cách bật | How to turn on | 有効にする方法 |  |  |
| `imageSettingsHint` | image | (nhóm: image) | Hãy bật quyền máy ảnh và ảnh trong Cài đặt hệ thống. | Please turn on camera and photos access in system Settings. | システム設定でカメラと写真へのアクセスをオンにしてください。 |  |  |
| `imagePickerUnavailable` | image | (nhóm: image) | Chọn ảnh chưa khả dụng trên bản này. | Picking images isn't available in this version. | このバージョンでは画像の選択は利用できません。 |  |  |
| `imageDeleted` | image | (nhóm: image) | Đã xóa ảnh khỏi ghi chú | Image removed from the note | ノートから画像を削除しました |  |  |
| `imageClose` | image | (nhóm: image) | Đóng | Close | 閉じる |  |  |
| `imagePrev` | image | (nhóm: image) | Ảnh trước | Previous image | 前の画像 |  |  |
| `imageNext` | image | (nhóm: image) | Ảnh sau | Next image | 次の画像 |  |  |
| `imageZoomIn` | image | (nhóm: image) | Phóng to | Zoom in | 拡大 |  |  |
| `imageZoomOut` | image | (nhóm: image) | Thu nhỏ | Zoom out | 縮小 |  |  |
| `imageDelete` | image | (nhóm: image) | Xóa ảnh khỏi ghi chú | Remove image from the note | ノートから画像を削除 |  |  |
| `commentsRepliesNone` | comments | (nhóm: comments) | Chưa có trả lời | No replies yet | 返信はまだありません |  |  |
| `attachmentCountNone` | attachment | (nhóm: attachment) | Chưa có tệp | No files | ファイルなし |  |  |
| `attachmentProblemBadName` | attachment | (nhóm: attachment) | Tên tệp không hợp lệ. Đổi tên rồi thử lại. | The file name isn't valid. Rename it and try again. | ファイル名が無効です。名前を変更してもう一度お試しください。 |  |  |
| `attachmentActionFailed` | attachment | (nhóm: attachment) | Chưa thực hiện được. Thử lại sau. | Couldn't do that. Try again later. | 実行できませんでした。後でもう一度お試しください。 |  |  |
| `imageDeleteFailed` | image | (nhóm: image) | Chưa xóa được ảnh. Thử lại sau. | Couldn't remove the image. Try again later. | 画像を削除できませんでした。後でもう一度お試しください。 |  |  |
| `authChooseSignedIn` | auth | (nhóm: auth) | Đăng nhập thành công | Signed in | ログインしました |  |  |
| `authChooseSignedInTrial` | auth | (nhóm: auth) | Đang dùng trên máy này (chưa đăng nhập tài khoản) | Using this device only (not signed in to an account) | この端末のみで利用中（アカウント未ログイン） |  |  |
| `authChooseJoinHintTrial` | auth | (nhóm: auth) | Bản thử chưa có máy chủ nên chưa mở được lời mời. Bạn vẫn tạo được không gian trên máy này. | The trial build has no server yet, so invitations cannot be opened. You can still create a workspace on this device. | 試用版にはまだサーバーがないため、招待は開けません。この端末上でワークスペースを作成することはできます。 |  |  |
| `authChooseTitle` | auth | (nhóm: auth) | Bắt đầu thế nào? | How do you want to start? | どのように始めますか？ |  |  |
| `authChooseLead` | auth | (nhóm: auth) | Bạn cần một không gian làm việc để lưu lịch và ghi chú cùng team. | You need a workspace to keep calendars and notes together with your team. | チームでカレンダーとノートを共有するには、ワークスペースが必要です。 |  |  |
| `authChooseLater` | auth | (nhóm: auth) | Để sau — vào app trước | Later — go to the app first | あとで — まずアプリへ |  |  |
| `authChooseLaterHint` | auth | (nhóm: auth) | Chưa tham gia không gian nào thì bạn sẽ thấy màn hình trống có hướng dẫn, không xem được dữ liệu của người khác. | Until you join a workspace you'll see an empty screen with guidance and can't see anyone else's data. | ワークスペースに参加するまでは、案内付きの空の画面が表示され、他の人のデータは見られません。 |  |  |
| `authChooseCreate` | auth | (nhóm: auth) | Tạo không gian làm việc | Create a workspace | ワークスペースを作成 |  |  |
| `authChooseCreateHint` | auth | (nhóm: auth) | Dành cho team mới: đặt tên, chọn màu, mời mọi người. | For new teams: name it, pick a color, invite people. | 新しいチーム向け：名前を付け、色を選び、メンバーを招待します。 |  |  |
| `authChooseJoin` | auth | (nhóm: auth) | Tôi có lời mời | I have an invitation | 招待を受け取りました |  |  |
| `authChooseJoinHint` | auth | (nhóm: auth) | Dán liên kết mời mà đồng đội gửi cho bạn. | Paste the invite link your teammate sent you. | チームメイトから届いた招待リンクを貼り付けてください。 |  |  |
| `authChooseJoinInput` | auth | (nhóm: auth) | Dán liên kết mời… | Paste invite link… | 招待リンクを貼り付け… |  |  |
| `authChooseJoinOpen` | auth | (nhóm: auth) | Xem lời mời | View invitation | 招待を表示 |  |  |
| `authConsentUserIdSample` | auth | (nhóm: auth) | "a91f…c3e (ẩn danh / anonymous)" | "a91f…c3e (anonymous)" | "a91f…c3e (匿名)" |  |  |
| `authConsentNoteTitle` | auth | (nhóm: auth) | Tiêu đề ghi chú | Note titles | ノートのタイトル |  |  |
| `authConsentNoteBody` | auth | (nhóm: auth) | Nội dung ghi chú | Note content | ノートの内容 |  |  |
| `authConsentComments` | auth | (nhóm: auth) | Bình luận | Comments | コメント |  |  |
| `authConsentEmailName` | auth | (nhóm: auth) | Email, tên | Email, name | メール、名前 |  |  |
| `authConsentAnonId` | auth | (nhóm: auth) | Mã ẩn danh | Anonymous ID | 匿名ID |  |  |
| `authConsentLead` | auth | (nhóm: auth) | Chọn nào cũng được và mọi tính năng vẫn dùng đầy đủ. Chưa chọn thì app chưa gửi gì cả. | Either choice is fine and every feature keeps working. Until you choose, the app sends nothing. | どちらを選んでもすべての機能を使えます。選ぶまでは何も送信されません。 |  |  |
| `authConsentOnlyMeasure` | auth | (nhóm: auth) | Chúng tôi chỉ đo | We only measure | 計測するのは次のものだけです |  |  |
| `authConsentMeasure1` | auth | (nhóm: auth) | Màn hình bạn mở, nút bạn chạm (ví dụ “tạo ghi chú”) | Screens you open and buttons you tap (for example “create note”) | 開いた画面とタップしたボタン（例：「ノート作成」） |  |  |
| `authConsentMeasure2` | auth | (nhóm: auth) | Mẫu máy, hệ điều hành, phiên bản app | Device model, operating system, app version | 端末の機種、OS、アプリのバージョン |  |  |
| `authConsentMeasure3` | auth | (nhóm: auth) | Mã ẩn danh, không phải email | An anonymous ID, not your email | メールではなく匿名ID |  |  |
| `authConsentNeverCollect` | auth | (nhóm: auth) | Không bao giờ thu | We never collect | 収集しないもの |  |  |
| `authConsentNever1` | auth | (nhóm: auth) | Nội dung và tiêu đề ghi chú, bình luận | Note content and titles, comments | ノートの内容とタイトル、コメント |  |  |
| `authConsentNever2` | auth | (nhóm: auth) | Tên người, email, tên không gian làm việc | People's names, emails, workspace names | 人の名前、メール、ワークスペース名 |  |  |
| `authConsentNever3` | auth | (nhóm: auth) | Vị trí, danh bạ, ảnh | Location, contacts, photos | 位置情報、連絡先、写真 |  |  |
| `authConsentWhyTitle` | auth | (nhóm: auth) | Để làm gì? | What for? | 何のため？ |  |  |
| `authConsentWhyText` | auth | (nhóm: auth) | Biết tính năng nào hay dùng, chỗ nào hay bị bỏ dở, để sửa app cho dễ dùng hơn. Không dùng để quảng cáo. | To see which features are used and where people give up, so we can make the app easier to use. Never used for advertising. | よく使われる機能や途中でやめられる箇所を知り、使いやすく改善するためです。広告には使いません。 |  |  |
| `authConsentWhoTitle` | auth | (nhóm: auth) | Ai nhận dữ liệu? | Who receives the data? | データを受け取るのは？ |  |  |
| `authConsentReadPolicy` | auth | (nhóm: auth) | Đọc chính sách quyền riêng tư | Read the privacy policy | プライバシーポリシーを読む |  |  |
| `authConsentHideSample` | auth | (nhóm: auth) | Ẩn sự kiện mẫu | Hide sample event | サンプルイベントを隠す |  |  |
| `authConsentShowSample` | auth | (nhóm: auth) | Xem một sự kiện mẫu | See a sample event | サンプルイベントを見る |  |  |
| `authConsentFooter` | auth | (nhóm: auth) | Nếu máy của bạn đang hạn chế theo dõi, app luôn tôn trọng cài đặt đó dù bạn chọn Đồng ý. Bạn đổi ý lúc nào cũng được ở Cài đặt › Quyền riêng tư. | If your device restricts tracking, the app always respects that setting even if you choose Agree. You can change your mind any time in Settings › Privacy. | 端末でトラッキングが制限されている場合は、同意を選んでもその設定を常に尊重します。設定 › プライバシーでいつでも変更できます。 |  |  |
| `authConsentDecline` | auth | (nhóm: auth) | Không đồng ý | Don't agree | 同意しない |  |  |
| `authConsentAgree` | auth | (nhóm: auth) | Đồng ý | Agree | 同意する |  |  |
| `authDelConfirmTitle` | auth | (nhóm: auth) | Xác nhận xóa | Confirm deletion | 削除の確認 |  |  |
| `authDelConfirmCancel` | auth | (nhóm: auth) | Hủy, giữ tài khoản | Cancel, keep my account | キャンセルしてアカウントを残す |  |  |
| `authDelConfirmVerified` | auth | (nhóm: auth) | Đã xác minh là bạn | Verified it's you | 本人確認済み |  |  |
| `authDelConfirmVerify` | auth | (nhóm: auth) | Xác minh đây là bạn | Verify it's you | 本人確認 |  |  |
| `authDelConfirmHoldTitle` | auth | (nhóm: auth) | Giữ nút để xóa tài khoản | Hold the button to delete your account | ボタンを長押ししてアカウントを削除 |  |  |
| `authDelConfirmHoldHint` | auth | (nhóm: auth) | Giữ khoảng 2 giây; thả sớm sẽ hủy | Hold for about 2 seconds; releasing early cancels | 約2秒間押し続けてください。途中で離すとキャンセルされます |  |  |
| `authDelConfirmTypeInstead` | auth | (nhóm: auth) | Không giữ được? Gõ xác nhận thay thế | Can't hold? Type to confirm instead | 長押しできませんか？代わりに入力で確認 |  |  |
| `authDelConfirmTypePrompt` | auth | (nhóm: auth) | Gõ “XÓA” để xác nhận | Type “DELETE” to confirm | 「削除」と入力して確認 |  |  |
| `authDelConfirmWord` | auth | (nhóm: auth) | XÓA | DELETE | 削除 |  |  |
| `authDelConfirmFinal` | auth | (nhóm: auth) | Xóa tài khoản vĩnh viễn | Permanently delete account | アカウントを完全に削除 |  |  |
| `authDelConfirmReauth` | auth | (nhóm: auth) | Đăng nhập lại bằng Google | Sign in again with Google | Googleで再ログイン |  |  |
| `authDelStepVerify` | auth | (nhóm: auth) | Xác minh | Verify | 確認 |  |  |
| `authDelStepHold` | auth | (nhóm: auth) | Giữ để xóa | Hold to delete | 長押しで削除 |  |  |
| `authDelHoldLabel` | auth | (nhóm: auth) | Giữ để xóa tài khoản | Hold to delete account | 長押ししてアカウントを削除 |  |  |
| `authDelDone1` | auth | (nhóm: auth) | Bản thử: chưa xóa gì thật, bạn chỉ bị đăng xuất khỏi thiết bị này | Trial build: nothing was really deleted; you were only signed out of this device | 試用版：実際には何も削除されず、この端末からログアウトしただけです |  |  |
| `authDelDone2` | auth | (nhóm: auth) | Chưa thu hồi quyền đăng nhập nào vì đây là bản không có máy chủ | No sign-in access was revoked because this build has no server | このビルドにはサーバーがないため、ログイン権限は取り消されていません |  |  |
| `authDelDoneTitle` | auth | (nhóm: auth) | Tài khoản đã được xóa | Your account was deleted | アカウントを削除しました |  |  |
| `authDelTrialBefore` | auth | (nhóm: auth) | Bản thử: sẽ không có gì bị xóa thật, bạn chỉ được đăng xuất khỏi thiết bị này | Trial build: nothing will really be deleted; you will only be signed out of this device | 試用版：実際には何も削除されず、この端末からログアウトするだけです |  |  |
| `authDelDoneTitleTrial` | auth | (nhóm: auth) | Đã đăng xuất (bản thử) | Signed out (trial build) | ログアウトしました（試用版） |  |  |
| `authDelDoneNote` | auth | (nhóm: auth) | Nếu đổi ý, bạn có thể đăng ký lại — nhưng đó sẽ là tài khoản mới, dữ liệu cũ không khôi phục được. | If you change your mind you can sign up again — but it will be a new account and the old data can't be restored. | 気が変わった場合は再登録できますが、新しいアカウントになり、以前のデータは復元できません。 |  |  |
| `authDelDoneBack` | auth | (nhóm: auth) | Về màn hình đăng nhập | Back to sign in | ログイン画面へ戻る |  |  |
| `authDelOwnerTitle` | auth | (nhóm: auth) | Xử lý không gian của bạn | Take care of your workspaces | ワークスペースの対応 |  |  |
| `authDelOwnerCancel` | auth | (nhóm: auth) | Hủy | Cancel | キャンセル |  |  |
| `authDelOwnerContinue` | auth | (nhóm: auth) | Tiếp tục | Continue | 続ける |  |  |
| `authDelOwnerBanner` | auth | (nhóm: auth) | Bạn là chủ sở hữu nên chưa xóa được tài khoản. Mỗi không gian cần một chủ sở hữu — hãy chuyển quyền hoặc xóa không gian. | You own workspaces, so the account can't be deleted yet. Each workspace needs an owner — transfer ownership or delete the workspace. | オーナーのため、まだアカウントを削除できません。各ワークスペースにはオーナーが必要です。権限を移すか、ワークスペースを削除してください。 |  |  |
| `authDelOwnerAllDone` | auth | (nhóm: auth) | Đã xử lý xong | All done | すべて完了 |  |  |
| `authDelOwnerSub` | auth | (nhóm: auth) | Mỗi không gian cần một chủ sở hữu hoặc bị xóa | Each workspace needs an owner or must be deleted | 各ワークスペースにはオーナーが必要です。または削除してください |  |  |
| `authDelOwnerTransfer` | auth | (nhóm: auth) | Chuyển quyền | Transfer ownership | 権限を移す |  |  |
| `authDelOwnerDelete` | auth | (nhóm: auth) | Xóa không gian | Delete workspace | ワークスペースを削除 |  |  |
| `authDelOwnerRoleEditor` | auth | (nhóm: auth) | Người chỉnh sửa | Editor | 編集者 |  |  |
| `authAuthBack` | auth | (nhóm: auth) | Quay lại | Back | 戻る |  |  |
| `authIntroTitle1` | auth | (nhóm: auth) | Cả team dùng chung ghi chú | The whole team shares notes | チームでノートを共有 |  |  |
| `authIntroTitle2` | auth | (nhóm: auth) | Lịch và ghi chú đi liền nhau | Calendar and notes go together | カレンダーとノートが一体に |  |  |
| `authIntroTitle3` | auth | (nhóm: auth) | Mất mạng vẫn làm việc | Keep working offline | オフラインでも作業できる |  |  |
| `authIntroText1` | auth | (nhóm: auth) | Bật đồng bộ là mọi người trong không gian thấy cùng một bản. | Turn on sync and everyone in the workspace sees the same copy. | 同期をオンにすると、ワークスペースの全員が同じ内容を見られます。 |  |  |
| `authIntroText2` | auth | (nhóm: auth) | Mỗi sự kiện có sẵn một trang ghi chú: chương trình, quyết định, công việc. | Every event comes with a note page: agenda, decisions, tasks. | すべてのイベントにノートページが付属：議題、決定事項、タスク。 |  |  |
| `authIntroText3` | auth | (nhóm: auth) | Cứ viết và sửa trên máy; khi đã bật đồng bộ, thay đổi tự gửi đi lúc có mạng. | Just write and edit on your device; with sync on, changes are sent when you're online. | そのまま書いて編集するだけ。同期がオンなら、オンライン時に変更が自動で送信されます。 |  |  |
| `authIntroSkip` | auth | (nhóm: auth) | Bỏ qua | Skip | スキップ |  |  |
| `authIntroStart` | auth | (nhóm: auth) | Bắt đầu | Get started | はじめる |  |  |
| `authIntroNext` | auth | (nhóm: auth) | Tiếp | Next | 次へ |  |  |
| `authDemoAvatarJa` | auth | (nhóm: auth) | 田 | 田 | 田 |  | en giống vi; ja giống vi |
| `authDemoMeetingTitle` | auth | (nhóm: auth) | Họp kế hoạch quý 4 | Q4 planning meeting | Q4計画会議 |  |  |
| `authDemoMeetingGoal` | auth | (nhóm: auth) | Mục tiêu: ra bản beta trước 15/12 | Goal: ship the beta before 15/12 | 目標：12月15日までにベータ版をリリース |  |  |
| `authDemoJaComment` | auth | (nhóm: auth) | 日本語UIの確認お願い | 日本語UIの確認お願い | 日本語UIの確認お願い |  | en giống vi; ja giống vi |
| `authIntroEventLine` | auth | (nhóm: auth) | 09:00  Họp kế hoạch quý 4 | 09:00  Q4 planning meeting | 09:00  Q4計画会議 |  |  |
| `authDemoRoom` | auth | (nhóm: auth) | Phòng Sen · 3F | Lotus Room · 3F | ロータスルーム · 3F |  |  |
| `authIntroEventNotes` | auth | (nhóm: auth) | Ghi chú của sự kiện | Event notes | イベントのノート |  |  |
| `authDemoTask1` | auth | (nhóm: auth) | Chốt phạm vi | Lock the scope | スコープを確定 |  |  |
| `authDemoTask2` | auth | (nhóm: auth) | Gửi báo giá cho Kuma | Send Kuma the quote | Kumaに見積もりを送る |  |  |
| `authDemoJaTask` | auth | (nhóm: auth) | 議事録を共有する | 議事録を共有する | 議事録を共有する |  | en giống vi; ja giống vi |
| `authIntroSynced` | auth | (nhóm: auth) | Đã đồng bộ | Synced | 同期済み |  |  |
| `authIntroOnline` | auth | (nhóm: auth) | Đang có mạng | Online | オンライン |  |  |
| `authIntroTryOffline` | auth | (nhóm: auth) | Thử tắt mạng | Try going offline | オフラインにしてみる |  |  |
| `authLoginErrNetwork` | auth | (nhóm: auth) | Không có mạng. Kiểm tra kết nối rồi thử lại. | No connection. Check your network and try again. | ネットワークに接続されていません。接続を確認してもう一度お試しください。 |  |  |
| `authLoginErrDeleted` | auth | (nhóm: auth) | Tài khoản này đã bị xóa. | This account was deleted. | このアカウントは削除されました。 |  |  |
| `authLoginErrExpired` | auth | (nhóm: auth) | Phiên đăng nhập đã hết hạn. Hãy đăng nhập lại. | Your session expired. Please sign in again. | セッションの有効期限が切れました。もう一度ログインしてください。 |  |  |
| `authLoginErrUnknown` | auth | (nhóm: auth) | Đăng nhập chưa thành công. Hãy thử lại. | Couldn't sign in. Please try again. | ログインできませんでした。もう一度お試しください。 |  |  |
| `authLoginTitle` | auth | (nhóm: auth) | Chào mừng bạn | Welcome | ようこそ |  |  |
| `authLoginLead` | auth | (nhóm: auth) | Đăng nhập để cả team cùng xem lịch và ghi chú. | Sign in so your whole team can see calendars and notes. | ログインして、チーム全員でカレンダーとノートを見られるようにしましょう。 |  |  |
| `authLoginLocalButton` | auth | (nhóm: auth) | Dùng trên máy này | Use on this device | この端末で使う |  |  |
| `authLoginLocalNote` | auth | (nhóm: auth) | Ghi chú và dữ liệu của bạn ở lại trong máy này, chưa đồng bộ lên đám mây. Đăng nhập tài khoản sẽ có khi bản này hỗ trợ đồng bộ. | Your notes and data stay on this device and aren’t synced to the cloud yet. Signing in with an account will come when this version supports sync. | ノートとデータはこの端末にのみ保存され、まだクラウドには同期されません。アカウントでのログインは、同期に対応した時点で利用できます。 |  |  |
| `authLoginAgreePre` | auth | (nhóm: auth) | Khi tiếp tục, bạn đồng ý với  | By continuing, you agree to the  | 続行すると、 |  |  |
| `authLoginAnd` | auth | (nhóm: auth) |  và  |  and  | と |  |  |
| `authLoginPrivacyLink` | auth | (nhóm: auth) | Chính sách quyền riêng tư | Privacy Policy | プライバシーポリシー |  |  |
| `authProfileTzHanoi` | auth | (nhóm: auth) | Hà Nội · Asia/Ho_Chi_Minh (UTC+7) | Hanoi · Asia/Ho_Chi_Minh (UTC+7) | ハノイ · Asia/Ho_Chi_Minh (UTC+7) |  |  |
| `authProfileTzTokyo` | auth | (nhóm: auth) | 東京 · Asia/Tokyo (UTC+9) | Tokyo · Asia/Tokyo (UTC+9) | 東京 · Asia/Tokyo (UTC+9) |  | ja giống vi |
| `authProfileTitle` | auth | (nhóm: auth) | Hồ sơ | Profile | プロフィール |  |  |
| `authProfileName` | auth | (nhóm: auth) | Tên hiển thị | Display name | 表示名 |  |  |
| `authProfileEmailHelp` | auth | (nhóm: auth) | Lấy từ tài khoản Google, không sửa ở đây. | Taken from your Google account; not editable here. | Googleアカウントから取得しており、ここでは編集できません。 |  |  |
| `authProfileLanguage` | auth | (nhóm: auth) | Ngôn ngữ | Language | 言語 |  |  |
| `authProfileLanguageHelp` | auth | (nhóm: auth) | Cùng một giá trị với Cài đặt › Ngôn ngữ. | Same value as Settings › Language. | 設定 › 言語と同じ値です。 |  |  |
| `authProfileTz` | auth | (nhóm: auth) | Múi giờ | Time zone | タイムゾーン |  |  |
| `authProfileAccountHead` | auth | (nhóm: auth) | TÀI KHOẢN | ACCOUNT | アカウント |  |  |
| `authProfileLogout` | auth | (nhóm: auth) | Đăng xuất | Sign out | ログアウト |  |  |
| `authProfileUndo` | auth | (nhóm: auth) | Hoàn tác | Undo | 元に戻す |  |  |
| `authProfileSave` | auth | (nhóm: auth) | Lưu | Save | 保存 |  |  |
| `authProfileSaved` | auth | (nhóm: auth) | Đã lưu hồ sơ | Profile saved | プロフィールを保存しました |  |  |
| `authProfileNotShared` | auth | (nhóm: auth) | Đã lưu trên máy này. Tên sẽ tự cập nhật lên tài khoản khi có mạng | Saved on this device. Your account name will update when you’re back online | この端末に保存しました。オンラインになるとアカウントの名前が自動で更新されます |  |  |
| `authProfileNameEmpty` | auth | (nhóm: auth) | Vui lòng nhập tên hiển thị | Please enter a display name | 表示名を入力してください |  |  |
| `authProfileNameTooLong` | auth | (nhóm: auth) | Tên quá dài (tối đa 40 ký tự) | Name is too long (40 characters max) | 名前が長すぎます（最大40文字） |  |  |
| `authExpiredDeletedTitle` | auth | (nhóm: auth) | Tài khoản không còn tồn tại | This account no longer exists | アカウントは存在しません |  |  |
| `authExpiredTitle` | auth | (nhóm: auth) | Phiên đăng nhập đã hết hạn | Your session expired | セッションの有効期限が切れました |  |  |
| `authExpiredDeletedLead` | auth | (nhóm: auth) | Tài khoản này đã bị xóa nên không thể vào tiếp. Bạn có thể đăng nhập bằng tài khoản khác. | This account was deleted so you can't continue. You can sign in with another account. | このアカウントは削除されたため続行できません。別のアカウントでログインできます。 |  |  |
| `authExpiredLead` | auth | (nhóm: auth) | Hãy đăng nhập lại để tiếp tục. Chỉ mất vài giây. | Sign in again to continue. It only takes a few seconds. | 続けるには再度ログインしてください。数秒で完了します。 |  |  |
| `authExpiredKept` | auth | (nhóm: auth) | Dữ liệu trên máy vẫn còn. Thay đổi chưa đồng bộ (nếu có) sẽ được gửi sau khi bạn đăng nhập lại. | Your data on this device is still here. Any unsynced changes will be sent after you sign in again. | 端末内のデータは残っています。未同期の変更がある場合は、再ログイン後に送信されます。 |  |  |
| `authExpiredSigningIn` | auth | (nhóm: auth) | Đang đăng nhập… | Signing in… | ログイン中… |  |  |
| `authExpiredContinueWith` | auth | (nhóm: auth) | Tiếp tục với | Continue with | 続ける： |  |  |
| `authExpiredOther` | auth | (nhóm: auth) | Dùng cách đăng nhập khác | Use another way to sign in | 別の方法でログイン |  |  |
| `authExpiredFooter` | auth | (nhóm: auth) | Vì lý do an toàn, app hỏi lại sau một thời gian dài không dùng. | For safety, the app asks again after a long time unused. | 安全のため、長時間使われないと再度確認します。 |  |  |
| `authWelcomeLead` | auth | (nhóm: auth) | Lịch và ghi chú cho cả team — dùng chung ghi chú, cùng lên lịch, mất mạng vẫn làm việc. | Calendar and notes for the whole team — share notes, schedule together, keep working offline. | チーム全員のためのカレンダーとノート — ノートを共有し、一緒に予定を立て、オフラインでも作業できます。 |  |  |
| `authWelcomeDate` | auth | (nhóm: auth) | Thứ Tư, 21/10/2026 · 14:30 | Wednesday, 21/10/2026 · 14:30 | 2026年10月21日 水曜日 · 14:30 |  |  |
| `authWelcomeLangLabel` | auth | (nhóm: auth) | Ngôn ngữ:  | Language:  | 言語： |  |  |
| `authWelcomeChangeLang` | auth | (nhóm: auth) | Đổi ngôn ngữ | Change language | 言語を変更 |  |  |
| `authWelcomeLangHint` | auth | (nhóm: auth) | Đã chọn sẵn theo ngôn ngữ của máy. Chạm ngôn ngữ khác để xem thử ngay. | Preselected from your device language. Tap another language to preview it right away. | 端末の言語に合わせて選択済みです。別の言語をタップすると、すぐに試せます。 |  |  |
| `authWelcomeLangNote` | auth | (nhóm: auth) | Ghi chú bạn viết giữ nguyên, không bị dịch. Đổi lại được trong Cài đặt. | The notes you write stay as they are, never translated. You can change this in Settings. | 書いたノートはそのまま保たれ、翻訳されません。設定で変更できます。 |  |  |
| `authWelcomeToday` | auth | (nhóm: auth) | Hôm nay | Today | 今日 |  |  |
| `authWelcomeNotes` | auth | (nhóm: auth) | Ghi chú | Notes | ノート |  |  |
| `authWelcomeNotesCount` | auth | (nhóm: auth) | 3 ghi chú | 3 notes | ノート3件 |  |  |
| `authWelcomeRow1Sub` | auth | (nhóm: auth) | Công việc: Gửi báo giá | Task: Send the quote | タスク：見積もりを送る |  |  |
| `authDemoJaNote` | auth | (nhóm: auth) | 顧客インタビューまとめ | 顧客インタビューまとめ | 顧客インタビューまとめ |  | en giống vi; ja giống vi |
| `authWelcomeCreate` | auth | (nhóm: auth) | Tạo ghi chú | Create note | ノートを作成 |  |  |
| `authSignInGoogle` | auth | (nhóm: auth) | Đăng nhập bằng Google | Sign in with Google | Googleでログイン |  |  |
| `authSignInApple` | auth | (nhóm: auth) | Đăng nhập bằng Apple | Sign in with Apple | Appleでログイン |  |  |
| `authLoginAgreePost` | auth | (nhóm: auth) | . | . | に同意したことになります。 |  |  |
| `syncConflictDoneTitle` | sync | (nhóm: sync) | Xung đột này đã được xử lý | This conflict has been handled | この競合は処理済みです |  |  |
| `syncConflictDoneBody` | sync | (nhóm: sync) | Không còn gì cần gộp ở đây. | Nothing left to merge here. | ここでマージするものはありません。 |  |  |
| `syncBack` | sync | (nhóm: sync) | Quay lại | Back | 戻る |  |  |
| `syncMergeTitle` | sync | (nhóm: sync) | Gộp thay đổi | Merge changes | 変更をマージ |  |  |
| `syncConflictLabel` | sync | (nhóm: sync) | Xung đột | Conflict | 競合 |  |  |
| `syncConflictLoadFail` | sync | (nhóm: sync) | Chưa mở được xung đột | Couldn't open this conflict | 競合を開けませんでした |  |  |
| `syncYourChangesSafe` | sync | (nhóm: sync) | Thay đổi của bạn vẫn an toàn trên máy. | Your changes are still safe on this device. | 変更はこの端末に安全に保存されています。 |  |  |
| `syncRetry` | sync | (nhóm: sync) | Thử lại | Try again | もう一度試す |  |  |
| `syncLater` | sync | (nhóm: sync) | Để sau | Later | あとで |  |  |
| `syncSaveMerge` | sync | (nhóm: sync) | Lưu bản gộp | Save merged version | マージ版を保存 |  |  |
| `syncMergedTitle` | sync | (nhóm: sync) | Đã gộp xong | Merge complete | マージが完了しました |  |  |
| `syncMergedBody` | sync | (nhóm: sync) | Bản gộp đã lưu trên máy và sẽ được gửi lên máy chủ khi có mạng. | The merged version is saved on this device and will be sent to the server when you're online. | マージ版はこの端末に保存され、オンラインになるとサーバーへ送信されます。 |  |  |
| `syncMergeSaveFail` | sync | (nhóm: sync) | Chưa lưu được bản gộp. Thử lại nhé. | Couldn't save the merged version. Please try again. | マージ版を保存できませんでした。もう一度お試しください。 |  |  |
| `syncPillMine` | sync | (nhóm: sync) | Của bạn | Yours | あなたの分 |  |  |
| `syncPillTheirs` | sync | (nhóm: sync) | Của đồng đội | Teammate's | チームメイトの分 |  |  |
| `syncPillAuto` | sync | (nhóm: sync) | Tự gộp | Auto-merged | 自動マージ |  |  |
| `syncPanelMineTitle` | sync | (nhóm: sync) | Bản của bạn | Your version | あなたの版 |  |  |
| `syncPanelMineSub` | sync | (nhóm: sync) | Thay đổi trên máy này | Changes on this device | この端末での変更 |  |  |
| `syncPanelTheirsTitle` | sync | (nhóm: sync) | Bản của đồng đội | Teammate's version | チームメイトの版 |  |  |
| `syncPanelTheirsSub` | sync | (nhóm: sync) | Bản đã có trên máy chủ | Version already on the server | サーバー上の版 |  |  |
| `syncKeptAll` | sync | (nhóm: sync) | chỉnh sửa đều có trong bản gộp — không mất chữ nào | edits are all in the merged version — nothing lost | 件の編集がすべてマージ版に含まれています。失われた文字はありません |  |  |
| `syncKeptSome` | sync | (nhóm: sync) | chỉnh sửa trong bản gộp. Phần còn lại sẽ không có trong bản gộp. | edits in the merged version. The rest won't be in it. | 件の編集がマージ版に含まれています。残りは含まれません。 |  |  |
| `syncReviewHint` | sync | (nhóm: sync) | Bạn có thể xem lại bản của bạn và bản của đồng đội ở các tab phía trên trước khi lưu. | You can review your version and your teammate's in the tabs above before saving. | 保存する前に、上のタブであなたの版とチームメイトの版を確認できます。 |  |  |
| `syncTabMerge` | sync | (nhóm: sync) | Bản gộp | Merged | マージ版 |  |  |
| `syncTheirsInitial` | sync | (nhóm: sync) | Đ | T | チ |  |  |
| `syncMineInitial` | sync | (nhóm: sync) | B | Y | 私 |  |  |
| `syncOverlapChip` | sync | (nhóm: sync) | Trùng chỗ | Overlap | 重複 |  |  |
| `syncMergePanelTitle` | sync | (nhóm: sync) | Bản gộp (sẽ lưu) | Merged version (will be saved) | マージ版（保存されます） |  |  |
| `syncMergePanelSub` | sync | (nhóm: sync) | Chọn cách gộp ở các chỗ trùng | Choose how to merge the overlaps | 重複部分のマージ方法を選択 |  |  |
| `syncKeepBoth` | sync | (nhóm: sync) | Giữ cả hai | Keep both | 両方を残す |  |  |
| `syncPendingAllSentTitle` | sync | (nhóm: sync) | Mọi thay đổi đã được gửi | All changes have been sent | すべての変更を送信しました |  |  |
| `syncBackToCenter` | sync | (nhóm: sync) | Về trung tâm đồng bộ | Back to sync center | 同期センターへ戻る |  |  |
| `syncWaitNetwork` | sync | (nhóm: sync) | Chờ có mạng | Waiting for network | ネットワーク待ち |  |  |
| `syncSending` | sync | (nhóm: sync) | Đang gửi… | Sending… | 送信中… |  |  |
| `syncSyncNow` | sync | (nhóm: sync) | Đồng bộ ngay | Sync now | 今すぐ同期 |  |  |
| `syncPendingOfflineBanner` | sync | (nhóm: sync) | Ngoại tuyến — thay đổi nằm trong hàng đợi | Offline — changes are in the queue | オフライン — 変更はキューにあります |  |  |
| `syncPendingOnlineBanner` | sync | (nhóm: sync) | Có mạng — tự đồng bộ | Online — syncing automatically | オンライン — 自動で同期します |  |  |
| `syncQueueTitle` | sync | (nhóm: sync) | Hàng đợi | Queue | キュー |  |  |
| `syncQueueLoadFail` | sync | (nhóm: sync) | Chưa đọc được hàng đợi | Couldn't read the queue | キューを読み込めませんでした |  |  |
| `syncQueueLoadFailBody` | sync | (nhóm: sync) | Thay đổi của bạn vẫn an toàn trên máy. Hãy thử lại sau ít giây. | Your changes are still safe on this device. Try again in a few seconds. | 変更はこの端末に安全に保存されています。数秒後にもう一度お試しください。 |  |  |
| `syncPendingTitle` | sync | (nhóm: sync) | Thay đổi chưa đồng bộ | Unsynced changes | 未同期の変更 |  |  |
| `syncPendingKeptNote` | sync | (nhóm: sync) | Thay đổi được giữ trên máy: tắt app, hết pin hay khởi động lại máy cũng không mất. | Changes are kept on this device: they survive closing the app, a dead battery or a restart. | 変更はこの端末に保持されます。アプリを閉じても、電池が切れても、再起動しても失われません。 |  |  |
| `syncDiscardTitle` | sync | (nhóm: sync) | Bỏ nội dung này? | Discard this content? | この内容を破棄しますか？ |  |  |
| `syncDiscardBody` | sync | (nhóm: sync) | Nội dung bạn đã nhập sẽ bị xóa khỏi máy này và không khôi phục được. | What you typed will be removed from this device and can't be recovered. | 入力した内容はこの端末から削除され、元に戻せません。 |  |  |
| `syncDiscard` | sync | (nhóm: sync) | Bỏ | Discard | 破棄 |  |  |
| `syncCancel` | sync | (nhóm: sync) | Hủy | Cancel | キャンセル |  |  |
| `syncRejKeptTitle` | sync | (nhóm: sync) | Đã tạo ghi chú mới | New note created | 新しいノートを作成しました |  |  |
| `syncRejDiscardedTitle` | sync | (nhóm: sync) | Đã bỏ thay đổi | Change discarded | 変更を破棄しました |  |  |
| `syncRejKeptBody` | sync | (nhóm: sync) | Nội dung của bạn được giữ thành ghi chú mới và sẽ được gửi lên máy chủ khi có mạng. | Your content was kept as a new note and will be sent to the server when you're online. | 内容は新しいノートとして保持され、オンラインになるとサーバーへ送信されます。 |  |  |
| `syncRejDiscardedBody` | sync | (nhóm: sync) | Nội dung đã được xóa khỏi máy này. | The content was removed from this device. | 内容をこの端末から削除しました。 |  |  |
| `syncOpenNewNote` | sync | (nhóm: sync) | Mở ghi chú mới | Open new note | 新しいノートを開く |  |  |
| `syncRejDoneTitle` | sync | (nhóm: sync) | Thay đổi này đã được xử lý | This change has been handled | この変更は処理済みです |  |  |
| `syncRejDoneBody` | sync | (nhóm: sync) | Không còn gì cần làm ở đây. | Nothing left to do here. | ここで必要な操作はありません。 |  |  |
| `syncRejReasonPermission` | sync | (nhóm: sync) | Bạn không còn quyền sửa ở không gian này. Chép lại nội dung nếu cần, hoặc nhờ chủ không gian cấp lại quyền. | You no longer have permission to edit in this workspace. Copy the content if you need it, or ask the owner to restore your access. | このワークスペースを編集する権限がなくなりました。必要なら内容をコピーするか、オーナーに権限の復元を依頼してください。 |  |  |
| `syncRejReasonLocked` | sync | (nhóm: sync) | Ghi chú đang khóa nên phần này không được gửi ra khỏi máy. Chép lại nội dung nếu cần, rồi bỏ thay đổi. | The note is locked, so this was not sent from your device. Copy the content if you need it, then discard the change. | ノートがロックされているため、端末の外には送信されませんでした。必要なら内容をコピーしてから、変更を破棄してください。 |  |  |
| `syncRejReasonGone` | sync | (nhóm: sync) | Mục này không còn trên máy chủ, có thể đã bị người khác xóa. Giữ lại nội dung bạn cần rồi bỏ thay đổi. | This item is no longer on the server; someone else may have deleted it. Keep what you need, then discard the change. | この項目はサーバーにありません。ほかの人が削除した可能性があります。必要な内容を残してから破棄してください。 |  |  |
| `syncRejReasonPurged` | sync | (nhóm: sync) | Mục này đã bị xóa vĩnh viễn ở nơi khác. Giữ lại nội dung bạn cần rồi bỏ thay đổi. | This item was permanently deleted elsewhere. Keep what you need, then discard the change. | この項目は別の場所で完全に削除されました。必要な内容を残してから破棄してください。 |  |  |
| `syncRejReasonTooLarge` | sync | (nhóm: sync) | Nội dung quá lớn để đồng bộ (tối đa khoảng 900 KB). Hãy tách thành nhiều ghi chú ngắn hơn. | The content is too large to sync (about 900 KB at most). Split it into several shorter notes. | 内容が大きすぎて同期できません（上限は約900KB）。短いノートに分けてください。 |  |  |
| `syncRejReasonApp` | sync | (nhóm: sync) | Ứng dụng không gửi được thay đổi này. Hãy cập nhật ứng dụng; nội dung vẫn còn trên máy. | The app could not send this change. Update the app; your content is still on this device. | アプリがこの変更を送信できませんでした。アプリを更新してください。内容は端末に残っています。 |  |  |
| `syncRejReasonInvalidData` | sync | (nhóm: sync) | Máy chủ không nhận dữ liệu của thay đổi này nên nó chưa được đồng bộ. Nội dung vẫn còn trên máy; chép lại nếu cần, hoặc cập nhật ứng dụng rồi sửa lại. | The server could not accept the data in this change, so it was not synced. Your content is still on this device; copy it if needed, or update the app and edit again. | サーバーがこの変更のデータを受け付けられないため、同期されませんでした。内容は端末に残っています。必要ならコピーするか、アプリを更新してもう一度編集してください。 |  |  |
| `syncRejReasonUnexpected` | sync | (nhóm: sync) | Ứng dụng gặp lỗi khi gửi thay đổi này nhiều lần liên tiếp nên đã tạm để riêng. Nội dung vẫn còn trên máy; cập nhật ứng dụng rồi thử gửi lại. | The app kept hitting an error while sending this change, so it was set aside. Your content is still on this device; update the app and try sending it again. | この変更の送信中にエラーが繰り返し発生したため、いったん保留にしました。内容は端末に残っています。アプリを更新してから、もう一度送信してください。 |  |  |
| `syncRejReasonUnknown` | sync | (nhóm: sync) | Máy chủ không nhận thay đổi này. Nội dung vẫn còn trên máy; chép lại nếu cần rồi thử sửa lại. | The server did not accept this change. Your content is still on this device; copy it if needed and try editing again. | サーバーがこの変更を受け付けませんでした。内容は端末に残っています。必要ならコピーして、もう一度編集してください。 |  |  |
| `syncRejDefaultReason` | sync | (nhóm: sync) | Máy chủ không nhận thay đổi này. | The server didn't accept this change. | サーバーがこの変更を受け付けませんでした。 |  |  |
| `syncRejOthersOk` | sync | (nhóm: sync) | Các thay đổi khác của bạn vẫn đồng bộ bình thường. | Your other changes are still syncing normally. | ほかの変更は通常どおり同期されます。 |  |  |
| `syncRejActionFail` | sync | (nhóm: sync) | Chưa thực hiện được. Nội dung của bạn vẫn an toàn trên máy. Thử lại nhé. | Couldn't do that. Your content is still safe on this device. Please try again. | 実行できませんでした。内容はこの端末に安全に保存されています。もう一度お試しください。 |  |  |
| `syncRejContentHeader` | sync | (nhóm: sync) | NỘI DUNG BẠN ĐÃ NHẬP | WHAT YOU TYPED | 入力した内容 |  |  |
| `syncRejNoText` | sync | (nhóm: sync) | Không có nội dung văn bản để hiển thị. | There's no text to show. | 表示できるテキストがありません。 |  |  |
| `syncRejChoose` | sync | (nhóm: sync) | Chúng tôi không xóa chữ nào bạn đã gõ. Hãy chọn nơi giữ nội dung này. | We haven't deleted anything you typed. Choose where to keep this content. | 入力した内容は削除していません。保存先を選んでください。 |  |  |
| `syncRejectedTitle` | sync | (nhóm: sync) | Thay đổi bị từ chối | Rejected changes | 拒否された変更 |  |  |
| `syncRejLoadFail` | sync | (nhóm: sync) | Chưa mở được thay đổi này | Couldn't open this change | この変更を開けませんでした |  |  |
| `syncRejLoadFailBody` | sync | (nhóm: sync) | Nội dung của bạn vẫn an toàn trên máy. | Your content is still safe on this device. | 内容はこの端末に安全に保存されています。 |  |  |
| `syncKeepPersonal` | sync | (nhóm: sync) | Lưu vào không gian cá nhân | Save to my personal space | 個人スペースに保存 |  |  |
| `syncRejKeptPersonalTitle` | sync | (nhóm: sync) | Đã lưu vào không gian cá nhân | Saved to your personal space | 個人スペースに保存しました |  |  |
| `syncRejKeptPersonalBody` | sync | (nhóm: sync) | Nội dung của bạn thành ghi chú mới trong không gian cá nhân, kèm tệp đính kèm, và sẽ được gửi lên tài khoản khi có mạng. Ghi chú của nhóm giữ nguyên. | Your content is now a new note in your personal space, with its attachments, and will be sent to your account when online. The team note is unchanged. | 内容は添付ファイルとともに個人スペースの新しいノートになり、オンラインになるとアカウントに送信されます。チームのノートはそのままです。 |  |  |
| `syncKeepMine` | sync | (nhóm: sync) | Giữ bản của tôi | Keep my version | 自分の版を残す |  |  |
| `syncCopy` | sync | (nhóm: sync) | Sao chép | Copy | コピー |  |  |
| `syncCopied` | sync | (nhóm: sync) | Đã sao chép nội dung | Content copied | 内容をコピーしました |  |  |
| `syncStatusLoadFail` | sync | (nhóm: sync) | Chưa đọc được trạng thái đồng bộ | Couldn't read the sync status | 同期状況を読み込めませんでした |  |  |
| `syncCenterTitle` | sync | (nhóm: sync) | Trung tâm đồng bộ | Sync center | 同期センター |  |  |
| `syncSyncingBtn` | sync | (nhóm: sync) | Đang đồng bộ… | Syncing… | 同期中… |  |  |
| `syncRecheck` | sync | (nhóm: sync) | Kiểm tra lại | Check again | 再確認 |  |  |
| `syncWaitingSection` | sync | (nhóm: sync) | Thay đổi đang chờ | Waiting changes | 待機中の変更 |  |  |
| `syncWaitingNone` | sync | (nhóm: sync) | Không có thay đổi nào đang chờ | No changes waiting | 待機中の変更はありません |  |  |
| `syncNeedsReviewSection` | sync | (nhóm: sync) | Cần xem | Needs review | 要確認 |  |  |
| `syncUnsyncedQueueRow` | sync | (nhóm: sync) | Hàng đợi chưa đồng bộ | Unsynced queue | 未同期のキュー |  |  |
| `syncKeptSafeSub` | sync | (nhóm: sync) | Giữ an toàn trên máy | Kept safe on this device | この端末に安全に保持 |  |  |
| `syncConflictsRow` | sync | (nhóm: sync) | Xung đột cần gộp | Conflicts to merge | マージが必要な競合 |  |  |
| `syncConflictsRowSub` | sync | (nhóm: sync) | Gộp để không mất chữ nào | Merge so nothing is lost | 何も失わないようマージ |  |  |
| `syncRejectedRowSub` | sync | (nhóm: sync) | Thường do hết quyền sửa | Usually because edit access was lost | 多くは編集権限がなくなったため |  |  |
| `syncRejectedSharedSub` | sync | (nhóm: sync) | Có thay đổi ở không gian chung, vẫn giữ trên máy này | Includes shared workspace changes, still kept on this device | 共有ワークスペースの変更を含みます。この端末に保存されています |  |  |
| `syncOnDeviceSection` | sync | (nhóm: sync) | Dữ liệu trên máy | On this device | この端末のデータ |  |  |
| `syncViewOfflineRow` | sync | (nhóm: sync) | Xem được khi ngoại tuyến | Viewable offline | オフラインで閲覧可能 |  |  |
| `syncViewOfflineSub` | sync | (nhóm: sync) | Ghi chú và lịch đã lưu trên máy | Notes and calendar saved on this device | この端末に保存済みのノートとカレンダー |  |  |
| `syncNeedsNetRow` | sync | (nhóm: sync) | Thao tác cần mạng | Actions that need a network | ネットワークが必要な操作 |  |  |
| `syncNeedsNetSub` | sync | (nhóm: sync) | Biết trước việc nào làm được ngay | Know in advance what works right away | すぐできる操作を事前に確認 |  |  |
| `syncEntNoteLower` | sync | (nhóm: sync) | ghi chú | note | ノート |  |  |
| `syncEntNote` | sync | (nhóm: sync) | Ghi chú | Note | ノート |  |  |
| `syncEntEventLower` | sync | (nhóm: sync) | sự kiện | event | イベント |  |  |
| `syncEntEvent` | sync | (nhóm: sync) | Sự kiện | Event | イベント |  |  |
| `syncEntTaskLower` | sync | (nhóm: sync) | việc | task | タスク |  |  |
| `syncEntTask` | sync | (nhóm: sync) | Việc | Task | タスク |  |  |
| `syncEntFolderLower` | sync | (nhóm: sync) | thư mục | folder | フォルダ |  |  |
| `syncEntFolder` | sync | (nhóm: sync) | Thư mục | Folder | フォルダ |  |  |
| `syncEntFoldersLower` | sync | (nhóm: sync) | thứ tự thư mục | folder order | フォルダの順序 |  |  |
| `syncEntFolders` | sync | (nhóm: sync) | Thứ tự thư mục | Folder order | フォルダの順序 |  |  |
| `syncEntTagLower` | sync | (nhóm: sync) | thẻ | tag | タグ |  |  |
| `syncEntTag` | sync | (nhóm: sync) | Thẻ | Tag | タグ |  |  |
| `syncEntTemplateLower` | sync | (nhóm: sync) | mẫu | template | テンプレート |  |  |
| `syncEntTemplate` | sync | (nhóm: sync) | Mẫu | Template | テンプレート |  |  |
| `syncEntCommentLower` | sync | (nhóm: sync) | bình luận | comment | コメント |  |  |
| `syncEntComment` | sync | (nhóm: sync) | Bình luận | Comment | コメント |  |  |
| `syncEntMemberLower` | sync | (nhóm: sync) | thành viên | member | メンバー |  |  |
| `syncEntMember` | sync | (nhóm: sync) | Thành viên | Member | メンバー |  |  |
| `syncOpChange` | sync | (nhóm: sync) | Thay đổi | Change | 変更 |  |  |
| `syncOpCreateNew` | sync | (nhóm: sync) | Tạo mới | Create | 新規作成 |  |  |
| `syncOpUpdate` | sync | (nhóm: sync) | Cập nhật | Update | 更新 |  |  |
| `syncOpDelete` | sync | (nhóm: sync) | Xóa | Delete | 削除 |  |  |
| `syncOpRestore` | sync | (nhóm: sync) | Khôi phục từ thùng rác | Restore from trash | ゴミ箱から復元 |  |  |
| `syncOpToTrash` | sync | (nhóm: sync) | Chuyển vào thùng rác | Move to trash | ゴミ箱へ移動 |  |  |
| `syncOpDeleteForever` | sync | (nhóm: sync) | Xóa vĩnh viễn | Delete permanently | 完全に削除 |  |  |
| `syncOpReorder` | sync | (nhóm: sync) | Sắp xếp lại | Reorder | 並べ替え |  |  |
| `syncOpMergeTag` | sync | (nhóm: sync) | Gộp vào thẻ khác | Merge into another tag | 別のタグに統合 |  |  |
| `syncOpRoleChange` | sync | (nhóm: sync) | Đổi vai trò | Change role | ロールを変更 |  |  |
| `syncHeadNeedsReview` | sync | (nhóm: sync) | Có thay đổi cần xem | Changes need your attention | 確認が必要な変更があります |  |  |
| `syncHeadPendingText` | sync | (nhóm: sync) | Sẽ tự gửi khi mạng ổn. Bạn cũng có thể gửi ngay. | Will send automatically when the connection is good. You can also send now. | 接続が安定すると自動で送信されます。今すぐ送信することもできます。 |  |  |
| `syncHeadSyncingText` | sync | (nhóm: sync) | Đang gửi và nhận thay đổi. Bạn cứ dùng app bình thường. | Sending and receiving changes. Keep using the app as usual. | 変更を送受信中です。そのままアプリをお使いください。 |  |  |
| `syncHeadSynced` | sync | (nhóm: sync) | Đã đồng bộ | Synced | 同期済み |  |  |
| `syncHeadSyncedText` | sync | (nhóm: sync) | Mọi thay đổi đã lên máy chủ. Có thể tắt app yên tâm. | All changes are on the server. You can safely close the app. | すべての変更がサーバーに反映されました。安心してアプリを閉じられます。 |  |  |
| `syncHeadOffline` | sync | (nhóm: sync) | Bạn đang ngoại tuyến | You're offline | オフラインです |  |  |
| `syncHeadOfflineNone` | sync | (nhóm: sync) | Thay đổi sẽ được đồng bộ khi có mạng. Hiện không có thay đổi nào đang chờ. | Changes will sync when you're online. No changes are waiting right now. | オンラインになると変更が同期されます。現在、待機中の変更はありません。 |  |  |
| `syncHeadError` | sync | (nhóm: sync) | Chưa đồng bộ được | Couldn't sync | 同期できませんでした |  |  |
| `syncHeadErrorText` | sync | (nhóm: sync) | Chưa kết nối được máy chủ. Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại. | Couldn't reach the server. Your changes are still safe on this device and will be retried. | サーバーに接続できませんでした。変更はこの端末に安全に保存されており、再試行されます。 |  |  |
| `syncLastNever` | sync | (nhóm: sync) | Chưa đồng bộ lần nào | Never synced | まだ同期していません |  |  |
| `syncLastJustNow` | sync | (nhóm: sync) | Đồng bộ lần cuối: vừa xong | Last synced: just now | 最終同期：たった今 |  |  |
| `syncLastYesterday` | sync | (nhóm: sync) | hôm qua | yesterday | 昨日 |  |  |
| `syncPHeadNone` | sync | (nhóm: sync) | Không có thay đổi chờ gửi | No changes waiting to send | 送信待ちの変更はありません |  |  |
| `syncPHeadNoneReview` | sync | (nhóm: sync) | Một số thay đổi cần bạn xem ở trung tâm đồng bộ. | Some changes need your attention in the sync center. | 一部の変更は同期センターでの確認が必要です。 |  |  |
| `syncPHeadAllSynced` | sync | (nhóm: sync) | Đã đồng bộ tất cả | Everything is synced | すべて同期済み |  |  |
| `syncPHeadAllSyncedText` | sync | (nhóm: sync) | Không có thay đổi nào đang chờ. | No changes are waiting. | 待機中の変更はありません。 |  |  |
| `syncPHeadSyncingText` | sync | (nhóm: sync) | Đang gửi thay đổi lên máy chủ. Bạn cứ dùng app bình thường. | Sending changes to the server. Keep using the app as usual. | 変更をサーバーへ送信中です。そのままアプリをお使いください。 |  |  |
| `syncPHeadOfflineText` | sync | (nhóm: sync) | Bạn đang ngoại tuyến. Thay đổi sẽ được đồng bộ khi có mạng. | You're offline. Changes will sync when you're online. | オフラインです。オンラインになると変更が同期されます。 |  |  |
| `syncPHeadError` | sync | (nhóm: sync) | Chưa gửi được | Couldn't send | 送信できませんでした |  |  |
| `syncPHeadErrorText` | sync | (nhóm: sync) | Thay đổi của bạn vẫn an toàn trên máy và sẽ được thử lại. | Your changes are still safe on this device and will be retried. | 変更はこの端末に安全に保存されており、再試行されます。 |  |  |
| `syncPHeadPendingText` | sync | (nhóm: sync) | Sẽ tự gửi khi có mạng ổn định. | Will send automatically on a stable connection. | 接続が安定すると自動で送信されます。 |  |  |
| `syncChipSending` | sync | (nhóm: sync) | Đang gửi | Sending | 送信中 |  |  |
| `syncChipError` | sync | (nhóm: sync) | Lỗi · sẽ thử lại | Error · will retry | エラー · 再試行します |  |  |
| `syncChipWaiting` | sync | (nhóm: sync) | Chờ gửi | Waiting to send | 送信待ち |  |  |
| `gcalSettingsTitle` | gcal | (nhóm: gcal) | Lịch Google | Google Calendar | Googleカレンダー |  |  |
| `gcalBack` | gcal | (nhóm: gcal) | Quay lại | Back | 戻る |  |  |
| `gcalReadOnlyChip` | gcal | (nhóm: gcal) | Chỉ đọc | Read-only | 読み取り専用 |  |  |
| `gcalUnavailableTitle` | gcal | (nhóm: gcal) | Lịch Google chưa khả dụng | Google Calendar isn't available yet | Googleカレンダーはまだ利用できません |  |  |
| `gcalUnavailableText` | gcal | (nhóm: gcal) | Tính năng này chưa khả dụng ở bản này. Lịch và ghi chú của không gian làm việc vẫn dùng bình thường. | This feature isn't available in this version. Your workspace calendar and notes work as usual. | この機能はこのバージョンではまだ利用できません。ワークスペースのカレンダーとノートは通常どおり使えます。 |  |  |
| `gcalBack2` | gcal | (nhóm: gcal) | Về Cài đặt | Back to Settings | 設定に戻る |  |  |
| `gcalIntroTitle` | gcal | (nhóm: gcal) | Xem Lịch Google ngay trong app | See Google Calendar right in the app | アプリ内でGoogleカレンダーを表示 |  |  |
| `gcalIntroText` | gcal | (nhóm: gcal) | Giữ lịch bạn đang dùng. Sự kiện Google hiện cạnh lịch của không gian làm việc, và chỉ mình bạn thấy. | Keep the calendar you already use. Google events appear next to your workspace calendar, and only you can see them. | 今お使いのカレンダーはそのまま。Googleの予定はワークスペースのカレンダーの隣に表示され、あなただけが見られます。 |  |  |
| `gcalOneWay` | gcal | (nhóm: gcal) | Một chiều: lịch đi từ Google sang app, không đi ngược lại. | One way: events flow from Google to the app, never back. | 一方向：予定はGoogleからアプリへ流れ、逆には流れません。 |  |  |
| `gcalStepsHead` | gcal | (nhóm: gcal) | 3 bước, chạm 1 lần | 3 steps, one tap | 3ステップ、タップは1回 |  |  |
| `gcalStep1Title` | gcal | (nhóm: gcal) | Đồng ý trên trang của Google | Agree on Google's page | Googleのページで同意 |  |  |
| `gcalStep1Text` | gcal | (nhóm: gcal) | Bạn thấy đúng quyền được xin: chỉ xem lịch. | You'll see exactly what's requested: view-only access to your calendar. | 求められる権限が正確に表示されます：カレンダーの閲覧のみ。 |  |  |
| `gcalStep2Title` | gcal | (nhóm: gcal) | App chỉ đọc lịch của bạn | The app only reads your calendar | アプリはカレンダーを読み取るだけ |  |  |
| `gcalStep2Text` | gcal | (nhóm: gcal) | Không sửa, không xóa, không tạo sự kiện trên Google. | It never edits, deletes or creates events on Google. | Google上の予定を編集・削除・作成することはありません。 |  |  |
| `gcalStep3Title` | gcal | (nhóm: gcal) | Chọn lịch muốn hiển thị | Choose which calendars to show | 表示するカレンダーを選択 |  |  |
| `gcalStep3Text` | gcal | (nhóm: gcal) | Bật hoặc tắt lớp Google trên Lịch bất cứ lúc nào. | Turn the Google layer on or off in Calendar any time. | カレンダー上のGoogleレイヤーはいつでもオン・オフできます。 |  |  |
| `gcalWillHead` | gcal | (nhóm: gcal) | App sẽ | The app will | アプリができること |  |  |
| `gcalWill1` | gcal | (nhóm: gcal) | Xem tên, giờ, địa điểm sự kiện | See event names, times and places | 予定の名前・時間・場所を表示 |  |  |
| `gcalWill2` | gcal | (nhóm: gcal) | Chỉ hiện cho riêng bạn | Show them only to you | あなただけに表示 |  |  |
| `gcalWillNotHead` | gcal | (nhóm: gcal) | App sẽ không | The app won't | アプリがしないこと |  |  |
| `gcalWillNot1` | gcal | (nhóm: gcal) | Sửa, xóa hay tạo sự kiện Google | Edit, delete or create Google events | Googleの予定の編集・削除・作成 |  |  |
| `gcalWillNot2` | gcal | (nhóm: gcal) | Cho đồng đội thấy lịch của bạn | Show your calendar to teammates | チームメイトにカレンダーを見せる |  |  |
| `gcalContinueGoogle` | gcal | (nhóm: gcal) | Tiếp tục tới Google | Continue to Google | Googleへ進む |  |  |
| `gcalLater` | gcal | (nhóm: gcal) | Để sau | Later | あとで |  |  |
| `gcalNeedNetConnect` | gcal | (nhóm: gcal) | Cần mạng để kết nối. | You need a network connection to connect. | 接続するにはネットワークが必要です。 |  |  |
| `gcalNeedNetReconnect` | gcal | (nhóm: gcal) | Cần mạng để kết nối lại. | You need a network connection to reconnect. | 再接続するにはネットワークが必要です。 |  |  |
| `gcalConnectFailed` | gcal | (nhóm: gcal) | Chưa kết nối được. Kiểm tra mạng rồi thử lại. | Couldn't connect. Check your network and try again. | 接続できませんでした。ネットワークを確認してもう一度お試しください。 |  |  |
| `gcalCancelledTitle` | gcal | (nhóm: gcal) | Chưa kết nối Lịch Google | Google Calendar isn't connected | Googleカレンダーは未接続です |  |  |
| `gcalCancelledText` | gcal | (nhóm: gcal) | Bạn đã hủy ở màn hình của Google nên không có kết nối nào được tạo. Không có gì thay đổi trong lịch của bạn. | You cancelled on Google's screen, so no connection was made. Nothing changed in your calendar. | Googleの画面でキャンセルしたため、接続は作成されていません。カレンダーに変更はありません。 |  |  |
| `gcalRetry` | gcal | (nhóm: gcal) | Thử lại | Try again | もう一度試す |  |  |
| `gcalBlockedTitle` | gcal | (nhóm: gcal) | Tài khoản này không được phép kết nối | This account isn't allowed to connect | このアカウントは接続できません |  |  |
| `gcalBlockedText` | gcal | (nhóm: gcal) | Quản trị viên Google của tổ chức bạn đã chặn ứng dụng này. Đây không phải lỗi của app hay của bạn. | Your organization's Google admin has blocked this app. It's not a fault of the app or of you. | 組織のGoogle管理者がこのアプリをブロックしています。アプリやあなたの問題ではありません。 |  |  |
| `gcalBlockedHint` | gcal | (nhóm: gcal) | Thử một tài khoản Google cá nhân khác, hoặc nhờ quản trị viên của tổ chức cho phép app. | Try another personal Google account, or ask your organization's admin to allow the app. | 別の個人用Googleアカウントを試すか、組織の管理者にアプリの許可を依頼してください。 |  |  |
| `gcalOtherAccount` | gcal | (nhóm: gcal) | Dùng tài khoản khác | Use another account | 別のアカウントを使う |  |  |
| `gcalConnectedTitle` | gcal | (nhóm: gcal) | Đã kết nối tài khoản Google | Google account connected | Googleアカウントを接続しました |  |  |
| `gcalPickHead` | gcal | (nhóm: gcal) | Chọn lịch muốn hiển thị | Choose which calendars to show | 表示するカレンダーを選択 |  |  |
| `gcalPickHint` | gcal | (nhóm: gcal) | Bạn đổi lựa chọn này bất cứ lúc nào trong Lịch. | You can change this any time in Calendar. | この選択はカレンダーでいつでも変更できます。 |  |  |
| `gcalOnlyMe` | gcal | (nhóm: gcal) | Chỉ mình bạn thấy các lịch này — đồng đội và cả quản trị viên đều không thấy. | Only you can see these calendars — not your teammates, not even admins. | これらのカレンダーはあなただけが見られます。チームメイトも管理者も見られません。 |  |  |
| `gcalViewOnCalendar` | gcal | (nhóm: gcal) | Xem trên Lịch | View in Calendar | カレンダーで見る |  |  |
| `gcalDisconnectLink` | gcal | (nhóm: gcal) | Ngắt kết nối Lịch Google | Disconnect Google Calendar | Googleカレンダーの接続を解除 |  |  |
| `gcalErrorScreenTitle` | gcal | (nhóm: gcal) | Kết nối Lịch Google gặp sự cố | Google Calendar connection problem | Googleカレンダーの接続に問題があります |  |  |
| `gcalErrorTitleExpired` | gcal | (nhóm: gcal) | Phiên kết nối đã hết hạn | The connection has expired | 接続の有効期限が切れました |  |  |
| `gcalErrorTitleRevoked` | gcal | (nhóm: gcal) | Quyền truy cập đã bị thu hồi | Access has been revoked | アクセス権が取り消されました |  |  |
| `gcalErrorTitleOther` | gcal | (nhóm: gcal) | Google đang gặp sự cố | Google is having a problem | Googleで問題が発生しています |  |  |
| `gcalErrorTextExpired` | gcal | (nhóm: gcal) | Google yêu cầu đồng ý lại. Sự kiện đã tải vẫn còn nhưng có thể đã cũ. | Google needs you to agree again. Events already loaded are still here but may be out of date. | Googleが再度の同意を求めています。読み込み済みの予定は残っていますが、古い可能性があります。 |  |  |
| `gcalErrorTextRevoked` | gcal | (nhóm: gcal) | Bạn hoặc Google đã thu hồi quyền của app. Kết nối lại để xem tiếp lịch Google. | You or Google revoked the app's access. Reconnect to keep seeing Google Calendar. | あなたまたはGoogleがアプリの権限を取り消しました。再接続するとGoogleカレンダーを引き続き表示できます。 |  |  |
| `gcalErrorTextOther` | gcal | (nhóm: gcal) | Chưa tải được Lịch Google lúc này. Sự kiện đã tải vẫn còn nhưng có thể đã cũ. | Couldn't load Google Calendar right now. Events already loaded are still here but may be out of date. | 今はGoogleカレンダーを読み込めません。読み込み済みの予定は残っていますが、古い可能性があります。 |  |  |
| `gcalWorkspaceOk` | gcal | (nhóm: gcal) | Lịch và ghi chú của không gian làm việc vẫn dùng bình thường. Sự cố này chỉ ảnh hưởng lớp Lịch Google. | Your workspace calendar and notes work as usual. This problem only affects the Google Calendar layer. | ワークスペースのカレンダーとノートは通常どおり使えます。この問題はGoogleカレンダーのレイヤーにのみ影響します。 |  |  |
| `gcalHideStale` | gcal | (nhóm: gcal) | Ẩn sự kiện Google có thể đã cũ | Hide Google events that may be out of date | 古い可能性のあるGoogleの予定を隠す |  |  |
| `gcalHideStaleHint` | gcal | (nhóm: gcal) | Hoặc để mờ như hiện tại, kèm dấu cảnh báo. | Or leave them dimmed as now, with a warning mark. | または今のように薄く表示し、警告マークを付けます。 |  |  |
| `gcalToCalendar` | gcal | (nhóm: gcal) | Về Lịch | Back to Calendar | カレンダーに戻る |  |  |
| `gcalReconnect` | gcal | (nhóm: gcal) | Kết nối lại | Reconnect | 再接続 |  |  |
| `gcalReconnectHint` | gcal | (nhóm: gcal) | Bạn sẽ chuyển sang Google để đồng ý lại quyền chỉ đọc lịch. Các lịch đã chọn được giữ nguyên. | You'll go to Google to agree again to read-only calendar access. Your selected calendars are kept. | Googleに移動して、カレンダー読み取り権限に再度同意します。選択済みのカレンダーはそのままです。 |  |  |
| `gcalDropIt` | gcal | (nhóm: gcal) | Không dùng nữa — ngắt kết nối | Stop using it — disconnect | 使わない — 接続を解除 |  |  |
| `gcalReconnectFailed` | gcal | (nhóm: gcal) | Chưa kết nối lại được. Dữ liệu cũ vẫn còn. | Couldn't reconnect. Your earlier data is still here. | 再接続できませんでした。以前のデータは残っています。 |  |  |
| `gcalDisconnectTitle` | gcal | (nhóm: gcal) | Ngắt kết nối Lịch Google | Disconnect Google Calendar | Googleカレンダーの接続を解除 |  |  |
| `gcalNotConnected` | gcal | (nhóm: gcal) | Chưa kết nối Lịch Google | Google Calendar isn't connected | Googleカレンダーは未接続です |  |  |
| `gcalNotConnectedText` | gcal | (nhóm: gcal) | Không có gì để ngắt. Bạn có thể kết nối lại bất cứ lúc nào trong Cài đặt. | Nothing to disconnect. You can connect again any time in Settings. | 解除するものはありません。設定からいつでも再接続できます。 |  |  |
| `gcalWhenHead` | gcal | (nhóm: gcal) | Khi bạn ngắt kết nối | When you disconnect | 接続を解除すると |  |  |
| `gcalCons1Title` | gcal | (nhóm: gcal) | App thu hồi quyền đã nhận từ Google | The app gives back the access it got from Google | アプリがGoogleから得た権限を返上します |  |  |
| `gcalCons1Text` | gcal | (nhóm: gcal) | Token bị xóa; app không thể đọc lịch của bạn nữa. | The token is deleted; the app can no longer read your calendar. | トークンが削除され、アプリはカレンダーを読み取れなくなります。 |  |  |
| `gcalCons2Title` | gcal | (nhóm: gcal) | Xóa dữ liệu lịch Google đã lưu | Saved Google Calendar data is deleted | 保存済みのGoogleカレンダーのデータを削除します |  |  |
| `gcalCons2Text` | gcal | (nhóm: gcal) | Trên máy này và trên máy chủ của app. | On this device and on the app's server. | この端末とアプリのサーバーから削除されます。 |  |  |
| `gcalCons3Title` | gcal | (nhóm: gcal) | Lớp Lịch Google biến khỏi Lịch | The Google Calendar layer disappears from Calendar | Googleカレンダーのレイヤーがカレンダーからなくなります |  |  |
| `gcalCons3Text` | gcal | (nhóm: gcal) | Sự kiện Google không còn hiện cạnh lịch của không gian. | Google events no longer show next to the workspace calendar. | Googleの予定はワークスペースのカレンダーの隣に表示されなくなります。 |  |  |
| `gcalCons4Title` | gcal | (nhóm: gcal) | Không đổi: lịch trên Google và lịch của team | Unchanged: your calendar on Google and your team's calendar | 変わらないもの：Google上のカレンダーとチームのカレンダー |  |  |
| `gcalCons4Text` | gcal | (nhóm: gcal) | Không sự kiện nào bị xóa. | No events are deleted. | 削除される予定はありません。 |  |  |
| `gcalOfflineNote` | gcal | (nhóm: gcal) | Ngoại tuyến — dữ liệu trên máy xóa ngay, thu hồi ở Google khi có mạng. | Offline — data on this device is deleted now, access is revoked at Google when you're online. | オフライン — この端末のデータはすぐ削除され、Google側の権限取り消しはオンライン時に行われます。 |  |  |
| `gcalKeep` | gcal | (nhóm: gcal) | Giữ kết nối | Keep connected | 接続を維持 |  |  |
| `gcalConfirmTitle` | gcal | (nhóm: gcal) | Ngắt kết nối Lịch Google? | Disconnect Google Calendar? | Googleカレンダーの接続を解除しますか？ |  |  |
| `gcalConfirmText` | gcal | (nhóm: gcal) | App sẽ thu hồi quyền, xóa dữ liệu lịch Google trên máy và máy chủ. Lịch trên Google của bạn không bị ảnh hưởng. | The app will give back its access and delete Google Calendar data on this device and the server. Your calendar on Google isn't affected. | アプリは権限を返上し、この端末とサーバーのGoogleカレンダーのデータを削除します。Google上のカレンダーには影響しません。 |  |  |
| `gcalCancel` | gcal | (nhóm: gcal) | Hủy | Cancel | キャンセル |  |  |
| `gcalConfirmDisconnect` | gcal | (nhóm: gcal) | Ngắt kết nối | Disconnect | 接続を解除 |  |  |
| `gcalDisconnectedToast` | gcal | (nhóm: gcal) | Đã ngắt kết nối Lịch Google | Google Calendar disconnected | Googleカレンダーの接続を解除しました |  |  |
| `gcalRevokePendingToast` | gcal | (nhóm: gcal) | Đã xóa dữ liệu trên máy. Sẽ thu hồi quyền ở Google khi có mạng. | Data on this device deleted. Access will be revoked at Google when you're online. | この端末のデータを削除しました。Google側の権限取り消しはオンライン時に行われます。 |  |  |
| `gcalOverlayTitle` | gcal | (nhóm: gcal) | Lịch có lớp Google | Calendar with Google layer | Googleレイヤー付きカレンダー |  |  |
| `gcalWhoSees` | gcal | (nhóm: gcal) | Ai thấy lịch Google của bạn? | Who can see your Google calendar? | あなたのGoogleカレンダーを見られるのは誰？ |  |  |
| `gcalWhoSeesText` | gcal | (nhóm: gcal) | Chỉ mình bạn. Đồng đội và cả quản trị viên đều không thấy. | Only you. Teammates and admins can't see it. | あなただけです。チームメイトも管理者も見られません。 |  |  |
| `gcalLayerTitle` | gcal | (nhóm: gcal) | Hiện lớp Google trên Lịch | Show Google layer on Calendar | カレンダーにGoogleレイヤーを表示 |  |  |
| `gcalLayerHint` | gcal | (nhóm: gcal) | Chỉ trên máy này, theo tài khoản của bạn | Only on this device, for your account | この端末のみ、あなたのアカウント用 |  |  |
| `gcalLayerOff` | gcal | (nhóm: gcal) | Lớp Google đang tắt | The Google layer is off | Googleレイヤーはオフです |  |  |
| `gcalLayerOffText` | gcal | (nhóm: gcal) | Bật lại ở trên để xem sự kiện Google cạnh lịch của không gian. | Turn it back on above to see Google events next to the workspace calendar. | 上でオンに戻すと、ワークスペースのカレンダーの隣にGoogleの予定が表示されます。 |  |  |
| `gcalRefresh` | gcal | (nhóm: gcal) | Làm mới | Refresh | 更新 |  |  |
| `gcalRefreshVerb` | gcal | (nhóm: gcal) | làm mới Lịch Google | refresh Google Calendar | Googleカレンダーを更新 |  |  |
| `gcalManage` | gcal | (nhóm: gcal) | Quản lý kết nối | Manage connection | 接続を管理 |  |  |
| `gcalEmptyEvents` | gcal | (nhóm: gcal) | Không có sự kiện Google trong thời gian tới | No upcoming Google events | 今後のGoogleの予定はありません |  |  |
| `gcalStaleBanner` | gcal | (nhóm: gcal) | Sự kiện Google có thể đã cũ. Chạm để xem sự cố. | Google events may be out of date. Tap to see the problem. | Googleの予定は古い可能性があります。タップして問題を確認。 |  |  |
| `gcalStaleHidden` | gcal | (nhóm: gcal) | Đang ẩn sự kiện Google có thể đã cũ. | Hiding Google events that may be out of date. | 古い可能性のあるGoogleの予定を隠しています。 |  |  |
| `gcalOverlayConnectTitle` | gcal | (nhóm: gcal) | Chưa kết nối Lịch Google | Google Calendar isn't connected | Googleカレンダーは未接続です |  |  |
| `gcalOverlayConnectText` | gcal | (nhóm: gcal) | Kết nối để xem sự kiện Google cạnh lịch của không gian. Chỉ đọc và chỉ mình bạn thấy. | Connect to see Google events next to your workspace calendar. Read-only, and only you see them. | 接続すると、ワークスペースのカレンダーの隣にGoogleの予定が表示されます。読み取り専用で、あなただけが見られます。 |  |  |
| `gcalConnect` | gcal | (nhóm: gcal) | Kết nối Lịch Google | Connect Google Calendar | Googleカレンダーを接続 |  |  |
| `gcalDetailReadOnly` | gcal | (nhóm: gcal) | Chỉ đọc — sự kiện này thuộc Lịch Google, không sửa hay xóa được ở đây. | Read-only — this event belongs to Google Calendar and can't be edited or deleted here. | 読み取り専用 — この予定はGoogleカレンダーのもので、ここでは編集・削除できません。 |  |  |
| `gcalClose` | gcal | (nhóm: gcal) | Đóng | Close | 閉じる |  |  |
| `gcalAllDay` | gcal | (nhóm: gcal) | Cả ngày | All day | 終日 |  |  |
| `gcalWd1` | gcal | (nhóm: gcal) | Thứ hai | Monday | 月曜日 |  |  |
| `gcalWd2` | gcal | (nhóm: gcal) | Thứ ba | Tuesday | 火曜日 |  |  |
| `gcalWd3` | gcal | (nhóm: gcal) | Thứ tư | Wednesday | 水曜日 |  |  |
| `gcalWd4` | gcal | (nhóm: gcal) | Thứ năm | Thursday | 木曜日 |  |  |
| `gcalWd5` | gcal | (nhóm: gcal) | Thứ sáu | Friday | 金曜日 |  |  |
| `gcalWd6` | gcal | (nhóm: gcal) | Thứ bảy | Saturday | 土曜日 |  |  |
| `gcalWd7` | gcal | (nhóm: gcal) | Chủ nhật | Sunday | 日曜日 |  |  |
| `wsfColorTeal` | wsf | (nhóm: wsf) | Xanh ngọc | Teal | ティール |  |  |
| `wsfColorBlue` | wsf | (nhóm: wsf) | Xanh dương | Blue | ブルー |  |  |
| `wsfColorPurple` | wsf | (nhóm: wsf) | Tím | Purple | パープル |  |  |
| `wsfColorPink` | wsf | (nhóm: wsf) | Hồng | Pink | ピンク |  |  |
| `wsfColorOrange` | wsf | (nhóm: wsf) | Cam | Orange | オレンジ |  |  |
| `wsfColorYellow` | wsf | (nhóm: wsf) | Vàng | Yellow | イエロー |  |  |
| `wsfColorGreen` | wsf | (nhóm: wsf) | Xanh lá | Green | グリーン |  |  |
| `wsfColorGray` | wsf | (nhóm: wsf) | Xám | Gray | グレー |  |  |
| `wsfIconInitial` | wsf | (nhóm: wsf) | Chữ cái đầu | Initial | イニシャル |  |  |
| `wsfIconGroup` | wsf | (nhóm: wsf) | Nhóm | Group | グループ |  |  |
| `wsfIconNotes` | wsf | (nhóm: wsf) | Ghi chú | Notes | ノート |  |  |
| `wsfIconCalendar` | wsf | (nhóm: wsf) | Lịch | Calendar | カレンダー |  |  |
| `wsfIconStar` | wsf | (nhóm: wsf) | Ngôi sao | Star | スター |  |  |
| `wsfIconFolder` | wsf | (nhóm: wsf) | Thư mục | Folder | フォルダ |  |  |
| `wsfIconGlobe` | wsf | (nhóm: wsf) | Địa cầu | Globe | 地球 |  |  |
| `wsfIconSparkle` | wsf | (nhóm: wsf) | Lấp lánh | Sparkle | きらきら |  |  |
| `wsfIconFlag` | wsf | (nhóm: wsf) | Cờ | Flag | 旗 |  |  |
| `wsfNameRequired` | wsf | (nhóm: wsf) | Hãy nhập tên không gian làm việc | Enter a workspace name | ワークスペース名を入力してください |  |  |
| `wsfNeedNetAction` | wsf | (nhóm: wsf) | Cần có mạng để thực hiện thao tác này | You need a network connection to do this | この操作にはネットワークが必要です |  |  |
| `wsfPlanLimitReached` | wsf | (nhóm: wsf) | Đã đủ số lượng của gói hiện tại | You've reached your plan's limit | 現在のプランの上限に達しました |  |  |
| `wsfCreateTitle` | wsf | (nhóm: wsf) | Tạo không gian làm việc | Create workspace | ワークスペースを作成 |  |  |
| `wsfCreateNeedNet` | wsf | (nhóm: wsf) | Cần có mạng để tạo không gian làm việc mới | You need a network connection to create a new workspace | 新しいワークスペースを作成するにはネットワークが必要です |  |  |
| `wsfCreateLimitText` | wsf | (nhóm: wsf) | Gói hiện tại đã đủ số lượng. Nâng cấp để tạo thêm. | Your plan's limit is reached. Upgrade to create more. | 現在のプランの上限に達しました。アップグレードすると追加で作成できます。 |  |  |
| `wsfCreating` | wsf | (nhóm: wsf) | Đang tạo… | Creating… | 作成中… |  |  |
| `wsfPreview` | wsf | (nhóm: wsf) | Xem trước | Preview | プレビュー |  |  |
| `wsfPreviewDefaultName` | wsf | (nhóm: wsf) | Tên team của bạn | Your team name | チーム名 |  |  |
| `wsfPreviewHint` | wsf | (nhóm: wsf) | Thanh trên cùng của danh sách ghi chú sẽ trông như thế này | The top bar of the note list will look like this | ノート一覧の上部バーはこのように表示されます |  |  |
| `wsfNameLabel` | wsf | (nhóm: wsf) | Tên không gian làm việc | Workspace name | ワークスペース名 |  |  |
| `wsfNameHint` | wsf | (nhóm: wsf) | Ví dụ: Studio Hoa Mai | e.g. Hoa Mai Studio | 例：花梅スタジオ |  |  |
| `wsfRetry` | wsf | (nhóm: wsf) | Thử lại | Try again | もう一度試す |  |  |
| `wsfColorLabel` | wsf | (nhóm: wsf) | Màu | Color | 色 |  |  |
| `wsfIconLabel` | wsf | (nhóm: wsf) | Biểu tượng | Icon | アイコン |  |  |
| `wsfOwnerNote` | wsf | (nhóm: wsf) | Bạn sẽ là Chủ sở hữu. Có thể đổi tên, màu bất cứ lúc nào trong Cài đặt. | You'll be the Owner. You can change the name and color any time in Settings. | あなたがオーナーになります。名前と色は設定でいつでも変更できます。 |  |  |
| `wsfReadyText` | wsf | (nhóm: wsf) | Không gian trống và sẵn sàng. Bạn là Chủ sở hữu. | Your workspace is empty and ready. You're the Owner. | ワークスペースは空で準備完了です。あなたがオーナーです。 |  |  |
| `wsfInviteFirst` | wsf | (nhóm: wsf) | Mời người đầu tiên | Invite your first person | 最初のメンバーを招待 |  |  |
| `wsfInviteFirstText` | wsf | (nhóm: wsf) | Gửi liên kết qua Zalo hoặc LINE chỉ mất vài giây. | Sending a link by Zalo or LINE takes a few seconds. | ZaloやLINEでリンクを送るのは数秒で済みます。 |  |  |
| `wsfInviteMembers` | wsf | (nhóm: wsf) | Mời thành viên | Invite members | メンバーを招待 |  |  |
| `wsfSkipToNotes` | wsf | (nhóm: wsf) | Để sau, vào ghi chú | Later, go to notes | あとでノートへ |  |  |
| `wsfInviteLoadFail` | wsf | (nhóm: wsf) | Không tải được lời mời | Couldn't load the invitation | 招待を読み込めませんでした |  |  |
| `wsfGenericError` | wsf | (nhóm: wsf) | Đã có lỗi xảy ra. Thử lại sau. | Something went wrong. Try again later. | エラーが発生しました。後でもう一度お試しください。 |  |  |
| `wsfBackToMyList` | wsf | (nhóm: wsf) | Về danh sách của tôi | Back to my list | 自分のリストに戻る |  |  |
| `wsfJoinTitle` | wsf | (nhóm: wsf) | Lời mời tham gia | Invitation to join | 参加の招待 |  |  |
| `wsfJoinNeedNet` | wsf | (nhóm: wsf) | Cần có mạng để tham gia | You need a network connection to join | 参加するにはネットワークが必要です |  |  |
| `wsfInviteLoading` | wsf | (nhóm: wsf) | Đang tải lời mời | Loading the invitation | 招待を読み込み中 |  |  |
| `wsfInviteNotFound` | wsf | (nhóm: wsf) | Không tìm thấy lời mời | Invitation not found | 招待が見つかりません |  |  |
| `wsfInviteNotFoundText` | wsf | (nhóm: wsf) | Liên kết này không đúng hoặc đã bị xóa. Hãy kiểm tra lại với người đã gửi cho bạn. | This link is wrong or was deleted. Check with the person who sent it to you. | このリンクは正しくないか削除されています。送ってくれた人に確認してください。 |  |  |
| `errInviteInvalid` | err | (nhóm: err) | Mã mời không đúng, đã hết hạn hoặc đã bị thu hồi. | This invite code is wrong, has expired or was revoked. | 招待コードが正しくないか、期限切れ、または取り消されています。 |  |  |
| `errInviteJoinBlocked` | err | (nhóm: err) | Chưa tham gia được: không gian đã đủ người hoặc bạn đã thử quá nhiều lần. Hãy thử lại sau. | Couldn’t join: the workspace is full or you’ve tried too many times. Try again later. | 参加できません。ワークスペースが満員か、試行回数が多すぎます。しばらくしてからお試しください。 |  |  |
| `linkShareLimit` | link | (nhóm: link) | Đã đạt giới hạn lời mời. Hãy thu hồi bớt hoặc thử lại sau | You’ve reached the invite limit. Revoke some or try again later | 招待の上限に達しました。一部を取り消すか、後でお試しください |  |  |
| `inviteCodeHeadline` | invite | (nhóm: invite) | Mời đồng đội bằng một mã mời | Invite teammates with an invite code | 招待コードでメンバーを招待 |  |  |
| `inviteCodeShownOnce` | invite | (nhóm: invite) | Mã chỉ hiện một lần và dùng được cho một người. Hãy sao chép hoặc gửi ngay. | The code is shown once and works for one person. Copy or send it now. | コードは一度だけ表示され、1人が使用できます。今すぐコピーか送信してください。 |  |  |
| `inviteCodeCreate` | invite | (nhóm: invite) | Tạo mã mời | Create invite code | 招待コードを作成 |  |  |
| `inviteCodeCopy` | invite | (nhóm: invite) | Sao chép mã | Copy code | コードをコピー |  |  |
| `inviteCodeCopied` | invite | (nhóm: invite) | Đã sao chép mã mời | Invite code copied | 招待コードをコピーしました |  |  |
| `inviteCodeSend` | invite | (nhóm: invite) | Gửi mã | Send code | コードを送る |  |  |
| `wsfPasteTitle` | wsf | (nhóm: wsf) | Nhập mã mời | Enter an invite code | 招待コードを入力 |  |  |
| `wsfPasteHint` | wsf | (nhóm: wsf) | Dán mã mời vào đây | Paste the invite code here | 招待コードを貼り付けてください |  |  |
| `wsfPasteOpen` | wsf | (nhóm: wsf) | Xem lời mời | View invite | 招待を確認 |  |  |
| `wsfLoginToSee` | wsf | (nhóm: wsf) | Đăng nhập để xem lời mời | Sign in to view the invite | 招待を確認するにはログインしてください |  |  |
| `wsfLoginToSeeText` | wsf | (nhóm: wsf) | Sau khi đăng nhập bạn sẽ quay lại đúng lời mời này. | After signing in you’ll come back to this invite. | ログイン後、この招待に戻ります。 |  |  |
| `wsfLogin` | wsf | (nhóm: wsf) | Đăng nhập | Sign in | ログイン |  |  |
| `wsfInviteExpired` | wsf | (nhóm: wsf) | Liên kết đã hết hạn | The link has expired | リンクの有効期限が切れました |  |  |
| `wsfInviteRevoked` | wsf | (nhóm: wsf) | Liên kết không còn hiệu lực | The link is no longer valid | リンクは無効になりました |  |  |
| `wsfInviteRevokedText` | wsf | (nhóm: wsf) | Quản trị viên đã thu hồi liên kết này. Bạn chưa thể tham gia bằng nó. | An admin revoked this link. You can't join with it. | 管理者がこのリンクを取り消しました。これでは参加できません。 |  |  |
| `wsfOpenNotes` | wsf | (nhóm: wsf) | Mở ghi chú | Open notes | ノートを開く |  |  |
| `wsfWrongAccount` | wsf | (nhóm: wsf) | Lời mời này dành cho tài khoản khác | This invitation is for another account | この招待は別のアカウント宛てです |  |  |
| `wsfSwitchAccount` | wsf | (nhóm: wsf) | Đổi tài khoản | Switch account | アカウントを切り替え |  |  |
| `wsfContinueGoogle` | wsf | (nhóm: wsf) | Tiếp tục với Google | Continue with Google | Googleで続行 |  |  |
| `wsfContinueApple` | wsf | (nhóm: wsf) | Tiếp tục với Apple | Continue with Apple | Appleで続行 |  |  |
| `wsfAfterLogin` | wsf | (nhóm: wsf) | Đăng nhập xong, bạn quay lại đúng lời mời này. | After signing in, you'll come right back to this invitation. | ログイン後、この招待に戻ります。 |  |  |
| `wsfSlideAltHint` | wsf | (nhóm: wsf) | Có thể chạm vào nút tròn thay vì trượt. | You can tap the round button instead of sliding. | スライドの代わりに丸いボタンをタップすることもできます。 |  |  |
| `wsfStepSignIn` | wsf | (nhóm: wsf) | 1 · Đăng nhập | 1 · Sign in | 1 · ログイン |  |  |
| `wsfJoinAsRole` | wsf | (nhóm: wsf) | BẠN SẼ THAM GIA VỚI VAI TRÒ | YOU'LL JOIN AS | 参加時のロール |  |  |
| `wsfLinkValid6` | wsf | (nhóm: wsf) | Liên kết còn hiệu lực 6 ngày | The link is valid for 6 more days | リンクはあと6日間有効です |  |  |
| `wsfSlideOrTap` | wsf | (nhóm: wsf) | Trượt hoặc chạm để tham gia | Slide or tap to join | スライドまたはタップして参加 |  |  |
| `wsfClose` | wsf | (nhóm: wsf) | Đóng | Close | 閉じる |  |  |
| `wsfBack` | wsf | (nhóm: wsf) | Quay lại | Back | 戻る |  |  |
| `wsfRoleDescOwner` | wsf | (nhóm: wsf) | Quản lý mọi thứ: thành viên, gói, xóa không gian làm việc, chuyển quyền. | Manages everything: members, plan, deleting the workspace, transferring ownership. | すべてを管理：メンバー、プラン、ワークスペースの削除、オーナー権限の移譲。 |  |  |
| `wsfRoleDescAdmin` | wsf | (nhóm: wsf) | Quản lý thành viên và cài đặt chung; không xóa được không gian làm việc. | Manages members and shared settings; can't delete the workspace. | メンバーと共通設定を管理。ワークスペースは削除できません。 |  |  |
| `wsfRoleDescEditor` | wsf | (nhóm: wsf) | Tạo, sửa, xóa ghi chú, sự kiện và công việc. | Creates, edits and deletes notes, events and tasks. | ノート、予定、タスクを作成・編集・削除できます。 |  |  |
| `wsfRoleDescCommenter` | wsf | (nhóm: wsf) | Đọc mọi thứ và bình luận; không sửa nội dung. | Reads everything and comments; can't edit content. | すべて閲覧しコメントできます。内容は編集できません。 |  |  |
| `wsfRoleDescViewer` | wsf | (nhóm: wsf) | Chỉ đọc. | Read-only. | 閲覧のみ。 |  |  |
| `wsfAbilityCommenterYes1` | wsf | (nhóm: wsf) | Đọc mọi thứ và bình luận | Read everything and comment | すべて閲覧しコメント |  |  |
| `wsfAbilityCommenterNo1` | wsf | (nhóm: wsf) | Sửa nội dung | Edit content | 内容の編集 |  |  |
| `wsfAbilityViewerYes1` | wsf | (nhóm: wsf) | Đọc ghi chú và lịch | Read notes and calendar | ノートとカレンダーを閲覧 |  |  |
| `wsfAbilityViewerNo1` | wsf | (nhóm: wsf) | Bình luận hoặc sửa | Comment or edit | コメントや編集 |  |  |
| `wsfAbilityEditYes1` | wsf | (nhóm: wsf) | Xem và sửa mọi ghi chú | View and edit every note | すべてのノートを閲覧・編集 |  |  |
| `wsfAbilityEditYes2` | wsf | (nhóm: wsf) | Tạo sự kiện lịch, giao việc | Create calendar events, assign tasks | 予定の作成、タスクの割り当て |  |  |
| `wsfAbilityEditNo1` | wsf | (nhóm: wsf) | Mời hay xóa thành viên | Invite or remove members | メンバーの招待・削除 |  |  |
| `edVerChip` | ed | (nhóm: ed) | Lịch sử | History | 履歴 |  |  |
| `edVerBack` | ed | (nhóm: ed) | Quay lại | Back | 戻る |  |  |
| `edVerRetry` | ed | (nhóm: ed) | Thử lại | Try again | もう一度試す |  |  |
| `edVerListTitle` | ed | (nhóm: ed) | Lịch sử phiên bản | Version history | バージョン履歴 |  |  |
| `edVerLoadError` | ed | (nhóm: ed) | Không tải được lịch sử phiên bản | Couldn't load version history | バージョン履歴を読み込めませんでした |  |  |
| `edVerLoadErrorText` | ed | (nhóm: ed) | Kiểm tra kết nối rồi thử lại. Ở bản này lịch sử có thể chưa khả dụng. | Check your connection and try again. History may not be available in this version. | 接続を確認してもう一度お試しください。このバージョンでは履歴を利用できない場合があります。 |  |  |
| `edVerCurrent` | ed | (nhóm: ed) | Bản hiện tại | Current version | 現在のバージョン |  |  |
| `edVerFirst` | ed | (nhóm: ed) | Bản đầu tiên | First version | 最初のバージョン |  |  |
| `edVerNoChange` | ed | (nhóm: ed) | Không đổi nội dung | No content changes | 内容の変更なし |  |  |
| `edVerViewOnlyNote` | ed | (nhóm: ed) | Người xem và người bình luận chỉ xem, so sánh được; không khôi phục. | Viewers and commenters can view and compare, but can't restore. | 閲覧者とコメント担当は閲覧と比較のみ可能で、復元はできません。 |  |  |
| `edVerUnknownAuthor` | ed | (nhóm: ed) | Thành viên cũ | Former member | 元メンバー |  |  |
| `edVerViewTitle` | ed | (nhóm: ed) | Phiên bản | Version | バージョン |  |  |
| `edVerTabContent` | ed | (nhóm: ed) | Nội dung | Content | 内容 |  |  |
| `edVerTabDiff` | ed | (nhóm: ed) | So với hiện tại | Compared with current | 現在との比較 |  |  |
| `edVerOldBanner` | ed | (nhóm: ed) | Bạn đang xem bản cũ — chỉ đọc, ghi chú hiện tại không bị đổi. | You're viewing an old version — read-only, the current note isn't changed. | 古いバージョンを表示中です。読み取り専用で、現在のノートは変更されません。 |  |  |
| `edVerCurrentBanner` | ed | (nhóm: ed) | Đây là bản hiện tại của ghi chú. | This is the note's current version. | これはノートの現在のバージョンです。 |  |  |
| `edVerViewerNote` | ed | (nhóm: ed) | Bạn chỉ xem được bản này, không có nút khôi phục. | You can only view this version; there's no restore button. | このバージョンは閲覧のみ可能で、復元ボタンはありません。 |  |  |
| `edVerRestore` | ed | (nhóm: ed) | Khôi phục bản này | Restore this version | このバージョンを復元 |  |  |
| `edVerNotFoundTitle` | ed | (nhóm: ed) | Không tìm thấy phiên bản | Version not found | バージョンが見つかりません |  |  |
| `edVerNotFoundText` | ed | (nhóm: ed) | Phiên bản này không còn trong lịch sử. | This version is no longer in the history. | このバージョンは履歴にありません。 |  |  |
| `edVerToHistory` | ed | (nhóm: ed) | Về lịch sử | Back to history | 履歴に戻る |  |  |
| `edVerUntitled` | ed | (nhóm: ed) | Ghi chú không tên | Untitled note | 無題のノート |  |  |
| `edVerEmptyBlock` | ed | (nhóm: ed) | (trống) | (empty) | （空） |  |  |
| `edVerTableBlock` | ed | (nhóm: ed) | Bảng | Table | 表 |  |  |
| `edVerDiffNone` | ed | (nhóm: ed) | Không khác bản hiện tại. | No difference from the current version. | 現在のバージョンとの違いはありません。 |  |  |
| `edVerDiffTitleChanged` | ed | (nhóm: ed) | Tiêu đề đã đổi | Title changed | タイトルを変更 |  |  |
| `edVerKindChanged` | ed | (nhóm: ed) | đổi kiểu | type changed | 種類を変更 |  |  |
| `edVerDoneChanged` | ed | (nhóm: ed) | đổi trạng thái | status changed | 状態を変更 |  |  |
| `edVerReordered` | ed | (nhóm: ed) | Thứ tự khối đã đổi. | The order of blocks changed. | ブロックの順序が変わりました。 |  |  |
| `edVerRestoreTitle` | ed | (nhóm: ed) | Khôi phục phiên bản | Restore version | バージョンを復元 |  |  |
| `edVerRestoreHeadline` | ed | (nhóm: ed) | Khôi phục = tạo một bản mới. | Restoring creates a new version. | 復元すると新しいバージョンが作成されます。 |  |  |
| `edVerRestoreSafe` | ed | (nhóm: ed) | Bản hiện tại không bị xóa và lịch sử vẫn nguyên vẹn. | The current version isn't deleted and the history stays intact. | 現在のバージョンは削除されず、履歴もそのまま残ります。 |  |  |
| `edVerCardCurrent` | ed | (nhóm: ed) | Bản hiện tại | Current version | 現在のバージョン |  |  |
| `edVerCardSource` | ed | (nhóm: ed) | Bản sẽ khôi phục | Version to restore | 復元するバージョン |  |  |
| `edVerCardNew` | ed | (nhóm: ed) | Bản mới · bạn khôi phục | New version · restored by you | 新しいバージョン · あなたが復元 |  |  |
| `edVerNeedsNetwork` | ed | (nhóm: ed) | Cần mạng để khôi phục. Bạn đang ngoại tuyến nên nút bị khóa tạm thời. | You need a network connection to restore. You're offline, so the button is temporarily locked. | 復元にはネットワークが必要です。オフラインのため、ボタンは一時的にロックされています。 |  |  |
| `edVerAlreadyCurrent` | ed | (nhóm: ed) | Đây đã là bản hiện tại nên không cần khôi phục. | This is already the current version, so there's nothing to restore. | これはすでに現在のバージョンのため、復元は不要です。 |  |  |
| `edVerForbidden` | ed | (nhóm: ed) | Chỉ người chỉnh sửa trở lên mới khôi phục được. Bạn vẫn xem và so sánh được các bản. | Only editors and above can restore. You can still view and compare versions. | 復元できるのは編集者以上のみです。バージョンの閲覧と比較は引き続きできます。 |  |  |
| `edVerCancel` | ed | (nhóm: ed) | Hủy | Cancel | キャンセル |  |  |
| `edVerConfirm` | ed | (nhóm: ed) | Khôi phục | Restore | 復元 |  |  |
| `edVerBusy` | ed | (nhóm: ed) | Đang khôi phục… | Restoring… | 復元中… |  |  |
| `edVerClose` | ed | (nhóm: ed) | Đóng | Close | 閉じる |  |  |
| `edVerFailed` | ed | (nhóm: ed) | Chưa khôi phục được. Thử lại sau. | Couldn't restore. Try again later. | 復元できませんでした。後でもう一度お試しください。 |  |  |
| `edVerDoneTitle` | ed | (nhóm: ed) | Đã khôi phục | Restored | 復元しました |  |  |
| `edVerToNote` | ed | (nhóm: ed) | Về ghi chú | Back to note | ノートに戻る |  |  |
| `edVerSeeHistory` | ed | (nhóm: ed) | Xem lịch sử | View history | 履歴を見る |  |  |
| `edVerCompareChip` | ed | (nhóm: ed) | So sánh | Compare | 比較 |  |  |
| `edVerInfo` | ed | (nhóm: ed) | Phiên bản được lưu tự động theo mốc thời gian, ghi tên những người đã sửa. Chạm một bản để xem. | Versions are saved automatically at checkpoints, with the names of the people who edited. Tap one to view it. | バージョンは自動で保存され、編集した人の名前が記録されます。タップして表示します。 |  |  |
| `edVerFilterAll` | ed | (nhóm: ed) | Tất cả | All | すべて |  |  |
| `edVerFilterNamed` | ed | (nhóm: ed) | Bản đặt tên | Named | 名前付き |  |  |
| `edVerNamedEmpty` | ed | (nhóm: ed) | Chưa có bản nào được đặt tên. Mở một bản rồi chạm “Đặt tên”. | No versions have been named yet. Open one and tap “Name”. | 名前付きのバージョンはまだありません。バージョンを開いて「名前を付ける」をタップしてください。 |  |  |
| `edVerMenuOptions` | ed | (nhóm: ed) | Tùy chọn phiên bản | Version options | バージョンのオプション |  |  |
| `edVerMenuView` | ed | (nhóm: ed) | Xem phiên bản này | View this version | このバージョンを表示 |  |  |
| `edVerMenuCompare` | ed | (nhóm: ed) | So sánh với bản hiện tại | Compare with current | 現在のバージョンと比較 |  |  |
| `edVerScrubChip` | ed | (nhóm: ed) | Dòng thời gian | Timeline | タイムライン |  |  |
| `edVerNotNamed` | ed | (nhóm: ed) | Chưa đặt tên | Unnamed | 名前なし |  |  |
| `edVerNameAdd` | ed | (nhóm: ed) | Đặt tên | Name it | 名前を付ける |  |  |
| `edVerNameEdit` | ed | (nhóm: ed) | Sửa tên | Rename | 名前を変更 |  |  |
| `edVerNameTitleNew` | ed | (nhóm: ed) | Đặt tên phiên bản | Name this version | バージョンに名前を付ける |  |  |
| `edVerNameTitleEdit` | ed | (nhóm: ed) | Sửa tên phiên bản | Rename version | バージョン名を変更 |  |  |
| `edVerNameTitleView` | ed | (nhóm: ed) | Tên phiên bản | Version name | バージョン名 |  |  |
| `edVerNameHint` | ed | (nhóm: ed) | Tên (tối đa 40 ký tự) | Name (up to 40 characters) | 名前（最大40文字） |  |  |
| `edVerNameSuggest` | ed | (nhóm: ed) | Gợi ý | Suggestions | 候補 |  |  |
| `edVerNameSave` | ed | (nhóm: ed) | Lưu tên | Save name | 名前を保存 |  |  |
| `edVerNameBusy` | ed | (nhóm: ed) | Đang lưu… | Saving… | 保存中… |  |  |
| `edVerNameRemove` | ed | (nhóm: ed) | Xóa tên | Remove name | 名前を削除 |  |  |
| `edVerNameHelp` | ed | (nhóm: ed) | Đặt tên không đổi nội dung của phiên bản. | Naming a version doesn't change its content. | 名前を付けてもバージョンの内容は変わりません。 |  |  |
| `edVerNameViewerNote` | ed | (nhóm: ed) | Bạn thấy được tên phiên bản nhưng chỉ người chỉnh sửa trở lên mới đặt, sửa hoặc xóa được. | You can see version names, but only editors and above can add, edit or remove them. | バージョン名は閲覧できますが、追加・編集・削除ができるのは編集者以上のみです。 |  |  |
| `edVerNameNeedsNetwork` | ed | (nhóm: ed) | Cần mạng để đặt tên. Bạn đang ngoại tuyến. | You need a network connection to name it. You're offline. | 名前を付けるにはネットワークが必要です。現在オフラインです。 |  |  |
| `edVerNameFailed` | ed | (nhóm: ed) | Chưa lưu được tên. Thử lại sau. | Couldn't save the name. Try again later. | 名前を保存できませんでした。後でもう一度お試しください。 |  |  |
| `edVerNameForbidden` | ed | (nhóm: ed) | Chỉ người chỉnh sửa trở lên mới đặt được tên. | Only editors and above can name versions. | バージョンに名前を付けられるのは編集者以上のみです。 |  |  |
| `edVerCompareTitle` | ed | (nhóm: ed) | So sánh hai phiên bản | Compare two versions | 2つのバージョンを比較 |  |  |
| `edVerCompareModeUnified` | ed | (nhóm: ed) | Hợp nhất theo dòng | Unified by line | 行ごとに統合 |  |  |
| `edVerCompareModeColumns` | ed | (nhóm: ed) | Hai cột | Two columns | 2列 |  |  |
| `edVerCompareFrom` | ed | (nhóm: ed) | Từ (cũ) | From (older) | 比較元（古い） |  |  |
| `edVerCompareTo` | ed | (nhóm: ed) | Đến (mới) | To (newer) | 比較先（新しい） |  |  |
| `edVerComparePick` | ed | (nhóm: ed) | Chọn phiên bản | Choose a version | バージョンを選択 |  |  |
| `edVerCompareSame` | ed | (nhóm: ed) | Không có khác biệt | No differences | 違いはありません |  |  |
| `edVerCompareSameText` | ed | (nhóm: ed) | Hai phiên bản giống hệt nhau. | The two versions are identical. | 2つのバージョンは同一です。 |  |  |
| `edVerCompareBefore` | ed | (nhóm: ed) | Trước | Before | 前 |  |  |
| `edVerCompareAfter` | ed | (nhóm: ed) | Sau | After | 後 |  |  |
| `edVerCompareNeedTwo` | ed | (nhóm: ed) | Cần ít nhất hai phiên bản để so sánh. | You need at least two versions to compare. | 比較には2つ以上のバージョンが必要です。 |  |  |
| `edVerScrubTitle` | ed | (nhóm: ed) | Dòng thời gian | Timeline | タイムライン |  |  |
| `edVerScrubHint` | ed | (nhóm: ed) | Kéo để xem ghi chú ở từng thời điểm | Drag to see the note at each point in time | ドラッグして各時点のノートを表示 |  |  |
| `edVerScrubOpen` | ed | (nhóm: ed) | Xem chi tiết bản này | View details of this version | このバージョンの詳細を見る |  |  |
| `edVerScrubSingle` | ed | (nhóm: ed) | Ghi chú mới có một phiên bản. | This note has only one version. | このノートにはバージョンが1つしかありません。 |  |  |
| `edVerScrubSliderLabel` | ed | (nhóm: ed) | Chọn phiên bản theo thời gian | Choose a version by time | 時間でバージョンを選択 |  |  |
| `edVerNameSuggestions1` | ed | (nhóm: ed) | Bản gửi khách | Sent to client | 顧客提出版 |  |  |
| `edVerNameSuggestions2` | ed | (nhóm: ed) | Trước khi họp | Before the meeting | 会議前 |  |  |
| `edVerNameSuggestions3` | ed | (nhóm: ed) | Bản chốt | Finalized | 確定版 |  |  |
| `edVerNameSuggestions4` | ed | (nhóm: ed) | 最終版 | Final version | 最終版 |  | ja giống vi |
| `edVerNameSuggestions5` | ed | (nhóm: ed) | 共有用 | For sharing | 共有用 |  | ja giống vi |
| `edVerSummaryTitle` | ed | (nhóm: ed) | đổi tiêu đề | title changed | タイトルを変更 |  |  |
| `edVerSummarySep` | ed | (nhóm: ed) | ,  | ,  | 、 |  |  |
| `edFmtTouchBlockFirst` | ed | (nhóm: ed) | Chạm vào một khối trước | Tap a block first | 先にブロックをタップしてください |  |  |
| `edFmtStyleButton` | ed | (nhóm: ed) | Kiểu chữ và tô sáng | Text style and highlight | 文字スタイルとハイライト |  |  |
| `edInlineBold` | ed | (nhóm: ed) | Chữ đậm | Bold | 太字 |  |  |
| `edInlineItalic` | ed | (nhóm: ed) | Chữ nghiêng | Italic | 斜体 |  |  |
| `edInlineUnderline` | ed | (nhóm: ed) | Gạch chân | Underline | 下線 |  |  |
| `edInlineSelectFirst` | ed | (nhóm: ed) | Chọn chữ trước khi định dạng | Select some text first | 先に文字を選択してください |  |  |
| `edFmtStyleTitle` | ed | (nhóm: ed) | Kiểu chữ và tô sáng | Text style and highlight | 文字スタイルとハイライト |  |  |
| `edFmtStyleHint` | ed | (nhóm: ed) | Chọn kiểu và màu tô cho khối đang chọn (tô cả khối). | Choose a style and highlight color for the selected block (the whole block is highlighted). | 選択中のブロックのスタイルとハイライト色を選びます（ブロック全体に適用）。 |  |  |
| `edFmtStyleSection` | ed | (nhóm: ed) | Kiểu chữ (áp dụng cho khối đang chọn) | Text style (applies to the selected block) | 文字スタイル（選択中のブロックに適用） |  |  |
| `edFmtHighlightSection` | ed | (nhóm: ed) | Màu tô sáng | Highlight color | ハイライト色 |  |  |
| `edFmtStyleHeading` | ed | (nhóm: ed) | Tiêu đề | Heading | 見出し |  |  |
| `edFmtStyleSubheading` | ed | (nhóm: ed) | Tiêu đề phụ | Subheading | 小見出し |  |  |
| `edFmtStyleBody` | ed | (nhóm: ed) | Nội dung | Body | 本文 |  |  |
| `edFmtStyleMono` | ed | (nhóm: ed) | Monospace | Monospace | 等幅 |  | en giống vi |
| `edFmtNoHighlight` | ed | (nhóm: ed) | Bỏ tô sáng | No highlight | ハイライトなし |  |  |
| `edFmtClose` | ed | (nhóm: ed) | Xong | Done | 完了 |  |  |
| `edFmtTableButton` | ed | (nhóm: ed) | Chèn bảng | Insert table | 表を挿入 |  |  |
| `edFmtAddRow` | ed | (nhóm: ed) | Hàng | Row | 行 |  |  |
| `edFmtAddCol` | ed | (nhóm: ed) | Cột | Column | 列 |  |  |
| `edFmtDelRow` | ed | (nhóm: ed) | Xóa hàng | Delete row | 行を削除 |  |  |
| `edFmtDelCol` | ed | (nhóm: ed) | Xóa cột | Delete column | 列を削除 |  |  |
| `edFmtAddRowLabel` | ed | (nhóm: ed) | Thêm hàng sau hàng đang chọn | Add a row after the selected row | 選択中の行の後に行を追加 |  |  |
| `edFmtAddColLabel` | ed | (nhóm: ed) | Thêm cột sau cột đang chọn | Add a column after the selected column | 選択中の列の後に列を追加 |  |  |
| `edFmtOptions` | ed | (nhóm: ed) | Tùy chọn bảng | Table options | 表のオプション |  |  |
| `edFmtHeaderRow` | ed | (nhóm: ed) | Hàng đầu là tiêu đề | First row is a header | 1行目を見出しにする |  |  |
| `edFmtDeleteTable` | ed | (nhóm: ed) | Xóa bảng | Delete table | 表を削除 |  |  |
| `edFmtTableHint` | ed | (nhóm: ed) | Chạm một ô để sửa. Hàng và cột mới chèn sau ô đang chọn. Tối đa 6 cột và 20 hàng. | Tap a cell to edit. New rows and columns are inserted after the selected cell. Up to 6 columns and 20 rows. | セルをタップして編集します。新しい行と列は選択中のセルの後に挿入されます。最大6列・20行。 |  |  |
| `edFmtMaxRows` | ed | (nhóm: ed) | Tối đa 20 hàng | Up to 20 rows | 最大20行 |  |  |
| `edFmtMaxCols` | ed | (nhóm: ed) | Tối đa 6 cột | Up to 6 columns | 最大6列 |  |  |
| `edFmtMinRows` | ed | (nhóm: ed) | Bảng cần ít nhất 1 hàng | A table needs at least 1 row | 表には1行以上が必要です |  |  |
| `edFmtMinCols` | ed | (nhóm: ed) | Bảng cần ít nhất 1 cột | A table needs at least 1 column | 表には1列以上が必要です |  |  |
| `edFmtHighlightNames1` | ed | (nhóm: ed) | Vàng | Yellow | 黄色 |  |  |
| `edFmtHighlightNames2` | ed | (nhóm: ed) | Xanh lá | Green | 緑 |  |  |
| `edFmtHighlightNames3` | ed | (nhóm: ed) | Xanh dương | Blue | 青 |  |  |
| `edFmtHighlightNames4` | ed | (nhóm: ed) | Đỏ | Red | 赤 |  |  |
| `edFmtHighlightNames5` | ed | (nhóm: ed) | Cam | Orange | オレンジ |  |  |
| `edDueTitle` | ed | (nhóm: ed) | Checklist có hạn | Checklist with due dates | 期限付きチェックリスト |  |  |
| `edDueBack` | ed | (nhóm: ed) | Quay lại ghi chú | Back to note | ノートに戻る |  |  |
| `edDueChip` | ed | (nhóm: ed) | Việc có hạn | Due tasks | 期限付きタスク |  |  |
| `edDueLoadError` | ed | (nhóm: ed) | Không mở được ghi chú | Couldn't open the note | ノートを開けませんでした |  |  |
| `edDueRetry` | ed | (nhóm: ed) | Thử lại | Try again | もう一度試す |  |  |
| `edDueEmptyTitle` | ed | (nhóm: ed) | Chưa có việc cần làm | No tasks yet | タスクはまだありません |  |  |
| `edDueEmptyText` | ed | (nhóm: ed) | Thêm khối "Việc cần làm" trong ghi chú rồi quay lại đây để đặt hạn và nhắc. | Add a "To-do" block in the note, then come back here to set due dates and reminders. | ノートに「タスク」ブロックを追加してから、ここで期限とリマインダーを設定してください。 |  |  |
| `edDueInfo` | ed | (nhóm: ed) | Việc có hạn tự xuất hiện trong Việc đến hạn của Lịch và nhắc theo giờ bạn chọn. | Tasks with due dates appear in the Calendar's due tasks and remind you at the time you choose. | 期限付きタスクはカレンダーの期限タスクに自動表示され、選んだ時間にリマインドされます。 |  |  |
| `edDueNoDue` | ed | (nhóm: ed) | Chưa đặt hạn | No due date | 期限なし |  |  |
| `edDueUntitled` | ed | (nhóm: ed) | Việc chưa có nội dung | Task without text | 内容のないタスク |  |  |
| `edDueViewOnly` | ed | (nhóm: ed) | Bạn chỉ có quyền xem hoặc bình luận nên không đặt được hạn. | You can only view or comment, so you can't set due dates. | 閲覧またはコメントのみの権限のため、期限は設定できません。 |  |  |
| `edDueViewOnlyToast` | ed | (nhóm: ed) | Chỉ người chỉnh sửa trở lên mới đặt được hạn. | Only editors and above can set due dates. | 期限を設定できるのは編集者以上のみです。 |  |  |
| `edDueFailed` | ed | (nhóm: ed) | Chưa đặt được hạn. Thử lại sau. | Couldn't set the due date. Try again later. | 期限を設定できませんでした。後でもう一度お試しください。 |  |  |
| `edDueSaved` | ed | (nhóm: ed) | Đã lưu hạn | Due date saved | 期限を保存しました |  |  |
| `edDueGateTitle` | ed | (nhóm: ed) | Chưa bật thông báo | Notifications are off | 通知がオフです |  |  |
| `edDueGateText` | ed | (nhóm: ed) | Có việc đã đặt nhắc nhưng thông báo đang tắt nên lời nhắc chưa được gửi. | Some tasks have reminders but notifications are off, so reminders aren't being sent. | リマインダーを設定したタスクがありますが、通知がオフのため送信されていません。 |  |  |
| `edDueGateAction` | ed | (nhóm: ed) | Bật thông báo | Turn on notifications | 通知をオンにする |  |  |
| `edDueRemindUnavailable` | ed | (nhóm: ed) | Lời nhắc chưa khả dụng ở bản này. Hạn vẫn hiện trên Lịch. | Reminders aren't available in this version. Due dates still show on the Calendar. | このバージョンではリマインダーは利用できません。期限はカレンダーに引き続き表示されます。 |  |  |
| `edDueStateDone` | ed | (nhóm: ed) | đã xong | done | 完了 |  |  |
| `edDueStateOverdue` | ed | (nhóm: ed) | quá hạn | overdue | 期限切れ |  |  |
| `edDueStateToday` | ed | (nhóm: ed) | hôm nay | today | 今日 |  |  |
| `edDueStateUpcoming` | ed | (nhóm: ed) | sắp tới | upcoming | 予定 |  |  |
| `edDueStateNone` | ed | (nhóm: ed) | chưa đặt hạn | no due date | 期限なし |  |  |
| `edDueRemindOnTime` | ed | (nhóm: ed) | nhắc đúng hạn | remind at the due time | 期限時刻にリマインド |  |  |
| `edDueRemindHour` | ed | (nhóm: ed) | nhắc trước 1 giờ | remind 1 hour before | 1時間前にリマインド |  |  |
| `edExpChip` | ed | (nhóm: ed) | Xuất | Export | エクスポート |  |  |
| `edExpBack` | ed | (nhóm: ed) | Quay lại | Back | 戻る |  |  |
| `edExpTitle` | ed | (nhóm: ed) | Xuất ghi chú | Export note | ノートをエクスポート |  |  |
| `edExpLoadError` | ed | (nhóm: ed) | Không mở được ghi chú | Couldn't open the note | ノートを開けませんでした |  |  |
| `edExpRetry` | ed | (nhóm: ed) | Thử lại | Try again | もう一度試す |  |  |
| `edExpFormat` | ed | (nhóm: ed) | Định dạng | Format | 形式 |  |  |
| `edExpMarkdown` | ed | (nhóm: ed) | Markdown | Markdown | Markdown |  | en giống vi; ja giống vi |
| `edExpText` | ed | (nhóm: ed) | Văn bản | Text | テキスト |  |  |
| `edExpPdf` | ed | (nhóm: ed) | PDF | PDF | PDF |  | en giống vi; ja giống vi |
| `edExpPdfUnavailable` | ed | (nhóm: ed) | PDF chưa khả dụng ở bản này (chưa có bộ tạo PDF). Dùng Markdown hoặc Văn bản. | PDF isn't available in this version (no PDF generator yet). Use Markdown or Text. | このバージョンではPDFは利用できません（PDF生成機能がまだありません）。Markdownまたはテキストをご利用ください。 |  |  |
| `edExpOfflineOk` | ed | (nhóm: ed) | Tạo ngay trên máy, dùng được khi ngoại tuyến. | Created right on this device, works offline. | この端末上で作成され、オフラインでも使えます。 |  |  |
| `edExpNotIncluded` | ed | (nhóm: ed) | Bình luận và tệp đính kèm chưa được đưa vào tệp xuất. | Comments and attachments aren't included in the exported file. | コメントと添付ファイルはエクスポートされるファイルに含まれません。 |  |  |
| `edExpCreate` | ed | (nhóm: ed) | Tạo tệp | Create file | ファイルを作成 |  |  |
| `edExpCreating` | ed | (nhóm: ed) | Đang tạo tệp… | Creating file… | ファイルを作成中… |  |  |
| `edExpDone` | ed | (nhóm: ed) | Đã tạo tệp | File created | ファイルを作成しました |  |  |
| `edExpShare` | ed | (nhóm: ed) | Chia sẻ | Share | 共有 |  |  |
| `edExpShareUnavailable` | ed | (nhóm: ed) | Chia sẻ tệp chưa khả dụng ở bản này. | File sharing isn't available in this version. | このバージョンではファイル共有は利用できません。 |  |  |
| `edExpShared` | ed | (nhóm: ed) | Đã chuyển tệp tới hộp thoại chia sẻ | File sent to the share dialog | ファイルを共有ダイアログに渡しました |  |  |
| `edExpShareFailed` | ed | (nhóm: ed) | Chưa chia sẻ được tệp. | Couldn't share the file. | ファイルを共有できませんでした。 |  |  |
| `edExpAgain` | ed | (nhóm: ed) | Xuất lại với tùy chọn khác | Export again with other options | 別のオプションで再エクスポート |  |  |
| `edExpPreviewTitle` | ed | (nhóm: ed) | Xem trước | Preview | プレビュー |  |  |
| `edExpUntitled` | ed | (nhóm: ed) | Ghi chú không tên | Untitled note | 無題のノート |  |  |
| `edMeetTitle` | ed | (nhóm: ed) | Chế độ họp | Meeting mode | ミーティングモード |  |  |
| `edMeetBack` | ed | (nhóm: ed) | Quay lại | Back | 戻る |  |  |
| `edMeetFinish` | ed | (nhóm: ed) | Kết thúc | End | 終了 |  |  |
| `edMeetOffline` | ed | (nhóm: ed) | Ngoại tuyến — ghi nhanh vẫn lưu trên máy | Offline — quick notes are still saved on this device | オフライン — クイックメモはこの端末に保存されます |  |  |
| `edMeetViewerNotice` | ed | (nhóm: ed) | Bạn xem được đồng hồ họp; ghi quyết định và việc cần quyền chỉnh sửa. | You can see the meeting timer; recording decisions and tasks needs edit access. | ミーティングのタイマーは閲覧できます。決定事項やタスクの記録には編集権限が必要です。 |  |  |
| `edMeetDecision` | ed | (nhóm: ed) | Ghi quyết định | Record a decision | 決定事項を記録 |  |  |
| `edMeetAddTask` | ed | (nhóm: ed) | Thêm việc | Add a task | タスクを追加 |  |  |
| `edMeetNext` | ed | (nhóm: ed) | Mục tiếp theo | Next item | 次の項目 |  |  |
| `edMeetFinishMeeting` | ed | (nhóm: ed) | Kết thúc buổi họp | End the meeting | ミーティングを終了 |  |  |
| `edMeetPause` | ed | (nhóm: ed) | Tạm dừng | Pause | 一時停止 |  |  |
| `edMeetResume` | ed | (nhóm: ed) | Tiếp tục | Resume | 再開 |  |  |
| `edMeetPaused` | ed | (nhóm: ed) | Đang tạm dừng | Paused | 一時停止中 |  |  |
| `edMeetDecisionTitle` | ed | (nhóm: ed) | Ghi quyết định | Record a decision | 決定事項を記録 |  |  |
| `edMeetDecisionHint` | ed | (nhóm: ed) | Quyết định là gì? | What was decided? | 何が決まりましたか？ |  |  |
| `edMeetDecisionField` | ed | (nhóm: ed) | Nội dung quyết định | Decision text | 決定事項の内容 |  |  |
| `edMeetRecord` | ed | (nhóm: ed) | Ghi lại | Record | 記録 |  |  |
| `edMeetCancel` | ed | (nhóm: ed) | Hủy | Cancel | キャンセル |  |  |
| `edMeetTaskTitle` | ed | (nhóm: ed) | Thêm việc | Add a task | タスクを追加 |  |  |
| `edMeetTaskHint` | ed | (nhóm: ed) | Việc cần làm | Task to do | やること |  |  |
| `edMeetTaskField` | ed | (nhóm: ed) | Nội dung việc | Task text | タスクの内容 |  |  |
| `edMeetAssignTo` | ed | (nhóm: ed) | Giao cho | Assign to | 担当者 |  |  |
| `edMeetNobody` | ed | (nhóm: ed) | Chưa giao | Unassigned | 未割り当て |  |  |
| `edMeetDue` | ed | (nhóm: ed) | Hạn | Due | 期限 |  |  |
| `edMeetNoDue` | ed | (nhóm: ed) | Không hạn | No due date | 期限なし |  |  |
| `edMeetToday` | ed | (nhóm: ed) | Hôm nay | Today | 今日 |  |  |
| `edMeetTomorrow` | ed | (nhóm: ed) | Ngày mai | Tomorrow | 明日 |  |  |
| `edMeetInAWeek` | ed | (nhóm: ed) | 7 ngày nữa | In 7 days | 7日後 |  |  |
| `edMeetSummaryTitle` | ed | (nhóm: ed) | Tóm tắt buổi họp | Meeting summary | ミーティングの要約 |  |  |
| `edMeetShare` | ed | (nhóm: ed) | Chia sẻ | Share | 共有 |  |  |
| `edMeetSaveToNote` | ed | (nhóm: ed) | Lưu vào ghi chú | Save to note | ノートに保存 |  |  |
| `edMeetSavedToNote` | ed | (nhóm: ed) | Đã lưu vào ghi chú | Saved to the note | ノートに保存しました |  |  |
| `edMeetDone` | ed | (nhóm: ed) | Xong | Done | 完了 |  |  |
| `edMeetExitTitle` | ed | (nhóm: ed) | Thoát chế độ họp? | Leave meeting mode? | ミーティングモードを終了しますか？ |  |  |
| `edMeetExitBody` | ed | (nhóm: ed) | Quyết định và việc đã ghi vẫn nằm trong ghi chú. | Decisions and tasks you recorded stay in the note. | 記録した決定事項とタスクはノートに残ります。 |  |  |
| `edMeetStay` | ed | (nhóm: ed) | Ở lại | Stay | 残る |  |  |
| `edMeetLeave` | ed | (nhóm: ed) | Thoát | Leave | 終了する |  |  |
| `edMeetLoadError` | ed | (nhóm: ed) | Không mở được ghi chú họp | Couldn't open the meeting note | ミーティングのノートを開けませんでした |  |  |
| `edMeetRetry` | ed | (nhóm: ed) | Thử lại | Try again | もう一度試す |  |  |
| `edMeetCopied` | ed | (nhóm: ed) | Đã sao chép tóm tắt | Summary copied | 要約をコピーしました |  |  |
| `edMeetDecisionSaved` | ed | (nhóm: ed) | Đã ghi quyết định | Decision recorded | 決定事項を記録しました |  |  |
| `edMeetTaskSaved` | ed | (nhóm: ed) | Đã thêm việc | Task added | タスクを追加しました |  |  |
| `edMeetAgenda` | ed | (nhóm: ed) | Chương trình | Agenda | アジェンダ |  |  |
| `edMeetToEventTitle` | ed | (nhóm: ed) | Chữ thành sự kiện | Text to event | テキストから予定へ |  |  |
| `edMeetToEventOffline` | ed | (nhóm: ed) | Ngoại tuyến — sự kiện lưu trên máy, đồng bộ khi có mạng | Offline — the event is saved on this device and syncs when you're online | オフライン — 予定はこの端末に保存され、オンラインになると同期されます |  |  |
| `edMeetToEventHint` | ed | (nhóm: ed) | Chạm vào cụm được gạch chấm để tạo sự kiện. Chỉ phân tích trên máy bạn. | Tap a dotted-underline phrase to create an event. Analyzed only on your device. | 点線の付いたフレーズをタップして予定を作成します。解析はあなたの端末内でのみ行われます。 |  |  |
| `edMeetToEventViewer` | ed | (nhóm: ed) | Chỉ người có quyền chỉnh sửa mới tạo được sự kiện. | Only people with edit access can create events. | 予定を作成できるのは編集権限のある人のみです。 |  |  |
| `edMeetNoMatch` | ed | (nhóm: ed) | Không thấy ngày giờ nào trong ghi chú này. | No date or time found in this note. | このノートに日時が見つかりません。 |  |  |
| `edMeetFound` | ed | (nhóm: ed) | Ngày giờ tìm thấy | Dates and times found | 見つかった日時 |  |  |
| `edMeetSheetTitle` | ed | (nhóm: ed) | Tạo sự kiện từ ghi chú? | Create an event from the note? | ノートから予定を作成しますか？ |  |  |
| `edMeetEventName` | ed | (nhóm: ed) | Tên sự kiện | Event name | 予定名 |  |  |
| `edMeetDuration` | ed | (nhóm: ed) | Thời lượng | Duration | 所要時間 |  |  |
| `edMeetColor` | ed | (nhóm: ed) | Màu | Color | 色 |  |  |
| `edMeetSkip` | ed | (nhóm: ed) | Bỏ qua | Skip | スキップ |  |  |
| `edMeetCreate` | ed | (nhóm: ed) | Tạo sự kiện | Create event | 予定を作成 |  |  |
| `edMeetAskTime` | ed | (nhóm: ed) | Giờ nào? | What time? | 何時ですか？ |  |  |
| `edMeetNoTimeNote` | ed | (nhóm: ed) | Chưa có giờ trong chữ nên đặt 09:00; bạn sửa được sau. | The text has no time, so it's set to 09:00; you can change it later. | テキストに時刻がないため09:00に設定しました。あとで変更できます。 |  |  |
| `edMeetView` | ed | (nhóm: ed) | Xem | View | 表示 |  |  |
| `edMeetSavedOffline` | ed | (nhóm: ed) | Đã lưu trên máy, sẽ đồng bộ khi có mạng | Saved on this device, will sync when you're online | この端末に保存しました。オンラインになると同期されます |  |  |
| `edMeetEmptyName` | ed | (nhóm: ed) | Hãy đặt tên cho sự kiện | Give the event a name | 予定に名前を付けてください |  |  |
| `edMeetMinutes1h` | ed | (nhóm: ed) | 1 giờ | 1 hour | 1時間 |  |  |
| `edEvnBadge` | ed | (nhóm: ed) | Từ sự kiện · tự cập nhật | From an event · auto-updated | 予定から · 自動更新 |  |  |
| `edEvnOpenEvent` | ed | (nhóm: ed) | Mở sự kiện | Open event | 予定を開く |  |  |
| `edEvnWhoCanView` | ed | (nhóm: ed) | Ai xem và sửa | Who can view and edit | 閲覧・編集できる人 |  |  |
| `edEvnSeries` | ed | (nhóm: ed) | Ghi chú chung của cả chuỗi | Shared note for the whole series | シリーズ全体の共有ノート |  |  |
| `edEvnAccessTitle` | ed | (nhóm: ed) | Ai xem và sửa | Who can view and edit | 閲覧・編集できる人 |  |  |
| `edEvnAccessBack` | ed | (nhóm: ed) | Quay lại ghi chú | Back to note | ノートに戻る |  |  |
| `edEvnAccessIntro` | ed | (nhóm: ed) | Quyền xem và sửa theo vai trò trong không gian làm việc, không theo danh sách người được mời vào sự kiện. | View and edit access follows each person's role in the workspace, not the event's invitee list. | 閲覧・編集の権限はワークスペースでのロールに従い、予定の招待者リストには従いません。 |  |  |
| `edEvnAccessNote` | ed | (nhóm: ed) | Người được mời vào sự kiện chỉ nhận thông báo; việc mời không đổi quyền của họ với ghi chú này. | People invited to the event only get notifications; being invited doesn't change their access to this note. | 予定に招待された人は通知を受け取るだけで、招待によってこのノートへの権限は変わりません。 |  |  |
| `edEvnAccessNotMember` | ed | (nhóm: ed) | Người ngoài không gian làm việc không xem được ghi chú này, dù được mời vào sự kiện. | People outside the workspace can't see this note, even if invited to the event. | ワークスペース外の人は、予定に招待されていてもこのノートを見られません。 |  |  |
| `edEvnMe` | ed | (nhóm: ed) | Bạn | You | あなた |  |  |
| `edEvnInEvent` | ed | (nhóm: ed) | Có trong sự kiện | In the event | 予定に参加 |  |  |
| `edEvnCanView` | ed | (nhóm: ed) | Xem | View | 閲覧 |  |  |
| `edEvnCanComment` | ed | (nhóm: ed) | Bình luận | Comment | コメント |  |  |
| `edEvnCanEdit` | ed | (nhóm: ed) | Sửa | Edit | 編集 |  |  |
| `edEvnLoadError` | ed | (nhóm: ed) | Không tải được danh sách thành viên | Couldn't load the member list | メンバー一覧を読み込めませんでした |  |  |
| `edEvnRetry` | ed | (nhóm: ed) | Thử lại | Try again | もう一度試す |  |  |
| `edEvnNoMembers` | ed | (nhóm: ed) | Chưa có thành viên nào. | No members yet. | メンバーはまだいません。 |  |  |
| `edEvnNone` | ed | (nhóm: ed) | Không có quyền nào | No access | 権限なし |  |  |
| `edEvnOfflineTitle` | ed | (nhóm: ed) | Chưa có dữ liệu của ghi chú này | This note's data isn't here yet | このノートのデータはまだありません |  |  |
| `edEvnOfflineText` | ed | (nhóm: ed) | Ghi chú này chưa được tải về máy và đang ngoại tuyến nên chưa mở được. Đây không phải ghi chú trống — nội dung vẫn an toàn trên máy chủ. | This note hasn't been downloaded to this device and you're offline, so it can't open. It isn't an empty note — the content is still safe on the server. | このノートはこの端末にまだダウンロードされておらず、オフラインのため開けません。空のノートではありません。内容はサーバーに安全に保存されています。 |  |  |
| `edEvnOfflineAction` | ed | (nhóm: ed) | Thử tải lại | Try loading again | もう一度読み込む |  |  |
| `edEvnOfflineBack` | ed | (nhóm: ed) | Về danh sách ghi chú | Back to the notes list | ノート一覧に戻る |  |  |
| `edEvnAttendeesNone` | ed | (nhóm: ed) | Chưa mời ai | No one invited | 招待者なし |  |  |
| `edLockChip` | ed | (nhóm: ed) | Khóa | Lock | ロック |  |  |
| `edLockChipOn` | ed | (nhóm: ed) | Đã khóa | Locked | ロック中 |  |  |
| `edLockBack` | ed | (nhóm: ed) | Quay lại | Back | 戻る |  |  |
| `edLockTitle` | ed | (nhóm: ed) | Khóa ghi chú | Lock note | ノートをロック |  |  |
| `edLockSwitchLabel` | ed | (nhóm: ed) | Khóa ghi chú này | Lock this note | このノートをロック |  |  |
| `edLockSwitchSub` | ed | (nhóm: ed) | Chỉ ghi chú này, không ảnh hưởng ghi chú khác | Only this note, other notes aren't affected | このノートのみ。ほかのノートには影響しません |  |  |
| `edLockHideLabel` | ed | (nhóm: ed) | Ẩn xem trước ở danh sách | Hide preview in the list | 一覧でプレビューを隠す |  |  |
| `edLockHideSub` | ed | (nhóm: ed) | Cũng ẩn khỏi kết quả tìm kiếm (tiêu đề vẫn hiện) | Also hidden from search results (the title still shows) | 検索結果でも隠します（タイトルは表示されます） |  |  |
| `edLockRelockLabel` | ed | (nhóm: ed) | Khóa lại sau | Lock again after | 再ロックまでの時間 |  |  |
| `edLockInfoOff` | ed | (nhóm: ed) | Bật để yêu cầu xác thực mỗi khi mở ghi chú này. | Turn on to require authentication each time you open this note. | オンにすると、このノートを開くたびに認証が必要になります。 |  |  |
| `edLockInfoOn` | ed | (nhóm: ed) | Mở bằng Face ID/vân tay hoặc mã của thiết bị. Nội dung được che khi app vào nền, nên màn hình đa nhiệm không lộ ghi chú. Cài đặt chỉ áp dụng trên máy này. | Open with Face ID/fingerprint or the device passcode. Content is hidden when the app goes to the background, so the app switcher doesn't reveal the note. This setting applies only on this device. | Face ID／指紋または端末のパスコードで開きます。アプリがバックグラウンドに移るとノートの内容は隠されるため、アプリ切り替え画面にも表示されません。この設定はこの端末のみに適用されます。 |  |  |
| `edLockUnavailable` | ed | (nhóm: ed) | Khóa ghi chú chưa khả dụng ở bản này (chưa nối xác thực của thiết bị). | Note lock isn't available in this version (device authentication isn't connected yet). | このバージョンではノートのロックは利用できません（端末の認証が未接続です）。 |  |  |
| `edLockOffTitle` | ed | (nhóm: ed) | Tắt khóa ghi chú này? | Turn off lock for this note? | このノートのロックをオフにしますか？ |  |  |
| `edLockOffText` | ed | (nhóm: ed) | Ghi chú sẽ lại hiện xem trước trong danh sách và tìm kiếm. | The note will show its preview again in the list and in search. | ノートのプレビューが一覧と検索に再び表示されます。 |  |  |
| `edLockKeep` | ed | (nhóm: ed) | Giữ khóa | Keep lock | ロックを維持 |  |  |
| `edLockTurnOff` | ed | (nhóm: ed) | Tắt khóa | Turn off lock | ロックをオフ |  |  |
| `edLockLockedTitle` | ed | (nhóm: ed) | Ghi chú đã khóa | Note is locked | ノートはロックされています |  |  |
| `edLockLockedText` | ed | (nhóm: ed) | Xác thực để xem nội dung. | Authenticate to see the content. | 認証して内容を表示します。 |  |  |
| `edLockUnlock` | ed | (nhóm: ed) | Mở bằng sinh trắc học | Open with biometrics | 生体認証で開く |  |  |
| `edLockAuthenticating` | ed | (nhóm: ed) | Đang xác thực… | Authenticating… | 認証中… |  |  |
| `edLockFailed` | ed | (nhóm: ed) | Chưa nhận ra. Hãy thử lại. | Not recognized. Please try again. | 認識できませんでした。もう一度お試しください。 |  |  |
| `edLockTooMany` | ed | (nhóm: ed) | Sai quá 3 lần. Thử lại sau 30 giây. | Wrong more than 3 times. Try again in 30 seconds. | 3回以上失敗しました。30秒後にもう一度お試しください。 |  |  |
| `edLockUnavailableAuth` | ed | (nhóm: ed) | Thiết bị chưa bật xác thực nên chưa mở được ghi chú này. | Device authentication isn't set up, so this note can't be opened. | 端末の認証が設定されていないため、このノートを開けません。 |  |  |
| `edViewBack` | ed | (nhóm: ed) | Quay lại ghi chú | Back to note | ノートに戻る |  |  |
| `edViewLoadError` | ed | (nhóm: ed) | Không mở được ghi chú | Couldn't open the note | ノートを開けませんでした |  |  |
| `edViewRetry` | ed | (nhóm: ed) | Thử lại | Try again | もう一度試す |  |  |
| `edViewFindChip` | ed | (nhóm: ed) | Tìm trong ghi chú | Find in note | ノート内を検索 |  |  |
| `edViewFindHint` | ed | (nhóm: ed) | Tìm trong ghi chú | Find in note | ノート内を検索 |  |  |
| `edViewNone` | ed | (nhóm: ed) | Không có | None | なし |  |  |
| `edViewPrev` | ed | (nhóm: ed) | Kết quả trước | Previous result | 前の結果 |  |  |
| `edViewNext` | ed | (nhóm: ed) | Kết quả sau | Next result | 次の結果 |  |  |
| `edViewMatchCase` | ed | (nhóm: ed) | Phân biệt hoa/thường | Match case | 大文字と小文字を区別 |  |  |
| `edViewClear` | ed | (nhóm: ed) | Xóa từ khóa | Clear search | 検索語を消去 |  |  |
| `edViewFindEmptyDoc` | ed | (nhóm: ed) | Ghi chú này chưa có nội dung để tìm. | This note has no content to search yet. | このノートには検索できる内容がまだありません。 |  |  |
| `edViewCollapseChip` | ed | (nhóm: ed) | Gập/mở mục | Collapse/expand sections | セクションの折りたたみ／展開 |  |  |
| `edViewCollapseTitle` | ed | (nhóm: ed) | Gập/mở mục | Collapse/expand sections | セクションの折りたたみ／展開 |  |  |
| `edViewExpandAll` | ed | (nhóm: ed) | Mở tất cả | Expand all | すべて展開 |  |  |
| `edViewCollapseAll` | ed | (nhóm: ed) | Gập tất cả | Collapse all | すべて折りたたむ |  |  |
| `edViewCollapseNote` | ed | (nhóm: ed) | Trạng thái gập được nhớ riêng trên máy bạn, không ảnh hưởng người khác trong ghi chú chung. | Collapsed state is remembered only on your device and doesn't affect others in a shared note. | 折りたたみ状態はあなたの端末にのみ保存され、共有ノートの他の人には影響しません。 |  |  |
| `edViewNoSectionsTitle` | ed | (nhóm: ed) | Chưa có mục nào để gập | No sections to collapse yet | 折りたためるセクションはまだありません |  |  |
| `edViewNoSectionsText` | ed | (nhóm: ed) | Thêm tiêu đề mục trong ghi chú để gập/mở từng phần. | Add section headings in the note to collapse or expand each part. | ノートにセクション見出しを追加すると、各部分を折りたたみ／展開できます。 |  |  |
| `edLinksTitle` | ed | (nhóm: ed) | Liên kết giữa ghi chú | Links between notes | ノート間のリンク |  |  |
| `edLinksChip` | ed | (nhóm: ed) | Liên kết | Links | リンク |  |  |
| `edLinksBack` | ed | (nhóm: ed) | Quay lại ghi chú | Back to note | ノートに戻る |  |  |
| `edLinksLoadError` | ed | (nhóm: ed) | Không tải được liên kết | Couldn't load links | リンクを読み込めませんでした |  |  |
| `edLinksRetry` | ed | (nhóm: ed) | Thử lại | Try again | もう一度試す |  |  |
| `edLinksOutTitle` | ed | (nhóm: ed) | Liên kết trong ghi chú này | Links in this note | このノートのリンク |  |  |
| `edLinksOutEmpty` | ed | (nhóm: ed) | Ghi chú này chưa liên kết tới ghi chú nào. Thêm bằng nút bên dưới hoặc gõ [[Tên ghi chú]]. | This note doesn't link to any note yet. Add one with the button below or type [[Note name]]. | このノートはまだどのノートにもリンクしていません。下のボタンで追加するか、[[ノート名]]と入力してください。 |  |  |
| `edLinksGone` | ed | (nhóm: ed) | Ghi chú không còn (đã xóa hoặc đổi tên) | Note no longer exists (deleted or renamed) | ノートは存在しません（削除または名前変更） |  |  |
| `edLinksAdd` | ed | (nhóm: ed) | Thêm liên kết | Add link | リンクを追加 |  |  |
| `edLinksPickTitle` | ed | (nhóm: ed) | Chọn ghi chú để liên kết | Choose a note to link | リンクするノートを選択 |  |  |
| `edLinksPickEmpty` | ed | (nhóm: ed) | Chưa có ghi chú nào khác để liên kết. | There are no other notes to link yet. | リンクできるほかのノートはまだありません。 |  |  |
| `edLinksAdded` | ed | (nhóm: ed) | Đã thêm liên kết vào cuối ghi chú | Link added at the end of the note | ノートの末尾にリンクを追加しました |  |  |
| `edLinksAddFailed` | ed | (nhóm: ed) | Chưa thêm được liên kết. Thử lại sau. | Couldn't add the link. Try again later. | リンクを追加できませんでした。後でもう一度お試しください。 |  |  |
| `edLinksViewOnly` | ed | (nhóm: ed) | Bạn chỉ có quyền xem hoặc bình luận nên không thêm được liên kết. | You can only view or comment, so you can't add links. | 閲覧またはコメントのみの権限のため、リンクは追加できません。 |  |  |
| `edLinksHint` | ed | (nhóm: ed) | Gõ [[Tên ghi chú]] trong ghi chú để liên kết. Ghi chú được nhắc sẽ hiện mục "Được nhắc ở". | Type [[Note name]] in a note to link it. The mentioned note will show a "Mentioned in" section. | ノート内に[[ノート名]]と入力するとリンクできます。言及されたノートには「言及元」が表示されます。 |  |  |
| `edLinksBackEmpty` | ed | (nhóm: ed) | Chưa có ghi chú nào nhắc tới ghi chú này. | No note mentions this note yet. | このノートに言及しているノートはまだありません。 |  |  |
| `edPresMe` | ed | (nhóm: ed) | Bạn | You | あなた |  |  |
| `edPresTyping` | ed | (nhóm: ed) | Đang gõ | Typing | 入力中 |  |  |
| `edPresViewing` | ed | (nhóm: ed) | Đang xem | Viewing | 閲覧中 |  |  |
| `edPresBarFew` | ed | (nhóm: ed) | Ảnh của họ hiện ở đầu ghi chú. Khi họ thoát, ảnh tự biến mất. | Their avatars show at the top of the note. When they leave, the avatars disappear. | アバターはノートの上部に表示され、相手が退出すると消えます。 |  |  |
| `edPresOffline` | ed | (nhóm: ed) | Bạn đang ngoại tuyến nên app không hiện người đang xem và cũng không báo lỗi. Bạn vẫn đọc và sửa bình thường; mọi thay đổi gộp khi có mạng. | You're offline, so the app doesn't show who's viewing and doesn't report an error. You can still read and edit as usual; all changes merge when you're online. | オフラインのため、閲覧中の人は表示されず、エラーも出ません。通常どおり閲覧・編集でき、すべての変更はオンラインになると統合されます。 |  |  |
| `edPresUnavailableTitle` | ed | (nhóm: ed) | Chưa xem được người đang mở ghi chú | Can't see who has the note open | ノートを開いている人を表示できません |  |  |
| `edPresUnavailableText` | ed | (nhóm: ed) | Tính năng này chưa khả dụng ở bản này. Bạn vẫn đọc và sửa ghi chú bình thường. | This feature isn't available in this version. You can still read and edit the note as usual. | この機能はこのバージョンでは利用できません。ノートは通常どおり閲覧・編集できます。 |  |  |
| `edPresLockedTitle` | ed | (nhóm: ed) | Ghi chú đang khóa | The note is locked | ノートはロックされています |  |  |
| `edPresLockedText` | ed | (nhóm: ed) | Mở khóa ghi chú để xem ai đang mở nó. | Unlock the note to see who has it open. | ノートのロックを解除すると、開いている人を確認できます。 |  |  |
| `edPresBarHint` | ed | (nhóm: ed) | Chạm để xem đủ tên | Tap to see all names | タップして全員の名前を表示 |  |  |
| `edEdChipViewer` | ed | (nhóm: ed) | Chỉ xem | View only | 閲覧のみ |  |  |
| `edEdChipCommenter` | ed | (nhóm: ed) | Chỉ bình luận | Comment only | コメントのみ |  |  |
| `edEdBannerViewer` | ed | (nhóm: ed) | Chỉ xem: bạn đọc được nhưng không sửa được ghi chú này. | View only: you can read this note but can't edit it. | 閲覧のみ：このノートは読めますが、編集はできません。 |  |  |
| `edEdBannerCommenter` | ed | (nhóm: ed) | Bạn đọc và bình luận được, chưa sửa được nội dung. | You can read and comment, but can't edit the content yet. | 閲覧とコメントはできますが、内容の編集はまだできません。 |  |  |
| `edEdCheckBlocked` | ed | (nhóm: ed) | Bạn chỉ có quyền xem nên không đổi được ô này | You only have view access, so you can't change this box | 閲覧権限のみのため、このチェックは変更できません |  |  |
| `edEdRejectedTitle` | ed | (nhóm: ed) | Thay đổi của bạn bị từ chối | Your changes were rejected | 変更が拒否されました |  |  |
| `edEdRejectedText` | ed | (nhóm: ed) | Quyền của bạn bị hạ xuống lúc đang ngoại tuyến. Bản nháp vẫn giữ trên máy để bạn sao chép. | Your access was lowered while you were offline. Your draft is still kept on this device so you can copy it. | オフライン中に権限が引き下げられました。下書きはこの端末に保持されているので、コピーできます。 |  |  |
| `edEdDraftCaption` | ed | (nhóm: ed) | Bản nháp trên máy | Draft on this device | この端末の下書き |  |  |
| `edEdCopyDraft` | ed | (nhóm: ed) | Sao chép bản nháp | Copy draft | 下書きをコピー |  |  |
| `edEdDraftCopied` | ed | (nhóm: ed) | Đã sao chép bản nháp | Draft copied | 下書きをコピーしました |  |  |
| `edEdRejectedDetails` | ed | (nhóm: ed) | Chi tiết bị từ chối | Rejection details | 拒否の詳細 |  |  |
| `edEdOutline` | ed | (nhóm: ed) | Mục lục | Outline | 目次 |  |  |
| `edEdOutlineClose` | ed | (nhóm: ed) | Đóng | Close | 閉じる |  |  |
| `edEdToTop` | ed | (nhóm: ed) | Lên đầu ghi chú | Go to top of note | ノートの先頭へ |  |  |
| `edEdToBottom` | ed | (nhóm: ed) | Xuống cuối ghi chú | Go to bottom of note | ノートの末尾へ |  |  |
| `edEdCommentsChipEmpty` | ed | (nhóm: ed) | Bình luận | Comments | コメント |  |  |
| `edPageSaveBeforeAssign` | ed | (nhóm: ed) | Hãy lưu ghi chú trước khi giao việc. | Save the note before assigning a task. | タスクを割り当てる前にノートを保存してください。 |  |  |
| `edPageTodo` | ed | (nhóm: ed) | Việc cần làm | To-do | やること |  |  |
| `edPageNoAccessTitle` | ed | (nhóm: ed) | Bạn không có quyền xem ghi chú này | You don't have access to this note | このノートを閲覧する権限がありません |  |  |
| `edPageNoAccessText` | ed | (nhóm: ed) | Hãy nhờ chủ sở hữu hoặc quản trị viên của không gian làm việc mời bạn vào. | Ask the workspace owner or an admin to invite you. | ワークスペースのオーナーまたは管理者に招待を依頼してください。 |  |  |
| `edPageToNotesList` | ed | (nhóm: ed) | Về danh sách ghi chú | Back to the notes list | ノート一覧に戻る |  |  |
| `edPageOpenFailTitle` | ed | (nhóm: ed) | Chưa mở được ghi chú | Couldn't open the note | ノートを開けませんでした |  |  |
| `edPageOpenFailText` | ed | (nhóm: ed) | Có thể do mạng yếu. Bản đã lưu trên máy không bị mất. Thử lại khi có mạng. | The connection may be weak. The copy saved on this device isn't lost. Try again when you're online. | 接続が弱い可能性があります。この端末に保存済みの内容は失われていません。オンラインになってからもう一度お試しください。 |  |  |
| `edPageRetry` | ed | (nhóm: ed) | Thử lại | Try again | もう一度試す |  |  |
| `edPageTitleHint` | ed | (nhóm: ed) | Tiêu đề | Title | タイトル |  |  |
| `edPageNewNote` | ed | (nhóm: ed) | Ghi chú mới | New note | 新しいノート |  |  |
| `edPageOfflineBanner` | ed | (nhóm: ed) | Ngoại tuyến — bạn vẫn sửa được, thay đổi gộp khi có mạng | Offline — you can still edit, changes merge when you're online | オフライン — 編集は引き続きでき、変更はオンラインになると統合されます |  |  |
| `edPageTapBlockFirst` | ed | (nhóm: ed) | Chạm vào một khối trước | Tap a block first | 先にブロックをタップしてください |  |  |
| `edPageBackToList` | ed | (nhóm: ed) | Quay lại danh sách ghi chú | Back to the notes list | ノート一覧に戻る |  |  |
| `edPageSaved` | ed | (nhóm: ed) | Đã lưu | Saved | 保存済み |  |  |
| `edPageSaving` | ed | (nhóm: ed) | Đang lưu… | Saving… | 保存中… |  |  |
| `edPageSavedLocal` | ed | (nhóm: ed) | Đã lưu trên máy | Saved on this device | この端末に保存済み |  |  |
| `edPageSaveFailed` | ed | (nhóm: ed) | Chưa lưu được · Thử lại | Couldn't save · Try again | 保存できません · 再試行 |  |  |
| `edPageNewVersionPick` | ed | (nhóm: ed) | Có bản mới · Chọn | New version · Choose | 新しい版あり · 選択 |  |  |
| `edPageRetrySave` | ed | (nhóm: ed) | Thử lưu lại | Retry saving | 保存を再試行 |  |  |
| `edPagePickVersionToKeep` | ed | (nhóm: ed) | Chọn bản giữ lại | Choose which version to keep | 残す版を選択 |  |  |
| `edPageHeadingHint` | ed | (nhóm: ed) | Tiêu đề mục | Section heading | セクション見出し |  |  |
| `edPageSubheadingHint` | ed | (nhóm: ed) | Tiêu đề phụ | Subheading | 小見出し |  |  |
| `edPageMonoHint` | ed | (nhóm: ed) | Mã hoặc chữ đơn cách | Code or monospaced text | コードまたは等幅テキスト |  |  |
| `edPageBodyHint` | ed | (nhóm: ed) | Viết gì đó… | Write something… | 何か書いてみましょう… |  |  |
| `edPageUncheckTask` | ed | (nhóm: ed) | Bỏ tích việc | Uncheck task | タスクのチェックを外す |  |  |
| `edPageCheckTask` | ed | (nhóm: ed) | Tích hoàn thành việc | Mark task as done | タスクを完了にする |  |  |
| `edPageAssignTask` | ed | (nhóm: ed) | Giao việc | Assign task | タスクを割り当て |  |  |
| `edPageParagraph` | ed | (nhóm: ed) | Đoạn văn | Paragraph | 段落 |  |  |
| `edPageAddBlock` | ed | (nhóm: ed) | Thêm khối | Add block | ブロックを追加 |  |  |
| `edPageMoveUp` | ed | (nhóm: ed) | Đưa khối lên | Move block up | ブロックを上へ |  |  |
| `edPageMoveDown` | ed | (nhóm: ed) | Đưa khối xuống | Move block down | ブロックを下へ |  |  |
| `edMoreChip` | ed | (nhóm: ed) | Thêm | More | その他 |  |  |
| `edMoreTitle` | ed | (nhóm: ed) | Thao tác khác | More actions | その他の操作 |  |  |
| `edPageDeleteBlock` | ed | (nhóm: ed) | Xóa khối | Delete block | ブロックを削除 |  |  |
| `edPageEditedElsewhere` | ed | (nhóm: ed) | Ghi chú đã được sửa ở nơi khác | The note was edited elsewhere | ノートは別の場所で編集されました |  |  |
| `edPageNotSaved` | ed | (nhóm: ed) | Chưa lưu được | Couldn't save | 保存できませんでした |  |  |
| `edPageLeaveConflictText` | ed | (nhóm: ed) | Thay đổi của bạn chưa được lưu. Thoát bây giờ sẽ bỏ chúng. | Your changes aren't saved. Leaving now will discard them. | 変更は保存されていません。今退出すると破棄されます。 |  |  |
| `edPageLeaveFailText` | ed | (nhóm: ed) | Thay đổi gần nhất chưa lưu được. Thoát bây giờ sẽ mất phần chưa lưu. | Your latest changes couldn't be saved. Leaving now will lose the unsaved part. | 直近の変更を保存できませんでした。今退出すると未保存の部分が失われます。 |  |  |
| `edPageStay` | ed | (nhóm: ed) | Ở lại | Stay | 残る |  |  |
| `edPageLeaveDiscard` | ed | (nhóm: ed) | Thoát và bỏ | Leave and discard | 退出して破棄 |  |  |
| `edPageKeepMine` | ed | (nhóm: ed) | Giữ bản của tôi | Keep my version | 自分の版を残す |  |  |
| `edPageUseNew` | ed | (nhóm: ed) | Dùng bản mới | Use the new version | 新しい版を使う |  |  |
| `edPageLater` | ed | (nhóm: ed) | Để sau | Later | あとで |  |  |
| `navNotes` | nav | (nhóm: nav) | Ghi chú | Notes | ノート |  |  |
| `navCalendar` | nav | (nhóm: nav) | Lịch | Calendar | カレンダー |  |  |
| `navNotifications` | nav | (nhóm: nav) | Thông báo | Notifications | 通知 |  |  |
| `navSettings` | nav | (nhóm: nav) | Cài đặt | Settings | 設定 |  |  |
| `wsfPermView` | wsf | (nhóm: wsf) | Xem ghi chú, lịch và việc | View notes, calendar and tasks | ノート、カレンダー、タスクを閲覧 |  |  |
| `wsfPermComment` | wsf | (nhóm: wsf) | Bình luận | Comment | コメント |  |  |
| `wsfPermEdit` | wsf | (nhóm: wsf) | Tạo, sửa, xóa ghi chú, sự kiện và việc | Create, edit and delete notes, events and tasks | ノート、予定、タスクの作成・編集・削除 |  |  |
| `wsfPermInfo` | wsf | (nhóm: wsf) | Đổi tên và màu không gian | Rename the workspace and change its color | ワークスペースの名前と色の変更 |  |  |
| `wsfPermManage` | wsf | (nhóm: wsf) | Mời và đổi vai trò thành viên | Invite members and change their roles | メンバーの招待とロール変更 |  |  |
| `wsfPermTransfer` | wsf | (nhóm: wsf) | Chuyển quyền chủ sở hữu | Transfer ownership | オーナー権限の移譲 |  |  |
| `wsfPermDelete` | wsf | (nhóm: wsf) | Xóa không gian làm việc | Delete the workspace | ワークスペースの削除 |  |  |
| `wsfPermManageNote` | wsf | (nhóm: wsf) | Quản trị viên chỉ đổi được vai trò Người chỉnh sửa, Người bình luận, Người xem; không đụng tới Chủ sở hữu hay Quản trị viên khác. | Admins can only change the roles Editor, Commenter and Viewer; they can't touch the Owner or other Admins. | 管理者が変更できるのは編集者・コメント可・閲覧者のロールのみです。オーナーや他の管理者は変更できません。 |  |  |
| `errTaskBlockMissing` | err | (nhóm: err) | Không tìm thấy khối việc trong ghi chú. | Couldn't find the task block in the note. | ノート内にタスクブロックが見つかりません。 |  |  |
| `errTaskBlockOnly` | err | (nhóm: err) | Chỉ giao việc cho khối việc cần làm. | Tasks can only be assigned from a to-do block. | タスクを割り当てられるのは「やること」ブロックのみです。 |  |  |
| `errTaskNeedsText` | err | (nhóm: err) | Hãy nhập nội dung việc trước khi giao. | Enter the task text before assigning it. | 割り当てる前にタスクの内容を入力してください。 |  |  |
| `errAssigneeGone` | err | (nhóm: err) | Người được giao không còn trong không gian làm việc. | The assignee is no longer in the workspace. | 担当者はもうワークスペースにいません。 |  |  |
| `errOnePeriodType` | err | (nhóm: err) | Chỉ chọn một kiểu hạn. | Choose only one type of due date. | 期限の種類は1つだけ選んでください。 |  |  |
| `errDueNeedsTz` | err | (nhóm: err) | Hạn có giờ cần múi giờ. | A due time needs a time zone. | 時刻付きの期限にはタイムゾーンが必要です。 |  |  |
| `errPickDue` | err | (nhóm: err) | Hãy chọn hạn cho việc. | Choose a due date for the task. | タスクの期限を選んでください。 |  |  |
| `errNoPermMeetingNote` | err | (nhóm: err) | Bạn không có quyền tạo ghi chú cho cuộc họp | You don't have permission to create a note for the meeting | ミーティングのノートを作成する権限がありません |  |  |
| `errItemDeletedElsewhere` | err | (nhóm: err) | Mục này đã bị xóa ở máy khác. Chưa lưu gì. | This item was deleted on another device. Nothing was saved. | この項目は別の端末で削除されました。何も保存されていません。 |  |  |
| `errEventNotFoundDeleted` | err | (nhóm: err) | Không tìm thấy sự kiện (có thể đã bị xóa). | Couldn't find the event (it may have been deleted). | 予定が見つかりません（削除された可能性があります）。 |  |  |
| `errOccurrenceHasNote` | err | (nhóm: err) | Lần họp này đã có ghi chú. | This meeting already has a note. | このミーティングにはすでにノートがあります。 |  |  |
| `errNoteSaveRetryOnline` | err | (nhóm: err) | Không lưu được ghi chú. Thử lại khi có mạng. | Couldn't save the note. Try again when you're online. | ノートを保存できませんでした。オンラインになってからもう一度お試しください。 |  |  |
| `errNoteLinkFailed` | err | (nhóm: err) | Không gắn được ghi chú vào cuộc họp. | Couldn't attach the note to the meeting. | ノートをミーティングに添付できませんでした。 |  |  |
| `errNoPermAttachNote` | err | (nhóm: err) | Bạn không có quyền gắn ghi chú | You don't have permission to attach notes | ノートを添付する権限がありません |  |  |
| `errNoPermDetachNote` | err | (nhóm: err) | Bạn không có quyền gỡ ghi chú | You don't have permission to detach notes | ノートを外す権限がありません |  |  |
| `errEventNotFound` | err | (nhóm: err) | Không tìm thấy sự kiện. | Couldn't find the event. | 予定が見つかりません。 |  |  |
| `errEventHasNote` | err | (nhóm: err) | Sự kiện này đã có ghi chú. | This event already has a note. | この予定にはすでにノートがあります。 |  |  |
| `errNoPermCreateEvent` | err | (nhóm: err) | Bạn không có quyền tạo sự kiện | You don't have permission to create events | 予定を作成する権限がありません |  |  |
| `errNoPermEditEvent` | err | (nhóm: err) | Bạn không có quyền sửa sự kiện | You don't have permission to edit events | 予定を編集する権限がありません |  |  |
| `errNoPermDeleteEvent` | err | (nhóm: err) | Bạn không có quyền xóa sự kiện | You don't have permission to delete events | 予定を削除する権限がありません |  |  |
| `errNoPermRestoreEvent` | err | (nhóm: err) | Bạn không có quyền khôi phục sự kiện | You don't have permission to restore events | 予定を復元する権限がありません |  |  |
| `errEndAfterStart` | err | (nhóm: err) | Giờ kết thúc phải sau giờ bắt đầu. | The end time must be after the start time. | 終了時刻は開始時刻より後にしてください。 |  |  |
| `errCalendarNotLoaded` | err | (nhóm: err) | Lịch chưa tải xong, thử lại sau giây lát. | The calendar hasn't finished loading, try again in a moment. | カレンダーの読み込みが完了していません。しばらくしてからもう一度お試しください。 |  |  |
| `errEventSaveFailed` | err | (nhóm: err) | Không lưu được sự kiện. Kiểm tra mạng rồi thử lại. | Couldn't save the event. Check your connection and try again. | 予定を保存できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errEventDeleteFailed` | err | (nhóm: err) | Không xóa được sự kiện. Kiểm tra mạng rồi thử lại. | Couldn't delete the event. Check your connection and try again. | 予定を削除できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errEventRestoreFailed` | err | (nhóm: err) | Không khôi phục được sự kiện. Kiểm tra mạng rồi thử lại. | Couldn't restore the event. Check your connection and try again. | 予定を復元できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errNoPermMeetingNotes` | err | (nhóm: err) | Bạn không có quyền ghi chú cho cuộc họp | You don't have permission to take notes for the meeting | ミーティングのメモを取る権限がありません |  |  |
| `errWriteOneLine` | err | (nhóm: err) | Hãy ghi ít nhất một dòng | Write at least one line | 少なくとも1行は書いてください |  |  |
| `errNoPermEditNote` | err | (nhóm: err) | Bạn không có quyền sửa ghi chú này | You don't have permission to edit this note | このノートを編集する権限がありません |  |  |
| `errNoPermEditTemplate` | err | (nhóm: err) | Bạn không có quyền sửa mẫu | You don't have permission to edit templates | テンプレートを編集する権限がありません |  |  |
| `errOnlyTeamTemplates` | err | (nhóm: err) | Chỉ sửa được mẫu của team | Only your team's templates can be edited | 編集できるのはチームのテンプレートのみです |  |  |
| `errActionFailed` | err | (nhóm: err) | Không thực hiện được. Kiểm tra mạng rồi thử lại. | Couldn't do that. Check your connection and try again. | 実行できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errCannotShareNote` | err | (nhóm: err) | Không chia sẻ được ghi chú này | This note can't be shared | このノートは共有できません |  |  |
| `errPublicLinkOnPerm` | err | (nhóm: err) | Chỉ Chủ sở hữu hoặc Quản trị viên mới bật được liên kết công khai | Only the Owner or an Admin can turn on the public link | 公開リンクをオンにできるのはオーナーまたは管理者のみです |  |  |
| `errPublicLinkOnNet` | err | (nhóm: err) | Cần mạng để bật liên kết công khai | You need a network connection to turn on the public link | 公開リンクをオンにするにはネットワークが必要です |  |  |
| `errPublicLinkOffPerm` | err | (nhóm: err) | Chỉ Chủ sở hữu hoặc Quản trị viên mới tắt được liên kết công khai | Only the Owner or an Admin can turn off the public link | 公開リンクをオフにできるのはオーナーまたは管理者のみです |  |  |
| `errLinkCreateNet` | err | (nhóm: err) | Cần mạng để tạo liên kết | You need a network connection to create a link | リンクを作成するにはネットワークが必要です |  |  |
| `errPublicLinkOffNet` | err | (nhóm: err) | Cần mạng để tắt liên kết công khai | You need a network connection to turn off the public link | 公開リンクをオフにするにはネットワークが必要です |  |  |
| `errNoPermEditFolder` | err | (nhóm: err) | Bạn không có quyền sửa thư mục | You don't have permission to edit folders | フォルダを編集する権限がありません |  |  |
| `errNoPermEditTag` | err | (nhóm: err) | Bạn không có quyền sửa thẻ | You don't have permission to edit tags | タグを編集する権限がありません |  |  |
| `errTagMergeFailed` | err | (nhóm: err) | Không gộp được thẻ này | Couldn't merge this tag | このタグを統合できませんでした |  |  |
| `errNoPermEditTask` | err | (nhóm: err) | Bạn không có quyền sửa việc | You don't have permission to edit tasks | タスクを編集する権限がありません |  |  |
| `errTasksNotLoaded` | err | (nhóm: err) | Danh sách việc chưa tải xong, thử lại sau giây lát. | The task list hasn't finished loading, try again in a moment. | タスク一覧の読み込みが完了していません。しばらくしてからもう一度お試しください。 |  |  |
| `errTaskSaveFailed` | err | (nhóm: err) | Không lưu được việc. Kiểm tra mạng rồi thử lại. | Couldn't save the task. Check your connection and try again. | タスクを保存できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errNoPermAssignTask` | err | (nhóm: err) | Bạn không có quyền giao việc | You don't have permission to assign tasks | タスクを割り当てる権限がありません |  |  |
| `errTaskNotFoundDeleted` | err | (nhóm: err) | Không tìm thấy việc (có thể đã bị xóa). | Couldn't find the task (it may have been deleted). | タスクが見つかりません（削除された可能性があります）。 |  |  |
| `errNoPermWriteMeeting` | err | (nhóm: err) | Bạn không có quyền ghi vào ghi chú họp | You don't have permission to write to the meeting note | ミーティングのノートに書き込む権限がありません |  |  |
| `errNoteEditedElsewhereRetry` | err | (nhóm: err) | Ghi chú vừa được sửa ở nơi khác. Hãy thử lại. | The note was just edited elsewhere. Please try again. | ノートが別の場所で編集されました。もう一度お試しください。 |  |  |
| `errSaveRetryOnline` | err | (nhóm: err) | Không lưu được. Thử lại khi có mạng. | Couldn't save. Try again when you're online. | 保存できませんでした。オンラインになってからもう一度お試しください。 |  |  |
| `errDeleteForeverNet` | err | (nhóm: err) | Cần có mạng để xóa vĩnh viễn | You need a network connection to delete permanently | 完全に削除するにはネットワークが必要です |  |  |
| `errUndoFailed` | err | (nhóm: err) | Không hoàn tác được. Kiểm tra mạng rồi thử lại. | Couldn't undo. Check your connection and try again. | 元に戻せませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errMemberGone` | err | (nhóm: err) | Thành viên này không còn trong không gian làm việc | This member is no longer in the workspace | このメンバーはもうワークスペースにいません |  |  |
| `errCannotChangeOwnRole` | err | (nhóm: err) | Bạn không thể đổi vai trò của chính mình | You can't change your own role | 自分のロールは変更できません |  |  |
| `errNoPermSetRole` | err | (nhóm: err) | Bạn không có quyền đặt vai trò này | You don't have permission to set this role | このロールを設定する権限がありません |  |  |
| `errRoleChangeFailed` | err | (nhóm: err) | Không đổi được vai trò. Kiểm tra mạng rồi thử lại. | Couldn't change the role. Check your connection and try again. | ロールを変更できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errNoPermRemoveMember` | err | (nhóm: err) | Bạn không có quyền xóa thành viên này | You don't have permission to remove this member | このメンバーを削除する権限がありません |  |  |
| `errMemberRemoveFailed` | err | (nhóm: err) | Không xóa được thành viên. Kiểm tra mạng rồi thử lại. | Couldn't remove the member. Check your connection and try again. | メンバーを削除できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errAttachViewOnly` | err | (nhóm: err) | Bạn chỉ có quyền xem nên không thêm hay gỡ tệp được | You only have view access, so you can't add or remove files | 閲覧権限のみのため、ファイルの追加・削除はできません |  |  |
| `errTaskEditedElsewhere` | err | (nhóm: err) | Việc đã được sửa ở nơi khác | The task was edited elsewhere | タスクは別の場所で編集されました |  |  |
| `errNoteEditedElsewhere` | err | (nhóm: err) | Ghi chú đã được sửa ở nơi khác | The note was edited elsewhere | ノートは別の場所で編集されました |  |  |
| `errEventEditedElsewhere` | err | (nhóm: err) | Sự kiện đã được sửa ở nơi khác | The event was edited elsewhere | 予定は別の場所で編集されました |  |  |
| `errEventNotFoundElsewhere` | err | (nhóm: err) | Không tìm thấy sự kiện (có thể đã bị xóa ở nơi khác). | Couldn't find the event (it may have been deleted elsewhere). | 予定が見つかりません（別の場所で削除された可能性があります）。 |  |  |
| `errNoteNotFoundDeleted` | err | (nhóm: err) | Không tìm thấy ghi chú (có thể đã bị xóa). | Couldn't find the note (it may have been deleted). | ノートが見つかりません（削除された可能性があります）。 |  |  |
| `errNoteNotFoundElsewhere` | err | (nhóm: err) | Không tìm thấy ghi chú (có thể đã bị xóa ở nơi khác). | Couldn't find the note (it may have been deleted elsewhere). | ノートが見つかりません（別の場所で削除された可能性があります）。 |  |  |
| `errTaskNotFoundElsewhere` | err | (nhóm: err) | Không tìm thấy việc (có thể đã bị xóa ở nơi khác). | Couldn't find the task (it may have been deleted elsewhere). | タスクが見つかりません（別の場所で削除された可能性があります）。 |  |  |
| `errAgendaNeedsItem` | err | (nhóm: err) | Chương trình họp cần ít nhất một mục | The meeting agenda needs at least one item | ミーティングのアジェンダには項目が1つ以上必要です |  |  |
| `errConflictNoLonger` | err | (nhóm: err) | Xung đột này không còn cần xử lý. | This conflict no longer needs handling. | この競合はもう対応不要です。 |  |  |
| `errServerUnreachable` | err | (nhóm: err) | Không kết nối được máy chủ | Couldn't reach the server | サーバーに接続できません |  |  |
| `errFeatureUnavailable` | err | (nhóm: err) | Tính năng này chưa khả dụng ở bản này. | This feature isn't available in this version yet. | この機能はこのバージョンではまだ利用できません。 |  |  |
| `errNotRejectedAnymore` | err | (nhóm: err) | Thay đổi này không còn bị từ chối. | This change is no longer rejected. | この変更はもう拒否されていません。 |  |  |
| `errCalendarLoadFail` | err | (nhóm: err) | Chưa tải được lịch. Thử lại khi có mạng. | Couldn't load the calendar. Try again when you're online. | カレンダーを読み込めませんでした。オンラインになってからもう一度お試しください。 |  |  |
| `errNoPermViewCalendar` | err | (nhóm: err) | Bạn chưa có quyền xem lịch của không gian này | You don't have permission to view this workspace's calendar | このワークスペースのカレンダーを閲覧する権限がありません |  |  |
| `errTemplatesLoadFail` | err | (nhóm: err) | Chưa tải được mẫu. Thử lại khi có mạng. | Couldn't load templates. Try again when you're online. | テンプレートを読み込めませんでした。オンラインになってからもう一度お試しください。 |  |  |
| `errTagsLoadFail` | err | (nhóm: err) | Chưa tải được thẻ. Thử lại khi có mạng. | Couldn't load tags. Try again when you're online. | タグを読み込めませんでした。オンラインになってからもう一度お試しください。 |  |  |
| `errMembersLoadFail` | err | (nhóm: err) | Chưa tải được danh sách thành viên. Thử lại khi có mạng. | Couldn't load the member list. Try again when you're online. | メンバー一覧を読み込めませんでした。オンラインになってからもう一度お試しください。 |  |  |
| `errTrashLoadFail` | err | (nhóm: err) | Chưa tải được thùng rác. Thử lại khi có mạng. | Couldn't load the trash. Try again when you're online. | ゴミ箱を読み込めませんでした。オンラインになってからもう一度お試しください。 |  |  |
| `errFoldersLoadFail` | err | (nhóm: err) | Chưa tải được thư mục. Thử lại khi có mạng. | Couldn't load folders. Try again when you're online. | フォルダを読み込めませんでした。オンラインになってからもう一度お試しください。 |  |  |
| `errInviteLoadFail` | err | (nhóm: err) | Không tải được lời mời. Kiểm tra mạng rồi thử lại. | Couldn't load the invitation. Check your connection and try again. | 招待を読み込めませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errWorkspaceCreateFail` | err | (nhóm: err) | Không tạo được không gian. Kiểm tra mạng rồi thử lại. | Couldn't create the workspace. Check your connection and try again. | ワークスペースを作成できませんでした。接続を確認してもう一度お試しください。 |  |  |
| `errLocalDataOk` | err | (nhóm: err) | Dữ liệu đã lưu trên máy vẫn dùng được. Thử lại khi có mạng. | Data saved on this device still works. Try again when you're online. | この端末に保存済みのデータは引き続き使えます。オンラインになってからもう一度お試しください。 |  |  |
| `errWeakNetLocalSafe` | err | (nhóm: err) | Có thể do mạng yếu. Bản đã lưu trên máy không bị mất. Thử lại khi có mạng. | The connection may be weak. The copy saved on this device isn't lost. Try again when you're online. | 接続が弱い可能性があります。この端末に保存済みの内容は失われていません。オンラインになってからもう一度お試しください。 |  |  |
| `errNoPermViewNote` | err | (nhóm: err) | Bạn không có quyền xem ghi chú này | You don't have permission to view this note | このノートを閲覧する権限がありません |  |  |
| `errSaveFailed` | err | (nhóm: err) | Không lưu được | Couldn't save | 保存できませんでした |  |  |
| `errShareStateLoadFail` | err | (nhóm: err) | Chưa tải được trạng thái chia sẻ. Thử lại khi có mạng. | Couldn't load the sharing state. Try again when you're online. | 共有状態を読み込めませんでした。オンラインになってからもう一度お試しください。 |  |  |
| `repCustom` | rep | (nhóm: rep) | Lặp theo luật tùy chỉnh | Custom repeat rule | カスタムの繰り返し |  |  |
| `repNone` | rep | (nhóm: rep) | Không lặp | Does not repeat | 繰り返しなし |  |  |
| `repEveryDay` | rep | (nhóm: rep) | Mỗi ngày | Every day | 毎日 |  |  |
| `repWeekdays` | rep | (nhóm: rep) | Các ngày trong tuần | Every weekday | 平日（月〜金） |  |  |
| `repListSep` | rep | (nhóm: rep) | ,  | ,  | ・ |  |  |
| `wsfDangerHoldHint` | wsf | (nhóm: wsf) | Giữ để xác nhận | Hold to confirm | 長押しで確定 |  |  |
| `settingsMoreLabelNotesFolder` | settings | (nhóm: settings) | Thư mục mặc định cho ghi chú mới | Default folder for new notes | 新規ノートの既定フォルダ |  |  |
| `settingsMoreLabelNotesFontScale` | settings | (nhóm: settings) | Cỡ chữ trình soạn thảo | Editor font size | エディタの文字サイズ |  |  |
| `settingsMoreLabelNotesLineHeight` | settings | (nhóm: settings) | Giãn dòng | Line spacing | 行間 |  |  |
| `settingsMoreLabelNotesAutoChecklist` | settings | (nhóm: settings) | Gõ [] thành checklist | Turn [] into a checklist | []をチェックリストに変換 |  |  |
| `settingsMoreLabelNotesSpell` | settings | (nhóm: settings) | Kiểm tra chính tả | Spell check | スペルチェック |  |  |
| `settingsMoreLabelNotesOpenLast` | settings | (nhóm: settings) | Mở lại ghi chú đang sửa dở | Reopen the note you were editing | 編集中のノートを再度開く |  |  |
| `settingsMoreLabelGestSwipeL` | settings | (nhóm: settings) | Vuốt trái trên ghi chú | Swipe left on a note | ノートを左にスワイプ |  |  |
| `settingsMoreLabelGestSwipeR` | settings | (nhóm: settings) | Vuốt phải trên ghi chú | Swipe right on a note | ノートを右にスワイプ |  |  |
| `settingsMoreLabelGestLong` | settings | (nhóm: settings) | Nhấn giữ một ghi chú | Press and hold a note | ノートを長押し |  |  |
| `settingsMoreLabelGestFab` | settings | (nhóm: settings) | Nút + chạm một lần | Tap the + button once | ＋ボタンを1回タップ |  |  |
| `settingsMoreLabelFbHaptics` | settings | (nhóm: settings) | Rung phản hồi | Haptic feedback | 触覚フィードバック |  |  |
| `settingsMoreLabelFbSounds` | settings | (nhóm: settings) | Âm thanh thao tác | Action sounds | 操作音 |  |  |
| `settingsMoreLabelLookAccent` | settings | (nhóm: settings) | Màu nhấn | Accent color | アクセントカラー |  |  |
| `settingsMoreLabelLookDensity` | settings | (nhóm: settings) | Mật độ | Density | 密度 |  |  |
| `settingsMoreLabelLookRadius` | settings | (nhóm: settings) | Độ bo góc | Corner radius | 角の丸み |  |  |
| `settingsMoreLabelLookTouch` | settings | (nhóm: settings) | Vùng chạm tối thiểu | Minimum touch area | 最小タッチ領域 |  |  |
| `settingsMoreLabelLookHand` | settings | (nhóm: settings) | Tay thuận | Dominant hand | 利き手 |  |  |
| `settingsMoreLabelLookReach` | settings | (nhóm: settings) | Tầm với của ngón cái | Thumb reach | 親指の届く範囲 |  |  |
| `settingsMoreLabelLookOnehand` | settings | (nhóm: settings) | Chế độ một tay | One-handed mode | 片手モード |  |  |
| `settingsMoreLabelSetupDone` | settings | (nhóm: settings) | Tùy chỉnh lần đầu | First-time setup | 初回セットアップ |  |  |
| `settingsMoreLabelSetupOffered` | settings | (nhóm: settings) | Đã gợi ý tùy chỉnh lần đầu | First-time setup offered | 初回セットアップの案内済み |  |  |
| `settingsMoreLabelWeekDragHint` | settings | (nhóm: settings) | Đã xem gợi ý kéo để tạo (lịch tuần) | Week drag-to-create tip seen | 週表示のドラッグ作成ヒント表示済み |  |  |
| `settingsMoreLabelNotesFabHint` | settings | (nhóm: settings) | Đã xem gợi ý giữ nút + chọn mẫu | Hold-to-pick-template tip seen | テンプレート長押しヒント表示済み |  |  |
| `smartDefaultTodo` | smart | (nhóm: smart) | Việc cần làm | Tasks to do | やること |  |  |
| `smartDefaultWeek` | smart | (nhóm: smart) | Mới sửa tuần này | Edited this week | 今週編集 |  |  |
| `noteTimeWd1` | note | (nhóm: note) | T2 | Mon | 月 |  |  |
| `noteTimeWd2` | note | (nhóm: note) | T3 | Tue | 火 |  |  |
| `noteTimeWd3` | note | (nhóm: note) | T4 | Wed | 水 |  |  |
| `noteTimeWd4` | note | (nhóm: note) | T5 | Thu | 木 |  |  |
| `noteTimeWd5` | note | (nhóm: note) | T6 | Fri | 金 |  |  |
| `noteTimeWd6` | note | (nhóm: note) | T7 | Sat | 土 |  |  |
| `noteTimeWd7` | note | (nhóm: note) | CN | Sun | 日 |  |  |
| `tplMeetName` | tpl | (nhóm: tpl) | Họp | Meeting | 会議 |  |  |
| `tplMeetDesc` | tpl | (nhóm: tpl) | Thời gian, người dự, chương trình, quyết định và công việc. | Time, attendees, agenda, decisions and tasks. | 日時、参加者、議題、決定事項、タスク。 |  |  |
| `tplMeetTitle` | tpl | (nhóm: tpl) | Họp: [Chủ đề] | Meeting: [Topic] | 会議：[議題] |  |  |
| `tplMeetTime` | tpl | (nhóm: tpl) | Thời gian | Time | 日時 |  |  |
| `tplMeetTimeBody` | tpl | (nhóm: tpl) | [Ngày] · [Giờ] · [Phòng] | [Date] · [Time] · [Room] | [日付]・[時刻]・[会議室] |  |  |
| `tplMeetAttendees` | tpl | (nhóm: tpl) | Người tham dự | Attendees | 参加者 |  |  |
| `tplMeetAttendeesBody` | tpl | (nhóm: tpl) | [@người tham dự] | [@attendees] | [@参加者] |  |  |
| `tplMeetAgenda` | tpl | (nhóm: tpl) | Chương trình | Agenda | 議題 |  |  |
| `tplMeetAgenda1` | tpl | (nhóm: tpl) | 1. Cập nhật tiến độ | 1. Progress update | 1. 進捗報告 |  |  |
| `tplMeetAgenda2` | tpl | (nhóm: tpl) | 2. Vấn đề cần quyết | 2. Issues to decide | 2. 決定すべき事項 |  |  |
| `tplMeetDecisions` | tpl | (nhóm: tpl) | Quyết định | Decisions | 決定事項 |  |  |
| `tplDash` | tpl | (nhóm: tpl) | — | — | — |  |  |
| `tplMeetTasks` | tpl | (nhóm: tpl) | Công việc | Tasks | タスク |  |  |
| `tplMeetTaskBody` | tpl | (nhóm: tpl) | [Việc] — @người — hạn | [Task] — @person — due | [タスク] — @担当者 — 期限 |  |  |
| `tplRetroName` | tpl | (nhóm: tpl) | Retro | Retro | レトロスペクティブ |  | en giống vi |
| `tplRetroDesc` | tpl | (nhóm: tpl) | Nhìn lại sprint: điều tốt, điều cần cải thiện, hành động. | Look back at the sprint: what went well, what to improve, actions. | スプリントの振り返り：良かった点、改善点、アクション。 |  |  |
| `tplRetroTitle` | tpl | (nhóm: tpl) | Retro sprint [số] | Sprint [number] retro | スプリント[番号]のレトロ |  |  |
| `tplRetroGood` | tpl | (nhóm: tpl) | Tốt | Went well | 良かった点 |  |  |
| `tplBullet` | tpl | (nhóm: tpl) | •  | •  | •  |  |  |
| `tplRetroImprove` | tpl | (nhóm: tpl) | Cần cải thiện | To improve | 改善点 |  |  |
| `tplRetroTry` | tpl | (nhóm: tpl) | Thử nghiệm | Experiments | 試すこと |  |  |
| `tplRetroActions` | tpl | (nhóm: tpl) | Hành động | Actions | アクション |  |  |
| `tplRetroActionBody` | tpl | (nhóm: tpl) | [Hành động] — @người | [Action] — @person | [アクション] — @担当者 |  |  |
| `tplTodoName` | tpl | (nhóm: tpl) | Danh sách công việc | To-do list | やることリスト |  |  |
| `tplTodoDesc` | tpl | (nhóm: tpl) | Danh sách ô tích gọn cho một ngày hoặc một tuần. | A compact checklist for a day or a week. | 1日または1週間のコンパクトなチェックリスト。 |  |  |
| `tplTodoTitle` | tpl | (nhóm: tpl) | Công việc tuần này | This week's tasks | 今週のタスク |  |  |
| `tplTodoPriority` | tpl | (nhóm: tpl) | Ưu tiên | Priority | 優先 |  |  |
| `tplTodoFirst` | tpl | (nhóm: tpl) | [Việc quan trọng nhất] | [Most important task] | [最も重要なタスク] |  |  |
| `tplTodoSecond` | tpl | (nhóm: tpl) | [Việc thứ hai] | [Second task] | [2番目のタスク] |  |  |
| `tplTodoOther` | tpl | (nhóm: tpl) | Khác | Other | その他 |  |  |
| `tplMinName` | tpl | (nhóm: tpl) | Biên bản họp | Meeting minutes | 議事録 |  |  |
| `tplMinDesc` | tpl | (nhóm: tpl) | Biên bản chuẩn song ngữ Việt–Nhật: 議事録. | Standard bilingual English–Japanese minutes: 議事録. | 標準的な議事録（日本語）。 |  |  |
| `tplMinTitle` | tpl | (nhóm: tpl) | 議事録 / Biên bản | 議事録 / Minutes | 議事録 |  |  |
| `tplMinWhen` | tpl | (nhóm: tpl) | 日時 · Thời gian | 日時 · Date and time | 日時 |  |  |
| `tplMinDateBody` | tpl | (nhóm: tpl) | [2026/__/__] [__:__] | [2026/__/__] [__:__] | [2026/__/__] [__:__] |  |  |
| `tplMinWho` | tpl | (nhóm: tpl) | 出席者 · Người dự | 出席者 · Attendees | 出席者 |  |  |
| `tplMinWhoBody` | tpl | (nhóm: tpl) | [Tên những người có mặt] | [Names of people present] | [出席者の名前] |  |  |
| `tplMinTopics` | tpl | (nhóm: tpl) | 議題 · Nội dung | 議題 · Topics | 議題 |  |  |
| `tplMinNum` | tpl | (nhóm: tpl) | 1.  | 1.  | 1.  |  |  |
| `tplMinDecisions` | tpl | (nhóm: tpl) | 決定事項 · Quyết định | 決定事項 · Decisions | 決定事項 |  |  |
| `tplMinNext` | tpl | (nhóm: tpl) | 次回 · Lần họp sau | 次回 · Next meeting | 次回 |  |  |
| `tplMinNextBody` | tpl | (nhóm: tpl) | [日付] | [日付] | [日付] |  | en giống vi; ja giống vi |
| `lockRelockImmediately` | lock | (nhóm: lock) | Ngay | Immediately | すぐに |  |  |
| `lockRelockOneMinute` | lock | (nhóm: lock) | 1 phút | 1 minute | 1分後 |  |  |
| `lockRelockFiveMinutes` | lock | (nhóm: lock) | 5 phút | 5 minutes | 5分後 |  |  |
| `errRuleOnlyOwnerTransfer` | err | (nhóm: err) | Chỉ Chủ sở hữu mới chuyển được quyền sở hữu. | Only the Owner can transfer ownership. | 所有権を移せるのはオーナーだけです。 |  |  |
| `errRuleAlreadyOwner` | err | (nhóm: err) | Bạn đang là Chủ sở hữu rồi. Hãy chọn một thành viên khác. | You are already the Owner. Choose another member. | すでにあなたがオーナーです。ほかのメンバーを選んでください。 |  |  |
| `errRuleRecipientNotMember` | err | (nhóm: err) | Người nhận phải đang là thành viên của không gian này. | The recipient must be a member of this workspace. | 受け取る人はこのワークスペースのメンバーである必要があります。 |  |  |
| `errRuleYouNotMember` | err | (nhóm: err) | Bạn không còn là thành viên của không gian này. | You are no longer a member of this workspace. | あなたはもうこのワークスペースのメンバーではありません。 |  |  |
| `errRuleOnlyMemberDelete` | err | (nhóm: err) | Bạn là thành viên duy nhất. Muốn bỏ không gian này, hãy xóa nó. | You are the only member. To get rid of this workspace, delete it. | メンバーはあなただけです。このワークスペースをなくすには削除してください。 |  |  |
| `errRuleOwnerMustTransfer` | err | (nhóm: err) | Hãy chuyển quyền Chủ sở hữu cho người khác trước khi rời. | Transfer ownership to someone else before leaving. | 退出する前に、ほかの人へオーナー権限を移してください。 |  |  |
| `errRulePersonGone` | err | (nhóm: err) | Người này không còn trong không gian. | This person is no longer in the workspace. | この人はもうワークスペースにいません。 |  |  |
| `errRuleUseLeaveInstead` | err | (nhóm: err) | Muốn tự rời, hãy dùng "Rời không gian". | To leave yourself, use "Leave workspace". | 自分で退出するには「ワークスペースを退出」を使ってください。 |  |  |
| `errRuleNoPermRemove` | err | (nhóm: err) | Bạn không có quyền xóa thành viên. | You do not have permission to remove members. | メンバーを削除する権限がありません。 |  |  |
| `errRuleNoPermRemoveThis` | err | (nhóm: err) | Bạn không có quyền xóa thành viên này. | You do not have permission to remove this member. | このメンバーを削除する権限がありません。 |  |  |
| `errRuleOnlyOwnerDelete` | err | (nhóm: err) | Chỉ Chủ sở hữu mới xóa được không gian làm việc. | Only the Owner can delete the workspace. | ワークスペースを削除できるのはオーナーだけです。 |  |  |
| `errRuleNameMismatch` | err | (nhóm: err) | Tên bạn gõ chưa khớp với tên không gian. | The name you typed does not match the workspace name. | 入力した名前がワークスペース名と一致しません。 |  |  |
| `errEventTitleEmpty` | err | (nhóm: err) | Nhập tên sự kiện trước khi lưu. | Enter an event name before saving. | 保存する前に予定名を入力してください。 |  |  |
| `errTaskTitleEmpty` | err | (nhóm: err) | Nhập tên việc trước khi thêm. | Enter a task name before adding. | 追加する前にタスク名を入力してください。 |  |  |
| `errTagNameEmpty` | err | (nhóm: err) | Hãy nhập tên thẻ | Enter a tag name | タグ名を入力してください |  |  |
| `errFolderNameEmpty` | err | (nhóm: err) | Hãy nhập tên thư mục | Enter a folder name | フォルダ名を入力してください |  |  |
| `errTemplateNameEmpty` | err | (nhóm: err) | Hãy nhập tên mẫu | Enter a template name | テンプレート名を入力してください |  |  |
| `errTagTaken` | err | (nhóm: err) | Đã có thẻ này | This tag already exists | このタグはすでにあります |  |  |
| `errFolderNameTaken` | err | (nhóm: err) | Đã có thư mục tên này | A folder with this name already exists | 同じ名前のフォルダがすでにあります |  |  |
| `errTemplateNameTaken` | err | (nhóm: err) | Đã có mẫu tên này | A template with this name already exists | 同じ名前のテンプレートがすでにあります |  |  |
| `wsUndoLeftSoon` | ws | (nhóm: ws) | sắp hết hạn | expiring soon | まもなく期限切れ |  |  |
| `authReasonEnableLock` | auth | (nhóm: auth) | Bật khóa ứng dụng | Turn on app lock | アプリのロックをオンにする |  |  |
| `authReasonDisableLock` | auth | (nhóm: auth) | Tắt khóa ứng dụng | Turn off app lock | アプリのロックをオフにする |  |  |
| `authReasonOpenNote` | auth | (nhóm: auth) | Mở ghi chú đã khóa | Open the locked note | ロックされたノートを開く |  |  |
| `errNoteLinkSaveFailed` | err | (nhóm: err) | Không lưu được liên kết ghi chú | Could not save the note link | ノートのリンクを保存できませんでした |  |  |
| `syncRejFallbackTitle` | sync | (nhóm: sync) | Thay đổi | Change | 変更 |  |  |
| `calQuickRepeatDaily` | cal | (nhóm: cal) | Lặp lại hằng ngày | Repeats daily | 毎日繰り返し |  |  |
| `calQuickRepeatWeekly` | cal | (nhóm: cal) | Lặp lại hằng tuần | Repeats weekly | 毎週繰り返し |  |  |
| `calQuickRepeatMonthly` | cal | (nhóm: cal) | Lặp lại hằng tháng | Repeats monthly | 毎月繰り返し |  |  |
| `calQuickRepeatYearly` | cal | (nhóm: cal) | Lặp lại hằng năm | Repeats yearly | 毎年繰り返し |  |  |
| `storedCopyWord` | stored | (nhóm: stored) | bản sao | copy | コピー |  |  |
| `storedTeamTemplateDesc` | stored | (nhóm: stored) | Mẫu của team. | Team template. | チームのテンプレート。 |  |  |
| `storedSmartFolderFallback` | stored | (nhóm: stored) | Thư mục thông minh | Smart folder | スマートフォルダ |  |  |
| `crashBlockTitle` | crash | (nhóm: crash) | Có lỗi xảy ra | Something went wrong | 問題が発生しました |  |  |
| `crashBlockText` | crash | (nhóm: crash) | Màn này gặp sự cố nên không hiển thị được. Hãy thử lại, hoặc quay về Ghi chú. | This screen ran into a problem and cannot be shown. Try again, or go back to Notes. | この画面で問題が発生したため表示できません。もう一度試すか、ノートに戻ってください。 |  |  |
| `crashBlockRetry` | crash | (nhóm: crash) | Thử lại | Try again | もう一度試す |  |  |
| `crashBlockHome` | crash | (nhóm: crash) | Về Ghi chú | Back to Notes | ノートに戻る |  |  |
| `exportEstimateLabel` | export | (nhóm: export) | Dung lượng ước tính | Estimated size | 推定サイズ |  |  |
| `exportEstimateNone` | export | (nhóm: export) | Chưa chọn gì | Nothing selected | 未選択 |  |  |
| `errExportWriteFailed` | err | (nhóm: err) | Không tạo được tệp để chia sẻ. Hãy kiểm tra dung lượng trống rồi thử lại. | Couldn't create the file to share. Check free storage and try again. | 共有するファイルを作成できませんでした。空き容量を確認して、もう一度お試しください。 |  |  |
| `wsDefaultName` | ws | (nhóm: ws) | Không gian của tôi | My workspace | マイワークスペース |  |  |
| `authChooseLocalUser` | auth | (nhóm: auth) | Người dùng trên máy này | This device's user | この端末のユーザー |  |  |
| `authProfileEmailLocal` | auth | (nhóm: auth) | Dữ liệu nằm trên máy này, chưa gắn với tài khoản nào. | Your data stays on this device and isn't linked to any account. | データはこの端末にあり、どのアカウントにも紐付いていません。 |  |  |
| `settingsCalOpenWith` | settings | (nhóm: settings) | Khi mở lịch | When you open the calendar | カレンダーを開いたとき |  |  |
| `settingsCalView` | settings | (nhóm: settings) | Kiểu xem mặc định | Default view | 既定のビュー |  |  |
| `settingsCalViewHint` | settings | (nhóm: settings) | Lịch mở ở kiểu này lần đầu mỗi lần vào app; vẫn đổi nhanh được trong lịch. | The calendar opens like this the first time each time you open the app; you can still switch inside it. | アプリを開くたびに、最初はこの表示でカレンダーが開きます。中でいつでも切り替えられます。 |  |  |
| `settingsCalViewMonth` | settings | (nhóm: settings) | Tháng | Month | 月 |  |  |
| `settingsCalViewWeek` | settings | (nhóm: settings) | Tuần | Week | 週 |  |  |
| `settingsCalViewDay` | settings | (nhóm: settings) | Ngày | Day | 日 |  |  |
| `settingsCalViewList` | settings | (nhóm: settings) | Danh sách | List | リスト |  |  |
| `authLoginEmailLabel` | auth | (nhóm: auth) | Email | Email | メールアドレス |  | en giống vi |
| `authLoginPasswordLabel` | auth | (nhóm: auth) | Mật khẩu | Password | パスワード |  |  |
| `authLoginSubmitIn` | auth | (nhóm: auth) | Đăng nhập | Sign in | ログイン |  |  |
| `authLoginSubmitUp` | auth | (nhóm: auth) | Tạo tài khoản | Create account | アカウントを作成 |  |  |
| `authLoginToggleToUp` | auth | (nhóm: auth) | Chưa có tài khoản? Đăng ký | No account yet? Sign up | アカウントをお持ちでない方は登録 |  |  |
| `authLoginToggleToIn` | auth | (nhóm: auth) | Đã có tài khoản? Đăng nhập | Already have an account? Sign in | アカウントをお持ちの方はログイン |  |  |
| `authLoginForgot` | auth | (nhóm: auth) | Quên mật khẩu? | Forgot password? | パスワードをお忘れですか？ |  |  |
| `authLoginResetSent` | auth | (nhóm: auth) | Nếu email này có tài khoản, chúng tôi đã gửi thư đặt lại mật khẩu. Hãy kiểm tra hộp thư. | If this email has an account, we sent a password reset message. Check your inbox. | このメールアドレスにアカウントがある場合、パスワード再設定のメールを送信しました。受信トレイをご確認ください。 |  |  |
| `authLoginErrEmail` | auth | (nhóm: auth) | Email chưa đúng định dạng. | That email doesn't look right. | メールアドレスの形式が正しくありません。 |  |  |
| `authLoginErrPasswordShort` | auth | (nhóm: auth) | Mật khẩu cần ít nhất 6 ký tự. | The password needs at least 6 characters. | パスワードは6文字以上にしてください。 |  |  |
| `authLoginErrWrong` | auth | (nhóm: auth) | Email hoặc mật khẩu chưa đúng. | The email or password is incorrect. | メールアドレスまたはパスワードが正しくありません。 |  |  |
| `authLoginErrEmailInUse` | auth | (nhóm: auth) | Email này đã có tài khoản. Hãy đăng nhập. | This email already has an account. Sign in instead. | このメールアドレスは登録済みです。ログインしてください。 |  |  |
| `authLoginErrWeak` | auth | (nhóm: auth) | Mật khẩu quá yếu. Hãy dùng ít nhất 6 ký tự. | That password is too weak. Use at least 6 characters. | パスワードが弱すぎます。6文字以上にしてください。 |  |  |
| `authLoginErrTooMany` | auth | (nhóm: auth) | Thử quá nhiều lần. Hãy đợi một lúc rồi thử lại. | Too many attempts. Wait a while and try again. | 試行回数が多すぎます。しばらくしてからもう一度お試しください。 |  |  |
| `authLoginErrDisabled` | auth | (nhóm: auth) | Tài khoản này đã bị khóa. | This account has been disabled. | このアカウントは無効になっています。 |  |  |
| `settingsAccountViaEmail` | settings | (nhóm: settings) | Đăng nhập bằng email | Signed in with email | メールでログイン中 |  |  |
| `syncHeadDisabled` | sync | (nhóm: sync) | Chưa bật đồng bộ | Sync is off | 同期はオフです |  |  |
| `syncHeadDisabledText` | sync | (nhóm: sync) | Ghi chú, lịch và việc của bạn đang được lưu an toàn trên máy này. Bật đồng bộ để dùng trên nhiều máy. | Your notes, calendar and tasks are stored safely on this device. Turn on sync to use them on several devices. | メモ・カレンダー・タスクはこの端末に安全に保存されています。複数の端末で使うには同期をオンにしてください。 |  |  |
| `syncHeadDisabledAccountText` | sync | (nhóm: sync) | Đồng bộ cần đăng nhập bằng tài khoản. Hiện bạn đang dùng bản lưu trên máy này. | Sync needs an account sign-in. You are currently using the copy stored on this device. | 同期にはアカウントでのサインインが必要です。現在はこの端末内のデータを使っています。 |  |  |
| `syncHeadDisabledConsentText` | sync | (nhóm: sync) | Cần đồng ý các điều khoản trước khi đồng bộ. | You need to accept the terms before syncing. | 同期する前に利用規約への同意が必要です。 |  |  |
| `syncHeadDisabledNoServerText` | sync | (nhóm: sync) | Chưa kết nối được máy chủ nên chưa đồng bộ được. Dữ liệu vẫn an toàn trên máy. | Can't reach the server, so sync isn't available. Your data is still safe on this device. | サーバーに接続できないため同期できません。データはこの端末に安全に保存されています。 |  |  |
| `syncEnableBtn` | sync | (nhóm: sync) | Bật đồng bộ | Turn on sync | 同期をオンにする |  |  |
| `syncChipDisabled` | sync | (nhóm: sync) | Chưa bật đồng bộ | Sync is off | 同期オフ |  |  |
| `syncAccountTitle` | sync | (nhóm: sync) | Đồng bộ lên tài khoản | Sync to your account | アカウントに同期 |  |  |
| `syncAccountSubOn` | sync | (nhóm: sync) | Đang đồng bộ ghi chú, lịch và việc với tài khoản của bạn | Syncing notes, calendar and tasks with your account | メモ・カレンダー・タスクをアカウントと同期しています |  |  |
| `syncAccountSubOff` | sync | (nhóm: sync) | Đang tắt: dữ liệu chỉ ở trên máy này | Off: your data stays on this device only | オフ：データはこの端末のみに保存されます |  |  |
| `syncAccountNeedAccount` | sync | (nhóm: sync) | Cần đăng nhập bằng tài khoản email để dùng | Sign in with an email account to use this | メールアカウントでサインインすると使えます |  |  |
| `syncAccountNeedConsent` | sync | (nhóm: sync) | Cần đồng ý các điều khoản trước | Accept the terms first | 先に利用規約への同意が必要です |  |  |
| `syncAccountNoServer` | sync | (nhóm: sync) | Chưa kết nối được máy chủ | Can't reach the server | サーバーに接続できません |  |  |
| `syncOptInTitle` | sync | (nhóm: sync) | Đồng bộ lên tài khoản của bạn? | Sync to your account? | アカウントに同期しますか？ |  |  |
| `syncOptInText` | sync | (nhóm: sync) | Nếu bật, ghi chú, lịch và việc của bạn được lưu thêm trên máy chủ Google Cloud (Firebase, Đài Loan), gắn với tài khoản của bạn, để dùng trên nhiều máy. Ghi chú đang khóa không bao giờ rời khỏi máy này. Bạn có thể tắt bất cứ lúc nào trong Cài đặt › Đồng bộ. | If you turn this on, your notes, calendar and tasks are also stored on a Google Cloud server (Firebase, Taiwan) tied to your account, so you can use them on several devices. Locked notes never leave this device. You can turn it off any time in Settings › Sync. | オンにすると、メモ・カレンダー・タスクがアカウントに紐づけてGoogle Cloudのサーバー（Firebase、台湾）にも保存され、複数の端末で使えます。ロック中のメモはこの端末から出ることはありません。設定 › 同期でいつでもオフにできます。 |  |  |
| `syncOptInEnable` | sync | (nhóm: sync) | Bật đồng bộ | Turn on sync | 同期をオンにする |  |  |
| `syncOptInLater` | sync | (nhóm: sync) | Để sau, chỉ lưu trên máy | Not now, keep on this device | 今はしない（この端末のみ） |  |  |
| `syncLocalOnly` | sync | (nhóm: sync) | Chỉ ở máy này | This device only | この端末のみ |  |  |
| `syncLocalOnlyHint` | sync | (nhóm: sync) | Ghi chú đang khóa không được đồng bộ lên tài khoản. | Locked notes are not synced to your account. | ロック中のメモはアカウントに同期されません。 |  |  |
| `syncHeadErrorPermissionText` | sync | (nhóm: sync) | Máy chủ chưa cho phép đồng bộ (cấu hình phía máy chủ chưa sẵn sàng). Thay đổi của bạn vẫn an toàn trên máy và sẽ được gửi khi máy chủ sẵn sàng. | The server isn't allowing sync yet (server setup isn't ready). Your changes are still safe on this device and will be sent once the server is ready. | サーバー側の設定がまだ整っておらず、同期が許可されていません。変更はこの端末に安全に保存されており、準備ができ次第送信されます。 |  |  |
| `authDelConfirmPasswordHint` | auth | (nhóm: auth) | Mật khẩu | Password | パスワード |  |  |
| `authDelConfirmVerifyBtn` | auth | (nhóm: auth) | Xác minh mật khẩu | Verify password | パスワードを確認 |  |  |
| `authDelRunning` | auth | (nhóm: auth) | Đang xóa dữ liệu của tài khoản trên máy chủ… | Deleting this account’s data on the server… | サーバー上のアカウントデータを削除しています… |  |  |
| `authDelErrCloudNetwork` | auth | (nhóm: auth) | Mất kết nối giữa chừng nên mới xóa được một phần. Nối lại mạng rồi chạm Thử lại để xóa tiếp. Mở app lần sau, việc xóa cũng tự tiếp tục. | The connection dropped part-way, so only some data was deleted. Reconnect and tap Try again to continue. Next time you open the app, deletion also resumes by itself. | 途中で接続が切れたため、一部しか削除できていません。ネットワークに再接続して「再試行」をタップすると続きを削除します。次にアプリを開いたときも自動で再開します。 |  |  |
| `authDelErrCloudPermission` | auth | (nhóm: auth) | Máy chủ từ chối thao tác xóa (cấu hình phía máy chủ chưa sẵn sàng). Chưa xóa gì thêm; dữ liệu trên máy vẫn nguyên. | The server refused the delete (server-side setup is not ready). Nothing more was deleted; the data on this device is untouched. | サーバーが削除を拒否しました（サーバー側の設定が未完了です）。これ以上は削除されておらず、この端末のデータはそのままです。 |  |  |
| `authDelRetry` | auth | (nhóm: auth) | Thử lại | Try again | 再試行 |  |  |
| `authDelDoneCloud1` | auth | (nhóm: auth) | Dữ liệu của tài khoản đã được xóa khỏi máy chủ | The account’s data was deleted from the server | アカウントのデータをサーバーから削除しました |  |  |
| `authDelDoneCloud2` | auth | (nhóm: auth) | Tài khoản đăng nhập đã bị xóa; không đăng nhập lại bằng tài khoản này được | The sign-in account was deleted; you cannot sign in with it again | ログイン用アカウントを削除しました。このアカウントでは再ログインできません |  |  |
| `authDelDoneCloud3` | auth | (nhóm: auth) | Dữ liệu đang có trên máy này được giữ nguyên | The data currently on this device is kept as it is | この端末にあるデータはそのまま残ります |  |  |
| `syncErrorDetailLabel` | sync | (nhóm: sync) | Chi tiết kỹ thuật | Technical details | 技術的な詳細 |  |  |
| `syncHeadDisabledFirebaseText` | sync | (nhóm: sync) | Firebase chưa khởi tạo được nên chưa có tài khoản thật và chưa đồng bộ được. Dữ liệu vẫn an toàn trên máy. | Firebase couldn't start, so there's no real account yet and sync isn't available. Your data is still safe on this device. | Firebase を初期化できなかったため、実アカウントがなく同期できません。データはこの端末に安全に保存されています。 |  |  |
| `dailyBannerTitle` | daily | (nhóm: daily) | Một ghi chú chung cho cả không gian | One shared note for the whole workspace | ワークスペース全体で共有する1つのノート |  |  |
| `dailyBannerSub` | daily | (nhóm: daily) | Mỗi ngày chỉ có một ghi chú; ai trong không gian mở cũng vào cùng bản này. | There is one note per day; anyone in the workspace opens the same one. | 1日につきノートは1つ。ワークスペースの誰が開いても同じノートです。 |  |  |
| `dailyGhostText` | daily | (nhóm: daily) | Bắt đầu gõ hoặc chạm bên dưới để tạo. Cả team sẽ thấy cùng một ghi chú. | Tap below to create it. The whole team sees the same note. | 下をタップして作成します。チーム全員が同じノートを見ます。 |  |  |
| `dailyGhostTextSolo` | daily | (nhóm: daily) | Bắt đầu gõ hoặc chạm bên dưới để tạo. | Start typing or tap below to create it. | 下をタップして作成します。 |  |  |
| `dailyGhostViewOnly` | daily | (nhóm: daily) | Bạn chỉ có quyền xem nên không tạo được ghi chú mới. | You have view-only access, so you can't create a new note. | 閲覧のみの権限のため、新しいノートは作成できません。 |  |  |
| `dailyCreate` | daily | (nhóm: daily) | Tạo ghi chú | Create note | ノートを作成 |  |  |
| `dailyHint` | daily | (nhóm: daily) | Bắt đầu gõ… | Start typing… | 入力を始める… |  |  |
| `dailyTemplateBtn` | daily | (nhóm: daily) | Chèn mẫu theo ngày | Insert date template | 日付テンプレートを挿入 |  |  |
| `dailyTplGoals` | daily | (nhóm: daily) | Mục tiêu hôm nay | Goals for today | 今日の目標 |  |  |
| `dailyTplDone` | daily | (nhóm: daily) | Đã làm | Done | やったこと |  |  |
| `dailyTplBlockers` | daily | (nhóm: daily) | Vướng mắc | Blockers | 課題 |  |  |
| `dailyTplTomorrow` | daily | (nhóm: daily) | Việc ngày mai | For tomorrow | 明日やること |  |  |
| `dailyTasksTitle` | daily | (nhóm: daily) | Việc từ ghi chú này | Tasks from this note | このノートのタスク |  |  |
| `dailyTasksNone` | daily | (nhóm: daily) | Ngày này chưa có công việc nào gắn với ghi chú hằng ngày. | No tasks tied to this day's note yet. | この日のデイリーノートに紐づくタスクはまだありません。 |  |  |
| `dailyToCalendar` | daily | (nhóm: daily) | Xem cả ngày trên lịch | See the whole day on the calendar | カレンダーで1日を見る |  |  |
| `dailySwipeHint` | daily | (nhóm: daily) | Vuốt ngang để đổi ngày | Swipe sideways to change day | 横にスワイプで日付を変更 |  |  |
| `dailySaved` | daily | (nhóm: daily) | Đã lưu | Saved | 保存済み |  |  |
| `dailySavedOffline` | daily | (nhóm: daily) | Đã lưu trên máy · chưa đồng bộ | Saved on device · not synced | 端末に保存済み · 未同期 |  |  |
| `dailySaveFailed` | daily | (nhóm: daily) | Chưa lưu được, thử lại sau | Couldn't save, try again later | 保存できませんでした。後でもう一度お試しください |  |  |
| `dailyEditorLabel` | daily | (nhóm: daily) | Nội dung ghi chú hằng ngày | Daily note text | デイリーノートの本文 |  |  |
| `localMigTitle` | local | (nhóm: local) | Đưa dữ liệu trên máy này vào tài khoản? | Move this device's data into your account? | この端末のデータをアカウントに移しますか？ |  |  |
| `localMigText` | local | (nhóm: local) | Đây là dữ liệu bạn tạo khi chưa đăng nhập. Đưa vào tài khoản để dùng ở mọi thiết bị. | This is what you created before signing in. Move it into your account to use it on every device. | ログイン前に作成したデータです。アカウントに移すと、すべての端末で使えます。 |  |  |
| `localMigKeepNote` | local | (nhóm: local) | Dù chọn gì, dữ liệu trên máy này không bị xóa. Ghi chú đã khóa vẫn chỉ ở máy này, không đồng bộ. | Whatever you choose, nothing on this device is deleted. Locked notes stay on this device only and are never synced. | どちらを選んでも、この端末のデータは削除されません。ロックしたメモはこの端末にだけ残り、同期されません。 |  |  |
| `localMigDo` | local | (nhóm: local) | Đưa vào tài khoản | Move into account | アカウントに移す |  |  |
| `localMigLater` | local | (nhóm: local) | Để sau | Later | あとで |  |  |
| `localMigNever` | local | (nhóm: local) | Không đưa | Don't move | 移さない |  |  |
| `localMigRunning` | local | (nhóm: local) | Đang đưa dữ liệu vào… | Moving your data… | データを移しています… |  |  |
| `localMigDoneTitle` | local | (nhóm: local) | Đã đưa xong | All moved | 移行が完了しました |  |  |
| `localMigFailTitle` | local | (nhóm: local) | Chưa đưa xong | Not finished | 移行が完了していません |  |  |
| `localMigFailText` | local | (nhóm: local) | Phần đã đưa được vẫn giữ nguyên. Bạn có thể thử lại ngay, hoặc app sẽ hỏi tiếp lần mở sau. | What was already moved is kept. You can try again now, or the app will ask again next time you open it. | 移せた分はそのまま残ります。今すぐ再試行するか、次回アプリを開いたときにもう一度確認します。 |  |  |
| `localMigRetry` | local | (nhóm: local) | Thử lại | Try again | 再試行 |  |  |
| `localMigClose` | local | (nhóm: local) | Đóng | Close | 閉じる |  |  |
| `localDataTitle` | local | (nhóm: local) | Dữ liệu trên máy này | Data on this device | この端末のデータ |  |  |
| `localDataLead` | local | (nhóm: local) | Những gì bạn tạo trước khi đăng nhập vẫn nằm trên máy này. Bạn có thể đưa vào tài khoản bất cứ lúc nào; không có gì bị xóa khỏi máy. | What you created before signing in is still on this device. You can move it into your account any time; nothing is removed from the device. | ログイン前に作成した内容はこの端末に残っています。いつでもアカウントに移せます。端末からは何も削除されません。 |  |  |
| `localDataNone` | local | (nhóm: local) | Máy này không có dữ liệu chưa đăng nhập, hoặc bạn chưa đăng nhập tài khoản thật nên chưa thể đưa vào. | There is no signed-out data on this device, or you are not signed in to a real account yet, so nothing can be moved. | この端末にログイン前のデータがないか、実際のアカウントにログインしていないため移せません。 |  |  |
| `localDataStateNever` | local | (nhóm: local) | Chưa đưa vào tài khoản | Not moved into your account | アカウントに未移行 |  |  |
| `localDataStateDone` | local | (nhóm: local) | Đã đưa vào tài khoản | Moved into your account | アカウントに移行済み |  |  |
| `localDataStateInProgress` | local | (nhóm: local) | Đang đưa dở, chưa xong | Move started, not finished | 移行が途中です |  |  |
| `localDataMove` | local | (nhóm: local) | Đưa vào tài khoản | Move into account | アカウントに移す |  |  |
| `localDataResume` | local | (nhóm: local) | Tiếp tục đưa | Continue moving | 移行を続ける |  |  |
| `localDataUndo` | local | (nhóm: local) | Hoàn tác lần đưa | Undo the move | 移行を元に戻す |  |  |
| `localDataUndoAskTitle` | local | (nhóm: local) | Gỡ những gì vừa đưa khỏi tài khoản? | Remove what was just moved from your account? | 移したデータをアカウントから削除しますか？ |  |  |
| `localDataUndoAskText` | local | (nhóm: local) | Chỉ gỡ bản ghi do lần đưa tạo mà bạn chưa sửa. Bản gốc trên máy này không bị đụng tới và bạn có thể đưa lại sau. | Only records created by the move and not edited by you are removed. The originals on this device are untouched and you can move them again later. | 移行で作られ、編集していない項目だけを削除します。この端末の元データには触れず、後で再度移せます。 |  |  |
| `localDataUndoConfirm` | local | (nhóm: local) | Hoàn tác | Undo | 元に戻す |  |  |
| `localDataUndoCancel` | local | (nhóm: local) | Giữ lại | Keep | 残す |  |  |
| `localMigPausedTitle` | local | (nhóm: local) | Tạm dừng | Paused | 一時停止 |  |  |
| `localMigPausedText` | local | (nhóm: local) | Hàng đợi gửi đang đầy hoặc đã chạm hạn mức. Những gì đã đưa được giữ nguyên; bấm Tiếp tục sau ít phút hoặc ngày mai. | The send queue is full or a usage limit was reached. Everything moved so far is kept; tap Continue in a few minutes or tomorrow. | 送信キューが満杯か、利用上限に達しました。ここまでに移した分は保持されます。数分後または明日に「続ける」を押してください。 |  |  |
| `localMigResume` | local | (nhóm: local) | Tiếp tục | Continue | 続ける |  |  |
| `settingsCatItemLocalDataTitle` | settings | (nhóm: settings) | Dữ liệu trên máy này | Data on this device | この端末のデータ |  |  |
| `settingsCatItemLocalDataDesc` | settings | (nhóm: settings) | Đưa vào tài khoản, hoàn tác trong 7 ngày | Move into your account, undo within 7 days | アカウントへ移行、7日以内なら元に戻せます |  |  |
| `authLoginOr` | auth | (nhóm: auth) | hoặc | or | または |  |  |
| `authProviderUnavailableNotBuilt` | auth | (nhóm: auth) | Chưa khả dụng trong bản này | Not available in this version | このバージョンでは利用できません |  |  |
| `authProviderUnavailableNotConfigured` | auth | (nhóm: auth) | Chưa cấu hình cho bản này | Not set up for this version | このバージョンでは未設定です |  |  |
| `authProviderUnavailablePlatform` | auth | (nhóm: auth) | Chưa hỗ trợ trên thiết bị này | Not supported on this device | この端末では対応していません |  |  |
| `authLoginErrNotConfigured` | auth | (nhóm: auth) | Cách đăng nhập này chưa được cấu hình. Hãy dùng email hoặc thử lại sau. | This sign-in method isn’t set up yet. Use email or try again later. | このログイン方法はまだ設定されていません。メールを使うか、後でもう一度お試しください。 |  |  |
| `authLoginErrAccountExists` | auth | (nhóm: auth) | Email này đã có tài khoản đăng ký bằng cách khác. Hãy đăng nhập bằng cách đó trước, tài khoản sẽ được liên kết tự động. | This email already has an account created another way. Sign in that way first and we’ll link the accounts automatically. | このメールアドレスは別の方法で登録済みです。先にその方法でログインすると、アカウントが自動的に連携されます。 |  |  |
| `wsLostNoticeUnknown` | ws | (nhóm: ws) | Bạn không còn ở không gian vừa mở nên đã chuyển về không gian cá nhân | You are no longer in the workspace you had open, so we switched you to your personal space | 開いていたスペースから外れたため、個人用スペースに切り替えました |  |  |
| `reminderWorkspaceGone` | reminder | (nhóm: reminder) | Lời nhắc này thuộc một không gian bạn không còn ở nên không mở được | This reminder belongs to a workspace you are no longer in, so it can’t be opened | このリマインダーは参加していないスペースのため開けません |  |  |
| `reminderWorkspaceUnreachable` | reminder | (nhóm: reminder) | Chưa mở được không gian của lời nhắc này. Kiểm tra mạng rồi thử lại. | Couldn’t open this reminder’s workspace. Check your connection and try again. | このリマインダーのスペースを開けませんでした。接続を確認して、もう一度お試しください。 |  |  |
| `authLoginErrRevoke` | auth | (nhóm: auth) | Không thu hồi được quyền đăng nhập Apple nên chưa xóa gì. Hãy thử lại. | Couldn’t revoke the Apple sign-in access, so nothing was deleted. Please try again. | Appleのログイン権限を取り消せなかったため、何も削除していません。もう一度お試しください。 |  |  |
| `authDelConfirmVerifyGoogle` | auth | (nhóm: auth) | Xác minh bằng Google | Verify with Google | Googleで確認 |  |  |
| `authDelConfirmVerifyApple` | auth | (nhóm: auth) | Xác minh bằng Apple | Verify with Apple | Appleで確認 |  |  |
| `authDelAppleByHand` | auth | (nhóm: auth) | Bạn cũng đăng nhập bằng Apple. Máy này không gỡ được quyền đó: sau khi xóa, hãy vào Cài đặt trên thiết bị Apple, mở tên bạn, chọn Đăng nhập bằng Apple rồi gỡ ứng dụng này. | You also sign in with Apple. This device can’t remove that access: after deleting, open Settings on an Apple device, tap your name, choose Sign in with Apple and remove this app. | Appleでのログインも設定されています。この端末ではその権限を取り消せません。削除後、Appleデバイスの「設定」で自分の名前を開き、「Appleでサインイン」からこのアプリを削除してください。 |  |  |
| `authDelAppleOtherDevice` | auth | (nhóm: auth) | Tài khoản này chỉ đăng nhập bằng Apple nên cần xác minh trên iPhone hoặc iPad. Hãy mở ứng dụng ở đó để xóa tài khoản. | This account only signs in with Apple, so it has to be verified on an iPhone or iPad. Open the app there to delete your account. | このアカウントはAppleでのみログインしているため、iPhoneまたはiPadでの確認が必要です。そちらでアプリを開いて削除してください。 |  |  |
| `authErrWrongAccount` | auth | (nhóm: auth) | Đây không phải tài khoản đang đăng nhập. Hãy chọn đúng tài khoản. | That isn’t the account you’re signed in with. Please choose the right one. | ログイン中のアカウントと異なります。正しいアカウントを選んでください。 |  |  |
| `inviteLinkHint` | invite | (nhóm: invite) | Hoặc gửi liên kết: bấm vào là mở thẳng lời mời trong app (chỉ xem trước, chưa tham gia) | Or send the link: tapping it opens the invitation in the app (preview only, nothing is joined yet) | またはリンクを送る：開くとアプリで招待が表示されます（プレビューのみ、まだ参加しません） |  |  |
| `inviteLinkCopy` | invite | (nhóm: invite) | Sao chép liên kết | Copy link | リンクをコピー |  |  |
| `inviteLinkCopied` | invite | (nhóm: invite) | Đã sao chép liên kết | Link copied | リンクをコピーしました |  |  |
| `inviteLinkSend` | invite | (nhóm: invite) | Gửi liên kết | Send link | リンクを送る |  |  |
| `reauthTitle` | reauth | (nhóm: reauth) | Xác minh lại để tiếp tục | Verify it’s you to continue | 続けるには本人確認が必要です |  |  |
| `reauthText` | reauth | (nhóm: reauth) | Thao tác này cần bạn vừa đăng nhập. Xác minh xong, app làm tiếp ngay; bạn không bị đăng xuất. | This action needs a recent sign-in. Once verified, the app carries on; you stay signed in. | この操作には直近のログインが必要です。確認後すぐに操作を続けます。ログアウトはされません。 |  |  |
| `reauthAppleOtherDevice` | reauth | (nhóm: reauth) | Tài khoản này chỉ đăng nhập bằng Apple nên cần xác minh trên iPhone hoặc iPad. Hãy làm thao tác này trên thiết bị đó. | This account signs in with Apple only, so it has to be verified on an iPhone or iPad. Do this on that device. | このアカウントは Apple のみでログインするため、iPhone か iPad での本人確認が必要です。その端末で操作してください。 |  |  |
| `authProfileEmailApple` | auth | (nhóm: auth) | Lấy từ tài khoản Apple (có thể là email ẩn do Apple tạo), không sửa ở đây. | Taken from your Apple account (may be a private relay address); not editable here. | Apple アカウントから取得（Apple の非公開リレーアドレスの場合があります）。ここでは編集できません。 |  |  |
| `authProfileEmailPassword` | auth | (nhóm: auth) | Email bạn dùng để đăng nhập, không sửa ở đây. | The email you sign in with; not editable here. | ログインに使うメールアドレスです。ここでは編集できません。 |  |  |
| `memberUnnamed` | member | (nhóm: member) | thành viên này | this member | このメンバー |  |  |
| `wsTransferTargetHead` | ws | (nhóm: ws) | Người nhận quyền chủ | New owner | 新しいオーナー |  |  |
| `wsTransferAmbiguous` | ws | (nhóm: ws) | Có nhiều thành viên chưa đặt tên nên không phân biệt được. Hãy nhờ người này đặt tên trong Hồ sơ trước. | Several members have no name, so they can’t be told apart. Ask this person to set a name in Profile first. | 名前未設定のメンバーが複数いて区別できません。先にプロフィールで名前を設定してもらってください。 |  |  |
| `authDelOwnerLoadFail` | auth | (nhóm: auth) | Chưa kiểm tra được không gian bạn đang làm chủ. Cần có mạng để tiếp tục. | Couldn’t check which workspaces you own. You need a connection to continue. | オーナーになっているワークスペースを確認できませんでした。続けるには接続が必要です。 |  |  |
| `offlineLocalOnly` | offline | (nhóm: offline) | Ngoại tuyến — thay đổi lưu trên máy này | Offline — changes are saved on this device | オフライン — 変更はこの端末に保存されます |  |  |
| `savedLocalOnly` | saved | (nhóm: saved) | Đã lưu trên máy này. | Saved on this device. | この端末に保存しました。 |  |  |
| `settingsMoreOfflineLeadLocal` | settings | (nhóm: settings) | Ghi chú, sự kiện và việc của bạn nằm trên máy này nên đọc và sửa được khi không có mạng. | Your notes, events and tasks are stored on this device, so you can read and edit them offline. | ノート、予定、タスクはこの端末に保存されているため、オフラインでも閲覧・編集できます。 |  |  |
| `connectivityResultNowLocal` | connectivity | (nhóm: connectivity) | Làm được ngay. Thay đổi lưu trên máy này. | Works right away. The change is saved on this device. | すぐにできます。変更はこの端末に保存されます。 |  |  |
| `settingsSyncRuleNoneLocal` | settings | (nhóm: settings) | Giữ lại trên máy này. | Keep on this device. | この端末に保持します。 |  |  |
| `shareSendFailed` | share | (nhóm: share) | Chưa gửi được. Bạn vẫn sao chép được. | Couldn't send. You can still copy it. | 送信できませんでした。コピーは引き続き使えます。 |  |  |
| `findReplaceToggle` | find | (nhóm: find) | Thay thế | Replace | 置換 |  |  |
| `findReplaceHint` | find | (nhóm: find) | Thay bằng… | Replace with… | 置換後の文字… |  |  |
| `findReplaceOne` | find | (nhóm: find) | Thay | Replace | 置換 |  |  |
| `findReplaceAll` | find | (nhóm: find) | Thay tất cả | Replace all | すべて置換 |  |  |
| `findReplaceMarksHint` | find | (nhóm: find) | Khi thay thế, chữ phải khớp đúng dấu. | Replace matches accents exactly. | 置換では、アクセント記号まで一致した箇所だけが対象です。 |  |  |
| `findReplaceFailed` | find | (nhóm: find) | Chưa thay được. Mở lại ghi chú rồi thử lại. | Couldn't replace. Reopen the note and try again. | 置換できませんでした。ノートを開き直してもう一度お試しください。 |  |  |
| `tplSaveTitle` | tpl | (nhóm: tpl) | Lưu thành mẫu | Save as template | テンプレートとして保存 |  |  |
| `tplSaveName` | tpl | (nhóm: tpl) | Tên mẫu | Template name | テンプレート名 |  |  |
| `tplSaveDropped` | tpl | (nhóm: tpl) | Không kèm tệp đính kèm, bình luận và người được giao. | Attachments, comments and assignees are not included. | 添付ファイル、コメント、担当者は含まれません。 |  |  |
| `tplSaveAction` | tpl | (nhóm: tpl) | Lưu mẫu | Save template | テンプレートを保存 |  |  |
| `tplSavedFromNote` | tpl | (nhóm: tpl) | Đã lưu thành mẫu | Saved as template | テンプレートとして保存しました |  |  |
| `tplSavedView` | tpl | (nhóm: tpl) | Xem mẫu | View templates | テンプレートを表示 |  |  |
| `settingsCalReminder` | settings | (nhóm: settings) | Lời nhắc mặc định | Default reminder | 既定のリマインダー |  |  |
| `settingsCalReminderHint` | settings | (nhóm: settings) | Chỉ áp cho sự kiện tạo mới. Vẫn sửa riêng từng sự kiện được. | Only for new events. You can still change each event. | 新しい予定にのみ適用されます。予定ごとに変更できます。 |  |  |
| `settingsCalReminderTimed` | settings | (nhóm: settings) | Sự kiện có giờ | Timed events | 時刻のある予定 |  |  |
| `settingsCalReminderAllDay` | settings | (nhóm: settings) | Sự kiện cả ngày (nhắc theo mốc 9:00) | All-day events (counted from 9:00) | 終日の予定（9:00を基準） |  |  |
| `settingsCalReminderSameDay` | settings | (nhóm: settings) | 9:00 cùng ngày | 9:00 same day | 当日9:00 |  |  |
| `wsfAskNewLinkPlain` | wsf | (nhóm: wsf) | Nhắn người mời xin liên kết mới | Ask the person who invited you for a new link | 招待した人に新しいリンクを依頼する |  |  |
| `wsfAskNewInvitePlain` | wsf | (nhóm: wsf) | Nhắn người mời xin lời mời mới | Ask the person who invited you for a new invitation | 招待した人に新しい招待を依頼する |  |  |
| `wsfInviteExpiredTextPlain` | wsf | (nhóm: wsf) | Liên kết mời này đã hết hạn. Hãy xin người mời một liên kết mới. | This invite link has expired. Ask the person who invited you for a new one. | この招待リンクは期限切れです。招待した人に新しいリンクを依頼してください。 |  |  |
| `wsfWrongAccountPlain` | wsf | (nhóm: wsf) | Lời mời này gửi tới một tài khoản khác. Hãy đăng nhập đúng tài khoản. | This invitation was sent to a different account. Sign in with the right one. | この招待は別のアカウント宛てです。正しいアカウントでログインしてください。 |  |  |
| `wsfAskShared` | wsf | (nhóm: wsf) | Đã chia sẻ lời nhắn | Message shared | メッセージを共有しました |  |  |
| `wsfAskShareText` | wsf | (nhóm: wsf) | Lời mời bạn gửi mình không còn dùng được. Bạn gửi giúp mình một lời mời mới nhé. | The invitation you sent me no longer works. Could you send me a new one? | いただいた招待が使えなくなりました。新しい招待を送っていただけますか。 |  |  |
| `edGoneTrashed` | ed | (nhóm: ed) | Ghi chú này đang ở thùng rác. Chữ bạn vừa gõ chưa được lưu. Khôi phục để soạn tiếp. | This note is in the trash. What you just typed hasn’t been saved. Restore it to keep editing. | このノートはゴミ箱にあります。入力した内容はまだ保存されていません。復元すると編集を続けられます。 |  |  |
| `edGoneTrashedClean` | ed | (nhóm: ed) | Ghi chú này đang ở thùng rác. Khôi phục để soạn tiếp. | This note is in the trash. Restore it to keep editing. | このノートはゴミ箱にあります。復元すると編集を続けられます。 |  |  |
| `edGoneTrashedView` | ed | (nhóm: ed) | Ghi chú này đang ở thùng rác. | This note is in the trash. | このノートはゴミ箱にあります。 |  |  |
| `edGonePurged` | ed | (nhóm: ed) | Ghi chú này đã bị xóa hẳn ở nơi khác. Giữ nội dung thành ghi chú mới để không mất. | This note was permanently deleted elsewhere. Keep the content as a new note so you don’t lose it. | このノートは別の端末で完全に削除されました。内容を失わないように新しいノートとして保存してください。 |  |  |
| `edGonePurgedView` | ed | (nhóm: ed) | Ghi chú này đã bị xóa hẳn. | This note was permanently deleted. | このノートは完全に削除されました。 |  |  |
| `edGoneRestore` | ed | (nhóm: ed) | Khôi phục | Restore | 復元 |  |  |
| `edGoneKeep` | ed | (nhóm: ed) | Giữ thành ghi chú mới | Keep as a new note | 新しいノートとして保存 |  |  |
| `edGoneClose` | ed | (nhóm: ed) | Đóng | Close | 閉じる |  |  |
| `edGoneFailed` | ed | (nhóm: ed) | Chưa làm được. Chữ vẫn còn trên màn hình, hãy thử lại. | That didn’t work. Your text is still on screen; please try again. | 実行できませんでした。入力内容は画面に残っています。もう一度お試しください。 |  |  |
| `syncHeadFirstDownload` | sync | (nhóm: sync) | Đang tải dữ liệu lần đầu | Downloading your data | 初回のダウンロード中 |  |  |
| `syncHeadFirstDownloadText` | sync | (nhóm: sync) | Ghi chú, lịch và việc đang được tải về máy này. Bạn cứ dùng app bình thường. | Your notes, calendar and tasks are being downloaded to this device. You can keep using the app. | ノート、カレンダー、タスクをこの端末に取り込んでいます。そのままアプリを使えます。 |  |  |
| `notifMarkRead` | notif | (nhóm: notif) | Đánh dấu đã đọc | Mark as read | 既読にする |  |  |
| `prefsSaveFailed` | prefs | (nhóm: prefs) | Chưa lưu được cài đặt trên máy này. Lần mở ứng dụng sau có thể trở lại như cũ. | Couldn't save this setting on the device. It may revert the next time you open the app. | この端末に設定を保存できませんでした。次にアプリを開くと元に戻る可能性があります。 |  |  |
| `reminderScheduleFailed` | reminder | (nhóm: reminder) | Một số lời nhắc chưa đặt được trên máy này. | Some reminders couldn't be set on this device. | この端末で一部のリマインダーを設定できませんでした。 |  |  |
| `imagePanLeft` | image | (nhóm: image) | Xem phần bên trái | Move view left | 左側を表示 |  |  |
| `imagePanRight` | image | (nhóm: image) | Xem phần bên phải | Move view right | 右側を表示 |  |  |
| `imagePanUp` | image | (nhóm: image) | Xem phần phía trên | Move view up | 上側を表示 |  |  |
| `imagePanDown` | image | (nhóm: image) | Xem phần phía dưới | Move view down | 下側を表示 |  |  |
| `edSizeNear` | ed | (nhóm: ed) | Ghi chú sắp quá mức đồng bộ được (khoảng 900 KB). Hãy tách bớt sang ghi chú khác. | This note is close to the sync limit (about 900 KB). Move some of it to another note. | このノートは同期できる上限（約900KB）に近づいています。一部を別のノートに移してください。 |  |  |
| `edSizeOver` | ed | (nhóm: ed) | Ghi chú quá lớn nên chưa đồng bộ được. Chữ vẫn còn đủ trên máy này; cắt bớt hoặc tách ghi chú để đồng bộ lại. | This note is too large to sync. All the text is still on this device; shorten or split the note to sync it again. | このノートは大きすぎて同期できません。文章はこの端末にすべて残っています。短くするか分割すると再び同期できます。 |  |  |
| `dbFailTitle` | db | (nhóm: db) | Chưa mở được dữ liệu trên máy | Your data on this device could not be opened | この端末のデータを開けませんでした |  |  |
| `dbFailNewer` | db | (nhóm: db) | Dữ liệu này do bản app mới hơn tạo ra. Hãy cập nhật app. Dữ liệu vẫn còn nguyên. | This data was created by a newer version of the app. Please update the app. Your data is untouched. | このデータは新しいバージョンのアプリで作成されています。アプリを更新してください。データはそのまま残っています。 |  |  |
| `dbFailCorrupt` | db | (nhóm: db) | Tệp dữ liệu bị hỏng nên chưa đọc được. App giữ nguyên tệp, không xóa. Đừng gỡ app vì gỡ là mất tệp này. | The data file is damaged and cannot be read. The app keeps the file and does not delete it. Do not uninstall the app, or the file will be lost. | データファイルが壊れているため読み込めません。ファイルは削除せずに保持しています。アプリを削除するとファイルも失われるので、削除しないでください。 |  |  |
| `dbFailFull` | db | (nhóm: db) | Máy không còn đủ chỗ trống. Hãy giải phóng dung lượng rồi thử lại. Dữ liệu vẫn còn nguyên. | This device is out of storage. Free up some space, then try again. Your data is untouched. | 端末の空き容量が足りません。空き容量を確保してから、もう一度お試しください。データはそのまま残っています。 |  |  |
| `dbFailOther` | db | (nhóm: db) | Có lỗi khi mở dữ liệu. App giữ nguyên tệp, không xóa. Hãy thử lại. | Something went wrong while opening your data. The app keeps the file and does not delete it. Please try again. | データを開くときにエラーが発生しました。ファイルは削除せずに保持しています。もう一度お試しください。 |  |  |
| `dbFailRetry` | db | (nhóm: db) | Thử lại | Try again | 再試行 |  |  |
| `edBlockNewer` | ed | (nhóm: ed) | Khối từ phiên bản app mới hơn, chỉ đọc. Cập nhật app để sửa. | Block from a newer app version, read-only. Update the app to edit it. | 新しいバージョンのアプリで作成されたブロックです（読み取り専用）。編集するにはアプリを更新してください。 |  |  |
| `importStop` | import | (nhóm: import) | Dừng nhập | Stop import | 読み込みを中止 |  |  |
| `importStopped` | import | (nhóm: import) | Đã dừng. Chưa có gì được nhập. | Stopped. Nothing was imported. | 中止しました。何も読み込まれていません。 |  |  |
| `settingsPrefsExportReimport` | settings | (nhóm: settings) | Muốn nhập lại vào app, chọn định dạng có dữ liệu JSON. Bản nhập lại không gồm bình luận, tệp đính kèm, lịch sử phiên bản, ghi chú trong thùng rác và ghi chú lớn hơn 900 KB. Khi đồng bộ, máy khác không nhận ghim và thấy ngày nhập. | To import it back into the app, choose a format with JSON data. Comments, attachments, version history, notes in the trash and notes over 900 KB are not imported back. With sync on, other devices don’t get pins and show the import date. | アプリに再び読み込むには、JSONデータを含む形式を選んでください。コメント、添付ファイル、バージョン履歴、ゴミ箱のノート、900KBを超えるノートは読み込まれません。同期した別の端末には、ピン留めは反映されず、日付は読み込んだ日時になります。 |  |  |
| `dbRescue` | db | (nhóm: db) | Lưu phần còn đọc được | Save what can still be read | 読み取れるデータを保存 |  |  |
| `dbRescueBusy` | db | (nhóm: db) | Đang đọc dữ liệu… | Reading your data… | データを読み取っています… |  |  |
| `dbRescueLostUnknown` | db | (nhóm: db) | Có phần không đọc được, không rõ bao nhiêu. | Some data could not be read, and it is not known how much. | 読み取れない部分があります。件数は分かりません。 |  |  |
| `dbRescueNothing` | db | (nhóm: db) | Không đọc được mục nào từ tệp này. | Nothing in this file could be read. | このファイルからは何も読み取れませんでした。 |  |  |
| `dbRescueCancelled` | db | (nhóm: db) | Chưa lưu. Bấm lại để chọn nơi lưu. | Not saved yet. Tap again to choose where to save it. | まだ保存されていません。もう一度タップして保存先を選んでください。 |  |  |
| `dbRescueFail` | db | (nhóm: db) | Không tạo được tệp. Có thể máy không còn đủ chỗ trống. | Could not create the file. The device may be out of storage. | ファイルを作成できませんでした。空き容量が不足している可能性があります。 |  |  |
| `dbFresh` | db | (nhóm: db) | Bắt đầu với dữ liệu trống | Start with empty data | 空のデータで始める |  |  |
| `dbFreshConfirm` | db | (nhóm: db) | Tệp hỏng được đổi tên và giữ lại trên máy, app không xóa. App sẽ tạo tệp dữ liệu mới, trống. | The damaged file is renamed and kept on this device; the app does not delete it. A new, empty data file will be created. | 破損したファイルは名前を変えて端末に残します。アプリは削除しません。新しい空のデータファイルを作成します。 |  |  |
| `dbFreshUnsentUnknown` | db | (nhóm: db) | Không rõ còn bao nhiêu thay đổi chưa gửi. Chúng sẽ không lên máy chủ. | It is not known how many changes are not yet sent. They will not reach the server. | 未送信の変更が何件あるか分かりません。それらはサーバーに送られません。 |  |  |
| `dbFreshThenSync` | db | (nhóm: db) | Sau đó dữ liệu được tải lại từ máy chủ. | Your data will then be downloaded from the server again. | その後、データはサーバーから再びダウンロードされます。 |  |  |
| `dbFreshThenImport` | db | (nhóm: db) | Sau đó app mở màn Nhập để bạn nhập lại tệp vừa lưu. | The app will then open Import so you can bring back the file you saved. | その後、保存したファイルを取り込めるようにインポート画面を開きます。 |  |  |
| `dbFreshYes` | db | (nhóm: db) | Tạo dữ liệu trống | Create empty data | 空のデータを作成 |  |  |
| `dbFreshNo` | db | (nhóm: db) | Hủy | Cancel | キャンセル |  |  |
| `dbFreshFail` | db | (nhóm: db) | Chưa tạo được dữ liệu mới. Tệp cũ còn nguyên, hãy thử lại. | Could not create new data. The old file is untouched; please try again. | 新しいデータを作成できませんでした。古いファイルはそのままです。もう一度お試しください。 |  |  |
| `keptHead` | kept | (nhóm: kept) | Bản dữ liệu hỏng đang giữ lại | Damaged copies kept on this device | 保管している破損データ |  |  |
| `keptInfo` | kept | (nhóm: kept) | Những bản này còn nằm trên máy cho tới khi bạn xóa. App không tự xóa. | They stay on this device until you delete them. The app never deletes them on its own. | 削除するまでこの端末に残ります。アプリが自動で削除することはありません。 |  |  |
| `keptDelete` | kept | (nhóm: kept) | Xóa bản này | Delete this copy | この控えを削除 |  |  |
| `keptDeleteTitle` | kept | (nhóm: kept) | Xóa hẳn bản này? | Delete this copy for good? | この控えを完全に削除しますか？ |  |  |
| `keptDeleteText` | kept | (nhóm: kept) | Không lấy lại được. Nếu còn cần, hãy lưu phần còn đọc được trước. | This cannot be undone. If you still need it, save the readable part first. | 元に戻せません。必要な場合は、先に読み取れる部分を保存してください。 |  |  |
| `keptDeleteYes` | kept | (nhóm: kept) | Xóa hẳn | Delete for good | 完全に削除 |  |  |
| `keptDeleteNo` | kept | (nhóm: kept) | Giữ lại | Keep | 残す |  |  |
| `keptDeleteFail` | kept | (nhóm: kept) | Chưa xóa được. Bản này còn trên máy, hãy thử lại. | Could not delete it. The copy is still on this device, so try again. | 削除できませんでした。控えは端末に残っています。もう一度お試しください。 |  |  |
| `keptMoving` | kept | (nhóm: kept) | Bản này đang chuyển dở. Mở lại app để làm nốt rồi mới xóa được. | This copy is only partly moved. Reopen the app to finish, then you can delete it. | この控えは移動の途中です。アプリを開き直して完了させると削除できます。 |  |  |
| `exportLimitKeep` | export | (nhóm: export) | Bạn vẫn tạo được tệp để lưu giữ. | You can still create the file to keep. | 保管用のファイルは作成できます。 |  |  |
| `dbWriteFailed` | db | (nhóm: db) | Chưa lưu được thay đổi vào máy. Hãy thử lại. | Couldn't save the change on this device. Please try again. | この端末に変更を保存できませんでした。もう一度お試しください。 |  |  |
| `errDiskFull` | err | (nhóm: err) | Máy không còn đủ chỗ trống. Hãy giải phóng dung lượng rồi thử lại. Dữ liệu vẫn còn nguyên. | This device is out of storage. Free up some space, then try again. Your data is untouched. | 端末の空き容量が足りません。空き容量を確保してから、もう一度お試しください。データはそのまま残っています。 |  |  |
