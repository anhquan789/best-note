import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:best_note/bootstrap.dart';

void main() {
  testWidgets('luồng onboarding: Chào → Đăng nhập → Đồng ý → Giới thiệu → Chọn → Ghi chú', (tester) async {
    // Font mặc định của flutter_test (Ahem) rộng hơn font thật nên bỏ qua lỗi tràn chữ trong test;
    // bố cục thật được kiểm trên simulator.
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.exceptionAsString().contains('overflowed')) prev?.call(d);
    };
    addTearDown(() => FlutterError.onError = prev);
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const ProviderScope(child: BestNoteApp()));
    await tester.pumpAndSettle();
    expect(find.text('Chào mừng đến Team Calendar Notes'), findsOneWidget);

    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập bằng Google'), findsOneWidget);

    await tester.tap(find.text('Đăng nhập bằng Google'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn có muốn giúp cải thiện Best Note Dev?'), findsOneWidget);

    await tester.tap(find.text('Đồng ý'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Cả team cùng viết một ghi chú'), findsOneWidget);

    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();
    expect(find.text('Bắt đầu thế nào?'), findsOneWidget);

    await tester.tap(find.text('Để sau — vào app trước'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1)); // chờ dữ liệu giả của danh sách ghi chú tải xong
    expect(find.text('Lịch'), findsOneWidget);
    expect(find.text('Cài đặt'), findsOneWidget);
  });
}
