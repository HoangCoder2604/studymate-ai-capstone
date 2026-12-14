import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate_ai/core/theme/app_theme.dart';
import 'package:studymate_ai/features/focus/focus_screens.dart';

void main() {
  testWidgets('Nút Hoàn thành sớm đọc được trên nền sáng và tối', (
    tester,
  ) async {
    for (final (theme, background, foreground) in [
      (AppTheme.lightTheme, AppTheme.cardLight, AppTheme.textPrimaryLight),
      (AppTheme.darkTheme, AppTheme.cardDark, AppTheme.textPrimary),
    ]) {
      await tester.pumpWidget(
        MaterialApp(theme: theme, home: const PomodoroScreen()),
      );
      await tester.pumpAndSettle();
      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Hoàn thành sớm'),
      );
      expect(button.style?.backgroundColor?.resolve({}), background);
      expect(button.style?.foregroundColor?.resolve({}), foreground);
    }
  });

  testWidgets('Đổi thời lượng, tạm dừng và tổng kết phút giây thực tế', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const PomodoroScreen()),
    );

    final edit = find.ancestor(
      of: find.text('Chỉnh thời lượng'),
      matching: find.byWidgetPredicate((widget) => widget is TextButton),
    );
    final field = find.byType(TextFormField);
    final save = find.widgetWithText(FilledButton, 'Lưu');

    Future<void> openEditor() async {
      await tester.tap(edit);
      await tester.pumpAndSettle();
    }

    expect(find.text('25:00'), findsOneWidget);
    await openEditor();
    await tester.enterText(field, '121');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Nhập số phút từ 1 đến 120.'), findsOneWidget);

    await tester.enterText(field, '10');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('10:00'), findsOneWidget);
    expect(find.text('Tập trung sâu 10 phút'), findsOneWidget);

    await tester.tap(find.text('Bắt đầu phiên'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('09:58'), findsOneWidget);
    await tester.tap(find.text('Tạm dừng'));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('09:58'), findsOneWidget);
    expect(tester.widget<TextButton>(edit).onPressed, isNull);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('09:55'), findsOneWidget);
    await tester.tap(find.text('Hoàn thành sớm'));
    await tester.pumpAndSettle();
    expect(find.text('Thời gian tập trung thực tế: 00:05'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('10:00'), findsOneWidget);

    await openEditor();
    await tester.enterText(field, '1');
    await tester.tap(save);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bắt đầu phiên'));
    await tester.pump(const Duration(seconds: 59));
    expect(find.text('00:01'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Thời gian tập trung thực tế: 01:00'), findsOneWidget);
  });
}
