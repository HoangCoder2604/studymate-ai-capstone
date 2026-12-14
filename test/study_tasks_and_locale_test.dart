import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studymate_ai/core/router/app_router.dart';
import 'package:studymate_ai/core/widgets/figma_scaffold.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/providers/study_providers.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';
import 'package:studymate_ai/main.dart';

void main() {
  testWidgets('Sửa nhiệm vụ, tùy chỉnh lịch học và mở lại bằng tiếng Anh', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'study.language': 'English',
      'study.tutorialCompleted.local': true,
    });
    final preferences = await SharedPreferences.getInstance();
    final directory = Directory.systemTemp.createTempSync('studymate_tasks_');
    final file = File('${directory.path}/study.sqlite');
    final router = createAppRouter(initialLocation: '/profile');
    StudyDatabase? database;
    addTearDown(() async {
      await database?.close();
      router.dispose();
      if (file.existsSync()) file.deleteSync();
      directory.deleteSync();
    });
    await tester.binding.setSurfaceSize(const Size(430, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Future<void> openApp() async {
      final storage = StudyDatabase(NativeDatabase(file));
      database = storage;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            studyDatabaseProvider.overrideWithValue(storage),
            studyPreferencesProvider.overrideWithValue(preferences),
          ],
          child: StudyMateApp(router: router),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapText(String text) async {
      final target = find.text(text);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> addTask(String title) async {
      await tester.tap(find.widgetWithText(OutlinedButton, 'Add task'));
      await tester.pumpAndSettle();
      final field = find.byType(TextField);
      final initialSize = tester.getSize(field);
      expect(initialSize.width, greaterThan(320));
      expect(tester.widget<TextField>(field).minLines, 4);
      expect(tester.widget<TextField>(field).maxLines, 4);
      await tester.enterText(find.byType(TextField), title);
      await tester.pump();
      expect(tester.getSize(field), initialSize);
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();
    }

    Future<void> toggleTask(String title) async {
      final card = find.ancestor(
        of: find.text(title),
        matching: find.byType(Card),
      );
      final checkbox = find.descendant(
        of: card,
        matching: find.byType(Checkbox),
      );
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
    }

    await openApp();
    expect(find.text('Your profile'), findsOneWidget);
    await tapText('Tiếng Việt');
    expect(preferences.getString('study.language'), 'Tiếng Việt');
    await tester.drag(find.byType(ListView).first, const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(find.text('Hồ sơ cá nhân'), findsOneWidget);
    await tapText('English');
    expect(find.text('App language'), findsOneWidget);

    router.go('/tasks');
    await tester.pumpAndSettle();
    expect(find.text('Tasks & weekly schedule'), findsOneWidget);
    await addTask('Review English');
    await tapText('Review English');
    expect(find.text('Edit task'), findsOneWidget);
    expect(find.text('Completed (1)'), findsNothing);
    await tester.enterText(
      find.byType(TextField),
      'Review English reading exercises and write a summary of the new words.',
    );
    await tapText('Save changes');
    const taskTitle =
        'Review English reading exercises and write a summary of the new words.';
    await addTask('Study Physics');
    await toggleTask(taskTitle);
    expect(find.text('Completed (1)'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text(taskTitle)).style?.decoration,
      TextDecoration.lineThrough,
    );
    expect(
      tester.getTopLeft(find.text(taskTitle)).dy,
      greaterThan(tester.getTopLeft(find.text('Study Physics')).dy),
    );

    await tapText('Python programming & data structures');
    expect(find.text('Edit study session'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Python practice');
    await tapText('Save');
    expect(find.text('Python practice'), findsOneWidget);

    await tapText('Add study session');
    await tester.enterText(find.byType(TextFormField).first, 'English reading');
    await tester.enterText(find.byType(TextFormField).last, 'Review chapter 2');
    final friday = find.widgetWithText(FilterChip, 'Fri');
    if (!tester.widget<FilterChip>(friday).selected) {
      await tester.tap(friday);
      await tester.pumpAndSettle();
    }
    await tapText('End time');
    final timePicker = find.byType(TimePickerDialog);
    final timePickerStrings = MaterialLocalizations.of(
      tester.element(timePicker),
    );
    await tester.tap(
      find.byTooltip(timePickerStrings.inputTimeModeButtonLabel),
    );
    await tester.pumpAndSettle();
    final timeFields = find.descendant(
      of: timePicker,
      matching: find.byType(TextField),
    );
    await tester.enterText(timeFields.last, '30');
    await tester.tap(find.text(timePickerStrings.okButtonLabel));
    await tester.pumpAndSettle();
    await tapText('Save');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await database!.close();
    database = null;
    await preferences.reload();

    await openApp();
    expect(find.text('Tasks & weekly schedule'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);
    expect(find.text('Study Physics'), findsOneWidget);
    expect(find.text(taskTitle), findsOneWidget);
    expect(
      tester.widget<Text>(find.text(taskTitle)).style?.decoration,
      TextDecoration.lineThrough,
    );
    await toggleTask(taskTitle);
    expect(find.text('Completed (1)'), findsNothing);
    expect(find.text('0 / 2 completed'), findsOneWidget);
    await addTask('Keep active');
    await toggleTask(taskTitle);
    await toggleTask('Study Physics');
    expect(find.text('Completed (2)'), findsOneWidget);
    final clearButton = find.byTooltip('Delete completed tasks');
    await tester.ensureVisible(clearButton);
    await tester.tap(clearButton);
    await tester.pumpAndSettle();
    expect(find.text('Delete completed tasks?'), findsOneWidget);
    await tapText('Cancel');
    expect(find.text('2 / 3 completed'), findsOneWidget);
    expect(find.text(taskTitle), findsOneWidget);
    expect(find.text('Study Physics'), findsOneWidget);

    await tester.tap(clearButton);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 1 completed'), findsOneWidget);
    expect(clearButton, findsNothing);
    expect(find.text(taskTitle), findsNothing);
    expect(find.text('Study Physics'), findsNothing);
    expect(find.text('Keep active'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('English reading'), 150);
    final reading = tester.widget<FigmaSectionCard>(
      find.ancestor(
        of: find.text('English reading'),
        matching: find.byType(FigmaSectionCard),
      ),
    );
    expect(reading.badge, contains('Fri'));
    expect(reading.subtitle, contains('Review chapter 2'));
    expect(reading.subtitle, contains('8:30'));
    expect(find.text('Python practice'), findsOneWidget);
    await tapText('English reading');
    await tapText('Delete');
    expect(find.text('Delete study session?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('English reading'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await database!.close();
    database = null;

    await openApp();
    expect(find.text('0 / 1 completed'), findsOneWidget);
    expect(find.text('Keep active'), findsOneWidget);
    expect(clearButton, findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await database!.close();
    database = null;
  });

  test(
    'Nâng từ phiên bản 10 giữ nhiệm vụ và đưa lịch mẫu vào bảng có thể sửa',
    () async {
      final directory = Directory.systemTemp.createTempSync(
        'studymate_schedule_',
      );
      final file = File('${directory.path}/study.sqlite');
      var db = StudyDatabase(NativeDatabase(file));
      addTearDown(() async {
        await db.close();
        if (file.existsSync()) file.deleteSync();
        directory.deleteSync();
      });
      final oldRepository = StudyRepository(db);
      await oldRepository.addStudyTask('Nhiệm vụ trước khi nâng cấp');
      final task = (await oldRepository.watchStudyTasks().first).single;
      await oldRepository.setStudyTaskCompleted(task.id, true);
      await db.customStatement('DROP TABLE local_study_sessions');
      await db.customStatement('PRAGMA user_version = 10');
      await db.close();

      db = StudyDatabase(NativeDatabase(file));
      final repository = StudyRepository(db);
      final tasks = await repository.watchStudyTasks().first;
      expect(tasks.single.title, 'Nhiệm vụ trước khi nâng cấp');
      expect(tasks.single.completedAt, isNotNull);
      final schedule = await repository.watchStudySchedule().first;
      expect(schedule, hasLength(2));
      expect(schedule.first.weekdayMask, 0x07);
    },
  );

  test('Nâng từ phiên bản 11 giữ kế hoạch local khi tải Firestore', () async {
    final directory = Directory.systemTemp.createTempSync(
      'studymate_plan_sync_',
    );
    final file = File('${directory.path}/study.sqlite');
    var db = StudyDatabase(NativeDatabase(file), 'account');
    addTearDown(() async {
      await db.close();
      if (file.existsSync()) file.deleteSync();
      directory.deleteSync();
    });

    final oldRepository = StudyRepository(db);
    await oldRepository.addStudyTask('Đọc bài cũ');
    final task = (await oldRepository.watchStudyTasks().first).single;
    await oldRepository.setStudyTaskCompleted(task.id, true);
    await oldRepository.saveStudySession(
      title: 'Ôn tiếng Anh',
      weekdayMask: 0x40,
      startMinute: 1140,
      endMinute: 1200,
      details: 'Đọc chương 2',
    );
    await db.delete(db.syncChanges).go();
    await db.customStatement('PRAGMA user_version = 11');
    await db.close();

    db = StudyDatabase(NativeDatabase(file), 'account');
    final emptyCloud = {
      for (final collection in studySyncCollections)
        collection: <String, Map<String, dynamic>>{},
    };
    await db.applyCloudSnapshot(emptyCloud, isCurrentAccount: () => true);

    final repository = StudyRepository(db);
    final migratedTask = (await repository.watchStudyTasks().first).single;
    expect(migratedTask.id, task.id);
    expect(migratedTask.completedAt, isNotNull);
    expect(
      (await repository.watchStudySchedule().first).map(
        (session) => session.title,
      ),
      contains('Ôn tiếng Anh'),
    );
    final outbox = await db.select(db.syncChanges).get();
    expect(
      outbox.where((change) => change.collection == 'studyTasks'),
      hasLength(1),
    );
    expect(
      outbox.where((change) => change.collection == 'studySessions'),
      hasLength(3),
    );
  });
}
