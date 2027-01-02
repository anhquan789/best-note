import '../../l10n/l10n.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/choose_page.dart';
import '../../features/auth/consent_page.dart';
import '../../features/auth/delete/delete_confirm_page.dart';
import '../../features/auth/delete/delete_done_page.dart';
import '../../features/auth/delete/delete_info_page.dart';
import '../../features/auth/delete/delete_owner_page.dart';
import '../../features/auth/intro_page.dart';
import '../../features/auth/legal_page.dart';
import '../../features/auth/login_page.dart';
import '../../features/auth/profile_page.dart';
import '../../features/auth/session_expired_page.dart';
import '../../features/auth/welcome_page.dart';
import '../utils/calendar_dates.dart';
import '../../features/calendar/calendar_date_page.dart';
import '../../features/calendar/calendar_day_page.dart';
import '../../features/calendar/calendar_event_edit_page.dart';
import '../../features/calendar/calendar_event_page.dart';
import '../../features/calendar/calendar_list_page.dart';
import '../../features/calendar/calendar_offline_page.dart';
import '../../features/gcal/gcal_disconnect_page.dart';
import '../../features/gcal/gcal_overlay_page.dart';
import '../../features/gcal/gcal_page.dart';
import '../../features/calendar/calendar_page.dart';
import '../../features/calendar/meeting_find_page.dart';
import '../../features/calendar/meeting_marks_page.dart';
import '../../features/calendar/meeting_series_page.dart';
import '../../features/calendar/meeting_tasks_page.dart';
import '../../features/calendar/calendar_week_page.dart';
import '../../features/calendar/daily_note_page.dart';
import '../../features/calendar/event_paths.dart';
import '../../features/folders/folders_page.dart';
import '../../data/models/calendar_event.dart';
import '../../data/providers/note_lock_providers.dart';
import '../../data/providers/entry_providers.dart';
import '../../features/calendar/task_done_page.dart';
import '../../features/editor/editor_page.dart';
import '../../features/attachments/attachments_page.dart';
import '../../features/editor/note_collapse_page.dart';
import '../../features/editor/note_find_page.dart';
import '../../features/editor/note_version_restore_page.dart';
import '../../features/editor/note_version_view_page.dart';
import '../../features/editor/note_versions_page.dart';
import '../../features/attachments/note_images_page.dart';
import '../../features/notes/new_note_page.dart';
import '../../features/notes/notes_page.dart';
import '../../features/editor/note_checkdue_page.dart';
import '../../features/comments/comment_new_page.dart';
import '../../features/comments/comment_thread_page.dart';
import '../../features/comments/comments_list_page.dart';
import '../../features/editor/event_note_access_page.dart';
import '../../features/editor/meeting_mode_page.dart';
import '../../features/editor/note_to_event_page.dart';
import '../../features/editor/event_previous_page.dart';
import '../../features/editor/event_series_page.dart';
import '../../features/editor/note_export_page.dart';
import '../../features/editor/note_links_page.dart';
import '../../features/editor/note_version_compare_page.dart';
import '../../features/editor/note_version_scrub_page.dart';
import '../../features/editor/note_lock_page.dart';
import '../../features/notes/note_style_page.dart';
import '../../features/notes/notes_gallery_page.dart';
import '../../features/notes/pinned_page.dart';
import '../../features/notes/smart_folder_result_page.dart';
import '../../features/notes/smart_folders_page.dart';
import '../../features/notes/quick_note_page.dart';
import '../../features/notes/templates_page.dart';
import '../../features/search/search_page.dart';
import '../../features/tags/tags_page.dart';
import '../../features/settings/appearance_page.dart';
import '../../features/settings/text_size_page.dart';
import '../../features/settings/usage_page.dart';
import '../../features/settings/about_page.dart';
import '../../features/settings/account_page.dart';
import '../../features/settings/ime_lab_page.dart';
import '../../features/settings/merge_lab_page.dart';
import '../../features/editor/presence_page.dart';
import '../../features/settings/export_page.dart';
import '../../features/settings/import_page.dart';
import '../../features/settings/gestures_page.dart';
import '../../features/settings/notes_prefs_page.dart';
import '../../features/settings/quick_settings_page.dart';
import '../../features/settings/reach_page.dart';
import '../../features/settings/settings_log_page.dart';
import '../../features/settings/setup_page.dart';
import '../widgets/open_last.dart';
import '../widgets/setup_offer.dart';
import '../widgets/local_migration_offer.dart';
import '../widgets/sync_opt_in_offer.dart';
import '../../features/settings/shortcuts_page.dart';
import '../../features/settings/studio_page.dart';
import '../../features/settings/devices_page.dart';
import '../../features/settings/security_page.dart';
import '../../features/settings/report_page.dart';
import '../../data/security/abuse_report.dart' show ReportKind;
import '../../features/privacy/feature_off_page.dart';
import '../../features/privacy/privacy_crash_page.dart';
import '../../features/privacy/privacy_page.dart';
import '../../features/settings/layout_page.dart';
import '../../features/settings/offline_prefs_page.dart';
import '../../features/settings/scopes_page.dart';
import '../../features/settings/storage_page.dart';
import '../../features/settings/calendar_settings_page.dart';
import '../../features/settings/help_page.dart';
import '../../features/settings/whats_new_page.dart';
import '../../features/settings/notification_settings_page.dart';
import '../../features/settings/region_page.dart';
import '../../features/settings/app_lock_page.dart';
import '../../features/settings/offline_actions_page.dart';
import '../../features/settings/local_data_page.dart';
import '../../features/settings/sync_settings_page.dart';
import '../../features/settings/language_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/sync/sync_conflict_page.dart';
import '../../features/links/link_open_page.dart';
import '../../features/members/invite_link_page.dart';
import '../../features/members/members_page.dart';
import '../../features/notifications/notifications_page.dart';
import '../../features/plans/plan_current_page.dart';
import '../../features/plans/plan_limit_page.dart';
import '../../features/plans/plan_upgrade_page.dart';
import '../../data/plans/plans.dart' show LimitKind;
import '../../data/share/share_links.dart' show LinkKind;
import '../../features/workspace_admin/ws_member_detail_page.dart';
import '../../features/workspace_admin/ws_roles_page.dart';
import '../../features/workspace_admin/ws_delete_page.dart';
import '../../features/workspace_admin/ws_leave_page.dart';
import '../../features/workspace_admin/ws_settings_page.dart';
import '../../features/workspace_admin/ws_transfer_confirm_page.dart';
import '../../features/workspace_admin/ws_transfer_page.dart';
import '../../features/sync/sync_pending_page.dart';
import '../../features/sync/sync_rejected_page.dart';
import '../../features/sync/sync_status_page.dart';
import '../../features/trash/trash_page.dart';
import '../../features/workspace/workspace_routes.dart';
import 'app_shell.dart';
import '../state/app_state.dart';
import 'app_page.dart';
import 'guards.dart';

