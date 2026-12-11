import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studymate_ai/core/router/app_router.dart';
import 'package:studymate_ai/data/auth/firebase_auth_providers.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/providers/study_providers.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';
import 'package:studymate_ai/main.dart';

void main() {
  testWidgets(
    'Tutorial highlight tự mở cho tài khoản mới, lưu trạng thái theo UID và mở lại được từ Cá nhân',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final database = StudyDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      Future<void> mountForUser(String uid) async {
        final router = createAppRouter(initialLocation: '/home');
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              studyDatabaseProvider.overrideWithValue(database),
              studyPreferencesProvider.overrideWithValue(preferences),
              accountUidProvider.overrideWithValue(uid),
              accountDisplayNameProvider.overrideWithValue('Quyền Nguyễn'),
            ],
            child: StudyMateApp(router: router),
          ),
        );
        await tester.pumpAndSettle();
      }

      // 1. Tài khoản mới lần đầu vào /home sẽ thấy màn hình chào mừng hướng dẫn.
      await mountForUser('uid-new-a');
      expect(find.byKey(const Key('tutorial_tooltip_card')), findsOneWidget);
      expect(
        find.text('Khám phá StudyMate AI trong 30 giây'),
        findsOneWidget,
      );

      // 2. Đi qua toàn bộ các bước highlight tới bước cuối cùng.
      await tester.tap(find.text('Bắt đầu hướng dẫn'));
      await tester.pumpAndSettle();
      expect(find.text('Trạng thái học tập & đồng bộ'), findsOneWidget);

      for (var step = 0; step < 6; step++) {
        await tester.tap(find.text('Tiếp theo'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Hồ sơ, đồng bộ & cài đặt'), findsOneWidget);

      // 3. Bấm hoàn tất để mở khóa giao diện sử dụng app bình thường.
      await tester.tap(find.text('Bắt đầu sử dụng app'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tutorial_tooltip_card')), findsNothing);
      expect(preferences.getBool('study.tutorialCompleted.uid-new-a'), isTrue);

      // 4. Mở lại cùng tài khoản A: tutorial không hiện lại.
      await mountForUser('uid-new-a');
      expect(find.byKey(const Key('tutorial_tooltip_card')), findsNothing);

      // 5. Chuyển sang tab Cá nhân và bấm "Xem lại hướng dẫn sử dụng".
      await tester.tap(find.text('Cá nhân'));
      await tester.pumpAndSettle();
      final replayTile = find.text('Xem lại hướng dẫn sử dụng');
      await tester.ensureVisible(replayTile);
      await tester.tap(replayTile);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tutorial_tooltip_card')), findsOneWidget);
      await tester.tap(find.text('Bỏ qua'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tutorial_tooltip_card')), findsNothing);

      // 6. Đăng nhập tài khoản mới khác (uid-new-b): tutorial tự bật lại cho người mới.
      await mountForUser('uid-new-b');
      expect(find.byKey(const Key('tutorial_tooltip_card')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
