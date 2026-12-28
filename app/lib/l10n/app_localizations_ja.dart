// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get settingsTitle => '設定';

  @override
  String get commonBack => '戻る';

  @override
  String get settingsSearchHint => '設定を検索';

  @override
  String get aboutTitle => 'ヘルプとバージョン';

  @override
  String get aboutVersion => 'バージョン';

  @override
  String aboutVersionLine(String version) {
    return 'バージョン $version';
  }

  @override
  String get aboutBuild => 'ビルド';

  @override
  String get aboutPlatform => 'プラットフォーム';

  @override
  String get aboutOffline => 'オフライン — Webリンク（サポートページ、ポリシー）はまだ開けません';

  @override
  String get aboutSupport => 'サポート';

  @override
  String get aboutMail => 'サポートにメールする';

  @override
  String get aboutCopiedMail => 'サポートのメールアドレスをコピーしました';

  @override
  String get aboutLangs => '対応言語';

  @override
  String get aboutLangsSub => 'Tiếng Việt · 日本語 · English';

  @override
  String get aboutInfoTitle => '不具合を報告するときに添える情報';

  @override
  String get aboutCopyInfo => '情報をコピー';

  @override
  String get aboutCopiedInfo => 'バージョン情報をコピーしました';

  @override
  String get aboutLegal => '法的情報';

  @override
  String get aboutPrivacy => 'プライバシーポリシー';

  @override
  String get aboutTerms => '利用規約';

  @override
  String aboutCopyright(String app) {
    return '© 2026 $app';
  }

  @override
  String get helpTitle => 'ヘルプ';

  @override
  String get helpFaq => 'よくある質問';

  @override
  String get faq1Q => 'ネットに接続していなくても使えますか？';

  @override
  String get faq1A => 'はい。ノートとカレンダーは端末に保存されるため、接続なしで閲覧・編集できます。';

  @override
  String get faq2Q => '削除したノートは元に戻せますか？';

  @override
  String get faq2A => 'はい。削除したノートはしばらくゴミ箱に残ってから完全に削除されます。ゴミ箱から復元できます。';

  @override
  String get faq3Q => '週の開始日を日曜日に変えるには？';

  @override
  String get faq3A => '設定 › 言語と地域 › 週の開始日 を開き、希望の曜日を選びます。';

  @override
  String get faq4Q => '文字が小さすぎます。大きくするには？';

  @override
  String get faq4A => '設定 › 文字サイズとアクセシビリティ を開き、サイズを選ぶか端末の設定に合わせます。';

  @override
  String get faq5Q => 'ライトとダークを切り替えるには？';

  @override
  String get faq5A => '設定 › 外観 を開き、ライト・ダーク・システムに合わせる から選びます。';

  @override
  String get languageTitle => '言語';

  @override
  String get languageLead => '優先する言語を選びます。すぐに切り替わり、再インストールや再ログインは不要です。';

  @override
  String get languageOffline => 'オフライン — 言語はすぐに切り替わります（文言はアプリ内に入っています）';

  @override
  String get languageSystem => '端末の言語に合わせる';

  @override
  String get languageNameVi => 'ベトナム語';

  @override
  String get languageNameEn => '英語';

  @override
  String get languageNameJa => '日本語';

  @override
  String get languagePreview => 'プレビュー';

  @override
  String get languagePreviewKept => 'あなたが書いた内容はそのままで、翻訳されません';

  @override
  String languageFormatLine(String date, String number) {
    return '日付：$date · 数値：$number';
  }

  @override
  String get noteActPin => 'ピン留め';

  @override
  String get noteActUnpin => 'ピン留めを外す';

  @override
  String get noteActPinSub => 'このピン留めは自分だけに表示されます';

  @override
  String get noteActMoveFolder => 'フォルダーに移動';

  @override
  String get noteActNoFolder => 'フォルダーなし';

  @override
  String get noteActAddTags => 'タグを付ける';

  @override
  String get noteActNoTags => 'タグはまだありません';

  @override
  String get noteActLockedPreview => 'ロックされたノート';

  @override
  String get noteActStyle => '色とアイコン';

  @override
  String get noteActStyleSub => 'リストとノートカードに表示されます';

  @override
  String get noteActDuplicate => '複製';

  @override
  String get noteActDuplicateSub => 'コピーを作って別に編集します';

  @override
  String get noteActDelete => '削除';

  @override
  String get noteActDeleteSub => 'ゴミ箱に移動し、元に戻せます';

  @override
  String get noteActViewOnlyHint =>
      '閲覧のみの権限のため、使えるのはピン留めだけです。移動・タグ付け・複製・削除は編集者以上の権限が必要です。';

  @override
  String get noteActTagsTitle => 'タグを付ける';

  @override
  String get noteActFolderTitle => 'フォルダーに移動';

  @override
  String get noteActDone => '完了';

  @override
  String get noteActUndo => '元に戻す';

  @override
  String get noteActToastPinned => 'ピン留めしました（自分だけに表示）';

  @override
  String get noteActToastUnpinned => 'ピン留めを外しました';

  @override
  String get noteActToastPinLimit => 'ピン留めは5件までです。追加するには1件外してください。';

  @override
  String get noteActToastOutOfFolder => 'フォルダーから出しました';

  @override
  String get noteActToastTags => 'タグを更新しました';

  @override
  String get noteActToastDuplicated => 'ノートを複製しました';

  @override
  String get noteActToastTrashed => 'ゴミ箱に移動しました';

  @override
  String get noteActToastFailed => '実行できませんでした。後でもう一度お試しください。';

  @override
  String noteActLockedLabel(String title) {
    return '$title、ロック中';
  }

  @override
  String noteActToastMoved(String folder) {
    return '「$folder」に移動しました';
  }

  @override
  String noteActSemanticsMore(String title) {
    return 'ノートの操作：$title';
  }

  @override
  String get pinnedTitle => 'ピン留めと最近';

  @override
  String get pinnedBack => '戻る';

  @override
  String get pinnedPinned => 'ピン留め済み';

  @override
  String get pinnedRecent => '最近開いた';

  @override
  String get pinnedAll => 'すべてのノート';

  @override
  String get pinnedNonePinned => 'ピン留めしたノートはまだありません。';

  @override
  String get pinnedHint => 'カードのピンアイコンをタップしてピン留め／解除します。最大5件まで。';

  @override
  String get pinnedEmptyTitle => '最近のノートはありません';

  @override
  String get pinnedEmptyText => '開いたノートがここに表示され、すぐ戻れます。';

  @override
  String get pinnedEmptyAction => 'リストに戻る';

  @override
  String get pinnedToastPinned => 'ピン留めしました';

  @override
  String get pinnedErrorTitle => 'ノートを読み込めませんでした';

  @override
  String get pinnedRetry => '再試行';

  @override
  String pinnedOpenLabel(String title) {
    return 'ノート「$title」を開く';
  }

  @override
  String get quickTitle => 'クイックノート';

  @override
  String get quickClose => '閉じる';

  @override
  String get quickCloseKept => '入力内容は次回のために保存されました';

  @override
  String get quickExpand => '拡大';

  @override
  String get quickOffline => 'オフライン — 端末に保存され、接続後に同期します';

  @override
  String get quickHint => 'アイデア、住所、リマインダーなどを入力…';

  @override
  String get quickField => 'クイックノートの内容';

  @override
  String get quickFolderChip => 'クイックノート';

  @override
  String get quickSaving => '保存中…';

  @override
  String get quickSaved => '自動保存しました';

  @override
  String get quickTask => '☐ タスク';

  @override
  String get quickTime => '時刻';

  @override
  String get quickDate => '日付';

  @override
  String get quickBullet => '• 箇条書き';

  @override
  String get quickClear => '内容を消去';

  @override
  String get quickCleared => '内容を消去しました';

  @override
  String get quickSave => '保存';

  @override
  String get quickSaveFailed => '保存できませんでした。入力内容は保持されます。';

  @override
  String get quickDoneTitle => '保存しました';

  @override
  String get quickDoneToast => 'クイックノートを保存しました';

  @override
  String get quickSyncLater => '接続後に同期します。';

  @override
  String get quickAgain => '続けて書く';

  @override
  String get quickOpenNote => 'ノートを開いて編集を続ける';

  @override
  String get quickFinish => '完了';

  @override
  String get quickBlockedTitle => 'このスペースは閲覧専用です';

  @override
  String get quickBlockedText => '閲覧のみの権限のためクイックノートは使えません。管理者に編集権限を依頼してください。';

  @override
  String get quickBackToList => 'リストに戻る';

  @override
  String quickStats(int chars, int words) {
    return '$chars文字 · $words語';
  }

  @override
  String quickSavedIn(String first) {
    return '「$first」';
  }

  @override
  String get noteStyleTitle => '色とアイコン';

  @override
  String get noteStyleBack => '戻る';

  @override
  String get noteStyleColorSection => '色';

  @override
  String get noteStyleIconSection => 'アイコン';

  @override
  String get noteStyleReset => 'リセット';

  @override
  String get noteStyleApply => '適用';

  @override
  String get noteStyleHint =>
      '色とアイコンはリストとノートカードに表示されます。色はライト・ダークの両方で見やすく表示されます。';

  @override
  String get noteStyleApplied => '色とアイコンを更新しました';

  @override
  String get noteStyleFailed => '保存できませんでした。後でもう一度お試しください。';

  @override
  String get noteStyleNotFoundTitle => 'ノートが見つかりません';

  @override
  String get noteStyleNotFoundText => 'ノートは削除されたかゴミ箱に移動された可能性があります。';

  @override
  String get noteStyleLoadError => 'ノートを開けませんでした';

  @override
  String get noteStyleRetry => '再試行';

  @override
  String get noteStyleNoPermission => '色とアイコンを変更できるのは編集者以上です。';

  @override
  String get noteViewsBack => '戻る';

  @override
  String get noteViewsRetry => '再試行';

  @override
  String get noteViewsErrorTitle => 'ノートを読み込めませんでした';

  @override
  String get noteViewsLocked => 'ロックされたノート';

  @override
  String get noteViewsGalleryTitle => 'ギャラリー表示';

  @override
  String get noteViewsListView => 'リスト表示';

  @override
  String get noteViewsGalleryView => 'ギャラリー表示';

  @override
  String get noteViewsSortLabel => '並べ替え';

  @override
  String get noteViewsEmptyTitle => 'ノートはまだありません';

  @override
  String get noteViewsEmptyText => '作成したノートがカードとしてここに表示されます。';

  @override
  String get noteViewsSmartTitle => 'スマートフォルダー';

  @override
  String get noteViewsSmartLead =>
      'スマートフォルダーは条件に応じて自動更新されます。ノートは移動されず、表示用にまとめられます。';

  @override
  String get noteViewsSmartNew => 'スマートフォルダーを作成';

  @override
  String get noteViewsSmartEmptyTitle => 'スマートフォルダーはまだありません';

  @override
  String get noteViewsSmartEmptyText => 'タグ、タスク、編集日などでノートをまとめるフォルダーを作成します…';

  @override
  String get noteViewsSheetTitle => '新しいスマートフォルダー';

  @override
  String get noteViewsNameLabel => '名前';

  @override
  String get noteViewsNameHint => '例：やること';

  @override
  String get noteViewsGatherHead => '次に一致するノートをまとめる';

  @override
  String get noteViewsModeAll => 'すべての条件';

  @override
  String get noteViewsModeAny => 'いずれかの条件';

  @override
  String get noteViewsRulesHead => '条件';

  @override
  String get noteViewsPickRule => '条件を1つ以上選んでください';

  @override
  String get noteViewsCancel => 'キャンセル';

  @override
  String get noteViewsCreate => 'フォルダーを作成';

  @override
  String get noteViewsDeleteText => 'スマートフォルダーだけが削除されます。ノートはそのまま残ります。';

  @override
  String get noteViewsDelete => '削除';

  @override
  String get noteViewsResultEmptyTitle => '一致するノートはありません';

  @override
  String get noteViewsResultEmptyText => '条件に合うノートがここに表示されます。';

  @override
  String get noteViewsMissingTitle => 'フォルダーが見つかりません';

  @override
  String get noteViewsMissingText => 'スマートフォルダーは削除された可能性があります。';

  @override
  String get noteViewsBackToList => 'リストに戻る';

  @override
  String get noteViewsCreateFailed => 'フォルダーを作成できませんでした。名前と条件を確認してください。';

  @override
  String noteViewsPinned(String title) {
    return '$title、ピン留め中';
  }

  @override
  String noteViewsMatches(int n) {
    return '$n件のノートが一致';
  }

  @override
  String noteViewsCreated(String name) {
    return '「$name」を作成しました';
  }

  @override
  String noteViewsDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String noteViewsDeleteLabel(String name) {
    return 'フォルダー「$name」を削除';
  }

  @override
  String pinnedPinLabel(String title) {
    return '「$title」をピン留め';
  }

  @override
  String pinnedUnpinLabel(String title) {
    return '「$title」のピン留めを外す';
  }

  @override
  String get noteStyleColor0 => '青';

  @override
  String get noteStyleColor1 => '緑';

  @override
  String get noteStyleColor2 => 'オレンジ';

  @override
  String get noteStyleColor3 => 'ピンク';

  @override
  String get noteStyleColor4 => '紫';

  @override
  String get noteStyleColor5 => '黄';

  @override
  String get noteStyleColor6 => '赤';

  @override
  String get noteStyleColor7 => 'グレー';

  @override
  String noteStyleColorLabel(String name) {
    return '色：$name';
  }

  @override
  String get noteStyleIconNote => 'ノート';

  @override
  String get noteStyleIconStar => '星';

  @override
  String get noteStyleIconFolder => 'フォルダー';

  @override
  String get noteStyleIconTag => 'タグ';

  @override
  String get noteStyleIconSparkle => 'きらめき';

  @override
  String get noteStyleIconCalendar => 'カレンダー';

  @override
  String get noteStyleIconChecklist => 'チェックリスト';

  @override
  String get noteStyleIconFlag => '旗';

  @override
  String get noteStyleIconMapPin => '場所';

  @override
  String get noteStyleIconMail => 'メール';

  @override
  String get noteStyleIconImage => '画像';

  @override
  String get noteStyleIconGlobe => '地球';

  @override
  String noteStyleIconLabel(String name) {
    return 'アイコン：$name';
  }

  @override
  String noteViewsSortedBy(String name) {
    return '並べ替え：$name';
  }

  @override
  String get noteViewsSortEdited => '編集日';

  @override
  String get noteViewsSortName => '名前（A–Z）';

  @override
  String get noteViewsGroupToday => '今日';

  @override
  String get noteViewsGroupWeek => '過去7日間';

  @override
  String get noteViewsGroupOlder => 'それ以前';

  @override
  String get noteViewsGroupAll => 'すべて';

  @override
  String get noteViewsRuleTag => 'タグ';

  @override
  String get noteViewsRulePinned => 'ピン留め済み';

  @override
  String get noteViewsRuleChecklist => 'チェックリストあり';

  @override
  String noteViewsRuleEditedWithin(int days) {
    return '過去$days日以内に編集';
  }

  @override
  String noteViewsRuleEditedBetween(String from, String to) {
    return '$from〜$toに編集';
  }

  @override
  String get notesLoadErrorText => '端末に保存されたデータは引き続き使えます。接続後にもう一度お試しください。';

  @override
  String get notesRetrying => '再試行中…';

  @override
  String get notesEmptyText => 'アイデア、議事録、やることリストを記録 — チーム全員で閲覧・編集できます。';

  @override
  String get notesEmptyTextSolo => 'アイデア、議事録、やることリストを記録できます。';

  @override
  String get notesCreate => 'ノートを作成';

  @override
  String get notesFabHint => '長押しでテンプレート';

  @override
  String get notesFabHintClose => 'ヒントを閉じる';

  @override
  String get notesFabPickTemplate => 'テンプレートを選ぶ';

  @override
  String get notesViewOnlyCreate => '閲覧のみの権限のため、ノートは作成できません。';

  @override
  String get notesNoneInFilter => 'このセクションにノートはありません。';

  @override
  String get notesTitle => 'ノート';

  @override
  String get newNoteTitle => '新しいノート';

  @override
  String get newNoteViewOnlyTitle => '閲覧のみの権限です';

  @override
  String newNoteViewOnlyText(String name) {
    return '$nameでの現在の役割ではノートを作成できません。管理者に権限の変更を依頼するか、別のワークスペースに切り替えてください。';
  }

  @override
  String get notesSwitchWorkspace => 'ワークスペースを切り替え';

  @override
  String get newNoteSaveIn => '保存先';

  @override
  String get newNoteStartFrom => '開始方法';

  @override
  String get newNoteBlank => '空のノート';

  @override
  String get newNoteBlankSub => 'カーソルはタイトルに置かれます';

  @override
  String get newNoteChecklist => 'チェックリスト';

  @override
  String get newNoteChecklistSub => '項目ごとに完了をチェック';

  @override
  String get newNoteQuickSub => 'すぐ入力、ワンタップで保存';

  @override
  String get newNoteFromTemplate => 'テンプレートから';

  @override
  String get newNoteTemplateBadge => 'テンプレート';

  @override
  String get newNoteTemplatesLoading => 'テンプレートを読み込み中';

  @override
  String get newNoteTemplatesError => 'テンプレートを読み込めませんでした。';

  @override
  String get newNoteSeeAll => 'すべてのテンプレートを見る';

  @override
  String get newNoteExitHint => '何も入力せずに閉じると、空のノートは保存されません。';

  @override
  String get newNoteOffline => 'オフライン — ノートは端末に保存され、接続後に同期します';

  @override
  String get tplSaveAs => 'テンプレートとして保存';

  @override
  String get tplNameHint => '例：顧客との1対1ミーティング';

  @override
  String get tplRenameTitle => 'テンプレート名を変更';

  @override
  String get tplRenamed => 'テンプレート名を変更しました';

  @override
  String get tplLoadError => 'テンプレートを読み込めませんでした';

  @override
  String get tplLoadErrorText => '接続後にもう一度お試しください。';

  @override
  String get tplEmptyTitle => 'テンプレートはまだありません';

  @override
  String get tplEmptyText => 'よく使うノートをテンプレートとして保存すると、ワークスペース全体で再利用できます。';

  @override
  String get tplHint => '横にスワイプしてプレビュー。テンプレートから新しいノートが作られ、自由に編集できます。';

  @override
  String get tplPrev => '前のテンプレート';

  @override
  String get tplNext => '次のテンプレート';

  @override
  String get tplTitle => 'ノートのテンプレート';

  @override
  String get tplOffline => 'オフライン — 読み込み済みのテンプレートは使えます';

  @override
  String get tplUse => 'このテンプレートを使う';

  @override
  String get tplTeam => 'チームのテンプレート';

  @override
  String get tplBuiltin => '標準テンプレート';

  @override
  String get tplRename => '名前を変更';

  @override
  String get tplDelete => 'テンプレートを削除';

  @override
  String get tplNameLabel => 'テンプレート名';

  @override
  String get tplSave => 'テンプレートを保存';

  @override
  String get notesSearch => '検索';

  @override
  String get notesNotifications => '通知';

  @override
  String get notesMore => 'その他';

  @override
  String get notesMenuFolders => 'フォルダー';

  @override
  String get notesMenuTrash => 'ゴミ箱';

  @override
  String get notesMenuMembers => 'メンバー';

  @override
  String get notesOffline => 'オフライン';

  @override
  String get notesSynced => '同期済み';

  @override
  String get notesGridView => 'グリッド表示';

  @override
  String tplSaveNote(String name) {
    return '新しいテンプレートは「$name」の内容を引き継ぎ、ワークスペース全体で共有されます。';
  }

  @override
  String tplSaved(String name) {
    return 'テンプレート「$name」を保存しました';
  }

  @override
  String tplDeleted(String name) {
    return 'テンプレート「$name」を削除しました';
  }

  @override
  String tplActions(String name) {
    return 'テンプレートの操作：$name';
  }

  @override
  String notesCount(int n) {
    return '$n件のノート';
  }

  @override
  String notesClearFilter(String label) {
    return 'フィルター #$label を解除';
  }

  @override
  String get calNoAccessTitle => 'カレンダーを見る権限がありません';

  @override
  String get calNoAccessText => 'ワークスペースのオーナーまたは管理者に権限を依頼してください。';

  @override
  String get calErrorTitle => 'カレンダーを読み込めませんでした';

  @override
  String get calErrorFallback => '接続後にもう一度お試しください。';

  @override
  String get calRetry => '再試行';

  @override
  String get calEmptyTitle => '予定はまだありません';

  @override
  String get calEmptyText => '最初の会議を作成 — チーム全員のカレンダーに表示されます。';

  @override
  String get calEmptyTextSolo => '最初の会議を作成すると、カレンダーに表示されます。';

  @override
  String get calCreateEvent => '予定を作成';

  @override
  String get calLoadEarlier => '前の日を読み込む';

  @override
  String get calBackToToday => '今日に戻る';

  @override
  String get calAllDay => '終日';

  @override
  String get calOfflineTail => '端末に読み込み済みの予定のみ表示 · ';

  @override
  String get calQuickTitle => '新しい予定';

  @override
  String get calQuickOffline => 'オフライン — 予定は端末に保存され、接続後に同期します';

  @override
  String get calQuickLocked => 'カレンダーは閲覧のみの権限のため、予定は作成できません。';

  @override
  String get calQuickField => '自然に入力 — 日時はアプリが読み取ります';

  @override
  String get calQuickHint => '明日15時に会議';

  @override
  String get calQuickTry => '例：';

  @override
  String get calQuickExample1 => '明日15時に会議';

  @override
  String get calQuickExample2 => '明日15時 会議';

  @override
  String get calQuickEndsAfter => '終了まで';

  @override
  String get calQuickMore => '詳細を追加';

  @override
  String get calQuickSave => '保存';

  @override
  String get calEventTitle => '予定';

  @override
  String get calEventOpenError => '予定を開けませんでした';

  @override
  String get calEventNotFound => 'この予定は存在しないか、まだ端末に読み込まれていません。';

  @override
  String get calBack => '戻る';

  @override
  String get calEdit => '編集';

  @override
  String get calDelete => '削除';

  @override
  String get calShare => '予定を共有';

  @override
  String get calMore => 'その他';

  @override
  String get calDuplicated => '予定を複製しました';

  @override
  String get calDeleteEvent => '予定を削除';

  @override
  String get calOfflineViewing => 'オフライン — 読み込み済みのコピーを表示中';

  @override
  String get calViewOnlyEvent => 'この予定は閲覧のみです — 編集・削除はできません。';

  @override
  String get calNoNote => 'この予定にはまだノートがありません。';

  @override
  String get calOpenNote => '予定のノートを開く';

  @override
  String get calYourTime => 'あなたのタイムゾーンでの時刻 · ';

  @override
  String get calOriginalZone => '元のタイムゾーン：';

  @override
  String get calEnded => '終了';

  @override
  String get calDeleteViewOnly => '閲覧のみの権限のため、予定は削除できません。';

  @override
  String get calCancel => 'キャンセル';

  @override
  String get calUndo => '元に戻す';

  @override
  String get calEditTitle => '予定を編集';

  @override
  String get calClose => '閉じる';

  @override
  String get calEventName => '予定の名前';

  @override
  String get calAllDayLabel => '終日';

  @override
  String get calDate => '日付';

  @override
  String get calStarts => '開始';

  @override
  String get calEnds => '終了';

  @override
  String get calEndAfterStart => '終了時刻は開始時刻より後にしてください。';

  @override
  String get calColor => '色';

  @override
  String get calDeleteKeepsNote => '予定のノートは残ります。';

  @override
  String get calNoTitle => '（名前なし）';

  @override
  String get calRecreateEvent => '新しい予定として作り直す';

  @override
  String get calSaveEvent => '予定を保存';

  @override
  String get calSavedChanges => '変更を保存しました';

  @override
  String get calEditLocked => '閲覧のみの権限のため、以下の項目はロックされています。';

  @override
  String get calDiscardTitle => '変更を破棄しますか？';

  @override
  String get calDiscardText => '保存していない変更は失われます。';

  @override
  String get calKeepEditing => '編集を続ける';

  @override
  String get calDiscard => '変更を破棄';

  @override
  String get calConflictTitle => '予定は別の場所で編集されました';

  @override
  String get calKeepMine => '自分の版を残す';

  @override
  String get calUseRemote => '新しい版を使う';

  @override
  String get calLater => '後で';

  @override
  String get calDeleteAnyway => '削除する';

  @override
  String get calRepeatTitle => '繰り返し';

  @override
  String get calRepeatNone => '繰り返さない';

  @override
  String get calRepeatDaily => '毎日';

  @override
  String get calRepeatWeekly => '毎週';

  @override
  String get calRepeatMonthly => '毎月';

  @override
  String get calRepeatCustom => 'カスタム';

  @override
  String get calRepeatCustomHint => '2週間ごと、月曜と水曜…';

  @override
  String get calRepeatEvery => '毎';

  @override
  String get calRepeatUnitDay => '日';

  @override
  String get calRepeatUnitWeek => '週';

  @override
  String get calRepeatUnitMonth => '月';

  @override
  String get calRepeatDecrease => '減らす';

  @override
  String get calRepeatIncrease => '増やす';

  @override
  String get calRepeatEnds => '終了';

  @override
  String get calRepeatEndNever => 'なし';

  @override
  String get calRepeatEndDate => '指定日まで';

  @override
  String get calRepeatEndCount => '回数で';

  @override
  String get calRepeatEndDateField => '終了日';

  @override
  String get calRepeatPlus1Month => '+1か月';

  @override
  String get calRepeatPlus3Months => '+3か月';

  @override
  String get calRepeatYearEnd => '年末';

  @override
  String get calRepeatTimes => '回';

  @override
  String get calRepeatNext => '今後の予定';

  @override
  String get calRepeatDone => '完了';

  @override
  String get calRepeatLocked => '閲覧のみの権限のため、繰り返しは変更できません。';

  @override
  String get calRepeatRawKept => 'この繰り返しルールはそのまま保持されます。置き換えるには下から選んでください。';

  @override
  String get calScopeEditTitle => '変更の適用範囲…';

  @override
  String get calScopeThis => 'この予定のみ';

  @override
  String get calScopeFuture => 'この予定以降すべて';

  @override
  String get calScopeAll => 'すべての予定';

  @override
  String get calScopeSave => '保存';

  @override
  String get calDeleteRepeatTitle => '繰り返しの予定を削除しますか？';

  @override
  String get calLocationTitle => '場所';

  @override
  String get calLocationHint => '会議室、住所、または会議リンク';

  @override
  String get calLocationLocked => '場所は閲覧のみで、編集はできません。';

  @override
  String get calLocationNote =>
      '場所はテキストのみです（地図は未対応）。アプリはまだWebリンクを開けないため、リンクは保存されるだけです。';

  @override
  String get calLocationLink => 'オンライン会議のリンク';

  @override
  String get calClear => '消去';

  @override
  String get calInviteesTitle => '参加者';

  @override
  String get calInviteesSearch => 'メンバーを検索';

  @override
  String get calInviteesAll => 'すべて選択';

  @override
  String get calInviteesNone => 'すべて選択解除';

  @override
  String get calInviteesEmpty => 'メンバーが見つかりません。';

  @override
  String get calInviteesOrganizer => '主催者';

  @override
  String get calInviteesLocked => '参加者リストは閲覧のみで、編集はできません。';

  @override
  String get calTzTitle => 'タイムゾーン';

  @override
  String get calTzSearch => '都市を検索（Tokyo、東京、Hà Nội…）';

  @override
  String get calTzEmpty => 'タイムゾーンが見つかりません。';

  @override
  String get calTzYourTime => 'あなたの時刻';

  @override
  String get calTzSame => '同じ時刻';

  @override
  String get calTzDst => '夏時間';

  @override
  String get calTzNextDay => '翌日';

  @override
  String get calTzPrevDay => '前日';

  @override
  String get calTzSameDay => '同じ日';

  @override
  String get calTzLocked => 'タイムゾーンは閲覧のみで、編集はできません。';

  @override
  String calTzStartAt(String zone, String time) {
    return '$zoneでの開始時刻: $time';
  }

  @override
  String get calTzRuleShifted => '繰り返しの曜日を新しいタイムゾーンに合わせて移しました。';

  @override
  String get calTzOccurrencesMoved => '夏時間の違いにより、一部の繰り返しの時刻がずれます。';

  @override
  String get calEventLocation => '場所';

  @override
  String get calEventAttendees => '参加者';

  @override
  String get calEventTimeZone => 'タイムゾーン';

  @override
  String get calNoneYet => 'まだありません';

  @override
  String get calNoInvitees => 'まだ誰も招待していません';

  @override
  String get calReminderTitle => 'リマインダー';

  @override
  String get calReminderBefore => '事前に通知';

  @override
  String get calReminderAdd => '追加';

  @override
  String get calReminderUnitMin => '分';

  @override
  String get calReminderUnitHour => '時間';

  @override
  String get calReminderUnitDay => '日';

  @override
  String get calReminderRemove => '削除';

  @override
  String get calReminderPreview => '通知する時刻';

  @override
  String get calReminderPast => '過去';

  @override
  String get calReminderLimit => '1つの予定につきリマインダーは最大5件です。';

  @override
  String get calReminderLocked => 'リマインダーは閲覧のみで、編集はできません。';

  @override
  String get calReminderFoot => '予定の時刻が変わるとリマインダーも移動し、予定が中止されると自動的に取り消されます。';

  @override
  String get calEventReminders => 'リマインダー';

  @override
  String get calNoReminders => '通知なし';

  @override
  String get calRemindersUnavailable => 'まだ利用できません';

  @override
  String get calCreateNote => '会議ノートを作成';

  @override
  String get calNoteCreating => '作成中…';

  @override
  String get calOpenOccurrenceNote => 'この回のノートを開く';

  @override
  String get calCreateOccurrenceNote => 'この回のノートを作成';

  @override
  String get calOpenPreviousNote => '前回のノートを開く';

  @override
  String get calOpenSeriesNote => 'シリーズのノートを開く';

  @override
  String get calCreateSeriesNote => 'シリーズのノートを作成';

  @override
  String get calNoteCreateFailed => 'ノートを作成できませんでした。接続を確認してもう一度お試しください。';

  @override
  String calShownUpTo(String date) {
    return '$dateまで表示';
  }

  @override
  String calEventLabel(String title, String time) {
    return '$title、$time';
  }

  @override
  String calTimeRange(String start, String end) {
    return '$start〜$end';
  }

  @override
  String get calQuickSavedOffline => '端末に保存しました — 接続後に同期します';

  @override
  String calQuickCreated(String title) {
    return '「$title」を作成しました';
  }

  @override
  String calStartsIn(String d) {
    return '$d後に開始';
  }

  @override
  String calRemaining(String d) {
    return '進行中 · 残り$d';
  }

  @override
  String get calDeleteTitle => '予定を削除しますか？';

  @override
  String calDeleted(String title) {
    return '「$title」を削除しました';
  }

  @override
  String calDeleteNotifies(int n) {
    return '参加者$n人にキャンセルが通知されます。';
  }

  @override
  String calConflictText(String remoteTitle) {
    return '新しい版の名前は「$remoteTitle」です。どちらを残しますか？';
  }

  @override
  String calDeleteConflict(String remoteTitle) {
    return '予定が別の場所で編集されました（「$remoteTitle」）。この新しい版を削除しますか？';
  }

  @override
  String calRepeatOnWeekday(String dow) {
    return '$dow';
  }

  @override
  String calRepeatOnDay(int day) {
    return '毎月$day日';
  }

  @override
  String calInviteeRemove(String name) {
    return '$nameを外す';
  }

  @override
  String calPeopleCount(int n) {
    return '$n人';
  }

  @override
  String get colorSheetTitle => '予定の色';

  @override
  String get colorSheetGroup => '色';

  @override
  String get colorSheetLocked => '色は閲覧のみで、変更はできません。';

  @override
  String get colorSheetHint => '各色には名前と形が付いているため、色が見分けにくくても区別できます。';

  @override
  String colorSheetPreview(String range, String name) {
    return '$range · $name';
  }

  @override
  String get dayToday => '今日';

  @override
  String get dayPrevDay => '前の日';

  @override
  String get dayNextDay => '次の日';

  @override
  String get dayMore => 'その他';

  @override
  String get dayMonthView => '月表示';

  @override
  String get dayListView => 'リスト表示';

  @override
  String get dayBack => '戻る';

  @override
  String get dayAddToDay => 'この日に追加';

  @override
  String get dayNewEvent => '新しい予定';

  @override
  String get dayNewTask => '期限付きタスク';

  @override
  String get dayDailyNote => 'デイリーノート';

  @override
  String get dayShared => '共有';

  @override
  String get dayTasksDue => '期限のタスク';

  @override
  String get dayOverdue => '期限切れ';

  @override
  String get dayNoTasks => 'この日が期限のタスクはありません。';

  @override
  String get dayEvents => '予定';

  @override
  String get dayAllDay => '終日';

  @override
  String get dayNoEvents => 'この日の予定はまだありません。';

  @override
  String get dayLive => '進行中';

  @override
  String get daySetTime => '時刻を設定';

  @override
  String get daySetTimeTitle => 'タスクの時刻を設定';

  @override
  String get dayRecreateTask => '新しいタスクとして作り直す';

  @override
  String get dayOpenNote => 'ノートを開く';

  @override
  String get dayTaskFromNote => 'タスク名はノートから取得しています。';

  @override
  String get dayTaskDeleted => 'タスクを削除しました';

  @override
  String get dayDeleteTask => 'タスクを削除';

  @override
  String get daySaveTask => '保存';

  @override
  String get dayTaskDate => '日付';

  @override
  String get dayTaskName => 'タスク名';

  @override
  String get dayEditTaskTitle => 'タスクを編集';

  @override
  String get dayTaskBlockGone => 'このタスクを作った行はノートにありません。';

  @override
  String get dayTaskNoteGone => 'このタスクのノートはこの端末にありません。';

  @override
  String get dayOtherTime => 'その他の時刻';

  @override
  String get dayRemoveTime => '時刻を外す（期限日のみ残す）';

  @override
  String get dayAddTaskTitle => '期限付きタスクを追加';

  @override
  String get dayTaskHint => '例：見積書を送る';

  @override
  String get dayAdd => '追加';

  @override
  String get dayTasksFailedTitle => 'タスク一覧を読み込めませんでした';

  @override
  String get dayRetry => '再試行';

  @override
  String get daySaving => '保存中';

  @override
  String dayDailyNoneReadOnly(String dm) {
    return '$dmのノートはまだありません';
  }

  @override
  String dayDailyNone(String dm) {
    return 'まだありません — タップして$dmのノートを書く';
  }

  @override
  String dayOverdueMore(int n) {
    return 'ほか$n件の期限切れタスク';
  }

  @override
  String daySummary(int events, int open, int total) {
    return '予定$events件 · タスク残り$open/$total';
  }

  @override
  String dayAddTaskFor(String day) {
    return '期限：$day';
  }

  @override
  String dayTaskDone(String title) {
    return '完了：$title';
  }

  @override
  String dayTaskOpen(String title) {
    return '未完了：$title';
  }

  @override
  String get meetFindTitle => '会議ノートを検索';

  @override
  String get meetFindBack => '戻る';

  @override
  String get meetFindOffline => 'オフライン — 端末に読み込み済みのノートのみ検索します';

  @override
  String get meetFindHint => '会議の内容を検索（例：予算）';

  @override
  String get meetFindField => '会議ノートを検索';

  @override
  String get meetFindClear => 'キーワードを消去';

  @override
  String get meetFindRecent => '最近の検索';

  @override
  String get meetFindAll => 'すべての会議ノート（新しい順）';

  @override
  String get meetFindEmptyTitle => '会議が見つかりません';

  @override
  String get meetFindEmptyText => '別のキーワードを試すか、フィルターを緩めてください。ノートのある会議のみ検索されます。';

  @override
  String get meetFindNoNotesTitle => '会議ノートはまだありません';

  @override
  String get meetFindNoNotesText => '会議に付けたノートはここで検索できます。';

  @override
  String get meetFindClearFilters => 'フィルターを解除';

  @override
  String get meetFindErrorTitle => '会議ノートを読み込めませんでした';

  @override
  String get meetFindRetry => '再試行';

  @override
  String get meetFindFilters => 'フィルター';

  @override
  String get meetFindFiltersGroup => '適用中のフィルター';

  @override
  String get meetFindSheetDate => '期間';

  @override
  String get meetFindSheetPeople => '出席者';

  @override
  String get meetFindSheetTags => 'タグ／プロジェクト';

  @override
  String get meetFindSheetType => '会議の種類';

  @override
  String get meetFindRecurringOnly => '繰り返しのみ';

  @override
  String get meetFindRecurring => '繰り返し';

  @override
  String get meetFindClearSheet => '解除';

  @override
  String get meetFindAnyTime => 'いつでも';

  @override
  String get meetFindDays7 => '7日間';

  @override
  String get meetFindDays30 => '30日間';

  @override
  String get meetFindLastWeek => '先週';

  @override
  String get meetFindNoPeople => 'これらの会議には出席者の記録がまだありません。';

  @override
  String get meetFindNoTags => '会議ノートにタグはまだありません。';

  @override
  String meetFindFiltersWithCount(int n) {
    return 'フィルター · $n';
  }

  @override
  String meetFindSummary(int n) {
    return '一致するノートのある会議：$n件';
  }

  @override
  String meetFindShow(int n) {
    return '$n件の会議を見る';
  }

  @override
  String meetFindRemoveFilter(String what) {
    return 'フィルター「$what」を解除';
  }

  @override
  String meetFindResultLabel(String title, String when) {
    return '$title、$when';
  }

  @override
  String get meetingTitle => '会議とノート';

  @override
  String get meetingBack => '戻る';

  @override
  String get meetingOffline => 'オフライン — 読み込み済みのノートのみ表示';

  @override
  String get meetingWeekGroup => '今週';

  @override
  String get meetingFilterGroup => 'ノートで絞り込み';

  @override
  String get meetingPreview => 'プレビュー';

  @override
  String get meetingToday => '今日';

  @override
  String get meetingYesterday => '昨日';

  @override
  String get meetingTomorrow => '明日';

  @override
  String get meetingNote => 'ノート';

  @override
  String get meetingNoNote => '未記入';

  @override
  String get meetingQuick => 'クイックメモ';

  @override
  String get meetingLegendHas => 'ノートあり';

  @override
  String get meetingLegendMissed => '開催済み・ノートなし';

  @override
  String get meetingLegendUpcoming => '今後';

  @override
  String get meetingEmptyTitle => '会議はありません';

  @override
  String get meetingNoMatch => '一致する会議はありません';

  @override
  String get meetingNoMeetingThatDay => 'この日に会議はありません';

  @override
  String get meetingErrorTitle => 'カレンダーを読み込めませんでした';

  @override
  String get meetingRetry => '再試行';

  @override
  String get meetingQuickTitle => '会議のクイックメモ';

  @override
  String get meetingQuickHint => '決定事項、やること、要点…';

  @override
  String get meetingQuickField => 'クイックメモの内容';

  @override
  String get meetingLater => '後で';

  @override
  String get meetingSave => '会議に保存';

  @override
  String get meetingSaving => '保存中…';

  @override
  String get meetingFindEntry => '会議ノートを検索';

  @override
  String get meetingTasksEntry => '会議からのタスク';

  @override
  String meetingAll(int n) {
    return 'すべて $n';
  }

  @override
  String meetingWithNote(int n) {
    return 'ノートあり $n';
  }

  @override
  String meetingWithoutNote(int n) {
    return 'ノートなし $n';
  }

  @override
  String meetingOpenTasks(int n) {
    return '未完了のタスク$n件';
  }

  @override
  String meetingSaved(String title) {
    return '「$title」のノートを保存しました';
  }

  @override
  String get meetTasksTitle => '会議からのタスク';

  @override
  String get meetTasksBack => '戻る';

  @override
  String get meetTasksOffline => 'オフライン — 変更は端末に保存され、接続後に同期します';

  @override
  String get meetTasksByMeeting => '会議別';

  @override
  String get meetTasksByDue => '期限別';

  @override
  String get meetTasksEveryone => '全員';

  @override
  String get meetTasksMine => '自分の';

  @override
  String meetTasksPersonChip(String name, int count) {
    return '$name ($count)';
  }

  @override
  String meetTasksPersonEmpty(String name) {
    return '$nameさんの未完了のタスクはありません';
  }

  @override
  String get meetTasksPersonEmptyText => '「完了したタスクを表示」をオンにすると、完了済みのタスクを確認できます。';

  @override
  String get meetTasksShowDone => '完了したタスクを表示';

  @override
  String get meetTasksGroupLabel => 'タスクのグループ化';

  @override
  String get meetTasksWhoLabel => '担当者で絞り込み';

  @override
  String get meetTasksEmptyTitle => '会議からのタスクは残っていません';

  @override
  String get meetTasksEmptyText => '会議から生じたタスクはすべて完了しました。';

  @override
  String get meetTasksNoneTitle => '会議からのタスクはまだありません';

  @override
  String get meetTasksNoneText => '会議ノート内のタスクがここに表示されます。';

  @override
  String get meetTasksErrorTitle => 'タスクを読み込めませんでした';

  @override
  String get meetTasksRetry => '再試行';

  @override
  String get meetTasksUndo => '元に戻す';

  @override
  String get meetTasksToday => '今日';

  @override
  String get meetTasksTomorrow => '明日';

  @override
  String get meetTasksOverdue => '期限切れ';

  @override
  String get meetTasksWeek => '今週中';

  @override
  String get meetTasksLater => 'それ以降';

  @override
  String get meetTasksDone => '完了';

  @override
  String get meetTasksReopened => 'タスクを再開しました';

  @override
  String get meetTasksViewOnly => '閲覧のみの権限のため、タスクの状態は変更できません';

  @override
  String meetTasksProgress(int done, int total) {
    return '$done/$total件のタスクが完了';
  }

  @override
  String meetTasksOverdueDays(int n) {
    return '$n日超過';
  }

  @override
  String meetTasksGroupCount(String label, int n) {
    return '$label · $n';
  }

  @override
  String meetTasksDoneToast(String title) {
    return '完了 · 会議ノート「$title」は開いたときに更新されます';
  }

  @override
  String meetTasksOpenMeeting(String title) {
    return '会議ノート「$title」を開く';
  }

  @override
  String get calOfflineTitle => 'オフライン時のカレンダー';

  @override
  String get calOfflineBack => '戻る';

  @override
  String get calOfflineQueue => '同期キュー';

  @override
  String get calOfflineDeletedFallback => '削除された予定';

  @override
  String get calOfflineOfflineHint => 'カレンダーにすぐ表示され、接続後に送信されます。';

  @override
  String get calOfflineSyncingHint => 'いつもどおりカレンダーをお使いください。';

  @override
  String get calOfflineOkHint => 'カレンダーの変更はすべて送信されました。';

  @override
  String get calOfflineEmpty => '待機中のカレンダーの変更はありません。';

  @override
  String get calOfflineCreate => '予定を作成（オフライン）';

  @override
  String get calOfflineWaitNetwork => '接続待ち';

  @override
  String get calOfflineSending => '送信中…';

  @override
  String get calOfflineSyncNow => '今すぐ同期';

  @override
  String get calOfflineViewOnly => '閲覧のみの権限のため、オフライン中は予定を作成できません。';

  @override
  String get calOfflineFoot =>
      '変更は端末に保存され、アプリを閉じて開き直しても失われません。他の人が編集中の予定を削除した場合は、アプリが知らせてあなたの内容を保持します。';

  @override
  String get calOfflineSyncing => '同期中…';

  @override
  String get calOfflineAllSynced => '同期が完了しました';

  @override
  String calOfflineOfflinePill(int n) {
    return 'オフライン · 同期待ちの変更$n件';
  }

  @override
  String calOfflinePendingPill(int n) {
    return '同期待ちの変更$n件';
  }

  @override
  String get timeSheetTitle => '時刻を選択';

  @override
  String get timeSheetStep => '15分刻み';

  @override
  String get timeSheetHourGroup => '時と分';

  @override
  String get timeSheetHour => '時';

  @override
  String get timeSheetMinute => '分';

  @override
  String get timeSheetEndsAfter => '終了まで';

  @override
  String timeSheetDstGap(String picked, String actual) {
    return 'この日は$pickedが存在しない（時計が進む）ため、$actualとして保存されます。';
  }

  @override
  String timeSheetAmbiguous(String picked, String offset) {
    return 'この日は$pickedが2回ある（時計が戻る）ため、1回目（$offset）として保存されます。';
  }

  @override
  String get taskDoneTitle => 'タスクの完了';

  @override
  String get taskDoneOffline => 'オフライン — 完了マークは端末に反映され、後で同期します';

  @override
  String get taskDoneLead => '1つのタスクを2か所で：カレンダーでもノートでもチェックでき、もう一方にすぐ反映されます。';

  @override
  String get taskDoneCalHead => 'カレンダー · 期限のタスク';

  @override
  String get taskDoneNoteHead => '予定のノート内';

  @override
  String get taskDoneNoteTitle => 'やること';

  @override
  String get taskDoneTaskTitle => 'Kumaに見積書を送る';

  @override
  String get taskDoneTaskSub => '09:30 · 第4四半期の計画会議';

  @override
  String get taskDoneOpen => '未完了';

  @override
  String get taskDoneAssignee => '担当者：Linh Trần · 編集権限のある人なら誰でも完了にできます';

  @override
  String get taskDoneViewer =>
      '閲覧またはコメントのみの権限のため、完了チェックはロックされています。編集権限のある人は、担当者でなくてもチェックできます。';

  @override
  String get taskDoneSaving => '保存中';

  @override
  String get taskDoneError => '保存できなかったため元に戻しました。接続を確認してもう一度お試しください。';

  @override
  String get taskDoneUndo => '元に戻す';

  @override
  String get taskDoneHistHead => '最近の履歴';

  @override
  String get taskDoneHistEmpty => '履歴はまだありません — チェックしてみましょう。';

  @override
  String get taskDoneLabHead => 'お試し';

  @override
  String get taskDoneRemote => 'Hàが別の端末でチェック';

  @override
  String get taskDoneFailNext => '次の保存を失敗にする';

  @override
  String get taskDoneReset => 'タスクをリセット';

  @override
  String get taskDoneMe => 'あなた';

  @override
  String get taskDoneHa => 'Hà';

  @override
  String taskDoneDone(String by, String at) {
    return '$byが$atに完了';
  }

  @override
  String taskDoneHistDone(String n, String at) {
    return '$nが$atに完了';
  }

  @override
  String taskDoneHistUndone(String n, String at) {
    return '$nが$atに解除';
  }

  @override
  String calTzDiffHours(String sign, int hours, String minutes) {
    return '$sign$hours$minutes時間';
  }

  @override
  String get calColor0 => 'ティール';

  @override
  String get calColor1 => '青';

  @override
  String get calColor2 => '紫';

  @override
  String get calColor3 => 'ピンク';

  @override
  String get calColor4 => 'オレンジ';

  @override
  String get calColor5 => '黄';

  @override
  String get calColor6 => '緑';

  @override
  String get calColor7 => 'グレー';

  @override
  String get dayCheckedOn => '完了を解除';

  @override
  String get dayCheckedOff => '完了にする';

  @override
  String meetTasksReopenLabel(String task) {
    return 'タスク「$task」を再開';
  }

  @override
  String meetTasksTickLabel(String task) {
    return 'タスク「$task」を完了にする';
  }

  @override
  String get calOfflineAll => 'この端末に保存されたすべての予定はオフラインで表示できます。';

  @override
  String calOfflineCacheSameYear(int m1, int m2, int year) {
    return '端末に読み込み済みのデータ：$year年$m1月〜$m2月。この範囲外は「データなし」と表示されます。';
  }

  @override
  String calOfflineCacheDiffYear(int m1, int y1, int m2, int y2) {
    return '端末に読み込み済みのデータ：$y1年$m1月〜$y2年$m2月。この範囲外は「データなし」と表示されます。';
  }

  @override
  String get calOfflineKindCreate => '作成';

  @override
  String get calOfflineKindUpdate => '編集';

  @override
  String get calOfflineKindDelete => '削除';

  @override
  String get calOfflineStateWaiting => '同期待ち';

  @override
  String get calOfflineStateConflict => '統合が必要';

  @override
  String get calOfflineStateRejected => '拒否されました';

  @override
  String calOfflineRejectedWith(String error) {
    return '適用できませんでした：$error。入力した内容は、確認やコピーのために保持されています。';
  }

  @override
  String get calOfflineRejectedWithout =>
      '適用できませんでした。入力した内容は、確認やコピーのために保持されています。';

  @override
  String timeSheetMinutes(int m) {
    return '$m分';
  }

  @override
  String timeSheetHours(int h) {
    return '$h時間';
  }

  @override
  String timeSheetHoursMinutes(int h, int m) {
    return '$h時間$m分';
  }

  @override
  String timeSheetSummary(String from, String to, String duration) {
    return '$from〜$to · $duration';
  }

  @override
  String get calDayNotLoaded => 'この日はまだ端末に読み込まれていません。表示には接続が必要です。';

  @override
  String get calDayEmptyHint => 'この日は空いています — 時間枠か＋ボタンをタップして予定を作成します。';

  @override
  String get calMonthHint => '横にスワイプで月を切り替え · 日をタップでプレビュー';

  @override
  String calWeekNumber(int n) {
    return '第$n週';
  }

  @override
  String get calRangeNotLoaded => 'この期間はまだ端末に読み込まれていません。表示には接続が必要です。';

  @override
  String get calNoEventsLabel => '予定なし';

  @override
  String calEventsCount(int n) {
    return '予定$n件';
  }

  @override
  String calEventsAllDayCount(int n) {
    return 'うち終日$n件';
  }

  @override
  String get calNoEvents => '予定なし';

  @override
  String get calOpenDay => '日を開く';

  @override
  String get calAddEvent => '予定を追加';

  @override
  String get calNoDataDay => 'この日のデータはまだ端末にありません。';

  @override
  String get calEmptyAdd => 'カレンダーは空です — 「追加」をタップして最初の予定を作成します。';

  @override
  String get calDayEmptyShort => 'この日の予定はまだありません。';

  @override
  String get calWeekNotLoaded => '今週はまだ端末に読み込まれていません。表示には接続が必要です。';

  @override
  String get calWeekEmpty => '今週の予定はまだありません — ＋をタップして作成します。';

  @override
  String get calWeekDragHint => 'グリッドをドラッグして予定を作成します。予定を長押ししてドラッグすると時間を移動できます。';

  @override
  String get calWeekDragHintClose => 'ヒントを閉じる';

  @override
  String get calViewOnlyBadge => '閲覧のみ';

  @override
  String get calSearch => '予定を検索';

  @override
  String get calOfflineViewable => 'オフライン — 読み込み済みの予定を表示できます';

  @override
  String get calDetails => '詳細';

  @override
  String get calPrevMonth => '前の月';

  @override
  String get calNextMonth => '次の月';

  @override
  String get calViewDay => '日';

  @override
  String get calViewWeek => '週';

  @override
  String get calViewMonth => '月';

  @override
  String get calViewList => 'リスト';

  @override
  String get calGoogle => 'Googleカレンダー';

  @override
  String get calOfflineView => 'オフライン表示';

  @override
  String calConflictUpdated(String message) {
    return '$message。新しい版に更新しました。';
  }

  @override
  String get calDuplicate => '複製';

  @override
  String get planBack => '戻る';

  @override
  String get planFree => '無料';

  @override
  String get planTeam => 'Team';

  @override
  String get planG1 => '販売中のプランはありません。表示している上限は説明用の例です。';

  @override
  String get planCurrentTitle => 'プラン';

  @override
  String get planCurrentPlan => '現在のプラン';

  @override
  String get planPlanLimits => 'プランの上限';

  @override
  String get planOffline => 'オフライン — 前回取得したプラン情報を表示中です。最新でない可能性があります';

  @override
  String get planOverBanner =>
      'チームは無料プランの上限を超えています（ダウングレードのため）。データはそのまま読めます。新規追加のみブロックされます。';

  @override
  String get planNoUsage =>
      'チームのプラン名のみ表示されます。使用量はオーナーと管理者だけが確認できます。詳しくは彼らに尋ねてください。';

  @override
  String get planOwnerOnly => 'プランの購入と管理ができるのはオーナーだけです。上限と使用量は確認できます。';

  @override
  String get planUpgrade => 'アップグレード';

  @override
  String get planErrorTitle => 'プラン情報を読み込めませんでした';

  @override
  String get planErrorText => 'アプリ内のデータは安全です。オンラインのときにもう一度お試しください。';

  @override
  String get planRetry => '再試行';

  @override
  String get planUnavailableTitle => 'プランは利用できません';

  @override
  String get planUnavailableText => 'このバージョンではプランと課金は利用できません。データは制限されません。';

  @override
  String get planTryInvite => 'メンバーをもう1人招待';

  @override
  String get planTryInviteHint => '上限バーが少しずつ埋まり、上限に達するとアプリがブロックして理由を説明します。';

  @override
  String get planRoomLeft => 'まだ招待できます';

  @override
  String get planMeterOk => '余裕あり';

  @override
  String get planMeterNear => '上限に近づいています';

  @override
  String get planMeterFull => '上限に達しました — 新規追加はブロックされます';

  @override
  String get planMembers => 'メンバー';

  @override
  String get planWorkspaces => 'ワークスペース';

  @override
  String get planStorage => 'ストレージ';

  @override
  String get planHistory => 'バージョン履歴';

  @override
  String get planUpgradeTitle => 'プランをアップグレード';

  @override
  String get planUpgradeOffline => 'オフライン — アップグレードにはネットワーク接続が必要です';

  @override
  String get planUpgradeOwnerOnly =>
      'アップグレードできるのはオーナーだけです。オーナーにチームのプランのアップグレードを依頼してください。';

  @override
  String get planBackToSettings => '設定に戻る';

  @override
  String get planUpgradeUnavailable => 'このバージョンではプランを販売しておらず、支払い機能もありません。';

  @override
  String get planUpgradeIntro => 'チーム全体で1つの有料プラン。上限が上がり、既存のデータがロックされることはありません。';

  @override
  String get planCompare => '比較表';

  @override
  String get planAlwaysFree => '閲覧・エクスポート・復元は常に無料';

  @override
  String get planRecommended => 'おすすめ';

  @override
  String get planChooseTeam => 'Teamプランを選ぶ';

  @override
  String get planSwitched => 'Teamプランに切り替えました';

  @override
  String get planPriceTbd => '価格は未発表';

  @override
  String get planLimitOffline => 'オフライン — 作成した内容はこの端末に保存され、オンラインになると同期されます';

  @override
  String get planYourData => 'あなたのデータ';

  @override
  String get planNoLoss => '失われるものはありません。';

  @override
  String get planStillThere => 'すべてのノート、予定、コメントはそのままです。';

  @override
  String get planStillWorks => '閲覧、編集、コメント、エクスポートはこれまでどおりできます。';

  @override
  String get planYouCan => 'できること';

  @override
  String get planUpgradeTeam => 'Teamにアップグレード';

  @override
  String get planCleanup => '整理して空きを作る';

  @override
  String get planAskOwner => 'オーナーまたは管理者に依頼';

  @override
  String get planCopyMessage => 'メッセージをコピー';

  @override
  String get planCopied => 'メッセージをコピーしました';

  @override
  String get planOwnerMessage => 'チームがプランの上限に達しました。プランのアップグレードをお願いできますか？';

  @override
  String get planLimitOwnerOnly => 'アップグレードできるのはオーナーだけです。整理するか、オーナーに依頼してください。';

  @override
  String get notifTitle => '通知';

  @override
  String get notifBack => '戻る';

  @override
  String get notifMarkAll => 'すべて既読にする';

  @override
  String get notifOffline => '読み込み済みの通知を表示中です。新しい通知はオンラインになると届きます。';

  @override
  String get notifPushOff => 'この端末ではプッシュ通知がオフです — 通知はここで確認できます。';

  @override
  String get notifHowToEnable => 'オンにする方法';

  @override
  String get notifErrorTitle => '通知を読み込めませんでした';

  @override
  String get notifErrorText => '読み込み済みの通知は引き続き表示できます。オンラインのときにもう一度お試しください。';

  @override
  String get notifUnavailable => 'このバージョンでは通知ボックスは利用できません。';

  @override
  String get notifRetry => '再試行';

  @override
  String get notifEmptyTitle => '通知はまだありません';

  @override
  String get notifEmptyText => '会議の招待、時間の変更、@メンション、割り当てられたタスクがここに表示されます。';

  @override
  String get notifHint => '右にスワイプして既読にするか、青い点をタップします。';

  @override
  String get notifFilterAll => 'すべて';

  @override
  String notifFilterUnread(int n) {
    return '未読 · $n';
  }

  @override
  String get notifCaughtUpTitle => 'すべて既読です';

  @override
  String get notifCaughtUpText => '新しい通知はここに表示されます。';

  @override
  String get notifUnderstood => '了解';

  @override
  String get notifLoading => '通知を読み込み中';

  @override
  String get notifToday => '今日';

  @override
  String get notifYesterday => '昨日';

  @override
  String get notifEarlier => 'それ以前';

  @override
  String get notifNew => '新着';

  @override
  String get notifNoAccess => '権限なし';

  @override
  String get shareShare => '共有';

  @override
  String get shareSheetTitle => 'ノートを共有';

  @override
  String get shareWhoCanOpen => '開ける人';

  @override
  String get shareLink => 'リンク';

  @override
  String get sharePublicOn => '公開リンクはオンです';

  @override
  String get sharePublicOnText => '閲覧のみ、コメント不可、アカウント不要。オフにするとすぐに使えなくなります。';

  @override
  String get sharePublicOption => 'リンクを知っている全員';

  @override
  String get sharePublicOptionText => '閲覧のみ、アカウント不要';

  @override
  String get shareAdminOnly => '管理者以上';

  @override
  String get shareWarnTitle => 'リンクを知っている人は誰でも閲覧できます';

  @override
  String get shareWarnText =>
      'チーム外の人やアカウントを持たない人も含みます。いつでもオフにでき、リンクはすぐに使えなくなります。';

  @override
  String get shareWarnYes => '公開リンクをオンにする';

  @override
  String get shareCancel => 'キャンセル';

  @override
  String get shareNoExtra => 'リンクで追加の権限は付与されません';

  @override
  String get shareCapView => '閲覧';

  @override
  String get shareCapComment => 'コメント';

  @override
  String get shareCapEdit => '編集';

  @override
  String get shareRoleViewer => '閲覧者';

  @override
  String get shareRoleCommenter => 'コメント可';

  @override
  String get shareRoleEditor => '編集者';

  @override
  String get shareAnatomy => 'アプリのドメインとランダムなコードで構成されます。リンクにノートのタイトルや内容は含まれません。';

  @override
  String get shareCopy => 'リンクをコピー';

  @override
  String get shareCopied => 'コピーしました';

  @override
  String get shareCopiedToast => 'リンクをコピーしました';

  @override
  String get shareSend => '送信…';

  @override
  String get shareNoLinkYet => 'リンクはまだありません — 作成にはネットワーク接続が必要です';

  @override
  String get shareUnavailableText => 'このバージョンではリンクでの共有は利用できません。';

  @override
  String get shareOfflineNoLink => 'オフライン — このノートのリンクを作成するにはネットワーク接続が必要です。';

  @override
  String get shareOfflineHasLink => 'オフライン — 作成済みのリンクは引き続き共有できます。';

  @override
  String get shareNeedNetPublic => '公開リンクをオンにするにはネットワーク接続が必要です';

  @override
  String get shareTrashTitle => 'このノートはゴミ箱にあります';

  @override
  String get shareTrashText => '共有する前にノートを復元してください。';

  @override
  String get shareNoAccessTitle => 'このノートを閲覧する権限がありません';

  @override
  String get shareNoAccessText => 'リンクを共有できるのは、ノートを閲覧できる人だけです。';

  @override
  String get shareClose => '閉じる';

  @override
  String get shareRetry => '再試行';

  @override
  String get shareLoading => '共有状況を読み込み中';

  @override
  String get shareMembersText => 'それぞれ自分のロールで開きます';

  @override
  String get linkShareCopy => 'コピー';

  @override
  String get linkShareCopied => 'リンクをコピーしました';

  @override
  String get linkShareSend => '送信…';

  @override
  String get linkShareSendLink => 'リンクを送信…';

  @override
  String get linkShareRetry => '再試行';

  @override
  String get linkShareBack => '戻る';

  @override
  String get linkShareUnavailable => 'このバージョンではリンクでの共有は利用できません';

  @override
  String get linkShareNeedNet => 'リンクの作成にはネットワーク接続が必要です';

  @override
  String get linkShareFailed => 'リンクを作成できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get linkShareLink => 'リンク';

  @override
  String get linkSharePreviewTitle => 'チャットでのプレビュー';

  @override
  String get linkSharePreviewShow => 'カードを表示';

  @override
  String get linkSharePreviewNote => 'チャットには汎用カードのみ表示され、時間や場所は表示されません。';

  @override
  String get linkSharePreviewWhatShows => '表示される内容とされない内容';

  @override
  String get linkSharePreviewExplain =>
      'チャットグループにはチーム外の人がいる場合があります。カードには汎用的な情報のみが載ります — ノート、予定、招待で共通です。';

  @override
  String get linkShareShows => '表示: アプリ名とドメイン';

  @override
  String get linkShareHides => '非表示: タイトル、時間、場所、ワークスペース名、内容';

  @override
  String get linkShareZalo => 'Zalo';

  @override
  String get linkShareLine => 'LINE';

  @override
  String get linkShareEventTitle => '予定を共有';

  @override
  String get linkShareEventOpensThis => 'リンクはこの会議をそのまま開きます';

  @override
  String get linkShareEventSeries =>
      '毎週の繰り返し — 受け取った人には共有した日だけが表示され、シリーズ全体は表示されません。';

  @override
  String get linkShareRecipientSees => '受け取った人に表示される内容';

  @override
  String get linkShareOwnTimezone => '各自のタイムゾーンでの時刻';

  @override
  String get linkShareNeedLogin =>
      'サインインとメンバーであることが必要です。予定から、自分の権限に応じて予定のノートに入れます。';

  @override
  String get linkShareInviteTitle => '招待リンクを送信';

  @override
  String get linkShareOnlyAdmin => '招待リンクを送れるのはオーナーと管理者だけです';

  @override
  String get linkShareOnlyAdminHint => '彼らにチームメイトの招待を依頼するか、ワークスペースにいる人を確認できます。';

  @override
  String get linkShareViewMembers => 'メンバーを見る';

  @override
  String get linkShareInviteHeadline => 'リンク1つでチームメイトを招待';

  @override
  String get linkShareRoleLabel => '参加時のロール';

  @override
  String get linkShareRoleNoAdmin =>
      '管理者はメール招待またはロール変更でのみ付与されます — リンクは転送される可能性があるため、リンクでは付与されません。';

  @override
  String get linkShareRoleNoAdminCode =>
      '管理者は、参加後にロールを変更して任命します。招待コードでは任命できません。';

  @override
  String get linkShareMessageNoNameCode =>
      '宛先を間違えても分からないよう、メッセージにワークスペース名を入れないでください。';

  @override
  String get linkShareTtlLabel => '有効期限';

  @override
  String get linkShareTtlDay => '24時間';

  @override
  String get linkShareTtlWeek => '7日間';

  @override
  String get linkShareTtlMonth => '30日間';

  @override
  String get linkShareMessageLabel => '添えるメッセージ';

  @override
  String get linkShareMessageHint => '例: 私たちのグループに参加してね';

  @override
  String get linkShareMessageNoName =>
      'メッセージにワークスペース名は含まれません — チャットのプレビューカードにも表示されません。';

  @override
  String get linkShareMessageLeaks => 'メッセージにワークスペース名が含まれています。名前を削除してください。';

  @override
  String get linkShareForwardedHint => 'リンクが転送されても、有効期限と取り消しで管理できます。';

  @override
  String get linkShareManage => 'リンクの管理と取り消し';

  @override
  String get linkShareNoLinks => 'リンクはまだありません';

  @override
  String get linkShareRevoke => '取り消す';

  @override
  String get linkShareRevoked => '取り消し済み';

  @override
  String get linkShareWhatNonUsersSee => 'アプリを入れていない人には何が見える？';

  @override
  String get linkShareCreateLink => 'リンクを作成';

  @override
  String get linkShareShownOnce => 'リンクが表示されるのは1回だけです。今すぐコピーまたは送信してください。';

  @override
  String get inviteCodeTitle => '招待コードを送る';

  @override
  String get inviteCodeManage => 'コードの管理と取り消し';

  @override
  String get linkShareForbidden => 'この操作を行う権限がありません';

  @override
  String get linkShareOpenTitle => 'リンクを開く';

  @override
  String get linkShareOpenEvent => '予定を開く';

  @override
  String get linkShareViewInvite => '招待を見る';

  @override
  String get linkShareExpiredTitle => 'このリンクは期限切れです';

  @override
  String get linkShareExpiredText => '送信者に新しいリンクを依頼してください。';

  @override
  String get linkShareRevokedTitle => 'このリンクは取り消されました';

  @override
  String get linkShareRevokedText => '送信者がこのリンクを取り消しました。新しいリンクを送ってもらってください。';

  @override
  String get linkShareExhaustedTitle => 'このリンクは使用回数の上限に達しました';

  @override
  String get linkShareExhaustedText =>
      'このリンクは使用できる回数が限られています。送信者に新しいリンクの作成を依頼してください。';

  @override
  String get linkShareNotFoundTitle => 'リンクが見つかりません';

  @override
  String get linkShareNotFoundText => 'リンクが誤って入力された可能性があります。送信者に確認してください。';

  @override
  String get linkShareValidTitleEvent => '予定が共有されました';

  @override
  String get linkShareValidTitleInvite => 'ワークスペースに招待されました';

  @override
  String get linkShareValidText => 'アカウントでサインインして表示します。内容はメンバーの場合のみ表示されます。';

  @override
  String get linkShareLoading => 'リンクを開いています';

  @override
  String get planLimitTitleMembers => 'メンバー数の上限に達しました';

  @override
  String get planLimitTitleWorkspaces => 'ワークスペース数の上限に達しました';

  @override
  String get planLimitTitleStorage => 'ストレージの上限に達しました';

  @override
  String planOverflow(int n) {
    return 'オフライン中に作成した$n件が同期時に上限を超えました。失われてはいません。アプリが保管しています。整理するかアップグレードしてから、もう一度同期してください。';
  }

  @override
  String planHistoryYears(int n) {
    return '直近$n年分を保持';
  }

  @override
  String planHistoryDays(int n) {
    return '直近$n日分を保持';
  }

  @override
  String shareMembers(String ws) {
    return '$wsのメンバー';
  }

  @override
  String shareRoleHelp(String ws) {
    return '$wsでのそれぞれのロールで開きます。ロールごとに見える内容を確認できます:';
  }

  @override
  String get planInviteMore => 'さらに招待';

  @override
  String get planLimitPageTitle => 'プランの上限に達しました';

  @override
  String get inboxLockedNoteTitle => 'このノートはロックされています';

  @override
  String get inboxLockedNoteBody =>
      '通知の内容は、ノートを保護するために非表示になっています。ロックを解除すると表示できます。';

  @override
  String get inboxNoAccessTitle => 'この項目を閲覧する権限がなくなりました';

  @override
  String get inboxNoAccessBody =>
      '内容はワークスペースを保護するため非表示になっています。再度確認が必要な場合は管理者に連絡してください。';

  @override
  String get reminderLockedTitle => 'ロックされたノート内のリマインダー';

  @override
  String get reminderLeadStart => '開始時';

  @override
  String reminderLeadMinutes(int n) {
    return '$n分';
  }

  @override
  String reminderLeadHours(int n) {
    return '$n時間';
  }

  @override
  String reminderLeadDays(int n) {
    return '$n日';
  }

  @override
  String reminderLeadWeeks(int n) {
    return '$n週間';
  }

  @override
  String get roleNameOwner => 'オーナー';

  @override
  String get roleNameAdmin => '管理者';

  @override
  String get roleNameEditor => '編集者';

  @override
  String get roleNameCommenter => 'コメント可';

  @override
  String get roleNameViewer => '閲覧者';

  @override
  String get settingsOfflineBanner =>
      'オフライン — 端末内の設定は引き続き使えます。接続が必要な項目はその旨が表示されます';

  @override
  String get settingsClearSearch => '検索をクリア';

  @override
  String get settingsSignedOutTitle => 'サインインしていません';

  @override
  String get settingsSignedOutText =>
      '言語、外観、ポリシー、サポートのみ利用できます。すべての設定を使うにはサインインしてください。';

  @override
  String get settingsSignIn => 'サインイン';

  @override
  String get settingsQuick => 'クイック設定';

  @override
  String get settingsQuickLargeText => '大きい文字';

  @override
  String get settingsQuickDark => 'ダーク';

  @override
  String get settingsQuickPlan => 'プラン';

  @override
  String get settingsQuickExport => 'データをエクスポート';

  @override
  String get settingsAllSettings => 'すべての設定';

  @override
  String get settingsSyncTitle => '同期';

  @override
  String get settingsSyncOffline => 'オフライン';

  @override
  String settingsSyncOfflinePending(int n) {
    return 'オフライン · $n件保留';
  }

  @override
  String get settingsProfileWorkspace => 'ワークスペース';

  @override
  String get settingsProfilePlan => 'プラン';

  @override
  String get settingsProfileSwitch => 'ワークスペースを切り替え';

  @override
  String get settingsYourAccount => 'あなたのアカウント';

  @override
  String get settingsSignOut => 'サインアウト';

  @override
  String get settingsDeleteAccount => 'アカウントを削除';

  @override
  String get settingsNoResultTitle => '一致する設定がありません';

  @override
  String get settingsNoResultText => '別の言葉をお試しください。例:「言語」「プラン」「ダーク」。';

  @override
  String get settingsOpenHelp => 'ヘルプを開く';

  @override
  String get settingsThemeSystem => 'システムに合わせる';

  @override
  String get settingsThemeLight => 'ライト';

  @override
  String get settingsThemeDark => 'ダーク';

  @override
  String get settingsVersion => '1.0.0';

  @override
  String get settingsA11yHead => 'アクセシビリティ';

  @override
  String get settingsA11yMotion => 'モーションを減らす';

  @override
  String get settingsA11yMotionHint => '画面遷移とエフェクトをオフにします。端末の設定に加えて適用されます。';

  @override
  String get settingsA11yContrast => 'コントラストを上げる';

  @override
  String get settingsA11yContrastHint => '補助テキストと枠線をはっきりさせます。端末の設定に加えて適用されます。';

  @override
  String get settingsA11yBold => '太字';

  @override
  String get settingsA11yBoldHint => '文字を太くして読みやすくします。端末の設定に加えて適用されます。';

  @override
  String get settingsTextTitle => '文字サイズとアクセシビリティ';

  @override
  String get settingsTextLead =>
      'ドラッグしてプレビューし、離すとアプリ全体に適用されます。この設定は端末に保存され、オフラインでも使えます。';

  @override
  String get settingsTextLabel => '文字サイズ';

  @override
  String get settingsTextUseSystem => 'システムに合わせる';

  @override
  String get settingsTextDefault => '標準';

  @override
  String get settingsTextMax => '最大200%';

  @override
  String get settingsTextSliderLabel => '文字サイズ（パーセント）';

  @override
  String get settingsTextPreviewTitle => 'ノートのプレビュー';

  @override
  String get settingsTextTierSmall => '標準より小さい — 文字が小さく、多くの内容が表示されます。';

  @override
  String get settingsTextTierNormal => 'アプリの標準サイズに近いです。';

  @override
  String get settingsTextTierLarge => '大 — 読みやすく、一部の行は折り返されます。';

  @override
  String get settingsTextTierHuge => '特大 — 多くの画面で折り返しが増え、スクロールが長くなります。';

  @override
  String get settingsTextOffline => 'オフライン — ここにある設定はすべて端末内のもので、引き続き使えます';

  @override
  String get settingsTextPreviewNoteTitle => '第4四半期の計画会議';

  @override
  String get settingsTextPreviewBody =>
      '目標: 12/15までにベータ版をリリース。田中さん：オフラインでも使えることが最重要。';

  @override
  String get settingsTextPreviewTask => 'Linhとベータ版の範囲を確定する';

  @override
  String get settingsTextPreviewTagA => '計画';

  @override
  String get settingsTextPreviewTagB => '設計';

  @override
  String get settingsTextPreviewSave => '下書きを保存';

  @override
  String get settingsTextPreviewShare => '共有';

  @override
  String get settingsUsageTitle => 'プライバシー';

  @override
  String get settingsUsageShare => '匿名の利用データを共有';

  @override
  String get settingsUsageShareOn => 'オン: 開いた画面、タップしたボタン、端末モデル、匿名IDのみ送信されます。';

  @override
  String get settingsUsageShareOff => 'オフ: アプリは何も送信しません。';

  @override
  String get settingsUsageCrash => 'クラッシュを報告';

  @override
  String get settingsUsageCrashSub => 'ノートの内容は含まれません。利用データの共有をオンにする必要があります。';

  @override
  String get settingsUsageHistory => '選択の履歴';

  @override
  String get settingsUsageHistoryEmpty => 'まだ選択していません。';

  @override
  String get settingsUsageMore => '詳しく見る';

  @override
  String get settingsUsagePolicy => 'プライバシーポリシー';

  @override
  String get settingsUsageFoot =>
      'この選択は端末に適用され、サインインは不要です。オフラインでも変更でき、すぐに反映されます。';

  @override
  String settingsAboutName(String app) {
    return '$app';
  }

  @override
  String get settingsAboutVersion => 'バージョン';

  @override
  String get settingsWhatsNewTitle => '新機能';

  @override
  String get settingsWhatsNewCurrent => '使用中';

  @override
  String get settingsNotifTitle => '通知';

  @override
  String get settingsNotifEvents => '予定';

  @override
  String get settingsNotifCollab => 'コラボレーション';

  @override
  String get settingsNotifQuiet => 'おやすみ時間';

  @override
  String get settingsNotifInvited => '予定への招待';

  @override
  String get settingsNotifInvitedSub => '予定名、あなたのタイムゾーンでの時刻、招待した人';

  @override
  String get settingsNotifChanged => '予定の時間変更またはキャンセル';

  @override
  String get settingsNotifChangedSub => '旧時刻 → 新時刻、またはキャンセルのお知らせ';

  @override
  String get settingsNotifReminder => '予定前のリマインダー';

  @override
  String get settingsNotifReminderSub => '選んだタイミングでお知らせします。オフラインでも動作します';

  @override
  String get settingsNotifMention => '@メンションされたとき';

  @override
  String get settingsNotifMentionSub => 'コメントに直接移動します';

  @override
  String get settingsNotifTask => 'タスクの割り当て';

  @override
  String get settingsNotifTaskSub => '割り当てた人、内容、期限';

  @override
  String get settingsNotifReply => 'あなたのコメントへの返信';

  @override
  String get settingsNotifReplySub => 'まとめて通知し、邪魔にならないようにします';

  @override
  String get settingsNotifQuietTitle => '音もバイブレーションもなし';

  @override
  String get settingsNotifQuietSub => '通知は引き続きリストに入ります';

  @override
  String get settingsNotifQuietFrom => '開始';

  @override
  String get settingsNotifQuietTo => '終了';

  @override
  String get settingsNotifFoot =>
      'この選択はこの端末に保存されます。アカウントを接続すると、設定はすべての端末に適用されます。';

  @override
  String get settingsNotifPermOn => 'この端末ではオン';

  @override
  String get settingsNotifPermOnSub => '下で種類ごとに管理できます。';

  @override
  String get settingsNotifPermOff => 'この端末では通知がオフです';

  @override
  String get settingsNotifPermOffSub => 'アプリは通知を画面に表示できません。リストでは引き続き確認できます。';

  @override
  String get settingsNotifPermUnknown => '通知の許可がありません';

  @override
  String get settingsNotifPermHow => 'オンに戻す方法を見る';

  @override
  String get settingsNotifPermEnable => '通知をオンにする';

  @override
  String get settingsNotifPermGuide => '3ステップのガイド';

  @override
  String get settingsNotifPermUnavailable =>
      'このバージョンではシステム通知は利用できません。リマインダーはアプリ内に記録されます。';

  @override
  String get settingsSyncLead =>
      'アプリが変更を送受信するタイミングを決めます。どれを選んでも、変更は送信できるまで端末に保持され、失われることはありません。';

  @override
  String get settingsSyncWhen => '同期するタイミング';

  @override
  String get settingsSyncWifiOnly => 'Wi-Fiでのみ同期';

  @override
  String get settingsSyncWifiOnlySub => 'モバイルデータ通信では、すべての変更を保持してWi-Fiを待ちます。';

  @override
  String get settingsSyncLowData => 'モバイルデータを節約';

  @override
  String get settingsSyncLowDataSub => 'テキストはすぐに送信し、写真や大きなファイルはWi-Fiを待ちます。';

  @override
  String get settingsSyncPause => '1時間一時停止';

  @override
  String get settingsSyncPauseHint => 'しばらく静かにしたいとき（通話中など）に。変更は保持されます。';

  @override
  String get settingsSyncPausedTitle => '同期は一時停止中です';

  @override
  String get settingsSyncPausedSub => '変更は端末に保持され、再開時に送信されます。';

  @override
  String get settingsSyncResume => '今すぐ再開';

  @override
  String get settingsSyncRules => '適用中のルール';

  @override
  String get settingsSyncNetWifi => 'Wi-Fi';

  @override
  String get settingsSyncNetCellular => 'モバイルデータ';

  @override
  String get settingsSyncNetNone => '接続なし';

  @override
  String get settingsSyncRuleWifi => 'すべてをすぐに送受信します。';

  @override
  String get settingsSyncRuleCellularNormal => '通常どおり送受信します（モバイルデータを使用）。';

  @override
  String get settingsSyncRuleCellularLow =>
      'データ節約: テキストはすぐに送信し、写真や大きなファイルはWi-Fiを待ちます。';

  @override
  String get settingsSyncRuleCellularWifiOnly =>
      'Wi-Fiのみがオン: すべての変更を保持してWi-Fiを待ちます。';

  @override
  String get settingsSyncRuleNone => '端末に保持し、接続されたら自動的に送信します。';

  @override
  String get settingsSyncRelated => '関連';

  @override
  String get settingsSyncCenter => '同期センター';

  @override
  String get settingsCalTitle => 'カレンダー設定';

  @override
  String get settingsCalNewEvents => '新しい予定';

  @override
  String get settingsCalDuration => '既定の長さ';

  @override
  String get settingsCalDurationHint => '終了時刻を選ばずに予定をすばやく作成するときに使われます。';

  @override
  String get settingsCalWork => '勤務時間';

  @override
  String get settingsCalWorkHint => '日表示と週表示でこの時間帯に色を付けます。';

  @override
  String get settingsCalWorkFrom => '開始';

  @override
  String get settingsCalWorkTo => '終了';

  @override
  String get settingsCalWorkStartEarlier => '開始を30分早める';

  @override
  String get settingsCalWorkStartLater => '開始を30分遅らせる';

  @override
  String get settingsCalWorkEndEarlier => '終了を30分早める';

  @override
  String get settingsCalWorkEndLater => '終了を30分遅らせる';

  @override
  String get settingsCalDisplay => '表示';

  @override
  String get settingsCalWeekNum => '週番号を表示';

  @override
  String get settingsCalWeekNumHint => '月カレンダーの左にISO週番号の列を追加します。';

  @override
  String get settingsStorageTitle => '端末のストレージ';

  @override
  String get settingsStorageTotal => 'この端末のデータベース';

  @override
  String get settingsStorageKinds => 'データの種類';

  @override
  String get settingsStorageNotes => 'ノート';

  @override
  String get settingsStorageTrashed => 'ゴミ箱のノート';

  @override
  String get settingsStorageEvents => '予定';

  @override
  String get settingsStorageTasks => 'タスク';

  @override
  String get settingsStoragePending => '未同期の変更';

  @override
  String get settingsStorageNoCache =>
      'このバージョンには写真、添付ファイル、キャッシュがまだないため、削除するものはありません。';

  @override
  String get settingsStorageError => 'ストレージ使用量を読み取れませんでした。後でもう一度お試しください。';

  @override
  String get settingsStorageRetry => '再試行';

  @override
  String get settingsAccountTitle => 'アカウントとサインイン';

  @override
  String get settingsAccountSignedOut => 'サインインしていません。';

  @override
  String get settingsAccountViaGoogle => 'Googleでサインイン中';

  @override
  String get settingsAccountViaApple => 'Appleでサインイン中';

  @override
  String get settingsAccountLocal => 'この端末のアカウント';

  @override
  String get settingsAccountNoPassword =>
      'GoogleまたはAppleでサインインしているため、変更できる別のパスワードはありません。';

  @override
  String get settingsRegionTitle => '言語と地域';

  @override
  String get settingsRegionLanguage => '表示言語';

  @override
  String get settingsRegionFirstDay => '週の開始日';

  @override
  String get settingsRegionAuto => '言語に合わせる';

  @override
  String get settingsRegionMonday => '月曜日';

  @override
  String get settingsRegionSunday => '日曜日';

  @override
  String get settingsRegionSaturday => '土曜日';

  @override
  String get settingsRegionTimeFormat => '時刻の形式';

  @override
  String get settingsRegionTime24 => '24時間';

  @override
  String get settingsRegionTime12 => '12時間';

  @override
  String get settingsRegionExample => '例:';

  @override
  String get settingsRegionNote =>
      'すべてのカレンダー画面（月・週・日）に適用されます。予定は元のタイムゾーンで保存され、この設定を変えても予定の時刻は変わりません。';

  @override
  String get settingsLockTitle => 'アプリロック';

  @override
  String get settingsLockSwitch => 'アプリロック';

  @override
  String get settingsLockSwitchSub => 'アプリを開くときにFace ID、指紋、または端末のパスコードを求めます。';

  @override
  String get settingsLockWhen => '再ロックまでの時間';

  @override
  String get settingsLockAuthFailed => '認証に失敗しました。アプリロックは変更されていません。';

  @override
  String get settingsLockUnavailable => 'このバージョンではアプリロックは利用できません。';

  @override
  String get settingsLockLimitsTitle => '制限を知っておきましょう';

  @override
  String get settingsAppearanceTitle => '外観';

  @override
  String get settingsAppearanceLead =>
      'カードをタップするとすぐに変更されます。選択はアプリを再起動しても保持されます。';

  @override
  String get settingsAppearanceOffline => 'オフライン — 外観の変更はすぐに反映されます';

  @override
  String get settingsStatusTitle => '情報は色だけで伝えません';

  @override
  String get settingsStatusSynced => '同期済み';

  @override
  String get settingsStatusOffline => 'オフライン';

  @override
  String get settingsStatusError => '同期エラー';

  @override
  String get settingsStatusSyncing => '同期中';

  @override
  String get settingsStatusNote =>
      'ライトとダークの両方でテキストのコントラスト比 4.5:1 以上を満たします。状態には常にアイコンと文字が付きます。';

  @override
  String get settingsSystemLanguage => '端末の言語に合わせる';

  @override
  String get settingsReachTitle => '親指の届く範囲';

  @override
  String get settingsReachHandHead => '1 · どちらの手で持ちますか？';

  @override
  String get settingsReachHandLead =>
      'いつもどおりに持ち、親指だけを使ってください。手を変えると最初から測り直します。';

  @override
  String get settingsReachRight => '右手';

  @override
  String get settingsReachLeft => '左手';

  @override
  String get settingsReachTapHead => '2 · いちばん遠い点をタップ';

  @override
  String get settingsReachCanvasLabel => 'いちばん遠い点をタップするための、実寸比のスマートフォン枠';

  @override
  String get settingsReachUndo => '最後のタップを取り消す';

  @override
  String get settingsReachRedo => 'やり直す';

  @override
  String get settingsReachSave => '完了して結果を保存';

  @override
  String get settingsReachSample => '測りたくない場合は平均的な手のサイズを使う';

  @override
  String get settingsReachPrivacy => '結果はこの端末にのみ保存され、送信も他の端末への同期もされません。';

  @override
  String get settingsReachHintTitle => '結果を見るには3か所以上タップしてください';

  @override
  String get settingsReachHintText => '端の近く、中央、上の方など、いろいろな方向をタップしてください。';

  @override
  String get settingsReachResultHead => '3 · 結果';

  @override
  String get settingsReachSavedHint => '保存した結果を使用中です。もう一度タップすると測り直します。';

  @override
  String get settingsReachZoneHead => 'アプリの主な操作部';

  @override
  String get settingsReachToolbar => 'ツールバー';

  @override
  String get settingsReachFab => '＋ボタン';

  @override
  String get settingsReachNav => 'ナビゲーションバー';

  @override
  String get settingsReachStudio => 'スタジオで微調整';

  @override
  String get settingsReachReset => '既定を使う（測定結果を削除）';

  @override
  String get editSimImeTitle => 'ベトナム語と日本語の入力を試す';

  @override
  String get editSimImeOffline => 'オフライン — 入力はオンラインのときと同じように動作します';

  @override
  String get editSimImeLead =>
      'キーボードでTelex/VNIまたは日本語を有効にし、欄をタップしていつもどおり入力してください。変換中の文字には下線が付き、下のログに入力方式による変更が記録されます。';

  @override
  String get editSimImeFieldLabel => '入力テスト欄';

  @override
  String get editSimImeHint => 'ここに入力して試す';

  @override
  String get editSimImeViewerOnly => '閲覧のみの権限のため、この欄ではキーボードが開きません（ノートと同じです）。';

  @override
  String get editSimImeInsert => 'Linhが前に割り込んで入力';

  @override
  String get editSimImeInsertText => 'Linh: ';

  @override
  String get editSimImeClear => 'ログを消去';

  @override
  String get editSimImeLogHead => '入力方式のログ';

  @override
  String get editSimImeLogEmpty => 'まだイベントはありません。入力して確認してください。';

  @override
  String get editSimImeDone => '変換が完了し、文字が確定しました';

  @override
  String get editSimImeDeferred => 'Linhの編集は変換中の範囲に触れるため保留されました';

  @override
  String get editSimImeApplied => 'Linhが前に文字を挿入しました。変換中の範囲は変わりません';

  @override
  String get editSimImeNote =>
      'チームメイトが変換中の部分の直前または直後を編集しても、下線部分は位置が変わらず、切れたり挿入と混ざったりしません。変換中は、アプリは自動整形、自動保存、元に戻す操作の分割を行いません。';

  @override
  String get editSimMergeTitle => 'オフライン編集とマージを試す';

  @override
  String get editSimMergeOffline => 'オフライン — 変更は端末に保存され、オンラインになるとマージされます';

  @override
  String get editSimMergeLead =>
      'シナリオを選んでください: あなたとLinhがオフライン中に同じノートを編集し、再接続するとアプリがブロックごとにマージします。どちらの文字も失われません。';

  @override
  String get editSimMergeBaseHead => 'オフラインになったときの元の内容';

  @override
  String get editSimMergeScenarioDiff => '異なる2つのブロックを編集';

  @override
  String get editSimMergeScenarioSame => '同じブロックを編集';

  @override
  String get editSimMergeMineHead => 'あなたの端末';

  @override
  String get editSimMergeTheirsHead => 'Linhの端末';

  @override
  String get editSimMergeQueue => 'キュー: マージ待ちの変更が1件';

  @override
  String get editSimMergeOnline => 'オンライン — マージ';

  @override
  String get editSimMergeConflictHead => '両方が同じ箇所を編集しました';

  @override
  String get editSimMergeConflictText =>
      'このブロックで残す版を選んでください。「両方残す」を選ぶと何も失われません。';

  @override
  String get editSimMergeKeepMine => '自分の版を残す';

  @override
  String get editSimMergeKeepTheirs => 'Linhの版を残す';

  @override
  String get editSimMergeKeepBoth => '両方残す';

  @override
  String get editSimMergeApply => 'マージを完了';

  @override
  String get editSimMergedHead => 'マージ済みの版 — 失われた文字はありません';

  @override
  String get editSimMergeAgain => '最初からやり直す';

  @override
  String get editSimMergeIdle => '上のシナリオを選んで開始してください。';

  @override
  String get editSimBlockMine => 'あなたの';

  @override
  String get editSimBlockTheirs => 'Linhの';

  @override
  String settingsTextSourceSystem(int p) {
    return '端末の文字サイズに従っています（$p%）。';
  }

  @override
  String settingsTextSourceCustom(int p) {
    return '独自のサイズで、端末の文字サイズを上書きしています（端末は$p%）。';
  }

  @override
  String get settingsUsageOn => 'オン';

  @override
  String get settingsUsageOff => 'オフ';

  @override
  String settingsUsageHistoryLine(String when, String share, String crash) {
    return '$when · 共有 $share · クラッシュ報告 $crash';
  }

  @override
  String settingsCalMinutes(int m) {
    return '$m分';
  }

  @override
  String settingsCalHours(int h) {
    return '$h時間';
  }

  @override
  String settingsCalHoursMinutes(int h, int m) {
    return '$h時間$m分';
  }

  @override
  String get settingsLockLimit1 => 'この端末でアプリを隠すだけで、データは暗号化されません。';

  @override
  String get settingsLockLimit2 => 'スマートフォンの画面ロックの代わりにはなりません。両方を使ってください。';

  @override
  String get settingsLockLimit3 => '設定は端末ごとに独立しており、他の端末には影響しません。';

  @override
  String get settingsLockLimit4 => 'アプリスイッチャーでは内容が隠されます。';

  @override
  String settingsReachReach(int dp, String cm) {
    return 'あなたの届く範囲: 約$dp dp（≈ $cm cm）';
  }

  @override
  String get settingsReachZoneGreen => '緑（簡単）';

  @override
  String get settingsReachZoneYellow => '黄（やや伸ばす）';

  @override
  String get settingsReachZoneRed => '赤（難しい）';

  @override
  String editSimImeComposing(int a, int b) {
    return '変換中 [$a–$b]';
  }

  @override
  String get editSimMergedAutoNone => '自動マージは不要です。';

  @override
  String editSimMergedAuto(int n) {
    return '片方だけが編集した$nブロックを自動で統合しました。';
  }

  @override
  String settingsAboutReport(
    String name,
    String label,
    String build,
    String platform,
  ) {
    return '$name $label\nビルド: $build\nプラットフォーム: $platform';
  }

  @override
  String get settingsMoreOfflineTitle => 'ネットワークなしで使う';

  @override
  String get settingsMoreOfflineLead =>
      '同期中、参加しているすべてのワークスペースのノート、予定、タスクがこの端末にダウンロードされます。ダウンロード済みの内容はオフラインでも閲覧・編集でき、再接続すると変更が送信されます。';

  @override
  String get settingsMoreOfflineWait => 'オフライン — ダウンロードはオンラインになるまで待機します。';

  @override
  String get settingsMoreOfflineStorage => 'ダウンロード済みのデータを見る';

  @override
  String get settingsMoreOfflineStorageSub => '端末内のストレージとレコード数';

  @override
  String get settingsMoreLayoutTitle => 'レイアウトと画面の回転';

  @override
  String get settingsMoreLayoutLead =>
      'アプリはデバイスの種類ではなく、ウィンドウの幅（dp）に応じてレイアウトを切り替えます。';

  @override
  String get settingsMoreLayoutNow => '現在の実際のウィンドウ';

  @override
  String get settingsMoreLayoutSizesHead => '3つのレイアウトサイズ';

  @override
  String get settingsMoreRotateHead => '画面を回転しても作業内容は失われません';

  @override
  String get settingsMoreDemoField => '入力してから回転してみる';

  @override
  String get settingsMoreDemoDialog => 'ダイアログを開く';

  @override
  String get settingsMoreDemoDialogTitle => 'テスト用ダイアログ';

  @override
  String get settingsMoreDemoDialogText => 'このダイアログは画面を回転してもそのまま残ります。';

  @override
  String get settingsMoreClose => '閉じる';

  @override
  String get settingsMoreNavHead => 'ナビゲーションバー';

  @override
  String get settingsMoreNavLead => '下部バー（タブレットでは側面バー）に表示する項目を3つか4つ選びます。';

  @override
  String get settingsMoreNavHint => '4つにすると、ノート、カレンダー、設定に加えて通知が表示されます。';

  @override
  String get settingsMoreScopesTitle => '設定の範囲';

  @override
  String get settingsMoreScopesLead =>
      '各設定は1つの範囲でのみ有効です: アカウント、この端末、またはワークスペース。';

  @override
  String get settingsMoreScopesOffline =>
      'オフライン — 「この端末」の設定は変更できます。「アカウント」と「ワークスペース」の設定はオンラインになると同期されます。';

  @override
  String get settingsMoreChangedHead => '既定から変更された設定';

  @override
  String get settingsMoreChangedNone => '既定から変更された設定はありません';

  @override
  String get settingsMoreChangedNoneSub => '既定値はほとんどの人に合うように選ばれています。';

  @override
  String get settingsMoreResetDevice => '「この端末」の設定をリセット';

  @override
  String get settingsMorePrecedence =>
      'ワークスペースのルールとあなたの設定が競合する場合（デイリーノートなど）は、ワークスペースのルールが優先され、その旨が表示されます。';

  @override
  String settingsMoreMonths(int n) {
    return '$nか月';
  }

  @override
  String get settingsMoreRangeCompact => '600dp未満';

  @override
  String get settingsMoreRangeMedium => '600–839dp';

  @override
  String get settingsMoreRangeExpanded => '≥ 840dp';

  @override
  String get settingsMoreRotatePoint1 => '開いているダイアログは回転後もそのまま残ります。';

  @override
  String get settingsMoreRotatePoint2 => 'カーソルの位置と入力中の文字は保持されます。';

  @override
  String get settingsMoreRotatePoint3 =>
      'ベトナム語・日本語の入力方式で変換中の文字は、失われたり重複したりしません。';

  @override
  String get settingsMoreRotatePoint4 =>
      'スクロール位置は保持されます。端末の回転ロックがオンの場合、アプリはOSに従います。';

  @override
  String settingsMoreNavChoice(int n) {
    return '$n項目';
  }

  @override
  String get settingsMoreScopeAccount => 'あなたのアカウント';

  @override
  String get settingsMoreScopeDevice => 'この端末';

  @override
  String get settingsMoreScopeWorkspaceOpen => '開いているワークスペース';

  @override
  String settingsMoreScopeWorkspaceNamed(String name) {
    return 'ワークスペース: $name';
  }

  @override
  String get settingsMoreScopeSubAccount => 'すべての端末であなたに追従';

  @override
  String get settingsMoreScopeSubDevice => '手元の端末のみ';

  @override
  String get settingsMoreScopeSubWorkspace => 'このワークスペースの全メンバー向け';

  @override
  String get settingsMoreLabelLanguage => '言語';

  @override
  String get settingsMoreLabelDarkTheme => 'ダークテーマ';

  @override
  String get settingsMoreLabelTrashDays => 'ゴミ箱の保持（日数）';

  @override
  String get settingsMoreLabelNavItems => 'ナビゲーション項目数';

  @override
  String get settingsMoreLabelOfflineMonths => '事前読み込みする月数';

  @override
  String get settingsMoreLabelOfflineWorkspaces => '事前読み込みするワークスペース';

  @override
  String get settingsMoreOn => 'オン';

  @override
  String get settingsMoreOff => 'オフ';

  @override
  String get settingsCatGroupAccountTitle => 'アカウント';

  @override
  String get settingsCatGroupAccountDesc => 'プロフィール、サインイン、セキュリティ';

  @override
  String get settingsCatItemProfileTitle => 'プロフィール';

  @override
  String get settingsCatItemProfileDesc => '名前、アバター、言語';

  @override
  String get settingsCatItemAccountTitle => 'アカウントとサインイン';

  @override
  String get settingsCatItemAccountDesc => '連携済みのサインイン、アカウントのセキュリティ';

  @override
  String get settingsCatItemApplockTitle => 'アプリロック';

  @override
  String get settingsCatItemApplockDesc => 'アプリを開くときに認証を求める';

  @override
  String get settingsCatItemDevicesTitle => 'サインイン済みの端末';

  @override
  String get settingsCatItemDevicesDesc => 'リモートサインアウト、見覚えのない端末';

  @override
  String get settingsCatItemSecurityTitle => 'セキュリティ';

  @override
  String get settingsCatItemSecurityDesc => 'アプリロック、新しい端末でのサインイン';

  @override
  String get settingsCatGroupWsTitle => 'ワークスペース';

  @override
  String get settingsCatGroupWsDesc => '管理、メンバー、ロール、データのエクスポート';

  @override
  String get settingsCatItemWsSettingsTitle => 'ワークスペースの設定';

  @override
  String get settingsCatItemWsSettingsDesc => '名前、色、オーナー権限の移譲';

  @override
  String get settingsCatItemMembersTitle => 'メンバー';

  @override
  String get settingsCatItemImportTitle => 'ノートを読み込む';

  @override
  String get settingsCatItemImportDesc => 'Markdownまたは書き出したJSONから';

  @override
  String get importTitle => 'ノートを読み込む';

  @override
  String get importLead =>
      'アプリが書き出したzip、Markdown（.md）ファイル、またはdu-lieu.jsonを選んでください。読み込んだノートは新規作成され、既存のノートは上書きされません。';

  @override
  String get importPick => 'ファイルを選ぶ';

  @override
  String get importViewOnly => '閲覧のみの権限のため、ノートを読み込めません。';

  @override
  String importCount(int count) {
    return '$count件のノートを読み込みます';
  }

  @override
  String importMore(int count) {
    return 'ほか$count件';
  }

  @override
  String get importSkipHead => '読み込まれないもの';

  @override
  String importSkipTrashed(int count) {
    return 'ゴミ箱のノート $count件';
  }

  @override
  String importSkipLocked(int count) {
    return 'ロックされたノート $count件（内容は含まれていません）';
  }

  @override
  String importSkipTooLarge(int count) {
    return '大きすぎるノート $count件（900KB超）';
  }

  @override
  String importSkipBlocks(int count) {
    return '読み取れないブロック $count件';
  }

  @override
  String importSkipImages(int count) {
    return '画像 $count件';
  }

  @override
  String importAlso(int events, int tasks, int templates) {
    return '予定$events件、タスク$tasks件、テンプレート$templates件も読み込みます';
  }

  @override
  String get importConfirmItems => '読み込む';

  @override
  String get importErrTooManyItems => '予定、タスク、テンプレートが多すぎるため読み込めません。';

  @override
  String importNewFolders(int count) {
    return '新しいフォルダーを$count件作成します';
  }

  @override
  String get importCancel => 'キャンセル';

  @override
  String importConfirm(int count) {
    return '$count件を読み込む';
  }

  @override
  String importSkipItems(int count) {
    return '使用できない予定・タスク・テンプレート $count件';
  }

  @override
  String importDoneItems(int notes, int events, int tasks, int templates) {
    return 'ノート$notes件、予定$events件、タスク$tasks件、テンプレート$templates件を読み込みました';
  }

  @override
  String importDone(int count) {
    return '$count件のノートを読み込みました';
  }

  @override
  String get importUndo => '元に戻す';

  @override
  String get importUndoneAll => '読み込みを取り消しました。読み込んだものはすべて削除しました。元のファイルは残っています。';

  @override
  String importUndoneTrash(int count) {
    return '読み込みを取り消しました。$count件のノートをゴミ箱に移し、残りは削除しました。';
  }

  @override
  String get importErrTooLarge => 'ファイルが大きすぎるため読み込めません（最大50MB、zipは解凍後100MBまで）。';

  @override
  String importErrTooMany(int max) {
    return 'ファイルのノートが$max件を超えるため読み込めません。ファイルを分割してください。';
  }

  @override
  String get importErrType => '読み込めるのは .zip、.md、.markdown、.json ファイルのみです。';

  @override
  String get importErrBroken =>
      'このファイルを読み取れません（破損しているか、このアプリの書き出しではありません）。何も作成されていません。';

  @override
  String get importErrEncrypted => 'パスワード付きのzipは読み取れません。何も作成されていません。';

  @override
  String get importErrEmpty => '読み込めるノートがありません。';

  @override
  String get importErrFailed => '読み込めませんでした。何も作成されていません。もう一度お試しください。';

  @override
  String get settingsCatItemExportTitle => 'データをエクスポート';

  @override
  String get settingsCatItemExportDesc => 'オーナーのみ';

  @override
  String get settingsCatItemWsLeaveTitle => 'ワークスペースから退出';

  @override
  String get settingsCatItemWsDeleteTitle => 'ワークスペースを削除';

  @override
  String get settingsCatGroupNotifTitle => '通知';

  @override
  String get settingsCatGroupNotifDesc => '種類別、リマインダー';

  @override
  String get settingsCatItemNotifTitle => '通知';

  @override
  String get settingsCatItemNotifDesc => '種類別、リマインダー';

  @override
  String get settingsCatGroupLookTitle => '外観と言語';

  @override
  String get settingsCatGroupLookDesc => '言語、ライト/ダーク、文字サイズ、日付と時刻の形式';

  @override
  String get settingsCatItemLangTitle => '言語';

  @override
  String get settingsCatItemThemeTitle => '外観';

  @override
  String get settingsCatItemTextTitle => '文字サイズとアクセシビリティ';

  @override
  String get settingsCatItemNotesTitle => 'ノート';

  @override
  String get settingsCatItemNotesDesc => 'エディタの文字サイズ、チェックリスト、スペルチェック';

  @override
  String get settingsCatItemGesturesTitle => 'ジェスチャーとフィードバック';

  @override
  String get settingsCatItemGesturesDesc => 'スワイプ、長押し、触覚、サウンド';

  @override
  String get settingsCatItemShortcutsTitle => 'iPadのショートカット';

  @override
  String get settingsCatItemShortcutsDesc => '外付けキーボード用';

  @override
  String get settingsCatItemStudioTitle => '外観スタジオ';

  @override
  String get settingsCatItemStudioDesc => 'アクセントカラー、密度、角の丸み、タップ領域';

  @override
  String get settingsCatItemReachTitle => '親指の届く範囲';

  @override
  String get settingsCatItemReachDesc => '手を測って、届く範囲にボタンを配置';

  @override
  String get settingsCatItemQuickTitle => 'クイック設定';

  @override
  String get settingsCatItemQuickDesc => 'よく使う項目をすばやく切り替え';

  @override
  String get settingsCatItemSetupTitle => '初回セットアップ';

  @override
  String get settingsCatItemSetupDesc => '言語、外観、文字サイズ';

  @override
  String get settingsCatItemRegionTitle => '言語と地域';

  @override
  String get settingsCatItemLayoutTitle => 'レイアウトと画面の回転';

  @override
  String get settingsCatItemLayoutDesc => 'ウィンドウサイズ、ナビゲーション項目の数（3または4）';

  @override
  String get settingsCatItemScopesTitle => '設定の範囲';

  @override
  String get settingsCatItemScopesDesc => 'アカウント、この端末、またはワークスペース';

  @override
  String get settingsCatGroupCalendarTitle => 'カレンダー';

  @override
  String get settingsCatGroupCalendarDesc => '表示形式、長さ、リマインダー';

  @override
  String get settingsCatItemCalTitle => 'カレンダー設定';

  @override
  String get settingsCatItemCalDesc => '表示形式、長さ、リマインダー、勤務時間';

  @override
  String get settingsCatItemGcalTitle => 'Googleカレンダー';

  @override
  String get settingsCatItemGcalDesc => '自分だけが見られます';

  @override
  String get settingsCatGroupDataTitle => 'データとオフライン';

  @override
  String get settingsCatGroupDataDesc => 'ストレージ、オフライン利用、Wi-Fiのみ、同期状況';

  @override
  String get settingsCatItemStorageTitle => '端末のストレージ';

  @override
  String get settingsCatItemStorageDesc => 'この端末に保存されたデータ';

  @override
  String get settingsCatItemOfflineTitle => 'オフライン利用';

  @override
  String get settingsCatItemOfflineDesc => 'この端末で使えるデータ';

  @override
  String get settingsCatItemSyncTitle => '同期とデータ節約';

  @override
  String get settingsCatItemSyncDesc => 'Wi-Fiのみ、モバイルデータの節約';

  @override
  String get settingsCatItemOfflineActionsTitle => '接続は必要？';

  @override
  String get settingsCatItemOfflineActionsDesc => 'オフラインでできる操作';

  @override
  String get settingsCatItemLogTitle => '設定ログ';

  @override
  String get settingsCatItemLogDesc => '何がいつ変わったか、元に戻す';

  @override
  String get settingsCatItemSyncStatusTitle => '同期状況';

  @override
  String get settingsCatItemSyncStatusDesc => 'キュー、競合';

  @override
  String get settingsCatGroupPlanTitle => 'プラン';

  @override
  String get settingsCatGroupPlanDesc => '現在のプラン、上限、アップグレード、復元';

  @override
  String get settingsCatItemPlanTitle => 'プラン';

  @override
  String get settingsCatItemPlanDesc => '無料';

  @override
  String get settingsCatGroupPrivacyTitle => 'プライバシー';

  @override
  String get settingsCatGroupPrivacyDesc => '分析への同意、ポリシー、紹介の再表示';

  @override
  String get settingsCatItemPrivacyTitle => 'プライバシー';

  @override
  String get settingsCatItemPrivacyDesc => '利用データの共有、クラッシュ報告、ポリシー';

  @override
  String get settingsCatItemUsageTitle => '利用データを共有';

  @override
  String get settingsCatItemLegalTitle => 'ポリシーと利用規約';

  @override
  String get settingsCatGroupHelpTitle => 'サポート';

  @override
  String get settingsCatGroupHelpDesc => 'ヘルプ、アプリのバージョン、利用規約、新機能';

  @override
  String get settingsCatItemHelpTitle => 'ヘルプ';

  @override
  String get settingsCatItemHelpDesc => 'よくある質問';

  @override
  String get settingsCatItemImeLabTitle => 'ベトナム語と日本語の入力を試す';

  @override
  String get settingsCatItemImeLabDesc => 'ノート作成時の入力方式をテスト';

  @override
  String get settingsCatItemMergeLabTitle => 'オフライン編集とマージを試す';

  @override
  String get settingsCatItemMergeLabDesc => '2人がオフライン中に編集し、オンラインでマージ';

  @override
  String get settingsCatItemDayDoneTitle => 'タスクの完了を試す';

  @override
  String get settingsCatItemDayDoneDesc => 'カレンダーとノートでチェックすると、もう一方もすぐに反映';

  @override
  String get settingsCatItemAboutTitle => 'アプリについてとバージョン';

  @override
  String get settingsCatItemWhatsnewTitle => '新機能';

  @override
  String get settingsCatItemWhatsnewDesc => 'リリースノート';

  @override
  String get settingsCatItemReportTitle => '不正なコンテンツを報告';

  @override
  String get settingsMoreValueSystem => '端末に合わせる';

  @override
  String get settingsM2LogTitle => '設定ログ';

  @override
  String get settingsM2LogOffline =>
      'オフライン — 「この端末」の設定は元に戻せます。「アカウント」と「ワークスペース」の変更はオンラインになると同期されます';

  @override
  String get settingsM2LogEmptyTitle => '変更はまだありません';

  @override
  String get settingsM2LogEmptyText =>
      '設定を変更すると、ここに表示されます。何が、いつ、どの値から変わったかを確認でき、元に戻せます。';

  @override
  String get settingsM2LogLead => 'これまでの設定変更を新しい順に表示します。行をタップすると、その時点に戻ります。';

  @override
  String get settingsM2LogPrivacy =>
      'ログに保存されるのは、設定名、時刻、安全な設定の旧値と新値のみです。ノートの内容は含まれません。';

  @override
  String get settingsM2LogHidden => '値は記録されていません';

  @override
  String get settingsM2LogRevert => 'この時点に戻す';

  @override
  String get settingsM2LogRevertNo => 'この行は値を保存していないため、元に戻せません';

  @override
  String get settingsM2LogRevertNet => 'この設定を元に戻すにはネットワーク接続が必要です';

  @override
  String get settingsM2LogClose => '閉じる';

  @override
  String get settingsM2LogReset => '既定に戻す';

  @override
  String get settingsM2LogResetSub => '2段階の確認があり、直後なら元に戻せます。データには手を付けません。';

  @override
  String get settingsM2LogResetNot => 'リセットされないもの';

  @override
  String get settingsM2LogResetContinue => '続ける';

  @override
  String get settingsM2LogResetStep2 => '最後のステップです。リセット後も、下のボタンですぐに元に戻せます。';

  @override
  String get settingsM2LogResetNow => '今すぐリセット';

  @override
  String get settingsM2Cancel => 'キャンセル';

  @override
  String get settingsM2LogResetDone => 'すべての設定を既定に戻しました';

  @override
  String get settingsM2Undo => '元に戻す';

  @override
  String get settingsM2QuickTitle => 'クイック設定';

  @override
  String get settingsM2QuickLead =>
      'タップで切り替え · タイルを長押しで詳細ページを開く。色付きの点 = 既定と異なる。この端末のみに適用されます。';

  @override
  String get settingsM2QuickProposal => '提案 CS-14 — G1（GQ-33）でオーナーの承認待ち';

  @override
  String get settingsM2QuickReset => '既定に戻す';

  @override
  String get settingsM2QuickTheme => 'ダークテーマ';

  @override
  String get settingsM2QuickLowData => 'データ節約';

  @override
  String get settingsM2QuickBigText => '大きい文字';

  @override
  String get settingsM2QuickHaptics => '触覚フィードバック';

  @override
  String get settingsM2On => 'オン';

  @override
  String get settingsM2Off => 'オフ';

  @override
  String get settingsM2QuickBigTextOn => 'オン · 130%';

  @override
  String get settingsM2QuickBigTextOff => 'システムに合わせる';

  @override
  String get settingsM2QuickDetail => '詳細ページを開く';

  @override
  String get settingsM2QuickChanged => '既定と異なる';

  @override
  String get settingsM2SetupTitle => '初回セットアップ';

  @override
  String get setupOfferTitle => 'かんたん設定';

  @override
  String get setupOfferText =>
      '言語・テーマ・文字サイズを3つの簡単なステップで選べます。あとから設定でいつでも変更できます。';

  @override
  String get setupOfferStart => '今すぐ設定';

  @override
  String get setupOfferLater => 'あとで';

  @override
  String get settingsM2SetupProposal => '提案 CS-14 — G1（GQ-33）でオーナーの承認待ち';

  @override
  String get settingsM2SetupSkipAll => 'すべてスキップ';

  @override
  String get settingsM2SetupSkipStep => 'このステップをスキップ';

  @override
  String get settingsM2SetupBack => '戻る';

  @override
  String get settingsM2SetupNext => '続ける';

  @override
  String get settingsM2SetupFinish => '概要を見る';

  @override
  String get settingsM2SetupDone => '完了';

  @override
  String get settingsM2SetupRestart => '最初からやり直す';

  @override
  String get settingsM2SetupSummaryTitle => '準備が整いました';

  @override
  String get settingsM2SetupSummaryText => '設定からいつでも変更できます。';

  @override
  String get settingsM2ThemeSystem => 'システムに合わせる';

  @override
  String get settingsM2ThemeLight => 'ライト';

  @override
  String get settingsM2ThemeDark => 'ダーク';

  @override
  String get settingsM2TextSystem => 'システムに合わせる';

  @override
  String get settingsM2StudioTitle => '外観スタジオ';

  @override
  String get settingsM2StudioOffline =>
      'オフライン — アクセントカラーはオンラインになると他の端末に同期されます。それ以外はこの端末のみなので変更できます';

  @override
  String get settingsM2StudioPreview => 'ライブプレビュー';

  @override
  String get settingsM2StudioPreviewTitle => '第4四半期の計画会議';

  @override
  String get settingsM2StudioPreviewText => '目標: 12/15までにベータ版をリリース。';

  @override
  String get settingsM2StudioPresets => 'プリセットテーマ';

  @override
  String get settingsM2StudioPresetsHint =>
      'ワンタップでアクセントカラー、密度、角の丸みをまとめて変更します。気に入らなければ元に戻せます。';

  @override
  String get settingsM2StudioAccent => 'アクセントカラー';

  @override
  String get settingsM2StudioAccentDefault => '既定';

  @override
  String get settingsM2StudioAccentNote => 'アプリのパレットからのみ選べます。任意の色は入力できません。';

  @override
  String get settingsM2StudioDensity => '密度';

  @override
  String get settingsM2StudioRadius => '角の丸み';

  @override
  String get settingsM2StudioTouch => '最小タップ領域';

  @override
  String get settingsM2StudioHand => '片手操作';

  @override
  String get settingsM2StudioLeftHand => '利き手 — ＋ボタンを同じ側に配置';

  @override
  String get settingsM2StudioLeftHandHint => '左利きの場合はオンにしてください。';

  @override
  String get settingsM2StudioScope =>
      'アクセントカラーはアカウントに従い、それ以外はこの端末のみです。すべての変更は設定ログに記録されます。';

  @override
  String get settingsM2StudioApplyNote =>
      '現在はプレビューのみです。アプリ全体への適用は次のステップで行われます。';

  @override
  String get settingsM2StudioReset => 'スタジオをリセット';

  @override
  String get settingsSecDevicesTitle => 'サインイン済みの端末';

  @override
  String get settingsSecDevicesLead =>
      'あなたのアカウントにサインインしている端末です。見覚えのない端末は今すぐサインアウトしてください。アカウントの通知はその端末に送られなくなります。';

  @override
  String get settingsSecDevicesOffline =>
      'オフライン — 保存済みの一覧を表示中です。他の端末のサインアウトにはネットワーク接続が必要です。';

  @override
  String get settingsSecDevicesUnavailable => 'このバージョンでは端末の一覧は利用できません。';

  @override
  String get settingsSecDevicesFailed => '端末の一覧を読み込めませんでした。後でもう一度お試しください。';

  @override
  String get settingsSecDevicesRetry => '再試行';

  @override
  String get settingsSecThisDevice => 'この端末';

  @override
  String get settingsSecOtherDevices => '他の端末';

  @override
  String get settingsSecCurrentBadge => '使用中';

  @override
  String get settingsSecNoOthers => 'サインインしている他の端末はありません。';

  @override
  String get settingsSecNoOthersSub => 'あなたのアカウントはこの端末でのみ使用されています。';

  @override
  String get settingsSecSignOut => 'サインアウト';

  @override
  String get settingsSecSignOutAll => '他のすべての端末をサインアウト';

  @override
  String get settingsSecConfirmNo => 'キャンセル';

  @override
  String get settingsSecConfirmYes => 'サインアウト';

  @override
  String get settingsSecConfirmOneText =>
      'その端末は通知を受け取らなくなり、あなたのノートやカレンダーを開けなくなります。データはサーバー上で安全に保たれます。その端末で再度サインインすれば使えます。';

  @override
  String get settingsSecConfirmAllTitle => '他のすべての端末をサインアウトしますか？';

  @override
  String get settingsSecConfirmAllText =>
      '他のすべての端末がサインアウトされます。それらの端末の未同期の変更は送信できない場合があります。';

  @override
  String get settingsSecSignedOutOne => 'その端末をサインアウトしました。';

  @override
  String get settingsSecSignedOutAll => '他の端末をサインアウトしました。';

  @override
  String get settingsSecNeedsNetwork => '他の端末をサインアウトするにはネットワーク接続が必要です。';

  @override
  String get settingsSecSignOutFailed => 'サインアウトできませんでした。もう一度お試しください。';

  @override
  String get settingsSecWhyHead => 'リモートでサインアウトするとどうなるか';

  @override
  String get settingsSecPlaceNote => '場所はネットワークアドレスからの推定で、正確な位置ではありません。';

  @override
  String get settingsSecSecurityTitle => 'セキュリティ';

  @override
  String get settingsSecHeroOnTitle => 'アプリはロックされています';

  @override
  String get settingsSecHeroOnText => 'ロック解除済みのスマートフォンを持った人も、ノートを読むには認証が必要です。';

  @override
  String get settingsSecHeroOffTitle => 'アプリにロックはありません';

  @override
  String get settingsSecHeroOffText => 'ロック解除済みのスマートフォンを持った人は、アプリを開いてノートを読めます。';

  @override
  String get settingsSecLockUnavailable => 'このバージョンではアプリロックは利用できません。';

  @override
  String get settingsSecLockHead => 'アプリロック';

  @override
  String get settingsSecLockRow => 'アプリロック';

  @override
  String get settingsSecLockRowOn => 'オン';

  @override
  String get settingsSecLockRowOff => 'オフ';

  @override
  String get settingsSecLockWhen => '再ロックまでの時間';

  @override
  String get settingsSecLimits =>
      'ロックはこの端末でアプリを隠すだけです。データは暗号化されず、スマートフォンの画面ロックの代わりにもなりません。';

  @override
  String get settingsSecAccountHead => 'アカウント';

  @override
  String get settingsSecNewDeviceTitle => '新しい端末でのサインイン';

  @override
  String get settingsSecNewDeviceBadge => '常にオン';

  @override
  String get settingsSecNewDeviceText =>
      '一度もサインインしたことのない端末は、GoogleまたはAppleで確認する必要があります。端末の一覧に表示され、リモートでサインアウトできます。';

  @override
  String get settingsSecNewDeviceTextNoList =>
      '一度もサインインしたことのない端末は、GoogleまたはAppleで確認する必要があります。';

  @override
  String get settingsSecNewDeviceFixed => 'オフにできません — アカウントのセキュリティの土台です。';

  @override
  String get settingsSecDevicesRow => 'サインイン済みの端末';

  @override
  String get settingsSecDevicesRowSub => '見覚えのない端末を確認してサインアウト';

  @override
  String get settingsSecReportTitle => '不正なコンテンツを報告';

  @override
  String get settingsSecReportOffline => 'オフライン — 報告の送信にはネットワーク接続が必要です。';

  @override
  String get settingsSecReportUnavailable => 'このバージョンでは報告機能は利用できません。';

  @override
  String get settingsSecReportError =>
      '報告を送信できませんでした。入力した内容は残っています。もう一度お試しください。';

  @override
  String get settingsSecReportLead =>
      'どのコンテンツまたはユーザーが問題かをサポートに伝えてください。添付されるのはコンテンツIDとワークスペースIDのみで、タイトルや内容は含まれません。';

  @override
  String get settingsSecKindNote => 'ノート';

  @override
  String get settingsSecKindComment => 'コメント';

  @override
  String get settingsSecKindMember => 'メンバー';

  @override
  String get settingsSecCodeLabel => 'コンテンツID';

  @override
  String get settingsSecCodeHint => '報告するコンテンツのIDを貼り付け';

  @override
  String get settingsSecContextHead => '報告対象のコンテンツ';

  @override
  String get settingsSecReasonHead => '理由';

  @override
  String get settingsSecNoteLabel => '補足（任意、「その他」の場合は必須）';

  @override
  String get settingsSecNoteHint => '何が起きていますか？';

  @override
  String get settingsSecAnonymous => '報告された人には、誰が送ったかは伝わりません。';

  @override
  String get settingsSecSend => 'サポートに送信';

  @override
  String get settingsSecSending => 'サポートに送信中…';

  @override
  String get settingsSecDoneTitle => 'サポートに送信しました';

  @override
  String get settingsSecDoneText => '報告を受け付けました。サポートが確認して対応します。これ以上の操作は不要です。';

  @override
  String get settingsSecDoneCode => '報告ID';

  @override
  String get settingsSecAnother => '別の報告を送る';

  @override
  String get settingsM2LogResetKeep1 => 'ノート、予定、コメント、添付ファイル';

  @override
  String get settingsM2LogResetKeep2 => 'サインインアカウント、プロフィール、サインイン済みの端末';

  @override
  String get settingsM2LogResetKeep3 => 'メンバー、ロール、サブスクリプションプラン';

  @override
  String get settingsM2LogResetKeep4 => '通知の許可とOSの設定';

  @override
  String get settingsM2LogScopeDevice => 'この端末';

  @override
  String get settingsM2LogScopeAccount => 'アカウント';

  @override
  String get settingsM2LogScopeWorkspace => 'ワークスペース';

  @override
  String get settingsM2StepLanguage => '言語を選ぶ';

  @override
  String get settingsM2StepTheme => '外観を選ぶ';

  @override
  String get settingsM2StepTextSize => '文字サイズを選ぶ';

  @override
  String settingsM2SetupStepOf(int i, int n) {
    return 'ステップ $i/$n';
  }

  @override
  String get settingsM2PresetFocus => '集中';

  @override
  String get settingsM2PresetAiry => 'ゆったり';

  @override
  String get settingsM2PresetDefault => '既定';

  @override
  String settingsM2AccentName(int n) {
    return '色$n';
  }

  @override
  String get settingsM2DensityCompact => 'コンパクト';

  @override
  String get settingsM2DensityComfortable => '標準';

  @override
  String get settingsM2DensitySpacious => 'ゆったり';

  @override
  String get settingsM2CornersSharp => '角張った';

  @override
  String get settingsM2CornersSoft => 'やわらか';

  @override
  String get settingsM2CornersRound => '丸い';

  @override
  String settingsSecSignOutLabel(String name) {
    return '$nameをサインアウト';
  }

  @override
  String get settingsSecLastActiveNow => 'たった今使用';

  @override
  String settingsSecLastActiveMinutes(int n) {
    return '$n分前に使用';
  }

  @override
  String settingsSecLastActiveHours(int n) {
    return '$n時間前に使用';
  }

  @override
  String settingsSecLastActiveDays(int n) {
    return '$n日前に使用';
  }

  @override
  String get settingsSecPlatformApple => 'iPhone/iPad';

  @override
  String get settingsSecPlatformAndroid => 'Android';

  @override
  String get settingsSecPlatformWeb => 'ブラウザ';

  @override
  String settingsSecConfirmOneTitle(String name) {
    return '$nameをサインアウトしますか？';
  }

  @override
  String get settingsSecWhy1 => 'その端末はあなたのアカウントの通知を受け取らなくなります。';

  @override
  String get settingsSecWhy2 => 'その端末ではノートとカレンダーを開けなくなります。データはサーバー上で安全に保たれます。';

  @override
  String get settingsSecWhy3 => 'その端末の未同期の変更は送信できない場合があります。';

  @override
  String get settingsSecWhy4 => '誤ってサインアウトしても問題ありません。その端末で再度サインインしてください。';

  @override
  String get settingsSecReason1Title => 'スパムまたは広告';

  @override
  String get settingsSecReason1Desc => '詐欺リンク、繰り返される迷惑メッセージ';

  @override
  String get settingsSecReason2Title => '嫌がらせまたは中傷';

  @override
  String get settingsSecReason2Desc => '個人やグループへの脅迫・侮辱';

  @override
  String get settingsSecReason3Title => '不適切なコンテンツ';

  @override
  String get settingsSecReason3Desc => '暴力的・性的・有害な内容';

  @override
  String get settingsSecReason4Title => '個人情報の漏えい';

  @override
  String get settingsSecReason4Desc => '他人の電話番号、住所、書類';

  @override
  String get settingsSecReason5Title => 'その他の理由';

  @override
  String get settingsSecReason5Desc => '下のメモ欄に簡単に説明してください';

  @override
  String get settingsPrefsReset => 'このグループをリセット';

  @override
  String get settingsPrefsNotesTitle => 'ノート';

  @override
  String get settingsPrefsNotesLead =>
      'エディタの動作を設定します。アカウントごとに保存され、オフラインでも変更できます。';

  @override
  String get settingsPrefsNotesTryHead => '今すぐ試す';

  @override
  String get settingsPrefsNotesTryHint => '行頭に [] または [x] と入力して試してください';

  @override
  String get settingsPrefsNotesTryFallback => '[] 見積もりを送る\n[x] 会議室を予約\n通常のノート';

  @override
  String get settingsPrefsNotesSizeHead => 'エディタの文字サイズ';

  @override
  String get settingsPrefsNotesSizeNote =>
      'ノート内の文字だけが変わります。アプリ全体の文字サイズは「文字サイズとアクセシビリティ」で設定します。';

  @override
  String get settingsPrefsNotesLineHead => '行間';

  @override
  String get settingsPrefsNotesAutoChecklist => '[] と入力するとチェックリストに';

  @override
  String get settingsPrefsNotesAutoChecklistHint =>
      '[] または [x] で始まる行がToDoになります。';

  @override
  String get settingsPrefsNotesSpell => 'スペルチェック';

  @override
  String get settingsPrefsNotesSpellHint => '入力中に誤った単語に下線を引きます。';

  @override
  String get settingsPrefsNotesOpenLast => '編集中のノートを再度開く';

  @override
  String get settingsPrefsNotesOpenLastHint => 'アプリを開いたとき、編集中だったノートに戻ります。';

  @override
  String get settingsPrefsNotesFolderHead => '新しいノートの既定のフォルダ';

  @override
  String get settingsPrefsNotesFolderNone => 'なし';

  @override
  String get settingsPrefsGestTitle => 'ジェスチャーとフィードバック';

  @override
  String get settingsPrefsGestLead =>
      'ジェスチャーは補助的な選択肢であり、唯一の方法ではありません。すべての操作はメニューからも行えます。この端末にのみ保存されます。';

  @override
  String get settingsPrefsGestViewerNote =>
      'あなたは閲覧者またはコメント可のため、共有ノートの「削除」と「フォルダへ移動」のジェスチャーはロックされています。ピン留めは使え、あなただけに保存されます。';

  @override
  String get settingsPrefsGestSwipeLeft => 'ノートを左にスワイプ';

  @override
  String get settingsPrefsGestSwipeRight => 'ノートを右にスワイプ';

  @override
  String get settingsPrefsGestLong => 'ノートを長押し';

  @override
  String get settingsPrefsGestFab => '＋ボタンを1回タップ';

  @override
  String get settingsPrefsGestUndo => '削除には常に「元に戻す」があり、オフにできません。';

  @override
  String get settingsPrefsGestFeedbackHead => '触覚とサウンド';

  @override
  String get settingsPrefsGestHaptics => '触覚フィードバック';

  @override
  String get settingsPrefsGestHapticsHint =>
      'スワイプがしきい値に達したとき、タスク完了時、削除時に軽く振動します。';

  @override
  String get settingsPrefsGestHapticsTry => '振動を試す';

  @override
  String get settingsPrefsGestSounds => '操作音';

  @override
  String get settingsPrefsGestSoundsHint =>
      'スワイプ、完了、削除時にごく小さな「カチッ」という音が鳴ります。端末のサイレントモードに従います。';

  @override
  String get settingsPrefsGestLocked => 'ロールによりロック';

  @override
  String get settingsPrefsGestReset => 'ジェスチャーを既定に戻す';

  @override
  String get settingsPrefsKeysTitle => 'iPadのショートカット';

  @override
  String get settingsPrefsKeysLead =>
      '外付けキーボード付きのiPad向けです。アプリで⌘キーを長押しすると、OSが選択した言語でこの一覧を表示します。';

  @override
  String get settingsPrefsKeysTryHead => 'ショートカットを試す';

  @override
  String get settingsPrefsKeysTryHint =>
      'キーボードでキーの組み合わせ（⌘またはCtrl）を押すか、下の画面上のキーボードをタップしてください。';

  @override
  String get settingsPrefsKeysNeedMeta => 'このキーには⌘も同時に押す必要があります';

  @override
  String get settingsPrefsKeysNone => 'このショートカットはありません';

  @override
  String get settingsPrefsKeysNoPerm => '何も実行されません。閲覧またはコメントのみの権限です';

  @override
  String get settingsPrefsKeysOffline =>
      'オフライン — オフライン対応の操作では、ショートカットが引き続き動作します';

  @override
  String get settingsPrefsExportTitle => 'データをエクスポート';

  @override
  String get settingsPrefsExportNoPermTitle => 'データをエクスポートできるのはオーナーだけです';

  @override
  String get settingsPrefsExportBack => '設定に戻る';

  @override
  String get settingsPrefsExportIncludeHead => '含まれるもの';

  @override
  String get settingsPrefsExportNotes => 'ノート';

  @override
  String get settingsPrefsExportEvents => '予定';

  @override
  String get settingsPrefsExportAttach => 'コメントと添付ファイルはこのエクスポートにまだ含まれません';

  @override
  String get settingsPrefsExportFormatHead => '形式';

  @override
  String get settingsPrefsExportReadable => '読みやすい形式（おすすめ）';

  @override
  String get settingsPrefsExportReadableHint =>
      'ノートはMarkdown、カレンダーは.ics — どのアプリでも開けます。';

  @override
  String get settingsPrefsExportJson => '生データ（JSON）';

  @override
  String get settingsPrefsExportJsonHint => '別のサービスへ移行したい人向けです。';

  @override
  String get settingsPrefsExportBoth => '両方';

  @override
  String get settingsPrefsExportBothHint => 'ファイルが大きくなります。';

  @override
  String get settingsPrefsExportLocked =>
      'ロックされ、プレビューが非表示のノートは、内容がファイルに含まれません。';

  @override
  String get settingsPrefsExportLog => '受け取れるのは、あなたがオーナーのワークスペースのデータだけです。';

  @override
  String get settingsPrefsExportCreate => 'エクスポートファイルを作成';

  @override
  String get settingsPrefsExportOffline =>
      'オフライン — エクスポートファイルの作成にはネットワーク接続が必要です';

  @override
  String get settingsPrefsExportRunning => 'ファイルを作成中…';

  @override
  String get settingsPrefsExportDoneTitle => 'エクスポートファイルの準備ができました';

  @override
  String get settingsPrefsExportShare => '保存または共有';

  @override
  String get settingsPrefsExportAgain => 'もう一度エクスポート';

  @override
  String get settingsPrefsExportKeep =>
      'ファイルはあなたの端末にのみ保存されます。安全な場所に保管してください。チーム全体の内容が含まれています。';

  @override
  String get settingsPrefsExportError =>
      'ファイルの作成が中断されました。データは変更されていません。もう一度お試しください。';

  @override
  String get settingsPrefsExportRetry => '再試行';

  @override
  String get settingsPrefsExportShared => 'ファイルを保存または共有しました';

  @override
  String get settingsPrefsExportNotShared => 'ファイルは保存されていません';

  @override
  String get settingsPrefsExportUnavailable => 'このバージョンではファイルの共有は利用できません。';

  @override
  String get settingsPrefsExportNothing => 'エクスポートする項目を1つ以上選んでください';

  @override
  String get settingsPrefsLineCompact => 'コンパクト';

  @override
  String get settingsPrefsLineComfortable => '標準';

  @override
  String get settingsPrefsLineSpacious => 'ゆったり';

  @override
  String get settingsPrefsSwipeTrash => '削除';

  @override
  String get settingsPrefsSwipePin => 'ピン留め / 解除';

  @override
  String get settingsPrefsSwipeMove => 'フォルダへ移動';

  @override
  String get settingsPrefsSwipeNone => '何もしない';

  @override
  String get settingsPrefsLongSelect => '複数選択';

  @override
  String get settingsPrefsLongMenu => 'メニューを開く';

  @override
  String get settingsPrefsLongPreview => 'クイックルック';

  @override
  String get settingsPrefsFabNote => '新規ノート';

  @override
  String get settingsPrefsFabChecklist => 'チェックリスト';

  @override
  String get settingsPrefsFabEvent => '新規予定';

  @override
  String get settingsPrefsFabQuick => 'クイックメモ';

  @override
  String get settingsPrefsGroupNotes => 'ノート';

  @override
  String get settingsPrefsGroupCalendar => 'カレンダー';

  @override
  String get settingsPrefsGroupEditing => 'ノート編集中';

  @override
  String get settingsPrefsGroupGeneral => '一般';

  @override
  String get settingsPrefsShortcutNameNew => 'ノートを作成';

  @override
  String get settingsPrefsShortcutResultNew => '新しいノートを作成しました';

  @override
  String get settingsPrefsShortcutNameQuick => 'クイックメモ';

  @override
  String get settingsPrefsShortcutResultQuick => 'クイックメモを開きました';

  @override
  String get settingsPrefsShortcutNameSearch => '検索';

  @override
  String get settingsPrefsShortcutResultSearch => '検索を開きました';

  @override
  String get settingsPrefsShortcutNameToday => '今日へ移動';

  @override
  String get settingsPrefsShortcutResultToday => '今日に戻りました';

  @override
  String get settingsPrefsShortcutNamePrev => '前の日または週';

  @override
  String get settingsPrefsShortcutResultPrev => '1日または1週間戻りました';

  @override
  String get settingsPrefsShortcutNameNext => '次の日または週';

  @override
  String get settingsPrefsShortcutResultNext => '1日または1週間進みました';

  @override
  String get settingsPrefsShortcutNameViewDay => '日表示';

  @override
  String get settingsPrefsShortcutResultViewDay => '日表示に切り替えました';

  @override
  String get settingsPrefsShortcutNameViewWeek => '週表示';

  @override
  String get settingsPrefsShortcutResultViewWeek => '週表示に切り替えました';

  @override
  String get settingsPrefsShortcutNameViewMonth => '月表示';

  @override
  String get settingsPrefsShortcutResultViewMonth => '月表示に切り替えました';

  @override
  String get settingsPrefsShortcutNameNewEvent => '予定を作成';

  @override
  String get settingsPrefsShortcutResultNewEvent => '新規予定を開きました';

  @override
  String get settingsPrefsShortcutNameBold => '太字';

  @override
  String get settingsPrefsShortcutResultBold => '太字をオンにしました';

  @override
  String get settingsPrefsShortcutNameItalic => '斜体';

  @override
  String get settingsPrefsShortcutResultItalic => '斜体をオンにしました';

  @override
  String get settingsPrefsShortcutNameUnderline => '下線';

  @override
  String get settingsPrefsShortcutResultUnderline => '下線をオンにしました';

  @override
  String get settingsPrefsShortcutNameUndo => '元に戻す';

  @override
  String get settingsPrefsShortcutResultUndo => '元に戻しました';

  @override
  String get settingsPrefsShortcutNameRedo => 'やり直し';

  @override
  String get settingsPrefsShortcutResultRedo => 'やり直しました';

  @override
  String get settingsPrefsShortcutNameSettings => '設定を開く';

  @override
  String get settingsPrefsShortcutResultSettings => '設定を開きました';

  @override
  String get settingsPrefsShortcutNameBack => '戻る';

  @override
  String get settingsPrefsShortcutResultBack => '前の画面に戻りました';

  @override
  String settingsPrefsExportNoPermText(String ws) {
    return 'あなたは$wsのオーナーではないため、「データをエクスポート」は使えません。';
  }

  @override
  String settingsPrefsExportLead(String ws) {
    return '$wsのすべてのデータを読める形式でダウンロードします。自分用のコピーとして、または必要なときに移行するために使えます。';
  }

  @override
  String get settingsPrefsExportWorkspaceFallback => 'ワークスペース';

  @override
  String get releaseNote010Item1 =>
      '日・週・月・リストのカレンダー。繰り返し予定に対応し、グリッドをドラッグして作成や移動ができます。';

  @override
  String get releaseNote010Item2 => '文字の装飾、表、期限付きのチェックリストが使えるノート。';

  @override
  String get releaseNote010Item3 => 'フォルダ、タグ、ピン留めで整理。声調記号なしでも検索でき、ゴミ箱もあります。';

  @override
  String get releaseNote010Item4 => '予定とタスクのリマインダーを端末の通知でお知らせします。';

  @override
  String get releaseNote010Item5 => 'アプリやノートごとのロックと、ノートのファイル書き出し。';

  @override
  String get releaseNote010Item6 => 'オフラインで使えます。データは端末に保存されます。';

  @override
  String get releaseNote010Item7 => 'ベトナム語・英語・日本語に対応。ライトとダークのテーマ、大きな文字も選べます。';

  @override
  String get settingsLockTimeoutImmediately => 'すぐに';

  @override
  String get settingsLockTimeoutOneMinute => '1分後';

  @override
  String get settingsLockTimeoutFiveMinutes => '5分後';

  @override
  String get settingsLockTimeoutFifteenMinutes => '15分後';

  @override
  String get wsAdminBack => '戻る';

  @override
  String get wsAdminNeedNet => 'この操作にはネットワーク接続が必要です';

  @override
  String get wsAdminUnavailable => 'この機能はこのバージョンでは利用できません';

  @override
  String get wsAdminCancel => 'キャンセル';

  @override
  String get wsAdminSettingsTitle => 'ワークスペースの設定';

  @override
  String get wsAdminOfflineSettings => 'オフライン — 名前と色はまだ変更できません';

  @override
  String get wsAdminNameLabel => 'ワークスペース名';

  @override
  String get wsAdminColorLabel => '色';

  @override
  String get wsAdminOnlyAdminEdits => '名前と色を変更できるのは、オーナーと管理者だけです。';

  @override
  String get wsAdminSave => '変更を保存';

  @override
  String get wsAdminSaved => '保存しました';

  @override
  String get wsAdminPeople => 'メンバー関連';

  @override
  String get wsAdminMembers => 'メンバー';

  @override
  String get wsAdminInviteLinks => '招待リンク';

  @override
  String get wsAdminInviteLinksSub => '有効期限、取り消し';

  @override
  String get wsAdminRolesRow => 'ロールと権限';

  @override
  String get wsAdminRolesSub => '誰が何をできるか';

  @override
  String get wsAdminData => 'データ';

  @override
  String get wsAdminExport => 'データをエクスポート';

  @override
  String get wsAdminExportSub => 'ノートのコピーをダウンロード';

  @override
  String get wsAdminLeaveMemberSub => 'このワークスペースから退出';

  @override
  String get wsAdminOwnership => 'オーナー権限';

  @override
  String get wsAdminTransfer => 'オーナー権限を移譲';

  @override
  String get wsAdminTransferSub => 'あなたは管理者になります';

  @override
  String get wsAdminLeave => '退出';

  @override
  String get wsAdminLeaveSub => '先にオーナー権限を移譲してください';

  @override
  String get wsAdminDeleteWs => 'ワークスペースを削除';

  @override
  String get wsAdminDeleteSub => '確認のため名前を入力';

  @override
  String get wsAdminNoOwnerRows => '移譲と削除の項目はオーナーだけが持つため、表示されません。';

  @override
  String get wsAdminNoOwnerTitle => 'このワークスペースにはオーナー権限のエラーがあります';

  @override
  String get wsAdminNoOwnerText =>
      'このワークスペースのオーナーが見つかりません。これは通常の状態ではなく、異常なエラーです。現在の権限で内容は引き続き閲覧できます。復旧にはサポートに連絡してください。アプリでは自分でオーナー権限を取得することはできません。';

  @override
  String get wsAdminContactSupport => 'サポートに連絡';

  @override
  String get wsAdminViewMembersReadOnly => 'メンバーを見る（閲覧のみ）';

  @override
  String get wsAdminSwitchWs => 'ワークスペースを切り替え';

  @override
  String get wsAdminLoadErrorTitle => 'ワークスペースを読み込めませんでした';

  @override
  String get wsAdminRolesTitle => 'ロールと権限';

  @override
  String get wsAdminRolesIntro =>
      'ロールをタップすると、できることを確認できます。上位のロールは下位のロールの権限をすべて持ちます。';

  @override
  String get wsAdminYes => 'あり';

  @override
  String get wsAdminConditional => '条件付き';

  @override
  String get wsAdminNo => 'なし';

  @override
  String get wsAdminLegend => 'あり · 条件付き（行をタップして確認） · なし';

  @override
  String get wsAdminMemberTitle => 'メンバー';

  @override
  String get wsAdminRoleSection => 'ロール';

  @override
  String get wsAdminChangeRole => 'ロールを変更';

  @override
  String get wsAdminDangerZone => '注意が必要な操作';

  @override
  String get wsAdminKeepNotes => '作成したノートはチームに残ります。';

  @override
  String get wsAdminRemoveMember => 'メンバーを削除';

  @override
  String get wsAdminMine => 'あなたの';

  @override
  String get wsAdminUndo => '元に戻す';

  @override
  String get wsAdminOfflineMember => 'ネットワーク接続が必要です — ロールの変更と削除は権限の変更です';

  @override
  String get wsAdminMemberGone => 'このメンバーはもうワークスペースにいません';

  @override
  String get wsAdminLastOwnerCannot => 'オーナーはここでは削除できません。「オーナー権限を移譲」を使ってください。';

  @override
  String get wsAdminYouCannotChangeSelf => '自分のロールは変更できません';

  @override
  String get wsAdminSwitcherTitle => 'ワークスペースを切り替え';

  @override
  String get wsAdminSwitcherOffline => 'オフライン — 事前に読み込んだ項目のみ開けます';

  @override
  String get wsAdminSingle => '参加しているのは1か所だけです。新しく作成するか、招待で参加してください。';

  @override
  String get wsAdminCreate => '新規作成';

  @override
  String get wsAdminHaveInvite => '招待を持っている';

  @override
  String get wsAdminCurrent => '開いています';

  @override
  String get membersPageTitle => 'メンバー';

  @override
  String get membersPageBack => '戻る';

  @override
  String get membersPageRolesTooltip => 'ロールと権限';

  @override
  String get membersPageOfflineBanner => 'オフライン — 最後に読み込んだ内容で、古い可能性があります';

  @override
  String get membersPageSearchHint => '名前またはメールで検索';

  @override
  String get membersPageSearchHintName => '名前で検索';

  @override
  String get membersPageAll => 'すべて';

  @override
  String get membersPagePending => '返信待ち';

  @override
  String get membersPageMe => 'あなた';

  @override
  String get membersPageInvite => '招待';

  @override
  String get membersPageNeedNet => 'この操作にはネットワーク接続が必要です';

  @override
  String get membersPageNoResultTitle => '該当する人がいません';

  @override
  String get membersPageNoResultText => '別の名前を試すか、ロールの絞り込みを解除してください。';

  @override
  String get membersPageAloneTitle => 'まだあなただけです';

  @override
  String get membersPageAloneSoloText =>
      'このスペースはあなた専用です。ほかの人と使うには、共有ワークスペースを利用してください（ログインが必要です）。';

  @override
  String get membersPageAloneText => 'チームメイトを招待して、一緒にノートを閲覧・編集しましょう。';

  @override
  String get membersPageErrorTitle => 'メンバーを読み込めませんでした';

  @override
  String get membersPageRetry => '再試行';

  @override
  String get membersPageLoading => 'メンバーを読み込み中';

  @override
  String get membersPageCancel => 'キャンセル';

  @override
  String get membersPageSaveRole => 'ロールを保存';

  @override
  String get membersPageUndo => '元に戻す';

  @override
  String get membersPageLockOwner => '「オーナー権限を移譲」でのみ移譲できます';

  @override
  String get membersPageLockAdmin => '管理者を付与できるのはオーナーだけです';

  @override
  String get membersPageCapView => '閲覧';

  @override
  String get membersPageCapComment => 'コメント';

  @override
  String get membersPageCapEdit => '内容を編集';

  @override
  String get membersPageCapManage => 'メンバーを管理';

  @override
  String get sheetCancel => 'キャンセル';

  @override
  String get sheetClose => '閉じる';

  @override
  String get sheetDone => '完了';

  @override
  String get sheetAssignTitle => 'タスクを割り当て';

  @override
  String get sheetAssignTo => '担当者';

  @override
  String get sheetAssignNone => '未割り当て';

  @override
  String get sheetAssignDue => '期限（カレンダーに表示）';

  @override
  String get sheetAssignToday => '今日';

  @override
  String get sheetAssignTomorrow => '明日';

  @override
  String get sheetAssignNextWeek => '来週';

  @override
  String get sheetAssignTime => '時刻を設定';

  @override
  String get sheetRemindTitle => 'リマインダー';

  @override
  String get sheetRemindNone => 'リマインドなし';

  @override
  String get sheetRemindAtDue => '期限時';

  @override
  String get sheetRemind15 => '15分前';

  @override
  String get sheetRemind60 => '1時間前';

  @override
  String get sheetRemindNote =>
      '期限時刻のあるタスクは、カレンダーの「期限のタスク」に自動で表示されます。日付のみのタスクは9:00にリマインドします。';

  @override
  String get sheetAssignLocked => '閲覧またはコメントのみの権限のため、担当者、期限、状態は変更できません。';

  @override
  String wsAdminRemoveTitle(String name) {
    return '$nameをワークスペースから削除しますか？';
  }

  @override
  String wsAdminRemoveText(String name) {
    return '$nameはこのワークスペースを閲覧できなくなります。作成したノートはチームに残ります。';
  }

  @override
  String wsAdminRemoved(String name) {
    return '$nameを削除しました';
  }

  @override
  String wsAdminUnread(int n) {
    return '未読$n件';
  }

  @override
  String get wsAdminUnreadMore => '未読99件以上';

  @override
  String wsAdminRemovedFrom(String name) {
    return '「$name」から削除されました';
  }

  @override
  String wsAdminRoleOf(String name) {
    return '$nameのロール';
  }

  @override
  String get wsAdminErrForbidden => 'この操作を行う権限がありません';

  @override
  String get wsAdminErrEmptyName => 'ワークスペース名を入力してください';

  @override
  String wsAdminErrNameTooLong(int max) {
    return '名前が$max文字を超えています';
  }

  @override
  String get wsAdminErrNotFound => 'このワークスペースが見つかりません';

  @override
  String get wsAdminErrRemoved => 'このワークスペースから削除されました';

  @override
  String get wsAdminErrOwnerMustTransfer => '退出する前に、オーナー権限を他の人に移譲してください';

  @override
  String get wsAdminErrOnlyMember => 'あなたが唯一のメンバーです。このワークスペースをなくすには削除してください';

  @override
  String get wsAdminErrNotMember => 'あなたはもうこのワークスペースのメンバーではありません';

  @override
  String get wsAdminErrNameMismatch => '入力した名前がワークスペース名と一致しません';

  @override
  String get wsAdminErrInvalidTarget => '受け取る人は、このワークスペースの別のメンバーである必要があります';

  @override
  String get wsAdminErrUndoExpired => '元に戻せる期限が過ぎました';

  @override
  String get wsAdminErrPendingDeletion => 'このワークスペースは削除待ちです。先に削除を取り消してください';

  @override
  String get wsAdminErrRecentLogin => '安全のため、この操作の前にもう一度ログインの確認が必要です';

  @override
  String get wsAdminErrLimit => '無料プランの上限に達しました';

  @override
  String get errWorkspacePendingDeletion => '削除待ちのため、メンバーは変更できません。';

  @override
  String get wsAdminCreateTitle => '共有ワークスペースを作成';

  @override
  String get wsAdminCreateName => 'ワークスペース名';

  @override
  String get membersPageNoName => '名前未設定';

  @override
  String membersPageCount(int n) {
    return 'メンバー · $n';
  }

  @override
  String membersPageRoleFor(String name) {
    return '$nameのロール';
  }

  @override
  String membersPageChangeRoleOf(String name) {
    return '$nameのロールを変更';
  }

  @override
  String membersPageRoleChanged(String name, String role) {
    return '$nameを$roleに変更しました';
  }

  @override
  String membersPageViewerWarn(String name) {
    return 'ノートを開いている場合、$nameは閲覧のみに切り替わりますが、入力済みの文字は失われません。';
  }

  @override
  String get membersPageSentNow => 'たった今送信';

  @override
  String membersPageSentMinutes(int n) {
    return '$n分前に送信';
  }

  @override
  String membersPageSentHours(int n) {
    return '$n時間前に送信';
  }

  @override
  String get membersPageSentYesterday => '昨日送信';

  @override
  String membersPageSentDays(int n) {
    return '$n日前に送信';
  }

  @override
  String get trashPurge => '完全に削除';

  @override
  String get trashCancel => 'キャンセル';

  @override
  String get trashUndo => '元に戻す';

  @override
  String trashPurgeTitle(String title) {
    return '「$title」を完全に削除しますか？';
  }

  @override
  String get trashPurgeText => '削除後は復元できません。';

  @override
  String trashEmptyConfirmTitle(int n) {
    return 'ゴミ箱を空にしますか？（$n件）';
  }

  @override
  String get trashEmptyConfirmText => 'ゴミ箱内のすべてのノートが完全に削除され、復元できません。';

  @override
  String get trashErrorTitle => 'ゴミ箱を読み込めませんでした';

  @override
  String get trashErrorText => 'オンラインのときにもう一度お試しください。';

  @override
  String get trashRetry => '再試行';

  @override
  String get trashEmptyTitle => 'ゴミ箱は空です';

  @override
  String get trashEmptyText => '削除したノートは、完全に消えるまで30日間ここに残ります。';

  @override
  String get trashEmptyAction => 'ノート一覧に戻る';

  @override
  String get trashEmptyAll => 'ゴミ箱を空にする';

  @override
  String trashEmptyAllCount(int n) {
    return 'ゴミ箱を空にする（$n）';
  }

  @override
  String get trashBack => '戻る';

  @override
  String get trashTitle => 'ゴミ箱';

  @override
  String get trashRestoreAll => 'すべて復元';

  @override
  String get trashOffline => 'オフライン — 復元はできます。完全に削除するにはネットワーク接続が必要です';

  @override
  String get trashRetention => 'ここのノートは30日間保持され、その後自動的に完全に削除されます。';

  @override
  String get trashViewOnly => '閲覧のみの権限です。読むことはできますが、復元や削除はできません。';

  @override
  String get trashExpiresTomorrow => '明日期限切れ';

  @override
  String trashDaysLeft(int n) {
    return '残り$n日';
  }

  @override
  String trashDeletedBy(String name, String when) {
    return '$nameが削除 · $when';
  }

  @override
  String get trashToday => '今日';

  @override
  String trashDaysAgo(int n) {
    return '$n日前';
  }

  @override
  String get trashFolderGone => ' · 元のフォルダ（削除済み）';

  @override
  String get trashRestore => '復元';

  @override
  String trashRestoredMany(int n) {
    return '$n件のノートを復元しました';
  }

  @override
  String trashRestoredOne(String where, String gone) {
    return '$where$goneに版の履歴ごと復元しました';
  }

  @override
  String get trashRestoredMain => 'メインの一覧';

  @override
  String get trashRestoredGone => '（元のフォルダは削除されています）';

  @override
  String get searchNoPermTitle => '検索する権限がありません';

  @override
  String get searchNoPermText => '管理者がこのワークスペースでの検索をあなたのロールに許可していません。';

  @override
  String get searchErrorTitle => '今は検索できません';

  @override
  String get searchErrorText => '端末に保存されたデータは引き続き使えます。オンラインのときにもう一度お試しください。';

  @override
  String get searchRetry => '再試行';

  @override
  String get searchEventsEmptyTitle => 'イベントを検索';

  @override
  String get searchEventsEmptyText => 'イベント名か場所を入力すると、このワークスペースのカレンダーから探します。';

  @override
  String get searchEventsNoResultText =>
      '別のキーワードを試してください。端末に読み込み済みのイベントだけが対象です。';

  @override
  String searchNoResultTitle(String q) {
    return '「$q」の結果はありません';
  }

  @override
  String get searchEmptyAllTitle => 'ノートはまだありません';

  @override
  String get searchEmptyAllText => 'フォルダまたはタグの絞り込みを解除してみてください。';

  @override
  String get searchNoResultText => '別のキーワードを試すか、発音記号を外すか、絞り込みを減らしてください。';

  @override
  String get searchAllNotes => 'すべてのノート';

  @override
  String searchResultCount(int n) {
    return '$n件の結果';
  }

  @override
  String get searchBack => '戻る';

  @override
  String get searchTitle => '検索';

  @override
  String get searchHint => 'ノートと予定を検索…';

  @override
  String get searchClearQuery => '検索語を消去';

  @override
  String get searchOffline => 'オフライン — この端末に保存されたノートと予定を検索しています';

  @override
  String get searchTabNotes => 'ノート';

  @override
  String get searchTabEvents => '予定';

  @override
  String get searchFilterAll => 'すべて';

  @override
  String get searchFilterCalendar => 'カレンダーのみ';

  @override
  String get searchRecent => '最近の検索';

  @override
  String get searchClearHistory => '検索履歴を消去';

  @override
  String get searchClear => '消去';

  @override
  String get searchTryNow => '試してみる';

  @override
  String get searchTry0Query => 'hop nhom';

  @override
  String get searchTry0Hint => 'アクセント記号なしでも「Họp nhóm」が見つかります';

  @override
  String get searchTry1Query => 'họp nhóm';

  @override
  String get searchTry1Hint => 'アクセント付きでも、なしの文字に一致します';

  @override
  String get searchTry2Query => '議事録';

  @override
  String get searchTry2Hint => '日本語：文字列の一部に一致します';

  @override
  String get searchTry3Query => 'ke hoach 15/12';

  @override
  String get searchTry3Hint => '複数語：すべてを含むメモを探します';

  @override
  String searchPrivacyScope(String workspace) {
    return '$workspaceで閲覧できるメモだけを検索します。';
  }

  @override
  String searchRecentRemove(String q) {
    return '「$q」を検索履歴から削除';
  }

  @override
  String get searchFoldedMatch => ' · 発音記号を無視';

  @override
  String tagsCreated(String name) {
    return 'タグ #$name を作成しました';
  }

  @override
  String get tagsPickColor => '色を選ぶ';

  @override
  String tagsMerged(String from, String into) {
    return '#$from を #$into に統合しました';
  }

  @override
  String tagsDeleted(String name) {
    return 'タグ #$name を削除しました';
  }

  @override
  String get tagsSaved => 'タグを保存しました';

  @override
  String get tagsErrorTitle => 'タグを読み込めませんでした';

  @override
  String get tagsErrorText => 'オンラインのときにもう一度お試しください。';

  @override
  String get tagsRetry => '再試行';

  @override
  String get tagsEmptyTitle => 'タグはまだありません';

  @override
  String get tagsEmptyText => '上の欄に名前を入力して最初のタグを作成し、ノートに付けましょう。';

  @override
  String get tagsNoMatchTitle => '一致するタグはありません';

  @override
  String get tagsNoMatchCreate => '上のボタンをタップして新しいタグを作成します。';

  @override
  String get tagsNoMatchOther => '別のキーワードを試してください。';

  @override
  String get tagsBack => '戻る';

  @override
  String get tagsTitle => 'タグ';

  @override
  String get tagsOffline => 'オフライン — タグの変更はオンラインになると同期されます';

  @override
  String get tagsSearchHint => 'タグを検索または作成…';

  @override
  String tagsCreateTag(String q) {
    return 'タグ #$q を作成';
  }

  @override
  String get tagsViewOnlyNote => 'タグの閲覧と絞り込みはできますが、タグの追加や削除はできません。';

  @override
  String get tagsViewList => 'リスト表示';

  @override
  String get tagsViewCloud => 'クラウド表示';

  @override
  String tagsCountLabel(String name, int count) {
    return '#$name、$count件のノート';
  }

  @override
  String tagsEditLabel(String name) {
    return 'タグ #$name を編集';
  }

  @override
  String tagsMore(int n) {
    return '…ほか$n件のノート';
  }

  @override
  String tagsFilterBy(String name) {
    return '#$name で一覧を絞り込む';
  }

  @override
  String get tagsCloudHint => 'よく使うタグほど大きく表示されます。タップすると一覧を絞り込めます。';

  @override
  String get tagsEditTitle => 'タグを編集';

  @override
  String get tagsNameLabel => 'タグ名';

  @override
  String tagsMergeInto(String from, String into) {
    return '#$from を #$into に統合';
  }

  @override
  String get tagsColorLabel => '色';

  @override
  String tagsColorN(int n) {
    return '色$n';
  }

  @override
  String get tagsPreview => 'プレビュー';

  @override
  String get tagsDeleteTag => 'タグを削除';

  @override
  String get tagsSave => '保存';

  @override
  String tagsMergeTitle(String from, String into) {
    return '#$from を #$into に統合しますか？';
  }

  @override
  String tagsMergeText(int count, String from, String into) {
    return '#$from の$count件のノートが #$into に移り、タグ #$from は削除されます。';
  }

  @override
  String get tagsMergeAction => 'タグを統合';

  @override
  String get tagsCancel => 'キャンセル';

  @override
  String tagsDeleteTitle(String name) {
    return 'タグ #$name を削除しますか？';
  }

  @override
  String tagsDeleteText(int count) {
    return 'このタグは$count件のノートから外されます。ノート自体はそのまま残ります。';
  }

  @override
  String foldersCreated(String name) {
    return 'フォルダ「$name」を作成しました';
  }

  @override
  String get foldersSaved => 'フォルダを保存しました';

  @override
  String get foldersAtTop => 'すでに先頭です';

  @override
  String get foldersAtBottom => 'すでに末尾です';

  @override
  String get foldersReordered => 'フォルダの順序を変更しました';

  @override
  String get foldersUndo => '元に戻す';

  @override
  String foldersDeleted(String name) {
    return 'フォルダ「$name」を削除しました';
  }

  @override
  String get foldersErrorTitle => 'フォルダを読み込めませんでした';

  @override
  String get foldersErrorText => 'オンラインのときにもう一度お試しください。';

  @override
  String get foldersRetry => '再試行';

  @override
  String get foldersSectionDefault => '既定';

  @override
  String get foldersAllNotes => 'すべてのノート';

  @override
  String get foldersNoFolder => 'フォルダなし';

  @override
  String get foldersSectionWorkspace => 'ワークスペースのフォルダ';

  @override
  String get foldersEmptyTitle => 'フォルダはまだありません';

  @override
  String get foldersEmptyText => 'トピックや顧客ごとにノートをまとめて、チーム全員が見つけやすくしましょう。';

  @override
  String get foldersEmptyTextSolo => 'トピックや顧客ごとにノートをまとめると、見つけやすくなります。';

  @override
  String get foldersCreateFirst => '最初のフォルダを作成';

  @override
  String get foldersEmptyViewOnly => '閲覧のみの権限のため、まだフォルダを作成できません。';

  @override
  String get foldersReorderHint => '行末のハンドルを押したままドラッグして並べ替えます。';

  @override
  String get foldersPermNote =>
      'フォルダは1階層です。フォルダ独自の権限はなく、ワークスペースでのあなたのロールに従います。';

  @override
  String get foldersBack => '戻る';

  @override
  String get foldersTitle => 'フォルダ';

  @override
  String get foldersCreateLabel => 'フォルダを作成';

  @override
  String get foldersOffline => 'オフライン — フォルダの変更はオンラインになると同期されます';

  @override
  String get foldersViewOnlyNote => 'フォルダの閲覧のみ可能です。';

  @override
  String foldersNoteCount(int count) {
    return '$count件のノート';
  }

  @override
  String foldersActionsLabel(String name) {
    return 'フォルダ$nameの操作';
  }

  @override
  String get foldersActRename => '名前と色を変更';

  @override
  String get foldersActUp => '上へ移動';

  @override
  String get foldersActDown => '下へ移動';

  @override
  String get foldersActDelete => 'フォルダを削除';

  @override
  String get foldersFormNew => '新しいフォルダ';

  @override
  String get foldersFormEdit => 'フォルダを編集';

  @override
  String get foldersNameLabel => 'フォルダ名';

  @override
  String get foldersNameHint => '例: 日本のお客様';

  @override
  String get foldersColorLabel => '色';

  @override
  String foldersColorN(int n) {
    return '色$n';
  }

  @override
  String get foldersCancel => 'キャンセル';

  @override
  String get foldersSave => '保存';

  @override
  String foldersDeleteTitle(String name) {
    return 'フォルダ「$name」を削除しますか？';
  }

  @override
  String foldersDeleteText(int count) {
    return 'このフォルダには$count件のノートがあります。中のノートをどうしますか？';
  }

  @override
  String get foldersOptMoveOut => 'フォルダの外へ移動';

  @override
  String get foldersOptMoveOutSub => 'ノートは残り、「フォルダなし」に入ります。';

  @override
  String get foldersOptTrash => 'ゴミ箱へ移動';

  @override
  String get foldersOptTrashSub => '30日間保持され、その後完全に削除されます。';

  @override
  String get seriesTitle => '会議の一覧';

  @override
  String get seriesMeetTitle => 'シリーズの会議';

  @override
  String get seriesBack => '戻る';

  @override
  String get seriesOfflineBanner => 'オフライン — 1回の会議のノートは作成でき、後で同期されます';

  @override
  String get seriesLoadError => '会議シリーズを読み込めませんでした';

  @override
  String get seriesRetry => '再試行';

  @override
  String get seriesEmpty => 'このシリーズにはまだ会議がありません';

  @override
  String get seriesNotInEvent => 'このノートはどの予定にも属していません';

  @override
  String get seriesRule => '会議ごとに1つのノート';

  @override
  String get seriesRuleText => '前回の未完了のタスクは、次回のノートを作成するときに引き継がれます。';

  @override
  String get seriesHeld => '開催済み';

  @override
  String get seriesUpcoming => '今後';

  @override
  String get seriesLive => '開催中';

  @override
  String get seriesThisNote => 'このノート';

  @override
  String get seriesOpenNote => 'ノートを開く';

  @override
  String get seriesCreateNote => 'ノートを作成';

  @override
  String get seriesPrepareNote => '会議シートを準備';

  @override
  String get seriesNoNote => 'ノートはまだありません';

  @override
  String get seriesCreating => '作成中…';

  @override
  String get seriesCreateFailed => 'ノートを作成できませんでした。後でもう一度お試しください。';

  @override
  String get seriesAllDay => '終日';

  @override
  String get seriesPrevTitle => '前回の会議との比較';

  @override
  String get seriesPrevBack => 'ノートに戻る';

  @override
  String get seriesTabThis => '今回';

  @override
  String get seriesTabPrev => '前回';

  @override
  String get seriesPrevNoOccurrence => 'このノートは特定の会議に紐づいていないため、比較できる前回はありません。';

  @override
  String get seriesPrevNone => '前回の会議のノートはありません';

  @override
  String get seriesPrevNoneText => '前回の会議にノートがあると、ここに表示され、未完了のタスクを引き継げます。';

  @override
  String get seriesPrevOffline => '前回のノートの読み込みにはネットワーク接続が必要です';

  @override
  String get seriesPrevOfflineText => '前回のノートはこの端末にありません。接続してもう一度お試しください。';

  @override
  String get seriesPrevError => '前回のノートを開けませんでした';

  @override
  String get seriesPrevEmptyNote => 'このノートは空です';

  @override
  String get seriesCarryNothing => '引き継ぐ未完了のタスクはありません';

  @override
  String get seriesViewOnly => '閲覧のみの権限のため、まだタスクを引き継げません。';

  @override
  String get seriesAllSeries => '会議の一覧';

  @override
  String get seriesDeletedTitle => '予定は削除されました — ノートは残っています';

  @override
  String get seriesDeletedText => 'このノートは失われていません。別の予定に紐づけるか、単独のノートとして残せます。';

  @override
  String get seriesAttach => '別の予定に紐づける';

  @override
  String get seriesKeep => '単独のノートとして残す';

  @override
  String get seriesDeletedViewOnly => '閲覧のみの権限のため、まだ紐づけ直しやノートの変更はできません。';

  @override
  String get seriesPickTitle => '予定を選択';

  @override
  String get seriesPickNoMatch => '一致する予定はありません。';

  @override
  String get seriesPickSearch => '予定名で検索';

  @override
  String get seriesPickEmpty => 'ノートのない予定はありません。';

  @override
  String get seriesKept => '単独のノートにしました';

  @override
  String get seriesAttached => 'ノートを予定に紐づけました';

  @override
  String get seriesActionFailed => '実行できませんでした。後でもう一度お試しください。';

  @override
  String get notifFlowClose => '閉じる';

  @override
  String get notifFlowPrimerTitle => '会議を見逃さないために';

  @override
  String notifFlowPrimerLead(String app) {
    return '$appは、本当に必要なときだけ通知します: 予定のリマインダー、割り当てられたタスク、あなたへのメンションです。いつでもオフにできます。';
  }

  @override
  String get notifFlowPrimerBadge1 => '3種類だけ';

  @override
  String get notifFlowPrimerBadge2 => '広告なし';

  @override
  String get notifFlowPrimerBadge3 => '種類ごとにオフ';

  @override
  String get notifFlowPrimerFoot => '許可しなくても問題ありません。すべての機能は使え、あとで設定からオンにできます。';

  @override
  String get notifFlowPrimerYes => '通知をオンにする';

  @override
  String get notifFlowPrimerLater => 'あとで';

  @override
  String get notifFlowDeniedTitle => '通知はオフです';

  @override
  String get notifFlowDeniedSub => '3ステップでオンに戻す';

  @override
  String get notifFlowDeniedLead =>
      'すべての機能は引き続き使えます。リマインダーはアプリ内に記録されますが、端末が画面に通知を表示しません。';

  @override
  String get notifFlowDeniedStep1 => '端末の設定を開く';

  @override
  String notifFlowDeniedStep2(String app) {
    return '$app › 通知 を選ぶ';
  }

  @override
  String get notifFlowDeniedStep3 => '「通知を許可」をオンにする';

  @override
  String get notifFlowDeniedNote => '項目名はOSのバージョンによって少し異なる場合があります。';

  @override
  String get notifFlowDeniedOpen => '設定を開く';

  @override
  String get notifFlowDeniedStillOff => '通知はまだオフです。オンにしてからアプリに戻ってください。';

  @override
  String get notifFlowPreviewHint => '行をタップして通知の見た目をプレビュー';

  @override
  String get notifFlowPreviewEvent => '予定のリマインダー';

  @override
  String get notifFlowPreviewTask => '割り当てられたタスク';

  @override
  String get notifFlowPreviewComment => '新しいコメント';

  @override
  String get notifFlowPreviewEventTitle => 'プロダクト週次会議が10分後に始まります';

  @override
  String get notifFlowPreviewEventBody => 'ハノイの会議室 · 09:00';

  @override
  String get notifFlowPreviewTaskTitle => 'Linhからの割り当て: Kumaに見積もりを送る';

  @override
  String get notifFlowPreviewTaskBody => '期限は金曜日';

  @override
  String get notifFlowPreviewCommentTitle => 'Minhが「予算会議」であなたをメンションしました';

  @override
  String get notifFlowPreviewCommentBody => '「広告費の項目を確認してもらえますか？」';

  @override
  String notifFlowPreviewApp(String app) {
    return '$app · 今';
  }

  @override
  String notifFlowOsTitle(String app) {
    return '「$app」は通知を送信します。よろしいですか？';
  }

  @override
  String get notifFlowOsBody => '通知にはアラート、サウンド、アイコンバッジが含まれる場合があります。設定で変更できます。';

  @override
  String get notifFlowOsAllow => '許可';

  @override
  String get notifFlowOsDeny => '許可しない';

  @override
  String get notifFlowOsNote => 'これは模擬のOSダイアログです。本物は端末が表示し、アプリは文言を変更できません。';

  @override
  String get connectivityOfflineBanner => 'オフライン — 変更はオンラインになると同期されます';

  @override
  String get connectivityUpdatingBanner => 'オンラインに復帰 — 更新中…';

  @override
  String get connectivityDetails => '詳細';

  @override
  String get connectivityNeedText =>
      'オフラインのため、この操作は実行されず、記録もされていません。接続してもう一度お試しください。';

  @override
  String get connectivityUnderstood => '了解';

  @override
  String get connectivityRetry => '再試行';

  @override
  String get connectivityNoDataTitle => '端末にまだデータがなく、ネットワーク接続が必要です';

  @override
  String get connectivityNoDataText =>
      'この部分は一度も端末にダウンロードされていません。ここが空でも、何もないという意味ではありません。';

  @override
  String get connectivityNoDataAction => 'オンラインのときに試す';

  @override
  String get connectivityFirstLaunchTitle => '初回起動: 端末にまだデータがありません';

  @override
  String get connectivityFirstLaunchCaption => '初回のデータを読み込み中…';

  @override
  String get loadPhaseUpdating => 'データを更新しています…';

  @override
  String get loadPhaseCachedOffline => '端末に保存されたデータを表示しています';

  @override
  String get loadPhaseDone => '読み込みが完了しました';

  @override
  String get connectivityFirstLaunchText =>
      '一度ダウンロードが必要です。次回からは保存済みのデータがすぐに表示され、ネットワークで後から更新されます。';

  @override
  String get connectivityHelpTitle => '接続は必要？';

  @override
  String get connectivityHelpIntro =>
      '各行をタップすると、アプリの表示を確認できます。接続が必要な操作は、実行されたものとして記録されません。';

  @override
  String get connectivityHelpOnline => 'オンライン — すべての操作が通常どおり動作します';

  @override
  String get connectivityHelpOffline => 'オフライン — 操作を試す';

  @override
  String get connectivityNeedNet => '接続が必要';

  @override
  String get connectivityDoNow => 'すぐにできて、後で同期';

  @override
  String get connectivityBadgeNeed => '接続が必要';

  @override
  String get connectivityBadgeNow => '即時';

  @override
  String get connectivityPermFirst => '権限が足りない場合、アプリは接続より先に権限について知らせます。';

  @override
  String get connectivityResultNow => 'すぐにできます。変更は端末に保存され、オンラインになると同期されます。';

  @override
  String get connectivityResultOnline => 'オンラインのため、この操作は通常どおり動作します。';

  @override
  String get wsDangerBack => '戻る';

  @override
  String get wsDangerOffline => 'ネットワーク接続が必要です — 何も変更されておらず、すべてそのままです。';

  @override
  String get wsDangerForbidden => 'これを使えるのはオーナーだけです。';

  @override
  String get wsDangerTransferTitle => 'オーナー権限を移譲';

  @override
  String get wsDangerTransferLead => '新しいオーナーになるメンバーを選んでください。あなたは管理者になります。';

  @override
  String get wsDangerTransferEmpty => '他のメンバーはまだいません';

  @override
  String get wsDangerTransferEmptyText => 'オーナー権限を移譲する前に、ワークスペースに誰かを招待してください。';

  @override
  String get wsDangerInviteCta => 'メンバーを招待';

  @override
  String get wsDangerConfirmTitle => '移譲の確認';

  @override
  String get wsDangerChangesHead => '変更される内容';

  @override
  String get wsDangerYouBecomeAdmin => 'あなたは管理者になります';

  @override
  String get wsDangerIrreversible =>
      '移譲後は、自分で取り戻すことはできません。再度オーナー権限を移譲できるのはオーナーだけです。';

  @override
  String get wsDangerHold => '長押しして移譲';

  @override
  String get wsDangerHolding => 'そのまま長押し…';

  @override
  String get wsDangerHoldHint =>
      '約1.5秒間押し続けてください（またはEnterキーを押し続けます）。早く離すとキャンセルされます。';

  @override
  String get wsDangerPickOther => '別の人を選ぶ';

  @override
  String get wsDangerToSettings => '設定に戻る';

  @override
  String get wsDangerInvalidTarget =>
      'この人はもうワークスペースの別のメンバーではありません。別の人を選んでください。';

  @override
  String get wsDangerDeleteTitle => 'ワークスペースを削除';

  @override
  String get wsDangerWhatHappens => '何が起こるか';

  @override
  String get wsDangerJustLeave => '退出だけしたい？';

  @override
  String get wsDangerJustLeaveText => 'チームのデータを残すために、オーナー権限を移譲してください。';

  @override
  String get wsDangerTransferCta => 'オーナー権限を移譲';

  @override
  String get wsDangerTypeName => '確認のため正確な名前を入力';

  @override
  String get wsDangerTypeNameHint => '大文字と小文字を区別します。';

  @override
  String get wsDangerDeleteForever => 'ワークスペースを削除';

  @override
  String get wsDangerDeleteHold => '長押しでワークスペースを削除';

  @override
  String wsDangerConfirmDeleteTitle(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get wsDangerConfirmDeleteText => 'ワークスペースは削除されます。7日以内なら元に戻せます。';

  @override
  String get wsDangerUndo => '元に戻す';

  @override
  String get wsDangerSwitchOther => '別のワークスペースを選ぶ';

  @override
  String get wsDangerUndone => '元に戻しました。ワークスペースはそのままです。';

  @override
  String get wsDangerLeaveTitle => 'ワークスペースから退出';

  @override
  String get wsDangerBlockedTitle => 'オーナーはまだ退出できません';

  @override
  String get wsDangerBlockedTransfer => '別のメンバーにオーナー権限を移譲';

  @override
  String get wsDangerBlockedTransferSub =>
      'おすすめ — チームはデータを保持し、あなたは管理者になってから退出します。';

  @override
  String get wsDangerBlockedDelete => 'ワークスペースを削除';

  @override
  String get wsDangerBlockedDeleteSub => 'すべてのノート、カレンダー、メンバーが削除されます。';

  @override
  String get wsDangerBlockedOnly => 'あなたが唯一のメンバーなので、このワークスペースは削除のみ可能です。';

  @override
  String get wsDangerWhenLeave => '退出すると';

  @override
  String get wsDangerWipeLocal => 'この端末にダウンロードしたデータを削除';

  @override
  String get wsDangerWipeLocalSub => '未同期の変更も失われます。';

  @override
  String get wsDangerUnderstand => '理解したうえで退出する';

  @override
  String get wsDangerStay => 'とどまる';

  @override
  String get wsDangerLeave => '退出';

  @override
  String get wsDangerLeft => 'ワークスペースから退出しました';

  @override
  String get wsDangerNotMember => 'あなたはもうこのワークスペースのメンバーではありません。';

  @override
  String seriesSummary(int held, int upcoming) {
    return '開催済み$held回 · 今後$upcoming回';
  }

  @override
  String seriesOrdinal(int n) {
    return '第$n回';
  }

  @override
  String seriesCarry(int n) {
    return '未完了の$n件のタスクを今回に引き継ぐ';
  }

  @override
  String seriesCarried(int n) {
    return '$n件のタスクを今回に引き継ぎました';
  }

  @override
  String connectivityNeedTitle(String verb) {
    return '$verbにはネットワーク接続が必要です';
  }

  @override
  String connectivityNeedRole(String role) {
    return '$role以上の権限が必要です';
  }

  @override
  String wsDangerBecomesOwner(String name) {
    return '$nameが新しいオーナーになります';
  }

  @override
  String wsDangerTransferred(String name) {
    return '$nameにオーナー権限を移譲しました';
  }

  @override
  String wsDangerMembersCount(int n) {
    return '$n人のメンバー';
  }

  @override
  String wsDangerDeletedTitle(String name) {
    return '「$name」を削除しました';
  }

  @override
  String wsDangerUndoLeft(String label) {
    return '元に戻せる期限: $label';
  }

  @override
  String wsDangerLeaveHead(String name) {
    return '「$name」から退出しますか？';
  }

  @override
  String get wsDangerDeleteEffect1 =>
      'すべてのノート、カレンダー、メンバーが、データ保持ポリシーに従って削除されます。';

  @override
  String get wsDangerDeleteEffect2 => '他のメンバーに通知され、この項目は彼らの一覧から消えます。';

  @override
  String get wsDangerDeleteEffect3 => '削除から7日以内なら元に戻せます。';

  @override
  String get wsDangerLeaveEffect1Title => 'チームのデータが見えなくなります';

  @override
  String get wsDangerLeaveEffect1Text => 'この項目はあなたの一覧から消えます。';

  @override
  String get wsDangerLeaveEffect2Title => 'あなたが書いたノートは残ります';

  @override
  String get wsDangerLeaveEffect2Text => 'チームは引き続き読み書きできます。';

  @override
  String get wsDangerLeaveEffect3Title => '戻るには再度招待される必要があります';

  @override
  String get wsDangerLeaveEffect3Text => '以前の招待リンクはあなたには使えなくなります。';

  @override
  String get offlineActWsCreateLabel => 'ワークスペースを作成';

  @override
  String get offlineActWsCreateVerb => 'ワークスペースを作成する';

  @override
  String get offlineActWsDeleteLabel => 'ワークスペースを削除';

  @override
  String get offlineActWsDeleteVerb => 'ワークスペースを削除する';

  @override
  String get offlineActInviteLabel => 'メンバーを招待';

  @override
  String get offlineActInviteVerb => 'メンバーを招待する';

  @override
  String get offlineActInviteLinkLabel => '招待リンクの作成または取り消し';

  @override
  String get offlineActInviteLinkVerb => '招待リンクを作成または取り消す';

  @override
  String get offlineActSearchRemoteLabel => '未ダウンロードのデータを検索';

  @override
  String get offlineActSearchRemoteVerb => '未ダウンロードのデータを検索する';

  @override
  String get offlineActGcalLabel => 'Googleカレンダーを接続';

  @override
  String get offlineActGcalVerb => 'Googleカレンダーを接続する';

  @override
  String get offlineActDeleteAccountLabel => 'アカウントを削除';

  @override
  String get offlineActDeleteAccountVerb => 'アカウントを削除する';

  @override
  String get offlineActReadLabel => 'ダウンロード済みのノートとカレンダーを読む';

  @override
  String get offlineActReadVerb => 'ダウンロード済みのノートとカレンダーを読む';

  @override
  String get offlineActEditLabel => 'ノートを編集';

  @override
  String get offlineActEditVerb => 'ノートを編集する';

  @override
  String get offlineActEventLabel => '予定の作成と編集';

  @override
  String get offlineActEventVerb => '予定を作成・編集する';

  @override
  String get offlineActCommentLabel => 'コメントを追加';

  @override
  String get offlineActCommentVerb => 'コメントを追加する';

  @override
  String get offlineActTrashRestoreLabel => 'ゴミ箱から復元';

  @override
  String get offlineActTrashRestoreVerb => 'ゴミ箱から復元する';

  @override
  String get privacyBack => '戻る';

  @override
  String get privacyTitle => 'プライバシー';

  @override
  String get privacyLead => 'データはあなたのものです。アプリが送信する内容を選び、ポリシーと紹介を見直せます。';

  @override
  String get privacyUsage => '利用データを共有';

  @override
  String get privacyUsageSub => '同意はいつでも確認・撤回できます';

  @override
  String get privacyCrash => '内容を含まないクラッシュ報告';

  @override
  String get privacyCrashSub => 'クラッシュ報告に含まれる内容を見る';

  @override
  String get privacyLegal => 'プライバシーポリシーと利用規約';

  @override
  String get privacyIntro => '紹介をもう一度見る';

  @override
  String get privacyIntroSub => '短い紹介画面が3枚';

  @override
  String get privacyFeatures => '一時的にオフの機能';

  @override
  String get privacyCrashTitle => 'クラッシュ報告';

  @override
  String get privacyCrashHead => 'クラッシュを報告';

  @override
  String get privacyCrashLead =>
      'アプリが突然終了したときに、修正のための技術的なクラッシュ報告が送信されることがあります。ノートの内容は決して含まれません。';

  @override
  String get privacyCrashNotConsented =>
      'データ共有に同意していないため、クラッシュ報告は端末にのみ保存され、送信されません。';

  @override
  String get privacyCrashWillSend => 'クラッシュ報告はオンラインになると送信されます。';

  @override
  String get privacyCrashKilled => '運営者がクラッシュ報告の受付を一時停止しています。報告は端末にのみ保存されます。';

  @override
  String get privacySendsHead => '送信される内容';

  @override
  String get privacyNeverHead => '決して送信されない内容';

  @override
  String get privacyFilterHead => 'フィルターの動作を見る';

  @override
  String get privacyRunFilter => 'フィルターを実行';

  @override
  String get privacyReset => 'リセット';

  @override
  String get privacyBeforeHead => '生のエラー（端末の外には出ません）';

  @override
  String get privacyAfterHead => 'フィルター後のクラッシュ報告';

  @override
  String get privacySampleMessage =>
      'quan@example.com の「第1四半期の予算会議」を保存できませんでした。token=eyJhbGciOiJIUzI1NiJ9.abc.def';

  @override
  String get privacySampleStack =>
      '#0      NoteRepo.save (package:best_note/data/note_repo.dart:42:7)\n#1      EditorState.onSave (package:best_note/features/editor/editor_page.dart:118:5)';

  @override
  String get privacyMineHead => 'あなたのクラッシュ報告';

  @override
  String get privacyNone => 'この端末にクラッシュ報告はありません。';

  @override
  String get privacyViewSample => 'クラッシュ報告を見る';

  @override
  String get privacyClear => 'この端末のクラッシュ報告を削除';

  @override
  String get privacyClose => '閉じる';

  @override
  String get privacyOpenUsage => '利用データを共有';

  @override
  String get privacyCrashFoot =>
      'オフライン時: クラッシュ報告は端末に保存され（容量に上限あり）、同意済みであればオンラインになると送信されます。';

  @override
  String get privacyFeaturesTitle => 'アプリの機能';

  @override
  String get privacyAllOn => 'すべての機能がオンです';

  @override
  String get privacyAllOnText => '現在、運営者が一時停止している機能はありません。';

  @override
  String get privacySomeOff => '一時的にオフの機能';

  @override
  String get privacyOffText => '運営者がこれらの機能を一時停止しています。問題が解決すると自動的にオンに戻ります。';

  @override
  String get privacyWorking => '通常どおり利用できるもの';

  @override
  String get privacySyncSafe => 'データと送信待ちの変更は端末上で安全に保持されます。機能がオンに戻ると送信されます。';

  @override
  String get privacyRecheck => 'もう一度確認';

  @override
  String get privacyNeedNet => '再確認にはネットワーク接続が必要です。';

  @override
  String get privacyCheckFailed => '確認できませんでした。現在の状態は変わりません。';

  @override
  String get appLockFailed => '認証に失敗しました。もう一度お試しください。';

  @override
  String get appLockTooMany => '失敗が多すぎます。しばらく待ってからもう一度お試しください。';

  @override
  String get appLockUnavailable => 'この端末では画面ロックまたは生体認証がオンになっていません。';

  @override
  String get appLockLockedTitle => 'アプリはロックされています';

  @override
  String get appLockLockedSub => 'ノートを見続けるには認証してください。';

  @override
  String get appLockUnlock => 'ロック解除';

  @override
  String get appLockAuthenticating => '認証中…';

  @override
  String get featureOffText =>
      '運営者がこの機能を一時停止しています。ワークスペースのカレンダーとノートは通常どおり使えます。';

  @override
  String get featureOffRecheck => 'もう一度確認';

  @override
  String get featureOffDetails => 'オフの機能を見る';

  @override
  String get featureOffNeedNet => '再確認にはネットワーク接続が必要です。';

  @override
  String get featureOffFailed => '確認できませんでした。現在の状態は変わりません。';

  @override
  String get privacyStatusNone => 'まだ選択していません。アプリは利用データを何も送信していません。';

  @override
  String get privacyStatusPolicyChanged => 'ポリシーが変更されました。選択内容を見直してください。';

  @override
  String get privacyStatusOff => '利用データを共有していません。アプリは何も送信しません。';

  @override
  String get privacyStatusBoth => '匿名の利用データとクラッシュ報告を共有中です。';

  @override
  String get privacyStatusUsageOnly => '匿名の利用データを共有中です。クラッシュ報告はオフです。';

  @override
  String privacyFeaturesSub(int n) {
    return '$n件の機能がリモートでオフになっています';
  }

  @override
  String privacyCount(int n) {
    return 'この端末に$n件のクラッシュ報告';
  }

  @override
  String get privacyFeatureGcal => 'Googleカレンダー';

  @override
  String get privacyFeatureSync => '同期';

  @override
  String get privacyFeatureNotes => 'ノート';

  @override
  String get privacyFeatureCalendar => 'ワークスペースのカレンダー';

  @override
  String get privacySends1 => 'アプリのバージョン、OS、端末モデル';

  @override
  String get privacySends2 => 'エラーの記録: 関数名とコードの行';

  @override
  String get privacySends3 => '発生時刻、匿名の端末ID';

  @override
  String get privacyNever1 => 'ノートの内容、タイトル、コメント';

  @override
  String get privacyNever2 => 'メール、名前、サインイン用トークン';

  @override
  String featureOffTitle(String name) {
    return '$nameは一時的にオフです';
  }

  @override
  String get logoutDoneTitle => 'サインアウトしました';

  @override
  String get logoutDoneText => 'アカウントのデータはこの端末に残っています。再度サインインすると続けて使えます。';

  @override
  String get logoutCleanText =>
      'すべての変更が同期済みです。アカウントのデータはこの端末に残り、再度サインインすると表示されます。';

  @override
  String get logoutDirtyText =>
      'サーバーに未送信の変更があります。ログアウトしても削除されませんが、送信されるまではこの端末にだけあります。';

  @override
  String get logoutTitle => 'この端末からサインアウトしますか？';

  @override
  String logoutUnsynced(int n) {
    return '未同期の変更が$n件';
  }

  @override
  String get logoutAck => '未送信の変更はこの端末に残り、再度サインインすると送信されることを理解しました';

  @override
  String get logoutSyncing => '同期中…';

  @override
  String get logoutSyncAndOut => '同期してからサインアウト';

  @override
  String get logoutSignOut => 'サインアウト';

  @override
  String get logoutLocalText => 'この端末だけで利用中です。ログアウトしても端末のデータは削除されません。';

  @override
  String get logoutOffText =>
      '同期がオフのため、データはこの端末にだけあります。ログアウトしても削除されません。再ログインすると表示されます。';

  @override
  String get logoutSyncFailed =>
      '同期が完了しませんでした。ログインしたままです。ネットワークを確認して再試行するか、同期センターを開いてください。';

  @override
  String logoutNeedsReview(int n) {
    return '$n 件の変更が拒否または競合しています。同期センターで確認してください';
  }

  @override
  String logoutKeepOut(int n) {
    return '$n 件を端末に残してログアウト';
  }

  @override
  String get settingsSyncDisabled => '同期はオフです';

  @override
  String get settingsSyncLocalOnly => 'この端末のみ';

  @override
  String get logoutCancel => 'キャンセル';

  @override
  String get skeletonCaption => '端末に保存されたデータを表示中…';

  @override
  String get skeletonLoadingNotes => 'ノートを読み込み中';

  @override
  String get commentsTitle => 'コメント';

  @override
  String get commentsBack => 'ノートに戻る';

  @override
  String get commentsBackToList => 'コメント一覧に戻る';

  @override
  String get commentsRetry => '再試行';

  @override
  String get commentsOffline => 'オフライン — コメントは端末に保持され、オンラインになると送信されます';

  @override
  String get commentsUnavailableTitle => 'このバージョンではコメントは利用できません';

  @override
  String get commentsUnavailableText =>
      'ノートはこれまでどおり使えます。コメントは現在、共有ワークスペースでのみ利用できます。個人のワークスペースとロック中のノートにはまだ対応していません。';

  @override
  String get commentsLoadError => 'コメントを読み込めませんでした';

  @override
  String get commentsLoadErrorText => '接続を確認してもう一度お試しください。';

  @override
  String get commentsNoAccessTitle => 'アクセス権がありません';

  @override
  String get commentsNoAccessText => 'このノートを閲覧する権限がないため、コメントは表示されません。';

  @override
  String get commentsToNotes => 'ノート一覧に戻る';

  @override
  String get commentsFilterAll => 'すべて';

  @override
  String get commentsFilterMine => '自分が書いた';

  @override
  String get commentsFilterMentions => '@ 自分宛て';

  @override
  String get commentsFilterOrphan => 'アンカー切れ';

  @override
  String commentsCountOpen(int n) {
    return '未解決 · $n';
  }

  @override
  String commentsCountResolved(int n) {
    return '解決済み · $n';
  }

  @override
  String commentsMeta(int n, String when) {
    return 'コメント$n件 · $when';
  }

  @override
  String get commentsEmptyScope => 'このフィルターに一致するスレッドはありません。';

  @override
  String get commentsOrphanBadge => 'アンカー切れ';

  @override
  String get commentsEmptyTitle => 'コメントはまだありません';

  @override
  String get commentsEmptyText => '段落にコメントを追加して、該当箇所に直接意見を伝えましょう。';

  @override
  String get commentsEmptyResolved => '解決済みのコメントはまだありません。';

  @override
  String get commentsOrphans => '削除された段落へのコメント';

  @override
  String get commentsOrphansHint =>
      '元の段落は削除されましたが、コメントは失われていません。引き続き読み、返信し、解決できます。';

  @override
  String get commentsNewComment => 'コメントを追加';

  @override
  String get commentsViewerHint => 'コメントの閲覧のみ可能です。コメント可以上のロールが追加・返信できます。';

  @override
  String get commentsResolvedBadge => '解決済み';

  @override
  String get commentsDeletedComment => 'コメントは削除されました';

  @override
  String get commentsUnknownAuthor => '元メンバー';

  @override
  String get commentsMe => 'あなた';

  @override
  String get commentsEdited => '編集済み';

  @override
  String get commentsNewTitle => 'コメントを追加';

  @override
  String get commentsPickBlock => 'コメントする段落を選択';

  @override
  String get commentsChangeBlock => '別の段落に紐づける';

  @override
  String get commentsNoBlocks => 'コメントできる段落がまだありません。';

  @override
  String get commentsEmptyBlock => '（空の段落）';

  @override
  String get commentsBodyHint => 'コメントを書く…';

  @override
  String get commentsSend => 'コメントを送信';

  @override
  String get commentsSending => '送信中…';

  @override
  String get commentsInvalid => 'コメントの内容を入力してください。';

  @override
  String get commentsFailed => '送信できませんでした。後でもう一度お試しください。';

  @override
  String get commentsForbidden => 'コメントする権限がありません。';

  @override
  String get commentsThreadTitle => 'コメント';

  @override
  String get commentsThreadNotFound => 'コメントスレッドが見つかりません';

  @override
  String get commentsThreadNotFoundText => 'このスレッドはもうノートにありません。';

  @override
  String get commentsOrphanBanner => '元の段落は削除されました — コメントは残っています';

  @override
  String get commentsAttach => '別の段落に紐づける';

  @override
  String get commentsResolve => '解決済みにする';

  @override
  String get commentsReopen => '再度開く';

  @override
  String get commentsReply => '返信を送信';

  @override
  String get commentsReplyHint => '返信…';

  @override
  String get commentsEdit => '編集';

  @override
  String get commentsDelete => '削除';

  @override
  String get commentsSave => '保存';

  @override
  String get commentsCancel => 'キャンセル';

  @override
  String get commentsEditTitle => 'コメントを編集';

  @override
  String get commentsDeleteTitle => 'このコメントを削除しますか？';

  @override
  String get commentsDeleteText => 'コメントは「コメントは削除されました」に置き換わり、他の返信は残ります。';

  @override
  String get attachmentTitle => '添付ファイル';

  @override
  String get attachmentBack => '戻る';

  @override
  String get attachmentAdd => 'ファイルを追加';

  @override
  String get attachmentOffline =>
      'オフライン — 新しいファイルはキューに入り、オンラインになると自動でアップロードされます';

  @override
  String get attachmentLimits =>
      '1ファイル最大25 MB · PDF、Word、Excel、PowerPoint、画像、テキスト。';

  @override
  String get attachmentViewOnly => '閲覧のみの権限です。ファイルは開けますが、追加や削除はできません。';

  @override
  String get attachmentEmptyTitle => '添付ファイルはまだありません';

  @override
  String get attachmentEmptyText =>
      'PDF、Word、Excel、画像などを添付して、チーム全員で共有しましょう（1ファイル最大25 MB）。';

  @override
  String get attachmentEmptyTextSolo =>
      'PDF、Word、Excel、画像などを添付できます（1ファイル最大25 MB）。';

  @override
  String get attachmentEmptyViewOnly => 'このノートには添付ファイルがまだありません。';

  @override
  String get attachmentErrorTitle => '添付ファイルを読み込めませんでした';

  @override
  String get attachmentRetry => '再試行';

  @override
  String get attachmentWaiting => 'アップロードのためネットワーク接続を待機中';

  @override
  String get attachmentFailed => 'アップロードに失敗しました — ノートには影響ありません';

  @override
  String get attachmentPickerUnavailable => 'このバージョンではファイルの選択は利用できません。';

  @override
  String get attachmentPermDenied =>
      'ファイルへのアクセスが許可されていません。端末の設定で許可してからもう一度お試しください。';

  @override
  String get imageCameraUnsupported =>
      'このバージョンではまだ写真を撮影できません。ライブラリから写真を選んでください。';

  @override
  String get attachmentNoteFallback => 'ノート';

  @override
  String get imageTitle => 'ノート内の画像';

  @override
  String get imageLibrary => 'ライブラリ';

  @override
  String get imageCamera => '写真を撮る';

  @override
  String get imageOffline => 'オフライン — 画像はあなたの端末に表示され、アップロード後に他の人にも表示されます';

  @override
  String get imageHint => '画像をタップで全画面表示 · ダブルタップまたはピンチで拡大。';

  @override
  String get imageViewOnly => '閲覧のみの権限です。画像は見られますが、追加や削除はできません。';

  @override
  String get imageEmptyTitle => '画像はまだありません';

  @override
  String get imageEmptyText =>
      'ライブラリから画像を追加するか新しく撮影して、チーム全員で共有しましょう（1枚最大25 MB）。';

  @override
  String get imageEmptyTextSolo => 'ライブラリから画像を追加するか、新しく撮影できます（1枚最大25 MB）。';

  @override
  String get imageEmptyViewOnly => 'このノートには画像がまだありません。';

  @override
  String get imageErrorTitle => '画像を読み込めませんでした';

  @override
  String get imagePermTitle => 'カメラと写真へのアクセスが必要です';

  @override
  String imagePermText(String app) {
    return '$appは、ノートに画像を挿入するときだけカメラとライブラリを使います。挿入しない限りアップロードされません。システム設定でアクセスをオンにしてから戻ってください — ノートはそのままです。';
  }

  @override
  String get imageLater => 'あとで';

  @override
  String get imageHowToEnable => '有効にする方法';

  @override
  String get imageSettingsHint => 'システム設定でカメラと写真へのアクセスをオンにしてください。';

  @override
  String get imagePickerUnavailable => 'このバージョンでは画像の選択は利用できません。';

  @override
  String get imageDeleted => 'ノートから画像を削除しました';

  @override
  String get imageClose => '閉じる';

  @override
  String get imagePrev => '前の画像';

  @override
  String get imageNext => '次の画像';

  @override
  String get imageZoomIn => '拡大';

  @override
  String get imageZoomOut => '縮小';

  @override
  String get imageDelete => 'ノートから画像を削除';

  @override
  String get commentsRepliesNone => '返信はまだありません';

  @override
  String commentsReplies(int n) {
    return '返信$n件';
  }

  @override
  String commentsResolvedBy(String name) {
    return '$nameが解決しました';
  }

  @override
  String get attachmentCountNone => 'ファイルなし';

  @override
  String attachmentCount(int n, String size) {
    return '$n件のファイル · $size';
  }

  @override
  String attachmentRemoveLabel(String name) {
    return 'ファイル$nameを削除';
  }

  @override
  String attachmentRetryLabel(String name) {
    return '$nameのアップロードを再試行';
  }

  @override
  String attachmentProblemTooLarge(String name) {
    return 'ファイル「$name」は大きすぎます。1ファイル最大25 MBです。';
  }

  @override
  String attachmentProblemTypeNotAllowed(String name) {
    return '「$name」の種類にはまだ対応していません。PDF、Word、Excel、PowerPoint、画像、テキストを選んでください。';
  }

  @override
  String attachmentProblemEmpty(String name) {
    return 'ファイル「$name」は空です（0バイト）。';
  }

  @override
  String get attachmentProblemBadName => 'ファイル名が無効です。名前を変更してもう一度お試しください。';

  @override
  String imageCount(int n) {
    return '画像$n枚';
  }

  @override
  String imageOpen(String name) {
    return '画像$nameを表示';
  }

  @override
  String imageNotImage(String name) {
    return 'ここには画像のみ追加できます。「$name」は画像ではありません。';
  }

  @override
  String get attachmentActionFailed => '実行できませんでした。後でもう一度お試しください。';

  @override
  String get imageDeleteFailed => '画像を削除できませんでした。後でもう一度お試しください。';

  @override
  String get authChooseSignedIn => 'ログインしました';

  @override
  String get authChooseSignedInTrial => 'この端末のみで利用中（アカウント未ログイン）';

  @override
  String get authChooseJoinHintTrial =>
      '試用版にはまだサーバーがないため、招待は開けません。この端末上でワークスペースを作成することはできます。';

  @override
  String get authChooseTitle => 'どのように始めますか？';

  @override
  String get authChooseLead => 'チームでカレンダーとノートを共有するには、ワークスペースが必要です。';

  @override
  String get authChooseLater => 'あとで — まずアプリへ';

  @override
  String get authChooseLaterHint =>
      'ワークスペースに参加するまでは、案内付きの空の画面が表示され、他の人のデータは見られません。';

  @override
  String get authChooseCreate => 'ワークスペースを作成';

  @override
  String get authChooseCreateHint => '新しいチーム向け：名前を付け、色を選び、メンバーを招待します。';

  @override
  String get authChooseJoin => '招待を受け取りました';

  @override
  String get authChooseJoinHint => 'チームメイトから届いた招待リンクを貼り付けてください。';

  @override
  String get authChooseJoinInput => '招待リンクを貼り付け…';

  @override
  String get authChooseJoinOpen => '招待を表示';

  @override
  String get authConsentUserIdSample => '\"a91f…c3e (匿名)\"';

  @override
  String get authConsentNoteTitle => 'ノートのタイトル';

  @override
  String get authConsentNoteBody => 'ノートの内容';

  @override
  String get authConsentComments => 'コメント';

  @override
  String get authConsentEmailName => 'メール、名前';

  @override
  String get authConsentAnonId => '匿名ID';

  @override
  String authConsentTitle(String app) {
    return '$app の改善にご協力いただけますか？';
  }

  @override
  String get authConsentLead => 'どちらを選んでもすべての機能を使えます。選ぶまでは何も送信されません。';

  @override
  String get authConsentOnlyMeasure => '計測するのは次のものだけです';

  @override
  String get authConsentMeasure1 => '開いた画面とタップしたボタン（例：「ノート作成」）';

  @override
  String get authConsentMeasure2 => '端末の機種、OS、アプリのバージョン';

  @override
  String get authConsentMeasure3 => 'メールではなく匿名ID';

  @override
  String get authConsentNeverCollect => '収集しないもの';

  @override
  String get authConsentNever1 => 'ノートの内容とタイトル、コメント';

  @override
  String get authConsentNever2 => '人の名前、メール、ワークスペース名';

  @override
  String get authConsentNever3 => '位置情報、連絡先、写真';

  @override
  String get authConsentWhyTitle => '何のため？';

  @override
  String get authConsentWhyText =>
      'よく使われる機能や途中でやめられる箇所を知り、使いやすく改善するためです。広告には使いません。';

  @override
  String get authConsentWhoTitle => 'データを受け取るのは？';

  @override
  String get authConsentReadPolicy => 'プライバシーポリシーを読む';

  @override
  String get authConsentHideSample => 'サンプルイベントを隠す';

  @override
  String get authConsentShowSample => 'サンプルイベントを見る';

  @override
  String get authConsentFooter =>
      '端末でトラッキングが制限されている場合は、同意を選んでもその設定を常に尊重します。設定 › プライバシーでいつでも変更できます。';

  @override
  String get authConsentDecline => '同意しない';

  @override
  String get authConsentAgree => '同意する';

  @override
  String get authDelConfirmTitle => '削除の確認';

  @override
  String get authDelConfirmCancel => 'キャンセルしてアカウントを残す';

  @override
  String get authDelConfirmVerified => '本人確認済み';

  @override
  String get authDelConfirmVerify => '本人確認';

  @override
  String get authDelConfirmHoldTitle => 'ボタンを長押ししてアカウントを削除';

  @override
  String get authDelConfirmHoldHint => '約2秒間押し続けてください。途中で離すとキャンセルされます';

  @override
  String get authDelConfirmTypeInstead => '長押しできませんか？代わりに入力で確認';

  @override
  String get authDelConfirmTypePrompt => '「削除」と入力して確認';

  @override
  String get authDelConfirmWord => '削除';

  @override
  String get authDelConfirmFinal => 'アカウントを完全に削除';

  @override
  String get authDelConfirmReauth => 'Googleで再ログイン';

  @override
  String get authDelStepVerify => '確認';

  @override
  String get authDelStepHold => '長押しで削除';

  @override
  String get authDelHoldLabel => '長押ししてアカウントを削除';

  @override
  String get authDelDone1 => '試用版：実際には何も削除されず、この端末からログアウトしただけです';

  @override
  String get authDelDone2 => 'このビルドにはサーバーがないため、ログイン権限は取り消されていません';

  @override
  String get authDelDoneTitle => 'アカウントを削除しました';

  @override
  String authDelDoneLead(String app) {
    return 'この端末からログアウトしました。$app をご利用いただきありがとうございました。';
  }

  @override
  String get authDelTrialBefore => '試用版：実際には何も削除されず、この端末からログアウトするだけです';

  @override
  String get authDelDoneTitleTrial => 'ログアウトしました（試用版）';

  @override
  String authDelDoneLeadTrial(String app) {
    return '試用版にはサーバーがないため、アカウントは削除されていません。この端末からログアウトしただけです。$app をご利用いただきありがとうございました。';
  }

  @override
  String get authDelDoneNote => '気が変わった場合は再登録できますが、新しいアカウントになり、以前のデータは復元できません。';

  @override
  String get authDelDoneBack => 'ログイン画面へ戻る';

  @override
  String get authDelInfo0Title => 'あなた個人のノート、予定、タスクが削除されます';

  @override
  String get authDelInfo0Text =>
      'サーバー上の個人ワークスペースにあるノート、予定、タスク、タグ、テンプレート、フォルダは完全に削除され、元に戻せません。コピーを残すには、下の「先にデータをエクスポート」を選んでください。';

  @override
  String get authDelInfo1Title => 'プロフィール、写真、メールが削除されます';

  @override
  String get authDelInfo1Text =>
      '名前、アイコン、メール、個人設定がシステムから削除されます。このアカウントで再ログインすることはできません。';

  @override
  String get authDelInfo2Title => 'すべてのワークスペースから外されます';

  @override
  String get authDelInfo2Text =>
      'すべての共有ワークスペースから退出します。あなたがオーナーのワークスペースは、先にオーナー権限の移譲か削除が必要です（次のステップ）。';

  @override
  String get authDelInfo3Title => 'あなたが作成した内容はチームに残ります';

  @override
  String get authDelInfo3Text =>
      '共有ワークスペースで書いたノートとコメントは、チームの作業が失われないよう残ります。あなたの名前は「元メンバー」と表示されます。';

  @override
  String get authDelInfo4Title => 'このログイン方法は使えなくなります';

  @override
  String get authDelInfo4Text =>
      'Appleでログインしている場合、アプリに付与したAppleでサインインの権限は取り消されます。取り消しに失敗すると削除は中断され、再試行できます。Googleログインはアカウント削除により使えなくなるだけです。';

  @override
  String get authDelInfo5Title => 'ログアウトされますが、端末のデータは残ります';

  @override
  String get authDelInfo5Text =>
      'この端末からログアウトされます。端末にあるデータは消去されません。削除されるのはサーバー上のデータだけです。サーバーでの完全削除はプライバシーポリシーに従います。';

  @override
  String get authDelInfoTitle => 'アカウントを削除';

  @override
  String get authDelInfoKeep => 'アカウントを残す';

  @override
  String get authDelInfoContinue => '削除を続ける';

  @override
  String get authDelInfoHeading => '削除する前にご確認ください';

  @override
  String get authDelInfoLead => 'この操作は元に戻せません。各項目をタップして詳細を確認してください。';

  @override
  String get authDelInfoExportAsk => 'データのコピーを残しますか？';

  @override
  String get authDelInfoExport => '先にデータをエクスポート';

  @override
  String authDelInfoAccount(String email) {
    return 'アカウント $email を削除しようとしています。';
  }

  @override
  String get authDelOwnerTitle => 'ワークスペースの対応';

  @override
  String get authDelOwnerCancel => 'キャンセル';

  @override
  String get authDelOwnerContinue => '続ける';

  @override
  String get authDelOwnerBanner =>
      'オーナーのため、まだアカウントを削除できません。各ワークスペースにはオーナーが必要です。権限を移すか、ワークスペースを削除してください。';

  @override
  String get authDelOwnerAllDone => 'すべて完了';

  @override
  String get authDelOwnerSub => '各ワークスペースにはオーナーが必要です。または削除してください';

  @override
  String get authDelOwnerTransfer => '権限を移す';

  @override
  String get authDelOwnerDelete => 'ワークスペースを削除';

  @override
  String get authDelOwnerRoleEditor => '編集者';

  @override
  String get authAuthBack => '戻る';

  @override
  String get authIntroTitle1 => 'チームでノートを共有';

  @override
  String get authIntroTitle2 => 'カレンダーとノートが一体に';

  @override
  String get authIntroTitle3 => 'オフラインでも作業できる';

  @override
  String get authIntroText1 => '同期をオンにすると、ワークスペースの全員が同じ内容を見られます。';

  @override
  String get authIntroText2 => 'すべてのイベントにノートページが付属：議題、決定事項、タスク。';

  @override
  String get authIntroText3 => 'そのまま書いて編集するだけ。同期がオンなら、オンライン時に変更が自動で送信されます。';

  @override
  String get authIntroSkip => 'スキップ';

  @override
  String get authIntroStart => 'はじめる';

  @override
  String get authIntroNext => '次へ';

  @override
  String get authDemoAvatarJa => '田';

  @override
  String get authDemoMeetingTitle => 'Q4計画会議';

  @override
  String get authDemoMeetingGoal => '目標：12月15日までにベータ版をリリース';

  @override
  String get authDemoJaComment => '日本語UIの確認お願い';

  @override
  String get authIntroEventLine => '09:00  Q4計画会議';

  @override
  String get authDemoRoom => 'ロータスルーム · 3F';

  @override
  String get authIntroEventNotes => 'イベントのノート';

  @override
  String get authDemoTask1 => 'スコープを確定';

  @override
  String get authDemoTask2 => 'Kumaに見積もりを送る';

  @override
  String get authDemoJaTask => '議事録を共有する';

  @override
  String get authIntroSynced => '同期済み';

  @override
  String get authIntroOnline => 'オンライン';

  @override
  String get authIntroTryOffline => 'オフラインにしてみる';

  @override
  String get authLegalTabPrivacy => 'プライバシー';

  @override
  String get authLegalTabTerms => '利用規約';

  @override
  String get authLegalTabSupport => 'サポート';

  @override
  String get authLegalP1Title => '収集する情報';

  @override
  String get authLegalP1Text =>
      '許可した場合のGoogle/Appleアカウントの名前・メール・写真、作成したノートと予定、同期に必要な端末情報。';

  @override
  String get authLegalP2Title => 'データの利用目的';

  @override
  String get authLegalP2Text =>
      'アプリの運用（ログイン、同期、通知）のみに使用します。データを販売したり、ノートの内容を広告に使うことはありません。';

  @override
  String get authLegalP3Title => '共有先';

  @override
  String get authLegalP3Text =>
      '同じワークスペースのメンバーは、ロールに応じて内容を閲覧できます。インフラ事業者は契約の範囲でのみデータを処理します。';

  @override
  String get authLegalP4Title => 'あなたの権利とデータの削除';

  @override
  String get authLegalP4Text =>
      'データのエクスポートとアカウント削除は、アプリで行えます。削除完了までの期間はプライバシーポリシーに従います。';

  @override
  String get authLegalT1Title => '規約への同意';

  @override
  String get authLegalT1Text =>
      'ログインしてアプリを利用すると、本規約に同意したものとみなされます。同意しない場合は、アプリを利用しないでください。';

  @override
  String get authLegalT2Title => 'アカウントとワークスペース';

  @override
  String get authLegalT2Text => 'アカウントの管理はご自身の責任です。オーナーがワークスペースのメンバーと権限を管理します。';

  @override
  String get authLegalT3Title => 'あなたのコンテンツ';

  @override
  String get authLegalT3Text =>
      'コンテンツはあなたとチームのものです。違法な内容や他人への嫌がらせとなる内容を投稿しないでください。';

  @override
  String get authLegalT4Title => '終了と変更';

  @override
  String get authLegalT4Text =>
      'アカウントはいつでも削除できます。規約に重要な変更がある場合は、事前にアプリでお知らせします。';

  @override
  String get authLegalS1Title => 'サポートへの連絡';

  @override
  String get authLegalS1Text =>
      '下記のバージョン番号を添えてメールをお送りください。対応が早くなります。ベトナム語、英語、日本語に対応（営業時間内）。';

  @override
  String get authLegalS1TextNoEmail =>
      'このバージョンにはまだサポート用メールアドレスがありません。用意でき次第ここに表示します。ご連絡の際は下記のバージョン番号を添えてください。';

  @override
  String get authLegalS2Title => '不適切なコンテンツの報告';

  @override
  String get authLegalS2Text =>
      '不適切なコンテンツやユーザーを見つけましたか？アプリ内からの報告送信は、このバージョンではまだ利用できません。';

  @override
  String get authLegalS3Text =>
      'アプリ（プロフィール › アカウントを削除）で削除します。端末がない場合は、別の端末にアプリを入れ直してログインしてから削除してください。Webからの削除リクエストはまだ利用できません。';

  @override
  String get authLegalTitle => '法務とサポート';

  @override
  String get authLegalDraftNote =>
      'これは草案であり、正式な文書ではありません。正式版ができたら、この内容は差し替えられます。ページはアプリの表示言語で開きます。';

  @override
  String get authLegalUpdated => '最終更新：2026年10月25日（草案）';

  @override
  String get authLegalAddressNote => 'テスト用アドレス — 本番ドメイン待ち';

  @override
  String get authLegalCopyEmail => 'メールアドレスをコピー';

  @override
  String authLegalCopyVersion(String v) {
    return 'バージョンをコピー：$v';
  }

  @override
  String authLegalCopiedVersion(String v) {
    return 'バージョン $v をコピーしました';
  }

  @override
  String get authLoginErrNetwork => 'ネットワークに接続されていません。接続を確認してもう一度お試しください。';

  @override
  String get authLoginErrDeleted => 'このアカウントは削除されました。';

  @override
  String get authLoginErrExpired => 'セッションの有効期限が切れました。もう一度ログインしてください。';

  @override
  String get authLoginErrUnknown => 'ログインできませんでした。もう一度お試しください。';

  @override
  String get authLoginTitle => 'ようこそ';

  @override
  String get authLoginLead => 'ログインして、チーム全員でカレンダーとノートを見られるようにしましょう。';

  @override
  String get authLoginLocalButton => 'この端末で使う';

  @override
  String get authLoginLocalNote =>
      'ノートとデータはこの端末にのみ保存され、まだクラウドには同期されません。アカウントでのログインは、同期に対応した時点で利用できます。';

  @override
  String get authLoginAgreePre => '続行すると、';

  @override
  String get authLoginAnd => 'と';

  @override
  String get authLoginPrivacyLink => 'プライバシーポリシー';

  @override
  String get authProfileTzHanoi => 'ハノイ · Asia/Ho_Chi_Minh (UTC+7)';

  @override
  String get authProfileTzTokyo => '東京 · Asia/Tokyo (UTC+9)';

  @override
  String get authProfileTitle => 'プロフィール';

  @override
  String get authProfileName => '表示名';

  @override
  String get authProfileEmailHelp => 'Googleアカウントから取得しており、ここでは編集できません。';

  @override
  String get authProfileLanguage => '言語';

  @override
  String get authProfileLanguageHelp => '設定 › 言語と同じ値です。';

  @override
  String get authProfileTz => 'タイムゾーン';

  @override
  String get authProfileAccountHead => 'アカウント';

  @override
  String get authProfileLogout => 'ログアウト';

  @override
  String get authProfileUndo => '元に戻す';

  @override
  String get authProfileSave => '保存';

  @override
  String get authProfileSaved => 'プロフィールを保存しました';

  @override
  String get authProfileNotShared => 'この端末に保存しました。オンラインになるとアカウントの名前が自動で更新されます';

  @override
  String get authProfileNameEmpty => '表示名を入力してください';

  @override
  String get authProfileNameTooLong => '名前が長すぎます（最大40文字）';

  @override
  String get authExpiredDeletedTitle => 'アカウントは存在しません';

  @override
  String get authExpiredTitle => 'セッションの有効期限が切れました';

  @override
  String get authExpiredDeletedLead =>
      'このアカウントは削除されたため続行できません。別のアカウントでログインできます。';

  @override
  String get authExpiredLead => '続けるには再度ログインしてください。数秒で完了します。';

  @override
  String get authExpiredKept => '端末内のデータは残っています。未同期の変更がある場合は、再ログイン後に送信されます。';

  @override
  String get authExpiredSigningIn => 'ログイン中…';

  @override
  String get authExpiredContinueWith => '続ける：';

  @override
  String get authExpiredOther => '別の方法でログイン';

  @override
  String get authExpiredFooter => '安全のため、長時間使われないと再度確認します。';

  @override
  String authWelcomeTitle(String app) {
    return '$app へようこそ';
  }

  @override
  String get authWelcomeLead =>
      'チーム全員のためのカレンダーとノート — ノートを共有し、一緒に予定を立て、オフラインでも作業できます。';

  @override
  String get authWelcomeDate => '2026年10月21日 水曜日 · 14:30';

  @override
  String get authWelcomeLangLabel => '言語：';

  @override
  String get authWelcomeChangeLang => '言語を変更';

  @override
  String get authWelcomeLangHint => '端末の言語に合わせて選択済みです。別の言語をタップすると、すぐに試せます。';

  @override
  String get authWelcomeLangNote => '書いたノートはそのまま保たれ、翻訳されません。設定で変更できます。';

  @override
  String get authWelcomeToday => '今日';

  @override
  String get authWelcomeNotes => 'ノート';

  @override
  String get authWelcomeNotesCount => 'ノート3件';

  @override
  String get authWelcomeRow1Sub => 'タスク：見積もりを送る';

  @override
  String get authDemoJaNote => '顧客インタビューまとめ';

  @override
  String get authWelcomeCreate => 'ノートを作成';

  @override
  String get authSignInGoogle => 'Googleでログイン';

  @override
  String get authSignInApple => 'Appleでログイン';

  @override
  String get authLoginAgreePost => 'に同意したことになります。';

  @override
  String authDelOwnerRemain(int n) {
    return '対応が必要なもの：$n件';
  }

  @override
  String authConsentIncluded(String label) {
    return '$label：あり';
  }

  @override
  String authConsentNotIncluded(String label) {
    return '$label：なし';
  }

  @override
  String get syncConflictDoneTitle => 'この競合は処理済みです';

  @override
  String get syncConflictDoneBody => 'ここでマージするものはありません。';

  @override
  String get syncBack => '戻る';

  @override
  String get syncMergeTitle => '変更をマージ';

  @override
  String get syncConflictLabel => '競合';

  @override
  String get syncConflictLoadFail => '競合を開けませんでした';

  @override
  String get syncYourChangesSafe => '変更はこの端末に安全に保存されています。';

  @override
  String get syncRetry => 'もう一度試す';

  @override
  String get syncLater => 'あとで';

  @override
  String get syncSaveMerge => 'マージ版を保存';

  @override
  String get syncMergedTitle => 'マージが完了しました';

  @override
  String get syncMergedBody => 'マージ版はこの端末に保存され、オンラインになるとサーバーへ送信されます。';

  @override
  String get syncMergeSaveFail => 'マージ版を保存できませんでした。もう一度お試しください。';

  @override
  String get syncPillMine => 'あなたの分';

  @override
  String get syncPillTheirs => 'チームメイトの分';

  @override
  String get syncPillAuto => '自動マージ';

  @override
  String get syncPanelMineTitle => 'あなたの版';

  @override
  String get syncPanelMineSub => 'この端末での変更';

  @override
  String get syncPanelTheirsTitle => 'チームメイトの版';

  @override
  String get syncPanelTheirsSub => 'サーバー上の版';

  @override
  String get syncKeptAll => '件の編集がすべてマージ版に含まれています。失われた文字はありません';

  @override
  String get syncKeptSome => '件の編集がマージ版に含まれています。残りは含まれません。';

  @override
  String get syncReviewHint => '保存する前に、上のタブであなたの版とチームメイトの版を確認できます。';

  @override
  String get syncTabMerge => 'マージ版';

  @override
  String get syncTheirsInitial => 'チ';

  @override
  String get syncMineInitial => '私';

  @override
  String get syncOverlapChip => '重複';

  @override
  String get syncMergePanelTitle => 'マージ版（保存されます）';

  @override
  String get syncMergePanelSub => '重複部分のマージ方法を選択';

  @override
  String get syncKeepBoth => '両方を残す';

  @override
  String get syncPendingAllSentTitle => 'すべての変更を送信しました';

  @override
  String get syncBackToCenter => '同期センターへ戻る';

  @override
  String get syncWaitNetwork => 'ネットワーク待ち';

  @override
  String get syncSending => '送信中…';

  @override
  String get syncSyncNow => '今すぐ同期';

  @override
  String get syncPendingOfflineBanner => 'オフライン — 変更はキューにあります';

  @override
  String get syncPendingOnlineBanner => 'オンライン — 自動で同期します';

  @override
  String get syncQueueTitle => 'キュー';

  @override
  String get syncQueueLoadFail => 'キューを読み込めませんでした';

  @override
  String get syncQueueLoadFailBody => '変更はこの端末に安全に保存されています。数秒後にもう一度お試しください。';

  @override
  String get syncPendingTitle => '未同期の変更';

  @override
  String get syncPendingKeptNote =>
      '変更はこの端末に保持されます。アプリを閉じても、電池が切れても、再起動しても失われません。';

  @override
  String get syncDiscardTitle => 'この内容を破棄しますか？';

  @override
  String get syncDiscardBody => '入力した内容はこの端末から削除され、元に戻せません。';

  @override
  String get syncDiscard => '破棄';

  @override
  String get syncCancel => 'キャンセル';

  @override
  String get syncRejKeptTitle => '新しいノートを作成しました';

  @override
  String get syncRejDiscardedTitle => '変更を破棄しました';

  @override
  String get syncRejKeptBody => '内容は新しいノートとして保持され、オンラインになるとサーバーへ送信されます。';

  @override
  String get syncRejDiscardedBody => '内容をこの端末から削除しました。';

  @override
  String get syncOpenNewNote => '新しいノートを開く';

  @override
  String get syncRejDoneTitle => 'この変更は処理済みです';

  @override
  String get syncRejDoneBody => 'ここで必要な操作はありません。';

  @override
  String syncRejTitle(String title) {
    return '変更「$title」は適用されませんでした';
  }

  @override
  String get syncRejReasonPermission =>
      'このワークスペースを編集する権限がなくなりました。必要なら内容をコピーするか、オーナーに権限の復元を依頼してください。';

  @override
  String get syncRejReasonLocked =>
      'ノートがロックされているため、端末の外には送信されませんでした。必要なら内容をコピーしてから、変更を破棄してください。';

  @override
  String get syncRejReasonGone =>
      'この項目はサーバーにありません。ほかの人が削除した可能性があります。必要な内容を残してから破棄してください。';

  @override
  String get syncRejReasonPurged => 'この項目は別の場所で完全に削除されました。必要な内容を残してから破棄してください。';

  @override
  String get syncRejReasonTooLarge =>
      '内容が大きすぎて同期できません（上限は約900KB）。短いノートに分けてください。';

  @override
  String get syncRejReasonApp =>
      'アプリがこの変更を送信できませんでした。アプリを更新してください。内容は端末に残っています。';

  @override
  String get syncRejReasonInvalidData =>
      'サーバーがこの変更のデータを受け付けられないため、同期されませんでした。内容は端末に残っています。必要ならコピーするか、アプリを更新してもう一度編集してください。';

  @override
  String get syncRejReasonUnexpected =>
      'この変更の送信中にエラーが繰り返し発生したため、いったん保留にしました。内容は端末に残っています。アプリを更新してから、もう一度送信してください。';

  @override
  String get syncRejReasonUnknown =>
      'サーバーがこの変更を受け付けませんでした。内容は端末に残っています。必要ならコピーして、もう一度編集してください。';

  @override
  String syncRejTechDetail(String code) {
    return '技術情報：$code';
  }

  @override
  String get syncRejDefaultReason => 'サーバーがこの変更を受け付けませんでした。';

  @override
  String get syncRejOthersOk => 'ほかの変更は通常どおり同期されます。';

  @override
  String get syncRejActionFail => '実行できませんでした。内容はこの端末に安全に保存されています。もう一度お試しください。';

  @override
  String get syncRejContentHeader => '入力した内容';

  @override
  String get syncRejNoText => '表示できるテキストがありません。';

  @override
  String get syncRejChoose => '入力した内容は削除していません。保存先を選んでください。';

  @override
  String get syncRejectedTitle => '拒否された変更';

  @override
  String get syncRejLoadFail => 'この変更を開けませんでした';

  @override
  String get syncRejLoadFailBody => '内容はこの端末に安全に保存されています。';

  @override
  String get syncKeepPersonal => '個人スペースに保存';

  @override
  String get syncRejKeptPersonalTitle => '個人スペースに保存しました';

  @override
  String get syncRejKeptPersonalBody =>
      '内容は添付ファイルとともに個人スペースの新しいノートになり、オンラインになるとアカウントに送信されます。チームのノートはそのままです。';

  @override
  String get syncKeepMine => '自分の版を残す';

  @override
  String get syncCopy => 'コピー';

  @override
  String get syncCopied => '内容をコピーしました';

  @override
  String get syncStatusLoadFail => '同期状況を読み込めませんでした';

  @override
  String get syncCenterTitle => '同期センター';

  @override
  String get syncSyncingBtn => '同期中…';

  @override
  String get syncRecheck => '再確認';

  @override
  String get syncWaitingSection => '待機中の変更';

  @override
  String get syncWaitingNone => '待機中の変更はありません';

  @override
  String get syncNeedsReviewSection => '要確認';

  @override
  String get syncUnsyncedQueueRow => '未同期のキュー';

  @override
  String get syncKeptSafeSub => 'この端末に安全に保持';

  @override
  String get syncConflictsRow => 'マージが必要な競合';

  @override
  String get syncConflictsRowSub => '何も失わないようマージ';

  @override
  String get syncRejectedRowSub => '多くは編集権限がなくなったため';

  @override
  String authDelSharedBlocked(String names) {
    return 'あなたがオーナーのワークスペース：$names。アカウントを削除する前に、オーナー権限を譲渡するか削除してください。';
  }

  @override
  String authDelSharedPending(String names) {
    return '削除待ち：$names。アカウントを削除すると、この削除は誰も取り消せません。';
  }

  @override
  String get syncRejectedSharedSub => '共有ワークスペースの変更を含みます。この端末に保存されています';

  @override
  String get syncOnDeviceSection => 'この端末のデータ';

  @override
  String get syncViewOfflineRow => 'オフラインで閲覧可能';

  @override
  String get syncViewOfflineSub => 'この端末に保存済みのノートとカレンダー';

  @override
  String get syncNeedsNetRow => 'ネットワークが必要な操作';

  @override
  String get syncNeedsNetSub => 'すぐできる操作を事前に確認';

  @override
  String get syncEntNoteLower => 'ノート';

  @override
  String get syncEntNote => 'ノート';

  @override
  String get syncEntEventLower => 'イベント';

  @override
  String get syncEntEvent => 'イベント';

  @override
  String get syncEntTaskLower => 'タスク';

  @override
  String get syncEntTask => 'タスク';

  @override
  String get syncEntFolderLower => 'フォルダ';

  @override
  String get syncEntFolder => 'フォルダ';

  @override
  String get syncEntFoldersLower => 'フォルダの順序';

  @override
  String get syncEntFolders => 'フォルダの順序';

  @override
  String get syncEntTagLower => 'タグ';

  @override
  String get syncEntTag => 'タグ';

  @override
  String get syncEntTemplateLower => 'テンプレート';

  @override
  String get syncEntTemplate => 'テンプレート';

  @override
  String get syncEntCommentLower => 'コメント';

  @override
  String get syncEntComment => 'コメント';

  @override
  String get syncEntMemberLower => 'メンバー';

  @override
  String get syncEntMember => 'メンバー';

  @override
  String get syncOpChange => '変更';

  @override
  String get syncOpCreateNew => '新規作成';

  @override
  String get syncOpUpdate => '更新';

  @override
  String get syncOpDelete => '削除';

  @override
  String get syncOpRestore => 'ゴミ箱から復元';

  @override
  String get syncOpToTrash => 'ゴミ箱へ移動';

  @override
  String get syncOpDeleteForever => '完全に削除';

  @override
  String get syncOpReorder => '並べ替え';

  @override
  String get syncOpMergeTag => '別のタグに統合';

  @override
  String get syncOpRoleChange => 'ロールを変更';

  @override
  String syncOpRoleChangeTo(String role) {
    return 'ロールを$roleに変更';
  }

  @override
  String syncOpCreateNoun(String noun) {
    return '$nounを作成';
  }

  @override
  String syncOpEditNoun(String noun) {
    return '$nounを編集';
  }

  @override
  String syncOpDeleteNoun(String noun) {
    return '$nounを削除';
  }

  @override
  String syncHeadConflicts(int n) {
    return '競合$n件';
  }

  @override
  String syncHeadRejected(int n) {
    return '拒否された変更$n件';
  }

  @override
  String syncHeadBoth(String c, String r) {
    return '$cと$rの対応をお待ちしています。';
  }

  @override
  String syncHeadConflictsOnly(String c) {
    return '$cの対応をお待ちしています。';
  }

  @override
  String syncHeadRejectedOnly(String r) {
    return '$rの確認をお待ちしています。';
  }

  @override
  String get syncHeadNeedsReview => '確認が必要な変更があります';

  @override
  String syncHeadPending(int n) {
    return '送信待ちの変更$n件';
  }

  @override
  String get syncHeadPendingText => '接続が安定すると自動で送信されます。今すぐ送信することもできます。';

  @override
  String get syncHeadSyncingText => '変更を送受信中です。そのままアプリをお使いください。';

  @override
  String get syncHeadSynced => '同期済み';

  @override
  String get syncHeadSyncedText => 'すべての変更がサーバーに反映されました。安心してアプリを閉じられます。';

  @override
  String get syncHeadOffline => 'オフラインです';

  @override
  String syncHeadOfflineWaiting(int n) {
    return 'オンラインになると変更が同期されます。待機中の変更：$n件。';
  }

  @override
  String get syncHeadOfflineNone => 'オンラインになると変更が同期されます。現在、待機中の変更はありません。';

  @override
  String get syncHeadError => '同期できませんでした';

  @override
  String get syncHeadErrorText => 'サーバーに接続できませんでした。変更はこの端末に安全に保存されており、再試行されます。';

  @override
  String get syncLastNever => 'まだ同期していません';

  @override
  String get syncLastJustNow => '最終同期：たった今';

  @override
  String syncLastToday(String label) {
    return '今日 $label';
  }

  @override
  String get syncLastYesterday => '昨日';

  @override
  String syncLastSynced(String when) {
    return '最終同期：$when';
  }

  @override
  String get syncPHeadNone => '送信待ちの変更はありません';

  @override
  String get syncPHeadNoneReview => '一部の変更は同期センターでの確認が必要です。';

  @override
  String get syncPHeadAllSynced => 'すべて同期済み';

  @override
  String get syncPHeadAllSyncedText => '待機中の変更はありません。';

  @override
  String get syncPHeadSyncingText => '変更をサーバーへ送信中です。そのままアプリをお使いください。';

  @override
  String syncPHeadOffline(int n) {
    return 'ネットワーク待ちの変更$n件';
  }

  @override
  String get syncPHeadOfflineText => 'オフラインです。オンラインになると変更が同期されます。';

  @override
  String get syncPHeadError => '送信できませんでした';

  @override
  String get syncPHeadErrorText => '変更はこの端末に安全に保存されており、再試行されます。';

  @override
  String get syncPHeadPendingText => '接続が安定すると自動で送信されます。';

  @override
  String syncAttemptsSuffix(String subtitle, int n) {
    return '$subtitle · $n回試行';
  }

  @override
  String get syncChipSending => '送信中';

  @override
  String get syncChipError => 'エラー · 再試行します';

  @override
  String get syncChipWaiting => '送信待ち';

  @override
  String syncConflictIntro(String title, int n) {
    return 'あなたとチームメイトが、どちらかがオフラインの間に「$title」を編集しました。失われた文字はありません。重複している$nか所のマージ方法を選ぶだけです。';
  }

  @override
  String get gcalSettingsTitle => 'Googleカレンダー';

  @override
  String get gcalBack => '戻る';

  @override
  String get gcalReadOnlyChip => '読み取り専用';

  @override
  String get gcalUnavailableTitle => 'Googleカレンダーはまだ利用できません';

  @override
  String get gcalUnavailableText =>
      'この機能はこのバージョンではまだ利用できません。ワークスペースのカレンダーとノートは通常どおり使えます。';

  @override
  String get gcalBack2 => '設定に戻る';

  @override
  String get gcalIntroTitle => 'アプリ内でGoogleカレンダーを表示';

  @override
  String get gcalIntroText =>
      '今お使いのカレンダーはそのまま。Googleの予定はワークスペースのカレンダーの隣に表示され、あなただけが見られます。';

  @override
  String get gcalOneWay => '一方向：予定はGoogleからアプリへ流れ、逆には流れません。';

  @override
  String get gcalStepsHead => '3ステップ、タップは1回';

  @override
  String get gcalStep1Title => 'Googleのページで同意';

  @override
  String get gcalStep1Text => '求められる権限が正確に表示されます：カレンダーの閲覧のみ。';

  @override
  String get gcalStep2Title => 'アプリはカレンダーを読み取るだけ';

  @override
  String get gcalStep2Text => 'Google上の予定を編集・削除・作成することはありません。';

  @override
  String get gcalStep3Title => '表示するカレンダーを選択';

  @override
  String get gcalStep3Text => 'カレンダー上のGoogleレイヤーはいつでもオン・オフできます。';

  @override
  String get gcalWillHead => 'アプリができること';

  @override
  String get gcalWill1 => '予定の名前・時間・場所を表示';

  @override
  String get gcalWill2 => 'あなただけに表示';

  @override
  String get gcalWillNotHead => 'アプリがしないこと';

  @override
  String get gcalWillNot1 => 'Googleの予定の編集・削除・作成';

  @override
  String get gcalWillNot2 => 'チームメイトにカレンダーを見せる';

  @override
  String gcalScopeNote(String scope) {
    return '要求する権限：カレンダーの読み取りのみ · $scope';
  }

  @override
  String get gcalContinueGoogle => 'Googleへ進む';

  @override
  String get gcalLater => 'あとで';

  @override
  String get gcalNeedNetConnect => '接続するにはネットワークが必要です。';

  @override
  String get gcalNeedNetReconnect => '再接続するにはネットワークが必要です。';

  @override
  String get gcalConnectFailed => '接続できませんでした。ネットワークを確認してもう一度お試しください。';

  @override
  String get gcalCancelledTitle => 'Googleカレンダーは未接続です';

  @override
  String get gcalCancelledText =>
      'Googleの画面でキャンセルしたため、接続は作成されていません。カレンダーに変更はありません。';

  @override
  String get gcalRetry => 'もう一度試す';

  @override
  String get gcalBlockedTitle => 'このアカウントは接続できません';

  @override
  String get gcalBlockedText =>
      '組織のGoogle管理者がこのアプリをブロックしています。アプリやあなたの問題ではありません。';

  @override
  String get gcalBlockedHint => '別の個人用Googleアカウントを試すか、組織の管理者にアプリの許可を依頼してください。';

  @override
  String get gcalOtherAccount => '別のアカウントを使う';

  @override
  String get gcalConnectedTitle => 'Googleアカウントを接続しました';

  @override
  String get gcalPickHead => '表示するカレンダーを選択';

  @override
  String get gcalPickHint => 'この選択はカレンダーでいつでも変更できます。';

  @override
  String get gcalOnlyMe => 'これらのカレンダーはあなただけが見られます。チームメイトも管理者も見られません。';

  @override
  String get gcalViewOnCalendar => 'カレンダーで見る';

  @override
  String get gcalDisconnectLink => 'Googleカレンダーの接続を解除';

  @override
  String gcalSelectedCount(int n, int total) {
    return '$n/$total件のカレンダーを表示中';
  }

  @override
  String get gcalErrorScreenTitle => 'Googleカレンダーの接続に問題があります';

  @override
  String get gcalErrorTitleExpired => '接続の有効期限が切れました';

  @override
  String get gcalErrorTitleRevoked => 'アクセス権が取り消されました';

  @override
  String get gcalErrorTitleOther => 'Googleで問題が発生しています';

  @override
  String get gcalErrorTextExpired =>
      'Googleが再度の同意を求めています。読み込み済みの予定は残っていますが、古い可能性があります。';

  @override
  String get gcalErrorTextRevoked =>
      'あなたまたはGoogleがアプリの権限を取り消しました。再接続するとGoogleカレンダーを引き続き表示できます。';

  @override
  String get gcalErrorTextOther =>
      '今はGoogleカレンダーを読み込めません。読み込み済みの予定は残っていますが、古い可能性があります。';

  @override
  String get gcalWorkspaceOk =>
      'ワークスペースのカレンダーとノートは通常どおり使えます。この問題はGoogleカレンダーのレイヤーにのみ影響します。';

  @override
  String get gcalHideStale => '古い可能性のあるGoogleの予定を隠す';

  @override
  String get gcalHideStaleHint => 'または今のように薄く表示し、警告マークを付けます。';

  @override
  String get gcalToCalendar => 'カレンダーに戻る';

  @override
  String get gcalReconnect => '再接続';

  @override
  String get gcalReconnectHint =>
      'Googleに移動して、カレンダー読み取り権限に再度同意します。選択済みのカレンダーはそのままです。';

  @override
  String get gcalDropIt => '使わない — 接続を解除';

  @override
  String get gcalReconnectFailed => '再接続できませんでした。以前のデータは残っています。';

  @override
  String get gcalDisconnectTitle => 'Googleカレンダーの接続を解除';

  @override
  String get gcalNotConnected => 'Googleカレンダーは未接続です';

  @override
  String get gcalNotConnectedText => '解除するものはありません。設定からいつでも再接続できます。';

  @override
  String gcalConnectedSince(int d, int m, int y) {
    return '$y/$m/$dから接続 · 読み取り専用';
  }

  @override
  String get gcalWhenHead => '接続を解除すると';

  @override
  String get gcalCons1Title => 'アプリがGoogleから得た権限を返上します';

  @override
  String get gcalCons1Text => 'トークンが削除され、アプリはカレンダーを読み取れなくなります。';

  @override
  String get gcalCons2Title => '保存済みのGoogleカレンダーのデータを削除します';

  @override
  String get gcalCons2Text => 'この端末とアプリのサーバーから削除されます。';

  @override
  String get gcalCons3Title => 'Googleカレンダーのレイヤーがカレンダーからなくなります';

  @override
  String get gcalCons3Text => 'Googleの予定はワークスペースのカレンダーの隣に表示されなくなります。';

  @override
  String get gcalCons4Title => '変わらないもの：Google上のカレンダーとチームのカレンダー';

  @override
  String get gcalCons4Text => '削除される予定はありません。';

  @override
  String get gcalOfflineNote =>
      'オフライン — この端末のデータはすぐ削除され、Google側の権限取り消しはオンライン時に行われます。';

  @override
  String get gcalKeep => '接続を維持';

  @override
  String get gcalConfirmTitle => 'Googleカレンダーの接続を解除しますか？';

  @override
  String get gcalConfirmText =>
      'アプリは権限を返上し、この端末とサーバーのGoogleカレンダーのデータを削除します。Google上のカレンダーには影響しません。';

  @override
  String get gcalCancel => 'キャンセル';

  @override
  String get gcalConfirmDisconnect => '接続を解除';

  @override
  String get gcalDisconnectedToast => 'Googleカレンダーの接続を解除しました';

  @override
  String get gcalRevokePendingToast =>
      'この端末のデータを削除しました。Google側の権限取り消しはオンライン時に行われます。';

  @override
  String get gcalOverlayTitle => 'Googleレイヤー付きカレンダー';

  @override
  String get gcalWhoSees => 'あなたのGoogleカレンダーを見られるのは誰？';

  @override
  String get gcalWhoSeesText => 'あなただけです。チームメイトも管理者も見られません。';

  @override
  String get gcalLayerTitle => 'カレンダーにGoogleレイヤーを表示';

  @override
  String get gcalLayerHint => 'この端末のみ、あなたのアカウント用';

  @override
  String get gcalLayerOff => 'Googleレイヤーはオフです';

  @override
  String get gcalLayerOffText => '上でオンに戻すと、ワークスペースのカレンダーの隣にGoogleの予定が表示されます。';

  @override
  String get gcalRefresh => '更新';

  @override
  String get gcalRefreshVerb => 'Googleカレンダーを更新';

  @override
  String get gcalManage => '接続を管理';

  @override
  String get gcalEmptyEvents => '今後のGoogleの予定はありません';

  @override
  String get gcalStaleBanner => 'Googleの予定は古い可能性があります。タップして問題を確認。';

  @override
  String get gcalStaleHidden => '古い可能性のあるGoogleの予定を隠しています。';

  @override
  String get gcalOverlayConnectTitle => 'Googleカレンダーは未接続です';

  @override
  String get gcalOverlayConnectText =>
      '接続すると、ワークスペースのカレンダーの隣にGoogleの予定が表示されます。読み取り専用で、あなただけが見られます。';

  @override
  String get gcalConnect => 'Googleカレンダーを接続';

  @override
  String get gcalDetailReadOnly =>
      '読み取り専用 — この予定はGoogleカレンダーのもので、ここでは編集・削除できません。';

  @override
  String get gcalClose => '閉じる';

  @override
  String get gcalAllDay => '終日';

  @override
  String get gcalWd1 => '月曜日';

  @override
  String get gcalWd2 => '火曜日';

  @override
  String get gcalWd3 => '水曜日';

  @override
  String get gcalWd4 => '木曜日';

  @override
  String get gcalWd5 => '金曜日';

  @override
  String get gcalWd6 => '土曜日';

  @override
  String get gcalWd7 => '日曜日';

  @override
  String gcalDayLabel(String wd, int d, int m) {
    return '$m/$d（$wd）';
  }

  @override
  String get wsfColorTeal => 'ティール';

  @override
  String get wsfColorBlue => 'ブルー';

  @override
  String get wsfColorPurple => 'パープル';

  @override
  String get wsfColorPink => 'ピンク';

  @override
  String get wsfColorOrange => 'オレンジ';

  @override
  String get wsfColorYellow => 'イエロー';

  @override
  String get wsfColorGreen => 'グリーン';

  @override
  String get wsfColorGray => 'グレー';

  @override
  String get wsfIconInitial => 'イニシャル';

  @override
  String get wsfIconGroup => 'グループ';

  @override
  String get wsfIconNotes => 'ノート';

  @override
  String get wsfIconCalendar => 'カレンダー';

  @override
  String get wsfIconStar => 'スター';

  @override
  String get wsfIconFolder => 'フォルダ';

  @override
  String get wsfIconGlobe => '地球';

  @override
  String get wsfIconSparkle => 'きらきら';

  @override
  String get wsfIconFlag => '旗';

  @override
  String wsfNameTooLong(int max, int over) {
    return '名前は最大$max文字です（$over文字超過）';
  }

  @override
  String get wsfNameRequired => 'ワークスペース名を入力してください';

  @override
  String get wsfNeedNetAction => 'この操作にはネットワークが必要です';

  @override
  String get wsfPlanLimitReached => '現在のプランの上限に達しました';

  @override
  String get wsfCreateTitle => 'ワークスペースを作成';

  @override
  String get wsfCreateNeedNet => '新しいワークスペースを作成するにはネットワークが必要です';

  @override
  String get wsfCreateLimitText => '現在のプランの上限に達しました。アップグレードすると追加で作成できます。';

  @override
  String get wsfCreating => '作成中…';

  @override
  String get wsfPreview => 'プレビュー';

  @override
  String get wsfPreviewDefaultName => 'チーム名';

  @override
  String get wsfPreviewHint => 'ノート一覧の上部バーはこのように表示されます';

  @override
  String get wsfNameLabel => 'ワークスペース名';

  @override
  String get wsfNameHint => '例：花梅スタジオ';

  @override
  String get wsfRetry => 'もう一度試す';

  @override
  String get wsfColorLabel => '色';

  @override
  String get wsfIconLabel => 'アイコン';

  @override
  String get wsfOwnerNote => 'あなたがオーナーになります。名前と色は設定でいつでも変更できます。';

  @override
  String get wsfReadyText => 'ワークスペースは空で準備完了です。あなたがオーナーです。';

  @override
  String get wsfInviteFirst => '最初のメンバーを招待';

  @override
  String get wsfInviteFirstText => 'ZaloやLINEでリンクを送るのは数秒で済みます。';

  @override
  String get wsfInviteMembers => 'メンバーを招待';

  @override
  String get wsfSkipToNotes => 'あとでノートへ';

  @override
  String get wsfInviteLoadFail => '招待を読み込めませんでした';

  @override
  String get wsfGenericError => 'エラーが発生しました。後でもう一度お試しください。';

  @override
  String get wsfBackToMyList => '自分のリストに戻る';

  @override
  String get wsfJoinTitle => '参加の招待';

  @override
  String get wsfJoinNeedNet => '参加するにはネットワークが必要です';

  @override
  String get wsfInviteLoading => '招待を読み込み中';

  @override
  String get wsfInviteNotFound => '招待が見つかりません';

  @override
  String get wsfInviteNotFoundText => 'このリンクは正しくないか削除されています。送ってくれた人に確認してください。';

  @override
  String get errInviteInvalid => '招待コードが正しくないか、期限切れ、または取り消されています。';

  @override
  String get errInviteJoinBlocked =>
      '参加できません。ワークスペースが満員か、試行回数が多すぎます。しばらくしてからお試しください。';

  @override
  String get linkShareLimit => '招待の上限に達しました。一部を取り消すか、後でお試しください';

  @override
  String get inviteCodeHeadline => '招待コードでメンバーを招待';

  @override
  String get inviteCodeShownOnce => 'コードは一度だけ表示され、1人が使用できます。今すぐコピーか送信してください。';

  @override
  String get inviteCodeCreate => '招待コードを作成';

  @override
  String get inviteCodeCopy => 'コードをコピー';

  @override
  String get inviteCodeCopied => '招待コードをコピーしました';

  @override
  String get inviteCodeSend => 'コードを送る';

  @override
  String get wsfPasteTitle => '招待コードを入力';

  @override
  String get wsfPasteHint => '招待コードを貼り付けてください';

  @override
  String get wsfPasteOpen => '招待を確認';

  @override
  String get wsfLoginToSee => '招待を確認するにはログインしてください';

  @override
  String get wsfLoginToSeeText => 'ログイン後、この招待に戻ります。';

  @override
  String get wsfLogin => 'ログイン';

  @override
  String wsfJoinedPlain(String role) {
    return '$roleとして参加しました。';
  }

  @override
  String get wsfInviteExpired => 'リンクの有効期限が切れました';

  @override
  String wsfInviteExpiredText(String name) {
    return 'この招待リンクは2日前に期限切れになりました。$nameに新しいリンクを依頼してください。';
  }

  @override
  String wsfAskNewLink(String name) {
    return '$nameに新しいリンクを依頼';
  }

  @override
  String get wsfInviteRevoked => 'リンクは無効になりました';

  @override
  String get wsfInviteRevokedText => '管理者がこのリンクを取り消しました。これでは参加できません。';

  @override
  String wsfAskNewInvite(String name) {
    return '$nameに新しい招待を依頼';
  }

  @override
  String wsfAlreadyMember(String name) {
    return 'すでに$nameのメンバーです';
  }

  @override
  String wsfAlreadyMemberText(String role) {
    return '現在のロール：$role。この招待はもう必要ありません。';
  }

  @override
  String get wsfOpenNotes => 'ノートを開く';

  @override
  String get wsfWrongAccount => 'この招待は別のアカウント宛てです';

  @override
  String wsfWrongAccountText(String sent, String current) {
    return '招待は$sent宛てですが、現在は$currentでログインしています。正しいアカウントでログインしてください。';
  }

  @override
  String get wsfSwitchAccount => 'アカウントを切り替え';

  @override
  String get wsfContinueGoogle => 'Googleで続行';

  @override
  String get wsfContinueApple => 'Appleで続行';

  @override
  String get wsfAfterLogin => 'ログイン後、この招待に戻ります。';

  @override
  String wsfSlideToJoinName(String name) {
    return 'スライドして$nameに参加';
  }

  @override
  String get wsfSlideAltHint => 'スライドの代わりに丸いボタンをタップすることもできます。';

  @override
  String get wsfStepSignIn => '1 · ログイン';

  @override
  String wsfWelcomeTo(String name) {
    return '$nameへようこそ！';
  }

  @override
  String wsfJoinedText(String role, String inviter) {
    return 'あなたは$roleです。$inviterに参加を通知しました。';
  }

  @override
  String wsfInvitedYou(String inviter) {
    return '$inviterがあなたを招待しました';
  }

  @override
  String wsfMemberCount(int n) {
    return 'メンバー$n人';
  }

  @override
  String get wsfJoinAsRole => '参加時のロール';

  @override
  String get wsfLinkValid6 => 'リンクはあと6日間有効です';

  @override
  String get wsfSlideOrTap => 'スライドまたはタップして参加';

  @override
  String get wsfClose => '閉じる';

  @override
  String get wsfBack => '戻る';

  @override
  String get wsfRoleDescOwner => 'すべてを管理：メンバー、プラン、ワークスペースの削除、オーナー権限の移譲。';

  @override
  String get wsfRoleDescAdmin => 'メンバーと共通設定を管理。ワークスペースは削除できません。';

  @override
  String get wsfRoleDescEditor => 'ノート、予定、タスクを作成・編集・削除できます。';

  @override
  String get wsfRoleDescCommenter => 'すべて閲覧しコメントできます。内容は編集できません。';

  @override
  String get wsfRoleDescViewer => '閲覧のみ。';

  @override
  String get wsfAbilityCommenterYes1 => 'すべて閲覧しコメント';

  @override
  String get wsfAbilityCommenterNo1 => '内容の編集';

  @override
  String get wsfAbilityViewerYes1 => 'ノートとカレンダーを閲覧';

  @override
  String get wsfAbilityViewerNo1 => 'コメントや編集';

  @override
  String get wsfAbilityEditYes1 => 'すべてのノートを閲覧・編集';

  @override
  String get wsfAbilityEditYes2 => '予定の作成、タスクの割り当て';

  @override
  String get wsfAbilityEditNo1 => 'メンバーの招待・削除';

  @override
  String get edVerChip => '履歴';

  @override
  String get edVerBack => '戻る';

  @override
  String get edVerRetry => 'もう一度試す';

  @override
  String get edVerListTitle => 'バージョン履歴';

  @override
  String get edVerLoadError => 'バージョン履歴を読み込めませんでした';

  @override
  String get edVerLoadErrorText =>
      '接続を確認してもう一度お試しください。このバージョンでは履歴を利用できない場合があります。';

  @override
  String get edVerCurrent => '現在のバージョン';

  @override
  String get edVerFirst => '最初のバージョン';

  @override
  String get edVerNoChange => '内容の変更なし';

  @override
  String get edVerViewOnlyNote => '閲覧者とコメント担当は閲覧と比較のみ可能で、復元はできません。';

  @override
  String get edVerUnknownAuthor => '元メンバー';

  @override
  String get edVerViewTitle => 'バージョン';

  @override
  String get edVerTabContent => '内容';

  @override
  String get edVerTabDiff => '現在との比較';

  @override
  String get edVerOldBanner => '古いバージョンを表示中です。読み取り専用で、現在のノートは変更されません。';

  @override
  String get edVerCurrentBanner => 'これはノートの現在のバージョンです。';

  @override
  String get edVerViewerNote => 'このバージョンは閲覧のみ可能で、復元ボタンはありません。';

  @override
  String get edVerRestore => 'このバージョンを復元';

  @override
  String get edVerNotFoundTitle => 'バージョンが見つかりません';

  @override
  String get edVerNotFoundText => 'このバージョンは履歴にありません。';

  @override
  String get edVerToHistory => '履歴に戻る';

  @override
  String get edVerUntitled => '無題のノート';

  @override
  String get edVerEmptyBlock => '（空）';

  @override
  String get edVerTableBlock => '表';

  @override
  String get edVerDiffNone => '現在のバージョンとの違いはありません。';

  @override
  String get edVerDiffTitleChanged => 'タイトルを変更';

  @override
  String get edVerKindChanged => '種類を変更';

  @override
  String get edVerDoneChanged => '状態を変更';

  @override
  String get edVerReordered => 'ブロックの順序が変わりました。';

  @override
  String get edVerRestoreTitle => 'バージョンを復元';

  @override
  String get edVerRestoreHeadline => '復元すると新しいバージョンが作成されます。';

  @override
  String get edVerRestoreSafe => '現在のバージョンは削除されず、履歴もそのまま残ります。';

  @override
  String get edVerCardCurrent => '現在のバージョン';

  @override
  String get edVerCardSource => '復元するバージョン';

  @override
  String get edVerCardNew => '新しいバージョン · あなたが復元';

  @override
  String get edVerNeedsNetwork => '復元にはネットワークが必要です。オフラインのため、ボタンは一時的にロックされています。';

  @override
  String get edVerAlreadyCurrent => 'これはすでに現在のバージョンのため、復元は不要です。';

  @override
  String get edVerForbidden => '復元できるのは編集者以上のみです。バージョンの閲覧と比較は引き続きできます。';

  @override
  String get edVerCancel => 'キャンセル';

  @override
  String get edVerConfirm => '復元';

  @override
  String get edVerBusy => '復元中…';

  @override
  String get edVerClose => '閉じる';

  @override
  String get edVerFailed => '復元できませんでした。後でもう一度お試しください。';

  @override
  String get edVerDoneTitle => '復元しました';

  @override
  String get edVerToNote => 'ノートに戻る';

  @override
  String get edVerSeeHistory => '履歴を見る';

  @override
  String get edVerCompareChip => '比較';

  @override
  String get edVerInfo => 'バージョンは自動で保存され、編集した人の名前が記録されます。タップして表示します。';

  @override
  String get edVerFilterAll => 'すべて';

  @override
  String get edVerFilterNamed => '名前付き';

  @override
  String get edVerNamedEmpty =>
      '名前付きのバージョンはまだありません。バージョンを開いて「名前を付ける」をタップしてください。';

  @override
  String get edVerMenuOptions => 'バージョンのオプション';

  @override
  String get edVerMenuView => 'このバージョンを表示';

  @override
  String get edVerMenuCompare => '現在のバージョンと比較';

  @override
  String get edVerScrubChip => 'タイムライン';

  @override
  String get edVerNotNamed => '名前なし';

  @override
  String get edVerNameAdd => '名前を付ける';

  @override
  String get edVerNameEdit => '名前を変更';

  @override
  String get edVerNameTitleNew => 'バージョンに名前を付ける';

  @override
  String get edVerNameTitleEdit => 'バージョン名を変更';

  @override
  String get edVerNameTitleView => 'バージョン名';

  @override
  String get edVerNameHint => '名前（最大40文字）';

  @override
  String get edVerNameSuggest => '候補';

  @override
  String get edVerNameSave => '名前を保存';

  @override
  String get edVerNameBusy => '保存中…';

  @override
  String get edVerNameRemove => '名前を削除';

  @override
  String get edVerNameHelp => '名前を付けてもバージョンの内容は変わりません。';

  @override
  String get edVerNameViewerNote => 'バージョン名は閲覧できますが、追加・編集・削除ができるのは編集者以上のみです。';

  @override
  String get edVerNameNeedsNetwork => '名前を付けるにはネットワークが必要です。現在オフラインです。';

  @override
  String get edVerNameFailed => '名前を保存できませんでした。後でもう一度お試しください。';

  @override
  String get edVerNameForbidden => 'バージョンに名前を付けられるのは編集者以上のみです。';

  @override
  String get edVerCompareTitle => '2つのバージョンを比較';

  @override
  String get edVerCompareModeUnified => '行ごとに統合';

  @override
  String get edVerCompareModeColumns => '2列';

  @override
  String get edVerCompareFrom => '比較元（古い）';

  @override
  String get edVerCompareTo => '比較先（新しい）';

  @override
  String get edVerComparePick => 'バージョンを選択';

  @override
  String get edVerCompareSame => '違いはありません';

  @override
  String get edVerCompareSameText => '2つのバージョンは同一です。';

  @override
  String get edVerCompareBefore => '前';

  @override
  String get edVerCompareAfter => '後';

  @override
  String get edVerCompareNeedTwo => '比較には2つ以上のバージョンが必要です。';

  @override
  String get edVerScrubTitle => 'タイムライン';

  @override
  String get edVerScrubHint => 'ドラッグして各時点のノートを表示';

  @override
  String get edVerScrubOpen => 'このバージョンの詳細を見る';

  @override
  String get edVerScrubSingle => 'このノートにはバージョンが1つしかありません。';

  @override
  String get edVerScrubSliderLabel => '時間でバージョンを選択';

  @override
  String get edVerNameSuggestions1 => '顧客提出版';

  @override
  String get edVerNameSuggestions2 => '会議前';

  @override
  String get edVerNameSuggestions3 => '確定版';

  @override
  String get edVerNameSuggestions4 => '最終版';

  @override
  String get edVerNameSuggestions5 => '共有用';

  @override
  String edVerRestoredFrom(String when) {
    return '$whenから復元';
  }

  @override
  String get edVerSummaryTitle => 'タイトルを変更';

  @override
  String edVerSummaryAdded(int n) {
    return '$n件追加';
  }

  @override
  String edVerSummaryRemoved(int n) {
    return '$n件削除';
  }

  @override
  String edVerSummaryChanged(int n) {
    return '$n件編集';
  }

  @override
  String get edVerSummarySep => '、';

  @override
  String edVerRowLabel(String when, String author, String summary) {
    return '$when、$author、$summary';
  }

  @override
  String edVerRowLabelCurrent(String when, String author, String summary) {
    return '現在のバージョン、$when、$author、$summary';
  }

  @override
  String edVerDiffSummary(int a, int r, int c) {
    return '現在との比較：追加$a、削除$r、編集$c';
  }

  @override
  String edVerBlockAdded(String text) {
    return '追加：$text';
  }

  @override
  String edVerBlockRemoved(String text) {
    return '削除：$text';
  }

  @override
  String edVerDoneHeadline(String when) {
    return '$whenから新しいバージョンを作成しました';
  }

  @override
  String edVerDoneText(String when) {
    return '復元前のバージョン（$when）は履歴に残っています。間違えて復元しましたか？履歴を開いて、そのバージョンをもう一度復元してください。';
  }

  @override
  String edVerCompareSummary(int a, int r, int c) {
    return '+$a追加 · −$r削除 · ~$c編集';
  }

  @override
  String edVerScrubPosition(int i, int n) {
    return 'バージョン $i/$n';
  }

  @override
  String edVerScrubDeltaFirst(int d) {
    return '最初のバージョン · $dブロック';
  }

  @override
  String edVerScrubDelta(int d) {
    return '$dブロック変更';
  }

  @override
  String get edFmtTouchBlockFirst => '先にブロックをタップしてください';

  @override
  String get edFmtStyleButton => '文字スタイルとハイライト';

  @override
  String get edInlineBold => '太字';

  @override
  String get edInlineItalic => '斜体';

  @override
  String get edInlineUnderline => '下線';

  @override
  String get edInlineSelectFirst => '先に文字を選択してください';

  @override
  String get edFmtStyleTitle => '文字スタイルとハイライト';

  @override
  String get edFmtStyleHint => '選択中のブロックのスタイルとハイライト色を選びます（ブロック全体に適用）。';

  @override
  String get edFmtStyleSection => '文字スタイル（選択中のブロックに適用）';

  @override
  String get edFmtHighlightSection => 'ハイライト色';

  @override
  String get edFmtStyleHeading => '見出し';

  @override
  String get edFmtStyleSubheading => '小見出し';

  @override
  String get edFmtStyleBody => '本文';

  @override
  String get edFmtStyleMono => '等幅';

  @override
  String get edFmtNoHighlight => 'ハイライトなし';

  @override
  String get edFmtClose => '完了';

  @override
  String get edFmtTableButton => '表を挿入';

  @override
  String get edFmtAddRow => '行';

  @override
  String get edFmtAddCol => '列';

  @override
  String get edFmtDelRow => '行を削除';

  @override
  String get edFmtDelCol => '列を削除';

  @override
  String get edFmtAddRowLabel => '選択中の行の後に行を追加';

  @override
  String get edFmtAddColLabel => '選択中の列の後に列を追加';

  @override
  String get edFmtOptions => '表のオプション';

  @override
  String get edFmtHeaderRow => '1行目を見出しにする';

  @override
  String get edFmtDeleteTable => '表を削除';

  @override
  String get edFmtTableHint => 'セルをタップして編集します。新しい行と列は選択中のセルの後に挿入されます。最大6列・20行。';

  @override
  String get edFmtMaxRows => '最大20行';

  @override
  String get edFmtMaxCols => '最大6列';

  @override
  String get edFmtMinRows => '表には1行以上が必要です';

  @override
  String get edFmtMinCols => '表には1列以上が必要です';

  @override
  String get edFmtHighlightNames1 => '黄色';

  @override
  String get edFmtHighlightNames2 => '緑';

  @override
  String get edFmtHighlightNames3 => '青';

  @override
  String get edFmtHighlightNames4 => '赤';

  @override
  String get edFmtHighlightNames5 => 'オレンジ';

  @override
  String edFmtHighlightLabel(String color) {
    return '$colorでハイライト';
  }

  @override
  String edFmtSize(int rows, int cols) {
    return '$rows行 × $cols列';
  }

  @override
  String edFmtCellLabel(int row, int col) {
    return '$row行目、$col列目';
  }

  @override
  String edFmtTableLabel(int rows, int cols) {
    return '$rows行$cols列の表';
  }

  @override
  String get edDueTitle => '期限付きチェックリスト';

  @override
  String get edDueBack => 'ノートに戻る';

  @override
  String get edDueChip => '期限付きタスク';

  @override
  String get edDueLoadError => 'ノートを開けませんでした';

  @override
  String get edDueRetry => 'もう一度試す';

  @override
  String get edDueEmptyTitle => 'タスクはまだありません';

  @override
  String get edDueEmptyText => 'ノートに「タスク」ブロックを追加してから、ここで期限とリマインダーを設定してください。';

  @override
  String get edDueInfo => '期限付きタスクはカレンダーの期限タスクに自動表示され、選んだ時間にリマインドされます。';

  @override
  String get edDueNoDue => '期限なし';

  @override
  String get edDueUntitled => '内容のないタスク';

  @override
  String get edDueViewOnly => '閲覧またはコメントのみの権限のため、期限は設定できません。';

  @override
  String get edDueViewOnlyToast => '期限を設定できるのは編集者以上のみです。';

  @override
  String get edDueFailed => '期限を設定できませんでした。後でもう一度お試しください。';

  @override
  String get edDueSaved => '期限を保存しました';

  @override
  String get edDueGateTitle => '通知がオフです';

  @override
  String get edDueGateText => 'リマインダーを設定したタスクがありますが、通知がオフのため送信されていません。';

  @override
  String get edDueGateAction => '通知をオンにする';

  @override
  String get edDueRemindUnavailable =>
      'このバージョンではリマインダーは利用できません。期限はカレンダーに引き続き表示されます。';

  @override
  String get edDueStateDone => '完了';

  @override
  String get edDueStateOverdue => '期限切れ';

  @override
  String get edDueStateToday => '今日';

  @override
  String get edDueStateUpcoming => '予定';

  @override
  String get edDueStateNone => '期限なし';

  @override
  String edDueChipCount(int n) {
    return '期限付きタスク · $n';
  }

  @override
  String edDueTotal(int n) {
    return '$n件';
  }

  @override
  String edDueToday(int n) {
    return '今日$n件';
  }

  @override
  String edDueOverdue(int n) {
    return '期限切れ$n件';
  }

  @override
  String edDueDone(int n) {
    return '完了$n件';
  }

  @override
  String get edDueRemindOnTime => '期限時刻にリマインド';

  @override
  String get edDueRemindHour => '1時間前にリマインド';

  @override
  String edDueRemindMinutes(int m) {
    return '$m分前にリマインド';
  }

  @override
  String edDueRowLabel(String title, String due, String state) {
    return '$title、期限$due、$state';
  }

  @override
  String edDueRowLabelRemind(
    String title,
    String due,
    String state,
    String remind,
  ) {
    return '$title、期限$due、$state、$remind';
  }

  @override
  String get edExpChip => 'エクスポート';

  @override
  String get edExpBack => '戻る';

  @override
  String get edExpTitle => 'ノートをエクスポート';

  @override
  String get edExpLoadError => 'ノートを開けませんでした';

  @override
  String get edExpRetry => 'もう一度試す';

  @override
  String get edExpFormat => '形式';

  @override
  String get edExpMarkdown => 'Markdown';

  @override
  String get edExpText => 'テキスト';

  @override
  String get edExpPdf => 'PDF';

  @override
  String get edExpPdfUnavailable =>
      'このバージョンではPDFは利用できません（PDF生成機能がまだありません）。Markdownまたはテキストをご利用ください。';

  @override
  String get edExpOfflineOk => 'この端末上で作成され、オフラインでも使えます。';

  @override
  String get edExpNotIncluded => 'コメントと添付ファイルはエクスポートされるファイルに含まれません。';

  @override
  String get edExpCreate => 'ファイルを作成';

  @override
  String get edExpCreating => 'ファイルを作成中…';

  @override
  String get edExpDone => 'ファイルを作成しました';

  @override
  String get edExpShare => '共有';

  @override
  String get edExpShareUnavailable => 'このバージョンではファイル共有は利用できません。';

  @override
  String get edExpShared => 'ファイルを共有ダイアログに渡しました';

  @override
  String get edExpShareFailed => 'ファイルを共有できませんでした。';

  @override
  String get edExpAgain => '別のオプションで再エクスポート';

  @override
  String get edExpPreviewTitle => 'プレビュー';

  @override
  String get edExpUntitled => '無題のノート';

  @override
  String get edMeetTitle => 'ミーティングモード';

  @override
  String get edMeetBack => '戻る';

  @override
  String get edMeetFinish => '終了';

  @override
  String get edMeetOffline => 'オフライン — クイックメモはこの端末に保存されます';

  @override
  String get edMeetViewerNotice => 'ミーティングのタイマーは閲覧できます。決定事項やタスクの記録には編集権限が必要です。';

  @override
  String get edMeetDecision => '決定事項を記録';

  @override
  String get edMeetAddTask => 'タスクを追加';

  @override
  String get edMeetNext => '次の項目';

  @override
  String get edMeetFinishMeeting => 'ミーティングを終了';

  @override
  String get edMeetPause => '一時停止';

  @override
  String get edMeetResume => '再開';

  @override
  String get edMeetPaused => '一時停止中';

  @override
  String get edMeetDecisionTitle => '決定事項を記録';

  @override
  String get edMeetDecisionHint => '何が決まりましたか？';

  @override
  String get edMeetDecisionField => '決定事項の内容';

  @override
  String get edMeetRecord => '記録';

  @override
  String get edMeetCancel => 'キャンセル';

  @override
  String get edMeetTaskTitle => 'タスクを追加';

  @override
  String get edMeetTaskHint => 'やること';

  @override
  String get edMeetTaskField => 'タスクの内容';

  @override
  String get edMeetAssignTo => '担当者';

  @override
  String get edMeetNobody => '未割り当て';

  @override
  String get edMeetDue => '期限';

  @override
  String get edMeetNoDue => '期限なし';

  @override
  String get edMeetToday => '今日';

  @override
  String get edMeetTomorrow => '明日';

  @override
  String get edMeetInAWeek => '7日後';

  @override
  String get edMeetSummaryTitle => 'ミーティングの要約';

  @override
  String get edMeetShare => '共有';

  @override
  String get edMeetSaveToNote => 'ノートに保存';

  @override
  String get edMeetSavedToNote => 'ノートに保存しました';

  @override
  String get edMeetDone => '完了';

  @override
  String get edMeetExitTitle => 'ミーティングモードを終了しますか？';

  @override
  String get edMeetExitBody => '記録した決定事項とタスクはノートに残ります。';

  @override
  String get edMeetStay => '残る';

  @override
  String get edMeetLeave => '終了する';

  @override
  String get edMeetLoadError => 'ミーティングのノートを開けませんでした';

  @override
  String get edMeetRetry => 'もう一度試す';

  @override
  String get edMeetCopied => '要約をコピーしました';

  @override
  String get edMeetDecisionSaved => '決定事項を記録しました';

  @override
  String get edMeetTaskSaved => 'タスクを追加しました';

  @override
  String get edMeetAgenda => 'アジェンダ';

  @override
  String get edMeetToEventTitle => 'テキストから予定へ';

  @override
  String get edMeetToEventOffline => 'オフライン — 予定はこの端末に保存され、オンラインになると同期されます';

  @override
  String get edMeetToEventHint =>
      '点線の付いたフレーズをタップして予定を作成します。解析はあなたの端末内でのみ行われます。';

  @override
  String get edMeetToEventViewer => '予定を作成できるのは編集権限のある人のみです。';

  @override
  String get edMeetNoMatch => 'このノートに日時が見つかりません。';

  @override
  String get edMeetFound => '見つかった日時';

  @override
  String get edMeetSheetTitle => 'ノートから予定を作成しますか？';

  @override
  String get edMeetEventName => '予定名';

  @override
  String get edMeetDuration => '所要時間';

  @override
  String get edMeetColor => '色';

  @override
  String get edMeetSkip => 'スキップ';

  @override
  String get edMeetCreate => '予定を作成';

  @override
  String get edMeetAskTime => '何時ですか？';

  @override
  String get edMeetNoTimeNote => 'テキストに時刻がないため09:00に設定しました。あとで変更できます。';

  @override
  String get edMeetView => '表示';

  @override
  String get edMeetSavedOffline => 'この端末に保存しました。オンラインになると同期されます';

  @override
  String get edMeetEmptyName => '予定に名前を付けてください';

  @override
  String edMeetItemOf(int i, int n) {
    return '項目 $i/$n';
  }

  @override
  String edMeetPlanned(int minutes) {
    return '予定 $minutes分';
  }

  @override
  String edMeetOver(String clock) {
    return '超過 $clock';
  }

  @override
  String edMeetCounts(int d, int t) {
    return '決定事項$d件 · タスク$t件を記録';
  }

  @override
  String edMeetAssigneeChip(String name) {
    return '$nameに割り当て';
  }

  @override
  String edMeetCreatedEvent(String title) {
    return '予定「$title」を作成しました';
  }

  @override
  String edMeetHitLabel(String text) {
    return '「$text」から予定を作成';
  }

  @override
  String get edMeetMinutes1h => '1時間';

  @override
  String edMeetMinutesHours(int h) {
    return '$h時間';
  }

  @override
  String edMeetMinutesMin(int m) {
    return '$m分';
  }

  @override
  String get edEvnBadge => '予定から · 自動更新';

  @override
  String get edEvnOpenEvent => '予定を開く';

  @override
  String get edEvnWhoCanView => '閲覧・編集できる人';

  @override
  String get edEvnSeries => 'シリーズ全体の共有ノート';

  @override
  String get edEvnAccessTitle => '閲覧・編集できる人';

  @override
  String get edEvnAccessBack => 'ノートに戻る';

  @override
  String get edEvnAccessIntro => '閲覧・編集の権限はワークスペースでのロールに従い、予定の招待者リストには従いません。';

  @override
  String get edEvnAccessNote => '予定に招待された人は通知を受け取るだけで、招待によってこのノートへの権限は変わりません。';

  @override
  String get edEvnAccessNotMember => 'ワークスペース外の人は、予定に招待されていてもこのノートを見られません。';

  @override
  String get edEvnMe => 'あなた';

  @override
  String get edEvnInEvent => '予定に参加';

  @override
  String get edEvnCanView => '閲覧';

  @override
  String get edEvnCanComment => 'コメント';

  @override
  String get edEvnCanEdit => '編集';

  @override
  String get edEvnLoadError => 'メンバー一覧を読み込めませんでした';

  @override
  String get edEvnRetry => 'もう一度試す';

  @override
  String get edEvnNoMembers => 'メンバーはまだいません。';

  @override
  String get edEvnNone => '権限なし';

  @override
  String get edEvnOfflineTitle => 'このノートのデータはまだありません';

  @override
  String get edEvnOfflineText =>
      'このノートはこの端末にまだダウンロードされておらず、オフラインのため開けません。空のノートではありません。内容はサーバーに安全に保存されています。';

  @override
  String get edEvnOfflineAction => 'もう一度読み込む';

  @override
  String get edEvnOfflineBack => 'ノート一覧に戻る';

  @override
  String edEvnOrdinal(int n) {
    return 'シリーズの$n回目';
  }

  @override
  String get edEvnAttendeesNone => '招待者なし';

  @override
  String edEvnAttendees(int n) {
    return '$n人を招待';
  }

  @override
  String edEvnRowLabel(String name, String role, String perms) {
    return '$name、$role：$perms';
  }

  @override
  String get edLockChip => 'ロック';

  @override
  String get edLockChipOn => 'ロック中';

  @override
  String get edLockBack => '戻る';

  @override
  String get edLockTitle => 'ノートをロック';

  @override
  String get edLockSwitchLabel => 'このノートをロック';

  @override
  String get edLockSwitchSub => 'このノートのみ。ほかのノートには影響しません';

  @override
  String get edLockHideLabel => '一覧でプレビューを隠す';

  @override
  String get edLockHideSub => '検索結果でも隠します（タイトルは表示されます）';

  @override
  String get edLockRelockLabel => '再ロックまでの時間';

  @override
  String get edLockInfoOff => 'オンにすると、このノートを開くたびに認証が必要になります。';

  @override
  String get edLockInfoOn =>
      'Face ID／指紋または端末のパスコードで開きます。アプリがバックグラウンドに移るとノートの内容は隠されるため、アプリ切り替え画面にも表示されません。この設定はこの端末のみに適用されます。';

  @override
  String get edLockUnavailable => 'このバージョンではノートのロックは利用できません（端末の認証が未接続です）。';

  @override
  String get edLockOffTitle => 'このノートのロックをオフにしますか？';

  @override
  String get edLockOffText => 'ノートのプレビューが一覧と検索に再び表示されます。';

  @override
  String get edLockKeep => 'ロックを維持';

  @override
  String get edLockTurnOff => 'ロックをオフ';

  @override
  String get edLockLockedTitle => 'ノートはロックされています';

  @override
  String get edLockLockedText => '認証して内容を表示します。';

  @override
  String get edLockUnlock => '生体認証で開く';

  @override
  String get edLockAuthenticating => '認証中…';

  @override
  String get edLockFailed => '認識できませんでした。もう一度お試しください。';

  @override
  String get edLockTooMany => '3回以上失敗しました。30秒後にもう一度お試しください。';

  @override
  String get edLockUnavailableAuth => '端末の認証が設定されていないため、このノートを開けません。';

  @override
  String get edViewBack => 'ノートに戻る';

  @override
  String get edViewLoadError => 'ノートを開けませんでした';

  @override
  String get edViewRetry => 'もう一度試す';

  @override
  String get edViewFindChip => 'ノート内を検索';

  @override
  String get edViewFindHint => 'ノート内を検索';

  @override
  String get edViewNone => 'なし';

  @override
  String get edViewPrev => '前の結果';

  @override
  String get edViewNext => '次の結果';

  @override
  String get edViewMatchCase => '大文字と小文字を区別';

  @override
  String get edViewClear => '検索語を消去';

  @override
  String get edViewFindEmptyDoc => 'このノートには検索できる内容がまだありません。';

  @override
  String get edViewCollapseChip => 'セクションの折りたたみ／展開';

  @override
  String get edViewCollapseTitle => 'セクションの折りたたみ／展開';

  @override
  String get edViewExpandAll => 'すべて展開';

  @override
  String get edViewCollapseAll => 'すべて折りたたむ';

  @override
  String get edViewCollapseNote => '折りたたみ状態はあなたの端末にのみ保存され、共有ノートの他の人には影響しません。';

  @override
  String get edViewNoSectionsTitle => '折りたためるセクションはまだありません';

  @override
  String get edViewNoSectionsText => 'ノートにセクション見出しを追加すると、各部分を折りたたみ／展開できます。';

  @override
  String edViewCountLabel(int i, int total) {
    return '$total件中$i件目';
  }

  @override
  String edViewHidden(int n) {
    return '$n行を非表示';
  }

  @override
  String edViewCollapseSection(String title) {
    return 'セクション「$title」を折りたたむ';
  }

  @override
  String edViewExpandSection(String title) {
    return 'セクション「$title」を展開';
  }

  @override
  String get edLinksTitle => 'ノート間のリンク';

  @override
  String get edLinksChip => 'リンク';

  @override
  String get edLinksBack => 'ノートに戻る';

  @override
  String get edLinksLoadError => 'リンクを読み込めませんでした';

  @override
  String get edLinksRetry => 'もう一度試す';

  @override
  String get edLinksOutTitle => 'このノートのリンク';

  @override
  String get edLinksOutEmpty =>
      'このノートはまだどのノートにもリンクしていません。下のボタンで追加するか、[[ノート名]]と入力してください。';

  @override
  String get edLinksGone => 'ノートは存在しません（削除または名前変更）';

  @override
  String get edLinksAdd => 'リンクを追加';

  @override
  String get edLinksPickTitle => 'リンクするノートを選択';

  @override
  String get edLinksPickEmpty => 'リンクできるほかのノートはまだありません。';

  @override
  String get edLinksAdded => 'ノートの末尾にリンクを追加しました';

  @override
  String get edLinksAddFailed => 'リンクを追加できませんでした。後でもう一度お試しください。';

  @override
  String get edLinksViewOnly => '閲覧またはコメントのみの権限のため、リンクは追加できません。';

  @override
  String get edLinksHint =>
      'ノート内に[[ノート名]]と入力するとリンクできます。言及されたノートには「言及元」が表示されます。';

  @override
  String get edLinksBackEmpty => 'このノートに言及しているノートはまだありません。';

  @override
  String edLinksBackTitle(int n) {
    return '言及元 $n';
  }

  @override
  String edLinksOpen(String title) {
    return 'ノート「$title」を開く';
  }

  @override
  String edLinksGoneLabel(String title) {
    return '$titleへのリンク：ノートは存在しません';
  }

  @override
  String edLinksBackLabel(String title, String snippet) {
    return '$titleで言及：$snippet';
  }

  @override
  String get edPresMe => 'あなた';

  @override
  String get edPresTyping => '入力中';

  @override
  String get edPresViewing => '閲覧中';

  @override
  String get edPresBarFew => 'アバターはノートの上部に表示され、相手が退出すると消えます。';

  @override
  String get edPresOffline =>
      'オフラインのため、閲覧中の人は表示されず、エラーも出ません。通常どおり閲覧・編集でき、すべての変更はオンラインになると統合されます。';

  @override
  String get edPresUnavailableTitle => 'ノートを開いている人を表示できません';

  @override
  String get edPresUnavailableText =>
      'この機能はこのバージョンでは利用できません。ノートは通常どおり閲覧・編集できます。';

  @override
  String get edPresLockedTitle => 'ノートはロックされています';

  @override
  String get edPresLockedText => 'ノートのロックを解除すると、開いている人を確認できます。';

  @override
  String get edPresBarHint => 'タップして全員の名前を表示';

  @override
  String edPresTitle(int total) {
    return '閲覧中 · $total';
  }

  @override
  String edPresBarMany(int n) {
    return 'ノートのバーにはアバターが数個しか入らないため、「+$n」は残りの人数です。下の一覧にすべての名前が表示されます。';
  }

  @override
  String get edEdChipViewer => '閲覧のみ';

  @override
  String get edEdChipCommenter => 'コメントのみ';

  @override
  String get edEdBannerViewer => '閲覧のみ：このノートは読めますが、編集はできません。';

  @override
  String get edEdBannerCommenter => '閲覧とコメントはできますが、内容の編集はまだできません。';

  @override
  String get edEdCheckBlocked => '閲覧権限のみのため、このチェックは変更できません';

  @override
  String get edEdRejectedTitle => '変更が拒否されました';

  @override
  String get edEdRejectedText =>
      'オフライン中に権限が引き下げられました。下書きはこの端末に保持されているので、コピーできます。';

  @override
  String get edEdDraftCaption => 'この端末の下書き';

  @override
  String get edEdCopyDraft => '下書きをコピー';

  @override
  String get edEdDraftCopied => '下書きをコピーしました';

  @override
  String get edEdRejectedDetails => '拒否の詳細';

  @override
  String get edEdOutline => '目次';

  @override
  String get edEdOutlineClose => '閉じる';

  @override
  String get edEdToTop => 'ノートの先頭へ';

  @override
  String get edEdToBottom => 'ノートの末尾へ';

  @override
  String edEdSectionNow(String title) {
    return '現在のセクション：$title';
  }

  @override
  String edEdWords(int n) {
    return '$n語';
  }

  @override
  String edEdReadMinutes(int m) {
    return '読了目安 約$m分';
  }

  @override
  String edEdOutlineItem(String title) {
    return 'セクション「$title」へ移動';
  }

  @override
  String edEdAttachmentsChip(int n) {
    return '添付ファイル · $n';
  }

  @override
  String edEdImagesChip(int n) {
    return '写真 · $n';
  }

  @override
  String get edEdCommentsChipEmpty => 'コメント';

  @override
  String edEdCommentsChip(int n) {
    return 'コメント · $n';
  }

  @override
  String edEdBlockComments(int n) {
    return 'この段落にコメントが$n件あります';
  }

  @override
  String edEdCommentsUnresolved(int n) {
    return 'コメント、未解決$n件';
  }

  @override
  String get edPageSaveBeforeAssign => 'タスクを割り当てる前にノートを保存してください。';

  @override
  String get edPageTodo => 'やること';

  @override
  String get edPageNoAccessTitle => 'このノートを閲覧する権限がありません';

  @override
  String get edPageNoAccessText => 'ワークスペースのオーナーまたは管理者に招待を依頼してください。';

  @override
  String get edPageToNotesList => 'ノート一覧に戻る';

  @override
  String get edPageOpenFailTitle => 'ノートを開けませんでした';

  @override
  String get edPageOpenFailText =>
      '接続が弱い可能性があります。この端末に保存済みの内容は失われていません。オンラインになってからもう一度お試しください。';

  @override
  String get edPageRetry => 'もう一度試す';

  @override
  String get edPageTitleHint => 'タイトル';

  @override
  String get edPageNewNote => '新しいノート';

  @override
  String get edPageOfflineBanner => 'オフライン — 編集は引き続きでき、変更はオンラインになると統合されます';

  @override
  String get edPageTapBlockFirst => '先にブロックをタップしてください';

  @override
  String get edPageBackToList => 'ノート一覧に戻る';

  @override
  String get edPageSaved => '保存済み';

  @override
  String get edPageSaving => '保存中…';

  @override
  String get edPageSavedLocal => 'この端末に保存済み';

  @override
  String get edPageSaveFailed => '保存できません · 再試行';

  @override
  String get edPageNewVersionPick => '新しい版あり · 選択';

  @override
  String edPageSaveStatus(String label) {
    return '保存状態：$label';
  }

  @override
  String get edPageRetrySave => '保存を再試行';

  @override
  String get edPagePickVersionToKeep => '残す版を選択';

  @override
  String edPageTasksProgress(int done, int total) {
    return 'タスク $done/$total';
  }

  @override
  String get edPageHeadingHint => 'セクション見出し';

  @override
  String get edPageSubheadingHint => '小見出し';

  @override
  String get edPageMonoHint => 'コードまたは等幅テキスト';

  @override
  String get edPageBodyHint => '何か書いてみましょう…';

  @override
  String get edPageUncheckTask => 'タスクのチェックを外す';

  @override
  String get edPageCheckTask => 'タスクを完了にする';

  @override
  String get edPageAssignTask => 'タスクを割り当て';

  @override
  String get edPageParagraph => '段落';

  @override
  String get edPageAddBlock => 'ブロックを追加';

  @override
  String get edPageMoveUp => 'ブロックを上へ';

  @override
  String get edPageMoveDown => 'ブロックを下へ';

  @override
  String get edMoreChip => 'その他';

  @override
  String get edMoreTitle => 'その他の操作';

  @override
  String get edPageDeleteBlock => 'ブロックを削除';

  @override
  String get edPageEditedElsewhere => 'ノートは別の場所で編集されました';

  @override
  String get edPageNotSaved => '保存できませんでした';

  @override
  String get edPageLeaveConflictText => '変更は保存されていません。今退出すると破棄されます。';

  @override
  String get edPageLeaveFailText => '直近の変更を保存できませんでした。今退出すると未保存の部分が失われます。';

  @override
  String get edPageStay => '残る';

  @override
  String get edPageLeaveDiscard => '退出して破棄';

  @override
  String edPageRemoteTitleAsk(String remoteTitle) {
    return '新しい版のタイトルは「$remoteTitle」です。どちらを残しますか？';
  }

  @override
  String get edPageKeepMine => '自分の版を残す';

  @override
  String get edPageUseNew => '新しい版を使う';

  @override
  String get edPageLater => 'あとで';

  @override
  String get navNotes => 'ノート';

  @override
  String get navCalendar => 'カレンダー';

  @override
  String get navNotifications => '通知';

  @override
  String get navSettings => '設定';

  @override
  String get wsfPermView => 'ノート、カレンダー、タスクを閲覧';

  @override
  String get wsfPermComment => 'コメント';

  @override
  String get wsfPermEdit => 'ノート、予定、タスクの作成・編集・削除';

  @override
  String get wsfPermInfo => 'ワークスペースの名前と色の変更';

  @override
  String get wsfPermManage => 'メンバーの招待とロール変更';

  @override
  String get wsfPermTransfer => 'オーナー権限の移譲';

  @override
  String get wsfPermDelete => 'ワークスペースの削除';

  @override
  String get wsfPermManageNote =>
      '管理者が変更できるのは編集者・コメント可・閲覧者のロールのみです。オーナーや他の管理者は変更できません。';

  @override
  String get errTaskBlockMissing => 'ノート内にタスクブロックが見つかりません。';

  @override
  String get errTaskBlockOnly => 'タスクを割り当てられるのは「やること」ブロックのみです。';

  @override
  String get errTaskNeedsText => '割り当てる前にタスクの内容を入力してください。';

  @override
  String get errAssigneeGone => '担当者はもうワークスペースにいません。';

  @override
  String get errOnePeriodType => '期限の種類は1つだけ選んでください。';

  @override
  String get errDueNeedsTz => '時刻付きの期限にはタイムゾーンが必要です。';

  @override
  String get errPickDue => 'タスクの期限を選んでください。';

  @override
  String get errNoPermMeetingNote => 'ミーティングのノートを作成する権限がありません';

  @override
  String get errItemDeletedElsewhere => 'この項目は別の端末で削除されました。何も保存されていません。';

  @override
  String get errEventNotFoundDeleted => '予定が見つかりません（削除された可能性があります）。';

  @override
  String get errOccurrenceHasNote => 'このミーティングにはすでにノートがあります。';

  @override
  String get errNoteSaveRetryOnline => 'ノートを保存できませんでした。オンラインになってからもう一度お試しください。';

  @override
  String get errNoteLinkFailed => 'ノートをミーティングに添付できませんでした。';

  @override
  String get errNoPermAttachNote => 'ノートを添付する権限がありません';

  @override
  String get errNoPermDetachNote => 'ノートを外す権限がありません';

  @override
  String get errEventNotFound => '予定が見つかりません。';

  @override
  String get errEventHasNote => 'この予定にはすでにノートがあります。';

  @override
  String get errNoPermCreateEvent => '予定を作成する権限がありません';

  @override
  String get errNoPermEditEvent => '予定を編集する権限がありません';

  @override
  String get errNoPermDeleteEvent => '予定を削除する権限がありません';

  @override
  String get errNoPermRestoreEvent => '予定を復元する権限がありません';

  @override
  String get errEndAfterStart => '終了時刻は開始時刻より後にしてください。';

  @override
  String get errCalendarNotLoaded => 'カレンダーの読み込みが完了していません。しばらくしてからもう一度お試しください。';

  @override
  String get errEventSaveFailed => '予定を保存できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errEventDeleteFailed => '予定を削除できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errEventRestoreFailed => '予定を復元できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errNoPermMeetingNotes => 'ミーティングのメモを取る権限がありません';

  @override
  String get errWriteOneLine => '少なくとも1行は書いてください';

  @override
  String get errNoPermEditNote => 'このノートを編集する権限がありません';

  @override
  String get errNoPermEditTemplate => 'テンプレートを編集する権限がありません';

  @override
  String get errOnlyTeamTemplates => '編集できるのはチームのテンプレートのみです';

  @override
  String get errActionFailed => '実行できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errCannotShareNote => 'このノートは共有できません';

  @override
  String get errPublicLinkOnPerm => '公開リンクをオンにできるのはオーナーまたは管理者のみです';

  @override
  String get errPublicLinkOnNet => '公開リンクをオンにするにはネットワークが必要です';

  @override
  String get errPublicLinkOffPerm => '公開リンクをオフにできるのはオーナーまたは管理者のみです';

  @override
  String get errLinkCreateNet => 'リンクを作成するにはネットワークが必要です';

  @override
  String get errPublicLinkOffNet => '公開リンクをオフにするにはネットワークが必要です';

  @override
  String get errNoPermEditFolder => 'フォルダを編集する権限がありません';

  @override
  String get errNoPermEditTag => 'タグを編集する権限がありません';

  @override
  String get errTagMergeFailed => 'このタグを統合できませんでした';

  @override
  String get errNoPermEditTask => 'タスクを編集する権限がありません';

  @override
  String get errTasksNotLoaded => 'タスク一覧の読み込みが完了していません。しばらくしてからもう一度お試しください。';

  @override
  String get errTaskSaveFailed => 'タスクを保存できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errNoPermAssignTask => 'タスクを割り当てる権限がありません';

  @override
  String get errTaskNotFoundDeleted => 'タスクが見つかりません（削除された可能性があります）。';

  @override
  String get errNoPermWriteMeeting => 'ミーティングのノートに書き込む権限がありません';

  @override
  String get errNoteEditedElsewhereRetry => 'ノートが別の場所で編集されました。もう一度お試しください。';

  @override
  String get errSaveRetryOnline => '保存できませんでした。オンラインになってからもう一度お試しください。';

  @override
  String get errDeleteForeverNet => '完全に削除するにはネットワークが必要です';

  @override
  String get errUndoFailed => '元に戻せませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errMemberGone => 'このメンバーはもうワークスペースにいません';

  @override
  String get errCannotChangeOwnRole => '自分のロールは変更できません';

  @override
  String get errNoPermSetRole => 'このロールを設定する権限がありません';

  @override
  String get errRoleChangeFailed => 'ロールを変更できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errNoPermRemoveMember => 'このメンバーを削除する権限がありません';

  @override
  String get errMemberRemoveFailed => 'メンバーを削除できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errAttachViewOnly => '閲覧権限のみのため、ファイルの追加・削除はできません';

  @override
  String get errTaskEditedElsewhere => 'タスクは別の場所で編集されました';

  @override
  String get errNoteEditedElsewhere => 'ノートは別の場所で編集されました';

  @override
  String get errEventEditedElsewhere => '予定は別の場所で編集されました';

  @override
  String get errEventNotFoundElsewhere => '予定が見つかりません（別の場所で削除された可能性があります）。';

  @override
  String get errNoteNotFoundDeleted => 'ノートが見つかりません（削除された可能性があります）。';

  @override
  String get errNoteNotFoundElsewhere => 'ノートが見つかりません（別の場所で削除された可能性があります）。';

  @override
  String get errTaskNotFoundElsewhere => 'タスクが見つかりません（別の場所で削除された可能性があります）。';

  @override
  String get errAgendaNeedsItem => 'ミーティングのアジェンダには項目が1つ以上必要です';

  @override
  String get errConflictNoLonger => 'この競合はもう対応不要です。';

  @override
  String get errServerUnreachable => 'サーバーに接続できません';

  @override
  String get errFeatureUnavailable => 'この機能はこのバージョンではまだ利用できません。';

  @override
  String get errNotRejectedAnymore => 'この変更はもう拒否されていません。';

  @override
  String get errCalendarLoadFail => 'カレンダーを読み込めませんでした。オンラインになってからもう一度お試しください。';

  @override
  String get errNoPermViewCalendar => 'このワークスペースのカレンダーを閲覧する権限がありません';

  @override
  String get errTemplatesLoadFail =>
      'テンプレートを読み込めませんでした。オンラインになってからもう一度お試しください。';

  @override
  String get errTagsLoadFail => 'タグを読み込めませんでした。オンラインになってからもう一度お試しください。';

  @override
  String get errMembersLoadFail => 'メンバー一覧を読み込めませんでした。オンラインになってからもう一度お試しください。';

  @override
  String get errTrashLoadFail => 'ゴミ箱を読み込めませんでした。オンラインになってからもう一度お試しください。';

  @override
  String get errFoldersLoadFail => 'フォルダを読み込めませんでした。オンラインになってからもう一度お試しください。';

  @override
  String get errInviteLoadFail => '招待を読み込めませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errWorkspaceCreateFail => 'ワークスペースを作成できませんでした。接続を確認してもう一度お試しください。';

  @override
  String get errLocalDataOk => 'この端末に保存済みのデータは引き続き使えます。オンラインになってからもう一度お試しください。';

  @override
  String get errWeakNetLocalSafe =>
      '接続が弱い可能性があります。この端末に保存済みの内容は失われていません。オンラインになってからもう一度お試しください。';

  @override
  String get errNoPermViewNote => 'このノートを閲覧する権限がありません';

  @override
  String get errSaveFailed => '保存できませんでした';

  @override
  String get errShareStateLoadFail => '共有状態を読み込めませんでした。オンラインになってからもう一度お試しください。';

  @override
  String errRoleChangedElsewhere(String name, String role) {
    return '$nameのロールが$roleに変更されました';
  }

  @override
  String get repCustom => 'カスタムの繰り返し';

  @override
  String get repNone => '繰り返しなし';

  @override
  String repEveryNDays(int n) {
    return '$n日ごと';
  }

  @override
  String get repEveryDay => '毎日';

  @override
  String get repWeekdays => '平日（月〜金）';

  @override
  String repEveryNWeeks(int n, String names) {
    return '$n週間ごとの$names';
  }

  @override
  String repEveryWeek(String names) {
    return '毎週$names';
  }

  @override
  String repEveryNMonths(int n, int day) {
    return '$nか月ごと$day日';
  }

  @override
  String repEveryMonth(int day) {
    return '毎月$day日';
  }

  @override
  String repUntil(String date) {
    return '、$dateまで';
  }

  @override
  String repCount(int n) {
    return '、$n回';
  }

  @override
  String get repListSep => '・';

  @override
  String get wsfDangerHoldHint => '長押しで確定';

  @override
  String get settingsMoreLabelNotesFolder => '新規ノートの既定フォルダ';

  @override
  String get settingsMoreLabelNotesFontScale => 'エディタの文字サイズ';

  @override
  String get settingsMoreLabelNotesLineHeight => '行間';

  @override
  String get settingsMoreLabelNotesAutoChecklist => '[]をチェックリストに変換';

  @override
  String get settingsMoreLabelNotesSpell => 'スペルチェック';

  @override
  String get settingsMoreLabelNotesOpenLast => '編集中のノートを再度開く';

  @override
  String get settingsMoreLabelGestSwipeL => 'ノートを左にスワイプ';

  @override
  String get settingsMoreLabelGestSwipeR => 'ノートを右にスワイプ';

  @override
  String get settingsMoreLabelGestLong => 'ノートを長押し';

  @override
  String get settingsMoreLabelGestFab => '＋ボタンを1回タップ';

  @override
  String get settingsMoreLabelFbHaptics => '触覚フィードバック';

  @override
  String get settingsMoreLabelFbSounds => '操作音';

  @override
  String get settingsMoreLabelLookAccent => 'アクセントカラー';

  @override
  String get settingsMoreLabelLookDensity => '密度';

  @override
  String get settingsMoreLabelLookRadius => '角の丸み';

  @override
  String get settingsMoreLabelLookTouch => '最小タッチ領域';

  @override
  String get settingsMoreLabelLookHand => '利き手';

  @override
  String get settingsMoreLabelLookReach => '親指の届く範囲';

  @override
  String get settingsMoreLabelLookOnehand => '片手モード';

  @override
  String get settingsMoreLabelSetupDone => '初回セットアップ';

  @override
  String get settingsMoreLabelSetupOffered => '初回セットアップの案内済み';

  @override
  String get settingsMoreLabelWeekDragHint => '週表示のドラッグ作成ヒント表示済み';

  @override
  String get settingsMoreLabelNotesFabHint => 'テンプレート長押しヒント表示済み';

  @override
  String get smartDefaultTodo => 'やること';

  @override
  String get smartDefaultWeek => '今週編集';

  @override
  String get noteTimeWd1 => '月';

  @override
  String get noteTimeWd2 => '火';

  @override
  String get noteTimeWd3 => '水';

  @override
  String get noteTimeWd4 => '木';

  @override
  String get noteTimeWd5 => '金';

  @override
  String get noteTimeWd6 => '土';

  @override
  String get noteTimeWd7 => '日';

  @override
  String settingsLogDays(int n) {
    return '$n日';
  }

  @override
  String get tplMeetName => '会議';

  @override
  String get tplMeetDesc => '日時、参加者、議題、決定事項、タスク。';

  @override
  String get tplMeetTitle => '会議：[議題]';

  @override
  String get tplMeetTime => '日時';

  @override
  String get tplMeetTimeBody => '[日付]・[時刻]・[会議室]';

  @override
  String get tplMeetAttendees => '参加者';

  @override
  String get tplMeetAttendeesBody => '[@参加者]';

  @override
  String get tplMeetAgenda => '議題';

  @override
  String get tplMeetAgenda1 => '1. 進捗報告';

  @override
  String get tplMeetAgenda2 => '2. 決定すべき事項';

  @override
  String get tplMeetDecisions => '決定事項';

  @override
  String get tplDash => '—';

  @override
  String get tplMeetTasks => 'タスク';

  @override
  String get tplMeetTaskBody => '[タスク] — @担当者 — 期限';

  @override
  String get tplRetroName => 'レトロスペクティブ';

  @override
  String get tplRetroDesc => 'スプリントの振り返り：良かった点、改善点、アクション。';

  @override
  String get tplRetroTitle => 'スプリント[番号]のレトロ';

  @override
  String get tplRetroGood => '良かった点';

  @override
  String get tplBullet => '• ';

  @override
  String get tplRetroImprove => '改善点';

  @override
  String get tplRetroTry => '試すこと';

  @override
  String get tplRetroActions => 'アクション';

  @override
  String get tplRetroActionBody => '[アクション] — @担当者';

  @override
  String get tplTodoName => 'やることリスト';

  @override
  String get tplTodoDesc => '1日または1週間のコンパクトなチェックリスト。';

  @override
  String get tplTodoTitle => '今週のタスク';

  @override
  String get tplTodoPriority => '優先';

  @override
  String get tplTodoFirst => '[最も重要なタスク]';

  @override
  String get tplTodoSecond => '[2番目のタスク]';

  @override
  String get tplTodoOther => 'その他';

  @override
  String get tplMinName => '議事録';

  @override
  String get tplMinDesc => '標準的な議事録（日本語）。';

  @override
  String get tplMinTitle => '議事録';

  @override
  String get tplMinWhen => '日時';

  @override
  String get tplMinDateBody => '[2026/__/__] [__:__]';

  @override
  String get tplMinWho => '出席者';

  @override
  String get tplMinWhoBody => '[出席者の名前]';

  @override
  String get tplMinTopics => '議題';

  @override
  String get tplMinNum => '1. ';

  @override
  String get tplMinDecisions => '決定事項';

  @override
  String get tplMinNext => '次回';

  @override
  String get tplMinNextBody => '[日付]';

  @override
  String get lockRelockImmediately => 'すぐに';

  @override
  String get lockRelockOneMinute => '1分後';

  @override
  String get lockRelockFiveMinutes => '5分後';

  @override
  String get errRuleOnlyOwnerTransfer => '所有権を移せるのはオーナーだけです。';

  @override
  String get errRuleAlreadyOwner => 'すでにあなたがオーナーです。ほかのメンバーを選んでください。';

  @override
  String get errRuleRecipientNotMember => '受け取る人はこのワークスペースのメンバーである必要があります。';

  @override
  String get errRuleYouNotMember => 'あなたはもうこのワークスペースのメンバーではありません。';

  @override
  String get errRuleOnlyMemberDelete => 'メンバーはあなただけです。このワークスペースをなくすには削除してください。';

  @override
  String get errRuleOwnerMustTransfer => '退出する前に、ほかの人へオーナー権限を移してください。';

  @override
  String get errRulePersonGone => 'この人はもうワークスペースにいません。';

  @override
  String get errRuleUseLeaveInstead => '自分で退出するには「ワークスペースを退出」を使ってください。';

  @override
  String get errRuleNoPermRemove => 'メンバーを削除する権限がありません。';

  @override
  String get errRuleNoPermRemoveThis => 'このメンバーを削除する権限がありません。';

  @override
  String get errRuleOnlyOwnerDelete => 'ワークスペースを削除できるのはオーナーだけです。';

  @override
  String get errRuleNameMismatch => '入力した名前がワークスペース名と一致しません。';

  @override
  String get errEventTitleEmpty => '保存する前に予定名を入力してください。';

  @override
  String get errTaskTitleEmpty => '追加する前にタスク名を入力してください。';

  @override
  String get errTagNameEmpty => 'タグ名を入力してください';

  @override
  String get errFolderNameEmpty => 'フォルダ名を入力してください';

  @override
  String get errTemplateNameEmpty => 'テンプレート名を入力してください';

  @override
  String get errTagTaken => 'このタグはすでにあります';

  @override
  String get errFolderNameTaken => '同じ名前のフォルダがすでにあります';

  @override
  String get errTemplateNameTaken => '同じ名前のテンプレートがすでにあります';

  @override
  String wsUndoLeftDays(int n) {
    return '残り$n日';
  }

  @override
  String wsUndoLeftHours(int n) {
    return '残り$n時間';
  }

  @override
  String wsUndoLeftMinutes(int n) {
    return '残り$n分';
  }

  @override
  String get wsUndoLeftSoon => 'まもなく期限切れ';

  @override
  String authReasonUnlockApp(String app) {
    return '$appのロックを解除';
  }

  @override
  String get authReasonEnableLock => 'アプリのロックをオンにする';

  @override
  String get authReasonDisableLock => 'アプリのロックをオフにする';

  @override
  String get authReasonOpenNote => 'ロックされたノートを開く';

  @override
  String errEventLocationTooLong(int max) {
    return '場所は最大$max文字です。';
  }

  @override
  String get errNoteLinkSaveFailed => 'ノートのリンクを保存できませんでした';

  @override
  String routeNotFound(String uri) {
    return '見つかりません: $uri';
  }

  @override
  String get syncRejFallbackTitle => '変更';

  @override
  String presenceLabelOne(String names) {
    return '閲覧中: $names';
  }

  @override
  String presenceLabelMore(String names, int extra) {
    return '閲覧中: $namesほか$extra人';
  }

  @override
  String get calQuickRepeatDaily => '毎日繰り返し';

  @override
  String get calQuickRepeatWeekly => '毎週繰り返し';

  @override
  String get calQuickRepeatMonthly => '毎月繰り返し';

  @override
  String get calQuickRepeatYearly => '毎年繰り返し';

  @override
  String get storedCopyWord => 'コピー';

  @override
  String get storedTeamTemplateDesc => 'チームのテンプレート。';

  @override
  String get storedSmartFolderFallback => 'スマートフォルダ';

  @override
  String get crashBlockTitle => '問題が発生しました';

  @override
  String get crashBlockText => 'この画面で問題が発生したため表示できません。もう一度試すか、ノートに戻ってください。';

  @override
  String get crashBlockRetry => 'もう一度試す';

  @override
  String get crashBlockHome => 'ノートに戻る';

  @override
  String get exportEstimateLabel => '推定サイズ';

  @override
  String get exportEstimateNone => '未選択';

  @override
  String unreadBadgeLabel(int count) {
    return '未読$count件';
  }

  @override
  String unreadElsewhereLabel(int count) {
    return '他のワークスペースに未読$count件';
  }

  @override
  String get errExportWriteFailed =>
      '共有するファイルを作成できませんでした。空き容量を確認して、もう一度お試しください。';

  @override
  String get wsDefaultName => 'マイワークスペース';

  @override
  String get authChooseLocalUser => 'この端末のユーザー';

  @override
  String get authProfileEmailLocal => 'データはこの端末にあり、どのアカウントにも紐付いていません。';

  @override
  String get settingsCalOpenWith => 'カレンダーを開いたとき';

  @override
  String get settingsCalView => '既定のビュー';

  @override
  String get settingsCalViewHint =>
      'アプリを開くたびに、最初はこの表示でカレンダーが開きます。中でいつでも切り替えられます。';

  @override
  String get settingsCalViewMonth => '月';

  @override
  String get settingsCalViewWeek => '週';

  @override
  String get settingsCalViewDay => '日';

  @override
  String get settingsCalViewList => 'リスト';

  @override
  String get authLoginEmailLabel => 'メールアドレス';

  @override
  String get authLoginPasswordLabel => 'パスワード';

  @override
  String get authLoginSubmitIn => 'ログイン';

  @override
  String get authLoginSubmitUp => 'アカウントを作成';

  @override
  String get authLoginToggleToUp => 'アカウントをお持ちでない方は登録';

  @override
  String get authLoginToggleToIn => 'アカウントをお持ちの方はログイン';

  @override
  String get authLoginForgot => 'パスワードをお忘れですか？';

  @override
  String get authLoginResetSent =>
      'このメールアドレスにアカウントがある場合、パスワード再設定のメールを送信しました。受信トレイをご確認ください。';

  @override
  String get authLoginErrEmail => 'メールアドレスの形式が正しくありません。';

  @override
  String get authLoginErrPasswordShort => 'パスワードは6文字以上にしてください。';

  @override
  String get authLoginErrWrong => 'メールアドレスまたはパスワードが正しくありません。';

  @override
  String get authLoginErrEmailInUse => 'このメールアドレスは登録済みです。ログインしてください。';

  @override
  String get authLoginErrWeak => 'パスワードが弱すぎます。6文字以上にしてください。';

  @override
  String get authLoginErrTooMany => '試行回数が多すぎます。しばらくしてからもう一度お試しください。';

  @override
  String get authLoginErrDisabled => 'このアカウントは無効になっています。';

  @override
  String get settingsAccountViaEmail => 'メールでログイン中';

  @override
  String get syncHeadDisabled => '同期はオフです';

  @override
  String get syncHeadDisabledText =>
      'メモ・カレンダー・タスクはこの端末に安全に保存されています。複数の端末で使うには同期をオンにしてください。';

  @override
  String get syncHeadDisabledAccountText =>
      '同期にはアカウントでのサインインが必要です。現在はこの端末内のデータを使っています。';

  @override
  String get syncHeadDisabledConsentText => '同期する前に利用規約への同意が必要です。';

  @override
  String get syncHeadDisabledNoServerText =>
      'サーバーに接続できないため同期できません。データはこの端末に安全に保存されています。';

  @override
  String get syncEnableBtn => '同期をオンにする';

  @override
  String get syncChipDisabled => '同期オフ';

  @override
  String get syncAccountTitle => 'アカウントに同期';

  @override
  String get syncAccountSubOn => 'メモ・カレンダー・タスクをアカウントと同期しています';

  @override
  String get syncAccountSubOff => 'オフ：データはこの端末のみに保存されます';

  @override
  String get syncAccountNeedAccount => 'メールアカウントでサインインすると使えます';

  @override
  String get syncAccountNeedConsent => '先に利用規約への同意が必要です';

  @override
  String get syncAccountNoServer => 'サーバーに接続できません';

  @override
  String get syncOptInTitle => 'アカウントに同期しますか？';

  @override
  String get syncOptInText =>
      'オンにすると、メモ・カレンダー・タスクがアカウントに紐づけてGoogle Cloudのサーバー（Firebase、台湾）にも保存され、複数の端末で使えます。ロック中のメモはこの端末から出ることはありません。設定 › 同期でいつでもオフにできます。';

  @override
  String get syncOptInEnable => '同期をオンにする';

  @override
  String get syncOptInLater => '今はしない（この端末のみ）';

  @override
  String get syncLocalOnly => 'この端末のみ';

  @override
  String get syncLocalOnlyHint => 'ロック中のメモはアカウントに同期されません。';

  @override
  String get syncHeadErrorPermissionText =>
      'サーバー側の設定がまだ整っておらず、同期が許可されていません。変更はこの端末に安全に保存されており、準備ができ次第送信されます。';

  @override
  String get authDelConfirmPasswordHint => 'パスワード';

  @override
  String get authDelConfirmVerifyBtn => 'パスワードを確認';

  @override
  String get authDelRunning => 'サーバー上のアカウントデータを削除しています…';

  @override
  String get authDelErrCloudNetwork =>
      '途中で接続が切れたため、一部しか削除できていません。ネットワークに再接続して「再試行」をタップすると続きを削除します。次にアプリを開いたときも自動で再開します。';

  @override
  String get authDelErrCloudPermission =>
      'サーバーが削除を拒否しました（サーバー側の設定が未完了です）。これ以上は削除されておらず、この端末のデータはそのままです。';

  @override
  String get authDelRetry => '再試行';

  @override
  String get authDelDoneCloud1 => 'アカウントのデータをサーバーから削除しました';

  @override
  String get authDelDoneCloud2 => 'ログイン用アカウントを削除しました。このアカウントでは再ログインできません';

  @override
  String get authDelDoneCloud3 => 'この端末にあるデータはそのまま残ります';

  @override
  String get syncErrorDetailLabel => '技術的な詳細';

  @override
  String get syncHeadDisabledFirebaseText =>
      'Firebase を初期化できなかったため、実アカウントがなく同期できません。データはこの端末に安全に保存されています。';

  @override
  String get dailyBannerTitle => 'ワークスペース全体で共有する1つのノート';

  @override
  String get dailyBannerSub => '1日につきノートは1つ。ワークスペースの誰が開いても同じノートです。';

  @override
  String dailyGhostTitle(String dm) {
    return '$dmのノートはまだありません';
  }

  @override
  String get dailyGhostText => '下をタップして作成します。チーム全員が同じノートを見ます。';

  @override
  String get dailyGhostTextSolo => '下をタップして作成します。';

  @override
  String get dailyGhostViewOnly => '閲覧のみの権限のため、新しいノートは作成できません。';

  @override
  String get dailyCreate => 'ノートを作成';

  @override
  String get dailyHint => '入力を始める…';

  @override
  String get dailyTemplateBtn => '日付テンプレートを挿入';

  @override
  String get dailyTplGoals => '今日の目標';

  @override
  String get dailyTplDone => 'やったこと';

  @override
  String get dailyTplBlockers => '課題';

  @override
  String get dailyTplTomorrow => '明日やること';

  @override
  String get dailyTasksTitle => 'このノートのタスク';

  @override
  String get dailyTasksNone => 'この日のデイリーノートに紐づくタスクはまだありません。';

  @override
  String get dailyToCalendar => 'カレンダーで1日を見る';

  @override
  String get dailySwipeHint => '横にスワイプで日付を変更';

  @override
  String get dailySaved => '保存済み';

  @override
  String get dailySavedOffline => '端末に保存済み · 未同期';

  @override
  String get dailySaveFailed => '保存できませんでした。後でもう一度お試しください';

  @override
  String get dailyEditorLabel => 'デイリーノートの本文';

  @override
  String get localMigTitle => 'この端末のデータをアカウントに移しますか？';

  @override
  String get localMigText => 'ログイン前に作成したデータです。アカウントに移すと、すべての端末で使えます。';

  @override
  String localMigCounts(int notes, int tasks, int events) {
    return 'メモ$notes件 · タスク$tasks件 · 予定$events件';
  }

  @override
  String get localMigKeepNote =>
      'どちらを選んでも、この端末のデータは削除されません。ロックしたメモはこの端末にだけ残り、同期されません。';

  @override
  String get localMigDo => 'アカウントに移す';

  @override
  String get localMigLater => 'あとで';

  @override
  String get localMigNever => '移さない';

  @override
  String get localMigRunning => 'データを移しています…';

  @override
  String localMigProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get localMigDoneTitle => '移行が完了しました';

  @override
  String localMigDoneText(int notes, int tasks, int events) {
    return 'メモ$notes件、タスク$tasks件、予定$events件をアカウントに移しました。';
  }

  @override
  String localMigLockedNote(int n) {
    return 'ロックしたメモ$n件はこの端末にだけ残り、同期されません。';
  }

  @override
  String localMigBroken(int n) {
    return '読み取れない項目が$n件あり、スキップしました。';
  }

  @override
  String get localMigFailTitle => '移行が完了していません';

  @override
  String get localMigFailText =>
      '移せた分はそのまま残ります。今すぐ再試行するか、次回アプリを開いたときにもう一度確認します。';

  @override
  String get localMigRetry => '再試行';

  @override
  String get localMigClose => '閉じる';

  @override
  String get localDataTitle => 'この端末のデータ';

  @override
  String get localDataLead =>
      'ログイン前に作成した内容はこの端末に残っています。いつでもアカウントに移せます。端末からは何も削除されません。';

  @override
  String get localDataNone => 'この端末にログイン前のデータがないか、実際のアカウントにログインしていないため移せません。';

  @override
  String get localDataStateNever => 'アカウントに未移行';

  @override
  String get localDataStateDone => 'アカウントに移行済み';

  @override
  String get localDataStateInProgress => '移行が途中です';

  @override
  String get localDataMove => 'アカウントに移す';

  @override
  String get localDataResume => '移行を続ける';

  @override
  String localDataUndoInfo(int days) {
    return 'あと$days日以内なら元に戻せます。移行で作られ、まだ編集していない項目だけが削除されます。';
  }

  @override
  String get localDataUndo => '移行を元に戻す';

  @override
  String get localDataUndoAskTitle => '移したデータをアカウントから削除しますか？';

  @override
  String get localDataUndoAskText =>
      '移行で作られ、編集していない項目だけを削除します。この端末の元データには触れず、後で再度移せます。';

  @override
  String get localDataUndoConfirm => '元に戻す';

  @override
  String get localDataUndoCancel => '残す';

  @override
  String localDataUndoResult(int removed) {
    return 'アカウントから$removed件を削除しました。';
  }

  @override
  String localDataUndoKept(int kept) {
    return '編集済みまたは使用中の$kept件は残しました。';
  }

  @override
  String get localMigPausedTitle => '一時停止';

  @override
  String get localMigPausedText =>
      '送信キューが満杯か、利用上限に達しました。ここまでに移した分は保持されます。数分後または明日に「続ける」を押してください。';

  @override
  String get localMigResume => '続ける';

  @override
  String get settingsCatItemLocalDataTitle => 'この端末のデータ';

  @override
  String get settingsCatItemLocalDataDesc => 'アカウントへ移行、7日以内なら元に戻せます';

  @override
  String get authLoginOr => 'または';

  @override
  String get authProviderUnavailableNotBuilt => 'このバージョンでは利用できません';

  @override
  String get authProviderUnavailableNotConfigured => 'このバージョンでは未設定です';

  @override
  String get authProviderUnavailablePlatform => 'この端末では対応していません';

  @override
  String get authLoginErrNotConfigured =>
      'このログイン方法はまだ設定されていません。メールを使うか、後でもう一度お試しください。';

  @override
  String get authLoginErrAccountExists =>
      'このメールアドレスは別の方法で登録済みです。先にその方法でログインすると、アカウントが自動的に連携されます。';

  @override
  String wsLostNotice(String name) {
    return '「$name」から外れたため、個人用スペースに切り替えました';
  }

  @override
  String get wsLostNoticeUnknown => '開いていたスペースから外れたため、個人用スペースに切り替えました';

  @override
  String get reminderWorkspaceGone => 'このリマインダーは参加していないスペースのため開けません';

  @override
  String get reminderWorkspaceUnreachable =>
      'このリマインダーのスペースを開けませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get authLoginErrRevoke =>
      'Appleのログイン権限を取り消せなかったため、何も削除していません。もう一度お試しください。';

  @override
  String get authDelConfirmVerifyGoogle => 'Googleで確認';

  @override
  String get authDelConfirmVerifyApple => 'Appleで確認';

  @override
  String get authDelAppleByHand =>
      'Appleでのログインも設定されています。この端末ではその権限を取り消せません。削除後、Appleデバイスの「設定」で自分の名前を開き、「Appleでサインイン」からこのアプリを削除してください。';

  @override
  String get authDelAppleOtherDevice =>
      'このアカウントはAppleでのみログインしているため、iPhoneまたはiPadでの確認が必要です。そちらでアプリを開いて削除してください。';

  @override
  String get authErrWrongAccount => 'ログイン中のアカウントと異なります。正しいアカウントを選んでください。';

  @override
  String get inviteLinkHint => 'またはリンクを送る：開くとアプリで招待が表示されます（プレビューのみ、まだ参加しません）';

  @override
  String get inviteLinkCopy => 'リンクをコピー';

  @override
  String get inviteLinkCopied => 'リンクをコピーしました';

  @override
  String get inviteLinkSend => 'リンクを送る';

  @override
  String inviteLinkShareText(String app) {
    return '$app のスペースへの招待';
  }

  @override
  String get reauthTitle => '続けるには本人確認が必要です';

  @override
  String get reauthText => 'この操作には直近のログインが必要です。確認後すぐに操作を続けます。ログアウトはされません。';

  @override
  String get reauthAppleOtherDevice =>
      'このアカウントは Apple のみでログインするため、iPhone か iPad での本人確認が必要です。その端末で操作してください。';

  @override
  String get authProfileEmailApple =>
      'Apple アカウントから取得（Apple の非公開リレーアドレスの場合があります）。ここでは編集できません。';

  @override
  String get authProfileEmailPassword => 'ログインに使うメールアドレスです。ここでは編集できません。';

  @override
  String get memberUnnamed => 'このメンバー';

  @override
  String get wsTransferTargetHead => '新しいオーナー';

  @override
  String get wsTransferAmbiguous =>
      '名前未設定のメンバーが複数いて区別できません。先にプロフィールで名前を設定してもらってください。';

  @override
  String get authDelOwnerLoadFail =>
      'オーナーになっているワークスペースを確認できませんでした。続けるには接続が必要です。';

  @override
  String get offlineLocalOnly => 'オフライン — 変更はこの端末に保存されます';

  @override
  String get savedLocalOnly => 'この端末に保存しました。';

  @override
  String get settingsMoreOfflineLeadLocal =>
      'ノート、予定、タスクはこの端末に保存されているため、オフラインでも閲覧・編集できます。';

  @override
  String get connectivityResultNowLocal => 'すぐにできます。変更はこの端末に保存されます。';

  @override
  String get settingsSyncRuleNoneLocal => 'この端末に保持します。';

  @override
  String get shareSendFailed => '送信できませんでした。コピーは引き続き使えます。';

  @override
  String get findReplaceToggle => '置換';

  @override
  String get findReplaceHint => '置換後の文字…';

  @override
  String get findReplaceOne => '置換';

  @override
  String get findReplaceAll => 'すべて置換';

  @override
  String findReplaced(int n) {
    return '$n件置換しました';
  }

  @override
  String get findReplaceMarksHint => '置換では、アクセント記号まで一致した箇所だけが対象です。';

  @override
  String get findReplaceFailed => '置換できませんでした。ノートを開き直してもう一度お試しください。';

  @override
  String trashDeletedAt(String when) {
    return '削除済み · $when';
  }

  @override
  String get tplSaveTitle => 'テンプレートとして保存';

  @override
  String get tplSaveName => 'テンプレート名';

  @override
  String get tplSaveDropped => '添付ファイル、コメント、担当者は含まれません。';

  @override
  String get tplSaveAction => 'テンプレートを保存';

  @override
  String get tplSavedFromNote => 'テンプレートとして保存しました';

  @override
  String get tplSavedView => 'テンプレートを表示';

  @override
  String get settingsCalReminder => '既定のリマインダー';

  @override
  String get settingsCalReminderHint => '新しい予定にのみ適用されます。予定ごとに変更できます。';

  @override
  String get settingsCalReminderTimed => '時刻のある予定';

  @override
  String get settingsCalReminderAllDay => '終日の予定（9:00を基準）';

  @override
  String get settingsCalReminderSameDay => '当日9:00';

  @override
  String get wsfAskNewLinkPlain => '招待した人に新しいリンクを依頼する';

  @override
  String get wsfAskNewInvitePlain => '招待した人に新しい招待を依頼する';

  @override
  String get wsfInviteExpiredTextPlain =>
      'この招待リンクは期限切れです。招待した人に新しいリンクを依頼してください。';

  @override
  String get wsfWrongAccountPlain => 'この招待は別のアカウント宛てです。正しいアカウントでログインしてください。';

  @override
  String get wsfAskShared => 'メッセージを共有しました';

  @override
  String get wsfAskShareText => 'いただいた招待が使えなくなりました。新しい招待を送っていただけますか。';

  @override
  String get edGoneTrashed =>
      'このノートはゴミ箱にあります。入力した内容はまだ保存されていません。復元すると編集を続けられます。';

  @override
  String get edGoneTrashedClean => 'このノートはゴミ箱にあります。復元すると編集を続けられます。';

  @override
  String get edGoneTrashedView => 'このノートはゴミ箱にあります。';

  @override
  String get edGonePurged =>
      'このノートは別の端末で完全に削除されました。内容を失わないように新しいノートとして保存してください。';

  @override
  String get edGonePurgedView => 'このノートは完全に削除されました。';

  @override
  String get edGoneRestore => '復元';

  @override
  String get edGoneKeep => '新しいノートとして保存';

  @override
  String get edGoneClose => '閉じる';

  @override
  String get edGoneFailed => '実行できませんでした。入力内容は画面に残っています。もう一度お試しください。';

  @override
  String get syncHeadFirstDownload => '初回のダウンロード中';

  @override
  String get syncHeadFirstDownloadText =>
      'ノート、カレンダー、タスクをこの端末に取り込んでいます。そのままアプリを使えます。';

  @override
  String get notifMarkRead => '既読にする';

  @override
  String get prefsSaveFailed => 'この端末に設定を保存できませんでした。次にアプリを開くと元に戻る可能性があります。';

  @override
  String get reminderScheduleFailed => 'この端末で一部のリマインダーを設定できませんでした。';

  @override
  String get imagePanLeft => '左側を表示';

  @override
  String get imagePanRight => '右側を表示';

  @override
  String get imagePanUp => '上側を表示';

  @override
  String get imagePanDown => '下側を表示';

  @override
  String wsLostNoticeUnsent(String name, int n) {
    return '「$name」のメンバーではなくなったため、個人スペースに戻りました。未送信の変更$n件は保存されませんでした。';
  }

  @override
  String wsLostNoticeUnknownUnsent(int n) {
    return '開いていたスペースのメンバーではなくなったため、個人スペースに戻りました。未送信の変更$n件は保存されませんでした。';
  }

  @override
  String wsLostUnsentElsewhere(int n) {
    return '共有スペースのメンバーではなくなりました。そのスペースの未送信の変更$n件は保存されませんでした。';
  }

  @override
  String get edSizeNear => 'このノートは同期できる上限（約900KB）に近づいています。一部を別のノートに移してください。';

  @override
  String get edSizeOver =>
      'このノートは大きすぎて同期できません。文章はこの端末にすべて残っています。短くするか分割すると再び同期できます。';

  @override
  String get dbFailTitle => 'この端末のデータを開けませんでした';

  @override
  String get dbFailNewer =>
      'このデータは新しいバージョンのアプリで作成されています。アプリを更新してください。データはそのまま残っています。';

  @override
  String get dbFailCorrupt =>
      'データファイルが壊れているため読み込めません。ファイルは削除せずに保持しています。アプリを削除するとファイルも失われるので、削除しないでください。';

  @override
  String get dbFailFull =>
      '端末の空き容量が足りません。空き容量を確保してから、もう一度お試しください。データはそのまま残っています。';

  @override
  String get dbFailOther =>
      'データを開くときにエラーが発生しました。ファイルは削除せずに保持しています。もう一度お試しください。';

  @override
  String get dbFailRetry => '再試行';

  @override
  String get edBlockNewer =>
      '新しいバージョンのアプリで作成されたブロックです（読み取り専用）。編集するにはアプリを更新してください。';

  @override
  String importProgress(int done, int total) {
    return '読み込み中 $done/$total';
  }

  @override
  String get importStop => '読み込みを中止';

  @override
  String get importStopped => '中止しました。何も読み込まれていません。';

  @override
  String get settingsPrefsExportReimport =>
      'アプリに再び読み込むには、JSONデータを含む形式を選んでください。コメント、添付ファイル、バージョン履歴、ゴミ箱のノート、900KBを超えるノートは読み込まれません。同期した別の端末には、ピン留めは反映されず、日付は読み込んだ日時になります。';

  @override
  String settingsPrefsExportTooBig(int mb) {
    return 'このエクスポートは${mb}MBを超えるため、アプリに再び読み込めません。一部のデータを除いてください。';
  }

  @override
  String get dbRescue => '読み取れるデータを保存';

  @override
  String get dbRescueBusy => 'データを読み取っています…';

  @override
  String dbRescueDone(int notes, int events, int tasks) {
    return 'ノート$notes件、予定$events件、タスク$tasks件をまとめました。添付ファイルは含まれていません。';
  }

  @override
  String dbRescueLost(int count) {
    return '読み取れなかった項目：$count件。';
  }

  @override
  String get dbRescueLostUnknown => '読み取れない部分があります。件数は分かりません。';

  @override
  String dbRescuePartial(int count) {
    return '一部だけ復元できたノート：$count件。';
  }

  @override
  String dbRescueLocked(int count) {
    return 'ロック中のノートの項目は含めていません：$count件。';
  }

  @override
  String get dbRescueNothing => 'このファイルからは何も読み取れませんでした。';

  @override
  String get dbRescueCancelled => 'まだ保存されていません。もう一度タップして保存先を選んでください。';

  @override
  String get dbRescueFail => 'ファイルを作成できませんでした。空き容量が不足している可能性があります。';

  @override
  String get dbFresh => '空のデータで始める';

  @override
  String get dbFreshConfirm =>
      '破損したファイルは名前を変えて端末に残します。アプリは削除しません。新しい空のデータファイルを作成します。';

  @override
  String dbFreshUnsent(int count) {
    return '未送信の変更$count件はサーバーに送られません。';
  }

  @override
  String get dbFreshUnsentUnknown => '未送信の変更が何件あるか分かりません。それらはサーバーに送られません。';

  @override
  String dbFreshLocked(int count) {
    return 'ロック中のノートの$count件は保存したファイルに含まれず、元に戻りません。';
  }

  @override
  String get dbFreshThenSync => 'その後、データはサーバーから再びダウンロードされます。';

  @override
  String get dbFreshThenImport => 'その後、保存したファイルを取り込めるようにインポート画面を開きます。';

  @override
  String get dbFreshYes => '空のデータを作成';

  @override
  String get dbFreshNo => 'キャンセル';

  @override
  String get dbFreshFail => '新しいデータを作成できませんでした。古いファイルはそのままです。もう一度お試しください。';

  @override
  String get keptHead => '保管している破損データ';

  @override
  String get keptInfo => '削除するまでこの端末に残ります。アプリが自動で削除することはありません。';

  @override
  String get keptDelete => 'この控えを削除';

  @override
  String get keptDeleteTitle => 'この控えを完全に削除しますか？';

  @override
  String get keptDeleteText => '元に戻せません。必要な場合は、先に読み取れる部分を保存してください。';

  @override
  String get keptDeleteYes => '完全に削除';

  @override
  String get keptDeleteNo => '残す';

  @override
  String get keptDeleteFail => '削除できませんでした。控えは端末に残っています。もう一度お試しください。';

  @override
  String get keptMoving => 'この控えは移動の途中です。アプリを開き直して完了させると削除できます。';

  @override
  String exportLimitNotes(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'ノートが$countString件あり、1回の読み込み上限$maxString件を超えています。このファイルは読み込み直せません。';
  }

  @override
  String exportLimitEvents(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '予定が$countString件あり、1回の読み込み上限$maxString件を超えています。このファイルは読み込み直せません。';
  }

  @override
  String exportLimitTasks(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'タスクが$countString件あり、1回の読み込み上限$maxString件を超えています。このファイルは読み込み直せません。';
  }

  @override
  String exportLimitTemplates(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'テンプレートが$countString件あり、1回の読み込み上限$maxString件を超えています。このファイルは読み込み直せません。';
  }

  @override
  String exportLimitFiles(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'ファイル数が$countString件で、1回の読み込み上限$maxString件を超えています。このファイルは読み込み直せません。';
  }

  @override
  String exportLimitHuge(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '$maxString KBを超えるノート$countString件は、読み込み直すときに除外されます。';
  }

  @override
  String get exportLimitKeep => '保管用のファイルは作成できます。';

  @override
  String exportLimitUnzipped(int count, int max) {
    return '展開後のデータは$count MBで、上限の$max MBを超えています。このファイルは読み込み直せません。';
  }

  @override
  String get dbWriteFailed => 'この端末に変更を保存できませんでした。もう一度お試しください。';

  @override
  String get errDiskFull =>
      '端末の空き容量が足りません。空き容量を確保してから、もう一度お試しください。データはそのまま残っています。';

  @override
  String syncQueueMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'ほか$countString件の変更';
  }
}
