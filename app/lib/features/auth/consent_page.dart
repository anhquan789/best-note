import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/guards.dart';
import '../../core/theme/tokens.dart';
import '../../data/providers/privacy_providers.dart';
import '../../core/widgets/app_icon.dart';
import 'widgets/auth_widgets.dart';

/// SCR-PRIV-CONSENT — đồng ý đo lường, sau Đăng nhập và trước Giới thiệu.
/// Lựa chọn lưu cục bộ (`privacyProvider`, kèm phiên bản chính sách + lịch sử). TODO(M1): đồng bộ theo tài khoản, bật/tắt Firebase Analytics theo `canSendAnalytics`.
class ConsentPage extends ConsumerStatefulWidget {
  const ConsentPage({super.key});

  @override
  ConsumerState<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends ConsumerState<ConsentPage> {
  bool _peek = false, _saved = false;

  static const _rows = [
    ('event', '"note_created"'),
    ('screen', '"note_list"'),
    ('app_version', '"1.0.0 (42)"'),
    ('os', '"iOS 19.1"'),
    ('device', '"iPhone15,2"'),
    ('user_id', '"a91f…c3e (ẩn danh / anonymous)"'),
  ];
  static const _scan = [
    ('Tiêu đề ghi chú', false),
    ('Nội dung ghi chú', false),
    ('Bình luận', false),
    ('Email, tên', false),
    ('Mã ẩn danh', true),
  ];

  void _pick(bool agree) {
    if (_saved) return;
    setState(() => _saved = true);
    // Ghi lựa chọn (kể cả "Không đồng ý" để không hỏi lại). Báo lỗi là lựa chọn riêng, mặc định tắt.
    ref.read(privacyProvider.notifier).choose(shareUsage: agree, crashReports: false);
    final session = ref.read(sessionProvider.notifier)..consent();
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (mounted) context.go(session.takePending('/intro'));
    });
  }

  Widget _box(AppTokens t, {required bool yes, required String title, required List<String> items}) {
    final c = yes ? t.success : t.danger;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(AppTokens.rLg),
        border: Border.all(color: c, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            AppIcon(yes ? 'check' : 'x', color: c),
            const SizedBox(width: AppTokens.s2),
            Text(title, style: ts(c, 17, w: FontWeight.w700)),
          ]),
          const SizedBox(height: AppTokens.s2),
          for (final s in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTokens.d5),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: AppIcon.sm(yes ? 'check' : 'x', color: c)),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: Text(s, style: ts(t.ink, 16, h: 1.4))),
              ]),
            ),
        ],
      ),
    );
  }

  Widget _code(AppTokens t) {
    TextStyle m(Color c) => TextStyle(fontFamily: 'Menlo', fontSize: AppTokens.tCode, height: 1.7, color: c);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppTokens.s3),
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('{', style: m(t.ink)),
          for (var i = 0; i < _rows.length; i++)
            Text.rich(TextSpan(children: [
              TextSpan(text: '  ${_rows[i].$1}', style: m(t.info)),
              TextSpan(text: ': ', style: m(t.ink)),
              TextSpan(text: _rows[i].$2 + (i < _rows.length - 1 ? ',' : ''), style: m(t.success)),
            ])),
          Text('}', style: m(t.ink)),
        ]),
      ),
    );
  }

  Widget _chips(AppTokens t) => Padding(
        padding: const EdgeInsets.only(top: AppTokens.s3),
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (label, inc) in _scan)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
              decoration: BoxDecoration(
                color: inc ? t.successSoft : t.dangerSoft,
                borderRadius: BorderRadius.circular(AppTokens.rPill),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppIcon.sm(inc ? 'check' : 'x', color: inc ? t.success : t.danger),
                const SizedBox(width: AppTokens.s1),
                Flexible(child: Text('$label: ${inc ? 'có' : 'không có'}', style: ts(inc ? t.success : t.danger, 12, w: FontWeight.w700))),
              ]),
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: AuthStage(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, AppTokens.s4),
                  child: Column(
                    children: [
                      Container(
                        width: 104,
                        height: 104,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.d32)),
                        child: AppIcon('shield', size: 40, color: t.info),
                      ),
                      const SizedBox(height: AppTokens.s3),
                      Text('Bạn có muốn giúp cải thiện Team Notes?',
                          textAlign: TextAlign.center, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.25, ls: -0.2)),
                      const SizedBox(height: AppTokens.s2),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                        child: Text('Chọn nào cũng được và mọi tính năng vẫn dùng đầy đủ. Chưa chọn thì app chưa gửi gì cả.',
                            textAlign: TextAlign.center, style: ts(t.ink2, 16, h: 1.5)),
                      ),
                      const SizedBox(height: AppTokens.s4),
                      _box(t, yes: true, title: 'Chúng tôi chỉ đo', items: const [
                        'Màn hình bạn mở, nút bạn chạm (ví dụ “tạo ghi chú”)',
                        'Mẫu máy, hệ điều hành, phiên bản app',
                        'Mã ẩn danh, không phải email',
                      ]),
                      const SizedBox(height: AppTokens.s3),
                      _box(t, yes: false, title: 'Không bao giờ thu', items: const [
                        'Nội dung và tiêu đề ghi chú, bình luận',
                        'Tên người, email, tên không gian làm việc',
                        'Vị trí, danh bạ, ảnh',
                      ]),
                      const SizedBox(height: AppTokens.s3),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppTokens.s4),
                        decoration: cardDecoration(t, radius: AppTokens.rLg),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Để làm gì?', style: ts(t.ink, 16, w: FontWeight.w700)),
                          const SizedBox(height: AppTokens.s2),
                          Text('Biết tính năng nào hay dùng, chỗ nào hay bị bỏ dở, để sửa app cho dễ dùng hơn. Không dùng để quảng cáo.',
                              style: ts(t.ink2, 14, h: 1.5)),
                          const SizedBox(height: AppTokens.s4),
                          Text('Ai nhận dữ liệu?', style: ts(t.ink, 16, w: FontWeight.w700)),
                          const SizedBox(height: AppTokens.s2),
                          Text('Google Firebase Analytics', style: ts(t.ink2, 14)),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.push('/legal?tab=privacy'),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 44),
                              child: Row(children: [
                                AppIcon.sm('note', color: t.primary),
                                const SizedBox(width: AppTokens.s2),
                                Expanded(child: Text('Đọc chính sách quyền riêng tư', style: ts(t.primary, 16, w: FontWeight.w700))),
                              ]),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: AppTokens.s3),
                      PillButton(
                        label: _peek ? 'Ẩn sự kiện mẫu' : 'Xem một sự kiện mẫu',
                        kind: BtnKind.tonal,
                        leading: 'info',
                        onTap: () => setState(() => _peek = !_peek),
                      ),
                      if (_peek) ...[_code(t), _chips(t)],
                      const SizedBox(height: AppTokens.s2),
                      Text(
                        'Nếu máy của bạn đang hạn chế theo dõi, app luôn tôn trọng cài đặt đó dù bạn chọn Đồng ý. Bạn đổi ý lúc nào cũng được ở Cài đặt › Quyền riêng tư.',
                        style: ts(t.ink3, 12, h: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            BottomBar(
              child: SafeArea(
                top: false,
                child: Row(children: [
                  Expanded(child: PillButton(label: 'Không đồng ý', kind: BtnKind.tonal, onTap: _saved ? null : () => _pick(false))),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: PillButton(label: 'Đồng ý', kind: BtnKind.tonal, onTap: _saved ? null : () => _pick(true))),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
