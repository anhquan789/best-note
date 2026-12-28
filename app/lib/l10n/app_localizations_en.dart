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
  String aboutCopyright(String app) {
    return '© 2026 $app';
  }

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
  String get noteActViewOnlyHint =>
      'You have view-only access, so only Pin is available. Move, Add tags, Duplicate and Delete need the Editor role or higher.';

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
  String get notesEmptyTextSolo =>
      'Capture ideas, meeting minutes and to-do lists.';

  @override
  String get notesCreate => 'Create note';

  @override
  String get notesFabHint => 'Hold to pick a template';

  @override
  String get notesFabHintClose => 'Dismiss tip';

  @override
  String get notesFabPickTemplate => 'Pick a template';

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
  String newNoteViewOnlyText(String name) {
    return 'Your current role in $name can’t create notes. Ask an admin to raise your access, or switch to another workspace.';
  }

  @override
  String get notesSwitchWorkspace => 'Switch workspace';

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

  @override
  String get calNoAccessTitle => 'You don’t have access to the calendar';

  @override
  String get calNoAccessText =>
      'Ask the workspace owner or an admin to grant access.';

  @override
  String get calErrorTitle => 'Couldn’t load the calendar';

  @override
  String get calErrorFallback => 'Try again when you’re online.';

  @override
  String get calRetry => 'Retry';

  @override
  String get calEmptyTitle => 'No events yet';

  @override
  String get calEmptyText =>
      'Create the first meeting — the whole team will see it on the calendar.';

  @override
  String get calEmptyTextSolo =>
      'Create your first meeting to see it on the calendar.';

  @override
  String get calCreateEvent => 'Create event';

  @override
  String get calLoadEarlier => 'Load earlier days';

  @override
  String get calBackToToday => 'Back to today';

  @override
  String get calAllDay => 'All day';

  @override
  String get calOfflineTail =>
      'Showing only events downloaded on this device · ';

  @override
  String get calQuickTitle => 'New event';

  @override
  String get calQuickOffline =>
      'Offline — events are saved on this device and sync when you’re online';

  @override
  String get calQuickLocked =>
      'You have view-only access to the calendar, so you can’t create events.';

  @override
  String get calQuickField =>
      'Type naturally — the app understands time and date';

  @override
  String get calQuickHint => 'Meeting 3pm tomorrow';

  @override
  String get calQuickTry => 'Try:';

  @override
  String get calQuickExample1 => 'Meeting 3pm tomorrow';

  @override
  String get calQuickExample2 => '明日15時 会議';

  @override
  String get calQuickEndsAfter => 'Ends after';

  @override
  String get calQuickMore => 'More details';

  @override
  String get calQuickSave => 'Save';

  @override
  String get calEventTitle => 'Event';

  @override
  String get calEventOpenError => 'Couldn’t open the event';

  @override
  String get calEventNotFound =>
      'This event no longer exists or hasn’t been downloaded to this device.';

  @override
  String get calBack => 'Back';

  @override
  String get calEdit => 'Edit';

  @override
  String get calDelete => 'Delete';

  @override
  String get calShare => 'Share event';

  @override
  String get calMore => 'More';

  @override
  String get calDuplicated => 'Event duplicated';

  @override
  String get calDeleteEvent => 'Delete event';

  @override
  String get calOfflineViewing => 'Offline — viewing the downloaded copy';

  @override
  String get calViewOnlyEvent =>
      'You can only view this event — there’s no Edit or Delete.';

  @override
  String get calNoNote => 'This event has no note yet.';

  @override
  String get calOpenNote => 'Open event note';

  @override
  String get calYourTime => 'Time in your time zone · ';

  @override
  String get calOriginalZone => 'Original time zone: ';

  @override
  String get calEnded => 'Ended';

  @override
  String get calDeleteViewOnly =>
      'You have view-only access, so you can’t delete the event.';

  @override
  String get calCancel => 'Cancel';

  @override
  String get calUndo => 'Undo';

  @override
  String get calEditTitle => 'Edit event';

  @override
  String get calClose => 'Close';

  @override
  String get calEventName => 'Event name';

  @override
  String get calAllDayLabel => 'All day';

  @override
  String get calDate => 'Date';

  @override
  String get calStarts => 'Start';

  @override
  String get calEnds => 'End';

  @override
  String get calEndAfterStart => 'The end time must be after the start time.';

  @override
  String get calColor => 'Color';

  @override
  String get calDeleteKeepsNote => 'The event’s note is kept.';

  @override
  String get calNoTitle => '(Untitled)';

  @override
  String get calRecreateEvent => 'Create again as a new event';

  @override
  String get calSaveEvent => 'Save event';

  @override
  String get calSavedChanges => 'Changes saved';

  @override
  String get calEditLocked =>
      'You have view-only access, so the fields below are locked.';

  @override
  String get calDiscardTitle => 'Discard changes?';

  @override
  String get calDiscardText => 'Unsaved changes will be lost.';

  @override
  String get calKeepEditing => 'Keep editing';

  @override
  String get calDiscard => 'Discard changes';

  @override
  String get calConflictTitle => 'The event was edited elsewhere';

  @override
  String get calKeepMine => 'Keep mine';

  @override
  String get calUseRemote => 'Use the new version';

  @override
  String get calLater => 'Later';

  @override
  String get calDeleteAnyway => 'Delete anyway';

  @override
  String get calRepeatTitle => 'Repeat';

  @override
  String get calRepeatNone => 'Does not repeat';

  @override
  String get calRepeatDaily => 'Daily';

  @override
  String get calRepeatWeekly => 'Weekly';

  @override
  String get calRepeatMonthly => 'Monthly';

  @override
  String get calRepeatCustom => 'Custom';

  @override
  String get calRepeatCustomHint => 'Every 2 weeks, Monday and Wednesday…';

  @override
  String get calRepeatEvery => 'Every';

  @override
  String get calRepeatUnitDay => 'Day';

  @override
  String get calRepeatUnitWeek => 'Week';

  @override
  String get calRepeatUnitMonth => 'Month';

  @override
  String get calRepeatDecrease => 'Decrease';

  @override
  String get calRepeatIncrease => 'Increase';

  @override
  String get calRepeatEnds => 'End';

  @override
  String get calRepeatEndNever => 'Never';

  @override
  String get calRepeatEndDate => 'On date';

  @override
  String get calRepeatEndCount => 'After count';

  @override
  String get calRepeatEndDateField => 'End date';

  @override
  String get calRepeatPlus1Month => '+1 month';

  @override
  String get calRepeatPlus3Months => '+3 months';

  @override
  String get calRepeatYearEnd => 'End of year';

  @override
  String get calRepeatTimes => 'times';

  @override
  String get calRepeatNext => 'Next occurrences';

  @override
  String get calRepeatDone => 'Done';

  @override
  String get calRepeatLocked =>
      'You have view-only access, so you can’t change the repeat.';

  @override
  String get calRepeatRawKept =>
      'This repeat rule is kept as is. Pick an option below to replace it.';

  @override
  String get calScopeEditTitle => 'Apply changes to…';

  @override
  String get calScopeThis => 'This event only';

  @override
  String get calScopeFuture => 'This and following events';

  @override
  String get calScopeAll => 'All events';

  @override
  String get calScopeSave => 'Save';

  @override
  String get calDeleteRepeatTitle => 'Delete repeating event?';

  @override
  String get calLocationTitle => 'Location';

  @override
  String get calLocationHint => 'Meeting room, address or meeting link';

  @override
  String get calLocationLocked => 'You can see the location but not edit it.';

  @override
  String get calLocationNote =>
      'The location is plain text (no map yet). The app cannot open web links yet, so a link is only saved.';

  @override
  String get calLocationLink => 'Online meeting link';

  @override
  String get calClear => 'Clear';

  @override
  String get calInviteesTitle => 'Attendees';

  @override
  String get calInviteesSearch => 'Search members';

  @override
  String get calInviteesAll => 'Select all';

  @override
  String get calInviteesNone => 'Deselect all';

  @override
  String get calInviteesEmpty => 'No members found.';

  @override
  String get calInviteesOrganizer => 'Organizer';

  @override
  String get calInviteesLocked =>
      'You can see the attendee list but not edit it.';

  @override
  String get calTzTitle => 'Time zone';

  @override
  String get calTzSearch => 'Search city (Tokyo, 東京, Hà Nội…)';

  @override
  String get calTzEmpty => 'No time zones found.';

  @override
  String get calTzYourTime => 'your time';

  @override
  String get calTzSame => 'Same time';

  @override
  String get calTzDst => 'daylight saving time';

  @override
  String get calTzNextDay => 'next day';

  @override
  String get calTzPrevDay => 'previous day';

  @override
  String get calTzSameDay => 'same day';

  @override
  String get calTzLocked => 'You can see the time zone but not edit it.';

  @override
  String calTzStartAt(String zone, String time) {
    return 'Start time in $zone: $time';
  }

  @override
  String get calTzRuleShifted =>
      'Repeat weekdays moved to match the new time zone.';

  @override
  String get calTzOccurrencesMoved =>
      'Daylight saving differs, so some repeats will shift in time.';

  @override
  String get calEventLocation => 'Location';

  @override
  String get calEventAttendees => 'Attendees';

  @override
  String get calEventTimeZone => 'Time zone';

  @override
  String get calNoneYet => 'None yet';

  @override
  String get calNoInvitees => 'No one invited';

  @override
  String get calReminderTitle => 'Reminders';

  @override
  String get calReminderBefore => 'Remind me before';

  @override
  String get calReminderAdd => 'Add';

  @override
  String get calReminderUnitMin => 'min';

  @override
  String get calReminderUnitHour => 'hr';

  @override
  String get calReminderUnitDay => 'days';

  @override
  String get calReminderRemove => 'Remove';

  @override
  String get calReminderPreview => 'Will remind at';

  @override
  String get calReminderPast => 'Past';

  @override
  String get calReminderLimit => 'Up to 5 reminders per event.';

  @override
  String get calReminderLocked => 'You can see reminders but not edit them.';

  @override
  String get calReminderFoot =>
      'If the event time changes, reminders move with it. If it’s cancelled, reminders are cancelled too.';

  @override
  String get calEventReminders => 'Reminders';

  @override
  String get calNoReminders => 'No reminder';

  @override
  String get calRemindersUnavailable => 'Not available yet';

  @override
  String get calCreateNote => 'Create meeting note';

  @override
  String get calNoteCreating => 'Creating…';

  @override
  String get calOpenOccurrenceNote => 'Open this session’s note';

  @override
  String get calCreateOccurrenceNote => 'Create this session’s note';

  @override
  String get calOpenPreviousNote => 'Open previous session’s note';

  @override
  String get calOpenSeriesNote => 'Open series note';

  @override
  String get calCreateSeriesNote => 'Create series note';

  @override
  String get calNoteCreateFailed =>
      'Couldn’t create the note. Check your connection and try again.';

  @override
  String calShownUpTo(String date) {
    return 'Showing up to $date';
  }

  @override
  String calEventLabel(String title, String time) {
    return '$title, $time';
  }

  @override
  String calTimeRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get calQuickSavedOffline =>
      'Saved on this device — will sync when you’re online';

  @override
  String calQuickCreated(String title) {
    return 'Created “$title”';
  }

  @override
  String calStartsIn(String d) {
    return 'Starts in $d';
  }

  @override
  String calRemaining(String d) {
    return 'Happening now · $d left';
  }

  @override
  String get calDeleteTitle => 'Delete event?';

  @override
  String calDeleted(String title) {
    return 'Deleted “$title”';
  }

  @override
  String calDeleteNotifies(int n) {
    return '$n attendees will be notified of the cancellation.';
  }

  @override
  String calConflictText(String remoteTitle) {
    return 'The new version is named “$remoteTitle”. Which one do you want to keep?';
  }

  @override
  String calDeleteConflict(String remoteTitle) {
    return 'The event was just edited elsewhere (“$remoteTitle”). Do you still want to delete this newer version?';
  }

  @override
  String calRepeatOnWeekday(String dow) {
    return 'On $dow';
  }

  @override
  String calRepeatOnDay(int day) {
    return 'On day $day of every month';
  }

  @override
  String calInviteeRemove(String name) {
    return 'Remove $name';
  }

  @override
  String calPeopleCount(int n) {
    return '$n people';
  }

  @override
  String get colorSheetTitle => 'Event color';

  @override
  String get colorSheetGroup => 'Color';

  @override
  String get colorSheetLocked => 'You can see the color but not change it.';

  @override
  String get colorSheetHint =>
      'Each color comes with its own name and shape, so you can tell them apart even if you can’t see color well.';

  @override
  String colorSheetPreview(String range, String name) {
    return '$range · $name';
  }

  @override
  String get dayToday => 'Today';

  @override
  String get dayPrevDay => 'Previous day';

  @override
  String get dayNextDay => 'Next day';

  @override
  String get dayMore => 'More';

  @override
  String get dayMonthView => 'Month view';

  @override
  String get dayListView => 'List view';

  @override
  String get dayBack => 'Back';

  @override
  String get dayAddToDay => 'Add to this day';

  @override
  String get dayNewEvent => 'New event';

  @override
  String get dayNewTask => 'Task with due date';

  @override
  String get dayDailyNote => 'Daily note';

  @override
  String get dayShared => 'shared';

  @override
  String get dayTasksDue => 'Tasks due';

  @override
  String get dayOverdue => 'Overdue';

  @override
  String get dayNoTasks => 'No tasks due on this day.';

  @override
  String get dayEvents => 'Events';

  @override
  String get dayAllDay => 'All day';

  @override
  String get dayNoEvents => 'No events on this day yet.';

  @override
  String get dayLive => 'Happening now';

  @override
  String get daySetTime => 'Set time';

  @override
  String get daySetTimeTitle => 'Set a time for the task';

  @override
  String get dayRecreateTask => 'Create again as a new task';

  @override
  String get dayOpenNote => 'Open note';

  @override
  String get dayTaskFromNote => 'The task name comes from the note.';

  @override
  String get dayTaskDeleted => 'Task deleted';

  @override
  String get dayDeleteTask => 'Delete task';

  @override
  String get daySaveTask => 'Save task';

  @override
  String get dayTaskDate => 'Date';

  @override
  String get dayTaskName => 'Task name';

  @override
  String get dayEditTaskTitle => 'Edit task';

  @override
  String get dayTaskBlockGone =>
      'The line that created this task is no longer in the note.';

  @override
  String get dayTaskNoteGone =>
      'The note for this task is no longer on this device.';

  @override
  String get dayOtherTime => 'Other time';

  @override
  String get dayRemoveTime => 'Remove time (keep only the due date)';

  @override
  String get dayAddTaskTitle => 'Add task with due date';

  @override
  String get dayTaskHint => 'For example: Send the quote';

  @override
  String get dayAdd => 'Add';

  @override
  String get dayTasksFailedTitle => 'Couldn’t load the task list';

  @override
  String get dayRetry => 'Retry';

  @override
  String get daySaving => 'Saving';

  @override
  String dayDailyNoneReadOnly(String dm) {
    return 'No note yet for $dm';
  }

  @override
  String dayDailyNone(String dm) {
    return 'None yet — tap to write a note for $dm';
  }

  @override
  String dayOverdueMore(int n) {
    return 'and $n more overdue tasks';
  }

  @override
  String daySummary(int events, int open, int total) {
    return '$events events · $open/$total tasks left';
  }

  @override
  String dayAddTaskFor(String day) {
    return 'Due: $day';
  }

  @override
  String dayTaskDone(String title) {
    return 'Completed: $title';
  }

  @override
  String dayTaskOpen(String title) {
    return 'Not done: $title';
  }

  @override
  String get meetFindTitle => 'Search meeting notes';

  @override
  String get meetFindBack => 'Back';

  @override
  String get meetFindOffline =>
      'Offline — searching only notes downloaded on this device';

  @override
  String get meetFindHint => 'Search meeting content, e.g. budget';

  @override
  String get meetFindField => 'Search meeting notes';

  @override
  String get meetFindClear => 'Clear search';

  @override
  String get meetFindRecent => 'Recent searches';

  @override
  String get meetFindAll => 'All meeting notes, newest first';

  @override
  String get meetFindEmptyTitle => 'No meetings found';

  @override
  String get meetFindEmptyText =>
      'Try another keyword or loosen the filters. Only meetings that have notes are searched.';

  @override
  String get meetFindNoNotesTitle => 'No meeting notes yet';

  @override
  String get meetFindNoNotesText =>
      'Notes attached to meetings can be found here.';

  @override
  String get meetFindClearFilters => 'Clear filters';

  @override
  String get meetFindErrorTitle => 'Couldn’t load meeting notes';

  @override
  String get meetFindRetry => 'Retry';

  @override
  String get meetFindFilters => 'Filters';

  @override
  String get meetFindFiltersGroup => 'Active filters';

  @override
  String get meetFindSheetDate => 'Time';

  @override
  String get meetFindSheetPeople => 'Attendees';

  @override
  String get meetFindSheetTags => 'Tag / project';

  @override
  String get meetFindSheetType => 'Meeting type';

  @override
  String get meetFindRecurringOnly => 'Recurring only';

  @override
  String get meetFindRecurring => 'Recurring';

  @override
  String get meetFindClearSheet => 'Clear filter';

  @override
  String get meetFindAnyTime => 'Any time';

  @override
  String get meetFindDays7 => '7 days';

  @override
  String get meetFindDays30 => '30 days';

  @override
  String get meetFindLastWeek => 'Last week';

  @override
  String get meetFindNoPeople =>
      'No attendees are recorded in these meetings yet.';

  @override
  String get meetFindNoTags => 'No tags on meeting notes yet.';

  @override
  String meetFindFiltersWithCount(int n) {
    return 'Filters · $n';
  }

  @override
  String meetFindSummary(int n) {
    return '$n meetings with matching notes';
  }

  @override
  String meetFindShow(int n) {
    return 'View $n meetings';
  }

  @override
  String meetFindRemoveFilter(String what) {
    return 'Clear filter $what';
  }

  @override
  String meetFindResultLabel(String title, String when) {
    return '$title, $when';
  }

  @override
  String get meetingTitle => 'Meetings and notes';

  @override
  String get meetingBack => 'Back';

  @override
  String get meetingOffline => 'Offline — showing only downloaded notes';

  @override
  String get meetingWeekGroup => 'This week';

  @override
  String get meetingFilterGroup => 'Filter by notes';

  @override
  String get meetingPreview => 'Preview';

  @override
  String get meetingToday => 'Today';

  @override
  String get meetingYesterday => 'Yesterday';

  @override
  String get meetingTomorrow => 'Tomorrow';

  @override
  String get meetingNote => 'Note';

  @override
  String get meetingNoNote => 'Not written';

  @override
  String get meetingQuick => 'Quick note';

  @override
  String get meetingLegendHas => 'Has note';

  @override
  String get meetingLegendMissed => 'Met, no note';

  @override
  String get meetingLegendUpcoming => 'Upcoming';

  @override
  String get meetingEmptyTitle => 'No meetings';

  @override
  String get meetingNoMatch => 'No matching meetings';

  @override
  String get meetingNoMeetingThatDay => 'No meetings on this day';

  @override
  String get meetingErrorTitle => 'Couldn’t load the calendar';

  @override
  String get meetingRetry => 'Retry';

  @override
  String get meetingQuickTitle => 'Quick note for the meeting';

  @override
  String get meetingQuickHint => 'Decisions, to-dos, key points…';

  @override
  String get meetingQuickField => 'Quick note text';

  @override
  String get meetingLater => 'Later';

  @override
  String get meetingSave => 'Save to meeting';

  @override
  String get meetingSaving => 'Saving…';

  @override
  String get meetingFindEntry => 'Search meeting notes';

  @override
  String get meetingTasksEntry => 'Tasks from meetings';

  @override
  String meetingAll(int n) {
    return 'All $n';
  }

  @override
  String meetingWithNote(int n) {
    return 'With notes $n';
  }

  @override
  String meetingWithoutNote(int n) {
    return 'Without notes $n';
  }

  @override
  String meetingOpenTasks(int n) {
    return '$n open tasks';
  }

  @override
  String meetingSaved(String title) {
    return 'Saved the note for “$title”';
  }

  @override
  String get meetTasksTitle => 'Tasks from meetings';

  @override
  String get meetTasksBack => 'Back';

  @override
  String get meetTasksOffline =>
      'Offline — changes are saved on this device and sync when you’re online';

  @override
  String get meetTasksByMeeting => 'By meeting';

  @override
  String get meetTasksByDue => 'By due date';

  @override
  String get meetTasksEveryone => 'Everyone';

  @override
  String get meetTasksMine => 'Mine';

  @override
  String meetTasksPersonChip(String name, int count) {
    return '$name ($count)';
  }

  @override
  String meetTasksPersonEmpty(String name) {
    return '$name has no open tasks';
  }

  @override
  String get meetTasksPersonEmptyText =>
      'Turn on “Show completed tasks” to see finished ones.';

  @override
  String get meetTasksShowDone => 'Show completed tasks';

  @override
  String get meetTasksGroupLabel => 'Group tasks by';

  @override
  String get meetTasksWhoLabel => 'Filter by assignee';

  @override
  String get meetTasksEmptyTitle => 'No tasks left from meetings';

  @override
  String get meetTasksEmptyText => 'All tasks from meetings are done.';

  @override
  String get meetTasksNoneTitle => 'No tasks from meetings yet';

  @override
  String get meetTasksNoneText => 'Tasks in meeting notes will show here.';

  @override
  String get meetTasksErrorTitle => 'Couldn’t load tasks';

  @override
  String get meetTasksRetry => 'Retry';

  @override
  String get meetTasksUndo => 'Undo';

  @override
  String get meetTasksToday => 'Today';

  @override
  String get meetTasksTomorrow => 'Tomorrow';

  @override
  String get meetTasksOverdue => 'Overdue';

  @override
  String get meetTasksWeek => 'This week';

  @override
  String get meetTasksLater => 'Later';

  @override
  String get meetTasksDone => 'Done';

  @override
  String get meetTasksReopened => 'Task reopened';

  @override
  String get meetTasksViewOnly =>
      'You have view-only access, so you can’t change a task’s status';

  @override
  String meetTasksProgress(int done, int total) {
    return '$done/$total tasks done';
  }

  @override
  String meetTasksOverdueDays(int n) {
    return 'Overdue by $n days';
  }

  @override
  String meetTasksGroupCount(String label, int n) {
    return '$label · $n';
  }

  @override
  String meetTasksDoneToast(String title) {
    return 'Done · the meeting note “$title” updates when you open it';
  }

  @override
  String meetTasksOpenMeeting(String title) {
    return 'Open meeting note $title';
  }

  @override
  String get calOfflineTitle => 'Calendar offline';

  @override
  String get calOfflineBack => 'Back';

  @override
  String get calOfflineQueue => 'Sync queue';

  @override
  String get calOfflineDeletedFallback => 'Deleted event';

  @override
  String get calOfflineOfflineHint =>
      'Shows on your calendar right away and is sent when you’re online.';

  @override
  String get calOfflineSyncingHint => 'Keep using the calendar as usual.';

  @override
  String get calOfflineOkHint => 'All calendar changes have been sent.';

  @override
  String get calOfflineEmpty => 'No calendar changes are waiting.';

  @override
  String get calOfflineCreate => 'Create event (offline)';

  @override
  String get calOfflineWaitNetwork => 'Waiting for connection';

  @override
  String get calOfflineSending => 'Sending…';

  @override
  String get calOfflineSyncNow => 'Sync now';

  @override
  String get calOfflineViewOnly =>
      'You have view-only access, so you can’t create events while offline.';

  @override
  String get calOfflineFoot =>
      'Changes are stored on this device and survive closing and reopening the app. If someone else deleted an event you edited, the app tells you and keeps your content.';

  @override
  String get calOfflineSyncing => 'Syncing…';

  @override
  String get calOfflineAllSynced => 'Sync complete';

  @override
  String calOfflineOfflinePill(int n) {
    return 'Offline · $n changes waiting to sync';
  }

  @override
  String calOfflinePendingPill(int n) {
    return '$n changes waiting to sync';
  }

  @override
  String get timeSheetTitle => 'Pick a time';

  @override
  String get timeSheetStep => '15-minute steps';

  @override
  String get timeSheetHourGroup => 'Hours and minutes';

  @override
  String get timeSheetHour => 'Hour';

  @override
  String get timeSheetMinute => 'Minute';

  @override
  String get timeSheetEndsAfter => 'Ends after';

  @override
  String timeSheetDstGap(String picked, String actual) {
    return '$picked doesn’t exist on this day (clocks jump), so it will be saved as $actual.';
  }

  @override
  String timeSheetAmbiguous(String picked, String offset) {
    return '$picked happens twice on this day (clocks go back), so the first one ($offset) will be saved.';
  }

  @override
  String get taskDoneTitle => 'Complete tasks';

  @override
  String get taskDoneOffline =>
      'Offline — marks apply on this device and sync later';

  @override
  String get taskDoneLead =>
      'One task, two places: tick it in the calendar or in the note and the other updates right away.';

  @override
  String get taskDoneCalHead => 'On the calendar · Tasks due';

  @override
  String get taskDoneNoteHead => 'In the event note';

  @override
  String get taskDoneNoteTitle => 'To-dos';

  @override
  String get taskDoneTaskTitle => 'Send the quote to Kuma';

  @override
  String get taskDoneTaskSub => '09:30 · Q4 planning meeting';

  @override
  String get taskDoneOpen => 'Not done yet';

  @override
  String get taskDoneAssignee =>
      'Assignee: Linh Trần · anyone who can edit may tick';

  @override
  String get taskDoneViewer =>
      'You have view or comment access only, so the checkbox is locked. People with edit access can tick it, even if they’re not the assignee.';

  @override
  String get taskDoneSaving => 'Saving';

  @override
  String get taskDoneError =>
      'Couldn’t save — undone. Check your connection and try again.';

  @override
  String get taskDoneUndo => 'Undo';

  @override
  String get taskDoneHistHead => 'Recent history';

  @override
  String get taskDoneHistEmpty => 'No history yet — try ticking.';

  @override
  String get taskDoneLabHead => 'Playground';

  @override
  String get taskDoneRemote => 'Hà ticks on another device';

  @override
  String get taskDoneFailNext => 'Next save will fail';

  @override
  String get taskDoneReset => 'Reset task';

  @override
  String get taskDoneMe => 'You';

  @override
  String get taskDoneHa => 'Hà';

  @override
  String taskDoneDone(String by, String at) {
    return '$by completed at $at';
  }

  @override
  String taskDoneHistDone(String n, String at) {
    return '$n completed at $at';
  }

  @override
  String taskDoneHistUndone(String n, String at) {
    return '$n unchecked at $at';
  }

  @override
  String calTzDiffHours(String sign, int hours, String minutes) {
    return '$sign$hours$minutes h';
  }

  @override
  String get calColor0 => 'Teal';

  @override
  String get calColor1 => 'Blue';

  @override
  String get calColor2 => 'Purple';

  @override
  String get calColor3 => 'Pink';

  @override
  String get calColor4 => 'Orange';

  @override
  String get calColor5 => 'Yellow';

  @override
  String get calColor6 => 'Green';

  @override
  String get calColor7 => 'Gray';

  @override
  String get dayCheckedOn => 'Unmark as done';

  @override
  String get dayCheckedOff => 'Mark as done';

  @override
  String meetTasksReopenLabel(String task) {
    return 'Reopen task $task';
  }

  @override
  String meetTasksTickLabel(String task) {
    return 'Mark task $task as done';
  }

  @override
  String get calOfflineAll =>
      'All events saved on this device can be viewed offline.';

  @override
  String calOfflineCacheSameYear(int m1, int m2, int year) {
    return 'Data downloaded on this device: month $m1 – month $m2/$year. Outside this range it shows “no data yet”.';
  }

  @override
  String calOfflineCacheDiffYear(int m1, int y1, int m2, int y2) {
    return 'Data downloaded on this device: month $m1/$y1 – month $m2/$y2. Outside this range it shows “no data yet”.';
  }

  @override
  String get calOfflineKindCreate => 'Created';

  @override
  String get calOfflineKindUpdate => 'Edited';

  @override
  String get calOfflineKindDelete => 'Deleted';

  @override
  String get calOfflineStateWaiting => 'Waiting to sync';

  @override
  String get calOfflineStateConflict => 'Needs merging';

  @override
  String get calOfflineStateRejected => 'Rejected';

  @override
  String calOfflineRejectedWith(String error) {
    return 'Couldn’t apply: $error. What you entered is kept so you can view or copy it.';
  }

  @override
  String get calOfflineRejectedWithout =>
      'Couldn’t apply. What you entered is kept so you can view or copy it.';

  @override
  String timeSheetMinutes(int m) {
    return '$m min';
  }

  @override
  String timeSheetHours(int h) {
    return '$h h';
  }

  @override
  String timeSheetHoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String timeSheetSummary(String from, String to, String duration) {
    return 'From $from to $to · $duration';
  }

  @override
  String get calDayNotLoaded =>
      'This day hasn’t been downloaded to this device. You need a connection to view it.';

  @override
  String get calDayEmptyHint =>
      'This day is empty — tap a time slot or the + button to create an event.';

  @override
  String get calMonthHint =>
      'Swipe sideways to change month · tap a day to preview';

  @override
  String calWeekNumber(int n) {
    return 'Week $n';
  }

  @override
  String get calRangeNotLoaded =>
      'This period hasn’t been downloaded to this device. You need a connection to view it.';

  @override
  String get calNoEventsLabel => 'no events';

  @override
  String calEventsCount(int n) {
    return '$n events';
  }

  @override
  String calEventsAllDayCount(int n) {
    return '$n all-day';
  }

  @override
  String get calNoEvents => 'No events';

  @override
  String get calOpenDay => 'Open day';

  @override
  String get calAddEvent => 'Add event';

  @override
  String get calNoDataDay => 'No data for this day on this device yet.';

  @override
  String get calEmptyAdd =>
      'The calendar is empty — tap “Add” to create the first event.';

  @override
  String get calDayEmptyShort => 'No events on this day yet.';

  @override
  String get calWeekNotLoaded =>
      'This week hasn’t been downloaded to this device. You need a connection to view it.';

  @override
  String get calWeekEmpty => 'No events this week — tap + to create one.';

  @override
  String get calWeekDragHint =>
      'Drag on the grid to create an event. Press and hold an event, then drag to move it.';

  @override
  String get calWeekDragHintClose => 'Dismiss tip';

  @override
  String get calViewOnlyBadge => 'View only';

  @override
  String get calSearch => 'Search events';

  @override
  String get calOfflineViewable => 'Offline — downloaded events are viewable';

  @override
  String get calDetails => 'Details';

  @override
  String get calPrevMonth => 'Previous month';

  @override
  String get calNextMonth => 'Next month';

  @override
  String get calViewDay => 'Day';

  @override
  String get calViewWeek => 'Week';

  @override
  String get calViewMonth => 'Month';

  @override
  String get calViewList => 'List';

  @override
  String get calGoogle => 'Google Calendar';

  @override
  String get calOfflineView => 'View offline';

  @override
  String calConflictUpdated(String message) {
    return '$message. Updated to the new version.';
  }

  @override
  String get calDuplicate => 'Duplicate';

  @override
  String get planBack => 'Back';

  @override
  String get planFree => 'Free';

  @override
  String get planTeam => 'Team';

  @override
  String get planG1 =>
      'No plan is on sale. The limits shown are only illustrative.';

  @override
  String get planCurrentTitle => 'Plan';

  @override
  String get planCurrentPlan => 'Current plan';

  @override
  String get planPlanLimits => 'Plan limits';

  @override
  String get planOffline =>
      'Offline — showing plan info from the last load, it may be out of date';

  @override
  String get planOverBanner =>
      'Team is over the Free plan limits (after a downgrade). Your data is intact and readable; only adding new items is blocked.';

  @override
  String get planNoUsage =>
      'You can only see the team\'s plan name. Usage is visible to the Owner and Admins only. Ask them if you need to know more.';

  @override
  String get planOwnerOnly =>
      'Only the Owner can buy or manage the plan. You can see the limits and usage.';

  @override
  String get planUpgrade => 'Upgrade';

  @override
  String get planErrorTitle => 'Couldn\'t load plan info';

  @override
  String get planErrorText =>
      'Your data in the app is safe. Try again when you\'re online.';

  @override
  String get planRetry => 'Try again';

  @override
  String get planUnavailableTitle => 'Plans unavailable';

  @override
  String get planUnavailableText =>
      'Plans and billing aren\'t available in this version. Your data isn\'t limited.';

  @override
  String get planTryInvite => 'Invite one more member';

  @override
  String get planTryInviteHint =>
      'The limit bar fills up; at the limit the app blocks and explains.';

  @override
  String get planRoomLeft => 'Room to invite more';

  @override
  String get planMeterOk => 'Plenty left';

  @override
  String get planMeterNear => 'Close to the limit';

  @override
  String get planMeterFull => 'Limit reached — new items blocked';

  @override
  String get planMembers => 'Members';

  @override
  String get planWorkspaces => 'Workspaces';

  @override
  String get planStorage => 'Storage';

  @override
  String get planHistory => 'Version history';

  @override
  String get planUpgradeTitle => 'Upgrade plan';

  @override
  String get planUpgradeOffline => 'Offline — you need a connection to upgrade';

  @override
  String get planUpgradeOwnerOnly =>
      'Only the Owner can upgrade. Ask the Owner to upgrade the plan for the team.';

  @override
  String get planBackToSettings => 'Back to Settings';

  @override
  String get planUpgradeUnavailable =>
      'This version doesn\'t sell any plan and has no billing.';

  @override
  String get planUpgradeIntro =>
      'One paid plan for the whole team. Higher limits; existing data is never locked.';

  @override
  String get planCompare => 'Comparison';

  @override
  String get planAlwaysFree =>
      'Reading, exporting and restoring are always free';

  @override
  String get planRecommended => 'Recommended';

  @override
  String get planChooseTeam => 'Choose the Team plan';

  @override
  String get planSwitched => 'Switched to the Team plan';

  @override
  String get planPriceTbd => 'Price not announced';

  @override
  String get planLimitOffline =>
      'Offline — what you create stays on this device and syncs when you\'re online';

  @override
  String get planYourData => 'Your data';

  @override
  String get planNoLoss => 'Nothing is lost.';

  @override
  String get planStillThere => 'All notes, events and comments are intact.';

  @override
  String get planStillWorks =>
      'You can still read, edit, comment and export as usual.';

  @override
  String get planYouCan => 'You can';

  @override
  String get planUpgradeTeam => 'Upgrade to Team';

  @override
  String get planCleanup => 'Free up some space';

  @override
  String get planAskOwner => 'Ask the Owner or an Admin';

  @override
  String get planCopyMessage => 'Copy message';

  @override
  String get planCopied => 'Message copied';

  @override
  String get planOwnerMessage =>
      'Our team hit the plan limit. Could you upgrade the plan for us?';

  @override
  String get planLimitOwnerOnly =>
      'Only the Owner can upgrade. You can free up space or ask the Owner.';

  @override
  String get notifTitle => 'Notifications';

  @override
  String get notifBack => 'Back';

  @override
  String get notifMarkAll => 'Mark all as read';

  @override
  String get notifOffline =>
      'Showing loaded notifications. New ones will arrive when you\'re online.';

  @override
  String get notifPushOff =>
      'Push notifications are off on this device — you still see them here.';

  @override
  String get notifHowToEnable => 'How to turn on';

  @override
  String get notifErrorTitle => 'Couldn\'t load notifications';

  @override
  String get notifErrorText =>
      'Notifications already loaded are still viewable. Try again when you\'re online.';

  @override
  String get notifUnavailable =>
      'The notification inbox isn\'t available in this version.';

  @override
  String get notifRetry => 'Try again';

  @override
  String get notifEmptyTitle => 'No notifications yet';

  @override
  String get notifEmptyText =>
      'Meeting invites, time changes, @mentions and assigned tasks will show up here.';

  @override
  String get notifHint => 'Swipe right to mark as read, or tap the blue dot.';

  @override
  String get notifFilterAll => 'All';

  @override
  String notifFilterUnread(int n) {
    return 'Unread · $n';
  }

  @override
  String get notifCaughtUpTitle => 'You’re all caught up';

  @override
  String get notifCaughtUpText => 'New notifications will show up here.';

  @override
  String get notifUnderstood => 'Got it';

  @override
  String get notifLoading => 'Loading notifications';

  @override
  String get notifToday => 'Today';

  @override
  String get notifYesterday => 'Yesterday';

  @override
  String get notifEarlier => 'Earlier';

  @override
  String get notifNew => 'New';

  @override
  String get notifNoAccess => 'No access';

  @override
  String get shareShare => 'Share';

  @override
  String get shareSheetTitle => 'Share note';

  @override
  String get shareWhoCanOpen => 'Who can open';

  @override
  String get shareLink => 'Link';

  @override
  String get sharePublicOn => 'Public link is on';

  @override
  String get sharePublicOnText =>
      'View only, no comments, no account needed. Turn it off to stop it working right away.';

  @override
  String get sharePublicOption => 'Anyone with the link';

  @override
  String get sharePublicOptionText => 'View only, no account needed';

  @override
  String get shareAdminOnly => 'Admins and above';

  @override
  String get shareWarnTitle => 'Anyone with the link can view';

  @override
  String get shareWarnText =>
      'Including people outside the team and people without an account. You can turn it off any time and the link stops working right away.';

  @override
  String get shareWarnYes => 'Turn on public link';

  @override
  String get shareCancel => 'Cancel';

  @override
  String get shareNoExtra => 'The link grants no extra permissions';

  @override
  String get shareCapView => 'View';

  @override
  String get shareCapComment => 'Comment';

  @override
  String get shareCapEdit => 'Edit';

  @override
  String get shareRoleViewer => 'Viewer';

  @override
  String get shareRoleCommenter => 'Commenter';

  @override
  String get shareRoleEditor => 'Editor';

  @override
  String get shareAnatomy =>
      'The app\'s domain plus a random code. The link doesn\'t contain the note\'s title or content.';

  @override
  String get shareCopy => 'Copy link';

  @override
  String get shareCopied => 'Copied';

  @override
  String get shareCopiedToast => 'Link copied';

  @override
  String get shareSend => 'Send…';

  @override
  String get shareNoLinkYet =>
      'No link yet — you need a connection to create one';

  @override
  String get shareUnavailableText =>
      'Sharing by link isn\'t available in this version.';

  @override
  String get shareOfflineNoLink =>
      'Offline — you need a connection to create a link for this note.';

  @override
  String get shareOfflineHasLink =>
      'Offline — an already created link can still be shared.';

  @override
  String get shareNeedNetPublic =>
      'You need a connection to turn on the public link';

  @override
  String get shareTrashTitle => 'This note is in the trash';

  @override
  String get shareTrashText => 'Restore the note before sharing it.';

  @override
  String get shareNoAccessTitle => 'You don\'t have access to this note';

  @override
  String get shareNoAccessText =>
      'Only people who can view the note can share its link.';

  @override
  String get shareClose => 'Close';

  @override
  String get shareRetry => 'Try again';

  @override
  String get shareLoading => 'Loading sharing status';

  @override
  String get shareMembersText => 'Everyone opens it with their own role';

  @override
  String get linkShareCopy => 'Copy';

  @override
  String get linkShareCopied => 'Link copied';

  @override
  String get linkShareSend => 'Send…';

  @override
  String get linkShareSendLink => 'Send link…';

  @override
  String get linkShareRetry => 'Try again';

  @override
  String get linkShareBack => 'Back';

  @override
  String get linkShareUnavailable =>
      'Sharing by link isn\'t available in this version';

  @override
  String get linkShareNeedNet => 'You need a connection to create a link';

  @override
  String get linkShareFailed =>
      'Couldn\'t create the link. Check your connection and try again.';

  @override
  String get linkShareLink => 'Link';

  @override
  String get linkSharePreviewTitle => 'Preview in chat';

  @override
  String get linkSharePreviewShow => 'Show card';

  @override
  String get linkSharePreviewNote =>
      'In chat only a generic card shows, without time or place.';

  @override
  String get linkSharePreviewWhatShows => 'What shows and what doesn\'t';

  @override
  String get linkSharePreviewExplain =>
      'A chat group may include people outside the team. The card carries only generic information — the same for notes, events and invites.';

  @override
  String get linkShareShows => 'Shown: app name and domain';

  @override
  String get linkShareHides =>
      'Not shown: title, time, place, workspace name, content';

  @override
  String get linkShareZalo => 'Zalo';

  @override
  String get linkShareLine => 'LINE';

  @override
  String get linkShareEventTitle => 'Share event';

  @override
  String get linkShareEventOpensThis => 'The link opens exactly this meeting';

  @override
  String get linkShareEventSeries =>
      'Weekly recurring series — the recipient sees exactly the shared day, not the whole series.';

  @override
  String get linkShareRecipientSees => 'The recipient will see';

  @override
  String get linkShareOwnTimezone => 'Time in each person\'s own time zone';

  @override
  String get linkShareNeedLogin =>
      'Sign-in and membership required. From the event they reach the event note according to their own permissions.';

  @override
  String get linkShareInviteTitle => 'Send invite link';

  @override
  String get linkShareOnlyAdmin =>
      'Only the Owner and Admins can send invite links';

  @override
  String get linkShareOnlyAdminHint =>
      'You can ask them to invite teammates, or see who is in the workspace.';

  @override
  String get linkShareViewMembers => 'View members';

  @override
  String get linkShareInviteHeadline => 'Invite teammates with a single link';

  @override
  String get linkShareRoleLabel => 'Role on joining';

  @override
  String get linkShareRoleNoAdmin =>
      'Admin is only granted via an email invite or a role change — not through a link, because links can be forwarded.';

  @override
  String get linkShareRoleNoAdminCode =>
      'Make someone an admin by changing their role after they join, not with an invite code.';

  @override
  String get linkShareMessageNoNameCode =>
      'Keep the workspace name out of the note, so a wrong recipient learns nothing.';

  @override
  String get linkShareTtlLabel => 'Expires after';

  @override
  String get linkShareTtlDay => '24 hours';

  @override
  String get linkShareTtlWeek => '7 days';

  @override
  String get linkShareTtlMonth => '30 days';

  @override
  String get linkShareMessageLabel => 'Attached message';

  @override
  String get linkShareMessageHint => 'e.g. Join our group';

  @override
  String get linkShareMessageNoName =>
      'The message doesn\'t name the workspace — the chat preview card doesn\'t reveal it either.';

  @override
  String get linkShareMessageLeaks =>
      'The message names the workspace. Please remove the name.';

  @override
  String get linkShareForwardedHint =>
      'If the link is forwarded, expiry and revoking keep you in control.';

  @override
  String get linkShareManage => 'Manage and revoke links';

  @override
  String get linkShareNoLinks => 'No links yet';

  @override
  String get linkShareRevoke => 'Revoke';

  @override
  String get linkShareRevoked => 'Revoked';

  @override
  String get linkShareWhatNonUsersSee => 'What do people without the app see?';

  @override
  String get linkShareCreateLink => 'Create link';

  @override
  String get linkShareShownOnce =>
      'The link is shown only once. Copy or send it now.';

  @override
  String get inviteCodeTitle => 'Send an invite code';

  @override
  String get inviteCodeManage => 'Manage and revoke codes';

  @override
  String get linkShareForbidden => 'You don\'t have permission to do this';

  @override
  String get linkShareOpenTitle => 'Open link';

  @override
  String get linkShareOpenEvent => 'Open event';

  @override
  String get linkShareViewInvite => 'View invite';

  @override
  String get linkShareExpiredTitle => 'This link has expired';

  @override
  String get linkShareExpiredText => 'Ask the sender for a new link.';

  @override
  String get linkShareRevokedTitle => 'This link was revoked';

  @override
  String get linkShareRevokedText =>
      'The sender revoked this link. Ask them to send a new one.';

  @override
  String get linkShareExhaustedTitle => 'This link has no uses left';

  @override
  String get linkShareExhaustedText =>
      'This link can only be used a limited number of times. Ask the sender to create a new link.';

  @override
  String get linkShareNotFoundTitle => 'Link not found';

  @override
  String get linkShareNotFoundText =>
      'The link may have been mistyped. Check with the sender.';

  @override
  String get linkShareValidTitleEvent => 'An event was shared with you';

  @override
  String get linkShareValidTitleInvite => 'You were invited to a workspace';

  @override
  String get linkShareValidText =>
      'Sign in with your account to view. Content shows only when you are a member.';

  @override
  String get linkShareLoading => 'Opening link';

  @override
  String get planLimitTitleMembers => 'Member limit reached';

  @override
  String get planLimitTitleWorkspaces => 'Workspace limit reached';

  @override
  String get planLimitTitleStorage => 'Storage limit reached';

  @override
  String planOverflow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0 you created while offline went over the limit during sync. Nothing is lost: the app is keeping them for you. Free up space or upgrade, then sync again.';
  }

  @override
  String planHistoryYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'keeps the last $n years',
      one: 'keeps the last year',
    );
    return '$_temp0';
  }

  @override
  String planHistoryDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'keeps the last $n days',
      one: 'keeps the last day',
    );
    return '$_temp0';
  }

  @override
  String shareMembers(String ws) {
    return 'Members of $ws';
  }

  @override
  String shareRoleHelp(String ws) {
    return 'Everyone opens it with their own role in $ws. See what each role can see:';
  }

  @override
  String get planInviteMore => 'Invite more';

  @override
  String get planLimitPageTitle => 'Plan limit reached';

  @override
  String get inboxLockedNoteTitle => 'This note is locked';

  @override
  String get inboxLockedNoteBody =>
      'The content is hidden from notifications to protect the note. Unlock the note to view it.';

  @override
  String get inboxNoAccessTitle => 'You no longer have access to this item';

  @override
  String get inboxNoAccessBody =>
      'The content has been hidden to protect the workspace. Contact an admin if you need to see it again.';

  @override
  String get reminderLockedTitle => 'Reminder in a locked note';

  @override
  String get reminderLeadStart => 'At start';

  @override
  String reminderLeadMinutes(int n) {
    return '$n min';
  }

  @override
  String reminderLeadHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String reminderLeadDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String reminderLeadWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String get roleNameOwner => 'Owner';

  @override
  String get roleNameAdmin => 'Admin';

  @override
  String get roleNameEditor => 'Editor';

  @override
  String get roleNameCommenter => 'Commenter';

  @override
  String get roleNameViewer => 'Viewer';

  @override
  String get settingsOfflineBanner =>
      'Offline — on-device settings still work; items that need a connection will say so';

  @override
  String get settingsClearSearch => 'Clear search';

  @override
  String get settingsSignedOutTitle => 'You\'re not signed in';

  @override
  String get settingsSignedOutText =>
      'Only Language, Appearance, Policy and Support are available. Sign in to use all settings.';

  @override
  String get settingsSignIn => 'Sign in';

  @override
  String get settingsQuick => 'Quick settings';

  @override
  String get settingsQuickLargeText => 'Large text';

  @override
  String get settingsQuickDark => 'Dark';

  @override
  String get settingsQuickPlan => 'Plan';

  @override
  String get settingsQuickExport => 'Export data';

  @override
  String get settingsAllSettings => 'All settings';

  @override
  String get settingsSyncTitle => 'Sync';

  @override
  String get settingsSyncOffline => 'Offline';

  @override
  String settingsSyncOfflinePending(int n) {
    return 'Offline · $n pending';
  }

  @override
  String get settingsProfileWorkspace => 'Workspace';

  @override
  String get settingsProfilePlan => 'Plan';

  @override
  String get settingsProfileSwitch => 'Switch workspace';

  @override
  String get settingsYourAccount => 'Your account';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsNoResultTitle => 'No matching settings';

  @override
  String get settingsNoResultText =>
      'Try other words, e.g. “language”, “plan”, “dark”.';

  @override
  String get settingsOpenHelp => 'Open Help';

  @override
  String get settingsThemeSystem => 'Match system';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsVersion => '1.0.0';

  @override
  String get settingsA11yHead => 'Accessibility';

  @override
  String get settingsA11yMotion => 'Reduce motion';

  @override
  String get settingsA11yMotionHint =>
      'Turns off screen transitions and effects. Added to the device setting.';

  @override
  String get settingsA11yContrast => 'Increase contrast';

  @override
  String get settingsA11yContrastHint =>
      'Clearer secondary text and borders. Added to the device setting.';

  @override
  String get settingsA11yBold => 'Bold text';

  @override
  String get settingsA11yBoldHint =>
      'Makes text bolder for easier reading. Added to the device setting.';

  @override
  String get settingsTextTitle => 'Text size and accessibility';

  @override
  String get settingsTextLead =>
      'Drag to preview, release to apply across the app. This setting lives on the device and works offline.';

  @override
  String get settingsTextLabel => 'Text size';

  @override
  String get settingsTextUseSystem => 'Match system';

  @override
  String get settingsTextDefault => 'Standard';

  @override
  String get settingsTextMax => 'Max 200%';

  @override
  String get settingsTextSliderLabel => 'Text size, percent';

  @override
  String get settingsTextPreviewTitle => 'Preview a note';

  @override
  String get settingsTextTierSmall =>
      'Smaller than standard — tighter text, more content fits.';

  @override
  String get settingsTextTierNormal => 'Close to the app\'s standard size.';

  @override
  String get settingsTextTierLarge =>
      'Large — easier to read, some lines will wrap.';

  @override
  String get settingsTextTierHuge =>
      'Very large — many screens will wrap and scroll longer.';

  @override
  String get settingsTextOffline =>
      'Offline — every setting here is local and still works';

  @override
  String get settingsTextPreviewNoteTitle => 'Q4 planning meeting';

  @override
  String get settingsTextPreviewBody =>
      'Goal: ship the beta before 12/15. 田中さん：オフラインでも使えることが最重要。';

  @override
  String get settingsTextPreviewTask => 'Finalize the beta scope with Linh';

  @override
  String get settingsTextPreviewTagA => 'planning';

  @override
  String get settingsTextPreviewTagB => '設計';

  @override
  String get settingsTextPreviewSave => 'Save draft';

  @override
  String get settingsTextPreviewShare => 'Share';

  @override
  String get settingsUsageTitle => 'Privacy';

  @override
  String get settingsUsageShare => 'Share anonymous usage data';

  @override
  String get settingsUsageShareOn =>
      'On: only the screens you open, buttons you tap, device model and an anonymous ID are sent.';

  @override
  String get settingsUsageShareOff => 'Off: the app sends nothing.';

  @override
  String get settingsUsageCrash => 'Report crashes';

  @override
  String get settingsUsageCrashSub =>
      'Contains no note content. Requires usage data sharing to be on.';

  @override
  String get settingsUsageHistory => 'Choice history';

  @override
  String get settingsUsageHistoryEmpty => 'You haven\'t made any choice yet.';

  @override
  String get settingsUsageMore => 'Learn more';

  @override
  String get settingsUsagePolicy => 'Privacy policy';

  @override
  String get settingsUsageFoot =>
      'This choice applies to the device and needs no sign-in. You can change it offline and it takes effect right away.';

  @override
  String settingsAboutName(String app) {
    return '$app';
  }

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsWhatsNewTitle => 'What\'s new';

  @override
  String get settingsWhatsNewCurrent => 'You\'re using';

  @override
  String get settingsNotifTitle => 'Notifications';

  @override
  String get settingsNotifEvents => 'Events';

  @override
  String get settingsNotifCollab => 'Collaboration';

  @override
  String get settingsNotifQuiet => 'Quiet hours';

  @override
  String get settingsNotifInvited => 'Invited to an event';

  @override
  String get settingsNotifInvitedSub =>
      'Event name, time in your time zone, who invited you';

  @override
  String get settingsNotifChanged => 'Event rescheduled or canceled';

  @override
  String get settingsNotifChangedSub =>
      'Old time → new time, or a cancellation notice';

  @override
  String get settingsNotifReminder => 'Reminders before events';

  @override
  String get settingsNotifReminderSub =>
      'Reminds you at the times you choose, even offline';

  @override
  String get settingsNotifMention => '@mentioned';

  @override
  String get settingsNotifMentionSub => 'Opens straight to the comment';

  @override
  String get settingsNotifTask => 'Assigned a task';

  @override
  String get settingsNotifTaskSub =>
      'Who assigned it, the content and the due date';

  @override
  String get settingsNotifReply => 'Replies to your comments';

  @override
  String get settingsNotifReplySub => 'Grouped so you aren\'t disturbed';

  @override
  String get settingsNotifQuietTitle => 'No sound, no vibration';

  @override
  String get settingsNotifQuietSub => 'Notifications still go to the list';

  @override
  String get settingsNotifQuietFrom => 'From';

  @override
  String get settingsNotifQuietTo => 'To';

  @override
  String get settingsNotifFoot =>
      'This choice is saved on this device. Once an account is connected, settings will apply to all your devices.';

  @override
  String get settingsNotifPermOn => 'On for this device';

  @override
  String get settingsNotifPermOnSub => 'You manage each type below.';

  @override
  String get settingsNotifPermOff => 'Notifications are off on this device';

  @override
  String get settingsNotifPermOffSub =>
      'The app can\'t push notifications to the screen. You still see them in the list.';

  @override
  String get settingsNotifPermUnknown => 'Notification permission not granted';

  @override
  String get settingsNotifPermHow => 'See how to turn back on';

  @override
  String get settingsNotifPermEnable => 'Turn on notifications';

  @override
  String get settingsNotifPermGuide => '3-step guide';

  @override
  String get settingsNotifPermUnavailable =>
      'System notifications aren\'t available in this version. Reminders are still recorded in the app.';

  @override
  String get settingsSyncLead =>
      'Decide when the app sends and receives changes. Whatever you choose, your changes stay on the device until they can be sent: never lost.';

  @override
  String get settingsSyncWhen => 'When to sync';

  @override
  String get settingsSyncWifiOnly => 'Sync over Wi-Fi only';

  @override
  String get settingsSyncWifiOnlySub =>
      'On mobile data, keep all changes and wait for Wi-Fi.';

  @override
  String get settingsSyncLowData => 'Save mobile data';

  @override
  String get settingsSyncLowDataSub =>
      'Send text right away; photos and large files wait for Wi-Fi.';

  @override
  String get settingsSyncPause => 'Pause for 1 hour';

  @override
  String get settingsSyncPauseHint =>
      'Need quiet for a while, e.g. on a phone call? Changes are still kept.';

  @override
  String get settingsSyncPausedTitle => 'Sync is paused';

  @override
  String get settingsSyncPausedSub =>
      'Changes stay on the device and are sent when you resume.';

  @override
  String get settingsSyncResume => 'Resume now';

  @override
  String get settingsSyncRules => 'Rules in effect';

  @override
  String get settingsSyncNetWifi => 'Wi-Fi';

  @override
  String get settingsSyncNetCellular => 'Mobile data';

  @override
  String get settingsSyncNetNone => 'No connection';

  @override
  String get settingsSyncRuleWifi => 'Send and receive everything right away.';

  @override
  String get settingsSyncRuleCellularNormal =>
      'Send and receive normally (uses mobile data).';

  @override
  String get settingsSyncRuleCellularLow =>
      'Data saver: send text right away; photos and large files wait for Wi-Fi.';

  @override
  String get settingsSyncRuleCellularWifiOnly =>
      'Wi-Fi only is on: keep all changes and wait for Wi-Fi.';

  @override
  String get settingsSyncRuleNone =>
      'Keep on the device and send automatically when online.';

  @override
  String get settingsSyncRelated => 'Related';

  @override
  String get settingsSyncCenter => 'Sync center';

  @override
  String get settingsCalTitle => 'Calendar settings';

  @override
  String get settingsCalNewEvents => 'New events';

  @override
  String get settingsCalDuration => 'Default duration';

  @override
  String get settingsCalDurationHint =>
      'Used when you quickly create an event without choosing an end time.';

  @override
  String get settingsCalWork => 'Working hours';

  @override
  String get settingsCalWorkHint => 'Day and week views shade these hours.';

  @override
  String get settingsCalWorkFrom => 'From';

  @override
  String get settingsCalWorkTo => 'To';

  @override
  String get settingsCalWorkStartEarlier => 'Start 30 minutes earlier';

  @override
  String get settingsCalWorkStartLater => 'Start 30 minutes later';

  @override
  String get settingsCalWorkEndEarlier => 'End 30 minutes earlier';

  @override
  String get settingsCalWorkEndLater => 'End 30 minutes later';

  @override
  String get settingsCalDisplay => 'Display';

  @override
  String get settingsCalWeekNum => 'Show week numbers';

  @override
  String get settingsCalWeekNumHint =>
      'Adds an ISO week-number column to the left of the month calendar.';

  @override
  String get settingsStorageTitle => 'Storage on device';

  @override
  String get settingsStorageTotal => 'Database on this device';

  @override
  String get settingsStorageKinds => 'Data types';

  @override
  String get settingsStorageNotes => 'Notes';

  @override
  String get settingsStorageTrashed => 'Notes in trash';

  @override
  String get settingsStorageEvents => 'Events';

  @override
  String get settingsStorageTasks => 'Tasks';

  @override
  String get settingsStoragePending => 'Unsynced changes';

  @override
  String get settingsStorageNoCache =>
      'Photos, attachments and cache aren\'t in this version yet, so there\'s nothing to clear.';

  @override
  String get settingsStorageError =>
      'Couldn\'t read storage usage. Try again later.';

  @override
  String get settingsStorageRetry => 'Try again';

  @override
  String get settingsAccountTitle => 'Account and sign-in';

  @override
  String get settingsAccountSignedOut => 'You\'re not signed in.';

  @override
  String get settingsAccountViaGoogle => 'Signed in with Google';

  @override
  String get settingsAccountViaApple => 'Signed in with Apple';

  @override
  String get settingsAccountLocal => 'Account on this device';

  @override
  String get settingsAccountNoPassword =>
      'You signed in with Google or Apple, so there\'s no separate password to change.';

  @override
  String get settingsRegionTitle => 'Language and region';

  @override
  String get settingsRegionLanguage => 'Interface language';

  @override
  String get settingsRegionFirstDay => 'Week starts on';

  @override
  String get settingsRegionAuto => 'Match language';

  @override
  String get settingsRegionMonday => 'Monday';

  @override
  String get settingsRegionSunday => 'Sunday';

  @override
  String get settingsRegionSaturday => 'Saturday';

  @override
  String get settingsRegionTimeFormat => 'Time format';

  @override
  String get settingsRegionTime24 => '24-hour';

  @override
  String get settingsRegionTime12 => '12-hour';

  @override
  String get settingsRegionExample => 'Example:';

  @override
  String get settingsRegionNote =>
      'Applies to every calendar screen (month, week, day). Events are still stored in their original time zone; changing this doesn\'t change any event\'s time.';

  @override
  String get settingsLockTitle => 'App lock';

  @override
  String get settingsLockSwitch => 'App lock';

  @override
  String get settingsLockSwitchSub =>
      'Ask for Face ID, fingerprint or device passcode when opening the app.';

  @override
  String get settingsLockWhen => 'Lock again after';

  @override
  String get settingsLockAuthFailed =>
      'Authentication failed. App lock wasn\'t changed.';

  @override
  String get settingsLockUnavailable =>
      'App lock isn\'t available in this version.';

  @override
  String get settingsLockLimitsTitle => 'Know the limits';

  @override
  String get settingsAppearanceTitle => 'Appearance';

  @override
  String get settingsAppearanceLead =>
      'Tap a card to change right away. Your choice is kept when you reopen the app.';

  @override
  String get settingsAppearanceOffline =>
      'Offline — changing the appearance still applies right away';

  @override
  String get settingsStatusTitle =>
      'Information isn\'t conveyed by color alone';

  @override
  String get settingsStatusSynced => 'Synced';

  @override
  String get settingsStatusOffline => 'Offline';

  @override
  String get settingsStatusError => 'Sync error';

  @override
  String get settingsStatusSyncing => 'Syncing';

  @override
  String get settingsStatusNote =>
      'Both light and dark appearances meet a text contrast of ≥ 4.5:1; statuses always come with an icon and text.';

  @override
  String get settingsSystemLanguage => 'Match device language';

  @override
  String get settingsReachTitle => 'Thumb reach zone';

  @override
  String get settingsReachHandHead =>
      '1 · Which hand do you hold the phone with?';

  @override
  String get settingsReachHandLead =>
      'Hold the phone as you normally do, using only your thumb. Switching hands measures again from the start.';

  @override
  String get settingsReachRight => 'Right hand';

  @override
  String get settingsReachLeft => 'Left hand';

  @override
  String get settingsReachTapHead => '2 · Tap the farthest points';

  @override
  String get settingsReachCanvasLabel =>
      'Phone frame drawn to scale for tapping the farthest points';

  @override
  String get settingsReachUndo => 'Undo last tap';

  @override
  String get settingsReachRedo => 'Redo';

  @override
  String get settingsReachSave => 'Done, save result';

  @override
  String get settingsReachSample =>
      'Don\'t want to measure? Use an average hand size';

  @override
  String get settingsReachPrivacy =>
      'The result is saved only on this device. It isn\'t sent anywhere or synced to other devices.';

  @override
  String get settingsReachHintTitle =>
      'Tap at least 3 points to see the result';

  @override
  String get settingsReachHintText =>
      'Tap in different directions: near the edge, in the middle, and far up.';

  @override
  String get settingsReachResultHead => '3 · Result';

  @override
  String get settingsReachSavedHint =>
      'Using the saved result. Tap again to measure anew.';

  @override
  String get settingsReachZoneHead => 'The app\'s main controls';

  @override
  String get settingsReachToolbar => 'Toolbar';

  @override
  String get settingsReachFab => '+ button';

  @override
  String get settingsReachNav => 'Navigation bar';

  @override
  String get settingsReachStudio => 'Fine-tune in Studio';

  @override
  String get settingsReachReset => 'Use defaults (clear measurement)';

  @override
  String get editSimImeTitle => 'Try typing Vietnamese and Japanese';

  @override
  String get editSimImeOffline =>
      'Offline — typing works just as it does online';

  @override
  String get editSimImeLead =>
      'Turn on Telex/VNI or 日本語 on your keyboard, tap the field and type as usual. Text being composed is underlined; the log below records each change from the input method.';

  @override
  String get editSimImeFieldLabel => 'Typing test field';

  @override
  String get editSimImeHint => 'Type here to test';

  @override
  String get editSimImeViewerOnly =>
      'You can only view, so this field doesn\'t open the keyboard, just like in a note.';

  @override
  String get editSimImeInsert => 'Linh types in before';

  @override
  String get editSimImeInsertText => 'Linh: ';

  @override
  String get editSimImeClear => 'Clear log';

  @override
  String get editSimImeLogHead => 'Input method log';

  @override
  String get editSimImeLogEmpty => 'No events yet. Type to see.';

  @override
  String get editSimImeDone => 'Composition finished, text committed';

  @override
  String get editSimImeDeferred =>
      'Linh\'s edit deferred because it touches the composing region';

  @override
  String get editSimImeApplied =>
      'Linh inserted text before; the composing region is unchanged';

  @override
  String get editSimImeNote =>
      'When a teammate edits right before or after the part you\'re composing, the underlined part stays in place and isn\'t cut or mixed with the insertion. While composing, the app doesn\'t auto-format, auto-save or split the undo step.';

  @override
  String get editSimMergeTitle => 'Try offline edits and merging';

  @override
  String get editSimMergeOffline =>
      'Offline — changes are saved on the device and merged when you\'re online';

  @override
  String get editSimMergeLead =>
      'Pick a scenario: you and Linh both edit a note while offline, then reconnect and the app merges block by block, losing nobody\'s text.';

  @override
  String get editSimMergeBaseHead => 'Original when you went offline';

  @override
  String get editSimMergeScenarioDiff => 'Edit two different blocks';

  @override
  String get editSimMergeScenarioSame => 'Edit the same block';

  @override
  String get editSimMergeMineHead => 'Your device';

  @override
  String get editSimMergeTheirsHead => 'Linh\'s device';

  @override
  String get editSimMergeQueue => 'Queue: 1 change waiting to merge';

  @override
  String get editSimMergeOnline => 'Online — merge';

  @override
  String get editSimMergeConflictHead => 'Both edited the same spot';

  @override
  String get editSimMergeConflictText =>
      'Choose which version to keep for this block; choose \"Keep both\" and nothing is lost.';

  @override
  String get editSimMergeKeepMine => 'Keep mine';

  @override
  String get editSimMergeKeepTheirs => 'Keep Linh\'s';

  @override
  String get editSimMergeKeepBoth => 'Keep both';

  @override
  String get editSimMergeApply => 'Finish merge';

  @override
  String get editSimMergedHead => 'Merged version — nothing lost';

  @override
  String get editSimMergeAgain => 'Start over';

  @override
  String get editSimMergeIdle => 'Pick a scenario above to start.';

  @override
  String get editSimBlockMine => 'Yours';

  @override
  String get editSimBlockTheirs => 'Linh\'s';

  @override
  String settingsTextSourceSystem(int p) {
    return 'Following the device text size ($p%).';
  }

  @override
  String settingsTextSourceCustom(int p) {
    return 'Custom size, overriding the device text size (device is set to $p%).';
  }

  @override
  String get settingsUsageOn => 'on';

  @override
  String get settingsUsageOff => 'off';

  @override
  String settingsUsageHistoryLine(String when, String share, String crash) {
    return '$when · sharing $share · crash reports $crash';
  }

  @override
  String settingsCalMinutes(int m) {
    return '$m min';
  }

  @override
  String settingsCalHours(int h) {
    return '$h h';
  }

  @override
  String settingsCalHoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get settingsLockLimit1 =>
      'Only hides the app on this device; it does not encrypt data.';

  @override
  String get settingsLockLimit2 =>
      'It doesn\'t replace your phone\'s screen lock — keep both.';

  @override
  String get settingsLockLimit3 =>
      'Each device has its own choice; your other devices are not affected.';

  @override
  String get settingsLockLimit4 =>
      'In the app switcher, the content is hidden.';

  @override
  String settingsReachReach(int dp, String cm) {
    return 'Your reach: about $dp dp (≈ $cm cm)';
  }

  @override
  String get settingsReachZoneGreen => 'green (easy)';

  @override
  String get settingsReachZoneYellow => 'yellow (a slight stretch)';

  @override
  String get settingsReachZoneRed => 'red (hard)';

  @override
  String editSimImeComposing(int a, int b) {
    return 'Composing [$a–$b]';
  }

  @override
  String get editSimMergedAutoNone => 'No automatic merge needed.';

  @override
  String editSimMergedAuto(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n blocks',
      one: '1 block',
    );
    return 'Auto-merged $_temp0 that only one side edited.';
  }

  @override
  String settingsAboutReport(
    String name,
    String label,
    String build,
    String platform,
  ) {
    return '$name $label\nBuild: $build\nPlatform: $platform';
  }

  @override
  String get settingsMoreOfflineTitle => 'Use without a connection';

  @override
  String get settingsMoreOfflineLead =>
      'While syncing, the app downloads all notes, events and tasks from every workspace you belong to. What has been downloaded can be read and edited offline; your changes are sent when you are back online.';

  @override
  String get settingsMoreOfflineWait =>
      'Offline — downloads will wait until you\'re online.';

  @override
  String get settingsMoreOfflineStorage => 'View downloaded data';

  @override
  String get settingsMoreOfflineStorageSub =>
      'Storage and number of records on the device';

  @override
  String get settingsMoreLayoutTitle => 'Layout and rotation';

  @override
  String get settingsMoreLayoutLead =>
      'The app changes its layout by window width (in dp), not by device type.';

  @override
  String get settingsMoreLayoutNow => 'Your actual window right now';

  @override
  String get settingsMoreLayoutSizesHead => 'Three layout sizes';

  @override
  String get settingsMoreRotateHead =>
      'Rotating the screen doesn\'t lose what you\'re doing';

  @override
  String get settingsMoreDemoField => 'Type something, then rotate';

  @override
  String get settingsMoreDemoDialog => 'Open dialog';

  @override
  String get settingsMoreDemoDialogTitle => 'Test dialog';

  @override
  String get settingsMoreDemoDialogText =>
      'This dialog is still here after you rotate the screen.';

  @override
  String get settingsMoreClose => 'Close';

  @override
  String get settingsMoreNavHead => 'Navigation bar';

  @override
  String get settingsMoreNavLead =>
      'Choose 3 or 4 items in the bottom bar (a side bar on tablets).';

  @override
  String get settingsMoreNavHint =>
      '4 items adds Notifications next to Notes, Calendar and Settings.';

  @override
  String get settingsMoreScopesTitle => 'Setting scopes';

  @override
  String get settingsMoreScopesLead =>
      'Each setting takes effect in one scope only: Account, This device or Workspace.';

  @override
  String get settingsMoreScopesOffline =>
      'Offline — This-device settings can be changed; Account and Workspace settings sync when you\'re online.';

  @override
  String get settingsMoreChangedHead => 'All settings changed from the default';

  @override
  String get settingsMoreChangedNone => 'Nothing changed from the default';

  @override
  String get settingsMoreChangedNoneSub =>
      'Defaults were chosen to suit most people.';

  @override
  String get settingsMoreResetDevice => 'Reset This-device settings';

  @override
  String get settingsMorePrecedence =>
      'When a workspace rule conflicts with your setting (e.g. the daily note), the workspace rule wins and is labeled.';

  @override
  String settingsMoreMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get settingsMoreRangeCompact => 'under 600dp';

  @override
  String get settingsMoreRangeMedium => '600–839dp';

  @override
  String get settingsMoreRangeExpanded => '≥ 840dp';

  @override
  String get settingsMoreRotatePoint1 =>
      'An open dialog is still there after rotating.';

  @override
  String get settingsMoreRotatePoint2 =>
      'The cursor position and the text you are typing are kept.';

  @override
  String get settingsMoreRotatePoint3 =>
      'Text being composed with a Vietnamese/Japanese input method is neither lost nor duplicated.';

  @override
  String get settingsMoreRotatePoint4 =>
      'The scroll position is kept. If the device has rotation lock on, the app follows the operating system.';

  @override
  String settingsMoreNavChoice(int n) {
    return '$n items';
  }

  @override
  String get settingsMoreScopeAccount => 'Your account';

  @override
  String get settingsMoreScopeDevice => 'This device';

  @override
  String get settingsMoreScopeWorkspaceOpen => 'Open workspace';

  @override
  String settingsMoreScopeWorkspaceNamed(String name) {
    return 'Workspace: $name';
  }

  @override
  String get settingsMoreScopeSubAccount => 'Follows you on every device';

  @override
  String get settingsMoreScopeSubDevice => 'Only on the device in your hand';

  @override
  String get settingsMoreScopeSubWorkspace =>
      'For every member of this workspace';

  @override
  String get settingsMoreLabelLanguage => 'Language';

  @override
  String get settingsMoreLabelDarkTheme => 'Dark appearance';

  @override
  String get settingsMoreLabelTrashDays => 'Keep trash (days)';

  @override
  String get settingsMoreLabelNavItems => 'Navigation bar items';

  @override
  String get settingsMoreLabelOfflineMonths => 'Calendar months kept ready';

  @override
  String get settingsMoreLabelOfflineWorkspaces => 'Workspaces kept ready';

  @override
  String get settingsMoreOn => 'On';

  @override
  String get settingsMoreOff => 'Off';

  @override
  String get settingsCatGroupAccountTitle => 'Account';

  @override
  String get settingsCatGroupAccountDesc => 'Profile, sign-in, security';

  @override
  String get settingsCatItemProfileTitle => 'Profile';

  @override
  String get settingsCatItemProfileDesc => 'Name, avatar, language';

  @override
  String get settingsCatItemAccountTitle => 'Account and sign-in';

  @override
  String get settingsCatItemAccountDesc => 'Linked sign-ins, account security';

  @override
  String get settingsCatItemApplockTitle => 'App lock';

  @override
  String get settingsCatItemApplockDesc =>
      'Ask for authentication when opening the app';

  @override
  String get settingsCatItemDevicesTitle => 'Signed-in devices';

  @override
  String get settingsCatItemDevicesDesc => 'Remote sign-out, unknown devices';

  @override
  String get settingsCatItemSecurityTitle => 'Security';

  @override
  String get settingsCatItemSecurityDesc => 'App lock, sign-in on a new device';

  @override
  String get settingsCatGroupWsTitle => 'Workspace';

  @override
  String get settingsCatGroupWsDesc =>
      'Administration, members, roles, data export';

  @override
  String get settingsCatItemWsSettingsTitle => 'Workspace settings';

  @override
  String get settingsCatItemWsSettingsDesc => 'Name, color, transfer ownership';

  @override
  String get settingsCatItemMembersTitle => 'Members';

  @override
  String get settingsCatItemImportTitle => 'Import notes';

  @override
  String get settingsCatItemImportDesc =>
      'From a Markdown file or an exported JSON';

  @override
  String get importTitle => 'Import notes';

  @override
  String get importLead =>
      'Choose a zip exported by the app, a Markdown (.md) file, or du-lieu.json. Imported notes are new notes; existing notes are not overwritten.';

  @override
  String get importPick => 'Choose a file';

  @override
  String get importViewOnly => 'You can only view, so you cannot import notes.';

  @override
  String importCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes will be imported',
      one: '1 note will be imported',
    );
    return '$_temp0';
  }

  @override
  String importMore(int count) {
    return '… and $count more';
  }

  @override
  String get importSkipHead => 'NOT IMPORTED';

  @override
  String importSkipTrashed(int count) {
    return '$count notes in the trash';
  }

  @override
  String importSkipLocked(int count) {
    return '$count locked notes (the file has no content for them)';
  }

  @override
  String importSkipTooLarge(int count) {
    return '$count notes that are too large (over 900 KB)';
  }

  @override
  String importSkipBlocks(int count) {
    return '$count content blocks that could not be read';
  }

  @override
  String importSkipImages(int count) {
    return '$count images';
  }

  @override
  String importAlso(int events, int tasks, int templates) {
    return 'Also importing: $events events, $tasks tasks, $templates templates';
  }

  @override
  String get importConfirmItems => 'Import';

  @override
  String get importErrTooManyItems =>
      'This file has too many events, tasks or templates to import.';

  @override
  String importNewFolders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new folders will be created',
      one: '1 new folder will be created',
    );
    return '$_temp0';
  }

  @override
  String get importCancel => 'Cancel';

  @override
  String importConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count notes',
      one: 'Import 1 note',
    );
    return '$_temp0';
  }

  @override
  String importSkipItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events, tasks or templates that can\'t be used',
      one: '1 event, task or template that can\'t be used',
    );
    return '$_temp0';
  }

  @override
  String importDoneItems(int notes, int events, int tasks, int templates) {
    return 'Imported: $notes notes, $events events, $tasks tasks, $templates templates';
  }

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count notes',
      one: 'Imported 1 note',
    );
    return '$_temp0';
  }

  @override
  String get importUndo => 'Undo';

  @override
  String get importUndoneAll =>
      'Import undone: everything it created was deleted. Your original file is untouched.';

  @override
  String importUndoneTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Import undone: $count notes moved to the trash, the rest deleted.',
      one: 'Import undone: 1 note moved to the trash, the rest deleted.',
    );
    return '$_temp0';
  }

  @override
  String get importErrTooLarge =>
      'The file is too large to import (50 MB at most, or 100 MB after unzipping a zip).';

  @override
  String importErrTooMany(int max) {
    return 'The file has more than $max notes, so nothing was imported. Split it into smaller files.';
  }

  @override
  String get importErrType =>
      'Only .zip, .md, .markdown or .json files can be imported.';

  @override
  String get importErrBroken =>
      'This file could not be read (damaged, or not exported by this app). Nothing was created.';

  @override
  String get importErrEncrypted =>
      'This zip is password protected, so it cannot be read. Nothing was created.';

  @override
  String get importErrEmpty => 'The file has no notes to import.';

  @override
  String get importErrFailed =>
      'The import failed. Nothing was created; please try again.';

  @override
  String get settingsCatItemExportTitle => 'Export data';

  @override
  String get settingsCatItemExportDesc => 'Owner only';

  @override
  String get settingsCatItemWsLeaveTitle => 'Leave workspace';

  @override
  String get settingsCatItemWsDeleteTitle => 'Delete workspace';

  @override
  String get settingsCatGroupNotifTitle => 'Notifications';

  @override
  String get settingsCatGroupNotifDesc => 'By type, reminders';

  @override
  String get settingsCatItemNotifTitle => 'Notifications';

  @override
  String get settingsCatItemNotifDesc => 'By type, reminders';

  @override
  String get settingsCatGroupLookTitle => 'Appearance and language';

  @override
  String get settingsCatGroupLookDesc =>
      'Language, light/dark, text size, date and time format';

  @override
  String get settingsCatItemLangTitle => 'Language';

  @override
  String get settingsCatItemThemeTitle => 'Appearance';

  @override
  String get settingsCatItemTextTitle => 'Text size and accessibility';

  @override
  String get settingsCatItemNotesTitle => 'Notes';

  @override
  String get settingsCatItemNotesDesc =>
      'Editor text size, checklists, spelling';

  @override
  String get settingsCatItemGesturesTitle => 'Gestures and feedback';

  @override
  String get settingsCatItemGesturesDesc => 'Swipe, long-press, haptics, sound';

  @override
  String get settingsCatItemShortcutsTitle => 'iPad shortcuts';

  @override
  String get settingsCatItemShortcutsDesc => 'For external keyboards';

  @override
  String get settingsCatItemStudioTitle => 'Appearance studio';

  @override
  String get settingsCatItemStudioDesc =>
      'Accent color, density, corner radius, touch targets';

  @override
  String get settingsCatItemReachTitle => 'Thumb reach zone';

  @override
  String get settingsCatItemReachDesc =>
      'Measure your hand to place buttons within reach';

  @override
  String get settingsCatItemQuickTitle => 'Quick settings';

  @override
  String get settingsCatItemQuickDesc => 'Quickly toggle frequently used items';

  @override
  String get settingsCatItemSetupTitle => 'First-time setup';

  @override
  String get settingsCatItemSetupDesc => 'Language, appearance, text size';

  @override
  String get settingsCatItemRegionTitle => 'Language and region';

  @override
  String get settingsCatItemLayoutTitle => 'Layout and rotation';

  @override
  String get settingsCatItemLayoutDesc =>
      'Window size, 3 or 4 navigation items';

  @override
  String get settingsCatItemScopesTitle => 'Setting scopes';

  @override
  String get settingsCatItemScopesDesc => 'Account, this device or workspace';

  @override
  String get settingsCatGroupCalendarTitle => 'Calendar';

  @override
  String get settingsCatGroupCalendarDesc => 'View style, duration, reminders';

  @override
  String get settingsCatItemCalTitle => 'Calendar settings';

  @override
  String get settingsCatItemCalDesc =>
      'View style, duration, reminders, working hours';

  @override
  String get settingsCatItemGcalTitle => 'Google Calendar';

  @override
  String get settingsCatItemGcalDesc => 'Only you can see it';

  @override
  String get settingsCatGroupDataTitle => 'Data and offline';

  @override
  String get settingsCatGroupDataDesc =>
      'Storage, offline use, Wi-Fi only, sync status';

  @override
  String get settingsCatItemStorageTitle => 'Storage on device';

  @override
  String get settingsCatItemStorageDesc => 'Data saved on this device';

  @override
  String get settingsCatItemOfflineTitle => 'Offline use';

  @override
  String get settingsCatItemOfflineDesc => 'What is available on this device';

  @override
  String get settingsCatItemSyncTitle => 'Sync and data saver';

  @override
  String get settingsCatItemSyncDesc => 'Wi-Fi only, mobile data saver';

  @override
  String get settingsCatItemOfflineActionsTitle => 'Needs a connection?';

  @override
  String get settingsCatItemOfflineActionsDesc => 'Which actions work offline';

  @override
  String get settingsCatItemLogTitle => 'Settings log';

  @override
  String get settingsCatItemLogDesc => 'What changed, when, undo';

  @override
  String get settingsCatItemSyncStatusTitle => 'Sync status';

  @override
  String get settingsCatItemSyncStatusDesc => 'Queue, conflicts';

  @override
  String get settingsCatGroupPlanTitle => 'Plan';

  @override
  String get settingsCatGroupPlanDesc =>
      'Current plan, limits, upgrade, restore';

  @override
  String get settingsCatItemPlanTitle => 'Plan';

  @override
  String get settingsCatItemPlanDesc => 'Free';

  @override
  String get settingsCatGroupPrivacyTitle => 'Privacy';

  @override
  String get settingsCatGroupPrivacyDesc =>
      'Analytics consent, policy, review the intro';

  @override
  String get settingsCatItemPrivacyTitle => 'Privacy';

  @override
  String get settingsCatItemPrivacyDesc =>
      'Usage sharing, crash reports, policy';

  @override
  String get settingsCatItemUsageTitle => 'Share usage data';

  @override
  String get settingsCatItemLegalTitle => 'Policies and terms';

  @override
  String get settingsCatGroupHelpTitle => 'Support';

  @override
  String get settingsCatGroupHelpDesc =>
      'Help, app version, terms, what\'s new';

  @override
  String get settingsCatItemHelpTitle => 'Help';

  @override
  String get settingsCatItemHelpDesc => 'FAQ';

  @override
  String get settingsCatItemImeLabTitle => 'Try typing Vietnamese and Japanese';

  @override
  String get settingsCatItemImeLabDesc =>
      'Test the input method when writing notes';

  @override
  String get settingsCatItemMergeLabTitle => 'Try offline edits and merging';

  @override
  String get settingsCatItemMergeLabDesc =>
      'Two people edit while offline, merge when online';

  @override
  String get settingsCatItemDayDoneTitle => 'Try completing a task';

  @override
  String get settingsCatItemDayDoneDesc =>
      'Tick in the calendar and in a note; the other follows right away';

  @override
  String get settingsCatItemAboutTitle => 'About the app and version';

  @override
  String get settingsCatItemWhatsnewTitle => 'What\'s new';

  @override
  String get settingsCatItemWhatsnewDesc => 'Release notes';

  @override
  String get settingsCatItemReportTitle => 'Report abusive content';

  @override
  String get settingsMoreValueSystem => 'Match device';

  @override
  String get settingsM2LogTitle => 'Settings log';

  @override
  String get settingsM2LogOffline =>
      'Offline — undoing This-device settings works; Account and Workspace changes sync when you\'re online';

  @override
  String get settingsM2LogEmptyTitle => 'No changes yet';

  @override
  String get settingsM2LogEmptyText =>
      'When you change a setting it shows up here: what changed, when, from which value — and you can undo it.';

  @override
  String get settingsM2LogLead =>
      'All your setting changes, newest on top. Tap a row to go back to that point.';

  @override
  String get settingsM2LogPrivacy =>
      'The log stores only the setting name, time and the old/new value of safe settings — no note content.';

  @override
  String get settingsM2LogHidden => 'Value not recorded';

  @override
  String get settingsM2LogRevert => 'Go back to this point';

  @override
  String get settingsM2LogRevertNo =>
      'This row doesn\'t store a value, so it can\'t be undone';

  @override
  String get settingsM2LogRevertNet =>
      'You need a connection to undo this setting';

  @override
  String get settingsM2LogClose => 'Close';

  @override
  String get settingsM2LogReset => 'Reset to defaults';

  @override
  String get settingsM2LogResetSub =>
      'Two-step confirmation, undoable right after. Your data isn\'t touched.';

  @override
  String get settingsM2LogResetNot => 'NOT reset';

  @override
  String get settingsM2LogResetContinue => 'Continue';

  @override
  String get settingsM2LogResetStep2 =>
      'Last step. After resetting, you can still undo right away with the button below.';

  @override
  String get settingsM2LogResetNow => 'Reset now';

  @override
  String get settingsM2Cancel => 'Cancel';

  @override
  String get settingsM2LogResetDone => 'All settings reset to defaults';

  @override
  String get settingsM2Undo => 'Undo';

  @override
  String get settingsM2QuickTitle => 'Quick settings';

  @override
  String get settingsM2QuickLead =>
      'Tap to toggle · long-press a tile to open its detail page. A colored dot = differs from default. Applies to this device only.';

  @override
  String get settingsM2QuickProposal =>
      'Proposal CS-14 — awaiting owner approval at G1 (GQ-33)';

  @override
  String get settingsM2QuickReset => 'Reset to defaults';

  @override
  String get settingsM2QuickTheme => 'Dark appearance';

  @override
  String get settingsM2QuickLowData => 'Data saver';

  @override
  String get settingsM2QuickBigText => 'Large text';

  @override
  String get settingsM2QuickHaptics => 'Haptic feedback';

  @override
  String get settingsM2On => 'On';

  @override
  String get settingsM2Off => 'Off';

  @override
  String get settingsM2QuickBigTextOn => 'On · 130%';

  @override
  String get settingsM2QuickBigTextOff => 'Match system';

  @override
  String get settingsM2QuickDetail => 'Open detail page';

  @override
  String get settingsM2QuickChanged => 'differs from default';

  @override
  String get settingsM2SetupTitle => 'First-time setup';

  @override
  String get setupOfferTitle => 'Quick setup for you';

  @override
  String get setupOfferText =>
      'Pick a language, theme and text size in three short steps. You can change them any time in Settings.';

  @override
  String get setupOfferStart => 'Set up now';

  @override
  String get setupOfferLater => 'Later';

  @override
  String get settingsM2SetupProposal =>
      'Proposal CS-14 — awaiting owner approval at G1 (GQ-33)';

  @override
  String get settingsM2SetupSkipAll => 'Skip all';

  @override
  String get settingsM2SetupSkipStep => 'Skip this step';

  @override
  String get settingsM2SetupBack => 'Back';

  @override
  String get settingsM2SetupNext => 'Continue';

  @override
  String get settingsM2SetupFinish => 'See summary';

  @override
  String get settingsM2SetupDone => 'Done';

  @override
  String get settingsM2SetupRestart => 'Start over';

  @override
  String get settingsM2SetupSummaryTitle => 'You\'re all set';

  @override
  String get settingsM2SetupSummaryText =>
      'You can change this any time in Settings.';

  @override
  String get settingsM2ThemeSystem => 'Match system';

  @override
  String get settingsM2ThemeLight => 'Light';

  @override
  String get settingsM2ThemeDark => 'Dark';

  @override
  String get settingsM2TextSystem => 'Match system';

  @override
  String get settingsM2StudioTitle => 'Appearance studio';

  @override
  String get settingsM2StudioOffline =>
      'Offline — the accent color will sync to other devices when you\'re online; the rest is only on this device so it can still be changed';

  @override
  String get settingsM2StudioPreview => 'Live preview';

  @override
  String get settingsM2StudioPreviewTitle => 'Q4 planning meeting';

  @override
  String get settingsM2StudioPreviewText => 'Goal: ship the beta before 12/15.';

  @override
  String get settingsM2StudioPresets => 'Preset themes';

  @override
  String get settingsM2StudioPresetsHint =>
      'One tap changes the whole set: accent color, density, corner radius. Not happy? Undo.';

  @override
  String get settingsM2StudioAccent => 'Accent color';

  @override
  String get settingsM2StudioAccentDefault => 'Default';

  @override
  String get settingsM2StudioAccentNote =>
      'Choose only from the app\'s palette; custom colors can\'t be entered.';

  @override
  String get settingsM2StudioDensity => 'Density';

  @override
  String get settingsM2StudioRadius => 'Corner radius';

  @override
  String get settingsM2StudioTouch => 'Minimum touch target';

  @override
  String get settingsM2StudioHand => 'One-handed use';

  @override
  String get settingsM2StudioLeftHand =>
      'Dominant hand — the + button sits on the same side';

  @override
  String get settingsM2StudioLeftHandHint => 'Turn on if you\'re left-handed.';

  @override
  String get settingsM2StudioScope =>
      'The accent color follows your account; everything else is only on this device. Every change appears in the settings log.';

  @override
  String get settingsM2StudioApplyNote =>
      'Preview only for now; it will apply to the whole app in a later step.';

  @override
  String get settingsM2StudioReset => 'Reset Studio';

  @override
  String get settingsSecDevicesTitle => 'Signed-in devices';

  @override
  String get settingsSecDevicesLead =>
      'Devices currently signed in to your account. Don\'t recognize one? Sign it out right away — account notifications will stop going to it.';

  @override
  String get settingsSecDevicesOffline =>
      'Offline — showing the saved list. Signing out other devices needs a connection.';

  @override
  String get settingsSecDevicesUnavailable =>
      'The device list isn\'t available in this version.';

  @override
  String get settingsSecDevicesFailed =>
      'Couldn\'t load the device list. Try again later.';

  @override
  String get settingsSecDevicesRetry => 'Try again';

  @override
  String get settingsSecThisDevice => 'This device';

  @override
  String get settingsSecOtherDevices => 'Other devices';

  @override
  String get settingsSecCurrentBadge => 'In use';

  @override
  String get settingsSecNoOthers => 'No other devices are signed in.';

  @override
  String get settingsSecNoOthersSub =>
      'Your account is only in use on this device.';

  @override
  String get settingsSecSignOut => 'Sign out';

  @override
  String get settingsSecSignOutAll => 'Sign out all other devices';

  @override
  String get settingsSecConfirmNo => 'Cancel';

  @override
  String get settingsSecConfirmYes => 'Sign out';

  @override
  String get settingsSecConfirmOneText =>
      'That device will stop receiving notifications and won\'t be able to open your notes or calendar. Your data stays safe on the server. Signing in again on that device works.';

  @override
  String get settingsSecConfirmAllTitle => 'Sign out all other devices?';

  @override
  String get settingsSecConfirmAllText =>
      'Every other device will be signed out. Unsynced changes on those devices may not be sent.';

  @override
  String get settingsSecSignedOutOne => 'That device was signed out.';

  @override
  String get settingsSecSignedOutAll => 'The other devices were signed out.';

  @override
  String get settingsSecNeedsNetwork =>
      'You need a connection to sign out other devices.';

  @override
  String get settingsSecSignOutFailed =>
      'Couldn\'t sign out. Please try again.';

  @override
  String get settingsSecWhyHead => 'What happens when you sign out remotely';

  @override
  String get settingsSecPlaceNote =>
      'The location is only an estimate from the network address, not an exact position.';

  @override
  String get settingsSecSecurityTitle => 'Security';

  @override
  String get settingsSecHeroOnTitle => 'The app is locked';

  @override
  String get settingsSecHeroOnText =>
      'Anyone who holds your unlocked phone must authenticate to read your notes.';

  @override
  String get settingsSecHeroOffTitle => 'The app has no lock';

  @override
  String get settingsSecHeroOffText =>
      'Anyone who holds your unlocked phone can open the app and read your notes.';

  @override
  String get settingsSecLockUnavailable =>
      'App lock isn\'t available in this version.';

  @override
  String get settingsSecLockHead => 'App lock';

  @override
  String get settingsSecLockRow => 'App lock';

  @override
  String get settingsSecLockRowOn => 'On';

  @override
  String get settingsSecLockRowOff => 'Off';

  @override
  String get settingsSecLockWhen => 'Lock again after';

  @override
  String get settingsSecLimits =>
      'The lock only hides the app on this device. It doesn\'t encrypt data and doesn\'t replace your phone\'s screen lock.';

  @override
  String get settingsSecAccountHead => 'Account';

  @override
  String get settingsSecNewDeviceTitle => 'Signing in on a new device';

  @override
  String get settingsSecNewDeviceBadge => 'Always on';

  @override
  String get settingsSecNewDeviceText =>
      'A device that has never signed in must verify via Google or Apple. You\'ll see it in the device list and can sign it out remotely.';

  @override
  String get settingsSecNewDeviceTextNoList =>
      'A device that has never signed in must verify via Google or Apple.';

  @override
  String get settingsSecNewDeviceFixed =>
      'Can\'t be turned off — this is the foundation of account security.';

  @override
  String get settingsSecDevicesRow => 'Signed-in devices';

  @override
  String get settingsSecDevicesRowSub => 'View and sign out unfamiliar devices';

  @override
  String get settingsSecReportTitle => 'Report abusive content';

  @override
  String get settingsSecReportOffline =>
      'Offline — you need a connection to send a report.';

  @override
  String get settingsSecReportUnavailable =>
      'Reporting isn\'t available in this version.';

  @override
  String get settingsSecReportError =>
      'Couldn\'t send the report. What you typed is still here, please try again.';

  @override
  String get settingsSecReportLead =>
      'Tell support which content or user is causing harm. Only the content ID and workspace ID are attached — no title or content.';

  @override
  String get settingsSecKindNote => 'Note';

  @override
  String get settingsSecKindComment => 'Comment';

  @override
  String get settingsSecKindMember => 'Member';

  @override
  String get settingsSecCodeLabel => 'Content ID';

  @override
  String get settingsSecCodeHint => 'Paste the ID of the content to report';

  @override
  String get settingsSecContextHead => 'Reported content';

  @override
  String get settingsSecReasonHead => 'Reason';

  @override
  String get settingsSecNoteLabel =>
      'Additional note (optional, required for \"Other\")';

  @override
  String get settingsSecNoteHint => 'What\'s happening?';

  @override
  String get settingsSecAnonymous =>
      'The person reported doesn\'t know who sent it.';

  @override
  String get settingsSecSend => 'Send to support';

  @override
  String get settingsSecSending => 'Sending to support…';

  @override
  String get settingsSecDoneTitle => 'Sent to support';

  @override
  String get settingsSecDoneText =>
      'We received your report. Support will review and handle it; you don\'t need to do anything else.';

  @override
  String get settingsSecDoneCode => 'Report ID';

  @override
  String get settingsSecAnother => 'Send another report';

  @override
  String get settingsM2LogResetKeep1 =>
      'Your notes, events, comments and attachments';

  @override
  String get settingsM2LogResetKeep2 =>
      'Your sign-in account, profile and signed-in devices';

  @override
  String get settingsM2LogResetKeep3 => 'Members, roles and subscription plan';

  @override
  String get settingsM2LogResetKeep4 =>
      'Notification permission and operating system settings';

  @override
  String get settingsM2LogScopeDevice => 'This device';

  @override
  String get settingsM2LogScopeAccount => 'Account';

  @override
  String get settingsM2LogScopeWorkspace => 'Workspace';

  @override
  String get settingsM2StepLanguage => 'Choose a language';

  @override
  String get settingsM2StepTheme => 'Choose an appearance';

  @override
  String get settingsM2StepTextSize => 'Choose a text size';

  @override
  String settingsM2SetupStepOf(int i, int n) {
    return 'Step $i/$n';
  }

  @override
  String get settingsM2PresetFocus => 'Focus';

  @override
  String get settingsM2PresetAiry => 'Airy';

  @override
  String get settingsM2PresetDefault => 'Default';

  @override
  String settingsM2AccentName(int n) {
    return 'Color $n';
  }

  @override
  String get settingsM2DensityCompact => 'Compact';

  @override
  String get settingsM2DensityComfortable => 'Comfortable';

  @override
  String get settingsM2DensitySpacious => 'Spacious';

  @override
  String get settingsM2CornersSharp => 'Sharp';

  @override
  String get settingsM2CornersSoft => 'Soft';

  @override
  String get settingsM2CornersRound => 'Round';

  @override
  String settingsSecSignOutLabel(String name) {
    return 'Sign out $name';
  }

  @override
  String get settingsSecLastActiveNow => 'Just used';

  @override
  String settingsSecLastActiveMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
    );
    return 'Used $_temp0 ago';
  }

  @override
  String settingsSecLastActiveHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '1 hour',
    );
    return 'Used $_temp0 ago';
  }

  @override
  String settingsSecLastActiveDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'Used $_temp0 ago';
  }

  @override
  String get settingsSecPlatformApple => 'iPhone/iPad';

  @override
  String get settingsSecPlatformAndroid => 'Android';

  @override
  String get settingsSecPlatformWeb => 'Browser';

  @override
  String settingsSecConfirmOneTitle(String name) {
    return 'Sign out $name?';
  }

  @override
  String get settingsSecWhy1 =>
      'That device stops receiving your account notifications.';

  @override
  String get settingsSecWhy2 =>
      'Your notes and calendar can no longer be opened on that device. Your data stays safe on the server.';

  @override
  String get settingsSecWhy3 =>
      'Unsynced changes on that device may not be sent.';

  @override
  String get settingsSecWhy4 =>
      'Signed out by mistake? No problem: just sign in again on that device.';

  @override
  String get settingsSecReason1Title => 'Spam or advertising';

  @override
  String get settingsSecReason1Desc => 'Scam links, repeated junk messages';

  @override
  String get settingsSecReason2Title => 'Harassment or abuse';

  @override
  String get settingsSecReason2Desc =>
      'Threatening or insulting a person or group';

  @override
  String get settingsSecReason3Title => 'Inappropriate content';

  @override
  String get settingsSecReason3Desc => 'Violence, sexual or harmful content';

  @override
  String get settingsSecReason4Title => 'Exposed personal information';

  @override
  String get settingsSecReason4Desc =>
      'Someone else\'s phone number, address or documents';

  @override
  String get settingsSecReason5Title => 'Other reason';

  @override
  String get settingsSecReason5Desc => 'Describe briefly in the note box below';

  @override
  String get settingsPrefsReset => 'Reset this group';

  @override
  String get settingsPrefsNotesTitle => 'Notes';

  @override
  String get settingsPrefsNotesLead =>
      'How the editor works. Saved per account; changing it offline still works.';

  @override
  String get settingsPrefsNotesTryHead => 'Try it now';

  @override
  String get settingsPrefsNotesTryHint =>
      'Type [] or [x] at the start of a line to try';

  @override
  String get settingsPrefsNotesTryFallback =>
      '[] Send the quote\n[x] Book the meeting room\nA regular note';

  @override
  String get settingsPrefsNotesSizeHead => 'Text size in the editor';

  @override
  String get settingsPrefsNotesSizeNote =>
      'Only changes text inside notes. The app-wide text size is set in Text size and accessibility.';

  @override
  String get settingsPrefsNotesLineHead => 'Line spacing';

  @override
  String get settingsPrefsNotesAutoChecklist => 'Typing [] becomes a checklist';

  @override
  String get settingsPrefsNotesAutoChecklistHint =>
      'A line that starts with [] or [x] becomes a to-do.';

  @override
  String get settingsPrefsNotesSpell => 'Spell check';

  @override
  String get settingsPrefsNotesSpellHint =>
      'Underlines misspelled words as you type.';

  @override
  String get settingsPrefsNotesOpenLast => 'Reopen the note you were editing';

  @override
  String get settingsPrefsNotesOpenLastHint =>
      'When you open the app, go back to the note you were editing.';

  @override
  String get settingsPrefsNotesFolderHead => 'Default folder for new notes';

  @override
  String get settingsPrefsNotesFolderNone => 'None';

  @override
  String get settingsPrefsGestTitle => 'Gestures and feedback';

  @override
  String get settingsPrefsGestLead =>
      'Gestures are an optional help, not the only way: everything can still be done from the menu. Saved on this device only.';

  @override
  String get settingsPrefsGestViewerNote =>
      'You are a Viewer or Commenter: the Delete and Move to folder gestures are locked because this is a shared note. Pin still works and is saved just for you.';

  @override
  String get settingsPrefsGestSwipeLeft => 'Swipe left on a note';

  @override
  String get settingsPrefsGestSwipeRight => 'Swipe right on a note';

  @override
  String get settingsPrefsGestLong => 'Long-press a note';

  @override
  String get settingsPrefsGestFab => 'Tap the + button once';

  @override
  String get settingsPrefsGestUndo =>
      'Delete always has Undo — it can\'t be turned off.';

  @override
  String get settingsPrefsGestFeedbackHead => 'Haptics and sound';

  @override
  String get settingsPrefsGestHaptics => 'Haptic feedback';

  @override
  String get settingsPrefsGestHapticsHint =>
      'A light tap when a swipe hits its threshold, when a task is done and when deleting.';

  @override
  String get settingsPrefsGestHapticsTry => 'Try haptics';

  @override
  String get settingsPrefsGestSounds => 'Action sounds';

  @override
  String get settingsPrefsGestSoundsHint =>
      'A very quiet “tick” on swipe, done and delete. Respects the device\'s silent mode.';

  @override
  String get settingsPrefsGestLocked => 'Locked by role';

  @override
  String get settingsPrefsGestReset => 'Reset gestures to defaults';

  @override
  String get settingsPrefsKeysTitle => 'iPad shortcuts';

  @override
  String get settingsPrefsKeysLead =>
      'For iPads with an external keyboard. Hold the ⌘ key in the app and the system shows this list in the selected language.';

  @override
  String get settingsPrefsKeysTryHead => 'Try shortcuts';

  @override
  String get settingsPrefsKeysTryHint =>
      'Press a key combination on the keyboard (⌘ or Ctrl), or tap the on-screen keyboard below.';

  @override
  String get settingsPrefsKeysNeedMeta => 'You need to hold ⌘ with this key';

  @override
  String get settingsPrefsKeysNone => 'This shortcut doesn\'t exist';

  @override
  String get settingsPrefsKeysNoPerm =>
      'Nothing runs: you can only view or comment';

  @override
  String get settingsPrefsKeysOffline =>
      'Offline — shortcuts still run for every action that supports offline';

  @override
  String get settingsPrefsExportTitle => 'Export data';

  @override
  String get settingsPrefsExportNoPermTitle => 'Only the Owner can export data';

  @override
  String get settingsPrefsExportBack => 'Back to Settings';

  @override
  String get settingsPrefsExportIncludeHead => 'Includes';

  @override
  String get settingsPrefsExportNotes => 'Notes';

  @override
  String get settingsPrefsExportEvents => 'Events';

  @override
  String get settingsPrefsExportAttach =>
      'Comments and attachments aren\'t in this export yet';

  @override
  String get settingsPrefsExportFormatHead => 'Format';

  @override
  String get settingsPrefsExportReadable => 'Easy to read (recommended)';

  @override
  String get settingsPrefsExportReadableHint =>
      'Notes as Markdown, calendar as .ics — opens in any app.';

  @override
  String get settingsPrefsExportJson => 'Raw data (JSON)';

  @override
  String get settingsPrefsExportJsonHint =>
      'For people who want to move to another service.';

  @override
  String get settingsPrefsExportBoth => 'Both';

  @override
  String get settingsPrefsExportBothHint => 'Larger file.';

  @override
  String get settingsPrefsExportLocked =>
      'Locked notes with hidden previews won\'t have their content put in the file.';

  @override
  String get settingsPrefsExportLog =>
      'You only receive data from workspaces you own.';

  @override
  String get settingsPrefsExportCreate => 'Create export file';

  @override
  String get settingsPrefsExportOffline =>
      'Offline — you need a connection to create the export file';

  @override
  String get settingsPrefsExportRunning => 'Creating the file…';

  @override
  String get settingsPrefsExportDoneTitle => 'Your export file is ready';

  @override
  String get settingsPrefsExportShare => 'Save or share';

  @override
  String get settingsPrefsExportAgain => 'Export again';

  @override
  String get settingsPrefsExportKeep =>
      'The file only lives on your device. Keep it somewhere safe: it contains the whole team\'s content.';

  @override
  String get settingsPrefsExportError =>
      'Creating the file was interrupted. No data was changed, please try again.';

  @override
  String get settingsPrefsExportRetry => 'Try again';

  @override
  String get settingsPrefsExportShared => 'File saved or shared';

  @override
  String get settingsPrefsExportNotShared => 'File not saved';

  @override
  String get settingsPrefsExportUnavailable =>
      'Sharing the file isn\'t available in this version.';

  @override
  String get settingsPrefsExportNothing => 'Choose at least one item to export';

  @override
  String get settingsPrefsLineCompact => 'Compact';

  @override
  String get settingsPrefsLineComfortable => 'Comfortable';

  @override
  String get settingsPrefsLineSpacious => 'Spacious';

  @override
  String get settingsPrefsSwipeTrash => 'Delete';

  @override
  String get settingsPrefsSwipePin => 'Pin / unpin';

  @override
  String get settingsPrefsSwipeMove => 'Move to folder';

  @override
  String get settingsPrefsSwipeNone => 'Do nothing';

  @override
  String get settingsPrefsLongSelect => 'Select multiple';

  @override
  String get settingsPrefsLongMenu => 'Open menu';

  @override
  String get settingsPrefsLongPreview => 'Quick look';

  @override
  String get settingsPrefsFabNote => 'New note';

  @override
  String get settingsPrefsFabChecklist => 'Checklist';

  @override
  String get settingsPrefsFabEvent => 'New event';

  @override
  String get settingsPrefsFabQuick => 'Quick note';

  @override
  String get settingsPrefsGroupNotes => 'Notes';

  @override
  String get settingsPrefsGroupCalendar => 'Calendar';

  @override
  String get settingsPrefsGroupEditing => 'While writing a note';

  @override
  String get settingsPrefsGroupGeneral => 'General';

  @override
  String get settingsPrefsShortcutNameNew => 'Create note';

  @override
  String get settingsPrefsShortcutResultNew => 'New note created';

  @override
  String get settingsPrefsShortcutNameQuick => 'Quick note';

  @override
  String get settingsPrefsShortcutResultQuick => 'Opened quick note';

  @override
  String get settingsPrefsShortcutNameSearch => 'Search';

  @override
  String get settingsPrefsShortcutResultSearch => 'Opened search';

  @override
  String get settingsPrefsShortcutNameToday => 'Go to today';

  @override
  String get settingsPrefsShortcutResultToday => 'Back to today';

  @override
  String get settingsPrefsShortcutNamePrev => 'Previous day or week';

  @override
  String get settingsPrefsShortcutResultPrev => 'Moved back a day or week';

  @override
  String get settingsPrefsShortcutNameNext => 'Next day or week';

  @override
  String get settingsPrefsShortcutResultNext => 'Moved forward a day or week';

  @override
  String get settingsPrefsShortcutNameViewDay => 'Day view';

  @override
  String get settingsPrefsShortcutResultViewDay => 'Switched to day view';

  @override
  String get settingsPrefsShortcutNameViewWeek => 'Week view';

  @override
  String get settingsPrefsShortcutResultViewWeek => 'Switched to week view';

  @override
  String get settingsPrefsShortcutNameViewMonth => 'Month view';

  @override
  String get settingsPrefsShortcutResultViewMonth => 'Switched to month view';

  @override
  String get settingsPrefsShortcutNameNewEvent => 'Create event';

  @override
  String get settingsPrefsShortcutResultNewEvent => 'Opened new event';

  @override
  String get settingsPrefsShortcutNameBold => 'Bold';

  @override
  String get settingsPrefsShortcutResultBold => 'Bold turned on';

  @override
  String get settingsPrefsShortcutNameItalic => 'Italic';

  @override
  String get settingsPrefsShortcutResultItalic => 'Italic turned on';

  @override
  String get settingsPrefsShortcutNameUnderline => 'Underline';

  @override
  String get settingsPrefsShortcutResultUnderline => 'Underline turned on';

  @override
  String get settingsPrefsShortcutNameUndo => 'Undo';

  @override
  String get settingsPrefsShortcutResultUndo => 'Undone';

  @override
  String get settingsPrefsShortcutNameRedo => 'Redo';

  @override
  String get settingsPrefsShortcutResultRedo => 'Redone';

  @override
  String get settingsPrefsShortcutNameSettings => 'Open Settings';

  @override
  String get settingsPrefsShortcutResultSettings => 'Opened Settings';

  @override
  String get settingsPrefsShortcutNameBack => 'Back';

  @override
  String get settingsPrefsShortcutResultBack =>
      'Went back to the previous screen';

  @override
  String settingsPrefsExportNoPermText(String ws) {
    return 'You aren\'t the Owner of $ws, so there\'s no Export data command.';
  }

  @override
  String settingsPrefsExportLead(String ws) {
    return 'Download all of $ws data in a readable form, to have your own copy or to leave when you need to.';
  }

  @override
  String get settingsPrefsExportWorkspaceFallback => 'Workspace';

  @override
  String get releaseNote010Item1 =>
      'Day, week, month and list calendars; repeating events, and drag on the grid to create or move.';

  @override
  String get releaseNote010Item2 =>
      'Notes with text styles, tables and checklists with due dates.';

  @override
  String get releaseNote010Item3 =>
      'Organise with folders, tags and pins; search matches even without accents; there is a trash.';

  @override
  String get releaseNote010Item4 =>
      'Get event and task reminders as notifications on your device.';

  @override
  String get releaseNote010Item5 =>
      'Lock the app or single notes, and export a note to a file.';

  @override
  String get releaseNote010Item6 =>
      'Works offline: your data is stored on your device.';

  @override
  String get releaseNote010Item7 =>
      'Vietnamese, English and Japanese; light and dark themes and larger text.';

  @override
  String get settingsLockTimeoutImmediately => 'Immediately';

  @override
  String get settingsLockTimeoutOneMinute => 'After 1 minute';

  @override
  String get settingsLockTimeoutFiveMinutes => 'After 5 minutes';

  @override
  String get settingsLockTimeoutFifteenMinutes => 'After 15 minutes';

  @override
  String get wsAdminBack => 'Back';

  @override
  String get wsAdminNeedNet => 'You need a connection to do this';

  @override
  String get wsAdminUnavailable =>
      'This feature isn\'t available in this version';

  @override
  String get wsAdminCancel => 'Cancel';

  @override
  String get wsAdminSettingsTitle => 'Workspace settings';

  @override
  String get wsAdminOfflineSettings =>
      'Offline — the name and color can\'t be changed yet';

  @override
  String get wsAdminNameLabel => 'Workspace name';

  @override
  String get wsAdminColorLabel => 'Color';

  @override
  String get wsAdminOnlyAdminEdits =>
      'Only the Owner and Admins can change the name and color.';

  @override
  String get wsAdminSave => 'Save changes';

  @override
  String get wsAdminSaved => 'Saved';

  @override
  String get wsAdminPeople => 'People';

  @override
  String get wsAdminMembers => 'Members';

  @override
  String get wsAdminInviteLinks => 'Invite links';

  @override
  String get wsAdminInviteLinksSub => 'Expiry, revoking';

  @override
  String get wsAdminRolesRow => 'Roles and permissions';

  @override
  String get wsAdminRolesSub => 'Who can do what';

  @override
  String get wsAdminData => 'Data';

  @override
  String get wsAdminExport => 'Export data';

  @override
  String get wsAdminExportSub => 'Download a copy of the notes';

  @override
  String get wsAdminLeaveMemberSub => 'Leave this workspace';

  @override
  String get wsAdminOwnership => 'Ownership';

  @override
  String get wsAdminTransfer => 'Transfer ownership';

  @override
  String get wsAdminTransferSub => 'You become an Admin';

  @override
  String get wsAdminLeave => 'Leave';

  @override
  String get wsAdminLeaveSub => 'Transfer ownership first';

  @override
  String get wsAdminDeleteWs => 'Delete workspace';

  @override
  String get wsAdminDeleteSub => 'Type the name to confirm';

  @override
  String get wsAdminNoOwnerRows =>
      'You don\'t see the transfer or delete options because only the Owner has them.';

  @override
  String get wsAdminNoOwnerTitle => 'This workspace has an ownership error';

  @override
  String get wsAdminNoOwnerText =>
      'We couldn\'t find an owner for this workspace. This is an unusual error, not a normal state of the app. You can still view the content with your current permissions. Contact support to have it restored; the app doesn\'t allow claiming ownership yourself.';

  @override
  String get wsAdminContactSupport => 'Contact support';

  @override
  String get wsAdminViewMembersReadOnly => 'View members (read-only)';

  @override
  String get wsAdminSwitchWs => 'Switch workspace';

  @override
  String get wsAdminLoadErrorTitle => 'Couldn\'t load the workspace';

  @override
  String get wsAdminRolesTitle => 'Roles and permissions';

  @override
  String get wsAdminRolesIntro =>
      'Tap a role to see what they can do. Higher roles have all the permissions of lower roles.';

  @override
  String get wsAdminYes => 'Yes';

  @override
  String get wsAdminConditional => 'Conditional';

  @override
  String get wsAdminNo => 'No';

  @override
  String get wsAdminLegend => 'Yes · Conditional (tap the row to see) · No';

  @override
  String get wsAdminMemberTitle => 'Member';

  @override
  String get wsAdminRoleSection => 'Role';

  @override
  String get wsAdminChangeRole => 'Change role';

  @override
  String get wsAdminDangerZone => 'Be careful';

  @override
  String get wsAdminKeepNotes => 'The notes they created stay with the team.';

  @override
  String get wsAdminRemoveMember => 'Remove member';

  @override
  String get wsAdminMine => 'Yours';

  @override
  String get wsAdminUndo => 'Undo';

  @override
  String get wsAdminOfflineMember =>
      'You need a connection — changing a role or removing someone changes permissions';

  @override
  String get wsAdminMemberGone => 'This member is no longer in the workspace';

  @override
  String get wsAdminLastOwnerCannot =>
      'The Owner can\'t be removed here. Use “Transfer ownership”.';

  @override
  String get wsAdminYouCannotChangeSelf => 'You can\'t change your own role';

  @override
  String get wsAdminSwitcherTitle => 'Switch workspace';

  @override
  String get wsAdminSwitcherOffline =>
      'Offline — only items loaded earlier can be opened';

  @override
  String get wsAdminSingle =>
      'You\'re in just one place. Create another or join with an invite.';

  @override
  String get wsAdminCreate => 'Create new';

  @override
  String get wsAdminHaveInvite => 'I have an invite';

  @override
  String get wsAdminCurrent => 'Open';

  @override
  String get membersPageTitle => 'Members';

  @override
  String get membersPageBack => 'Back';

  @override
  String get membersPageRolesTooltip => 'Roles and permissions';

  @override
  String get membersPageOfflineBanner =>
      'Offline — this is the last loaded copy and may be out of date';

  @override
  String get membersPageSearchHint => 'Search by name or email';

  @override
  String get membersPageSearchHintName => 'Search by name';

  @override
  String get membersPageAll => 'All';

  @override
  String get membersPagePending => 'Awaiting response';

  @override
  String get membersPageMe => 'You';

  @override
  String get membersPageInvite => 'Invite';

  @override
  String get membersPageNeedNet => 'You need a connection to do this';

  @override
  String get membersPageNoResultTitle => 'No one found';

  @override
  String get membersPageNoResultText =>
      'Try another name or clear the role filter.';

  @override
  String get membersPageAloneTitle => 'It\'s just you so far';

  @override
  String get membersPageAloneSoloText =>
      'This space is just for you. To work with others, use a shared workspace (sign-in required).';

  @override
  String get membersPageAloneText =>
      'Invite teammates to view and edit notes together.';

  @override
  String get membersPageErrorTitle => 'Couldn\'t load members';

  @override
  String get membersPageRetry => 'Try again';

  @override
  String get membersPageLoading => 'Loading members';

  @override
  String get membersPageCancel => 'Cancel';

  @override
  String get membersPageSaveRole => 'Save role';

  @override
  String get membersPageUndo => 'Undo';

  @override
  String get membersPageLockOwner =>
      'Can only be transferred with “Transfer ownership”';

  @override
  String get membersPageLockAdmin => 'Only the Owner can grant Admin';

  @override
  String get membersPageCapView => 'View';

  @override
  String get membersPageCapComment => 'Comment';

  @override
  String get membersPageCapEdit => 'Edit content';

  @override
  String get membersPageCapManage => 'Manage members';

  @override
  String get sheetCancel => 'Cancel';

  @override
  String get sheetClose => 'Close';

  @override
  String get sheetDone => 'Done';

  @override
  String get sheetAssignTitle => 'Assign task';

  @override
  String get sheetAssignTo => 'Assign to';

  @override
  String get sheetAssignNone => 'Unassigned';

  @override
  String get sheetAssignDue => 'Due (shown on the calendar)';

  @override
  String get sheetAssignToday => 'Today';

  @override
  String get sheetAssignTomorrow => 'Tomorrow';

  @override
  String get sheetAssignNextWeek => 'Next week';

  @override
  String get sheetAssignTime => 'Set time';

  @override
  String get sheetRemindTitle => 'Reminder';

  @override
  String get sheetRemindNone => 'No reminder';

  @override
  String get sheetRemindAtDue => 'At due time';

  @override
  String get sheetRemind15 => '15 minutes before';

  @override
  String get sheetRemind60 => '1 hour before';

  @override
  String get sheetRemindNote =>
      'Tasks with a due time appear in the calendar\'s Due tasks. Tasks with only a date remind at 09:00.';

  @override
  String get sheetAssignLocked =>
      'You can only view or comment, so you can\'t change the assignee, due date or status.';

  @override
  String wsAdminRemoveTitle(String name) {
    return 'Remove $name from the workspace?';
  }

  @override
  String wsAdminRemoveText(String name) {
    return '$name will no longer be able to view this workspace. The notes they created stay with the team.';
  }

  @override
  String wsAdminRemoved(String name) {
    return '$name removed';
  }

  @override
  String wsAdminUnread(int n) {
    return '$n unread';
  }

  @override
  String get wsAdminUnreadMore => '99+ unread';

  @override
  String wsAdminRemovedFrom(String name) {
    return 'You were removed from “$name”';
  }

  @override
  String wsAdminRoleOf(String name) {
    return '$name\'s role';
  }

  @override
  String get wsAdminErrForbidden => 'You don\'t have permission to do this';

  @override
  String get wsAdminErrEmptyName => 'Enter a workspace name';

  @override
  String wsAdminErrNameTooLong(int max) {
    return 'The name is longer than $max characters';
  }

  @override
  String get wsAdminErrNotFound => 'This workspace wasn\'t found';

  @override
  String get wsAdminErrRemoved => 'You were removed from this workspace';

  @override
  String get wsAdminErrOwnerMustTransfer =>
      'Transfer ownership to someone else before leaving';

  @override
  String get wsAdminErrOnlyMember =>
      'You\'re the only member. To get rid of this workspace, delete it';

  @override
  String get wsAdminErrNotMember =>
      'You\'re no longer a member of this workspace';

  @override
  String get wsAdminErrNameMismatch =>
      'The name you typed doesn\'t match the workspace name';

  @override
  String get wsAdminErrInvalidTarget =>
      'The recipient must be another member of this workspace';

  @override
  String get wsAdminErrUndoExpired => 'The undo window has passed';

  @override
  String get wsAdminErrPendingDeletion =>
      'This workspace is waiting to be deleted. Undo the deletion first';

  @override
  String get wsAdminErrRecentLogin =>
      'For your security, verify your sign-in again before doing this';

  @override
  String get wsAdminErrLimit => 'You have reached the limit of the free plan';

  @override
  String get errWorkspacePendingDeletion =>
      'This workspace is waiting to be deleted, so members can’t be changed.';

  @override
  String get wsAdminCreateTitle => 'Create a shared workspace';

  @override
  String get wsAdminCreateName => 'Workspace name';

  @override
  String get membersPageNoName => 'No name yet';

  @override
  String membersPageCount(int n) {
    return 'Members · $n';
  }

  @override
  String membersPageRoleFor(String name) {
    return '$name\'s role';
  }

  @override
  String membersPageChangeRoleOf(String name) {
    return 'Change $name\'s role';
  }

  @override
  String membersPageRoleChanged(String name, String role) {
    return 'Changed $name to $role';
  }

  @override
  String membersPageViewerWarn(String name) {
    return 'If they have a note open, $name will switch to read-only but won\'t lose what they typed.';
  }

  @override
  String get membersPageSentNow => 'Sent just now';

  @override
  String membersPageSentMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '1 minute',
    );
    return 'Sent $_temp0 ago';
  }

  @override
  String membersPageSentHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours',
      one: '1 hour',
    );
    return 'Sent $_temp0 ago';
  }

  @override
  String get membersPageSentYesterday => 'Sent yesterday';

  @override
  String membersPageSentDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'Sent $_temp0 ago';
  }

  @override
  String get trashPurge => 'Delete permanently';

  @override
  String get trashCancel => 'Cancel';

  @override
  String get trashUndo => 'Undo';

  @override
  String trashPurgeTitle(String title) {
    return 'Delete “$title” permanently?';
  }

  @override
  String get trashPurgeText => 'This can\'t be undone after deleting.';

  @override
  String trashEmptyConfirmTitle(int n) {
    return 'Empty the trash ($n)?';
  }

  @override
  String get trashEmptyConfirmText =>
      'Every note in the trash will be deleted permanently and cannot be restored.';

  @override
  String get trashErrorTitle => 'Couldn\'t load the trash';

  @override
  String get trashErrorText => 'Try again when you\'re online.';

  @override
  String get trashRetry => 'Try again';

  @override
  String get trashEmptyTitle => 'The trash is empty';

  @override
  String get trashEmptyText =>
      'Notes you delete stay here for 30 days before they are gone for good.';

  @override
  String get trashEmptyAction => 'Back to notes';

  @override
  String get trashEmptyAll => 'Empty trash';

  @override
  String trashEmptyAllCount(int n) {
    return 'Empty trash ($n)';
  }

  @override
  String get trashBack => 'Back';

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashRestoreAll => 'Restore all';

  @override
  String get trashOffline =>
      'Offline — restoring works; deleting permanently needs a connection';

  @override
  String get trashRetention =>
      'Notes here are kept for 30 days and then deleted for good.';

  @override
  String get trashViewOnly =>
      'You can only view: you can read but not restore or delete.';

  @override
  String get trashExpiresTomorrow => 'Expires tomorrow';

  @override
  String trashDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String trashDeletedBy(String name, String when) {
    return '$name deleted · $when';
  }

  @override
  String get trashToday => 'today';

  @override
  String trashDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get trashFolderGone => ' · Old folder (deleted)';

  @override
  String get trashRestore => 'Restore';

  @override
  String trashRestoredMany(int n) {
    return 'Restored $n notes';
  }

  @override
  String trashRestoredOne(String where, String gone) {
    return 'Restored to $where$gone with its version history';
  }

  @override
  String get trashRestoredMain => 'the main list';

  @override
  String get trashRestoredGone => ' (the old folder is gone)';

  @override
  String get searchNoPermTitle => 'You don\'t have permission to search';

  @override
  String get searchNoPermText =>
      'An admin has not allowed your role to search in this workspace.';

  @override
  String get searchErrorTitle => 'Can\'t search right now';

  @override
  String get searchErrorText =>
      'Data saved on this device still works. Try again when you\'re online.';

  @override
  String get searchRetry => 'Try again';

  @override
  String get searchEventsEmptyTitle => 'Search events';

  @override
  String get searchEventsEmptyText =>
      'Type an event name or place to search this workspace’s calendar.';

  @override
  String get searchEventsNoResultText =>
      'Try another keyword or drop the accents. Only events already loaded on this device are searched.';

  @override
  String searchNoResultTitle(String q) {
    return 'No results for “$q”';
  }

  @override
  String get searchEmptyAllTitle => 'No notes yet';

  @override
  String get searchEmptyAllText => 'Try clearing the folder or tag filter.';

  @override
  String get searchNoResultText =>
      'Try another keyword, drop accents or remove some filters.';

  @override
  String get searchAllNotes => 'ALL NOTES';

  @override
  String searchResultCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n RESULTS',
      one: '1 RESULT',
    );
    return '$_temp0';
  }

  @override
  String get searchBack => 'Back';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search notes and events…';

  @override
  String get searchClearQuery => 'Clear search text';

  @override
  String get searchOffline =>
      'Offline — searching the notes and events saved on this device';

  @override
  String get searchTabNotes => 'Notes';

  @override
  String get searchTabEvents => 'Events';

  @override
  String get searchFilterAll => 'All';

  @override
  String get searchFilterCalendar => 'Calendar only';

  @override
  String get searchRecent => 'RECENT SEARCHES';

  @override
  String get searchClearHistory => 'Clear search history';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchTryNow => 'TRY IT';

  @override
  String get searchTry0Query => 'hop nhom';

  @override
  String get searchTry0Hint => 'No accents still finds “Họp nhóm”';

  @override
  String get searchTry1Query => 'họp nhóm';

  @override
  String get searchTry1Hint => 'Accents also match unaccented text';

  @override
  String get searchTry2Query => '議事録';

  @override
  String get searchTry2Hint => 'Japanese: matches part of a string';

  @override
  String get searchTry3Query => 'ke hoach 15/12';

  @override
  String get searchTry3Hint => 'Several words: notes containing all of them';

  @override
  String searchPrivacyScope(String workspace) {
    return 'Only searches notes you can view in $workspace.';
  }

  @override
  String searchRecentRemove(String q) {
    return 'Remove “$q” from search history';
  }

  @override
  String get searchFoldedMatch => ' · accents ignored';

  @override
  String tagsCreated(String name) {
    return 'Created tag #$name';
  }

  @override
  String get tagsPickColor => 'Pick a color';

  @override
  String tagsMerged(String from, String into) {
    return 'Merged #$from into #$into';
  }

  @override
  String tagsDeleted(String name) {
    return 'Deleted tag #$name';
  }

  @override
  String get tagsSaved => 'Tag saved';

  @override
  String get tagsErrorTitle => 'Couldn\'t load tags';

  @override
  String get tagsErrorText => 'Try again when you\'re online.';

  @override
  String get tagsRetry => 'Try again';

  @override
  String get tagsEmptyTitle => 'No tags yet';

  @override
  String get tagsEmptyText =>
      'Type a name in the box above to create your first tag, then attach it to a note.';

  @override
  String get tagsNoMatchTitle => 'No matching tags';

  @override
  String get tagsNoMatchCreate => 'Tap the button above to create a new tag.';

  @override
  String get tagsNoMatchOther => 'Try another keyword.';

  @override
  String get tagsBack => 'Back';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get tagsOffline =>
      'Offline — tag changes will sync when you\'re online';

  @override
  String get tagsSearchHint => 'Search or create a tag…';

  @override
  String tagsCreateTag(String q) {
    return 'Create tag #$q';
  }

  @override
  String get tagsViewOnlyNote =>
      'You can view and filter by tag, but not add or remove tags.';

  @override
  String get tagsViewList => 'List view';

  @override
  String get tagsViewCloud => 'Cloud view';

  @override
  String tagsCountLabel(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return '#$name, $_temp0';
  }

  @override
  String tagsEditLabel(String name) {
    return 'Edit tag #$name';
  }

  @override
  String tagsMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more notes',
      one: '1 more note',
    );
    return '… and $_temp0';
  }

  @override
  String tagsFilterBy(String name) {
    return 'Filter the list by #$name';
  }

  @override
  String get tagsCloudHint =>
      'The more a tag is used, the bigger it is. Tap to filter the list.';

  @override
  String get tagsEditTitle => 'Edit tag';

  @override
  String get tagsNameLabel => 'Tag name';

  @override
  String tagsMergeInto(String from, String into) {
    return 'Merge #$from into #$into';
  }

  @override
  String get tagsColorLabel => 'Color';

  @override
  String tagsColorN(int n) {
    return 'Color $n';
  }

  @override
  String get tagsPreview => 'Preview';

  @override
  String get tagsDeleteTag => 'Delete tag';

  @override
  String get tagsSave => 'Save';

  @override
  String tagsMergeTitle(String from, String into) {
    return 'Merge #$from into #$into?';
  }

  @override
  String tagsMergeText(int count, String from, String into) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return '$_temp0 tagged #$from will move to #$into, then tag #$from is deleted.';
  }

  @override
  String get tagsMergeAction => 'Merge tags';

  @override
  String get tagsCancel => 'Cancel';

  @override
  String tagsDeleteTitle(String name) {
    return 'Delete tag #$name?';
  }

  @override
  String tagsDeleteText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return 'The tag will be removed from $_temp0. The notes themselves stay intact.';
  }

  @override
  String foldersCreated(String name) {
    return 'Created folder “$name”';
  }

  @override
  String get foldersSaved => 'Folder saved';

  @override
  String get foldersAtTop => 'Already at the top';

  @override
  String get foldersAtBottom => 'Already at the bottom';

  @override
  String get foldersReordered => 'Folder order changed';

  @override
  String get foldersUndo => 'Undo';

  @override
  String foldersDeleted(String name) {
    return 'Deleted folder “$name”';
  }

  @override
  String get foldersErrorTitle => 'Couldn\'t load folders';

  @override
  String get foldersErrorText => 'Try again when you\'re online.';

  @override
  String get foldersRetry => 'Try again';

  @override
  String get foldersSectionDefault => 'Default';

  @override
  String get foldersAllNotes => 'All notes';

  @override
  String get foldersNoFolder => 'No folder';

  @override
  String get foldersSectionWorkspace => 'Workspace folders';

  @override
  String get foldersEmptyTitle => 'No folders yet';

  @override
  String get foldersEmptyText =>
      'Group notes by topic or client so the whole team can find them.';

  @override
  String get foldersEmptyTextSolo =>
      'Group notes by topic or client so they are easy to find.';

  @override
  String get foldersCreateFirst => 'Create your first folder';

  @override
  String get foldersEmptyViewOnly =>
      'You can only view, so you can\'t create folders yet.';

  @override
  String get foldersReorderHint =>
      'Press and drag the handle at the end of a row to reorder.';

  @override
  String get foldersPermNote =>
      'One folder level. Folders have no permissions of their own: access follows your role in the workspace.';

  @override
  String get foldersBack => 'Back';

  @override
  String get foldersTitle => 'Folders';

  @override
  String get foldersCreateLabel => 'Create folder';

  @override
  String get foldersOffline =>
      'Offline — folder changes will sync when you\'re online';

  @override
  String get foldersViewOnlyNote => 'You can only view folders.';

  @override
  String foldersNoteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return '$_temp0';
  }

  @override
  String foldersActionsLabel(String name) {
    return 'Folder actions for $name';
  }

  @override
  String get foldersActRename => 'Rename and recolor';

  @override
  String get foldersActUp => 'Move up';

  @override
  String get foldersActDown => 'Move down';

  @override
  String get foldersActDelete => 'Delete folder';

  @override
  String get foldersFormNew => 'New folder';

  @override
  String get foldersFormEdit => 'Edit folder';

  @override
  String get foldersNameLabel => 'Folder name';

  @override
  String get foldersNameHint => 'e.g. Japanese clients';

  @override
  String get foldersColorLabel => 'Color';

  @override
  String foldersColorN(int n) {
    return 'Color $n';
  }

  @override
  String get foldersCancel => 'Cancel';

  @override
  String get foldersSave => 'Save';

  @override
  String foldersDeleteTitle(String name) {
    return 'Delete folder “$name”?';
  }

  @override
  String foldersDeleteText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return 'The folder has $_temp0. What do you want to do with the notes inside?';
  }

  @override
  String get foldersOptMoveOut => 'Move out';

  @override
  String get foldersOptMoveOutSub => 'The notes stay, under “No folder”.';

  @override
  String get foldersOptTrash => 'Move to trash';

  @override
  String get foldersOptTrashSub => 'Kept for 30 days, then deleted for good.';

  @override
  String get seriesTitle => 'Meetings';

  @override
  String get seriesMeetTitle => 'Meetings in the series';

  @override
  String get seriesBack => 'Back';

  @override
  String get seriesOfflineBanner =>
      'Offline — you can still create a note for one meeting; it will sync later';

  @override
  String get seriesLoadError => 'Couldn\'t load the meeting series';

  @override
  String get seriesRetry => 'Try again';

  @override
  String get seriesEmpty => 'This series has no meetings yet';

  @override
  String get seriesNotInEvent => 'This note doesn\'t belong to any event';

  @override
  String get seriesRule => 'One note per meeting';

  @override
  String get seriesRuleText =>
      'Unfinished tasks from the previous meeting are carried over when you create the note for the next one.';

  @override
  String get seriesHeld => 'Held';

  @override
  String get seriesUpcoming => 'Upcoming';

  @override
  String get seriesLive => 'In progress';

  @override
  String get seriesThisNote => 'This note';

  @override
  String get seriesOpenNote => 'Open note';

  @override
  String get seriesCreateNote => 'Create note';

  @override
  String get seriesPrepareNote => 'Prepare the meeting sheet';

  @override
  String get seriesNoNote => 'No note yet';

  @override
  String get seriesCreating => 'Creating…';

  @override
  String get seriesCreateFailed =>
      'Couldn\'t create the note. Try again later.';

  @override
  String get seriesAllDay => 'All day';

  @override
  String get seriesPrevTitle => 'Compared with the previous meeting';

  @override
  String get seriesPrevBack => 'Back to note';

  @override
  String get seriesTabThis => 'This time';

  @override
  String get seriesTabPrev => 'Last time';

  @override
  String get seriesPrevNoOccurrence =>
      'This note isn\'t tied to a specific meeting, so there\'s no previous one to compare.';

  @override
  String get seriesPrevNone => 'No note from the previous meeting';

  @override
  String get seriesPrevNoneText =>
      'When the previous meeting has a note, you\'ll see it here and can carry over unfinished tasks.';

  @override
  String get seriesPrevOffline =>
      'You need a connection to load the previous note';

  @override
  String get seriesPrevOfflineText =>
      'The previous note isn\'t on this device. Connect and try again.';

  @override
  String get seriesPrevError => 'Couldn\'t open the previous note';

  @override
  String get seriesPrevEmptyNote => 'This note is empty';

  @override
  String get seriesCarryNothing => 'No unfinished tasks to carry over';

  @override
  String get seriesViewOnly =>
      'You can only view, so you can\'t carry tasks over yet.';

  @override
  String get seriesAllSeries => 'Meetings';

  @override
  String get seriesDeletedTitle =>
      'The event was deleted — the note is still here';

  @override
  String get seriesDeletedText =>
      'This note isn\'t lost. Attach it to another event or keep it as a standalone note.';

  @override
  String get seriesAttach => 'Attach to another event';

  @override
  String get seriesKeep => 'Keep as a standalone note';

  @override
  String get seriesDeletedViewOnly =>
      'You can only view, so you can\'t reattach or change the note yet.';

  @override
  String get seriesPickTitle => 'Choose an event';

  @override
  String get seriesPickNoMatch => 'No event matches that name.';

  @override
  String get seriesPickSearch => 'Search by event name';

  @override
  String get seriesPickEmpty => 'There are no events without a note.';

  @override
  String get seriesKept => 'Turned into a standalone note';

  @override
  String get seriesAttached => 'Note attached to the event';

  @override
  String get seriesActionFailed => 'Couldn\'t do that. Try again later.';

  @override
  String get notifFlowClose => 'Close';

  @override
  String get notifFlowPrimerTitle => 'So you don\'t miss a meeting';

  @override
  String notifFlowPrimerLead(String app) {
    return '$app only notifies you when something really needs you: event reminders, tasks assigned to you and comments that mention you. You can turn it off any time.';
  }

  @override
  String get notifFlowPrimerBadge1 => 'Only 3 kinds';

  @override
  String get notifFlowPrimerBadge2 => 'No ads';

  @override
  String get notifFlowPrimerBadge3 => 'Turn off each kind';

  @override
  String get notifFlowPrimerFoot =>
      'Declining is fine too — every feature still works, and you can turn it on later in Settings.';

  @override
  String get notifFlowPrimerYes => 'Turn on notifications';

  @override
  String get notifFlowPrimerLater => 'Later';

  @override
  String get notifFlowDeniedTitle => 'Notifications are off';

  @override
  String get notifFlowDeniedSub => 'Turn back on in 3 steps';

  @override
  String get notifFlowDeniedLead =>
      'You can still use every feature. Reminders are still recorded in the app; the device just won\'t push them to the screen.';

  @override
  String get notifFlowDeniedStep1 => 'Open the device\'s Settings';

  @override
  String notifFlowDeniedStep2(String app) {
    return 'Choose $app › Notifications';
  }

  @override
  String get notifFlowDeniedStep3 => 'Turn on \"Allow Notifications\"';

  @override
  String get notifFlowDeniedNote =>
      'Item names may differ slightly depending on the OS version.';

  @override
  String get notifFlowDeniedOpen => 'Open Settings';

  @override
  String get notifFlowDeniedStillOff =>
      'Notifications are still off. Turn them on, then come back to the app.';

  @override
  String get notifFlowPreviewHint =>
      'Tap a row to preview how the notification looks';

  @override
  String get notifFlowPreviewEvent => 'Event reminder';

  @override
  String get notifFlowPreviewTask => 'Assigned task';

  @override
  String get notifFlowPreviewComment => 'New comment';

  @override
  String get notifFlowPreviewEventTitle =>
      'Product weekly starts in 10 minutes';

  @override
  String get notifFlowPreviewEventBody => 'Hanoi room · 09:00';

  @override
  String get notifFlowPreviewTaskTitle =>
      'Linh assigned you: Send the quote to Kuma';

  @override
  String get notifFlowPreviewTaskBody => 'Due Friday';

  @override
  String get notifFlowPreviewCommentTitle =>
      'Minh mentioned you in \"Budget meeting\"';

  @override
  String get notifFlowPreviewCommentBody =>
      '\"Could you check the ad spend section?\"';

  @override
  String notifFlowPreviewApp(String app) {
    return '$app · now';
  }

  @override
  String notifFlowOsTitle(String app) {
    return '\"$app\" Would Like to Send You Notifications';
  }

  @override
  String get notifFlowOsBody =>
      'Notifications may include alerts, sounds and icon badges. You can adjust these in Settings.';

  @override
  String get notifFlowOsAllow => 'Allow';

  @override
  String get notifFlowOsDeny => 'Don\'t Allow';

  @override
  String get notifFlowOsNote =>
      'This is a simulated OS dialog — the real one is shown by the device and the app can\'t change its text.';

  @override
  String get connectivityOfflineBanner =>
      'Offline — changes will sync when you\'re online';

  @override
  String get connectivityUpdatingBanner => 'Back online — updating…';

  @override
  String get connectivityDetails => 'Details';

  @override
  String get connectivityNeedText =>
      'You\'re offline, so this action wasn\'t carried out and wasn\'t recorded. Connect and try again.';

  @override
  String get connectivityUnderstood => 'Got it';

  @override
  String get connectivityRetry => 'Try again';

  @override
  String get connectivityNoDataTitle =>
      'Nothing on this device yet, a connection is needed';

  @override
  String get connectivityNoDataText =>
      'This part has never been downloaded to the device. An empty page here doesn\'t mean there\'s nothing.';

  @override
  String get connectivityNoDataAction => 'Try when you\'re online';

  @override
  String get connectivityFirstLaunchTitle =>
      'First launch: no data on this device yet';

  @override
  String get connectivityFirstLaunchCaption =>
      'Loading data for the first time…';

  @override
  String get loadPhaseUpdating => 'Updating data…';

  @override
  String get loadPhaseCachedOffline => 'Showing data saved on this device';

  @override
  String get loadPhaseDone => 'Finished loading';

  @override
  String get connectivityFirstLaunchText =>
      'It needs to download once. Next time, saved data shows right away and the network updates it later.';

  @override
  String get connectivityHelpTitle => 'Needs a connection?';

  @override
  String get connectivityHelpIntro =>
      'Tap each row to see what the app says. Actions that need a connection are not recorded as done.';

  @override
  String get connectivityHelpOnline => 'Online — everything works normally';

  @override
  String get connectivityHelpOffline => 'Offline — try the actions';

  @override
  String get connectivityNeedNet => 'Needs a connection';

  @override
  String get connectivityDoNow => 'Works right away, syncs later';

  @override
  String get connectivityBadgeNeed => 'Needs a connection';

  @override
  String get connectivityBadgeNow => 'Immediate';

  @override
  String get connectivityPermFirst =>
      'If you lack permission, the app tells you about permission first, not the connection.';

  @override
  String get connectivityResultNow =>
      'Works right away. The change is saved on the device and syncs when you\'re online.';

  @override
  String get connectivityResultOnline =>
      'You\'re online, so this action works normally.';

  @override
  String get wsDangerBack => 'Back';

  @override
  String get wsDangerOffline =>
      'You need a connection — nothing has changed, everything stays as it was.';

  @override
  String get wsDangerForbidden => 'Only the Owner can use this.';

  @override
  String get wsDangerTransferTitle => 'Transfer ownership';

  @override
  String get wsDangerTransferLead =>
      'Choose the member who becomes the new Owner. You will become an Admin.';

  @override
  String get wsDangerTransferEmpty => 'No other members yet';

  @override
  String get wsDangerTransferEmptyText =>
      'Invite someone to the workspace before transferring ownership.';

  @override
  String get wsDangerInviteCta => 'Invite a member';

  @override
  String get wsDangerConfirmTitle => 'Confirm the transfer';

  @override
  String get wsDangerChangesHead => 'What will change';

  @override
  String get wsDangerYouBecomeAdmin => 'You become an Admin';

  @override
  String get wsDangerIrreversible =>
      'After transferring, you can\'t take it back yourself. Only the Owner can transfer ownership again.';

  @override
  String get wsDangerHold => 'Hold to transfer';

  @override
  String get wsDangerHolding => 'Keep holding…';

  @override
  String get wsDangerHoldHint =>
      'Hold for about 1.5 seconds (or hold the Enter key). Releasing early cancels.';

  @override
  String get wsDangerPickOther => 'Choose someone else';

  @override
  String get wsDangerToSettings => 'Back to settings';

  @override
  String get wsDangerInvalidTarget =>
      'This person is no longer another member of the workspace. Please choose someone else.';

  @override
  String get wsDangerDeleteTitle => 'Delete workspace';

  @override
  String get wsDangerWhatHappens => 'What will happen';

  @override
  String get wsDangerJustLeave => 'Just want to leave?';

  @override
  String get wsDangerJustLeaveText =>
      'Transfer ownership so the team keeps its data.';

  @override
  String get wsDangerTransferCta => 'Transfer ownership';

  @override
  String get wsDangerTypeName => 'Type the exact name to confirm';

  @override
  String get wsDangerTypeNameHint => 'Case-sensitive.';

  @override
  String get wsDangerDeleteForever => 'Delete workspace';

  @override
  String get wsDangerDeleteHold => 'Hold to delete workspace';

  @override
  String wsDangerConfirmDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get wsDangerConfirmDeleteText =>
      'The workspace will be deleted. You have 7 days to undo.';

  @override
  String get wsDangerUndo => 'Undo';

  @override
  String get wsDangerSwitchOther => 'Choose another workspace';

  @override
  String get wsDangerUndone => 'Undone. The workspace is intact.';

  @override
  String get wsDangerLeaveTitle => 'Leave workspace';

  @override
  String get wsDangerBlockedTitle => 'The Owner can\'t leave just yet';

  @override
  String get wsDangerBlockedTransfer => 'Transfer ownership to another member';

  @override
  String get wsDangerBlockedTransferSub =>
      'Recommended — the team keeps its data; you become an Admin and then leave.';

  @override
  String get wsDangerBlockedDelete => 'Delete workspace';

  @override
  String get wsDangerBlockedDeleteSub =>
      'All notes, calendar and members are deleted.';

  @override
  String get wsDangerBlockedOnly =>
      'You\'re the only member, so you can only delete this workspace.';

  @override
  String get wsDangerWhenLeave => 'When you leave';

  @override
  String get wsDangerWipeLocal => 'Delete data downloaded to this device';

  @override
  String get wsDangerWipeLocalSub => 'Unsynced changes will be lost too.';

  @override
  String get wsDangerUnderstand => 'I understand and want to leave';

  @override
  String get wsDangerStay => 'Stay';

  @override
  String get wsDangerLeave => 'Leave';

  @override
  String get wsDangerLeft => 'You left the workspace';

  @override
  String get wsDangerNotMember =>
      'You\'re no longer a member of this workspace.';

  @override
  String seriesSummary(int held, int upcoming) {
    return '$held held · $upcoming upcoming';
  }

  @override
  String seriesOrdinal(int n) {
    return 'Meeting $n';
  }

  @override
  String seriesCarry(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n unfinished tasks',
      one: '1 unfinished task',
    );
    return 'Carry $_temp0 to this meeting';
  }

  @override
  String seriesCarried(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tasks',
      one: '1 task',
    );
    return 'Carried $_temp0 over to this meeting';
  }

  @override
  String connectivityNeedTitle(String verb) {
    return 'You need a connection to $verb';
  }

  @override
  String connectivityNeedRole(String role) {
    return '$role permission or higher is required';
  }

  @override
  String wsDangerBecomesOwner(String name) {
    return '$name becomes the Owner';
  }

  @override
  String wsDangerTransferred(String name) {
    return 'Ownership transferred to $name';
  }

  @override
  String wsDangerMembersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String wsDangerDeletedTitle(String name) {
    return 'Deleted “$name”';
  }

  @override
  String wsDangerUndoLeft(String label) {
    return 'You can undo within: $label.';
  }

  @override
  String wsDangerLeaveHead(String name) {
    return 'Leave “$name”?';
  }

  @override
  String get wsDangerDeleteEffect1 =>
      'All notes, calendar and members are deleted according to the data retention policy.';

  @override
  String get wsDangerDeleteEffect2 =>
      'Other members will be notified; this item disappears from their list.';

  @override
  String get wsDangerDeleteEffect3 =>
      'You can still undo within 7 days of deleting.';

  @override
  String get wsDangerLeaveEffect1Title => 'You no longer see the team\'s data';

  @override
  String get wsDangerLeaveEffect1Text => 'This item disappears from your list.';

  @override
  String get wsDangerLeaveEffect2Title => 'Notes you wrote stay';

  @override
  String get wsDangerLeaveEffect2Text =>
      'The team can still read and edit them.';

  @override
  String get wsDangerLeaveEffect3Title =>
      'To come back you must be invited again';

  @override
  String get wsDangerLeaveEffect3Text =>
      'Old invite links no longer work for you.';

  @override
  String get offlineActWsCreateLabel => 'Create a workspace';

  @override
  String get offlineActWsCreateVerb => 'create a workspace';

  @override
  String get offlineActWsDeleteLabel => 'Delete a workspace';

  @override
  String get offlineActWsDeleteVerb => 'delete a workspace';

  @override
  String get offlineActInviteLabel => 'Invite a member';

  @override
  String get offlineActInviteVerb => 'invite a member';

  @override
  String get offlineActInviteLinkLabel => 'Create or revoke an invite link';

  @override
  String get offlineActInviteLinkVerb => 'create or revoke an invite link';

  @override
  String get offlineActSearchRemoteLabel => 'Search data not yet downloaded';

  @override
  String get offlineActSearchRemoteVerb => 'search data not yet downloaded';

  @override
  String get offlineActGcalLabel => 'Connect Google Calendar';

  @override
  String get offlineActGcalVerb => 'connect Google Calendar';

  @override
  String get offlineActDeleteAccountLabel => 'Delete account';

  @override
  String get offlineActDeleteAccountVerb => 'delete your account';

  @override
  String get offlineActReadLabel => 'Read downloaded notes and calendar';

  @override
  String get offlineActReadVerb => 'read downloaded notes and calendar';

  @override
  String get offlineActEditLabel => 'Edit notes';

  @override
  String get offlineActEditVerb => 'edit notes';

  @override
  String get offlineActEventLabel => 'Create and edit events';

  @override
  String get offlineActEventVerb => 'create and edit events';

  @override
  String get offlineActCommentLabel => 'Add comments';

  @override
  String get offlineActCommentVerb => 'add comments';

  @override
  String get offlineActTrashRestoreLabel => 'Restore from Trash';

  @override
  String get offlineActTrashRestoreVerb => 'restore from Trash';

  @override
  String get privacyBack => 'Back';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyLead =>
      'Your data belongs to you. Choose what the app sends, and review the policy and the intro.';

  @override
  String get privacyUsage => 'Share usage data';

  @override
  String get privacyUsageSub => 'Review or withdraw your consent any time';

  @override
  String get privacyCrash => 'Crash reports without content';

  @override
  String get privacyCrashSub => 'See what a crash report contains';

  @override
  String get privacyLegal => 'Privacy policy and terms';

  @override
  String get privacyIntro => 'Review the intro';

  @override
  String get privacyIntroSub => '3 short intro screens';

  @override
  String get privacyFeatures => 'Features temporarily off';

  @override
  String get privacyCrashTitle => 'Crash reports';

  @override
  String get privacyCrashHead => 'Report crashes';

  @override
  String get privacyCrashLead =>
      'When the app closes unexpectedly, a technical crash report can be sent so we can fix it. Note content is never part of it.';

  @override
  String get privacyCrashNotConsented =>
      'You haven\'t agreed to share data, so crash reports are only kept on the device and not sent.';

  @override
  String get privacyCrashWillSend =>
      'Crash reports will be sent when you\'re online.';

  @override
  String get privacyCrashKilled =>
      'The operator has paused receiving crash reports. Reports are only kept on the device.';

  @override
  String get privacySendsHead => 'What is sent';

  @override
  String get privacyNeverHead => 'What is never sent';

  @override
  String get privacyFilterHead => 'See the filter at work';

  @override
  String get privacyRunFilter => 'Run the filter';

  @override
  String get privacyReset => 'Reset';

  @override
  String get privacyBeforeHead => 'Raw error (never leaves the device)';

  @override
  String get privacyAfterHead => 'Crash report after filtering';

  @override
  String get privacySampleMessage =>
      'Couldn\'t save \"Q1 budget meeting\" for quan@example.com, token=eyJhbGciOiJIUzI1NiJ9.abc.def';

  @override
  String get privacySampleStack =>
      '#0      NoteRepo.save (package:best_note/data/note_repo.dart:42:7)\n#1      EditorState.onSave (package:best_note/features/editor/editor_page.dart:118:5)';

  @override
  String get privacyMineHead => 'Your crash reports';

  @override
  String get privacyNone => 'No crash reports on this device.';

  @override
  String get privacyViewSample => 'See a crash report';

  @override
  String get privacyClear => 'Delete crash reports on this device';

  @override
  String get privacyClose => 'Close';

  @override
  String get privacyOpenUsage => 'Share usage data';

  @override
  String get privacyCrashFoot =>
      'Offline: crash reports are kept on the device (with a size limit) and sent when you\'re online, if you\'ve agreed.';

  @override
  String get privacyFeaturesTitle => 'App features';

  @override
  String get privacyAllOn => 'All features are on';

  @override
  String get privacyAllOnText =>
      'No feature is currently paused by the operator.';

  @override
  String get privacySomeOff => 'Features temporarily off';

  @override
  String get privacyOffText =>
      'The operator has paused these features. They turn back on automatically once the issue is fixed.';

  @override
  String get privacyWorking => 'Still working normally';

  @override
  String get privacySyncSafe =>
      'Your data and changes waiting to be sent are safe on the device. They are sent when the feature turns back on.';

  @override
  String get privacyRecheck => 'Check again';

  @override
  String get privacyNeedNet => 'You need a connection to check again.';

  @override
  String get privacyCheckFailed =>
      'Couldn\'t check. The current state is unchanged.';

  @override
  String get appLockFailed => 'Authentication failed. Please try again.';

  @override
  String get appLockTooMany =>
      'Too many wrong attempts. Wait a moment and try again.';

  @override
  String get appLockUnavailable =>
      'This device has no screen lock or biometrics turned on.';

  @override
  String get appLockLockedTitle => 'The app is locked';

  @override
  String get appLockLockedSub => 'Authenticate to keep viewing your notes.';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get appLockAuthenticating => 'Authenticating…';

  @override
  String get featureOffText =>
      'The operator has paused this feature. The workspace\'s calendar and notes keep working normally.';

  @override
  String get featureOffRecheck => 'Check again';

  @override
  String get featureOffDetails => 'See features that are off';

  @override
  String get featureOffNeedNet => 'You need a connection to check again.';

  @override
  String get featureOffFailed =>
      'Couldn\'t check. The current state is unchanged.';

  @override
  String get privacyStatusNone =>
      'You haven\'t chosen yet. The app hasn\'t sent any usage data.';

  @override
  String get privacyStatusPolicyChanged =>
      'The policy has changed. Please review your choice.';

  @override
  String get privacyStatusOff =>
      'Not sharing usage data. The app sends nothing.';

  @override
  String get privacyStatusBoth =>
      'Sharing anonymous usage data and crash reports.';

  @override
  String get privacyStatusUsageOnly =>
      'Sharing anonymous usage data. Crash reports are off.';

  @override
  String privacyFeaturesSub(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n features are',
      one: '1 feature is',
    );
    return '$_temp0 turned off remotely';
  }

  @override
  String privacyCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n crash reports',
      one: '1 crash report',
    );
    return '$_temp0 on this device';
  }

  @override
  String get privacyFeatureGcal => 'Google Calendar';

  @override
  String get privacyFeatureSync => 'Sync';

  @override
  String get privacyFeatureNotes => 'Notes';

  @override
  String get privacyFeatureCalendar => 'Workspace calendar';

  @override
  String get privacySends1 => 'App version, operating system, device model';

  @override
  String get privacySends2 => 'Error trace: function names and lines of code';

  @override
  String get privacySends3 => 'When it happened, an anonymous device ID';

  @override
  String get privacyNever1 => 'Note content, titles, comments';

  @override
  String get privacyNever2 => 'Email, name, sign-in token';

  @override
  String featureOffTitle(String name) {
    return '$name is temporarily off';
  }

  @override
  String get logoutDoneTitle => 'Signed out';

  @override
  String get logoutDoneText =>
      'Your account\'s data stays on this device; sign in again to keep using it.';

  @override
  String get logoutCleanText =>
      'All changes are synced. Your account\'s data stays on this device; sign in again to see it.';

  @override
  String get logoutDirtyText =>
      'Some changes have not reached the server. Signing out does not delete them, but they stay only on this device until they are sent.';

  @override
  String get logoutTitle => 'Sign out of this device?';

  @override
  String logoutUnsynced(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n unsynced changes',
      one: '1 unsynced change',
    );
    return '$_temp0';
  }

  @override
  String get logoutAck =>
      'I understand unsent changes stay on this device and will be sent when I sign in again';

  @override
  String get logoutSyncing => 'Syncing…';

  @override
  String get logoutSyncAndOut => 'Sync, then sign out';

  @override
  String get logoutSignOut => 'Sign out';

  @override
  String get logoutLocalText =>
      'You are using this device only. Signing out does not delete data on this device.';

  @override
  String get logoutOffText =>
      'Sync is off, so your data only lives on this device. Signing out deletes nothing; sign in again to see it.';

  @override
  String get logoutSyncFailed =>
      'Sync did not finish. You are still signed in: check the network and try again, or open the Sync center.';

  @override
  String logoutNeedsReview(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n changes were rejected or in conflict; review them in the Sync center',
      one: '1 change was rejected or in conflict; review it in the Sync center',
    );
    return '$_temp0';
  }

  @override
  String logoutKeepOut(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sign out, keep $n changes on this device',
      one: 'Sign out, keep 1 change on this device',
    );
    return '$_temp0';
  }

  @override
  String get settingsSyncDisabled => 'Sync is off';

  @override
  String get settingsSyncLocalOnly => 'This device only';

  @override
  String get logoutCancel => 'Cancel';

  @override
  String get skeletonCaption => 'Showing the data saved on this device…';

  @override
  String get skeletonLoadingNotes => 'Loading notes';

  @override
  String get commentsTitle => 'Comments';

  @override
  String get commentsBack => 'Back to note';

  @override
  String get commentsBackToList => 'Back to the comment list';

  @override
  String get commentsRetry => 'Try again';

  @override
  String get commentsOffline =>
      'Offline — comments are kept on the device and sent when you\'re online';

  @override
  String get commentsUnavailableTitle =>
      'Comments aren\'t available in this version';

  @override
  String get commentsUnavailableText =>
      'Your notes work as usual. Comments are only available in shared workspaces for now; personal workspaces and locked notes are not supported yet.';

  @override
  String get commentsLoadError => 'Couldn\'t load comments';

  @override
  String get commentsLoadErrorText => 'Check your connection and try again.';

  @override
  String get commentsNoAccessTitle => 'No access';

  @override
  String get commentsNoAccessText =>
      'You don\'t have permission to view this note, so its comments aren\'t shown.';

  @override
  String get commentsToNotes => 'Back to notes';

  @override
  String get commentsFilterAll => 'All';

  @override
  String get commentsFilterMine => 'Written by me';

  @override
  String get commentsFilterMentions => '@ Mentions me';

  @override
  String get commentsFilterOrphan => 'Orphaned';

  @override
  String commentsCountOpen(int n) {
    return 'Open · $n';
  }

  @override
  String commentsCountResolved(int n) {
    return 'Resolved · $n';
  }

  @override
  String commentsMeta(int n, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n comments',
      one: '1 comment',
    );
    return '$_temp0 · $when';
  }

  @override
  String get commentsEmptyScope => 'No threads match this filter.';

  @override
  String get commentsOrphanBadge => 'Orphaned';

  @override
  String get commentsEmptyTitle => 'No comments yet';

  @override
  String get commentsEmptyText =>
      'Add a comment to a paragraph to give feedback right where it matters.';

  @override
  String get commentsEmptyResolved => 'No resolved comments yet.';

  @override
  String get commentsOrphans => 'Comments on deleted paragraphs';

  @override
  String get commentsOrphansHint =>
      'The original paragraph was deleted but the comments aren\'t lost: you can still read, reply and resolve them.';

  @override
  String get commentsNewComment => 'Add comment';

  @override
  String get commentsViewerHint =>
      'You can only view comments. Commenters and above can add and reply.';

  @override
  String get commentsResolvedBadge => 'Resolved';

  @override
  String get commentsDeletedComment => 'Comment deleted';

  @override
  String get commentsUnknownAuthor => 'Former member';

  @override
  String get commentsMe => 'You';

  @override
  String get commentsEdited => 'edited';

  @override
  String get commentsNewTitle => 'Add comment';

  @override
  String get commentsPickBlock => 'Choose a paragraph to comment on';

  @override
  String get commentsChangeBlock => 'Attach to another paragraph';

  @override
  String get commentsNoBlocks => 'The note has no paragraph to comment on yet.';

  @override
  String get commentsEmptyBlock => '(empty paragraph)';

  @override
  String get commentsBodyHint => 'Write a comment…';

  @override
  String get commentsSend => 'Send comment';

  @override
  String get commentsSending => 'Sending…';

  @override
  String get commentsInvalid => 'Please write the comment text.';

  @override
  String get commentsFailed => 'Couldn\'t send. Try again later.';

  @override
  String get commentsForbidden => 'You don\'t have permission to comment.';

  @override
  String get commentsThreadTitle => 'Comments';

  @override
  String get commentsThreadNotFound => 'Comment thread not found';

  @override
  String get commentsThreadNotFoundText =>
      'This thread is no longer in the note.';

  @override
  String get commentsOrphanBanner =>
      'The original paragraph was deleted — the comment is still here';

  @override
  String get commentsAttach => 'Attach to another paragraph';

  @override
  String get commentsResolve => 'Mark as resolved';

  @override
  String get commentsReopen => 'Reopen';

  @override
  String get commentsReply => 'Send reply';

  @override
  String get commentsReplyHint => 'Reply…';

  @override
  String get commentsEdit => 'Edit';

  @override
  String get commentsDelete => 'Delete';

  @override
  String get commentsSave => 'Save';

  @override
  String get commentsCancel => 'Cancel';

  @override
  String get commentsEditTitle => 'Edit comment';

  @override
  String get commentsDeleteTitle => 'Delete this comment?';

  @override
  String get commentsDeleteText =>
      'The comment is replaced with \"Comment deleted\"; other replies stay.';

  @override
  String get attachmentTitle => 'Attachments';

  @override
  String get attachmentBack => 'Back';

  @override
  String get attachmentAdd => 'Add file';

  @override
  String get attachmentOffline =>
      'Offline — new files are queued and upload automatically when you\'re online';

  @override
  String get attachmentLimits =>
      'Up to 25 MB per file · PDF, Word, Excel, PowerPoint, images, text.';

  @override
  String get attachmentViewOnly =>
      'You can only view: you can open files but not add or remove them.';

  @override
  String get attachmentEmptyTitle => 'No attachments yet';

  @override
  String get attachmentEmptyText =>
      'Attach PDF, Word, Excel, images… so the whole team can see them (up to 25 MB per file).';

  @override
  String get attachmentEmptyTextSolo =>
      'Attach PDF, Word, Excel, images… (up to 25 MB per file).';

  @override
  String get attachmentEmptyViewOnly => 'This note has no attachments yet.';

  @override
  String get attachmentErrorTitle => 'Couldn\'t load attachments';

  @override
  String get attachmentRetry => 'Try again';

  @override
  String get attachmentWaiting => 'Waiting for a connection to upload';

  @override
  String get attachmentFailed => 'Upload failed — the note is not affected';

  @override
  String get attachmentPickerUnavailable =>
      'Picking files isn\'t available in this version.';

  @override
  String get attachmentPermDenied =>
      'File access isn\'t allowed yet. Allow it in your device Settings and try again.';

  @override
  String get imageCameraUnsupported =>
      'Taking a photo isn\'t available in this version yet. Pick a photo from your library instead.';

  @override
  String get attachmentNoteFallback => 'Note';

  @override
  String get imageTitle => 'Images in the note';

  @override
  String get imageLibrary => 'Library';

  @override
  String get imageCamera => 'Take photo';

  @override
  String get imageOffline =>
      'Offline — the image shows on your device; others see it after it uploads';

  @override
  String get imageHint =>
      'Tap an image for full screen · double-tap or pinch to zoom.';

  @override
  String get imageViewOnly =>
      'You can only view: you can see images but not add or delete them.';

  @override
  String get imageEmptyTitle => 'No images yet';

  @override
  String get imageEmptyText =>
      'Add an image from the library or take a new photo so the whole team can see it (up to 25 MB per image).';

  @override
  String get imageEmptyTextSolo =>
      'Add an image from the library or take a new photo (up to 25 MB per image).';

  @override
  String get imageEmptyViewOnly => 'This note has no images yet.';

  @override
  String get imageErrorTitle => 'Couldn\'t load images';

  @override
  String get imagePermTitle => 'Camera and photos access needed';

  @override
  String imagePermText(String app) {
    return '$app only uses the camera and library when you insert an image into a note. Nothing is uploaded unless you insert it. Turn on access in system Settings, then come back — your note is untouched.';
  }

  @override
  String get imageLater => 'Later';

  @override
  String get imageHowToEnable => 'How to turn on';

  @override
  String get imageSettingsHint =>
      'Please turn on camera and photos access in system Settings.';

  @override
  String get imagePickerUnavailable =>
      'Picking images isn\'t available in this version.';

  @override
  String get imageDeleted => 'Image removed from the note';

  @override
  String get imageClose => 'Close';

  @override
  String get imagePrev => 'Previous image';

  @override
  String get imageNext => 'Next image';

  @override
  String get imageZoomIn => 'Zoom in';

  @override
  String get imageZoomOut => 'Zoom out';

  @override
  String get imageDelete => 'Remove image from the note';

  @override
  String get commentsRepliesNone => 'No replies yet';

  @override
  String commentsReplies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n replies',
      one: '1 reply',
    );
    return '$_temp0';
  }

  @override
  String commentsResolvedBy(String name) {
    return 'Resolved by $name';
  }

  @override
  String get attachmentCountNone => 'No files';

  @override
  String attachmentCount(int n, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n files',
      one: '1 file',
    );
    return '$_temp0 · $size';
  }

  @override
  String attachmentRemoveLabel(String name) {
    return 'Remove file $name';
  }

  @override
  String attachmentRetryLabel(String name) {
    return 'Retry uploading $name';
  }

  @override
  String attachmentProblemTooLarge(String name) {
    return 'The file “$name” is too large: up to 25 MB per file.';
  }

  @override
  String attachmentProblemTypeNotAllowed(String name) {
    return 'The type of “$name” isn\'t supported yet. Choose PDF, Word, Excel, PowerPoint, an image or text.';
  }

  @override
  String attachmentProblemEmpty(String name) {
    return 'The file “$name” is empty (0 bytes).';
  }

  @override
  String get attachmentProblemBadName =>
      'The file name isn\'t valid. Rename it and try again.';

  @override
  String imageCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n images',
      one: '1 image',
    );
    return '$_temp0';
  }

  @override
  String imageOpen(String name) {
    return 'View image $name';
  }

  @override
  String imageNotImage(String name) {
    return 'Only images can be added here: “$name” isn\'t an image.';
  }

  @override
  String get attachmentActionFailed => 'Couldn\'t do that. Try again later.';

  @override
  String get imageDeleteFailed =>
      'Couldn\'t remove the image. Try again later.';

  @override
  String get authChooseSignedIn => 'Signed in';

  @override
  String get authChooseSignedInTrial =>
      'Using this device only (not signed in to an account)';

  @override
  String get authChooseJoinHintTrial =>
      'The trial build has no server yet, so invitations cannot be opened. You can still create a workspace on this device.';

  @override
  String get authChooseTitle => 'How do you want to start?';

  @override
  String get authChooseLead =>
      'You need a workspace to keep calendars and notes together with your team.';

  @override
  String get authChooseLater => 'Later — go to the app first';

  @override
  String get authChooseLaterHint =>
      'Until you join a workspace you\'ll see an empty screen with guidance and can\'t see anyone else\'s data.';

  @override
  String get authChooseCreate => 'Create a workspace';

  @override
  String get authChooseCreateHint =>
      'For new teams: name it, pick a color, invite people.';

  @override
  String get authChooseJoin => 'I have an invitation';

  @override
  String get authChooseJoinHint =>
      'Paste the invite link your teammate sent you.';

  @override
  String get authChooseJoinInput => 'Paste invite link…';

  @override
  String get authChooseJoinOpen => 'View invitation';

  @override
  String get authConsentUserIdSample => '\"a91f…c3e (anonymous)\"';

  @override
  String get authConsentNoteTitle => 'Note titles';

  @override
  String get authConsentNoteBody => 'Note content';

  @override
  String get authConsentComments => 'Comments';

  @override
  String get authConsentEmailName => 'Email, name';

  @override
  String get authConsentAnonId => 'Anonymous ID';

  @override
  String authConsentTitle(String app) {
    return 'Would you like to help improve $app?';
  }

  @override
  String get authConsentLead =>
      'Either choice is fine and every feature keeps working. Until you choose, the app sends nothing.';

  @override
  String get authConsentOnlyMeasure => 'We only measure';

  @override
  String get authConsentMeasure1 =>
      'Screens you open and buttons you tap (for example “create note”)';

  @override
  String get authConsentMeasure2 =>
      'Device model, operating system, app version';

  @override
  String get authConsentMeasure3 => 'An anonymous ID, not your email';

  @override
  String get authConsentNeverCollect => 'We never collect';

  @override
  String get authConsentNever1 => 'Note content and titles, comments';

  @override
  String get authConsentNever2 => 'People\'s names, emails, workspace names';

  @override
  String get authConsentNever3 => 'Location, contacts, photos';

  @override
  String get authConsentWhyTitle => 'What for?';

  @override
  String get authConsentWhyText =>
      'To see which features are used and where people give up, so we can make the app easier to use. Never used for advertising.';

  @override
  String get authConsentWhoTitle => 'Who receives the data?';

  @override
  String get authConsentReadPolicy => 'Read the privacy policy';

  @override
  String get authConsentHideSample => 'Hide sample event';

  @override
  String get authConsentShowSample => 'See a sample event';

  @override
  String get authConsentFooter =>
      'If your device restricts tracking, the app always respects that setting even if you choose Agree. You can change your mind any time in Settings › Privacy.';

  @override
  String get authConsentDecline => 'Don\'t agree';

  @override
  String get authConsentAgree => 'Agree';

  @override
  String get authDelConfirmTitle => 'Confirm deletion';

  @override
  String get authDelConfirmCancel => 'Cancel, keep my account';

  @override
  String get authDelConfirmVerified => 'Verified it\'s you';

  @override
  String get authDelConfirmVerify => 'Verify it\'s you';

  @override
  String get authDelConfirmHoldTitle =>
      'Hold the button to delete your account';

  @override
  String get authDelConfirmHoldHint =>
      'Hold for about 2 seconds; releasing early cancels';

  @override
  String get authDelConfirmTypeInstead =>
      'Can\'t hold? Type to confirm instead';

  @override
  String get authDelConfirmTypePrompt => 'Type “DELETE” to confirm';

  @override
  String get authDelConfirmWord => 'DELETE';

  @override
  String get authDelConfirmFinal => 'Permanently delete account';

  @override
  String get authDelConfirmReauth => 'Sign in again with Google';

  @override
  String get authDelStepVerify => 'Verify';

  @override
  String get authDelStepHold => 'Hold to delete';

  @override
  String get authDelHoldLabel => 'Hold to delete account';

  @override
  String get authDelDone1 =>
      'Trial build: nothing was really deleted; you were only signed out of this device';

  @override
  String get authDelDone2 =>
      'No sign-in access was revoked because this build has no server';

  @override
  String get authDelDoneTitle => 'Your account was deleted';

  @override
  String authDelDoneLead(String app) {
    return 'You were signed out of this device. Thanks for using $app.';
  }

  @override
  String get authDelTrialBefore =>
      'Trial build: nothing will really be deleted; you will only be signed out of this device';

  @override
  String get authDelDoneTitleTrial => 'Signed out (trial build)';

  @override
  String authDelDoneLeadTrial(String app) {
    return 'The trial build has no server, so no account was deleted. You were only signed out of this device. Thanks for using $app.';
  }

  @override
  String get authDelDoneNote =>
      'If you change your mind you can sign up again — but it will be a new account and the old data can\'t be restored.';

  @override
  String get authDelDoneBack => 'Back to sign in';

  @override
  String get authDelInfo0Title =>
      'Your own notes, calendar and tasks are deleted';

  @override
  String get authDelInfo0Text =>
      'Notes, events, tasks, tags, templates and folders in your personal workspace on the server are permanently deleted and cannot be restored. To keep a copy, choose “Export data first” below.';

  @override
  String get authDelInfo1Title => 'Your profile, photo and email are deleted';

  @override
  String get authDelInfo1Text =>
      'Your name, avatar, email and personal settings are removed from the system. You can\'t sign in with this account again.';

  @override
  String get authDelInfo2Title => 'You\'re removed from every workspace';

  @override
  String get authDelInfo2Text =>
      'You leave every shared workspace. Workspaces you own must be transferred or deleted first (next step).';

  @override
  String get authDelInfo3Title => 'What you created stays for your team';

  @override
  String get authDelInfo3Text =>
      'Notes and comments you wrote in shared workspaces stay so your team doesn\'t lose work. Your name shows as “Former member”.';

  @override
  String get authDelInfo4Title => 'Your sign-in stops working';

  @override
  String get authDelInfo4Text =>
      'If you sign in with Apple, the Sign in with Apple access you granted the app is revoked; if revoking fails, deletion stops so you can retry. Google sign-in simply ends because the account is deleted.';

  @override
  String get authDelInfo5Title =>
      'You\'re signed out; data on this device is kept';

  @override
  String get authDelInfo5Text =>
      'You\'re signed out of this device. Data currently on the device is NOT erased; only server data is deleted. Complete deletion on the server follows the Privacy Policy.';

  @override
  String get authDelInfoTitle => 'Delete account';

  @override
  String get authDelInfoKeep => 'Keep my account';

  @override
  String get authDelInfoContinue => 'Continue deleting';

  @override
  String get authDelInfoHeading => 'Before you delete, know this';

  @override
  String get authDelInfoLead =>
      'This can\'t be undone. Tap each item for details.';

  @override
  String get authDelInfoExportAsk => 'Want to keep a copy of your data?';

  @override
  String get authDelInfoExport => 'Export data first';

  @override
  String authDelInfoAccount(String email) {
    return 'You are deleting the account $email.';
  }

  @override
  String get authDelOwnerTitle => 'Take care of your workspaces';

  @override
  String get authDelOwnerCancel => 'Cancel';

  @override
  String get authDelOwnerContinue => 'Continue';

  @override
  String get authDelOwnerBanner =>
      'You own workspaces, so the account can\'t be deleted yet. Each workspace needs an owner — transfer ownership or delete the workspace.';

  @override
  String get authDelOwnerAllDone => 'All done';

  @override
  String get authDelOwnerSub =>
      'Each workspace needs an owner or must be deleted';

  @override
  String get authDelOwnerTransfer => 'Transfer ownership';

  @override
  String get authDelOwnerDelete => 'Delete workspace';

  @override
  String get authDelOwnerRoleEditor => 'Editor';

  @override
  String get authAuthBack => 'Back';

  @override
  String get authIntroTitle1 => 'The whole team shares notes';

  @override
  String get authIntroTitle2 => 'Calendar and notes go together';

  @override
  String get authIntroTitle3 => 'Keep working offline';

  @override
  String get authIntroText1 =>
      'Turn on sync and everyone in the workspace sees the same copy.';

  @override
  String get authIntroText2 =>
      'Every event comes with a note page: agenda, decisions, tasks.';

  @override
  String get authIntroText3 =>
      'Just write and edit on your device; with sync on, changes are sent when you\'re online.';

  @override
  String get authIntroSkip => 'Skip';

  @override
  String get authIntroStart => 'Get started';

  @override
  String get authIntroNext => 'Next';

  @override
  String get authDemoAvatarJa => '田';

  @override
  String get authDemoMeetingTitle => 'Q4 planning meeting';

  @override
  String get authDemoMeetingGoal => 'Goal: ship the beta before 15/12';

  @override
  String get authDemoJaComment => '日本語UIの確認お願い';

  @override
  String get authIntroEventLine => '09:00  Q4 planning meeting';

  @override
  String get authDemoRoom => 'Lotus Room · 3F';

  @override
  String get authIntroEventNotes => 'Event notes';

  @override
  String get authDemoTask1 => 'Lock the scope';

  @override
  String get authDemoTask2 => 'Send Kuma the quote';

  @override
  String get authDemoJaTask => '議事録を共有する';

  @override
  String get authIntroSynced => 'Synced';

  @override
  String get authIntroOnline => 'Online';

  @override
  String get authIntroTryOffline => 'Try going offline';

  @override
  String get authLegalTabPrivacy => 'Privacy';

  @override
  String get authLegalTabTerms => 'Terms';

  @override
  String get authLegalTabSupport => 'Support';

  @override
  String get authLegalP1Title => 'What we collect';

  @override
  String get authLegalP1Text =>
      'Name, email and photo from your Google/Apple account when you allow it; the notes and events you create; device information needed for sync.';

  @override
  String get authLegalP2Title => 'How we use data';

  @override
  String get authLegalP2Text =>
      'Only to run the app: sign-in, sync, notifications. We don\'t sell data or use note content for advertising.';

  @override
  String get authLegalP3Title => 'Who we share with';

  @override
  String get authLegalP3Text =>
      'Members of the same workspace see content according to their role. Infrastructure providers process data only under contract.';

  @override
  String get authLegalP4Title => 'Your rights and deleting data';

  @override
  String get authLegalP4Text =>
      'You can export your data and delete your account in the app. The deletion period follows the Privacy Policy.';

  @override
  String get authLegalT1Title => 'Accepting the terms';

  @override
  String get authLegalT1Text =>
      'By signing in and using the app you agree to these terms. If you don\'t agree, please don\'t use the app.';

  @override
  String get authLegalT2Title => 'Accounts and workspaces';

  @override
  String get authLegalT2Text =>
      'You\'re responsible for your account. Owners manage members and permissions in a workspace.';

  @override
  String get authLegalT3Title => 'Your content';

  @override
  String get authLegalT3Text =>
      'Content belongs to you and your team. Don\'t post anything unlawful or abusive toward others.';

  @override
  String get authLegalT4Title => 'Ending and changes';

  @override
  String get authLegalT4Text =>
      'You can delete your account at any time. When the terms change significantly, the app tells you in advance.';

  @override
  String get authLegalS1Title => 'Contact support';

  @override
  String get authLegalS1Text =>
      'Email us and include the version number below so we can help faster. Support in Tiếng Việt, English and 日本語 (business hours).';

  @override
  String get authLegalS1TextNoEmail =>
      'This version doesn\'t have a support email yet. When it does, the address will appear here; include the version number below when you write.';

  @override
  String get authLegalS2Title => 'Report abusive content';

  @override
  String get authLegalS2Text =>
      'Seen abusive content or users? Sending a report from inside the app is not available in this version.';

  @override
  String get authLegalS3Text =>
      'Delete in the app (Profile › Delete account). If you no longer have the device, reinstall the app on another one, sign in, then delete; sending a deletion request on the web is not available yet.';

  @override
  String get authLegalTitle => 'Legal and support';

  @override
  String get authLegalDraftNote =>
      'This is a draft, not the official text yet. When the official version is ready, this content will be replaced. The page opens in your interface language.';

  @override
  String get authLegalUpdated => 'Last updated: 25/10/2026 (draft)';

  @override
  String get authLegalAddressNote =>
      'Test address — waiting for the real domain';

  @override
  String get authLegalCopyEmail => 'Copy email';

  @override
  String authLegalCopyVersion(String v) {
    return 'Copy version: $v';
  }

  @override
  String authLegalCopiedVersion(String v) {
    return 'Copied version $v';
  }

  @override
  String get authLoginErrNetwork =>
      'No connection. Check your network and try again.';

  @override
  String get authLoginErrDeleted => 'This account was deleted.';

  @override
  String get authLoginErrExpired =>
      'Your session expired. Please sign in again.';

  @override
  String get authLoginErrUnknown => 'Couldn\'t sign in. Please try again.';

  @override
  String get authLoginTitle => 'Welcome';

  @override
  String get authLoginLead =>
      'Sign in so your whole team can see calendars and notes.';

  @override
  String get authLoginLocalButton => 'Use on this device';

  @override
  String get authLoginLocalNote =>
      'Your notes and data stay on this device and aren’t synced to the cloud yet. Signing in with an account will come when this version supports sync.';

  @override
  String get authLoginAgreePre => 'By continuing, you agree to the ';

  @override
  String get authLoginAnd => ' and ';

  @override
  String get authLoginPrivacyLink => 'Privacy Policy';

  @override
  String get authProfileTzHanoi => 'Hanoi · Asia/Ho_Chi_Minh (UTC+7)';

  @override
  String get authProfileTzTokyo => 'Tokyo · Asia/Tokyo (UTC+9)';

  @override
  String get authProfileTitle => 'Profile';

  @override
  String get authProfileName => 'Display name';

  @override
  String get authProfileEmailHelp =>
      'Taken from your Google account; not editable here.';

  @override
  String get authProfileLanguage => 'Language';

  @override
  String get authProfileLanguageHelp => 'Same value as Settings › Language.';

  @override
  String get authProfileTz => 'Time zone';

  @override
  String get authProfileAccountHead => 'ACCOUNT';

  @override
  String get authProfileLogout => 'Sign out';

  @override
  String get authProfileUndo => 'Undo';

  @override
  String get authProfileSave => 'Save';

  @override
  String get authProfileSaved => 'Profile saved';

  @override
  String get authProfileNotShared =>
      'Saved on this device. Your account name will update when you’re back online';

  @override
  String get authProfileNameEmpty => 'Please enter a display name';

  @override
  String get authProfileNameTooLong => 'Name is too long (40 characters max)';

  @override
  String get authExpiredDeletedTitle => 'This account no longer exists';

  @override
  String get authExpiredTitle => 'Your session expired';

  @override
  String get authExpiredDeletedLead =>
      'This account was deleted so you can\'t continue. You can sign in with another account.';

  @override
  String get authExpiredLead =>
      'Sign in again to continue. It only takes a few seconds.';

  @override
  String get authExpiredKept =>
      'Your data on this device is still here. Any unsynced changes will be sent after you sign in again.';

  @override
  String get authExpiredSigningIn => 'Signing in…';

  @override
  String get authExpiredContinueWith => 'Continue with';

  @override
  String get authExpiredOther => 'Use another way to sign in';

  @override
  String get authExpiredFooter =>
      'For safety, the app asks again after a long time unused.';

  @override
  String authWelcomeTitle(String app) {
    return 'Welcome to $app';
  }

  @override
  String get authWelcomeLead =>
      'Calendar and notes for the whole team — share notes, schedule together, keep working offline.';

  @override
  String get authWelcomeDate => 'Wednesday, 21/10/2026 · 14:30';

  @override
  String get authWelcomeLangLabel => 'Language: ';

  @override
  String get authWelcomeChangeLang => 'Change language';

  @override
  String get authWelcomeLangHint =>
      'Preselected from your device language. Tap another language to preview it right away.';

  @override
  String get authWelcomeLangNote =>
      'The notes you write stay as they are, never translated. You can change this in Settings.';

  @override
  String get authWelcomeToday => 'Today';

  @override
  String get authWelcomeNotes => 'Notes';

  @override
  String get authWelcomeNotesCount => '3 notes';

  @override
  String get authWelcomeRow1Sub => 'Task: Send the quote';

  @override
  String get authDemoJaNote => '顧客インタビューまとめ';

  @override
  String get authWelcomeCreate => 'Create note';

  @override
  String get authSignInGoogle => 'Sign in with Google';

  @override
  String get authSignInApple => 'Sign in with Apple';

  @override
  String get authLoginAgreePost => '.';

  @override
  String authDelOwnerRemain(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tasks left to handle',
      one: '1 task left to handle',
    );
    return '$_temp0';
  }

  @override
  String authConsentIncluded(String label) {
    return '$label: included';
  }

  @override
  String authConsentNotIncluded(String label) {
    return '$label: not included';
  }

  @override
  String get syncConflictDoneTitle => 'This conflict has been handled';

  @override
  String get syncConflictDoneBody => 'Nothing left to merge here.';

  @override
  String get syncBack => 'Back';

  @override
  String get syncMergeTitle => 'Merge changes';

  @override
  String get syncConflictLabel => 'Conflict';

  @override
  String get syncConflictLoadFail => 'Couldn\'t open this conflict';

  @override
  String get syncYourChangesSafe =>
      'Your changes are still safe on this device.';

  @override
  String get syncRetry => 'Try again';

  @override
  String get syncLater => 'Later';

  @override
  String get syncSaveMerge => 'Save merged version';

  @override
  String get syncMergedTitle => 'Merge complete';

  @override
  String get syncMergedBody =>
      'The merged version is saved on this device and will be sent to the server when you\'re online.';

  @override
  String get syncMergeSaveFail =>
      'Couldn\'t save the merged version. Please try again.';

  @override
  String get syncPillMine => 'Yours';

  @override
  String get syncPillTheirs => 'Teammate\'s';

  @override
  String get syncPillAuto => 'Auto-merged';

  @override
  String get syncPanelMineTitle => 'Your version';

  @override
  String get syncPanelMineSub => 'Changes on this device';

  @override
  String get syncPanelTheirsTitle => 'Teammate\'s version';

  @override
  String get syncPanelTheirsSub => 'Version already on the server';

  @override
  String get syncKeptAll =>
      'edits are all in the merged version — nothing lost';

  @override
  String get syncKeptSome =>
      'edits in the merged version. The rest won\'t be in it.';

  @override
  String get syncReviewHint =>
      'You can review your version and your teammate\'s in the tabs above before saving.';

  @override
  String get syncTabMerge => 'Merged';

  @override
  String get syncTheirsInitial => 'T';

  @override
  String get syncMineInitial => 'Y';

  @override
  String get syncOverlapChip => 'Overlap';

  @override
  String get syncMergePanelTitle => 'Merged version (will be saved)';

  @override
  String get syncMergePanelSub => 'Choose how to merge the overlaps';

  @override
  String get syncKeepBoth => 'Keep both';

  @override
  String get syncPendingAllSentTitle => 'All changes have been sent';

  @override
  String get syncBackToCenter => 'Back to sync center';

  @override
  String get syncWaitNetwork => 'Waiting for network';

  @override
  String get syncSending => 'Sending…';

  @override
  String get syncSyncNow => 'Sync now';

  @override
  String get syncPendingOfflineBanner => 'Offline — changes are in the queue';

  @override
  String get syncPendingOnlineBanner => 'Online — syncing automatically';

  @override
  String get syncQueueTitle => 'Queue';

  @override
  String get syncQueueLoadFail => 'Couldn\'t read the queue';

  @override
  String get syncQueueLoadFailBody =>
      'Your changes are still safe on this device. Try again in a few seconds.';

  @override
  String get syncPendingTitle => 'Unsynced changes';

  @override
  String get syncPendingKeptNote =>
      'Changes are kept on this device: they survive closing the app, a dead battery or a restart.';

  @override
  String get syncDiscardTitle => 'Discard this content?';

  @override
  String get syncDiscardBody =>
      'What you typed will be removed from this device and can\'t be recovered.';

  @override
  String get syncDiscard => 'Discard';

  @override
  String get syncCancel => 'Cancel';

  @override
  String get syncRejKeptTitle => 'New note created';

  @override
  String get syncRejDiscardedTitle => 'Change discarded';

  @override
  String get syncRejKeptBody =>
      'Your content was kept as a new note and will be sent to the server when you\'re online.';

  @override
  String get syncRejDiscardedBody =>
      'The content was removed from this device.';

  @override
  String get syncOpenNewNote => 'Open new note';

  @override
  String get syncRejDoneTitle => 'This change has been handled';

  @override
  String get syncRejDoneBody => 'Nothing left to do here.';

  @override
  String syncRejTitle(String title) {
    return 'The change “$title” wasn\'t applied';
  }

  @override
  String get syncRejReasonPermission =>
      'You no longer have permission to edit in this workspace. Copy the content if you need it, or ask the owner to restore your access.';

  @override
  String get syncRejReasonLocked =>
      'The note is locked, so this was not sent from your device. Copy the content if you need it, then discard the change.';

  @override
  String get syncRejReasonGone =>
      'This item is no longer on the server; someone else may have deleted it. Keep what you need, then discard the change.';

  @override
  String get syncRejReasonPurged =>
      'This item was permanently deleted elsewhere. Keep what you need, then discard the change.';

  @override
  String get syncRejReasonTooLarge =>
      'The content is too large to sync (about 900 KB at most). Split it into several shorter notes.';

  @override
  String get syncRejReasonApp =>
      'The app could not send this change. Update the app; your content is still on this device.';

  @override
  String get syncRejReasonInvalidData =>
      'The server could not accept the data in this change, so it was not synced. Your content is still on this device; copy it if needed, or update the app and edit again.';

  @override
  String get syncRejReasonUnexpected =>
      'The app kept hitting an error while sending this change, so it was set aside. Your content is still on this device; update the app and try sending it again.';

  @override
  String get syncRejReasonUnknown =>
      'The server did not accept this change. Your content is still on this device; copy it if needed and try editing again.';

  @override
  String syncRejTechDetail(String code) {
    return 'Technical detail: $code';
  }

  @override
  String get syncRejDefaultReason => 'The server didn\'t accept this change.';

  @override
  String get syncRejOthersOk =>
      'Your other changes are still syncing normally.';

  @override
  String get syncRejActionFail =>
      'Couldn\'t do that. Your content is still safe on this device. Please try again.';

  @override
  String get syncRejContentHeader => 'WHAT YOU TYPED';

  @override
  String get syncRejNoText => 'There\'s no text to show.';

  @override
  String get syncRejChoose =>
      'We haven\'t deleted anything you typed. Choose where to keep this content.';

  @override
  String get syncRejectedTitle => 'Rejected changes';

  @override
  String get syncRejLoadFail => 'Couldn\'t open this change';

  @override
  String get syncRejLoadFailBody =>
      'Your content is still safe on this device.';

  @override
  String get syncKeepPersonal => 'Save to my personal space';

  @override
  String get syncRejKeptPersonalTitle => 'Saved to your personal space';

  @override
  String get syncRejKeptPersonalBody =>
      'Your content is now a new note in your personal space, with its attachments, and will be sent to your account when online. The team note is unchanged.';

  @override
  String get syncKeepMine => 'Keep my version';

  @override
  String get syncCopy => 'Copy';

  @override
  String get syncCopied => 'Content copied';

  @override
  String get syncStatusLoadFail => 'Couldn\'t read the sync status';

  @override
  String get syncCenterTitle => 'Sync center';

  @override
  String get syncSyncingBtn => 'Syncing…';

  @override
  String get syncRecheck => 'Check again';

  @override
  String get syncWaitingSection => 'Waiting changes';

  @override
  String get syncWaitingNone => 'No changes waiting';

  @override
  String get syncNeedsReviewSection => 'Needs review';

  @override
  String get syncUnsyncedQueueRow => 'Unsynced queue';

  @override
  String get syncKeptSafeSub => 'Kept safe on this device';

  @override
  String get syncConflictsRow => 'Conflicts to merge';

  @override
  String get syncConflictsRowSub => 'Merge so nothing is lost';

  @override
  String get syncRejectedRowSub => 'Usually because edit access was lost';

  @override
  String authDelSharedBlocked(String names) {
    return 'You still own: $names. Transfer ownership or delete these workspaces before deleting your account.';
  }

  @override
  String authDelSharedPending(String names) {
    return 'Waiting to be deleted: $names. Once your account is deleted, nobody can undo this.';
  }

  @override
  String get syncRejectedSharedSub =>
      'Includes shared workspace changes, still kept on this device';

  @override
  String get syncOnDeviceSection => 'On this device';

  @override
  String get syncViewOfflineRow => 'Viewable offline';

  @override
  String get syncViewOfflineSub => 'Notes and calendar saved on this device';

  @override
  String get syncNeedsNetRow => 'Actions that need a network';

  @override
  String get syncNeedsNetSub => 'Know in advance what works right away';

  @override
  String get syncEntNoteLower => 'note';

  @override
  String get syncEntNote => 'Note';

  @override
  String get syncEntEventLower => 'event';

  @override
  String get syncEntEvent => 'Event';

  @override
  String get syncEntTaskLower => 'task';

  @override
  String get syncEntTask => 'Task';

  @override
  String get syncEntFolderLower => 'folder';

  @override
  String get syncEntFolder => 'Folder';

  @override
  String get syncEntFoldersLower => 'folder order';

  @override
  String get syncEntFolders => 'Folder order';

  @override
  String get syncEntTagLower => 'tag';

  @override
  String get syncEntTag => 'Tag';

  @override
  String get syncEntTemplateLower => 'template';

  @override
  String get syncEntTemplate => 'Template';

  @override
  String get syncEntCommentLower => 'comment';

  @override
  String get syncEntComment => 'Comment';

  @override
  String get syncEntMemberLower => 'member';

  @override
  String get syncEntMember => 'Member';

  @override
  String get syncOpChange => 'Change';

  @override
  String get syncOpCreateNew => 'Create';

  @override
  String get syncOpUpdate => 'Update';

  @override
  String get syncOpDelete => 'Delete';

  @override
  String get syncOpRestore => 'Restore from trash';

  @override
  String get syncOpToTrash => 'Move to trash';

  @override
  String get syncOpDeleteForever => 'Delete permanently';

  @override
  String get syncOpReorder => 'Reorder';

  @override
  String get syncOpMergeTag => 'Merge into another tag';

  @override
  String get syncOpRoleChange => 'Change role';

  @override
  String syncOpRoleChangeTo(String role) {
    return 'Change role to $role';
  }

  @override
  String syncOpCreateNoun(String noun) {
    return 'Create $noun';
  }

  @override
  String syncOpEditNoun(String noun) {
    return 'Edit $noun';
  }

  @override
  String syncOpDeleteNoun(String noun) {
    return 'Delete $noun';
  }

  @override
  String syncHeadConflicts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n conflicts',
      one: '1 conflict',
    );
    return '$_temp0';
  }

  @override
  String syncHeadRejected(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n changes rejected',
      one: '1 change rejected',
    );
    return '$_temp0';
  }

  @override
  String syncHeadBoth(String c, String r) {
    return '$c and $r are waiting for you to handle.';
  }

  @override
  String syncHeadConflictsOnly(String c) {
    return '$c waiting for you to handle.';
  }

  @override
  String syncHeadRejectedOnly(String r) {
    return '$r waiting for you to review.';
  }

  @override
  String get syncHeadNeedsReview => 'Changes need your attention';

  @override
  String syncHeadPending(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n changes waiting to send',
      one: '1 change waiting to send',
    );
    return '$_temp0';
  }

  @override
  String get syncHeadPendingText =>
      'Will send automatically when the connection is good. You can also send now.';

  @override
  String get syncHeadSyncingText =>
      'Sending and receiving changes. Keep using the app as usual.';

  @override
  String get syncHeadSynced => 'Synced';

  @override
  String get syncHeadSyncedText =>
      'All changes are on the server. You can safely close the app.';

  @override
  String get syncHeadOffline => 'You\'re offline';

  @override
  String syncHeadOfflineWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n changes are waiting.',
      one: '1 change is waiting.',
    );
    return 'Changes will sync when you\'re online. $_temp0';
  }

  @override
  String get syncHeadOfflineNone =>
      'Changes will sync when you\'re online. No changes are waiting right now.';

  @override
  String get syncHeadError => 'Couldn\'t sync';

  @override
  String get syncHeadErrorText =>
      'Couldn\'t reach the server. Your changes are still safe on this device and will be retried.';

  @override
  String get syncLastNever => 'Never synced';

  @override
  String get syncLastJustNow => 'Last synced: just now';

  @override
  String syncLastToday(String label) {
    return '$label today';
  }

  @override
  String get syncLastYesterday => 'yesterday';

  @override
  String syncLastSynced(String when) {
    return 'Last synced: $when';
  }

  @override
  String get syncPHeadNone => 'No changes waiting to send';

  @override
  String get syncPHeadNoneReview =>
      'Some changes need your attention in the sync center.';

  @override
  String get syncPHeadAllSynced => 'Everything is synced';

  @override
  String get syncPHeadAllSyncedText => 'No changes are waiting.';

  @override
  String get syncPHeadSyncingText =>
      'Sending changes to the server. Keep using the app as usual.';

  @override
  String syncPHeadOffline(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n changes waiting for network',
      one: '1 change waiting for network',
    );
    return '$_temp0';
  }

  @override
  String get syncPHeadOfflineText =>
      'You\'re offline. Changes will sync when you\'re online.';

  @override
  String get syncPHeadError => 'Couldn\'t send';

  @override
  String get syncPHeadErrorText =>
      'Your changes are still safe on this device and will be retried.';

  @override
  String get syncPHeadPendingText =>
      'Will send automatically on a stable connection.';

  @override
  String syncAttemptsSuffix(String subtitle, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: '1 time',
    );
    return '$subtitle · tried $_temp0';
  }

  @override
  String get syncChipSending => 'Sending';

  @override
  String get syncChipError => 'Error · will retry';

  @override
  String get syncChipWaiting => 'Waiting to send';

  @override
  String syncConflictIntro(String title, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n overlaps',
      one: '1 overlap',
    );
    return 'You and a teammate both edited “$title” while one of you was offline. Nothing is lost — just choose how to merge the $_temp0.';
  }

  @override
  String get gcalSettingsTitle => 'Google Calendar';

  @override
  String get gcalBack => 'Back';

  @override
  String get gcalReadOnlyChip => 'Read-only';

  @override
  String get gcalUnavailableTitle => 'Google Calendar isn\'t available yet';

  @override
  String get gcalUnavailableText =>
      'This feature isn\'t available in this version. Your workspace calendar and notes work as usual.';

  @override
  String get gcalBack2 => 'Back to Settings';

  @override
  String get gcalIntroTitle => 'See Google Calendar right in the app';

  @override
  String get gcalIntroText =>
      'Keep the calendar you already use. Google events appear next to your workspace calendar, and only you can see them.';

  @override
  String get gcalOneWay =>
      'One way: events flow from Google to the app, never back.';

  @override
  String get gcalStepsHead => '3 steps, one tap';

  @override
  String get gcalStep1Title => 'Agree on Google\'s page';

  @override
  String get gcalStep1Text =>
      'You\'ll see exactly what\'s requested: view-only access to your calendar.';

  @override
  String get gcalStep2Title => 'The app only reads your calendar';

  @override
  String get gcalStep2Text =>
      'It never edits, deletes or creates events on Google.';

  @override
  String get gcalStep3Title => 'Choose which calendars to show';

  @override
  String get gcalStep3Text =>
      'Turn the Google layer on or off in Calendar any time.';

  @override
  String get gcalWillHead => 'The app will';

  @override
  String get gcalWill1 => 'See event names, times and places';

  @override
  String get gcalWill2 => 'Show them only to you';

  @override
  String get gcalWillNotHead => 'The app won\'t';

  @override
  String get gcalWillNot1 => 'Edit, delete or create Google events';

  @override
  String get gcalWillNot2 => 'Show your calendar to teammates';

  @override
  String gcalScopeNote(String scope) {
    return 'Permission requested: read-only calendar access · $scope';
  }

  @override
  String get gcalContinueGoogle => 'Continue to Google';

  @override
  String get gcalLater => 'Later';

  @override
  String get gcalNeedNetConnect => 'You need a network connection to connect.';

  @override
  String get gcalNeedNetReconnect =>
      'You need a network connection to reconnect.';

  @override
  String get gcalConnectFailed =>
      'Couldn\'t connect. Check your network and try again.';

  @override
  String get gcalCancelledTitle => 'Google Calendar isn\'t connected';

  @override
  String get gcalCancelledText =>
      'You cancelled on Google\'s screen, so no connection was made. Nothing changed in your calendar.';

  @override
  String get gcalRetry => 'Try again';

  @override
  String get gcalBlockedTitle => 'This account isn\'t allowed to connect';

  @override
  String get gcalBlockedText =>
      'Your organization\'s Google admin has blocked this app. It\'s not a fault of the app or of you.';

  @override
  String get gcalBlockedHint =>
      'Try another personal Google account, or ask your organization\'s admin to allow the app.';

  @override
  String get gcalOtherAccount => 'Use another account';

  @override
  String get gcalConnectedTitle => 'Google account connected';

  @override
  String get gcalPickHead => 'Choose which calendars to show';

  @override
  String get gcalPickHint => 'You can change this any time in Calendar.';

  @override
  String get gcalOnlyMe =>
      'Only you can see these calendars — not your teammates, not even admins.';

  @override
  String get gcalViewOnCalendar => 'View in Calendar';

  @override
  String get gcalDisconnectLink => 'Disconnect Google Calendar';

  @override
  String gcalSelectedCount(int n, int total) {
    return 'Showing $n/$total calendars';
  }

  @override
  String get gcalErrorScreenTitle => 'Google Calendar connection problem';

  @override
  String get gcalErrorTitleExpired => 'The connection has expired';

  @override
  String get gcalErrorTitleRevoked => 'Access has been revoked';

  @override
  String get gcalErrorTitleOther => 'Google is having a problem';

  @override
  String get gcalErrorTextExpired =>
      'Google needs you to agree again. Events already loaded are still here but may be out of date.';

  @override
  String get gcalErrorTextRevoked =>
      'You or Google revoked the app\'s access. Reconnect to keep seeing Google Calendar.';

  @override
  String get gcalErrorTextOther =>
      'Couldn\'t load Google Calendar right now. Events already loaded are still here but may be out of date.';

  @override
  String get gcalWorkspaceOk =>
      'Your workspace calendar and notes work as usual. This problem only affects the Google Calendar layer.';

  @override
  String get gcalHideStale => 'Hide Google events that may be out of date';

  @override
  String get gcalHideStaleHint =>
      'Or leave them dimmed as now, with a warning mark.';

  @override
  String get gcalToCalendar => 'Back to Calendar';

  @override
  String get gcalReconnect => 'Reconnect';

  @override
  String get gcalReconnectHint =>
      'You\'ll go to Google to agree again to read-only calendar access. Your selected calendars are kept.';

  @override
  String get gcalDropIt => 'Stop using it — disconnect';

  @override
  String get gcalReconnectFailed =>
      'Couldn\'t reconnect. Your earlier data is still here.';

  @override
  String get gcalDisconnectTitle => 'Disconnect Google Calendar';

  @override
  String get gcalNotConnected => 'Google Calendar isn\'t connected';

  @override
  String get gcalNotConnectedText =>
      'Nothing to disconnect. You can connect again any time in Settings.';

  @override
  String gcalConnectedSince(int d, int m, int y) {
    return 'Connected since $d/$m/$y · read-only';
  }

  @override
  String get gcalWhenHead => 'When you disconnect';

  @override
  String get gcalCons1Title =>
      'The app gives back the access it got from Google';

  @override
  String get gcalCons1Text =>
      'The token is deleted; the app can no longer read your calendar.';

  @override
  String get gcalCons2Title => 'Saved Google Calendar data is deleted';

  @override
  String get gcalCons2Text => 'On this device and on the app\'s server.';

  @override
  String get gcalCons3Title =>
      'The Google Calendar layer disappears from Calendar';

  @override
  String get gcalCons3Text =>
      'Google events no longer show next to the workspace calendar.';

  @override
  String get gcalCons4Title =>
      'Unchanged: your calendar on Google and your team\'s calendar';

  @override
  String get gcalCons4Text => 'No events are deleted.';

  @override
  String get gcalOfflineNote =>
      'Offline — data on this device is deleted now, access is revoked at Google when you\'re online.';

  @override
  String get gcalKeep => 'Keep connected';

  @override
  String get gcalConfirmTitle => 'Disconnect Google Calendar?';

  @override
  String get gcalConfirmText =>
      'The app will give back its access and delete Google Calendar data on this device and the server. Your calendar on Google isn\'t affected.';

  @override
  String get gcalCancel => 'Cancel';

  @override
  String get gcalConfirmDisconnect => 'Disconnect';

  @override
  String get gcalDisconnectedToast => 'Google Calendar disconnected';

  @override
  String get gcalRevokePendingToast =>
      'Data on this device deleted. Access will be revoked at Google when you\'re online.';

  @override
  String get gcalOverlayTitle => 'Calendar with Google layer';

  @override
  String get gcalWhoSees => 'Who can see your Google calendar?';

  @override
  String get gcalWhoSeesText => 'Only you. Teammates and admins can\'t see it.';

  @override
  String get gcalLayerTitle => 'Show Google layer on Calendar';

  @override
  String get gcalLayerHint => 'Only on this device, for your account';

  @override
  String get gcalLayerOff => 'The Google layer is off';

  @override
  String get gcalLayerOffText =>
      'Turn it back on above to see Google events next to the workspace calendar.';

  @override
  String get gcalRefresh => 'Refresh';

  @override
  String get gcalRefreshVerb => 'refresh Google Calendar';

  @override
  String get gcalManage => 'Manage connection';

  @override
  String get gcalEmptyEvents => 'No upcoming Google events';

  @override
  String get gcalStaleBanner =>
      'Google events may be out of date. Tap to see the problem.';

  @override
  String get gcalStaleHidden => 'Hiding Google events that may be out of date.';

  @override
  String get gcalOverlayConnectTitle => 'Google Calendar isn\'t connected';

  @override
  String get gcalOverlayConnectText =>
      'Connect to see Google events next to your workspace calendar. Read-only, and only you see them.';

  @override
  String get gcalConnect => 'Connect Google Calendar';

  @override
  String get gcalDetailReadOnly =>
      'Read-only — this event belongs to Google Calendar and can\'t be edited or deleted here.';

  @override
  String get gcalClose => 'Close';

  @override
  String get gcalAllDay => 'All day';

  @override
  String get gcalWd1 => 'Monday';

  @override
  String get gcalWd2 => 'Tuesday';

  @override
  String get gcalWd3 => 'Wednesday';

  @override
  String get gcalWd4 => 'Thursday';

  @override
  String get gcalWd5 => 'Friday';

  @override
  String get gcalWd6 => 'Saturday';

  @override
  String get gcalWd7 => 'Sunday';

  @override
  String gcalDayLabel(String wd, int d, int m) {
    return '$wd, $d/$m';
  }

  @override
  String get wsfColorTeal => 'Teal';

  @override
  String get wsfColorBlue => 'Blue';

  @override
  String get wsfColorPurple => 'Purple';

  @override
  String get wsfColorPink => 'Pink';

  @override
  String get wsfColorOrange => 'Orange';

  @override
  String get wsfColorYellow => 'Yellow';

  @override
  String get wsfColorGreen => 'Green';

  @override
  String get wsfColorGray => 'Gray';

  @override
  String get wsfIconInitial => 'Initial';

  @override
  String get wsfIconGroup => 'Group';

  @override
  String get wsfIconNotes => 'Notes';

  @override
  String get wsfIconCalendar => 'Calendar';

  @override
  String get wsfIconStar => 'Star';

  @override
  String get wsfIconFolder => 'Folder';

  @override
  String get wsfIconGlobe => 'Globe';

  @override
  String get wsfIconSparkle => 'Sparkle';

  @override
  String get wsfIconFlag => 'Flag';

  @override
  String wsfNameTooLong(int max, int over) {
    return 'Name can be at most $max characters, $over over';
  }

  @override
  String get wsfNameRequired => 'Enter a workspace name';

  @override
  String get wsfNeedNetAction => 'You need a network connection to do this';

  @override
  String get wsfPlanLimitReached => 'You\'ve reached your plan\'s limit';

  @override
  String get wsfCreateTitle => 'Create workspace';

  @override
  String get wsfCreateNeedNet =>
      'You need a network connection to create a new workspace';

  @override
  String get wsfCreateLimitText =>
      'Your plan\'s limit is reached. Upgrade to create more.';

  @override
  String get wsfCreating => 'Creating…';

  @override
  String get wsfPreview => 'Preview';

  @override
  String get wsfPreviewDefaultName => 'Your team name';

  @override
  String get wsfPreviewHint =>
      'The top bar of the note list will look like this';

  @override
  String get wsfNameLabel => 'Workspace name';

  @override
  String get wsfNameHint => 'e.g. Hoa Mai Studio';

  @override
  String get wsfRetry => 'Try again';

  @override
  String get wsfColorLabel => 'Color';

  @override
  String get wsfIconLabel => 'Icon';

  @override
  String get wsfOwnerNote =>
      'You\'ll be the Owner. You can change the name and color any time in Settings.';

  @override
  String get wsfReadyText =>
      'Your workspace is empty and ready. You\'re the Owner.';

  @override
  String get wsfInviteFirst => 'Invite your first person';

  @override
  String get wsfInviteFirstText =>
      'Sending a link by Zalo or LINE takes a few seconds.';

  @override
  String get wsfInviteMembers => 'Invite members';

  @override
  String get wsfSkipToNotes => 'Later, go to notes';

  @override
  String get wsfInviteLoadFail => 'Couldn\'t load the invitation';

  @override
  String get wsfGenericError => 'Something went wrong. Try again later.';

  @override
  String get wsfBackToMyList => 'Back to my list';

  @override
  String get wsfJoinTitle => 'Invitation to join';

  @override
  String get wsfJoinNeedNet => 'You need a network connection to join';

  @override
  String get wsfInviteLoading => 'Loading the invitation';

  @override
  String get wsfInviteNotFound => 'Invitation not found';

  @override
  String get wsfInviteNotFoundText =>
      'This link is wrong or was deleted. Check with the person who sent it to you.';

  @override
  String get errInviteInvalid =>
      'This invite code is wrong, has expired or was revoked.';

  @override
  String get errInviteJoinBlocked =>
      'Couldn’t join: the workspace is full or you’ve tried too many times. Try again later.';

  @override
  String get linkShareLimit =>
      'You’ve reached the invite limit. Revoke some or try again later';

  @override
  String get inviteCodeHeadline => 'Invite teammates with an invite code';

  @override
  String get inviteCodeShownOnce =>
      'The code is shown once and works for one person. Copy or send it now.';

  @override
  String get inviteCodeCreate => 'Create invite code';

  @override
  String get inviteCodeCopy => 'Copy code';

  @override
  String get inviteCodeCopied => 'Invite code copied';

  @override
  String get inviteCodeSend => 'Send code';

  @override
  String get wsfPasteTitle => 'Enter an invite code';

  @override
  String get wsfPasteHint => 'Paste the invite code here';

  @override
  String get wsfPasteOpen => 'View invite';

  @override
  String get wsfLoginToSee => 'Sign in to view the invite';

  @override
  String get wsfLoginToSeeText =>
      'After signing in you’ll come back to this invite.';

  @override
  String get wsfLogin => 'Sign in';

  @override
  String wsfJoinedPlain(String role) {
    return 'You joined as $role.';
  }

  @override
  String get wsfInviteExpired => 'The link has expired';

  @override
  String wsfInviteExpiredText(String name) {
    return 'This invite link expired 2 days ago. Ask $name for a new link.';
  }

  @override
  String wsfAskNewLink(String name) {
    return 'Message $name for a new link';
  }

  @override
  String get wsfInviteRevoked => 'The link is no longer valid';

  @override
  String get wsfInviteRevokedText =>
      'An admin revoked this link. You can\'t join with it.';

  @override
  String wsfAskNewInvite(String name) {
    return 'Message $name for a new invitation';
  }

  @override
  String wsfAlreadyMember(String name) {
    return 'You\'re already in $name';
  }

  @override
  String wsfAlreadyMemberText(String role) {
    return 'Your current role: $role. You don\'t need this invitation anymore.';
  }

  @override
  String get wsfOpenNotes => 'Open notes';

  @override
  String get wsfWrongAccount => 'This invitation is for another account';

  @override
  String wsfWrongAccountText(String sent, String current) {
    return 'The invitation was sent to $sent, but you\'re signed in as $current. Sign in with the right account.';
  }

  @override
  String get wsfSwitchAccount => 'Switch account';

  @override
  String get wsfContinueGoogle => 'Continue with Google';

  @override
  String get wsfContinueApple => 'Continue with Apple';

  @override
  String get wsfAfterLogin =>
      'After signing in, you\'ll come right back to this invitation.';

  @override
  String wsfSlideToJoinName(String name) {
    return 'Slide to join $name';
  }

  @override
  String get wsfSlideAltHint =>
      'You can tap the round button instead of sliding.';

  @override
  String get wsfStepSignIn => '1 · Sign in';

  @override
  String wsfWelcomeTo(String name) {
    return 'Welcome to $name!';
  }

  @override
  String wsfJoinedText(String role, String inviter) {
    return 'You\'re $role. $inviter has been told you joined.';
  }

  @override
  String wsfInvitedYou(String inviter) {
    return '$inviter invited you';
  }

  @override
  String wsfMemberCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get wsfJoinAsRole => 'YOU\'LL JOIN AS';

  @override
  String get wsfLinkValid6 => 'The link is valid for 6 more days';

  @override
  String get wsfSlideOrTap => 'Slide or tap to join';

  @override
  String get wsfClose => 'Close';

  @override
  String get wsfBack => 'Back';

  @override
  String get wsfRoleDescOwner =>
      'Manages everything: members, plan, deleting the workspace, transferring ownership.';

  @override
  String get wsfRoleDescAdmin =>
      'Manages members and shared settings; can\'t delete the workspace.';

  @override
  String get wsfRoleDescEditor =>
      'Creates, edits and deletes notes, events and tasks.';

  @override
  String get wsfRoleDescCommenter =>
      'Reads everything and comments; can\'t edit content.';

  @override
  String get wsfRoleDescViewer => 'Read-only.';

  @override
  String get wsfAbilityCommenterYes1 => 'Read everything and comment';

  @override
  String get wsfAbilityCommenterNo1 => 'Edit content';

  @override
  String get wsfAbilityViewerYes1 => 'Read notes and calendar';

  @override
  String get wsfAbilityViewerNo1 => 'Comment or edit';

  @override
  String get wsfAbilityEditYes1 => 'View and edit every note';

  @override
  String get wsfAbilityEditYes2 => 'Create calendar events, assign tasks';

  @override
  String get wsfAbilityEditNo1 => 'Invite or remove members';

  @override
  String get edVerChip => 'History';

  @override
  String get edVerBack => 'Back';

  @override
  String get edVerRetry => 'Try again';

  @override
  String get edVerListTitle => 'Version history';

  @override
  String get edVerLoadError => 'Couldn\'t load version history';

  @override
  String get edVerLoadErrorText =>
      'Check your connection and try again. History may not be available in this version.';

  @override
  String get edVerCurrent => 'Current version';

  @override
  String get edVerFirst => 'First version';

  @override
  String get edVerNoChange => 'No content changes';

  @override
  String get edVerViewOnlyNote =>
      'Viewers and commenters can view and compare, but can\'t restore.';

  @override
  String get edVerUnknownAuthor => 'Former member';

  @override
  String get edVerViewTitle => 'Version';

  @override
  String get edVerTabContent => 'Content';

  @override
  String get edVerTabDiff => 'Compared with current';

  @override
  String get edVerOldBanner =>
      'You\'re viewing an old version — read-only, the current note isn\'t changed.';

  @override
  String get edVerCurrentBanner => 'This is the note\'s current version.';

  @override
  String get edVerViewerNote =>
      'You can only view this version; there\'s no restore button.';

  @override
  String get edVerRestore => 'Restore this version';

  @override
  String get edVerNotFoundTitle => 'Version not found';

  @override
  String get edVerNotFoundText => 'This version is no longer in the history.';

  @override
  String get edVerToHistory => 'Back to history';

  @override
  String get edVerUntitled => 'Untitled note';

  @override
  String get edVerEmptyBlock => '(empty)';

  @override
  String get edVerTableBlock => 'Table';

  @override
  String get edVerDiffNone => 'No difference from the current version.';

  @override
  String get edVerDiffTitleChanged => 'Title changed';

  @override
  String get edVerKindChanged => 'type changed';

  @override
  String get edVerDoneChanged => 'status changed';

  @override
  String get edVerReordered => 'The order of blocks changed.';

  @override
  String get edVerRestoreTitle => 'Restore version';

  @override
  String get edVerRestoreHeadline => 'Restoring creates a new version.';

  @override
  String get edVerRestoreSafe =>
      'The current version isn\'t deleted and the history stays intact.';

  @override
  String get edVerCardCurrent => 'Current version';

  @override
  String get edVerCardSource => 'Version to restore';

  @override
  String get edVerCardNew => 'New version · restored by you';

  @override
  String get edVerNeedsNetwork =>
      'You need a network connection to restore. You\'re offline, so the button is temporarily locked.';

  @override
  String get edVerAlreadyCurrent =>
      'This is already the current version, so there\'s nothing to restore.';

  @override
  String get edVerForbidden =>
      'Only editors and above can restore. You can still view and compare versions.';

  @override
  String get edVerCancel => 'Cancel';

  @override
  String get edVerConfirm => 'Restore';

  @override
  String get edVerBusy => 'Restoring…';

  @override
  String get edVerClose => 'Close';

  @override
  String get edVerFailed => 'Couldn\'t restore. Try again later.';

  @override
  String get edVerDoneTitle => 'Restored';

  @override
  String get edVerToNote => 'Back to note';

  @override
  String get edVerSeeHistory => 'View history';

  @override
  String get edVerCompareChip => 'Compare';

  @override
  String get edVerInfo =>
      'Versions are saved automatically at checkpoints, with the names of the people who edited. Tap one to view it.';

  @override
  String get edVerFilterAll => 'All';

  @override
  String get edVerFilterNamed => 'Named';

  @override
  String get edVerNamedEmpty =>
      'No versions have been named yet. Open one and tap “Name”.';

  @override
  String get edVerMenuOptions => 'Version options';

  @override
  String get edVerMenuView => 'View this version';

  @override
  String get edVerMenuCompare => 'Compare with current';

  @override
  String get edVerScrubChip => 'Timeline';

  @override
  String get edVerNotNamed => 'Unnamed';

  @override
  String get edVerNameAdd => 'Name it';

  @override
  String get edVerNameEdit => 'Rename';

  @override
  String get edVerNameTitleNew => 'Name this version';

  @override
  String get edVerNameTitleEdit => 'Rename version';

  @override
  String get edVerNameTitleView => 'Version name';

  @override
  String get edVerNameHint => 'Name (up to 40 characters)';

  @override
  String get edVerNameSuggest => 'Suggestions';

  @override
  String get edVerNameSave => 'Save name';

  @override
  String get edVerNameBusy => 'Saving…';

  @override
  String get edVerNameRemove => 'Remove name';

  @override
  String get edVerNameHelp => 'Naming a version doesn\'t change its content.';

  @override
  String get edVerNameViewerNote =>
      'You can see version names, but only editors and above can add, edit or remove them.';

  @override
  String get edVerNameNeedsNetwork =>
      'You need a network connection to name it. You\'re offline.';

  @override
  String get edVerNameFailed => 'Couldn\'t save the name. Try again later.';

  @override
  String get edVerNameForbidden => 'Only editors and above can name versions.';

  @override
  String get edVerCompareTitle => 'Compare two versions';

  @override
  String get edVerCompareModeUnified => 'Unified by line';

  @override
  String get edVerCompareModeColumns => 'Two columns';

  @override
  String get edVerCompareFrom => 'From (older)';

  @override
  String get edVerCompareTo => 'To (newer)';

  @override
  String get edVerComparePick => 'Choose a version';

  @override
  String get edVerCompareSame => 'No differences';

  @override
  String get edVerCompareSameText => 'The two versions are identical.';

  @override
  String get edVerCompareBefore => 'Before';

  @override
  String get edVerCompareAfter => 'After';

  @override
  String get edVerCompareNeedTwo =>
      'You need at least two versions to compare.';

  @override
  String get edVerScrubTitle => 'Timeline';

  @override
  String get edVerScrubHint => 'Drag to see the note at each point in time';

  @override
  String get edVerScrubOpen => 'View details of this version';

  @override
  String get edVerScrubSingle => 'This note has only one version.';

  @override
  String get edVerScrubSliderLabel => 'Choose a version by time';

  @override
  String get edVerNameSuggestions1 => 'Sent to client';

  @override
  String get edVerNameSuggestions2 => 'Before the meeting';

  @override
  String get edVerNameSuggestions3 => 'Finalized';

  @override
  String get edVerNameSuggestions4 => 'Final version';

  @override
  String get edVerNameSuggestions5 => 'For sharing';

  @override
  String edVerRestoredFrom(String when) {
    return 'Restored from $when';
  }

  @override
  String get edVerSummaryTitle => 'title changed';

  @override
  String edVerSummaryAdded(int n) {
    return '$n added';
  }

  @override
  String edVerSummaryRemoved(int n) {
    return '$n removed';
  }

  @override
  String edVerSummaryChanged(int n) {
    return '$n edited';
  }

  @override
  String get edVerSummarySep => ', ';

  @override
  String edVerRowLabel(String when, String author, String summary) {
    return '$when, $author, $summary';
  }

  @override
  String edVerRowLabelCurrent(String when, String author, String summary) {
    return 'Current version, $when, $author, $summary';
  }

  @override
  String edVerDiffSummary(int a, int r, int c) {
    return 'Compared with current: $a added, $r removed, $c edited';
  }

  @override
  String edVerBlockAdded(String text) {
    return 'Added: $text';
  }

  @override
  String edVerBlockRemoved(String text) {
    return 'Removed: $text';
  }

  @override
  String edVerDoneHeadline(String when) {
    return 'New version created from $when';
  }

  @override
  String edVerDoneText(String when) {
    return 'The version before restoring ($when) is still in the history. Restored by mistake? Open the history and restore that version again.';
  }

  @override
  String edVerCompareSummary(int a, int r, int c) {
    return '+$a added · −$r removed · ~$c edited';
  }

  @override
  String edVerScrubPosition(int i, int n) {
    return 'Version $i/$n';
  }

  @override
  String edVerScrubDeltaFirst(int d) {
    return 'First version · $d blocks';
  }

  @override
  String edVerScrubDelta(int d) {
    return '$d blocks changed';
  }

  @override
  String get edFmtTouchBlockFirst => 'Tap a block first';

  @override
  String get edFmtStyleButton => 'Text style and highlight';

  @override
  String get edInlineBold => 'Bold';

  @override
  String get edInlineItalic => 'Italic';

  @override
  String get edInlineUnderline => 'Underline';

  @override
  String get edInlineSelectFirst => 'Select some text first';

  @override
  String get edFmtStyleTitle => 'Text style and highlight';

  @override
  String get edFmtStyleHint =>
      'Choose a style and highlight color for the selected block (the whole block is highlighted).';

  @override
  String get edFmtStyleSection => 'Text style (applies to the selected block)';

  @override
  String get edFmtHighlightSection => 'Highlight color';

  @override
  String get edFmtStyleHeading => 'Heading';

  @override
  String get edFmtStyleSubheading => 'Subheading';

  @override
  String get edFmtStyleBody => 'Body';

  @override
  String get edFmtStyleMono => 'Monospace';

  @override
  String get edFmtNoHighlight => 'No highlight';

  @override
  String get edFmtClose => 'Done';

  @override
  String get edFmtTableButton => 'Insert table';

  @override
  String get edFmtAddRow => 'Row';

  @override
  String get edFmtAddCol => 'Column';

  @override
  String get edFmtDelRow => 'Delete row';

  @override
  String get edFmtDelCol => 'Delete column';

  @override
  String get edFmtAddRowLabel => 'Add a row after the selected row';

  @override
  String get edFmtAddColLabel => 'Add a column after the selected column';

  @override
  String get edFmtOptions => 'Table options';

  @override
  String get edFmtHeaderRow => 'First row is a header';

  @override
  String get edFmtDeleteTable => 'Delete table';

  @override
  String get edFmtTableHint =>
      'Tap a cell to edit. New rows and columns are inserted after the selected cell. Up to 6 columns and 20 rows.';

  @override
  String get edFmtMaxRows => 'Up to 20 rows';

  @override
  String get edFmtMaxCols => 'Up to 6 columns';

  @override
  String get edFmtMinRows => 'A table needs at least 1 row';

  @override
  String get edFmtMinCols => 'A table needs at least 1 column';

  @override
  String get edFmtHighlightNames1 => 'Yellow';

  @override
  String get edFmtHighlightNames2 => 'Green';

  @override
  String get edFmtHighlightNames3 => 'Blue';

  @override
  String get edFmtHighlightNames4 => 'Red';

  @override
  String get edFmtHighlightNames5 => 'Orange';

  @override
  String edFmtHighlightLabel(String color) {
    return 'Highlight $color';
  }

  @override
  String edFmtSize(int rows, int cols) {
    return '$rows rows × $cols columns';
  }

  @override
  String edFmtCellLabel(int row, int col) {
    return 'Row $row, column $col';
  }

  @override
  String edFmtTableLabel(int rows, int cols) {
    return 'Table with $rows rows and $cols columns';
  }

  @override
  String get edDueTitle => 'Checklist with due dates';

  @override
  String get edDueBack => 'Back to note';

  @override
  String get edDueChip => 'Due tasks';

  @override
  String get edDueLoadError => 'Couldn\'t open the note';

  @override
  String get edDueRetry => 'Try again';

  @override
  String get edDueEmptyTitle => 'No tasks yet';

  @override
  String get edDueEmptyText =>
      'Add a \"To-do\" block in the note, then come back here to set due dates and reminders.';

  @override
  String get edDueInfo =>
      'Tasks with due dates appear in the Calendar\'s due tasks and remind you at the time you choose.';

  @override
  String get edDueNoDue => 'No due date';

  @override
  String get edDueUntitled => 'Task without text';

  @override
  String get edDueViewOnly =>
      'You can only view or comment, so you can\'t set due dates.';

  @override
  String get edDueViewOnlyToast => 'Only editors and above can set due dates.';

  @override
  String get edDueFailed => 'Couldn\'t set the due date. Try again later.';

  @override
  String get edDueSaved => 'Due date saved';

  @override
  String get edDueGateTitle => 'Notifications are off';

  @override
  String get edDueGateText =>
      'Some tasks have reminders but notifications are off, so reminders aren\'t being sent.';

  @override
  String get edDueGateAction => 'Turn on notifications';

  @override
  String get edDueRemindUnavailable =>
      'Reminders aren\'t available in this version. Due dates still show on the Calendar.';

  @override
  String get edDueStateDone => 'done';

  @override
  String get edDueStateOverdue => 'overdue';

  @override
  String get edDueStateToday => 'today';

  @override
  String get edDueStateUpcoming => 'upcoming';

  @override
  String get edDueStateNone => 'no due date';

  @override
  String edDueChipCount(int n) {
    return 'Due tasks · $n';
  }

  @override
  String edDueTotal(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String edDueToday(int n) {
    return '$n today';
  }

  @override
  String edDueOverdue(int n) {
    return '$n overdue';
  }

  @override
  String edDueDone(int n) {
    return '$n done';
  }

  @override
  String get edDueRemindOnTime => 'remind at the due time';

  @override
  String get edDueRemindHour => 'remind 1 hour before';

  @override
  String edDueRemindMinutes(int m) {
    return 'remind $m minutes before';
  }

  @override
  String edDueRowLabel(String title, String due, String state) {
    return '$title, due $due, $state';
  }

  @override
  String edDueRowLabelRemind(
    String title,
    String due,
    String state,
    String remind,
  ) {
    return '$title, due $due, $state, $remind';
  }

  @override
  String get edExpChip => 'Export';

  @override
  String get edExpBack => 'Back';

  @override
  String get edExpTitle => 'Export note';

  @override
  String get edExpLoadError => 'Couldn\'t open the note';

  @override
  String get edExpRetry => 'Try again';

  @override
  String get edExpFormat => 'Format';

  @override
  String get edExpMarkdown => 'Markdown';

  @override
  String get edExpText => 'Text';

  @override
  String get edExpPdf => 'PDF';

  @override
  String get edExpPdfUnavailable =>
      'PDF isn\'t available in this version (no PDF generator yet). Use Markdown or Text.';

  @override
  String get edExpOfflineOk => 'Created right on this device, works offline.';

  @override
  String get edExpNotIncluded =>
      'Comments and attachments aren\'t included in the exported file.';

  @override
  String get edExpCreate => 'Create file';

  @override
  String get edExpCreating => 'Creating file…';

  @override
  String get edExpDone => 'File created';

  @override
  String get edExpShare => 'Share';

  @override
  String get edExpShareUnavailable =>
      'File sharing isn\'t available in this version.';

  @override
  String get edExpShared => 'File sent to the share dialog';

  @override
  String get edExpShareFailed => 'Couldn\'t share the file.';

  @override
  String get edExpAgain => 'Export again with other options';

  @override
  String get edExpPreviewTitle => 'Preview';

  @override
  String get edExpUntitled => 'Untitled note';

  @override
  String get edMeetTitle => 'Meeting mode';

  @override
  String get edMeetBack => 'Back';

  @override
  String get edMeetFinish => 'End';

  @override
  String get edMeetOffline =>
      'Offline — quick notes are still saved on this device';

  @override
  String get edMeetViewerNotice =>
      'You can see the meeting timer; recording decisions and tasks needs edit access.';

  @override
  String get edMeetDecision => 'Record a decision';

  @override
  String get edMeetAddTask => 'Add a task';

  @override
  String get edMeetNext => 'Next item';

  @override
  String get edMeetFinishMeeting => 'End the meeting';

  @override
  String get edMeetPause => 'Pause';

  @override
  String get edMeetResume => 'Resume';

  @override
  String get edMeetPaused => 'Paused';

  @override
  String get edMeetDecisionTitle => 'Record a decision';

  @override
  String get edMeetDecisionHint => 'What was decided?';

  @override
  String get edMeetDecisionField => 'Decision text';

  @override
  String get edMeetRecord => 'Record';

  @override
  String get edMeetCancel => 'Cancel';

  @override
  String get edMeetTaskTitle => 'Add a task';

  @override
  String get edMeetTaskHint => 'Task to do';

  @override
  String get edMeetTaskField => 'Task text';

  @override
  String get edMeetAssignTo => 'Assign to';

  @override
  String get edMeetNobody => 'Unassigned';

  @override
  String get edMeetDue => 'Due';

  @override
  String get edMeetNoDue => 'No due date';

  @override
  String get edMeetToday => 'Today';

  @override
  String get edMeetTomorrow => 'Tomorrow';

  @override
  String get edMeetInAWeek => 'In 7 days';

  @override
  String get edMeetSummaryTitle => 'Meeting summary';

  @override
  String get edMeetShare => 'Share';

  @override
  String get edMeetSaveToNote => 'Save to note';

  @override
  String get edMeetSavedToNote => 'Saved to the note';

  @override
  String get edMeetDone => 'Done';

  @override
  String get edMeetExitTitle => 'Leave meeting mode?';

  @override
  String get edMeetExitBody =>
      'Decisions and tasks you recorded stay in the note.';

  @override
  String get edMeetStay => 'Stay';

  @override
  String get edMeetLeave => 'Leave';

  @override
  String get edMeetLoadError => 'Couldn\'t open the meeting note';

  @override
  String get edMeetRetry => 'Try again';

  @override
  String get edMeetCopied => 'Summary copied';

  @override
  String get edMeetDecisionSaved => 'Decision recorded';

  @override
  String get edMeetTaskSaved => 'Task added';

  @override
  String get edMeetAgenda => 'Agenda';

  @override
  String get edMeetToEventTitle => 'Text to event';

  @override
  String get edMeetToEventOffline =>
      'Offline — the event is saved on this device and syncs when you\'re online';

  @override
  String get edMeetToEventHint =>
      'Tap a dotted-underline phrase to create an event. Analyzed only on your device.';

  @override
  String get edMeetToEventViewer =>
      'Only people with edit access can create events.';

  @override
  String get edMeetNoMatch => 'No date or time found in this note.';

  @override
  String get edMeetFound => 'Dates and times found';

  @override
  String get edMeetSheetTitle => 'Create an event from the note?';

  @override
  String get edMeetEventName => 'Event name';

  @override
  String get edMeetDuration => 'Duration';

  @override
  String get edMeetColor => 'Color';

  @override
  String get edMeetSkip => 'Skip';

  @override
  String get edMeetCreate => 'Create event';

  @override
  String get edMeetAskTime => 'What time?';

  @override
  String get edMeetNoTimeNote =>
      'The text has no time, so it\'s set to 09:00; you can change it later.';

  @override
  String get edMeetView => 'View';

  @override
  String get edMeetSavedOffline =>
      'Saved on this device, will sync when you\'re online';

  @override
  String get edMeetEmptyName => 'Give the event a name';

  @override
  String edMeetItemOf(int i, int n) {
    return 'Item $i/$n';
  }

  @override
  String edMeetPlanned(int minutes) {
    return 'Planned $minutes min';
  }

  @override
  String edMeetOver(String clock) {
    return 'Over time $clock';
  }

  @override
  String edMeetCounts(int d, int t) {
    String _temp0 = intl.Intl.pluralLogic(
      d,
      locale: localeName,
      other: '$d decisions',
      one: '1 decision',
    );
    String _temp1 = intl.Intl.pluralLogic(
      t,
      locale: localeName,
      other: '$t tasks',
      one: '1 task',
    );
    return '$_temp0 · $_temp1 recorded';
  }

  @override
  String edMeetAssigneeChip(String name) {
    return 'Assign to $name';
  }

  @override
  String edMeetCreatedEvent(String title) {
    return 'Event “$title” created';
  }

  @override
  String edMeetHitLabel(String text) {
    return 'Create an event from “$text”';
  }

  @override
  String get edMeetMinutes1h => '1 hour';

  @override
  String edMeetMinutesHours(int h) {
    return '$h hours';
  }

  @override
  String edMeetMinutesMin(int m) {
    return '$m min';
  }

  @override
  String get edEvnBadge => 'From an event · auto-updated';

  @override
  String get edEvnOpenEvent => 'Open event';

  @override
  String get edEvnWhoCanView => 'Who can view and edit';

  @override
  String get edEvnSeries => 'Shared note for the whole series';

  @override
  String get edEvnAccessTitle => 'Who can view and edit';

  @override
  String get edEvnAccessBack => 'Back to note';

  @override
  String get edEvnAccessIntro =>
      'View and edit access follows each person\'s role in the workspace, not the event\'s invitee list.';

  @override
  String get edEvnAccessNote =>
      'People invited to the event only get notifications; being invited doesn\'t change their access to this note.';

  @override
  String get edEvnAccessNotMember =>
      'People outside the workspace can\'t see this note, even if invited to the event.';

  @override
  String get edEvnMe => 'You';

  @override
  String get edEvnInEvent => 'In the event';

  @override
  String get edEvnCanView => 'View';

  @override
  String get edEvnCanComment => 'Comment';

  @override
  String get edEvnCanEdit => 'Edit';

  @override
  String get edEvnLoadError => 'Couldn\'t load the member list';

  @override
  String get edEvnRetry => 'Try again';

  @override
  String get edEvnNoMembers => 'No members yet.';

  @override
  String get edEvnNone => 'No access';

  @override
  String get edEvnOfflineTitle => 'This note\'s data isn\'t here yet';

  @override
  String get edEvnOfflineText =>
      'This note hasn\'t been downloaded to this device and you\'re offline, so it can\'t open. It isn\'t an empty note — the content is still safe on the server.';

  @override
  String get edEvnOfflineAction => 'Try loading again';

  @override
  String get edEvnOfflineBack => 'Back to the notes list';

  @override
  String edEvnOrdinal(int n) {
    return 'Occurrence $n of the series';
  }

  @override
  String get edEvnAttendeesNone => 'No one invited';

  @override
  String edEvnAttendees(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people invited',
      one: '1 person invited',
    );
    return '$_temp0';
  }

  @override
  String edEvnRowLabel(String name, String role, String perms) {
    return '$name, $role: $perms';
  }

  @override
  String get edLockChip => 'Lock';

  @override
  String get edLockChipOn => 'Locked';

  @override
  String get edLockBack => 'Back';

  @override
  String get edLockTitle => 'Lock note';

  @override
  String get edLockSwitchLabel => 'Lock this note';

  @override
  String get edLockSwitchSub => 'Only this note, other notes aren\'t affected';

  @override
  String get edLockHideLabel => 'Hide preview in the list';

  @override
  String get edLockHideSub =>
      'Also hidden from search results (the title still shows)';

  @override
  String get edLockRelockLabel => 'Lock again after';

  @override
  String get edLockInfoOff =>
      'Turn on to require authentication each time you open this note.';

  @override
  String get edLockInfoOn =>
      'Open with Face ID/fingerprint or the device passcode. Content is hidden when the app goes to the background, so the app switcher doesn\'t reveal the note. This setting applies only on this device.';

  @override
  String get edLockUnavailable =>
      'Note lock isn\'t available in this version (device authentication isn\'t connected yet).';

  @override
  String get edLockOffTitle => 'Turn off lock for this note?';

  @override
  String get edLockOffText =>
      'The note will show its preview again in the list and in search.';

  @override
  String get edLockKeep => 'Keep lock';

  @override
  String get edLockTurnOff => 'Turn off lock';

  @override
  String get edLockLockedTitle => 'Note is locked';

  @override
  String get edLockLockedText => 'Authenticate to see the content.';

  @override
  String get edLockUnlock => 'Open with biometrics';

  @override
  String get edLockAuthenticating => 'Authenticating…';

  @override
  String get edLockFailed => 'Not recognized. Please try again.';

  @override
  String get edLockTooMany =>
      'Wrong more than 3 times. Try again in 30 seconds.';

  @override
  String get edLockUnavailableAuth =>
      'Device authentication isn\'t set up, so this note can\'t be opened.';

  @override
  String get edViewBack => 'Back to note';

  @override
  String get edViewLoadError => 'Couldn\'t open the note';

  @override
  String get edViewRetry => 'Try again';

  @override
  String get edViewFindChip => 'Find in note';

  @override
  String get edViewFindHint => 'Find in note';

  @override
  String get edViewNone => 'None';

  @override
  String get edViewPrev => 'Previous result';

  @override
  String get edViewNext => 'Next result';

  @override
  String get edViewMatchCase => 'Match case';

  @override
  String get edViewClear => 'Clear search';

  @override
  String get edViewFindEmptyDoc => 'This note has no content to search yet.';

  @override
  String get edViewCollapseChip => 'Collapse/expand sections';

  @override
  String get edViewCollapseTitle => 'Collapse/expand sections';

  @override
  String get edViewExpandAll => 'Expand all';

  @override
  String get edViewCollapseAll => 'Collapse all';

  @override
  String get edViewCollapseNote =>
      'Collapsed state is remembered only on your device and doesn\'t affect others in a shared note.';

  @override
  String get edViewNoSectionsTitle => 'No sections to collapse yet';

  @override
  String get edViewNoSectionsText =>
      'Add section headings in the note to collapse or expand each part.';

  @override
  String edViewCountLabel(int i, int total) {
    return 'Result $i of $total';
  }

  @override
  String edViewHidden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines hidden',
      one: '1 line hidden',
    );
    return '$_temp0';
  }

  @override
  String edViewCollapseSection(String title) {
    return 'Collapse section $title';
  }

  @override
  String edViewExpandSection(String title) {
    return 'Expand section $title';
  }

  @override
  String get edLinksTitle => 'Links between notes';

  @override
  String get edLinksChip => 'Links';

  @override
  String get edLinksBack => 'Back to note';

  @override
  String get edLinksLoadError => 'Couldn\'t load links';

  @override
  String get edLinksRetry => 'Try again';

  @override
  String get edLinksOutTitle => 'Links in this note';

  @override
  String get edLinksOutEmpty =>
      'This note doesn\'t link to any note yet. Add one with the button below or type [[Note name]].';

  @override
  String get edLinksGone => 'Note no longer exists (deleted or renamed)';

  @override
  String get edLinksAdd => 'Add link';

  @override
  String get edLinksPickTitle => 'Choose a note to link';

  @override
  String get edLinksPickEmpty => 'There are no other notes to link yet.';

  @override
  String get edLinksAdded => 'Link added at the end of the note';

  @override
  String get edLinksAddFailed => 'Couldn\'t add the link. Try again later.';

  @override
  String get edLinksViewOnly =>
      'You can only view or comment, so you can\'t add links.';

  @override
  String get edLinksHint =>
      'Type [[Note name]] in a note to link it. The mentioned note will show a \"Mentioned in\" section.';

  @override
  String get edLinksBackEmpty => 'No note mentions this note yet.';

  @override
  String edLinksBackTitle(int n) {
    return 'Mentioned in $n';
  }

  @override
  String edLinksOpen(String title) {
    return 'Open note $title';
  }

  @override
  String edLinksGoneLabel(String title) {
    return 'Link to $title: the note no longer exists';
  }

  @override
  String edLinksBackLabel(String title, String snippet) {
    return 'Mentioned in $title: $snippet';
  }

  @override
  String get edPresMe => 'You';

  @override
  String get edPresTyping => 'Typing';

  @override
  String get edPresViewing => 'Viewing';

  @override
  String get edPresBarFew =>
      'Their avatars show at the top of the note. When they leave, the avatars disappear.';

  @override
  String get edPresOffline =>
      'You\'re offline, so the app doesn\'t show who\'s viewing and doesn\'t report an error. You can still read and edit as usual; all changes merge when you\'re online.';

  @override
  String get edPresUnavailableTitle => 'Can\'t see who has the note open';

  @override
  String get edPresUnavailableText =>
      'This feature isn\'t available in this version. You can still read and edit the note as usual.';

  @override
  String get edPresLockedTitle => 'The note is locked';

  @override
  String get edPresLockedText => 'Unlock the note to see who has it open.';

  @override
  String get edPresBarHint => 'Tap to see all names';

  @override
  String edPresTitle(int total) {
    return 'Viewing · $total';
  }

  @override
  String edPresBarMany(int n) {
    return 'The note bar only has room for a few avatars — “+$n” is everyone else. The list below shows every name.';
  }

  @override
  String get edEdChipViewer => 'View only';

  @override
  String get edEdChipCommenter => 'Comment only';

  @override
  String get edEdBannerViewer =>
      'View only: you can read this note but can\'t edit it.';

  @override
  String get edEdBannerCommenter =>
      'You can read and comment, but can\'t edit the content yet.';

  @override
  String get edEdCheckBlocked =>
      'You only have view access, so you can\'t change this box';

  @override
  String get edEdRejectedTitle => 'Your changes were rejected';

  @override
  String get edEdRejectedText =>
      'Your access was lowered while you were offline. Your draft is still kept on this device so you can copy it.';

  @override
  String get edEdDraftCaption => 'Draft on this device';

  @override
  String get edEdCopyDraft => 'Copy draft';

  @override
  String get edEdDraftCopied => 'Draft copied';

  @override
  String get edEdRejectedDetails => 'Rejection details';

  @override
  String get edEdOutline => 'Outline';

  @override
  String get edEdOutlineClose => 'Close';

  @override
  String get edEdToTop => 'Go to top of note';

  @override
  String get edEdToBottom => 'Go to bottom of note';

  @override
  String edEdSectionNow(String title) {
    return 'In section $title';
  }

  @override
  String edEdWords(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String edEdReadMinutes(int m) {
    return '~$m min read';
  }

  @override
  String edEdOutlineItem(String title) {
    return 'Go to section $title';
  }

  @override
  String edEdAttachmentsChip(int n) {
    return 'Attachments · $n';
  }

  @override
  String edEdImagesChip(int n) {
    return 'Photos · $n';
  }

  @override
  String get edEdCommentsChipEmpty => 'Comments';

  @override
  String edEdCommentsChip(int n) {
    return 'Comments · $n';
  }

  @override
  String edEdBlockComments(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Paragraph has $n comments',
      one: 'Paragraph has 1 comment',
    );
    return '$_temp0';
  }

  @override
  String edEdCommentsUnresolved(int n) {
    return 'Comments, $n unresolved';
  }

  @override
  String get edPageSaveBeforeAssign => 'Save the note before assigning a task.';

  @override
  String get edPageTodo => 'To-do';

  @override
  String get edPageNoAccessTitle => 'You don\'t have access to this note';

  @override
  String get edPageNoAccessText =>
      'Ask the workspace owner or an admin to invite you.';

  @override
  String get edPageToNotesList => 'Back to the notes list';

  @override
  String get edPageOpenFailTitle => 'Couldn\'t open the note';

  @override
  String get edPageOpenFailText =>
      'The connection may be weak. The copy saved on this device isn\'t lost. Try again when you\'re online.';

  @override
  String get edPageRetry => 'Try again';

  @override
  String get edPageTitleHint => 'Title';

  @override
  String get edPageNewNote => 'New note';

  @override
  String get edPageOfflineBanner =>
      'Offline — you can still edit, changes merge when you\'re online';

  @override
  String get edPageTapBlockFirst => 'Tap a block first';

  @override
  String get edPageBackToList => 'Back to the notes list';

  @override
  String get edPageSaved => 'Saved';

  @override
  String get edPageSaving => 'Saving…';

  @override
  String get edPageSavedLocal => 'Saved on this device';

  @override
  String get edPageSaveFailed => 'Couldn\'t save · Try again';

  @override
  String get edPageNewVersionPick => 'New version · Choose';

  @override
  String edPageSaveStatus(String label) {
    return 'Save status: $label';
  }

  @override
  String get edPageRetrySave => 'Retry saving';

  @override
  String get edPagePickVersionToKeep => 'Choose which version to keep';

  @override
  String edPageTasksProgress(int done, int total) {
    return '$done/$total tasks';
  }

  @override
  String get edPageHeadingHint => 'Section heading';

  @override
  String get edPageSubheadingHint => 'Subheading';

  @override
  String get edPageMonoHint => 'Code or monospaced text';

  @override
  String get edPageBodyHint => 'Write something…';

  @override
  String get edPageUncheckTask => 'Uncheck task';

  @override
  String get edPageCheckTask => 'Mark task as done';

  @override
  String get edPageAssignTask => 'Assign task';

  @override
  String get edPageParagraph => 'Paragraph';

  @override
  String get edPageAddBlock => 'Add block';

  @override
  String get edPageMoveUp => 'Move block up';

  @override
  String get edPageMoveDown => 'Move block down';

  @override
  String get edMoreChip => 'More';

  @override
  String get edMoreTitle => 'More actions';

  @override
  String get edPageDeleteBlock => 'Delete block';

  @override
  String get edPageEditedElsewhere => 'The note was edited elsewhere';

  @override
  String get edPageNotSaved => 'Couldn\'t save';

  @override
  String get edPageLeaveConflictText =>
      'Your changes aren\'t saved. Leaving now will discard them.';

  @override
  String get edPageLeaveFailText =>
      'Your latest changes couldn\'t be saved. Leaving now will lose the unsaved part.';

  @override
  String get edPageStay => 'Stay';

  @override
  String get edPageLeaveDiscard => 'Leave and discard';

  @override
  String edPageRemoteTitleAsk(String remoteTitle) {
    return 'The new version is titled “$remoteTitle”. Which one do you want to keep?';
  }

  @override
  String get edPageKeepMine => 'Keep my version';

  @override
  String get edPageUseNew => 'Use the new version';

  @override
  String get edPageLater => 'Later';

  @override
  String get navNotes => 'Notes';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navSettings => 'Settings';

  @override
  String get wsfPermView => 'View notes, calendar and tasks';

  @override
  String get wsfPermComment => 'Comment';

  @override
  String get wsfPermEdit => 'Create, edit and delete notes, events and tasks';

  @override
  String get wsfPermInfo => 'Rename the workspace and change its color';

  @override
  String get wsfPermManage => 'Invite members and change their roles';

  @override
  String get wsfPermTransfer => 'Transfer ownership';

  @override
  String get wsfPermDelete => 'Delete the workspace';

  @override
  String get wsfPermManageNote =>
      'Admins can only change the roles Editor, Commenter and Viewer; they can\'t touch the Owner or other Admins.';

  @override
  String get errTaskBlockMissing =>
      'Couldn\'t find the task block in the note.';

  @override
  String get errTaskBlockOnly =>
      'Tasks can only be assigned from a to-do block.';

  @override
  String get errTaskNeedsText => 'Enter the task text before assigning it.';

  @override
  String get errAssigneeGone => 'The assignee is no longer in the workspace.';

  @override
  String get errOnePeriodType => 'Choose only one type of due date.';

  @override
  String get errDueNeedsTz => 'A due time needs a time zone.';

  @override
  String get errPickDue => 'Choose a due date for the task.';

  @override
  String get errNoPermMeetingNote =>
      'You don\'t have permission to create a note for the meeting';

  @override
  String get errItemDeletedElsewhere =>
      'This item was deleted on another device. Nothing was saved.';

  @override
  String get errEventNotFoundDeleted =>
      'Couldn\'t find the event (it may have been deleted).';

  @override
  String get errOccurrenceHasNote => 'This meeting already has a note.';

  @override
  String get errNoteSaveRetryOnline =>
      'Couldn\'t save the note. Try again when you\'re online.';

  @override
  String get errNoteLinkFailed => 'Couldn\'t attach the note to the meeting.';

  @override
  String get errNoPermAttachNote =>
      'You don\'t have permission to attach notes';

  @override
  String get errNoPermDetachNote =>
      'You don\'t have permission to detach notes';

  @override
  String get errEventNotFound => 'Couldn\'t find the event.';

  @override
  String get errEventHasNote => 'This event already has a note.';

  @override
  String get errNoPermCreateEvent =>
      'You don\'t have permission to create events';

  @override
  String get errNoPermEditEvent => 'You don\'t have permission to edit events';

  @override
  String get errNoPermDeleteEvent =>
      'You don\'t have permission to delete events';

  @override
  String get errNoPermRestoreEvent =>
      'You don\'t have permission to restore events';

  @override
  String get errEndAfterStart => 'The end time must be after the start time.';

  @override
  String get errCalendarNotLoaded =>
      'The calendar hasn\'t finished loading, try again in a moment.';

  @override
  String get errEventSaveFailed =>
      'Couldn\'t save the event. Check your connection and try again.';

  @override
  String get errEventDeleteFailed =>
      'Couldn\'t delete the event. Check your connection and try again.';

  @override
  String get errEventRestoreFailed =>
      'Couldn\'t restore the event. Check your connection and try again.';

  @override
  String get errNoPermMeetingNotes =>
      'You don\'t have permission to take notes for the meeting';

  @override
  String get errWriteOneLine => 'Write at least one line';

  @override
  String get errNoPermEditNote =>
      'You don\'t have permission to edit this note';

  @override
  String get errNoPermEditTemplate =>
      'You don\'t have permission to edit templates';

  @override
  String get errOnlyTeamTemplates =>
      'Only your team\'s templates can be edited';

  @override
  String get errActionFailed =>
      'Couldn\'t do that. Check your connection and try again.';

  @override
  String get errCannotShareNote => 'This note can\'t be shared';

  @override
  String get errPublicLinkOnPerm =>
      'Only the Owner or an Admin can turn on the public link';

  @override
  String get errPublicLinkOnNet =>
      'You need a network connection to turn on the public link';

  @override
  String get errPublicLinkOffPerm =>
      'Only the Owner or an Admin can turn off the public link';

  @override
  String get errLinkCreateNet =>
      'You need a network connection to create a link';

  @override
  String get errPublicLinkOffNet =>
      'You need a network connection to turn off the public link';

  @override
  String get errNoPermEditFolder =>
      'You don\'t have permission to edit folders';

  @override
  String get errNoPermEditTag => 'You don\'t have permission to edit tags';

  @override
  String get errTagMergeFailed => 'Couldn\'t merge this tag';

  @override
  String get errNoPermEditTask => 'You don\'t have permission to edit tasks';

  @override
  String get errTasksNotLoaded =>
      'The task list hasn\'t finished loading, try again in a moment.';

  @override
  String get errTaskSaveFailed =>
      'Couldn\'t save the task. Check your connection and try again.';

  @override
  String get errNoPermAssignTask =>
      'You don\'t have permission to assign tasks';

  @override
  String get errTaskNotFoundDeleted =>
      'Couldn\'t find the task (it may have been deleted).';

  @override
  String get errNoPermWriteMeeting =>
      'You don\'t have permission to write to the meeting note';

  @override
  String get errNoteEditedElsewhereRetry =>
      'The note was just edited elsewhere. Please try again.';

  @override
  String get errSaveRetryOnline =>
      'Couldn\'t save. Try again when you\'re online.';

  @override
  String get errDeleteForeverNet =>
      'You need a network connection to delete permanently';

  @override
  String get errUndoFailed =>
      'Couldn\'t undo. Check your connection and try again.';

  @override
  String get errMemberGone => 'This member is no longer in the workspace';

  @override
  String get errCannotChangeOwnRole => 'You can\'t change your own role';

  @override
  String get errNoPermSetRole => 'You don\'t have permission to set this role';

  @override
  String get errRoleChangeFailed =>
      'Couldn\'t change the role. Check your connection and try again.';

  @override
  String get errNoPermRemoveMember =>
      'You don\'t have permission to remove this member';

  @override
  String get errMemberRemoveFailed =>
      'Couldn\'t remove the member. Check your connection and try again.';

  @override
  String get errAttachViewOnly =>
      'You only have view access, so you can\'t add or remove files';

  @override
  String get errTaskEditedElsewhere => 'The task was edited elsewhere';

  @override
  String get errNoteEditedElsewhere => 'The note was edited elsewhere';

  @override
  String get errEventEditedElsewhere => 'The event was edited elsewhere';

  @override
  String get errEventNotFoundElsewhere =>
      'Couldn\'t find the event (it may have been deleted elsewhere).';

  @override
  String get errNoteNotFoundDeleted =>
      'Couldn\'t find the note (it may have been deleted).';

  @override
  String get errNoteNotFoundElsewhere =>
      'Couldn\'t find the note (it may have been deleted elsewhere).';

  @override
  String get errTaskNotFoundElsewhere =>
      'Couldn\'t find the task (it may have been deleted elsewhere).';

  @override
  String get errAgendaNeedsItem => 'The meeting agenda needs at least one item';

  @override
  String get errConflictNoLonger => 'This conflict no longer needs handling.';

  @override
  String get errServerUnreachable => 'Couldn\'t reach the server';

  @override
  String get errFeatureUnavailable =>
      'This feature isn\'t available in this version yet.';

  @override
  String get errNotRejectedAnymore => 'This change is no longer rejected.';

  @override
  String get errCalendarLoadFail =>
      'Couldn\'t load the calendar. Try again when you\'re online.';

  @override
  String get errNoPermViewCalendar =>
      'You don\'t have permission to view this workspace\'s calendar';

  @override
  String get errTemplatesLoadFail =>
      'Couldn\'t load templates. Try again when you\'re online.';

  @override
  String get errTagsLoadFail =>
      'Couldn\'t load tags. Try again when you\'re online.';

  @override
  String get errMembersLoadFail =>
      'Couldn\'t load the member list. Try again when you\'re online.';

  @override
  String get errTrashLoadFail =>
      'Couldn\'t load the trash. Try again when you\'re online.';

  @override
  String get errFoldersLoadFail =>
      'Couldn\'t load folders. Try again when you\'re online.';

  @override
  String get errInviteLoadFail =>
      'Couldn\'t load the invitation. Check your connection and try again.';

  @override
  String get errWorkspaceCreateFail =>
      'Couldn\'t create the workspace. Check your connection and try again.';

  @override
  String get errLocalDataOk =>
      'Data saved on this device still works. Try again when you\'re online.';

  @override
  String get errWeakNetLocalSafe =>
      'The connection may be weak. The copy saved on this device isn\'t lost. Try again when you\'re online.';

  @override
  String get errNoPermViewNote =>
      'You don\'t have permission to view this note';

  @override
  String get errSaveFailed => 'Couldn\'t save';

  @override
  String get errShareStateLoadFail =>
      'Couldn\'t load the sharing state. Try again when you\'re online.';

  @override
  String errRoleChangedElsewhere(String name, String role) {
    return '$name\'s role was just changed to $role';
  }

  @override
  String get repCustom => 'Custom repeat rule';

  @override
  String get repNone => 'Does not repeat';

  @override
  String repEveryNDays(int n) {
    return 'Every $n days';
  }

  @override
  String get repEveryDay => 'Every day';

  @override
  String get repWeekdays => 'Every weekday';

  @override
  String repEveryNWeeks(int n, String names) {
    return 'Every $n weeks on $names';
  }

  @override
  String repEveryWeek(String names) {
    return 'Every $names';
  }

  @override
  String repEveryNMonths(int n, int day) {
    return 'Every $n months on day $day';
  }

  @override
  String repEveryMonth(int day) {
    return 'Every month on day $day';
  }

  @override
  String repUntil(String date) {
    return ', until $date';
  }

  @override
  String repCount(int n) {
    return ', $n times';
  }

  @override
  String get repListSep => ', ';

  @override
  String get wsfDangerHoldHint => 'Hold to confirm';

  @override
  String get settingsMoreLabelNotesFolder => 'Default folder for new notes';

  @override
  String get settingsMoreLabelNotesFontScale => 'Editor font size';

  @override
  String get settingsMoreLabelNotesLineHeight => 'Line spacing';

  @override
  String get settingsMoreLabelNotesAutoChecklist => 'Turn [] into a checklist';

  @override
  String get settingsMoreLabelNotesSpell => 'Spell check';

  @override
  String get settingsMoreLabelNotesOpenLast =>
      'Reopen the note you were editing';

  @override
  String get settingsMoreLabelGestSwipeL => 'Swipe left on a note';

  @override
  String get settingsMoreLabelGestSwipeR => 'Swipe right on a note';

  @override
  String get settingsMoreLabelGestLong => 'Press and hold a note';

  @override
  String get settingsMoreLabelGestFab => 'Tap the + button once';

  @override
  String get settingsMoreLabelFbHaptics => 'Haptic feedback';

  @override
  String get settingsMoreLabelFbSounds => 'Action sounds';

  @override
  String get settingsMoreLabelLookAccent => 'Accent color';

  @override
  String get settingsMoreLabelLookDensity => 'Density';

  @override
  String get settingsMoreLabelLookRadius => 'Corner radius';

  @override
  String get settingsMoreLabelLookTouch => 'Minimum touch area';

  @override
  String get settingsMoreLabelLookHand => 'Dominant hand';

  @override
  String get settingsMoreLabelLookReach => 'Thumb reach';

  @override
  String get settingsMoreLabelLookOnehand => 'One-handed mode';

  @override
  String get settingsMoreLabelSetupDone => 'First-time setup';

  @override
  String get settingsMoreLabelSetupOffered => 'First-time setup offered';

  @override
  String get settingsMoreLabelWeekDragHint => 'Week drag-to-create tip seen';

  @override
  String get settingsMoreLabelNotesFabHint => 'Hold-to-pick-template tip seen';

  @override
  String get smartDefaultTodo => 'Tasks to do';

  @override
  String get smartDefaultWeek => 'Edited this week';

  @override
  String get noteTimeWd1 => 'Mon';

  @override
  String get noteTimeWd2 => 'Tue';

  @override
  String get noteTimeWd3 => 'Wed';

  @override
  String get noteTimeWd4 => 'Thu';

  @override
  String get noteTimeWd5 => 'Fri';

  @override
  String get noteTimeWd6 => 'Sat';

  @override
  String get noteTimeWd7 => 'Sun';

  @override
  String settingsLogDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get tplMeetName => 'Meeting';

  @override
  String get tplMeetDesc => 'Time, attendees, agenda, decisions and tasks.';

  @override
  String get tplMeetTitle => 'Meeting: [Topic]';

  @override
  String get tplMeetTime => 'Time';

  @override
  String get tplMeetTimeBody => '[Date] · [Time] · [Room]';

  @override
  String get tplMeetAttendees => 'Attendees';

  @override
  String get tplMeetAttendeesBody => '[@attendees]';

  @override
  String get tplMeetAgenda => 'Agenda';

  @override
  String get tplMeetAgenda1 => '1. Progress update';

  @override
  String get tplMeetAgenda2 => '2. Issues to decide';

  @override
  String get tplMeetDecisions => 'Decisions';

  @override
  String get tplDash => '—';

  @override
  String get tplMeetTasks => 'Tasks';

  @override
  String get tplMeetTaskBody => '[Task] — @person — due';

  @override
  String get tplRetroName => 'Retro';

  @override
  String get tplRetroDesc =>
      'Look back at the sprint: what went well, what to improve, actions.';

  @override
  String get tplRetroTitle => 'Sprint [number] retro';

  @override
  String get tplRetroGood => 'Went well';

  @override
  String get tplBullet => '• ';

  @override
  String get tplRetroImprove => 'To improve';

  @override
  String get tplRetroTry => 'Experiments';

  @override
  String get tplRetroActions => 'Actions';

  @override
  String get tplRetroActionBody => '[Action] — @person';

  @override
  String get tplTodoName => 'To-do list';

  @override
  String get tplTodoDesc => 'A compact checklist for a day or a week.';

  @override
  String get tplTodoTitle => 'This week\'s tasks';

  @override
  String get tplTodoPriority => 'Priority';

  @override
  String get tplTodoFirst => '[Most important task]';

  @override
  String get tplTodoSecond => '[Second task]';

  @override
  String get tplTodoOther => 'Other';

  @override
  String get tplMinName => 'Meeting minutes';

  @override
  String get tplMinDesc => 'Standard bilingual English–Japanese minutes: 議事録.';

  @override
  String get tplMinTitle => '議事録 / Minutes';

  @override
  String get tplMinWhen => '日時 · Date and time';

  @override
  String get tplMinDateBody => '[2026/__/__] [__:__]';

  @override
  String get tplMinWho => '出席者 · Attendees';

  @override
  String get tplMinWhoBody => '[Names of people present]';

  @override
  String get tplMinTopics => '議題 · Topics';

  @override
  String get tplMinNum => '1. ';

  @override
  String get tplMinDecisions => '決定事項 · Decisions';

  @override
  String get tplMinNext => '次回 · Next meeting';

  @override
  String get tplMinNextBody => '[日付]';

  @override
  String get lockRelockImmediately => 'Immediately';

  @override
  String get lockRelockOneMinute => '1 minute';

  @override
  String get lockRelockFiveMinutes => '5 minutes';

  @override
  String get errRuleOnlyOwnerTransfer =>
      'Only the Owner can transfer ownership.';

  @override
  String get errRuleAlreadyOwner =>
      'You are already the Owner. Choose another member.';

  @override
  String get errRuleRecipientNotMember =>
      'The recipient must be a member of this workspace.';

  @override
  String get errRuleYouNotMember =>
      'You are no longer a member of this workspace.';

  @override
  String get errRuleOnlyMemberDelete =>
      'You are the only member. To get rid of this workspace, delete it.';

  @override
  String get errRuleOwnerMustTransfer =>
      'Transfer ownership to someone else before leaving.';

  @override
  String get errRulePersonGone => 'This person is no longer in the workspace.';

  @override
  String get errRuleUseLeaveInstead =>
      'To leave yourself, use \"Leave workspace\".';

  @override
  String get errRuleNoPermRemove =>
      'You do not have permission to remove members.';

  @override
  String get errRuleNoPermRemoveThis =>
      'You do not have permission to remove this member.';

  @override
  String get errRuleOnlyOwnerDelete =>
      'Only the Owner can delete the workspace.';

  @override
  String get errRuleNameMismatch =>
      'The name you typed does not match the workspace name.';

  @override
  String get errEventTitleEmpty => 'Enter an event name before saving.';

  @override
  String get errTaskTitleEmpty => 'Enter a task name before adding.';

  @override
  String get errTagNameEmpty => 'Enter a tag name';

  @override
  String get errFolderNameEmpty => 'Enter a folder name';

  @override
  String get errTemplateNameEmpty => 'Enter a template name';

  @override
  String get errTagTaken => 'This tag already exists';

  @override
  String get errFolderNameTaken => 'A folder with this name already exists';

  @override
  String get errTemplateNameTaken => 'A template with this name already exists';

  @override
  String wsUndoLeftDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days left',
      one: '$n day left',
    );
    return '$_temp0';
  }

  @override
  String wsUndoLeftHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours left',
      one: '$n hour left',
    );
    return '$_temp0';
  }

  @override
  String wsUndoLeftMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes left',
      one: '$n minute left',
    );
    return '$_temp0';
  }

  @override
  String get wsUndoLeftSoon => 'expiring soon';

  @override
  String authReasonUnlockApp(String app) {
    return 'Unlock $app';
  }

  @override
  String get authReasonEnableLock => 'Turn on app lock';

  @override
  String get authReasonDisableLock => 'Turn off app lock';

  @override
  String get authReasonOpenNote => 'Open the locked note';

  @override
  String errEventLocationTooLong(int max) {
    return 'Location can be at most $max characters.';
  }

  @override
  String get errNoteLinkSaveFailed => 'Could not save the note link';

  @override
  String routeNotFound(String uri) {
    return 'Not found: $uri';
  }

  @override
  String get syncRejFallbackTitle => 'Change';

  @override
  String presenceLabelOne(String names) {
    return 'Viewing: $names';
  }

  @override
  String presenceLabelMore(String names, int extra) {
    String _temp0 = intl.Intl.pluralLogic(
      extra,
      locale: localeName,
      other: '$extra others',
      one: '1 other',
    );
    return 'Viewing: $names and $_temp0';
  }

  @override
  String get calQuickRepeatDaily => 'Repeats daily';

  @override
  String get calQuickRepeatWeekly => 'Repeats weekly';

  @override
  String get calQuickRepeatMonthly => 'Repeats monthly';

  @override
  String get calQuickRepeatYearly => 'Repeats yearly';

  @override
  String get storedCopyWord => 'copy';

  @override
  String get storedTeamTemplateDesc => 'Team template.';

  @override
  String get storedSmartFolderFallback => 'Smart folder';

  @override
  String get crashBlockTitle => 'Something went wrong';

  @override
  String get crashBlockText =>
      'This screen ran into a problem and cannot be shown. Try again, or go back to Notes.';

  @override
  String get crashBlockRetry => 'Try again';

  @override
  String get crashBlockHome => 'Back to Notes';

  @override
  String get exportEstimateLabel => 'Estimated size';

  @override
  String get exportEstimateNone => 'Nothing selected';

  @override
  String unreadBadgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      one: '1 unread',
    );
    return '$_temp0';
  }

  @override
  String unreadElsewhereLabel(int count) {
    return '$count unread in other workspaces';
  }

  @override
  String get errExportWriteFailed =>
      'Couldn\'t create the file to share. Check free storage and try again.';

  @override
  String get wsDefaultName => 'My workspace';

  @override
  String get authChooseLocalUser => 'This device\'s user';

  @override
  String get authProfileEmailLocal =>
      'Your data stays on this device and isn\'t linked to any account.';

  @override
  String get settingsCalOpenWith => 'When you open the calendar';

  @override
  String get settingsCalView => 'Default view';

  @override
  String get settingsCalViewHint =>
      'The calendar opens like this the first time each time you open the app; you can still switch inside it.';

  @override
  String get settingsCalViewMonth => 'Month';

  @override
  String get settingsCalViewWeek => 'Week';

  @override
  String get settingsCalViewDay => 'Day';

  @override
  String get settingsCalViewList => 'List';

  @override
  String get authLoginEmailLabel => 'Email';

  @override
  String get authLoginPasswordLabel => 'Password';

  @override
  String get authLoginSubmitIn => 'Sign in';

  @override
  String get authLoginSubmitUp => 'Create account';

  @override
  String get authLoginToggleToUp => 'No account yet? Sign up';

  @override
  String get authLoginToggleToIn => 'Already have an account? Sign in';

  @override
  String get authLoginForgot => 'Forgot password?';

  @override
  String get authLoginResetSent =>
      'If this email has an account, we sent a password reset message. Check your inbox.';

  @override
  String get authLoginErrEmail => 'That email doesn\'t look right.';

  @override
  String get authLoginErrPasswordShort =>
      'The password needs at least 6 characters.';

  @override
  String get authLoginErrWrong => 'The email or password is incorrect.';

  @override
  String get authLoginErrEmailInUse =>
      'This email already has an account. Sign in instead.';

  @override
  String get authLoginErrWeak =>
      'That password is too weak. Use at least 6 characters.';

  @override
  String get authLoginErrTooMany =>
      'Too many attempts. Wait a while and try again.';

  @override
  String get authLoginErrDisabled => 'This account has been disabled.';

  @override
  String get settingsAccountViaEmail => 'Signed in with email';

  @override
  String get syncHeadDisabled => 'Sync is off';

  @override
  String get syncHeadDisabledText =>
      'Your notes, calendar and tasks are stored safely on this device. Turn on sync to use them on several devices.';

  @override
  String get syncHeadDisabledAccountText =>
      'Sync needs an account sign-in. You are currently using the copy stored on this device.';

  @override
  String get syncHeadDisabledConsentText =>
      'You need to accept the terms before syncing.';

  @override
  String get syncHeadDisabledNoServerText =>
      'Can\'t reach the server, so sync isn\'t available. Your data is still safe on this device.';

  @override
  String get syncEnableBtn => 'Turn on sync';

  @override
  String get syncChipDisabled => 'Sync is off';

  @override
  String get syncAccountTitle => 'Sync to your account';

  @override
  String get syncAccountSubOn =>
      'Syncing notes, calendar and tasks with your account';

  @override
  String get syncAccountSubOff => 'Off: your data stays on this device only';

  @override
  String get syncAccountNeedAccount =>
      'Sign in with an email account to use this';

  @override
  String get syncAccountNeedConsent => 'Accept the terms first';

  @override
  String get syncAccountNoServer => 'Can\'t reach the server';

  @override
  String get syncOptInTitle => 'Sync to your account?';

  @override
  String get syncOptInText =>
      'If you turn this on, your notes, calendar and tasks are also stored on a Google Cloud server (Firebase, Taiwan) tied to your account, so you can use them on several devices. Locked notes never leave this device. You can turn it off any time in Settings › Sync.';

  @override
  String get syncOptInEnable => 'Turn on sync';

  @override
  String get syncOptInLater => 'Not now, keep on this device';

  @override
  String get syncLocalOnly => 'This device only';

  @override
  String get syncLocalOnlyHint =>
      'Locked notes are not synced to your account.';

  @override
  String get syncHeadErrorPermissionText =>
      'The server isn\'t allowing sync yet (server setup isn\'t ready). Your changes are still safe on this device and will be sent once the server is ready.';

  @override
  String get authDelConfirmPasswordHint => 'Password';

  @override
  String get authDelConfirmVerifyBtn => 'Verify password';

  @override
  String get authDelRunning => 'Deleting this account’s data on the server…';

  @override
  String get authDelErrCloudNetwork =>
      'The connection dropped part-way, so only some data was deleted. Reconnect and tap Try again to continue. Next time you open the app, deletion also resumes by itself.';

  @override
  String get authDelErrCloudPermission =>
      'The server refused the delete (server-side setup is not ready). Nothing more was deleted; the data on this device is untouched.';

  @override
  String get authDelRetry => 'Try again';

  @override
  String get authDelDoneCloud1 =>
      'The account’s data was deleted from the server';

  @override
  String get authDelDoneCloud2 =>
      'The sign-in account was deleted; you cannot sign in with it again';

  @override
  String get authDelDoneCloud3 =>
      'The data currently on this device is kept as it is';

  @override
  String get syncErrorDetailLabel => 'Technical details';

  @override
  String get syncHeadDisabledFirebaseText =>
      'Firebase couldn\'t start, so there\'s no real account yet and sync isn\'t available. Your data is still safe on this device.';

  @override
  String get dailyBannerTitle => 'One shared note for the whole workspace';

  @override
  String get dailyBannerSub =>
      'There is one note per day; anyone in the workspace opens the same one.';

  @override
  String dailyGhostTitle(String dm) {
    return 'No note for $dm yet';
  }

  @override
  String get dailyGhostText =>
      'Tap below to create it. The whole team sees the same note.';

  @override
  String get dailyGhostTextSolo => 'Start typing or tap below to create it.';

  @override
  String get dailyGhostViewOnly =>
      'You have view-only access, so you can\'t create a new note.';

  @override
  String get dailyCreate => 'Create note';

  @override
  String get dailyHint => 'Start typing…';

  @override
  String get dailyTemplateBtn => 'Insert date template';

  @override
  String get dailyTplGoals => 'Goals for today';

  @override
  String get dailyTplDone => 'Done';

  @override
  String get dailyTplBlockers => 'Blockers';

  @override
  String get dailyTplTomorrow => 'For tomorrow';

  @override
  String get dailyTasksTitle => 'Tasks from this note';

  @override
  String get dailyTasksNone => 'No tasks tied to this day\'s note yet.';

  @override
  String get dailyToCalendar => 'See the whole day on the calendar';

  @override
  String get dailySwipeHint => 'Swipe sideways to change day';

  @override
  String get dailySaved => 'Saved';

  @override
  String get dailySavedOffline => 'Saved on device · not synced';

  @override
  String get dailySaveFailed => 'Couldn\'t save, try again later';

  @override
  String get dailyEditorLabel => 'Daily note text';

  @override
  String get localMigTitle => 'Move this device\'s data into your account?';

  @override
  String get localMigText =>
      'This is what you created before signing in. Move it into your account to use it on every device.';

  @override
  String localMigCounts(int notes, int tasks, int events) {
    String _temp0 = intl.Intl.pluralLogic(
      notes,
      locale: localeName,
      other: '$notes notes',
      one: '1 note',
    );
    String _temp1 = intl.Intl.pluralLogic(
      tasks,
      locale: localeName,
      other: '$tasks tasks',
      one: '1 task',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events events',
      one: '1 event',
    );
    return '$_temp0 · $_temp1 · $_temp2';
  }

  @override
  String get localMigKeepNote =>
      'Whatever you choose, nothing on this device is deleted. Locked notes stay on this device only and are never synced.';

  @override
  String get localMigDo => 'Move into account';

  @override
  String get localMigLater => 'Later';

  @override
  String get localMigNever => 'Don\'t move';

  @override
  String get localMigRunning => 'Moving your data…';

  @override
  String localMigProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String get localMigDoneTitle => 'All moved';

  @override
  String localMigDoneText(int notes, int tasks, int events) {
    String _temp0 = intl.Intl.pluralLogic(
      notes,
      locale: localeName,
      other: '$notes notes',
      one: '1 note',
    );
    String _temp1 = intl.Intl.pluralLogic(
      tasks,
      locale: localeName,
      other: '$tasks tasks',
      one: '1 task',
    );
    String _temp2 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other: '$events events',
      one: '1 event',
    );
    return 'Moved $_temp0, $_temp1 and $_temp2 into your account.';
  }

  @override
  String localMigLockedNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n locked notes stay',
      one: '1 locked note stays',
    );
    return '$_temp0 on this device only and won\'t sync.';
  }

  @override
  String localMigBroken(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return 'Skipped $_temp0 that couldn\'t be read.';
  }

  @override
  String get localMigFailTitle => 'Not finished';

  @override
  String get localMigFailText =>
      'What was already moved is kept. You can try again now, or the app will ask again next time you open it.';

  @override
  String get localMigRetry => 'Try again';

  @override
  String get localMigClose => 'Close';

  @override
  String get localDataTitle => 'Data on this device';

  @override
  String get localDataLead =>
      'What you created before signing in is still on this device. You can move it into your account any time; nothing is removed from the device.';

  @override
  String get localDataNone =>
      'There is no signed-out data on this device, or you are not signed in to a real account yet, so nothing can be moved.';

  @override
  String get localDataStateNever => 'Not moved into your account';

  @override
  String get localDataStateDone => 'Moved into your account';

  @override
  String get localDataStateInProgress => 'Move started, not finished';

  @override
  String get localDataMove => 'Move into account';

  @override
  String get localDataResume => 'Continue moving';

  @override
  String localDataUndoInfo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days more days',
      one: '1 more day',
    );
    return 'You can undo for $_temp0. Only records the move created and you haven\'t edited are removed.';
  }

  @override
  String get localDataUndo => 'Undo the move';

  @override
  String get localDataUndoAskTitle =>
      'Remove what was just moved from your account?';

  @override
  String get localDataUndoAskText =>
      'Only records created by the move and not edited by you are removed. The originals on this device are untouched and you can move them again later.';

  @override
  String get localDataUndoConfirm => 'Undo';

  @override
  String get localDataUndoCancel => 'Keep';

  @override
  String localDataUndoResult(int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      removed,
      locale: localeName,
      other: '$removed records',
      one: '1 record',
    );
    return 'Removed $_temp0 from your account.';
  }

  @override
  String localDataUndoKept(int kept) {
    String _temp0 = intl.Intl.pluralLogic(
      kept,
      locale: localeName,
      other: '$kept records',
      one: '1 record',
    );
    return 'Kept $_temp0 you edited or that are still in use.';
  }

  @override
  String get localMigPausedTitle => 'Paused';

  @override
  String get localMigPausedText =>
      'The send queue is full or a usage limit was reached. Everything moved so far is kept; tap Continue in a few minutes or tomorrow.';

  @override
  String get localMigResume => 'Continue';

  @override
  String get settingsCatItemLocalDataTitle => 'Data on this device';

  @override
  String get settingsCatItemLocalDataDesc =>
      'Move into your account, undo within 7 days';

  @override
  String get authLoginOr => 'or';

  @override
  String get authProviderUnavailableNotBuilt => 'Not available in this version';

  @override
  String get authProviderUnavailableNotConfigured =>
      'Not set up for this version';

  @override
  String get authProviderUnavailablePlatform => 'Not supported on this device';

  @override
  String get authLoginErrNotConfigured =>
      'This sign-in method isn’t set up yet. Use email or try again later.';

  @override
  String get authLoginErrAccountExists =>
      'This email already has an account created another way. Sign in that way first and we’ll link the accounts automatically.';

  @override
  String wsLostNotice(String name) {
    return 'You are no longer in “$name”, so we switched you to your personal space';
  }

  @override
  String get wsLostNoticeUnknown =>
      'You are no longer in the workspace you had open, so we switched you to your personal space';

  @override
  String get reminderWorkspaceGone =>
      'This reminder belongs to a workspace you are no longer in, so it can’t be opened';

  @override
  String get reminderWorkspaceUnreachable =>
      'Couldn’t open this reminder’s workspace. Check your connection and try again.';

  @override
  String get authLoginErrRevoke =>
      'Couldn’t revoke the Apple sign-in access, so nothing was deleted. Please try again.';

  @override
  String get authDelConfirmVerifyGoogle => 'Verify with Google';

  @override
  String get authDelConfirmVerifyApple => 'Verify with Apple';

  @override
  String get authDelAppleByHand =>
      'You also sign in with Apple. This device can’t remove that access: after deleting, open Settings on an Apple device, tap your name, choose Sign in with Apple and remove this app.';

  @override
  String get authDelAppleOtherDevice =>
      'This account only signs in with Apple, so it has to be verified on an iPhone or iPad. Open the app there to delete your account.';

  @override
  String get authErrWrongAccount =>
      'That isn’t the account you’re signed in with. Please choose the right one.';

  @override
  String get inviteLinkHint =>
      'Or send the link: tapping it opens the invitation in the app (preview only, nothing is joined yet)';

  @override
  String get inviteLinkCopy => 'Copy link';

  @override
  String get inviteLinkCopied => 'Link copied';

  @override
  String get inviteLinkSend => 'Send link';

  @override
  String inviteLinkShareText(String app) {
    return 'Invitation to a workspace in $app';
  }

  @override
  String get reauthTitle => 'Verify it’s you to continue';

  @override
  String get reauthText =>
      'This action needs a recent sign-in. Once verified, the app carries on; you stay signed in.';

  @override
  String get reauthAppleOtherDevice =>
      'This account signs in with Apple only, so it has to be verified on an iPhone or iPad. Do this on that device.';

  @override
  String get authProfileEmailApple =>
      'Taken from your Apple account (may be a private relay address); not editable here.';

  @override
  String get authProfileEmailPassword =>
      'The email you sign in with; not editable here.';

  @override
  String get memberUnnamed => 'this member';

  @override
  String get wsTransferTargetHead => 'New owner';

  @override
  String get wsTransferAmbiguous =>
      'Several members have no name, so they can’t be told apart. Ask this person to set a name in Profile first.';

  @override
  String get authDelOwnerLoadFail =>
      'Couldn’t check which workspaces you own. You need a connection to continue.';

  @override
  String get offlineLocalOnly => 'Offline — changes are saved on this device';

  @override
  String get savedLocalOnly => 'Saved on this device.';

  @override
  String get settingsMoreOfflineLeadLocal =>
      'Your notes, events and tasks are stored on this device, so you can read and edit them offline.';

  @override
  String get connectivityResultNowLocal =>
      'Works right away. The change is saved on this device.';

  @override
  String get settingsSyncRuleNoneLocal => 'Keep on this device.';

  @override
  String get shareSendFailed => 'Couldn\'t send. You can still copy it.';

  @override
  String get findReplaceToggle => 'Replace';

  @override
  String get findReplaceHint => 'Replace with…';

  @override
  String get findReplaceOne => 'Replace';

  @override
  String get findReplaceAll => 'Replace all';

  @override
  String findReplaced(int n) {
    return 'Replaced $n';
  }

  @override
  String get findReplaceMarksHint => 'Replace matches accents exactly.';

  @override
  String get findReplaceFailed =>
      'Couldn\'t replace. Reopen the note and try again.';

  @override
  String trashDeletedAt(String when) {
    return 'Deleted · $when';
  }

  @override
  String get tplSaveTitle => 'Save as template';

  @override
  String get tplSaveName => 'Template name';

  @override
  String get tplSaveDropped =>
      'Attachments, comments and assignees are not included.';

  @override
  String get tplSaveAction => 'Save template';

  @override
  String get tplSavedFromNote => 'Saved as template';

  @override
  String get tplSavedView => 'View templates';

  @override
  String get settingsCalReminder => 'Default reminder';

  @override
  String get settingsCalReminderHint =>
      'Only for new events. You can still change each event.';

  @override
  String get settingsCalReminderTimed => 'Timed events';

  @override
  String get settingsCalReminderAllDay => 'All-day events (counted from 9:00)';

  @override
  String get settingsCalReminderSameDay => '9:00 same day';

  @override
  String get wsfAskNewLinkPlain =>
      'Ask the person who invited you for a new link';

  @override
  String get wsfAskNewInvitePlain =>
      'Ask the person who invited you for a new invitation';

  @override
  String get wsfInviteExpiredTextPlain =>
      'This invite link has expired. Ask the person who invited you for a new one.';

  @override
  String get wsfWrongAccountPlain =>
      'This invitation was sent to a different account. Sign in with the right one.';

  @override
  String get wsfAskShared => 'Message shared';

  @override
  String get wsfAskShareText =>
      'The invitation you sent me no longer works. Could you send me a new one?';

  @override
  String get edGoneTrashed =>
      'This note is in the trash. What you just typed hasn’t been saved. Restore it to keep editing.';

  @override
  String get edGoneTrashedClean =>
      'This note is in the trash. Restore it to keep editing.';

  @override
  String get edGoneTrashedView => 'This note is in the trash.';

  @override
  String get edGonePurged =>
      'This note was permanently deleted elsewhere. Keep the content as a new note so you don’t lose it.';

  @override
  String get edGonePurgedView => 'This note was permanently deleted.';

  @override
  String get edGoneRestore => 'Restore';

  @override
  String get edGoneKeep => 'Keep as a new note';

  @override
  String get edGoneClose => 'Close';

  @override
  String get edGoneFailed =>
      'That didn’t work. Your text is still on screen; please try again.';

  @override
  String get syncHeadFirstDownload => 'Downloading your data';

  @override
  String get syncHeadFirstDownloadText =>
      'Your notes, calendar and tasks are being downloaded to this device. You can keep using the app.';

  @override
  String get notifMarkRead => 'Mark as read';

  @override
  String get prefsSaveFailed =>
      'Couldn\'t save this setting on the device. It may revert the next time you open the app.';

  @override
  String get reminderScheduleFailed =>
      'Some reminders couldn\'t be set on this device.';

  @override
  String get imagePanLeft => 'Move view left';

  @override
  String get imagePanRight => 'Move view right';

  @override
  String get imagePanUp => 'Move view up';

  @override
  String get imagePanDown => 'Move view down';

  @override
  String wsLostNoticeUnsent(String name, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n unsent changes were not kept.',
      one: '1 unsent change was not kept.',
    );
    return 'You are no longer in “$name”, so you are back in your personal space. $_temp0';
  }

  @override
  String wsLostNoticeUnknownUnsent(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n unsent changes were not kept.',
      one: '1 unsent change was not kept.',
    );
    return 'You are no longer in the space you had open, so you are back in your personal space. $_temp0';
  }

  @override
  String wsLostUnsentElsewhere(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n unsent changes there were not kept.',
      one: '1 unsent change there was not kept.',
    );
    return 'You are no longer in a shared space. $_temp0';
  }

  @override
  String get edSizeNear =>
      'This note is close to the sync limit (about 900 KB). Move some of it to another note.';

  @override
  String get edSizeOver =>
      'This note is too large to sync. All the text is still on this device; shorten or split the note to sync it again.';

  @override
  String get dbFailTitle => 'Your data on this device could not be opened';

  @override
  String get dbFailNewer =>
      'This data was created by a newer version of the app. Please update the app. Your data is untouched.';

  @override
  String get dbFailCorrupt =>
      'The data file is damaged and cannot be read. The app keeps the file and does not delete it. Do not uninstall the app, or the file will be lost.';

  @override
  String get dbFailFull =>
      'This device is out of storage. Free up some space, then try again. Your data is untouched.';

  @override
  String get dbFailOther =>
      'Something went wrong while opening your data. The app keeps the file and does not delete it. Please try again.';

  @override
  String get dbFailRetry => 'Try again';

  @override
  String get edBlockNewer =>
      'Block from a newer app version, read-only. Update the app to edit it.';

  @override
  String importProgress(int done, int total) {
    return 'Importing $done/$total';
  }

  @override
  String get importStop => 'Stop import';

  @override
  String get importStopped => 'Stopped. Nothing was imported.';

  @override
  String get settingsPrefsExportReimport =>
      'To import it back into the app, choose a format with JSON data. Comments, attachments, version history, notes in the trash and notes over 900 KB are not imported back. With sync on, other devices don’t get pins and show the import date.';

  @override
  String settingsPrefsExportTooBig(int mb) {
    return 'This export is larger than $mb MB, so the app cannot import it back yet. Leave some data out.';
  }

  @override
  String get dbRescue => 'Save what can still be read';

  @override
  String get dbRescueBusy => 'Reading your data…';

  @override
  String dbRescueDone(int notes, int events, int tasks) {
    return 'Packed $notes notes, $events events and $tasks tasks. Attachments are not included.';
  }

  @override
  String dbRescueLost(int count) {
    return 'Items that could not be read: $count.';
  }

  @override
  String get dbRescueLostUnknown =>
      'Some data could not be read, and it is not known how much.';

  @override
  String dbRescuePartial(int count) {
    return 'Notes only partly recovered: $count.';
  }

  @override
  String dbRescueLocked(int count) {
    return 'Items from locked notes left out: $count.';
  }

  @override
  String get dbRescueNothing => 'Nothing in this file could be read.';

  @override
  String get dbRescueCancelled =>
      'Not saved yet. Tap again to choose where to save it.';

  @override
  String get dbRescueFail =>
      'Could not create the file. The device may be out of storage.';

  @override
  String get dbFresh => 'Start with empty data';

  @override
  String get dbFreshConfirm =>
      'The damaged file is renamed and kept on this device; the app does not delete it. A new, empty data file will be created.';

  @override
  String dbFreshUnsent(int count) {
    return 'Changes not yet sent that will not reach the server: $count.';
  }

  @override
  String get dbFreshUnsentUnknown =>
      'It is not known how many changes are not yet sent. They will not reach the server.';

  @override
  String dbFreshLocked(int count) {
    return 'Items from locked notes that are not in the saved file and will not come back: $count.';
  }

  @override
  String get dbFreshThenSync =>
      'Your data will then be downloaded from the server again.';

  @override
  String get dbFreshThenImport =>
      'The app will then open Import so you can bring back the file you saved.';

  @override
  String get dbFreshYes => 'Create empty data';

  @override
  String get dbFreshNo => 'Cancel';

  @override
  String get dbFreshFail =>
      'Could not create new data. The old file is untouched; please try again.';

  @override
  String get keptHead => 'Damaged copies kept on this device';

  @override
  String get keptInfo =>
      'They stay on this device until you delete them. The app never deletes them on its own.';

  @override
  String get keptDelete => 'Delete this copy';

  @override
  String get keptDeleteTitle => 'Delete this copy for good?';

  @override
  String get keptDeleteText =>
      'This cannot be undone. If you still need it, save the readable part first.';

  @override
  String get keptDeleteYes => 'Delete for good';

  @override
  String get keptDeleteNo => 'Keep';

  @override
  String get keptDeleteFail =>
      'Could not delete it. The copy is still on this device, so try again.';

  @override
  String get keptMoving =>
      'This copy is only partly moved. Reopen the app to finish, then you can delete it.';

  @override
  String exportLimitNotes(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return '$countString notes, over the limit of $maxString per import: this file can’t be imported back.';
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

    return '$countString events, over the limit of $maxString per import: this file can’t be imported back.';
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

    return '$countString tasks, over the limit of $maxString per import: this file can’t be imported back.';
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

    return '$countString templates, over the limit of $maxString per import: this file can’t be imported back.';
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

    return 'The archive has $countString files, over the limit of $maxString per import: it can’t be imported back.';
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

    return 'Notes larger than $maxString KB will be skipped on import: $countString.';
  }

  @override
  String get exportLimitKeep => 'You can still create the file to keep.';

  @override
  String exportLimitUnzipped(int count, int max) {
    return 'The data in this file is $count MB unpacked, over the $max MB limit: it can’t be imported back.';
  }

  @override
  String get dbWriteFailed =>
      'Couldn\'t save the change on this device. Please try again.';

  @override
  String get errDiskFull =>
      'This device is out of storage. Free up some space, then try again. Your data is untouched.';

  @override
  String syncQueueMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString more changes';
  }
}
