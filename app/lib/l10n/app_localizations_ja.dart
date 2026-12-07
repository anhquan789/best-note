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
}
