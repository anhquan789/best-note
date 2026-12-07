// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settingsTitle => 'Settings';

  @override
  String get commonBack => 'Back';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get aboutTitle => 'Help and version';

  @override
  String get aboutVersion => 'Version';

  @override
  String aboutVersionLine(String version) {
    return 'Version $version';
  }

  @override
  String get aboutBuild => 'Build';

  @override
  String get aboutPlatform => 'Platform';

  @override
  String get aboutOffline =>
      'Offline — web links (support page, policies) can’t be opened yet';

  @override
  String get aboutSupport => 'Support';

  @override
  String get aboutMail => 'Email support';

  @override
  String get aboutCopiedMail => 'Support email address copied';

  @override
  String get aboutLangs => 'Available in';

  @override
  String get aboutLangsSub => 'Tiếng Việt · 日本語 · English';

  @override
  String get aboutInfoTitle => 'Details to include when reporting a problem';

  @override
  String get aboutCopyInfo => 'Copy details';

  @override
  String get aboutCopiedInfo => 'Version details copied';

  @override
  String get aboutLegal => 'Legal';

  @override
  String get aboutPrivacy => 'Privacy policy';

  @override
  String get aboutTerms => 'Terms of use';

  @override
  String get aboutCopyright => '© 2026 Team Calendar Notes';

  @override
  String get helpTitle => 'Help';

  @override
  String get helpFaq => 'Frequently asked questions';

  @override
  String get faq1Q => 'Does the app work without a connection?';

  @override
  String get faq1A =>
      'Yes. Notes and the calendar are stored on your device, so you can read and edit them without a connection.';

  @override
  String get faq2Q => 'Can I get a deleted note back?';

  @override
  String get faq2A =>
      'Yes. Deleted notes stay in the trash for a while before they are removed for good; restore them from there.';

  @override
  String get faq3Q => 'My week starts on Sunday — how do I change it?';

  @override
  String get faq3A =>
      'Go to Settings › Language and region › Week starts on, then pick the day you want.';

  @override
  String get faq4Q => 'The text is too small — how do I enlarge it?';

  @override
  String get faq4A =>
      'Go to Settings › Text size and accessibility, then choose a size or let the app follow your device.';

  @override
  String get faq5Q => 'How do I switch between light and dark?';

  @override
  String get faq5A =>
      'Go to Settings › Appearance, then choose Light, Dark or Follow system.';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageLead =>
      'Choose your preferred language. It changes immediately — no reinstall or sign-in needed.';

  @override
  String get languageOffline =>
      'Offline — the language still changes instantly (the text is built into the app)';

  @override
  String get languageSystem => 'Follow device language';

  @override
  String get languageNameVi => 'Vietnamese';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageNameJa => 'Japanese';

  @override
  String get languagePreview => 'Preview';

  @override
  String get languagePreviewKept =>
      'What you write stays as it is and is never translated';

  @override
  String get languageScope =>
      'Applies now to About, Help, Language and the calendar; other screens will be translated step by step.';

  @override
  String languageFormatLine(String date, String number) {
    return 'Date: $date · Number: $number';
  }
}
