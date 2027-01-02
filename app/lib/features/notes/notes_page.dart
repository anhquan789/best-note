import 'package:flutter/foundation.dart' show kDebugMode;
import '../../l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import '../../data/workspace/workspace_policy.dart' show initialOf;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/setup_flow.dart';
import '../../data/settings/gesture_prefs.dart' show effectiveSwipe;
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/sync_text.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_open_skeleton.dart';
import '../../core/widgets/connectivity_banner.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../core/widgets/workspace_switcher_sheet.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/sync/connectivity_states.dart';
import '../../core/widgets/load_phase.dart';
import '../../core/widgets/offline_no_data.dart';
import '../../data/sync/sync_coordinator.dart' show SyncMode;
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/fake/fake_notes_repository.dart';
import '../../data/models/folder.dart';
import '../../data/models/note.dart';
import '../../data/models/tag.dart';
import '../../data/providers/folders_providers.dart';
import '../../data/providers/tags_providers.dart';
import '../../data/repositories/notes_repository.dart';
import '../../data/providers/notes_providers.dart';
import 'note_actions_sheet.dart';
import '../../data/providers/inbox_providers.dart';
import '../../data/workspace/workspace_policy.dart' show totalUnreadElsewhere;
import 'widgets/note_row.dart';
import 'widgets/notes_header.dart';
import '../../l10n/l10n.dart';
import '../../data/providers/entry_providers.dart';

/// SCR-NOTE-LIST (prototype: screens/03-notes/note-list.html).
/// Trạng thái: default, loading (khung xương), empty (theo vai trò), error (thử lại), ngoại tuyến.
/// [scenario] chỉ để thử trạng thái: '', `empty`, `loading`, `error` (prototype `?state=`).
class NotesPage extends StatelessWidget {
  const NotesPage({super.key, this.scenario = '', this.initialFilter = 'all'});
  final String scenario;

  /// Bộ lọc ban đầu: `all`, `pin`, `f:<folderId>`, `t:<tagId>` (từ màn Thẻ).
  final String initialFilter;

  static const _scenarios = {
    'empty': FakeNotesScenario.empty,
    'loading': FakeNotesScenario.loading,
    'error': FakeNotesScenario.error,
  };

  @override
  Widget build(BuildContext context) {
    // Kịch bản chỉ có tác dụng ở debug/test, và đi qua provider override chứ không qua giao diện repository.
    final s = _scenarios[scenario];
    if (!kDebugMode || s == null) return _NotesView(initialFilter: initialFilter);
    return ProviderScope(overrides: [notesRepositoryProvider.overrideWithValue(FakeNotesRepository(s))], child: _NotesView(initialFilter: initialFilter));
  }
}

class _NotesView extends ConsumerStatefulWidget {
  const _NotesView({required this.initialFilter});
  final String initialFilter;

  @override
  ConsumerState<_NotesView> createState() => _NotesPageState();
}

class _NotesPageState extends ConsumerState<_NotesView> {
  /// Giá trị: `all`, `pin`, `f:tên-thư-mục` hoặc `t:thẻ`.
  late String _filter = widget.initialFilter;

  @override
  void didUpdateWidget(_NotesView old) {
    super.didUpdateWidget(old);
    // Tab Ghi chú được giữ sống: mở lại từ màn Thẻ với bộ lọc khác thì áp dụng bộ lọc mới.
    if (old.initialFilter != widget.initialFilter) _filter = widget.initialFilter;
  }

  bool _match(NoteItem n, String filter) {
    if (filter == 'all') return true;
    if (filter == 'pin') return n.pinned;
    if (filter.startsWith('f:')) return n.folderId == filter.substring(2);
    if (filter.startsWith('t:')) return n.tagIds.contains(filter.substring(2));
    return true;
  }

