import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studymate_ai/core/widgets/figma_scaffold.dart';
import 'package:studymate_ai/domain/models/study_models.dart';
import 'package:studymate_ai/features/flashcard/flashcard_screens.dart';

class _VocabularyBundle extends CachingAssetBundle {
  _VocabularyBundle(this.data);

  final String data;

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    if (key == 'assets/vocabulary.json') return Future.value(data);
    return rootBundle.loadString(key, cache: cache);
  }

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}

void main() {
  testWidgets('Luyện từ theo chủ đề từ dữ liệu đóng gói', (tester) async {
    final asset = await tester.runAsync(
      () => rootBundle.loadString('assets/vocabulary.json'),
    );
    final topics = jsonDecode(asset!) as Map<String, dynamic>;
    await tester.binding.setSurfaceSize(const Size(460, 1150));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _VocabularyBundle(asset),
          child: const AcademicVocabScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    FigmaSectionCard question() => tester.widget<FigmaSectionCard>(
      find.byWidgetPredicate(
        (widget) =>
            widget is FigmaSectionCard &&
            (widget.badge?.startsWith('Luyện từ vựng') ?? false),
      ),
    );

    const topicsToCheck = ['Tiếng Anh học thuật', 'Công nghệ thông tin'];
    for (final topic in topicsToCheck) {
      if (topic != topicsToCheck.first) {
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text(topic).last);
        await tester.pumpAndSettle();
      }

      final words = {
        for (final entry in topics[topic] as List<dynamic>)
          (entry as Map<String, dynamic>)['word'] as String: VocabItem.fromJson(
            entry,
          ),
      };
      final seen = <String>{};

      for (var index = 1; index <= 5; index++) {
        expect(question().badge, 'Luyện từ vựng ($index/5)');
        final word = question().title.split('  ').first;
        expect(seen.add(word), isTrue);
        expect(words, contains(word));
        final choices = tester.widgetList<FigmaSectionCard>(
          find.byWidgetPredicate(
            (widget) =>
                widget is FigmaSectionCard &&
                'ABCD'.split('').contains(widget.badge),
          ),
        );
        final meanings = choices.map((choice) => choice.title).toSet();
        expect(meanings, hasLength(4));
        expect(
          meanings.difference(words.values.map((word) => word.meaning).toSet()),
          isEmpty,
        );
        expect(find.text('Đáp án chính xác!'), findsNothing);
        await tester.tap(find.text(words[word]!.meaning));
        await tester.pumpAndSettle();
        expect(find.text('Đáp án chính xác!'), findsOneWidget);

        final next = find.text(index == 5 ? 'Luyện lượt mới' : 'Từ tiếp theo');
        await tester.ensureVisible(next);
        await tester.tap(next);
        await tester.pumpAndSettle();
      }
      expect(question().badge, 'Luyện từ vựng (1/5)');
    }
  });
}
