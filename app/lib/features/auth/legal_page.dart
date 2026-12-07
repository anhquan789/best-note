import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/env/app_env.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import 'widgets/auth_widgets.dart';
import '../../core/theme/app_motion.dart';

/// SCR-AUTH-LEGAL — Quyền riêng tư / Điều khoản / Hỗ trợ, có mục lục và thanh tiến độ đọc.
/// Nội dung là bản nháp minh họa (pháp lý chốt sau: T701/T702). Chưa làm trạng thái ngoại tuyến.
class LegalPage extends ConsumerStatefulWidget {
  const LegalPage({super.key, this.initialTab = 'privacy'});
  final String initialTab;

  @override
  ConsumerState<LegalPage> createState() => _LegalPageState();
}

class _Sec {
  const _Sec(this.id, this.title, this.body);
  final String id, title, body;
}

const _tabs = [('privacy', 'Quyền riêng tư'), ('terms', 'Điều khoản'), ('support', 'Hỗ trợ')];

const _secs = <String, List<_Sec>>{
  'privacy': [
    _Sec('p1', 'Chúng tôi thu thập gì', 'Tên, email và ảnh từ tài khoản Google/Apple khi bạn cho phép; nội dung ghi chú, lịch bạn tạo; thông tin thiết bị cần để đồng bộ.'),
    _Sec('p2', 'Dùng dữ liệu để làm gì', 'Chỉ để vận hành app: đăng nhập, đồng bộ, thông báo. Không bán dữ liệu và không dùng nội dung ghi chú để quảng cáo.'),
    _Sec('p3', 'Chia sẻ với ai', 'Thành viên cùng không gian làm việc thấy nội dung theo vai trò. Nhà cung cấp hạ tầng chỉ xử lý theo hợp đồng.'),
    _Sec('p4', 'Quyền của bạn và xóa dữ liệu', 'Bạn có thể xuất dữ liệu và xóa tài khoản ngay trong app hoặc qua trang web. Thời hạn xóa hoàn tất: theo chính sách (chốt bởi pháp lý).'),
  ],
  'terms': [
    _Sec('t1', 'Chấp nhận điều khoản', 'Khi đăng nhập và dùng app, bạn đồng ý với các điều khoản này. Nếu không đồng ý, vui lòng không dùng app.'),
    _Sec('t2', 'Tài khoản và không gian', 'Bạn chịu trách nhiệm về tài khoản của mình. Chủ sở hữu quản lý thành viên và quyền trong không gian làm việc.'),
    _Sec('t3', 'Nội dung của bạn', 'Nội dung thuộc về bạn và team của bạn. Không đăng nội dung vi phạm pháp luật hoặc lạm dụng người khác.'),
    _Sec('t4', 'Chấm dứt và thay đổi', 'Bạn có thể xóa tài khoản bất cứ lúc nào. Khi điều khoản thay đổi quan trọng, app sẽ thông báo trước.'),
  ],
  'support': [
    _Sec('s1', 'Liên hệ hỗ trợ', 'Gửi email và kèm số phiên bản bên dưới để chúng tôi hỗ trợ nhanh hơn. Hỗ trợ bằng tiếng Việt, English, 日本語 (giờ làm việc).'),
    _Sec('s2', 'Báo cáo nội dung lạm dụng', 'Gặp nội dung hoặc người dùng lạm dụng? Dùng Cài đặt › Báo cáo trong app để gửi cho hỗ trợ.'),
    _Sec('s3', 'Xóa tài khoản', 'Xóa trong app (Hồ sơ › Xóa tài khoản) hoặc qua trang web nếu bạn không còn thiết bị.'),
  ],
};

