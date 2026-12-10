import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate_ai/core/router/app_router.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';
import 'package:studymate_ai/data/sync/note_conflict.dart';
import 'package:studymate_ai/main.dart';

void main() {
  test(
    'Áp dụng khi cả hai phiên bản khớp, thử lại an toàn và từ chối bản cũ',
    () {
      NoteResolutionDecision decide(
        Map<String, dynamic>? original,
        Map<String, dynamic>? copy,
      ) {
        return planNoteResolution(
          originalId: 'n',
          operationId: 'merge-1',
          originalVersion: 'v1',
          copyVersion: 'copy-v1',
          original: original,
          copy: copy,
        );
      }

      final original = {'edit_version': 'v1'};
      final copy = {'edit_version': 'copy-v1', 'conflict_of': 'n'};
      expect(decide(original, copy), NoteResolutionDecision.apply);
      expect(
        decide({...original, 'edit_version': 'v2'}, copy),
        NoteResolutionDecision.stale,
      );
      expect(
        decide(original, {...copy, 'conflict_of': 'other'}),
        NoteResolutionDecision.stale,
      );
      expect(
        decide({'edit_version': 'v3', 'resolution_id': 'merge-1'}, null),
        NoteResolutionDecision.alreadyApplied,
      );
    },
  );

  testWidgets(
    'So sánh, giữ từng bản hoặc chỉnh bản gộp và lưu lựa chọn ngoại tuyến',
    (tester) async {
      final db = StudyDatabase(
        NativeDatabase.memory(),
        'resolution_widget_test',
      );
      addTearDown(db.close);
      await tester.binding.setSurfaceSize(const Size(900, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final snapshot = <String, Map<String, Map<String, dynamic>>>{
        for (final name in studySyncCollections) name: {},
      };
      snapshot['subjects']!['subject'] = {
        'name': 'Vật lý',
        'description': '',
        'progress_text': '',
        'mastery': 0,
      };

      Map<String, dynamic> note(int index, bool copy) => {
        'subject_id': 'subject',
        'title': copy ? 'Lực (Bản xung đột)' : 'Lực',
        'content': copy ? 'Nội dung Redmi $index' : 'Nội dung Web $index',
        'key_takeaway': copy ? 'Ý Redmi' : 'Ý Web',
        'updated_at_micros': 100 + index,
        'edit_version': copy ? 'cv$index' : 'v$index',
        if (copy) 'conflict_of': 'n$index',
      };
      for (var index = 1; index <= 3; index++) {
        snapshot['notes']!['n$index'] = note(index, false);
        snapshot['notes']!['c$index'] = note(index, true);
      }
      await tester.runAsync(
        () => db.applyCloudSnapshot(snapshot, isCurrentAccount: () => true),
      );
      appRouter.go('/note-detail/c1');
      await tester.pumpWidget(
        ProviderScope(
          overrides: [studyDatabaseProvider.overrideWithValue(db)],
          child: const StudyMateApp(),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> tap(String label) async {
        final finder = find.text(label);
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap('So sánh hai bản');
      expect(find.text('Bản gốc'), findsOneWidget);
      expect(find.text('Bản xung đột'), findsOneWidget);
      await tap('Giữ bản gốc');
      await tap('Xác nhận giữ bản');

      appRouter.go('/note-conflict/n2/c2');
      await tester.pumpAndSettle();
      await tap('Giữ bản xung đột');
      await tap('Xác nhận giữ bản');

      appRouter.go('/note-conflict/n3/c3');
      await tester.pumpAndSettle();
      await tap('Gộp nội dung');
      final content = find.byType(TextFormField).at(1);
      expect(
        tester.widget<TextFormField>(content).controller?.text,
        'Nội dung Web 3\n\nNội dung Redmi 3',
      );
      await tester.enterText(content, 'Nội dung gộp do người dùng chỉnh');
      await tap('Lưu bản gộp');
      expect(find.textContaining('Đang chờ đồng bộ'), findsOneWidget);

      final requests = await db.select(db.localNoteResolutions).get();
      expect(requests, hasLength(3));
      expect(
        requests.map((request) => request.status),
        everyElement(NoteResolutionStatus.pending),
      );
      expect(
        requests.singleWhere((request) => request.copyId == 'c1').content,
        'Nội dung Web 1',
      );
      final keepCopy = requests.singleWhere(
        (request) => request.copyId == 'c2',
      );
      expect(keepCopy.content, 'Nội dung Redmi 2');
      expect(keepCopy.title, 'Lực');
      expect(
        requests.singleWhere((request) => request.copyId == 'c3').content,
        'Nội dung gộp do người dùng chỉnh',
      );
      expect(await db.select(db.localNotes).get(), hasLength(6));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
