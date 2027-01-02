import 'package:flutter/material.dart';
import '../../l10n/note_text_l10n.dart';
import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/providers/note_lock_providers.dart';
import '../../data/security/note_lock.dart';
import 'note_lock_strings.dart';

/// SCR-NOTE-LOCK (Gói WP-05, lát 1) — khóa riêng từng ghi chú: bật/tắt, ẩn xem trước (danh sách, tìm kiếm), khóa lại sau (Ngay / 1 phút / 5 phút).
/// Xác thực bằng sinh trắc học hoặc mã thiết bị qua `AppLockService`; chưa có dịch vụ (bản release hiện tại) thì không bật được. Cài đặt lưu trên máy này.
/// Tắt khóa phải xác nhận. Trạng thái: tắt, bật, chưa khả dụng.
class NoteLockPage extends ConsumerWidget {
  const NoteLockPage({super.key, required this.noteId});
  final String noteId;

  Future<void> _turnOff(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.edLock.offTitle),
        content: Text(context.edLock.offText),
        actions: [
          TextButton(key: const Key('nl-off-keep'), onPressed: () => Navigator.of(c).pop(false), child: Text(context.edLock.keep)),
          TextButton(key: const Key('nl-off-confirm'), onPressed: () => Navigator.of(c).pop(true), child: Text(context.edLock.turnOff)),
        ],
      ),
    );
    if (ok == true) ref.read(noteLockSettingsProvider.notifier).set(noteId, const NoteLockSettings());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final s = ref.watch(noteLockSettingsProvider)[noteId] ?? const NoteLockSettings();
    final available = ref.watch(noteLockAvailableProvider);
    void set(NoteLockSettings v) => ref.read(noteLockSettingsProvider.notifier).set(noteId, v);
    Widget switchRow(String key, String title, String sub, bool value, ValueChanged<bool>? onChanged) => Semantics(
          toggled: value,
          enabled: onChanged != null,
          label: title,
          excludeSemantics: true, onTap: onChanged == null ? null : () => onChanged(!value),
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: onChanged == null ? null : () => onChanged(!value),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(title, style: ts(onChanged == null ? t.ink3 : t.ink, AppTokens.tBody, w: FontWeight.w700)),
                    Text(sub, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
                  ]),
                ),
                const SizedBox(width: AppTokens.s3),
                ExcludeSemantics(child: IgnorePointer(child: Switch(value: value, onChanged: onChanged == null ? null : (_) {}))),
              ]),
            ),
          ),
        );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.edLock.title, backLabel: context.edLock.back, onBack: () => context.canPop() ? context.pop() : context.go('/notes/edit/$noteId')),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
              children: [
                if (!available) ...[NoteBox(key: Key('nl-unavailable'), icon: 'lock', text: context.edLock.unavailable), const SizedBox(height: AppTokens.s3)],
                if (s.enabled) ...[NoteBox(key: const Key('nl-local-only'), icon: 'cloud_off', text: '${context.l10n.syncLocalOnly}. ${context.l10n.syncLocalOnlyHint}'), const SizedBox(height: AppTokens.s3)],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                  decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                  child: Column(children: [
                    switchRow('nl-switch', context.edLock.switchLabel, context.edLock.switchSub, s.enabled, available || s.enabled ? (v) {
                      if (!v) {
                        _turnOff(context, ref);
                        return;
                      }
                      set(s.copyWith(enabled: true));
                      ref.read(noteLockActionsProvider).markUnlocked(noteId);
                    } : null),
                    if (s.enabled) ...[
                      Divider(height: AppTokens.stroke, thickness: AppTokens.stroke, color: t.line),
                      switchRow('nl-hide', context.edLock.hideLabel, context.edLock.hideSub, s.hidePreview, (v) => set(s.copyWith(hidePreview: v))),
                      Divider(height: AppTokens.stroke, thickness: AppTokens.stroke, color: t.line),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppTokens.s3),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(context.edLock.relockLabel, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                          const SizedBox(height: AppTokens.s2),
                          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
                            for (final r in NoteRelock.values)
                              Semantics(
                                button: true,
                                selected: s.relock == r,
                                label: context.l10n.noteRelockLabel(r),
                                excludeSemantics: true, onTap: () => set(s.copyWith(relock: r)),
                                child: GestureDetector(
                                  key: Key('nl-relock-${r.name}'),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => set(s.copyWith(relock: r)),
                                  child: Container(
                                    constraints: const BoxConstraints(minHeight: AppTokens.touch),
                                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
                                    decoration: BoxDecoration(color: s.relock == r ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: s.relock == r ? Border.all(color: t.primary) : null),
                                    child: Center(widthFactor: 1, child: Text(context.l10n.noteRelockLabel(r), style: ts(s.relock == r ? t.primary : t.ink, AppTokens.tSm, w: FontWeight.w700))),
                                  ),
                                ),
                              ),
                          ]),
                        ]),
                      ),
                    ],
                  ]),
                ),
                const SizedBox(height: AppTokens.s4),
                Text(s.enabled ? context.edLock.infoOn : context.edLock.infoOff, style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
