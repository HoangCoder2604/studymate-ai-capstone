import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate_ai/core/router/app_router.dart';
import 'package:studymate_ai/core/widgets/figma_scaffold.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';
import 'package:studymate_ai/main.dart';

void main() {
  testWidgets('Môn học và ghi chú vẫn còn sau khi mở lại app offline', (
    tester,
  ) async {
    // Widget tests block outgoing HTTP. Only the SQLite file survives a restart.
    final directory = Directory.systemTemp.createTempSync('studymate_test_');
    final file = File('${directory.path}/studymate.sqlite');
    StudyDatabase? openDatabase;
    addTearDown(() async {
      await openDatabase?.close();
      directory.deleteSync(recursive: true);
    });
    await tester.binding.setSurfaceSize(const Size(850, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Future<StudyDatabase> openApp() async {
      final database = StudyDatabase(NativeDatabase(file));
      openDatabase = database;
      appRouter.go('/subjects');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [studyDatabaseProvider.overrideWithValue(database)],
          child: const StudyMateApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Không mở được dữ liệu trên thiết bị.'), findsNothing);
      expect(find.text('Môn học của tôi'), findsOneWidget);
      return database;
    }

    Future<void> closeApp(StudyDatabase database) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await database.close();
      openDatabase = null;
    }

    Future<void> tapText(String text) async {
      final target = find.text(text);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> fillField(String hint, String value) async {
      await tester.enterText(find.widgetWithText(TextField, hint), value);
    }

    String cardSubtitle(String label) => tester
        .widget<FigmaSectionCard>(
          find.byWidgetPredicate(
            (widget) =>
                widget is FigmaSectionCard &&
                (widget.title == label || widget.badge == label),
          ),
        )
        .subtitle;

    var database = await openApp();
    await tapText('Thêm môn học / tạo ghi chú');
    await fillField('Tên môn học...', 'Vật lý offline');
    await fillField('Mô tả học phần...', 'Động lực học');
    await tapText('Lưu môn học');
    expect(cardSubtitle('Vật lý offline'), '0 ghi chú');
    await tapText('Vật lý offline');
    expect(cardSubtitle('Tiến độ hoàn thành'), '0 ghi chú');
    await tapText('Thêm bài');
    await fillField('Ví dụ: Vòng lặp trong Python', 'Định luật Newton');
    await fillField(
      'Nhập nội dung kiến thức bài học...',
      'Lực bằng khối lượng nhân gia tốc.',
    );
    await tapText('Lưu ghi chú (Offline-First)');
    expect(cardSubtitle('Tiến độ hoàn thành'), '1 ghi chú');
    await closeApp(database);

    database = await openApp();
    expect(find.text('Lập trình Python'), findsOneWidget);
    expect(cardSubtitle('Vật lý offline'), '1 ghi chú');
    await tapText('Vật lý offline');
    expect(cardSubtitle('Tiến độ hoàn thành'), '1 ghi chú');
    expect(find.text('Động lực học'), findsOneWidget);
    await tapText('Định luật Newton');
    expect(find.text('Lực bằng khối lượng nhân gia tốc.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await fillField('Ví dụ: Vòng lặp trong Python', 'Định luật II Newton');
    await tapText('Lưu ghi chú (Offline-First)');
    await closeApp(database);

    database = await openApp();
    await tapText('Vật lý offline');
    expect(find.text('Định luật Newton'), findsNothing);
    await tapText('Định luật II Newton');
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(cardSubtitle('Tiến độ hoàn thành'), '0 ghi chú');
    await closeApp(database);

    database = await openApp();
    expect(cardSubtitle('Vật lý offline'), '0 ghi chú');
    await tapText('Vật lý offline');
    expect(find.text('Định luật II Newton'), findsNothing);
    expect(find.text('Chưa có ghi chú nào'), findsOneWidget);
    await closeApp(database);
  });

  testWidgets('Bộ câu hỏi, lượt làm và hồ sơ tồn tại sau khi mở lại offline', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'studymate_quiz_test_',
    );
    final file = File('${directory.path}/studymate.sqlite');
    StudyDatabase? database;
    addTearDown(() async {
      await database?.close();
      directory.deleteSync(recursive: true);
    });
    await tester.binding.setSurfaceSize(const Size(850, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Future<void> openApp(String route) async {
      final db = StudyDatabase(NativeDatabase(file));
      database = db;
      appRouter.go(route);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [studyDatabaseProvider.overrideWithValue(db)],
          child: const StudyMateApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> closeApp() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await database!.close();
      database = null;
    }

    Future<void> tap(Finder finder) async {
      if (finder.evaluate().isEmpty) {
        await tester.scrollUntilVisible(finder, 250);
      } else {
        await tester.ensureVisible(finder);
      }
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await openApp('/profile');
    appRouter.go('/subject-detail/py');
    await tester.pumpAndSettle();
    expect(find.text('0% mục tiêu học phần'), findsOneWidget);
    appRouter.go('/profile');
    await tester.pumpAndSettle();
    await tap(find.byIcon(Icons.edit_outlined));
    await tester.enterText(
      find.widgetWithText(TextField, 'Họ và tên'),
      'Quyền',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Mục tiêu học tập'),
      'Ôn trắc nghiệm ngoại tuyến',
    );
    await tap(find.text('Lưu thay đổi'));
    appRouter.go('/ai-generator?noteId=n1');
    await tester.pumpAndSettle();
    await tap(find.text('Tạo câu hỏi bằng AI'));
    for (var step = 0; step < 6; step++) {
      await tester.pump(const Duration(milliseconds: 480));
    }
    await tester.pumpAndSettle();
    expect(find.text('Bắt đầu làm bài'), findsOneWidget);
    await closeApp();

    await openApp('/history');
    await tap(find.text('Vòng lặp và câu điều kiện'));
    await tap(find.text('Bắt đầu làm bài'));
    for (var index = 0; index < 5; index++) {
      await tap(find.text(const ['A', 'A', 'B', 'A', 'C'][index]));
      await tap(
        find.text(index == 4 ? 'Hoàn tất & Xem kết quả' : 'Câu tiếp theo'),
      );
    }
    expect(find.text('100% — 5/5 câu đúng'), findsOneWidget);
    appRouter.go('/subject-detail/py');
    await tester.pumpAndSettle();
    expect(find.text('100% mục tiêu học phần'), findsOneWidget);
    await closeApp();

    await openApp('/history');
    await tap(find.textContaining('Điểm số: 5/5'));
    expect(find.text('100% — 5/5 câu đúng'), findsOneWidget);
    expect(find.textContaining('Giải thích:'), findsWidgets);
    appRouter.go('/subject-detail/py');
    await tester.pumpAndSettle();
    expect(find.text('100% mục tiêu học phần'), findsOneWidget);
    appRouter.go('/profile');
    await tester.pumpAndSettle();
    expect(find.text('Quyền'), findsOneWidget);
    expect(find.textContaining('Ôn trắc nghiệm ngoại tuyến'), findsOneWidget);
    await closeApp();
  });

  testWidgets('Thẻ tự tạo và mức độ ghi nhớ còn sau khi mở lại offline', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'studymate_card_test_',
    );
    final file = File('${directory.path}/studymate.sqlite');
    StudyDatabase? database;
    addTearDown(() async {
      await database?.close();
      directory.deleteSync(recursive: true);
    });
    await tester.binding.setSurfaceSize(const Size(850, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Future<void> openDeck() async {
      final db = StudyDatabase(NativeDatabase(file));
      database = db;
      appRouter.go('/flashcards');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [studyDatabaseProvider.overrideWithValue(db)],
          child: const StudyMateApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> closeApp() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await database!.close();
      database = null;
    }

    Future<void> tapText(String label) async {
      final target = find.text(label);
      if (target.evaluate().isEmpty) {
        await tester.scrollUntilVisible(target, 250);
      } else {
        await tester.ensureVisible(target);
      }
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await openDeck();
    await tapText('Tạo thẻ ghi nhớ mới');
    final inputs = find.byType(TextField);
    await tester.enterText(inputs.at(0), 'Đơn vị của lực');
    await tester.enterText(inputs.at(1), 'Newton (N)');
    await tester.enterText(inputs.at(2), '1 N = 1 kg·m/s²');
    await tapText('Lưu thẻ ghi nhớ');
    await closeApp();

    await openDeck();
    expect(find.text('THẺ TỰ TẠO • CHƯA ĐÁNH GIÁ'), findsOneWidget);
    await tapText('Đơn vị của lực');
    await tapText('Lật thẻ & xem đáp án');
    expect(find.text('Newton (N)'), findsOneWidget);
    expect(find.text('1 N = 1 kg·m/s²'), findsOneWidget);
    await tapText('Tốt');
    await closeApp();

    await openDeck();
    expect(find.text('Đơn vị của lực'), findsOneWidget);
    expect(find.text('THẺ TỰ TẠO • TỐT'), findsOneWidget);
    expect(find.text('List và Tuple khác nhau thế nào?'), findsOneWidget);
    await closeApp();
  });

  test('Nâng cấp SQLite v1 giữ nguyên môn học và ghi chú', () async {
    final directory = Directory.systemTemp.createTempSync('studymate_v1_test_');
    final file = File('${directory.path}/studymate.sqlite');
    addTearDown(() => directory.deleteSync(recursive: true));

    final versionOne = NativeDatabase(
      file,
      setup: (db) {
        db.execute('''
        CREATE TABLE local_subjects (
          id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL,
          description TEXT NOT NULL, progress_text TEXT NOT NULL,
          mastery REAL NOT NULL
        );
        CREATE TABLE local_notes (
          id TEXT PRIMARY KEY NOT NULL,
          subject_id TEXT NOT NULL REFERENCES local_subjects(id),
          title TEXT NOT NULL, content TEXT NOT NULL, key_takeaway TEXT NOT NULL,
          updated_at_micros INTEGER NOT NULL, is_synced INTEGER NOT NULL DEFAULT 0
        );
        CREATE INDEX local_notes_subject_id ON local_notes (subject_id);
        INSERT INTO local_subjects VALUES ('existing', 'Vật lý', '', '', 0);
        INSERT INTO local_notes VALUES ('note', 'existing', 'Động lực học',
          'Nội dung trước nâng cấp', 'Gia tốc', 1, 0);
        PRAGMA user_version = 1;
      ''');
      },
    );
    final db = StudyDatabase(versionOne);
    addTearDown(db.close);
    final repository = StudyRepository(db);
    expect((await repository.watchSubjects().first).single.id, 'existing');
    expect(
      (await repository.watchNotes().first).single.content,
      'Nội dung trước nâng cấp',
    );
    expect(await repository.watchQuizzes().first, isEmpty);
    expect(await repository.watchAttempts().first, isEmpty);
    expect(await repository.watchFlashcards().first, hasLength(3));
    await repository.saveProfile(name: 'Quyền', goal: 'Vật lý');
    await repository.saveProfile(goal: 'Toán');
    expect(await repository.watchProfile().first, (
      name: 'Quyền',
      goal: 'Toán',
    ));
  });
}