/// Màn thử dùng dữ liệu bịa: bản phát hành mở thẳng đường dẫn thì về [safe] (Q282).
String? _labsOnly(Ref ref, String safe) => ref.read(entryAvailableProvider(Entry.labs)) ? null : safe;

/// Luồng mở đầu: /welcome → /login → /intro → /choose → /notes.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider.notifier);
      return guardRedirect(ref.read(sessionProvider), state.uri, onDeferred: (loc) => session.pendingLocation = loc);
    },
    routes: [
      ...workspaceRoutes,
      GoRoute(path: '/settings/plan', builder: (_, _) => const PlanCurrentPage()),
      GoRoute(path: '/settings/plan/upgrade', builder: (_, _) => const PlanUpgradePage()),
      GoRoute(path: '/settings/plan/limit', builder: (_, st) => PlanLimitPage(kind: LimitKind.values.firstWhere((k) => k.name == st.uri.queryParameters['kind'], orElse: () => LimitKind.members), overflow: int.tryParse(st.uri.queryParameters['overflow'] ?? '') ?? 0)),
      GoRoute(path: '/notifications', builder: (_, _) => const NotificationsPage()),
      GoRoute(path: '/settings/members', builder: (_, _) => const MembersPage()),
      GoRoute(path: '/settings/members/invite', builder: (_, _) => const InviteLinkPage()),
      GoRoute(path: '/i/:code', builder: (_, st) => LinkOpenPage(kind: LinkKind.invite, code: st.pathParameters['code']!)),
      GoRoute(path: '/e/:code', builder: (_, st) => LinkOpenPage(kind: LinkKind.event, code: st.pathParameters['code']!)),
      GoRoute(path: '/settings/members/roles', builder: (_, _) => const WsRolesPage()),
      GoRoute(path: '/settings/members/:id', builder: (_, st) => WsMemberDetailPage(memberId: st.pathParameters['id']!)),
      GoRoute(path: '/settings/workspace', builder: (_, _) => const WsSettingsPage()),
      GoRoute(path: '/settings/workspace/transfer', builder: (_, st) => WsTransferPage(then: st.uri.queryParameters['then'])),
      GoRoute(path: '/settings/workspace/transfer/confirm', builder: (_, st) => WsTransferConfirmPage(toId: st.uri.queryParameters['to'] ?? '', then: st.uri.queryParameters['then'])),
      GoRoute(path: '/settings/workspace/delete', builder: (_, _) => const WsDeletePage()),
      GoRoute(path: '/settings/workspace/leave', builder: (_, _) => const WsLeavePage()),
      appRoute(path: '/welcome', builder: (_, _) => const WelcomePage()),
      appRoute(path: '/login', builder: (_, _) => const LoginPage()),
      appRoute(path: '/consent', builder: (_, _) => const ConsentPage()),
      appRoute(path: '/intro', builder: (_, _) => const IntroPage()),
      appRoute(path: '/choose', builder: (_, _) => const ChoosePage()),
      appRoute(path: '/session-expired', builder: (_, state) => SessionExpiredPage(deleted: state.uri.queryParameters['state'] == 'deleted')),
      appRoute(path: '/legal', builder: (_, state) => LegalPage(initialTab: state.uri.queryParameters['tab'] ?? 'privacy')),
      appRoute(path: '/delete/info', builder: (_, _) => const DeleteInfoPage()),
      appRoute(path: '/delete/owner', builder: (_, _) => const DeleteOwnerPage()),
      appRoute(path: '/delete/confirm', builder: (_, _) => const DeleteConfirmPage()),
      appRoute(path: '/delete/done', builder: (_, state) => DeleteDonePage(cloud: state.uri.queryParameters['cloud'] == '1')),
      StatefulShellRoute.indexedStack(
        // Chi tiết/sửa sự kiện là màn toàn trang (prototype `data-shell="none"`): ẩn thanh tab đáy.
        builder: (context, state, shell) => OpenLastHost(child: SetupOfferHost(child: LocalMigrationHost(child: SyncOptInHost(child: AppShell(shell: shell, hideNav: state.uri.path.startsWith('/calendar/event') || state.uri.path.startsWith('/calendar/daily')))))),
        branches: [
          StatefulShellBranch(routes: [
            appRoute(
              path: '/notes',
              builder: (_, state) => NotesPage(scenario: state.uri.queryParameters['state'] ?? '', initialFilter: state.uri.queryParameters['filter'] ?? 'all'),
              routes: [
                appRoute(path: 'new', builder: (_, _) => const NewNotePage()),
                appRoute(path: 'templates', builder: (_, _) => const TemplatesPage()),
                appRoute(path: 'pinned', builder: (_, _) => const PinnedPage()),
                appRoute(path: 'gallery', builder: (_, _) => const NotesGalleryPage()),
                appRoute(path: 'smart', builder: (_, _) => const SmartFoldersPage(), routes: [
                  appRoute(path: ':id', builder: (_, state) => SmartFolderResultPage(folderId: state.pathParameters['id'] ?? '')),
                ]),
                appRoute(path: 'style/:id', builder: (_, state) => NoteStylePage(noteId: state.pathParameters['id'] ?? '')),
                appRoute(path: 'quick', builder: (_, _) => const QuickNotePage()),
                appRoute(path: 'presence/:id', builder: (_, state) => PresencePage(noteId: state.pathParameters['id'] ?? '')),
                appRoute(
                  path: 'editor',
                  // Chặn cả liên kết sâu: người không có quyền sửa không vào được trình soạn thảo "ghi chú mới".
                  redirect: (context, state) => ref.read(currentRoleProvider).canEdit ? null : '/notes',
                  builder: (_, state) => EditorRoute(
                    start: state.uri.queryParameters['start'] ?? 'blank',
                    folderId: state.uri.queryParameters['folder'] ?? '',
                    templateId: state.uri.queryParameters['tpl'] ?? '',
                  ),
                ),
                appRoute(
                  path: 'edit/:id',
                  // Ghi chú đã khóa mà chưa mở: mọi màn con (xuất, tìm, phiên bản…) về màn khóa của ghi chú, không lộ nội dung qua đường tắt.
                  redirect: (context, state) {
                    final id = state.pathParameters['id'] ?? '';
                    if (state.uri.path == '/notes/edit/$id') return null;
                    return ref.read(noteIsLockedProvider(id)) ? '/notes/edit/$id' : null;
                  },
                  // Đọc được với mọi vai trò (chỉ-đọc cho người xem); sửa bị chặn trong EditorNotifier.
                  builder: (_, state) => EditorRoute(noteId: state.pathParameters['id'] ?? ''),
                  routes: [
                    appRoute(path: 'attachments', builder: (_, state) => AttachmentsPage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'versions', builder: (_, state) => NoteVersionsPage(noteId: state.pathParameters['id'] ?? ''), routes: [
                      appRoute(path: 'compare', builder: (_, state) => NoteVersionComparePage(noteId: state.pathParameters['id'] ?? '', a: state.uri.queryParameters['a'], b: state.uri.queryParameters['b'])),
                      appRoute(path: 'scrub', builder: (_, state) => NoteVersionScrubPage(noteId: state.pathParameters['id'] ?? '', startAt: state.uri.queryParameters['v'])),
                      appRoute(path: ':vid', builder: (_, state) => NoteVersionViewPage(noteId: state.pathParameters['id'] ?? '', versionId: state.pathParameters['vid'] ?? ''), routes: [
                        appRoute(path: 'restore', builder: (_, state) => NoteVersionRestorePage(noteId: state.pathParameters['id'] ?? '', versionId: state.pathParameters['vid'] ?? '')),
                      ]),
                    ]),
                    appRoute(path: 'find', builder: (_, state) => NoteFindPage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'comments', builder: (_, state) => CommentsListPage(noteId: state.pathParameters['id'] ?? ''), routes: [
                      appRoute(path: 'new', builder: (_, state) => CommentNewPage(noteId: state.pathParameters['id'] ?? '', blockId: state.uri.queryParameters['block'])),
                      appRoute(path: ':tid', builder: (_, state) => CommentThreadPage(noteId: state.pathParameters['id'] ?? '', threadId: state.pathParameters['tid'] ?? '')),
                    ]),
                    appRoute(path: 'series', builder: (_, state) => EventNoteSeriesPage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'previous', builder: (_, state) => EventNotePreviousPage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'access', builder: (_, state) => EventNoteAccessPage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'meeting', builder: (_, state) => MeetingModePage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'toevent', builder: (_, state) => NoteToEventPage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'links', builder: (_, state) => NoteLinksPage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'export', builder: (_, state) => NoteExportPage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'lock', builder: (_, state) => NoteLockPage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'checkdue', builder: (_, state) => NoteCheckDuePage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'collapse', builder: (_, state) => NoteCollapsePage(noteId: state.pathParameters['id'] ?? '')),
                    appRoute(path: 'images', builder: (_, state) => NoteImagesPage(noteId: state.pathParameters['id'] ?? '')),
                  ],
                ),
                appRoute(path: 'tags', builder: (_, _) => const TagsPage()),
                appRoute(path: 'folders', builder: (_, _) => const FoldersPage()),
                appRoute(path: 'trash', builder: (_, _) => const TrashPage()),
                appRoute(path: 'sync', builder: (_, _) => const SyncStatusPage(), routes: [
                  appRoute(path: 'conflict/:opId', builder: (_, state) => SyncConflictPage(opId: state.pathParameters['opId'] ?? '')),
                  appRoute(path: 'pending', builder: (_, _) => const SyncPendingPage()),
                  appRoute(path: 'rejected/:opId', builder: (_, state) => SyncRejectedPage(opId: state.pathParameters['opId'] ?? '')),
                ]),
                appRoute(path: 'search', builder: (_, state) => SearchPage(noAccess: kDebugMode && state.uri.queryParameters['state'] == 'noaccess')),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            appRoute(
              path: '/calendar',
              builder: (_, state) => CalendarPage(scenario: state.uri.queryParameters['state'] ?? '', initialDay: parseDateKey(state.uri.queryParameters['d'])),
              routes: [
                appRoute(path: 'date/:d', builder: (_, state) => CalendarDatePage(day: parseDateKey(state.pathParameters['d']) ?? DateTime.now(), scenario: state.uri.queryParameters['state'] ?? '', jump: state.uri.queryParameters['j'] ?? '')),
                appRoute(path: 'daily/:d', builder: (_, state) => DailyNotePage(day: parseDateKey(state.pathParameters['d']) ?? DateTime.now())),
                appRoute(path: 'event/:id', builder: (_, state) => CalendarEventPage(eventId: state.pathParameters['id'] ?? '', occurrenceStart: occurrenceFromQuery(state.uri)), routes: [
                  appRoute(path: 'edit', builder: (_, state) => CalendarEventEditPage(eventId: state.pathParameters['id'] ?? '', occurrenceStart: occurrenceFromQuery(state.uri))),
                ]),
                // Chỉ tới được từ tạo nhanh (mang bản nháp theo); mở thẳng địa chỉ thì về Lịch.
                appRoute(
                  path: 'new',
                  redirect: (_, state) => state.extra is CalendarEvent ? null : '/calendar',
                  builder: (_, state) => CalendarEventEditPage.create(draft: state.extra! as CalendarEvent),
                ),
                appRoute(path: 'offline', builder: (_, _) => const CalendarOfflinePage()),
                appRoute(path: 'search', builder: (_, _) => const SearchPage(initialEvents: true)),
                appRoute(path: 'google', builder: (_, _) => const GcalOverlayPage()),
                appRoute(path: 'meetings', builder: (_, _) => const MeetingMarksPage(), routes: [
                  appRoute(path: 'find', builder: (_, _) => const MeetingFindPage()),
                  appRoute(path: 'tasks', builder: (_, _) => const MeetingTasksPage()),
                  appRoute(path: 'series/:eventId', builder: (_, state) => MeetingSeriesPage(eventId: state.pathParameters['eventId'] ?? '')),
                ]),
                appRoute(path: 'day-done', redirect: (_, _) => _labsOnly(ref, '/calendar'), builder: (_, _) => const TaskDonePage()),
                appRoute(path: 'list', builder: (_, state) => CalendarListPage(scenario: state.uri.queryParameters['state'] ?? '', initialDay: parseDateKey(state.uri.queryParameters['d']))),
                appRoute(path: 'week', builder: (_, state) => CalendarWeekPage(scenario: state.uri.queryParameters['state'] ?? '', initialDay: parseDateKey(state.uri.queryParameters['d']))),
                appRoute(path: 'day', builder: (_, state) => CalendarDayPage(scenario: state.uri.queryParameters['state'] ?? '', initialDay: parseDateKey(state.uri.queryParameters['d']))),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            appRoute(
              path: '/settings',
              builder: (_, _) => const SettingsPage(),
              routes: [
                appRoute(path: 'profile', builder: (_, _) => const ProfilePage()),
                appRoute(path: 'appearance', builder: (_, _) => const AppearancePage()),
                appRoute(path: 'text', builder: (_, _) => const TextSizePage()),
                appRoute(path: 'usage', builder: (_, _) => const UsagePage()),
                appRoute(path: 'offline', builder: (_, _) => const OfflinePrefsPage()),
                appRoute(path: 'layout', builder: (_, _) => const LayoutPage()),
                appRoute(path: 'scopes', builder: (_, _) => const ScopesPage()),
                appRoute(path: 'privacy', builder: (_, _) => const PrivacyPage(), routes: [
                  appRoute(path: 'crash', builder: (_, _) => const PrivacyCrashPage()),
                  appRoute(path: 'features', builder: (_, _) => const FeatureOffPage()),
                ]),
                appRoute(path: 'about', builder: (_, _) => const AboutPage()),
                appRoute(path: 'account', builder: (_, _) => const AccountPage()),
                appRoute(path: 'devices', builder: (_, _) => const DevicesPage()),
                appRoute(path: 'notes', builder: (_, _) => const NotesPrefsPage()),
                appRoute(path: 'gestures', builder: (_, _) => const GesturesPage()),
                appRoute(path: 'shortcuts', builder: (_, _) => const ShortcutsPage()),
                appRoute(path: 'export', builder: (_, _) => const ExportPage()),
                appRoute(path: 'import', builder: (_, _) => const ImportPage()),
                appRoute(path: 'log', builder: (_, _) => const SettingsLogPage()),
                appRoute(path: 'quick', builder: (_, _) => const QuickSettingsPage()),
                appRoute(path: 'setup', builder: (_, _) => const SetupPage()),
                appRoute(path: 'studio', builder: (_, _) => const StudioPage()),
                appRoute(path: 'reach', builder: (_, _) => const ReachPage()),
                appRoute(path: 'ime', redirect: (_, _) => _labsOnly(ref, '/settings'), builder: (_, _) => const ImeLabPage()),
                appRoute(path: 'merge-lab', redirect: (_, _) => _labsOnly(ref, '/settings'), builder: (_, _) => const MergeLabPage()),
                appRoute(path: 'security', builder: (_, _) => const SecurityPage()),
                appRoute(path: 'report', builder: (_, st) => ReportPage(kind: ReportKind.values.firstWhere((k) => k.name == st.uri.queryParameters['kind'], orElse: () => ReportKind.note), contentId: st.uri.queryParameters['id'] ?? '', workspaceId: st.uri.queryParameters['ws'])),
                appRoute(path: 'storage', builder: (_, _) => const StoragePage()),
                appRoute(path: 'offline-actions', builder: (_, _) => const OfflineActionsPage()),
                appRoute(path: 'calendar', builder: (_, _) => const CalendarSettingsPage()),
                appRoute(path: 'gcal', builder: (_, _) => const GcalPage(), routes: [
                  appRoute(path: 'disconnect', builder: (_, _) => const GcalDisconnectPage()),
                ]),
                appRoute(path: 'help', builder: (_, _) => const HelpPage()),
                appRoute(path: 'whatsnew', builder: (_, _) => const WhatsNewPage()),
                appRoute(path: 'notif', builder: (_, _) => const NotificationSettingsPage()),
                appRoute(path: 'region', builder: (_, _) => const RegionPage()),
                appRoute(path: 'sync', builder: (_, _) => const SyncSettingsPage()),
                appRoute(path: 'local-data', builder: (_, _) => const LocalDataPage()),
                appRoute(path: 'applock', builder: (_, _) => const AppLockPage()),
                appRoute(path: 'language', builder: (_, _) => const LanguagePage()),
              ],
            ),
          ]),
        ],
      ),
    ],
    errorBuilder: (_, state) => Scaffold(body: Center(child: Builder(builder: (context) => Text(context.l10n.routeNotFound('${state.uri}'))))),
  );
});
