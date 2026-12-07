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
  String get aboutCopyright => '© 2026 Team Calendar Notes';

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
  String get languageScope =>
      '「アプリについて」「ヘルプ」「言語」とカレンダーにすぐ反映されます。他の画面は順次翻訳されます。';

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
  String get noteActLockedHint =>
      '閲覧のみの権限のため、移動・タグ付け・複製・削除はロックされています。ピン留めは使えます。';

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
  String noteActSemanticsLocked(String label) {
    return '$label（閲覧のみのためロック中）';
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
  String get notesCreate => 'ノートを作成';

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
  String get newNoteViewOnlyText =>
      'Studio Hoa Maiでの現在の役割ではノートを作成できません。管理者に権限の変更を依頼するか、別のワークスペースに切り替えてください。';

  @override
  String get notesSwitchWorkspace => 'ワークスペースを切り替え';

  @override
  String get notesSwitchSoon => 'ワークスペースの切り替えは後のステップで追加されます';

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
  String get notesSoon => 'この画面は後のステップで追加されます';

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
  String get calSearchSoon => '予定の検索は後のステップで追加されます';

  @override
  String get calMoreSoon => 'この画面は後のステップで追加されます';

  @override
  String get calOfflineDetailsSoon => 'オフライン表示は後のステップで追加されます';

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
  String get calQuickDetailSoon => '予定の詳細（繰り返し、招待、場所など）は後のステップで追加されます';

  @override
  String get calQuickTimeSoon => '時刻とタイムゾーンの詳細選択は後のステップで追加されます';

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
  String get calShareSoon => '予定の共有は後のステップで追加されます';

  @override
  String get calMore => 'その他';

  @override
  String get calDuplicateSoon => '予定の複製は後のステップで追加されます';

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
  String get calNoteSoon => '予定のノートは後のステップで追加されます';

  @override
  String get calYourTime => 'あなたのタイムゾーンでの時刻 · ';

  @override
  String get calOriginalZone => '元のタイムゾーン：';

  @override
  String get calOngoing => '進行中';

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
  String get calDeletedNoUndo => '削除しました';

  @override
  String get calLocationTitle => '場所';

  @override
  String get calLocationHint => '会議室、住所、または会議リンク';

  @override
  String get calLocationLocked => '場所は閲覧のみで、編集はできません。';

  @override
  String get calLocationNote => '場所はテキストのみです（地図は未対応）。Webリンクは開く前に確認します。';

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
  String get dayDailySoon => 'デイリーノートは後のステップで追加されます';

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
  String get dayRemoveTime => '時刻を外す（期限日のみ残す）';

  @override
  String get dayOfflineBanner => 'オフライン — 読み込み済みのデータを表示中。変更は後で同期します';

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
  String meetingQuickLabel(String title) {
    return '$titleのクイックメモ';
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
  String get calWidget => 'カレンダーウィジェット';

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
  String get taskDoneDocTitle => '第4四半期の計画会議';

  @override
  String get planBack => '戻る';

  @override
  String get planSoon => 'この画面は次のステップで追加されます';

  @override
  String get planFree => '無料';

  @override
  String get planTeam => 'Team';

  @override
  String get planG1 => 'G1待ち — 数値は仮のもので価格は未確定 · G1が有料プラン付きの1.0リリースを選んだ場合のみ有効';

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
  String get planManage => 'サブスクリプションを管理';

  @override
  String get planRestore => '購入を復元';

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
  String get planUpgradeUnavailable =>
      'このバージョンでは課金は利用できません。プランと価格はG1の決定後に提供されます。';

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
  String get notifUnreadLabel => '未読';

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
  String get shareChangeRoles => 'メンバーでロールを変更';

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
  String get shareSoon => 'OSの共有シートは次のステップで追加されます';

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
  String get linkShareCancel => 'キャンセル';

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
  String get linkShareCreating => 'リンクを作成中…';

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
  String get linkShareUnsupported => 'このタイプのリンクはまだ開けません';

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
}
