import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../widgets/auth_widgets.dart';
import 'delete_widgets.dart';
import '../../../core/theme/app_motion.dart';

/// SCR-AUTH-DELETE-INFO — nói rõ 5 hậu quả; chạm từng mục để mở chi tiết.
class DeleteInfoPage extends StatefulWidget {
  const DeleteInfoPage({super.key});

  @override
  State<DeleteInfoPage> createState() => _DeleteInfoPageState();
}

class _DeleteInfoPageState extends State<DeleteInfoPage> {
  static const _items = [
    ('user', 'Hồ sơ, ảnh và email của bạn bị xóa', 'Tên, ảnh đại diện, email và cài đặt cá nhân bị xóa khỏi hệ thống. Bạn không đăng nhập lại được bằng tài khoản này.'),
    ('users', 'Bạn bị loại khỏi mọi không gian làm việc', 'Bạn rời 3 không gian: Studio Hoa Mai, Kuma 開発チーム, Gia đình. Nếu bạn là chủ sở hữu, bạn phải chuyển quyền hoặc xóa không gian trước (bước tiếp theo).'),
    ('note', 'Nội dung bạn tạo ở lại cho team', 'Ghi chú, bình luận bạn đã viết trong không gian chung vẫn ở lại để team không mất việc. Tên bạn hiển thị là “Người dùng đã xóa” (giả định, chờ chốt).'),
    ('link', 'Liên kết đăng nhập bị thu hồi', 'Quyền đăng nhập bằng Google/Apple đã cấp cho app bị thu hồi; Lịch Google (nếu có) cũng ngắt kết nối. Nếu thu hồi lỗi, app sẽ thử lại sau.'),
    ('bell_off', 'Thiết bị này ngừng nhận thông báo', 'Bạn bị đăng xuất, dữ liệu trên máy bị xóa và thiết bị ngừng nhận thông báo đẩy. Thời hạn xóa hoàn toàn trên máy chủ theo Chính sách quyền riêng tư (số ngày do bộ phận pháp lý chốt).'),
  ];

  int? _open;
  final _seen = <int>{};

  (Color, Color) _tone(AppTokens t, int i) => switch (i) {
        0 || 3 => (t.dangerSoft, t.danger),
        1 || 4 => (t.warnSoft, t.warn),
        _ => (t.successSoft, t.success),
      };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return DeleteScaffold(
      title: 'Xóa tài khoản',
      bottom: Row(children: [
        Expanded(child: PillButton(label: 'Giữ tài khoản', kind: BtnKind.tonal, onTap: () => context.canPop() ? context.pop() : context.go('/settings/profile'))),
        const SizedBox(width: AppTokens.s3),
        Expanded(child: PillButton(label: 'Tiếp tục xóa', kind: BtnKind.danger, onTap: () => context.push('/delete/owner'))),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s5),
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.dangerSoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
              child: AppIcon('alert', size: 26, color: t.danger),
            ),
            const SizedBox(width: AppTokens.d14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Trước khi xóa, bạn nên biết', style: ts(t.ink, 21, w: FontWeight.w800, h: 1.2, ls: -0.4)),
                const SizedBox(height: AppTokens.s1h),
                Text('Việc này không hoàn tác được. Chạm từng mục để xem chi tiết.', style: ts(t.ink2, 14)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.d18),
          Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTokens.rPill),
                child: LinearProgressIndicator(value: _seen.length / 5, minHeight: 8, backgroundColor: t.surface3, color: t.primary),
              ),
            ),
            const SizedBox(width: AppTokens.s3),
            Text('${_seen.length}/5', style: ts(t.ink3, 12)),
          ]),
          const SizedBox(height: AppTokens.d14),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(AppTokens.rLg),
              border: Border.all(color: t.line),
            ),
            child: Column(children: [
              for (var i = 0; i < _items.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
                _row(t, i),
              ],
            ]),
          ),
          const SizedBox(height: AppTokens.d18),
          Container(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s2),
            decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                AppIcon.sm('download', color: t.info),
                const SizedBox(width: AppTokens.s3),
                Text('Muốn giữ bản sao dữ liệu?', style: ts(t.info, 14)),
              ]),
              Padding(
                padding: const EdgeInsets.only(left: AppTokens.d30, top: AppTokens.s1),
                child: SizedBox(
                  height: AppTokens.touchMin,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Xuất dữ liệu trước',
                        style: ts(t.primary, 14, w: FontWeight.w700).copyWith(decoration: TextDecoration.underline, decorationColor: t.primary)),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: AppTokens.d14),
          Text('Bạn đang xóa tài khoản đăng nhập bằng Google (quan@example.com).', style: ts(t.ink3, 12)),
        ],
      ),
    );
  }

  Widget _row(AppTokens t, int i) {
    final (icon, title, desc) = _items[i];
    final (bg, fg) = _tone(t, i);
    final open = _open == i;
    return Semantics(
      button: true,
      expanded: open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          _open = open ? null : i;
          if (!open) _seen.add(i);
        }),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              IconTile(icon: icon, bg: bg, fg: fg, ring: _seen.contains(i) ? t.success : null),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: Text(title, style: ts(t.ink, 15, w: FontWeight.w700))),
              const SizedBox(width: AppTokens.s2),
              AnimatedRotation(turns: open ? .5 : 0, duration: context.motion.base, curve: AppMotion.standard, child: AppIcon.sm('chevron_d', color: t.ink2)),
            ]),
            AnimatedSize(
              duration: context.motion.base,
              curve: AppMotion.standard,
              alignment: Alignment.topCenter,
              child: open
                  ? Padding(padding: const EdgeInsets.only(left: AppTokens.d52, top: AppTokens.s2h, right: AppTokens.s1), child: Text(desc, style: ts(t.ink2, 14)))
                  : const SizedBox(width: double.infinity),
            ),
          ]),
        ),
      ),
    );
  }
}
