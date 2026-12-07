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

  @override
  String get noteActPin => 'Pin';

  @override
  String get noteActUnpin => 'Unpin';

  @override
  String get noteActPinSub => 'Only you see this pin';

  @override
  String get noteActMoveFolder => 'Move to folder';

  @override
  String get noteActNoFolder => 'No folder';

  @override
  String get noteActAddTags => 'Add tags';

  @override
  String get noteActNoTags => 'No tags yet';

  @override
  String get noteActLockedPreview => 'Locked note';

  @override
  String get noteActStyle => 'Color and icon';

  @override
  String get noteActStyleSub => 'Shown in the list and on note cards';

  @override
  String get noteActDuplicate => 'Duplicate';

  @override
  String get noteActDuplicateSub => 'Make a copy to edit separately';

  @override
  String get noteActDelete => 'Delete';

  @override
  String get noteActDeleteSub => 'Goes to the trash, can be undone';

  @override
  String get noteActLockedHint =>
      'You have view-only access, so Move, Add tags, Duplicate and Delete are locked. Pin still works.';

  @override
  String get noteActTagsTitle => 'Add tags';

  @override
  String get noteActFolderTitle => 'Move to folder';

  @override
  String get noteActDone => 'Done';

  @override
  String get noteActUndo => 'Undo';

  @override
  String get noteActToastPinned => 'Pinned — only you see it';

  @override
  String get noteActToastUnpinned => 'Unpinned';

  @override
  String get noteActToastPinLimit =>
      'You have pinned 5 notes. Unpin one to pin another.';

  @override
  String get noteActToastOutOfFolder => 'Moved out of the folder';

  @override
  String get noteActToastTags => 'Tags updated';

  @override
  String get noteActToastDuplicated => 'Note duplicated';

  @override
  String get noteActToastTrashed => 'Moved to trash';

  @override
  String get noteActToastFailed => 'Couldn’t do that. Try again later.';

  @override
  String noteActLockedLabel(String title) {
    return '$title, locked';
  }

  @override
  String noteActToastMoved(String folder) {
    return 'Moved to “$folder”';
  }

  @override
  String noteActSemanticsMore(String title) {
    return 'Note actions: $title';
  }

  @override
  String noteActSemanticsLocked(String label) {
    return '$label (locked because you have view-only access)';
  }

  @override
  String get pinnedTitle => 'Pinned and Recent';

  @override
  String get pinnedBack => 'Back';

  @override
  String get pinnedPinned => 'Pinned';

  @override
  String get pinnedRecent => 'Recently opened';

  @override
  String get pinnedAll => 'All notes';

  @override
  String get pinnedNonePinned => 'No pinned notes yet.';

  @override
  String get pinnedHint =>
      'Tap the pin icon on a card to pin or unpin. You can pin up to 5 notes.';

  @override
  String get pinnedEmptyTitle => 'No recent notes';

  @override
  String get pinnedEmptyText =>
      'Notes you open will show here for quick return.';

  @override
  String get pinnedEmptyAction => 'Back to list';

  @override
  String get pinnedToastPinned => 'Pinned';

  @override
  String get pinnedErrorTitle => 'Couldn’t load notes';

  @override
  String get pinnedRetry => 'Retry';

  @override
  String pinnedOpenLabel(String title) {
    return 'Open note $title';
  }

  @override
  String get quickTitle => 'Quick note';

  @override
  String get quickClose => 'Close';

  @override
  String get quickCloseKept => 'Your text is kept for next time';

  @override
  String get quickExpand => 'Expand';

  @override
  String get quickOffline =>
      'Offline — saved on this device, syncs when online';

  @override
  String get quickHint => 'Type an idea, address, reminder…';

  @override
  String get quickField => 'Quick note text';

  @override
  String get quickFolderChip => 'Quick note';

  @override
  String get quickSaving => 'Saving…';

  @override
  String get quickSaved => 'Saved automatically';

  @override
  String get quickTask => '☐ Task';

  @override
  String get quickTime => 'Time';

  @override
  String get quickDate => 'Date';

  @override
  String get quickBullet => '• Bullet';

  @override
  String get quickClear => 'Clear text';

  @override
  String get quickCleared => 'Text cleared';

  @override
  String get quickSave => 'Save';

  @override
  String get quickSaveFailed => 'Couldn’t save. Your text is kept.';

  @override
  String get quickDoneTitle => 'Saved';

  @override
  String get quickDoneToast => 'Quick note saved';

  @override
  String get quickSyncLater => 'Will sync when you’re online.';

  @override
  String get quickAgain => 'Add more';

  @override
  String get quickOpenNote => 'Open the note to keep editing';

  @override
  String get quickFinish => 'Done';

  @override
  String get quickBlockedTitle => 'This space is view-only';

  @override
  String get quickBlockedText =>
      'You have view-only access, so you can’t take quick notes. Ask an admin for edit access.';

  @override
  String get quickBackToList => 'Back to list';

  @override
  String quickStats(int chars, int words) {
    return '$chars characters · $words words';
  }

  @override
  String quickSavedIn(String first) {
    return '“$first”';
  }

  @override
  String get noteStyleTitle => 'Color and icon';

  @override
  String get noteStyleBack => 'Back';

  @override
  String get noteStyleColorSection => 'Color';

  @override
  String get noteStyleIconSection => 'Icon';

  @override
  String get noteStyleReset => 'Reset';

  @override
  String get noteStyleApply => 'Apply';

  @override
  String get noteStyleHint =>
      'Color and icon show in the list and on note cards. Colors read correctly in both light and dark themes.';

  @override
  String get noteStyleApplied => 'Color and icon updated';

  @override
  String get noteStyleFailed => 'Couldn’t save. Try again later.';

  @override
  String get noteStyleNotFoundTitle => 'Note not found';

  @override
  String get noteStyleNotFoundText =>
      'The note may have been deleted or moved to the trash.';

  @override
  String get noteStyleLoadError => 'Couldn’t open the note';

  @override
  String get noteStyleRetry => 'Retry';

  @override
  String get noteStyleNoPermission =>
      'Only editors and above can change color and icon.';

  @override
  String get noteViewsBack => 'Back';

  @override
  String get noteViewsRetry => 'Retry';

  @override
  String get noteViewsErrorTitle => 'Couldn’t load notes';

  @override
  String get noteViewsLocked => 'Locked note';

  @override
  String get noteViewsGalleryTitle => 'Gallery view';

  @override
  String get noteViewsListView => 'List view';

  @override
  String get noteViewsGalleryView => 'Gallery view';

  @override
  String get noteViewsSortLabel => 'Sort';

  @override
  String get noteViewsEmptyTitle => 'No notes yet';

  @override
  String get noteViewsEmptyText => 'Notes you create will show here as cards.';

  @override
  String get noteViewsSmartTitle => 'Smart folders';

  @override
  String get noteViewsSmartLead =>
      'Smart folders update automatically by rule. Notes aren’t moved — just grouped for viewing.';

  @override
  String get noteViewsSmartNew => 'Create smart folder';

  @override
  String get noteViewsSmartEmptyTitle => 'No smart folders yet';

  @override
  String get noteViewsSmartEmptyText =>
      'Create a folder to group notes by tag, tasks, edit date…';

  @override
  String get noteViewsSheetTitle => 'New smart folder';

  @override
  String get noteViewsNameLabel => 'Name';

  @override
  String get noteViewsNameHint => 'For example: To-dos';

  @override
  String get noteViewsGatherHead => 'Gather notes that match';

  @override
  String get noteViewsModeAll => 'All conditions';

  @override
  String get noteViewsModeAny => 'Any condition';

  @override
  String get noteViewsRulesHead => 'Conditions';

  @override
  String get noteViewsPickRule => 'Pick at least one condition';

  @override
  String get noteViewsCancel => 'Cancel';

  @override
  String get noteViewsCreate => 'Create folder';

  @override
  String get noteViewsDeleteText =>
      'Only the smart folder is deleted. Your notes stay.';

  @override
  String get noteViewsDelete => 'Delete';

  @override
  String get noteViewsResultEmptyTitle => 'No matching notes';

  @override
  String get noteViewsResultEmptyText =>
      'When notes meet the conditions, they’ll show here.';

  @override
  String get noteViewsMissingTitle => 'Folder not found';

  @override
  String get noteViewsMissingText => 'The smart folder may have been deleted.';

  @override
  String get noteViewsBackToList => 'Back to list';

  @override
  String get noteViewsCreateFailed =>
      'Couldn’t create the folder. Check the name and conditions.';

  @override
  String noteViewsPinned(String title) {
    return '$title, pinned';
  }

  @override
  String noteViewsMatches(int n) {
    return '$n notes match';
  }

  @override
  String noteViewsCreated(String name) {
    return 'Created “$name”';
  }

  @override
  String noteViewsDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String noteViewsDeleteLabel(String name) {
    return 'Delete folder $name';
  }

  @override
  String pinnedPinLabel(String title) {
    return 'Pin $title';
  }

  @override
  String pinnedUnpinLabel(String title) {
    return 'Unpin $title';
  }

  @override
  String get noteStyleColor0 => 'Blue';

  @override
  String get noteStyleColor1 => 'Green';

  @override
  String get noteStyleColor2 => 'Orange';

  @override
  String get noteStyleColor3 => 'Pink';

  @override
  String get noteStyleColor4 => 'Purple';

  @override
  String get noteStyleColor5 => 'Yellow';

  @override
  String get noteStyleColor6 => 'Red';

  @override
  String get noteStyleColor7 => 'Gray';

  @override
  String noteStyleColorLabel(String name) {
    return 'Color $name';
  }

  @override
  String get noteStyleIconNote => 'Note';

  @override
  String get noteStyleIconStar => 'Star';

  @override
  String get noteStyleIconFolder => 'Folder';

  @override
  String get noteStyleIconTag => 'Tag';

  @override
  String get noteStyleIconSparkle => 'Sparkle';

  @override
  String get noteStyleIconCalendar => 'Calendar';

  @override
  String get noteStyleIconChecklist => 'Checklist';

  @override
  String get noteStyleIconFlag => 'Flag';

  @override
  String get noteStyleIconMapPin => 'Place';

  @override
  String get noteStyleIconMail => 'Mail';

  @override
  String get noteStyleIconImage => 'Image';

  @override
  String get noteStyleIconGlobe => 'Globe';

  @override
  String noteStyleIconLabel(String name) {
    return 'Icon $name';
  }

  @override
  String noteViewsSortedBy(String name) {
    return 'Sorted by: $name';
  }

  @override
  String get noteViewsSortEdited => 'Date edited';

  @override
  String get noteViewsSortName => 'Name (A–Z)';

  @override
  String get noteViewsGroupToday => 'Today';

  @override
  String get noteViewsGroupWeek => 'Past 7 days';

  @override
  String get noteViewsGroupOlder => 'Older';

  @override
  String get noteViewsGroupAll => 'All';

  @override
  String get noteViewsRuleTag => 'Tag';

  @override
  String get noteViewsRulePinned => 'Pinned';

  @override
  String get noteViewsRuleChecklist => 'Has checklist';

  @override
  String noteViewsRuleEditedWithin(int days) {
    return 'Edited in the last $days days';
  }

  @override
  String noteViewsRuleEditedBetween(String from, String to) {
    return 'Edited $from to $to';
  }

  @override
  String get notesLoadErrorText =>
      'Data saved on this device still works. Try again when you’re online.';

  @override
  String get notesRetrying => 'Retrying…';

  @override
  String get notesEmptyText =>
      'Capture ideas, meeting minutes and to-do lists — the whole team can view and edit.';

  @override
  String get notesCreate => 'Create note';

  @override
  String get notesViewOnlyCreate =>
      'You have view-only access, so you can’t create notes.';

  @override
  String get notesNoneInFilter => 'No notes in this section.';

  @override
  String get notesTitle => 'Notes';

  @override
  String get newNoteTitle => 'New note';

  @override
  String get newNoteViewOnlyTitle => 'You have view-only access';

  @override
  String get newNoteViewOnlyText =>
      'Your current role in Studio Hoa Mai can’t create notes. Ask an admin to raise your access, or switch to another workspace.';

  @override
  String get notesSwitchWorkspace => 'Switch workspace';

  @override
  String get notesSwitchSoon => 'Workspace switching comes in a later step';

  @override
  String get newNoteSaveIn => 'Save to';

  @override
  String get newNoteStartFrom => 'Start from';

  @override
  String get newNoteBlank => 'Blank note';

  @override
  String get newNoteBlankSub => 'Cursor starts in the title';

  @override
  String get newNoteChecklist => 'Checklist';

  @override
  String get newNoteChecklistSub => 'Tick items as you finish them';

  @override
  String get newNoteQuickSub => 'Type right away, one tap to save';

  @override
  String get newNoteFromTemplate => 'From a template';

  @override
  String get newNoteTemplateBadge => 'Templates';

  @override
  String get newNoteTemplatesLoading => 'Loading templates';

  @override
  String get newNoteTemplatesError => 'Couldn’t load templates.';

  @override
  String get newNoteSeeAll => 'See all templates';

  @override
  String get newNoteExitHint =>
      'If you leave before typing anything, the empty note isn’t saved.';

  @override
  String get newNoteOffline =>
      'Offline — notes are saved on this device and sync when you’re online';

  @override
  String get tplSaveAs => 'Save as template';

  @override
  String get tplNameHint => 'For example: 1:1 with a client';

  @override
  String get tplRenameTitle => 'Rename template';

  @override
  String get tplRenamed => 'Template renamed';

  @override
  String get tplLoadError => 'Couldn’t load templates';

  @override
  String get tplLoadErrorText => 'Try again when you’re online.';

  @override
  String get tplEmptyTitle => 'No templates yet';

  @override
  String get tplEmptyText =>
      'Save a note you use often as a template so the whole workspace can reuse it.';

  @override
  String get tplHint =>
      'Swipe sideways to preview. A template creates a new note you can edit freely.';

  @override
  String get tplPrev => 'Previous template';

  @override
  String get tplNext => 'Next template';

  @override
  String get tplTitle => 'Note templates';

  @override
  String get tplOffline => 'Offline — downloaded templates still work';

  @override
  String get tplUse => 'Use this template';

  @override
  String get tplTeam => 'Team template';

  @override
  String get tplBuiltin => 'Built-in template';

  @override
  String get tplRename => 'Rename';

  @override
  String get tplDelete => 'Delete template';

  @override
  String get tplNameLabel => 'Template name';

  @override
  String get tplSave => 'Save template';

  @override
  String get notesSearch => 'Search';

  @override
  String get notesNotifications => 'Notifications';

  @override
  String get notesMore => 'More';

  @override
  String get notesMenuFolders => 'Folders';

  @override
  String get notesMenuTrash => 'Trash';

  @override
  String get notesMenuMembers => 'Members';

  @override
  String get notesSoon => 'This screen comes in a later step';

  @override
  String get notesOffline => 'Offline';

  @override
  String get notesSynced => 'Synced';

  @override
  String get notesGridView => 'Grid view';

  @override
  String tplSaveNote(String name) {
    return 'The new template copies “$name” and is shared with the whole workspace.';
  }

  @override
  String tplSaved(String name) {
    return 'Template “$name” saved';
  }

  @override
  String tplDeleted(String name) {
    return 'Template “$name” deleted';
  }

  @override
  String tplActions(String name) {
    return 'Template actions: $name';
  }

  @override
  String notesCount(int n) {
    return '$n notes';
  }

  @override
  String notesClearFilter(String label) {
    return 'Clear filter #$label';
  }
}