  void _toast(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  SyncPill? _syncPill(bool offline) {
    final block = ref.watch(syncBlockProvider);
    var status = ref.watch(syncStatusProvider).asData?.value;
    // Số của không gian chung chỉ đọc khi đồng bộ chạy được và đã có trạng thái (không mở DB vô ích).
    if (block == SyncBlock.none && status != null) {
      status = status.withShared(rejected: ref.watch(sharedRejectedCountProvider).asData?.value ?? 0, conflicts: ref.watch(sharedConflictCountProvider).asData?.value ?? 0);
    }
    return syncPill(context.l10n, block: block, status: status, offline: offline);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final notes = ref.watch(notesProvider);
    final offline = ref.watch(offlineProvider);
    final ws = ref.watch(currentWorkspaceProvider);
    final syncing = ref.watch(syncStatusProvider).asData?.value.mode == SyncMode.syncing;
    final role = ref.watch(currentRoleProvider);
    final canEdit = role.canEdit;
    final gest = ref.watch(gesturePrefsProvider);
    // Quyền theo vai trò: hành động bị khóa thì bên vuốt đó thành "Giữ nguyên" (cài đặt đã lưu không đổi).
    final swipeL = effectiveSwipe(gest.swipeLeft, role), swipeR = effectiveSwipe(gest.swipeRight, role);

    // Thư mục có một nguồn duy nhất (foldersProvider): tạo/đổi tên/xóa ở màn Thư mục là bộ lọc và nhãn ở đây đổi theo.
    final foldersAsync = ref.watch(foldersProvider);
    final folders = foldersAsync.asData?.value ?? const <Folder>[];
    final tagsAsync = ref.watch(tagsProvider);
    final tags = tagsAsync.asData?.value ?? const <Tag>[];
    final folderNames = {for (final f in folders) f.id: f.name};
    final snapshot = notes.asData?.value;
    final loaded = snapshot?.notes;
    final hasData = loaded != null && loaded.isNotEmpty;
    // Bộ lọc trỏ tới thẻ/thư mục không còn tồn tại (đã xóa, hoặc link cũ) thì quay về "Tất cả".
    var filter = _filter;
    if (filter.startsWith('f:') && foldersAsync.hasValue && !folders.any((f) => f.id == filter.substring(2))) filter = 'all';
    if (filter.startsWith('t:') && tagsAsync.hasValue && !tags.any((g) => g.id == filter.substring(2))) filter = 'all';
    if (filter != _filter) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _filter = filter);
      });
    }
    final items = (loaded ?? const <NoteItem>[]).where((n) => _match(n, filter)).toList();
    final pins = items.where((n) => n.pinned).toList();
    final rest = items.where((n) => !n.pinned).toList();

    // Pha tải thật: lần đầu, đang cập nhật dữ liệu đã lưu, dùng dữ liệu đã lưu khi ngoại tuyến, xong, lỗi.
    final phase = loadPhase(hasCache: notes.hasValue, loading: notes.isLoading, offline: offline, error: notes.hasError);

    // Trạng thái không phải danh sách (đang tải, lỗi, trống, không có kết quả) là một khối; còn lại là danh sách dựng lười.
    final Widget? stateBody = notes.when(
      skipLoadingOnRefresh: notes.hasValue && !notes.hasError, // đã có danh sách thì giữ nguyên khi đọc lại; thử lại sau lỗi vẫn hiện đang tải
      loading: () => AppOpenSkeleton(phase: phase), // lần đầu (chưa có dữ liệu trên máy): khung xương, chờ lâu thì giải thích; tải lại khi đã có dữ liệu: "đang cập nhật"
      error: (e, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.noteViewsErrorTitle,
        text: e is NotesLoadException ? context.l10n.errMsg(e.message) : context.l10n.notesLoadErrorText,
        actions: [
          PillButton(
            label: context.l10n.noteViewsRetry,
            kind: BtnKind.tonal,
            leading: 'refresh',
            expand: false,
            onTap: () {
              _toast(context.l10n.notesRetrying);
              ref.invalidate(notesProvider);
            },
          ),
        ],
      ),
      data: (snap) {
        final all = snap.notes;
        if (all.isEmpty) {
          final syncState = ref.watch(syncStatusProvider).asData?.value; // chưa biết trạng thái đồng bộ thì chưa kết luận
          if (syncState != null && showOfflineNoData(offline: offline, noteCount: 0, lastSyncedAt: syncState.lastSyncedAt)) {
            // Mở app lần đầu mà không có mạng: trang trống KHÔNG có nghĩa là chưa có ghi chú.
            return OfflineNoData(
              onRetry: () async {
                ref.invalidate(notesProvider);
                await ref.read(syncNowActionProvider)();
              },
            );
          }
          return StateBlock(
            art: const ToneArt(icon: 'notes', tone: NoteTone.neutral),
            title: context.l10n.noteViewsEmptyTitle,
            text: teamCopy(ref, context.l10n.notesEmptyText, solo: context.l10n.notesEmptyTextSolo),
            actions: [
              if (canEdit)
                PillButton(label: context.l10n.notesCreate, leading: 'plus', expand: false, onTap: () => context.push('/notes/new'))
              else
                Text(context.l10n.notesViewOnlyCreate, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm)),
            ],
          );
        }
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s8, horizontal: AppTokens.s6),
            child: Text(context.l10n.notesNoneInFilter, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm)),
          );
        }
        return null;
      },
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                LoadPhaseAnnouncer(phase: phase),
                NotesAppBar(
                  showInbox: ref.watch(entryAvailableProvider(Entry.inbox)),
                  workspaceName: ws?.name ?? context.l10n.wsDefaultName,
                  workspaceInitial: ws?.initial ?? initialOf(context.l10n.wsDefaultName),
                  workspaceColor: context.tokens.eventColors[(ws?.colorIndex ?? 0) % context.tokens.eventColors.length],
                  onWorkspaceTap: () => showWorkspaceSwitcher(context),
                  unread: ref.watch(inboxUnreadProvider),
                  unreadElsewhere: totalUnreadElsewhere(ref.watch(workspacesProvider).asData?.value ?? const [], ref.watch(currentWorkspaceIdProvider)),
                ),
                ConnectivityBanner(kind: bannerKind(offline: offline, syncing: syncing), onDetails: () => context.push('/notes/sync')),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverList(
                        delegate: SliverChildListDelegate([
                          LargeTitle(context.l10n.notesTitle),
                          // Chỉ khi đã có ghi chú: đang tải hoặc tải lỗi thì chưa biết gì để khẳng định đã đồng bộ hay đếm số (#621).
                          if (hasData) SyncRow(noteCount: loaded.length, pill: _syncPill(offline), onPillTap: () => context.push('/notes/sync')),
                          if (hasData) _PinnedLink(onTap: () => context.push('/notes/pinned')),
                          if (hasData) FilterChips(selected: filter, onSelected: (f) => setState(() => _filter = f), folders: folders, tags: tags),
                        ]),
                      ),
                      if (stateBody != null)
                        SliverToBoxAdapter(child: stateBody)
                      else ...[
                        if (pins.isNotEmpty) ...[
                          SliverToBoxAdapter(child: SectionHeader(context.l10n.pinnedPinned)),
                          NoteListSliver(notes: pins, folderNames: folderNames, onOpen: (n) => context.push('/notes/edit/${n.id}'), onActions: (n) => showNoteActionsSheet(context, ref, n), swipeLeft: swipeL, swipeRight: swipeR, onSwipe: (n, a) => runSwipeAction(context, ref, n, a)),
                        ],
                        if (filter != 'pin' && rest.isNotEmpty) ...[
                          SliverToBoxAdapter(child: SectionHeader(context.l10n.notesTitle)),
                          NoteListSliver(notes: rest, folderNames: folderNames, onOpen: (n) => context.push('/notes/edit/${n.id}'), onActions: (n) => showNoteActionsSheet(context, ref, n), swipeLeft: swipeL, swipeRight: swipeR, onSwipe: (n, a) => runSwipeAction(context, ref, n, a)),
                        ],
                      ],
                      const SliverToBoxAdapter(child: SizedBox(height: AppTokens.d96)),
                    ],
                  ),
                ),
              ],
            ),
            if (hasData && canEdit)
              // Nút chính nằm cùng bên tay cầm đã lưu ở SCR-SET-REACH / Studio (trong tầm ngón cái).
              Positioned(
                left: ref.watch(personalizeProvider).leftHand ? AppTokens.s4 : null,
                right: ref.watch(personalizeProvider).leftHand ? null : AppTokens.s4,
                bottom: AppTokens.s4,
                child: _Fab(
                  key: const Key('notes-fab'),
                  onTap: () => context.push('/notes/new'),
                  onLongPress: () {
                    _markFabHintSeen(ref);
                    context.push('/notes/templates');
                  },
                ),
              ),
            if (hasData && canEdit && ref.watch(scopedSettingsProvider).valueOf(defNotesFabHintSeen) != true)
              Positioned(
                left: ref.watch(personalizeProvider).leftHand ? AppTokens.s4 : null,
                right: ref.watch(personalizeProvider).leftHand ? null : AppTokens.s4,
                bottom: AppTokens.s4 + AppTokens.d56 + AppTokens.s2,
                child: _FabHint(onClose: () => _markFabHintSeen(ref)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Lối vào SCR-NOTE-PINNED (Ghim và Gần đây).
class _PinnedLink extends StatelessWidget {
  const _PinnedLink({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: context.l10n.pinnedTitle,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
            child: Row(children: [
              AppIcon.sm('pin', color: t.accent),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: Text(context.l10n.pinnedTitle, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700))),
              AppIcon.sm('chevron_r', color: t.ink3),
            ]),
          ),
        ),
      ),
    );
  }
}

