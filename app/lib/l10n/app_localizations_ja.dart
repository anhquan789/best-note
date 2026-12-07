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
}
