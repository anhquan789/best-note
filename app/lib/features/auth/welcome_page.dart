import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import 'widgets/auth_widgets.dart';

/// SCR-AUTH-LANG (WELCOME có nút đổi ngôn ngữ).
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: AuthStage(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppLogo(size: 44),
                    const SizedBox(height: 16),
                    Text('Chào mừng đến Team Calendar Notes', style: ts(t.ink, 28, w: FontWeight.w800, h: 1.12, ls: -0.7)),
                    const SizedBox(height: 8),
                    Text('Lịch và ghi chú cho cả team — cùng viết, cùng lên lịch, mất mạng vẫn làm việc.', style: ts(t.ink2, 16, h: 1.5)),
                    const SizedBox(height: 20),
                    const Center(child: _PhonePreview()),
                    const SizedBox(height: 12),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppIcon.sm('clock', color: t.ink2),
                          const SizedBox(width: 6),
                          Flexible(child: Text('Thứ Tư, 21/10/2026 · 14:30', style: ts(t.ink2, 14), overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(999)),
                      child: Row(
                        children: [
                          AppIcon('globe', color: t.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text.rich(
                              TextSpan(children: [
                                TextSpan(text: 'Ngôn ngữ: ', style: ts(t.primary, 16, w: FontWeight.w700)),
                                TextSpan(text: 'Tiếng Việt', style: ts(t.primary, 16, w: FontWeight.w800)),
                              ]),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('Đổi ngôn ngữ', style: ts(t.primary, 16, w: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const NoteBox(
                      tone: NoteTone.info,
                      icon: 'globe',
                      text: 'Đã chọn sẵn theo ngôn ngữ của máy. Chạm ngôn ngữ khác để xem thử ngay.',
                    ),
                    const SizedBox(height: 12),
                    Text('Ghi chú bạn viết giữ nguyên, không bị dịch. Đổi lại được trong Cài đặt.', style: ts(t.ink3, 12)),
                  ],
                ),
              ),
            ),
            BottomBar(child: PillButton(label: 'Bắt đầu', onTap: () => context.go('/login'))),
          ],
        ),
      ),
    );
  }
}

/// `.lg-phone` — thẻ mô phỏng màn Ghi chú.
class _PhonePreview extends StatelessWidget {
  const _PhonePreview();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget row(String title, String sub, Color bar) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: t.line))),
          child: Row(children: [
            Container(width: 4, height: 36, decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: ts(t.ink, 14, w: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(sub, style: ts(t.ink3, 12)),
              ]),
            ),
          ]),
        );
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: t.line),
        boxShadow: const [
          BoxShadow(color: Color(0x1F14181C), offset: Offset(0, 6), blurRadius: 20),
          BoxShadow(color: Color(0x0F14181C), offset: Offset(0, 2), blurRadius: 6),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
                  child: Row(children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: const Color(0xFF0F766E), borderRadius: BorderRadius.circular(8)),
                      child: Text('H', style: ts(Colors.white, 12, w: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Studio Hoa Mai', style: ts(t.ink, 16, w: FontWeight.w700))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(999)),
                      child: Text('Hôm nay', style: ts(t.primary, 12, w: FontWeight.w700)),
                    ),
                  ]),
                ),
                Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 6), child: Text('Ghi chú', style: ts(t.ink, 22, w: FontWeight.w800, h: 1.2, ls: -0.4))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: Row(children: [
                    Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(color: t.successSoft, borderRadius: BorderRadius.circular(999)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: t.success, shape: BoxShape.circle)),
                        const SizedBox(width: 6),
                        Text('Đã đồng bộ', style: ts(t.success, 12, w: FontWeight.w700)),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    Text('3 ghi chú', style: ts(t.ink3, 12)),
                  ]),
                ),
                row('Họp kế hoạch quý 4', 'Công việc: Gửi báo giá', t.eventColors[0]),
                row('顧客インタビューまとめ', 'Người chỉnh sửa', t.eventColors[2]),
              ],
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: t.primary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [BoxShadow(color: Color(0x1F14181C), offset: Offset(0, 6), blurRadius: 20)],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppIcon.sm('plus', color: t.primaryInk),
                const SizedBox(width: 6),
                Text('Tạo ghi chú', style: ts(t.primaryInk, 14, w: FontWeight.w700)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
