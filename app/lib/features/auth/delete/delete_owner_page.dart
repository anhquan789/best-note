import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_icon.dart';
import '../widgets/auth_widgets.dart';
import 'delete_widgets.dart';

/// SCR-AUTH-DELETE-OWNER — chủ sở hữu phải chuyển quyền hoặc xóa từng không gian.
/// "Chuyển quyền" / "Xóa không gian" thật thuộc luồng workspace (SCR-WS-TRANSFER/DELETE, chưa làm):
/// tạm thời bấm vào sẽ đánh dấu "đã xử lý".
class DeleteOwnerPage extends StatefulWidget {
  const DeleteOwnerPage({super.key});

  @override
  State<DeleteOwnerPage> createState() => _DeleteOwnerPageState();
}

class _DeleteOwnerPageState extends State<DeleteOwnerPage> {
  bool _wsDone = false; // Studio Hoa Mai
  bool _soloDone = false; // Góc riêng của Quân

  int get _done => (_wsDone ? 1 : 0) + (_soloDone ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final remain = 2 - _done;
    return DeleteScaffold(
      title: 'Xử lý không gian của bạn',
      bottom: Row(children: [
        Expanded(child: PillButton(label: 'Hủy', kind: BtnKind.tonal, onTap: () => context.go('/settings/profile'))),
        const SizedBox(width: AppTokens.s3),
        Expanded(child: PillButton(label: 'Tiếp tục', kind: BtnKind.danger, onTap: remain == 0 ? () => context.push('/delete/confirm') : null)),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s5),
        children: [
          const NoteBox(
            tone: NoteTone.warn,
            icon: 'lock',
            text: 'Bạn là chủ sở hữu nên chưa xóa được tài khoản. Mỗi không gian cần một chủ sở hữu — hãy chuyển quyền hoặc xóa không gian.',
          ),
          const SizedBox(height: AppTokens.d18),
          Row(children: [
            SizedBox(
              width: AppTokens.s10,
              height: AppTokens.s10,
              child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(value: _done / 2, strokeWidth: 4, backgroundColor: t.surface3, color: t.success),
                Text('$_done/2', style: ts(t.ink, 13, w: FontWeight.w800)),
              ]),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(remain == 0 ? 'Đã xử lý xong' : 'Còn $remain việc cần xử lý', style: ts(t.ink, 17, w: FontWeight.w800)),
                Text('Mỗi không gian cần một chủ sở hữu hoặc bị xóa', style: ts(t.ink3, 12)),
              ]),
            ),
          ]),
          const SizedBox(height: AppTokens.d18),
          Text('CẦN XỬ LÝ', style: ts(t.ink3, 12, w: FontWeight.w700, ls: .72)),
          const SizedBox(height: AppTokens.s2h),
          _Card(
            t: t,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _WsHead(t: t, letter: 'H', color: t.eventColors[0], name: 'Studio Hoa Mai', sub: '6 thành viên · bạn là chủ sở hữu', done: _wsDone),
              const SizedBox(height: AppTokens.d14),
              Row(children: [
                Expanded(child: PillButton(label: 'Chuyển quyền', kind: BtnKind.tonal, leading: 'crown', small: true, height: 44, onTap: () => setState(() => _wsDone = true))),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: PillButton(label: 'Xóa không gian', kind: BtnKind.dangerSoft, leading: 'trash', small: true, height: 44, onTap: () => setState(() => _wsDone = true))),
              ]),
            ]),
          ),
          const SizedBox(height: AppTokens.d14),
          _Card(
            t: t,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _WsHead(t: t, letter: 'G', color: t.eventColors[5], name: 'Góc riêng của Quân', sub: 'Chỉ có mình bạn · sẽ bị xóa cùng tài khoản', done: _soloDone),
              const SizedBox(height: AppTokens.s2h),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _soloDone = !_soloDone),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 24,
                      height: 24,
                      margin: const EdgeInsets.only(top: AppTokens.sHalf),
                      decoration: BoxDecoration(
                        color: _soloDone ? t.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppTokens.d7),
                        border: Border.all(color: _soloDone ? t.primary : t.ink3, width: 2),
                      ),
                      child: _soloDone ? AppIcon('check', size: 18, color: t.primaryInk) : null,
                    ),
                    const SizedBox(width: AppTokens.s3),
                    Expanded(child: Text('Tôi hiểu không gian này và 12 ghi chú sẽ bị xóa', style: ts(t.ink, 14))),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: AppTokens.d22),
          Text('BẠN CHỈ LÀ THÀNH VIÊN — KHÔNG CẦN LÀM GÌ', style: ts(t.ink3, 12, w: FontWeight.w700, ls: .72)),
          const SizedBox(height: AppTokens.s2h),
          _Card(
            t: t,
            child: _WsHead(t: t, letter: 'K', color: t.eventColors[2], name: 'Kuma 開発チーム', sub: 'Bạn bị loại; nội dung ở lại cho team', role: 'Người chỉnh sửa'),
          ),
          const SizedBox(height: AppTokens.d14),
          _Card(
            t: t,
            child: _WsHead(t: t, letter: 'G', color: t.eventColors[4], name: 'Gia đình', sub: 'Bạn bị loại; nội dung ở lại cho team', role: 'Quản trị viên'),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.t, required this.child});
  final AppTokens t;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.d20), border: Border.all(color: t.line)),
        child: child,
      );
}

class _WsHead extends StatelessWidget {
  const _WsHead({required this.t, required this.letter, required this.color, required this.name, required this.sub, this.done, this.role});
  final AppTokens t;
  final String letter, name, sub;
  final Color color;
  final bool? done;
  final String? role;

  @override
  Widget build(BuildContext context) {
    Widget chip(String s, Color bg, Color fg) => Container(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2h, vertical: AppTokens.s1),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
          child: Text(s, style: ts(fg, 12, w: FontWeight.w700)),
        );
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppTokens.rMd)),
        child: Text(letter, style: ts(t.onColor, 15, w: FontWeight.w800)),
      ),
      const SizedBox(width: AppTokens.s3),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: ts(t.ink, 16, w: FontWeight.w800)),
          Text(sub, style: ts(t.ink3, 12)),
        ]),
      ),
      const SizedBox(width: AppTokens.s2),
      if (done != null) done! ? chip('Đã xử lý', t.successSoft, t.success) : chip('Chưa xử lý', t.warnSoft, t.warn),
      if (role != null) chip(role!, t.primarySoft, t.primary),
    ]);
  }
}