void _markFabHintSeen(WidgetRef ref) {
  if (ref.read(scopedSettingsProvider).valueOf(defNotesFabHintSeen) != true) ref.read(scopedSettingsProvider.notifier).set(defNotesFabHintSeen, true);
}

/// Chú thích nổi lần đầu trên nút "+": giữ để chọn mẫu. Đóng được, chỉ hiện một lần.
class _FabHint extends StatelessWidget {
  const _FabHint({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      key: const Key('fab-hint'),
      padding: const EdgeInsetsDirectional.only(start: AppTokens.s3),
      decoration: BoxDecoration(color: t.ink, borderRadius: BorderRadius.circular(AppTokens.rMd), boxShadow: t.elev2),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(context.l10n.notesFabHint, style: ts(t.bg, AppTokens.tXs, w: FontWeight.w700)),
        Semantics(
          button: true,
          label: context.l10n.notesFabHintClose,
          excludeSemantics: true, onTap: onClose,
          child: GestureDetector(
            key: const Key('fab-hint-close'),
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: SizedBox(width: AppTokens.touchMin, height: AppTokens.touchMin, child: Center(child: AppIcon.sm('x', color: t.bg))),
          ),
        ),
      ]),
    );
  }
}

class _Fab extends StatelessWidget {
  const _Fab({super.key, required this.onTap, required this.onLongPress});
  final VoidCallback onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: context.l10n.notesCreate,
      onLongPressHint: context.l10n.notesFabPickTemplate,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          width: AppTokens.d56,
          height: AppTokens.d56,
          decoration: BoxDecoration(
            color: t.primary,
            borderRadius: BorderRadius.circular(AppTokens.d18),
            boxShadow: t.elev2,
          ),
          alignment: Alignment.center,
          child: AppIcon('plus', color: t.primaryInk),
        ),
      ),
    );
  }
}