class _LegalPageState extends ConsumerState<LegalPage> {
  late String _tab = _tabs.any((e) => e.$1 == widget.initialTab) ? widget.initialTab : 'privacy';
  final _scroll = ScrollController();
  final _tocScroll = ScrollController();
  final _keys = <String, GlobalKey>{for (final l in _secs.values) for (final s in l) s.id: GlobalKey()};
  final _chipKeys = <String, GlobalKey>{for (final l in _secs.values) for (final s in l) s.id: GlobalKey()};
  final _viewport = GlobalKey();
  double _progress = 0;
  String? _current;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_spy);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _tocScroll.dispose();
    super.dispose();
  }

  void _setTab(String k) {
    setState(() {
      _tab = k;
      _progress = 0;
      _current = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) => _spy());
  }

  void _spy() {
    if (!_scroll.hasClients) return;
    final list = _secs[_tab]!;
    final vp = _viewport.currentContext?.findRenderObject() as RenderBox?;
    if (vp == null) return;
    final top = vp.localToGlobal(Offset.zero).dy + 24;
    var cur = list.first.id;
    for (final s in list) {
      final box = _keys[s.id]!.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.localToGlobal(Offset.zero).dy <= top) cur = s.id;
    }
    final max = _scroll.position.maxScrollExtent;
    if (_scroll.offset >= max - 4) cur = list.last.id;
    final p = max > 0 ? (_scroll.offset / max).clamp(0.0, 1.0) : 0.0;
    if (cur != _current || p != _progress) {
      setState(() {
        _current = cur;
        _progress = p;
      });
      final chip = _chipKeys[cur]?.currentContext;
      if (chip != null && _tocScroll.hasClients) {
        final cb = chip.findRenderObject() as RenderBox;
        final tb = _tocScroll.position.context.storageContext.findRenderObject() as RenderBox?;
        if (tb != null) {
          final dx = cb.localToGlobal(Offset.zero, ancestor: tb).dx;
          final target = (_tocScroll.offset + dx - 16).clamp(0.0, _tocScroll.position.maxScrollExtent);
          _tocScroll.jumpTo(target);
        }
      }
    }
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m), duration: AppMotion.toastBrief));

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final list = _secs[_tab]!;
    final cur = _current ?? list.first.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_current == null) _spy();
    });
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        child: Column(children: [
          SizedBox(
            height: AppTokens.touchLg,
            child: Row(children: [
              Semantics(
                button: true,
                label: 'Quay lại',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/login'),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text('Pháp lý và hỗ trợ', style: ts(t.ink, 17, w: FontWeight.w800))),
              Semantics(
                button: true,
                label: 'Mở bản web',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toast('Mở bản web trong trình duyệt (giả lập)'),
                  child: SizedBox(width: AppTokens.touchLg, height: AppTokens.touchLg, child: Center(child: AppIcon('globe', color: t.ink))),
                ),
              ),
            ]),
          ),
          SizedBox(height: AppTokens.d3, child: Align(alignment: Alignment.centerLeft, child: Container(color: t.surface3, width: double.infinity, alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: _progress, child: Container(color: t.primary))))),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s2),
            child: Container(
              padding: const EdgeInsets.all(AppTokens.d3),
              decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
              child: Row(children: [
                for (final (k, label) in _tabs) ...[
                  if (k != _tabs.first.$1) const SizedBox(width: AppTokens.sHalf),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _setTab(k),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: k == _tab ? t.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppTokens.rPill),
                          boxShadow: k == _tab ? t.elev1 : null,
                        ),
                        child: Text(label, style: ts(k == _tab ? t.ink : t.ink2, 14, w: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
          ),
          Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t.line))),
            height: 52,
            child: ListView(
              controller: _tocScroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
              children: [
                for (final s in list)
                  Padding(
                    padding: const EdgeInsets.only(right: AppTokens.s2),
                    child: GestureDetector(
                      key: _chipKeys[s.id],
                      onTap: () {
                        final c = _keys[s.id]!.currentContext;
                        if (c != null) Scrollable.ensureVisible(c, duration: context.motion.slow, curve: AppMotion.standard);
                      },
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: s.id == cur ? t.primarySoft : t.surface2,
                          borderRadius: BorderRadius.circular(AppTokens.rPill),
                          border: s.id == cur ? Border.all(color: t.primary) : null,
                        ),
                        child: Text(s.title, style: ts(s.id == cur ? t.primary : t.ink2, 14, w: FontWeight.w700)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: _viewport,
              controller: _scroll,
              padding: const EdgeInsets.all(AppTokens.s4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const NoteBox(
                  tone: NoteTone.info,
                  text: 'Bản nháp minh họa để thử bố cục. Nội dung pháp lý chính thức do bộ phận pháp lý soạn (T701/T702). Trang mở theo ngôn ngữ giao diện của bạn.',
                ),
                for (final s in list)
                  Padding(
                    key: _keys[s.id],
                    padding: const EdgeInsets.only(top: AppTokens.s5),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.title, style: ts(t.ink, 22, w: FontWeight.w800, h: 1.3)),
                      const SizedBox(height: AppTokens.s2),
                      Text(s.body, style: ts(t.ink2, 16, h: 1.65)),
                      if (s.id == 's1') ...[const SizedBox(height: AppTokens.s3), _contact(t, ref.watch(appEnvProvider).supportEmail)],
                    ]),
                  ),
                const SizedBox(height: AppTokens.s6),
                Text('Cập nhật lần cuối: 25/10/2026 (bản nháp)', style: ts(t.ink3, 12)),
                SizedBox(height: MediaQuery.sizeOf(context).height * .4),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _contact(AppTokens t, String? email) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (email != null) ...[
          Row(children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: AppIcon('mail', color: t.primary),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(email, style: ts(t.ink, 16, w: FontWeight.w800)),
                Text('Địa chỉ thử — chờ tên miền thật (O-04)', style: ts(t.ink3, 12)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.s4),
          ],
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (email != null) PillButton(label: 'Gửi email', leading: 'mail', small: true, height: 44, expand: false, onTap: () => _toast('Mở ứng dụng email (giả lập)')),
            PillButton(
              label: 'Sao chép phiên bản: v1.0.0 (100)',
              kind: BtnKind.tonal,
              leading: 'copy',
              small: true,
              height: 44,
              expand: false,
              onTap: () {
                Clipboard.setData(const ClipboardData(text: 'v1.0.0 (100)'));
                _toast('Đã sao chép phiên bản v1.0.0 (100)');
              },
            ),
          ]),
        ]),
      );
}
