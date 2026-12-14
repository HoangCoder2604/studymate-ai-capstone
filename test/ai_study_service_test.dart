import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studymate_ai/core/router/app_router.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/providers/study_providers.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';
import 'package:studymate_ai/domain/models/study_models.dart';
import 'package:studymate_ai/features/ai_generator/ai_generator_screen.dart';
import 'package:studymate_ai/features/ai_tools/ai_tools_screens.dart';

void main() {
  final sampleNote = NoteModel(
    id: 'n1',
    subjectId: 'py',
    subjectName: 'Lập trình Python',
    title: 'Vòng lặp và câu điều kiện',
    content: 'Vòng lặp for duyệt qua iterable; while lặp theo điều kiện.',
    keyTakeaway: 'Dùng for khi biết trước số lần lặp.',
    updatedAt: DateTime(2026, 12, 11),
  );

  test('QuestionModel.fromJson và toJson ánh xạ chuẩn key text', () {
    final json = {
      'id': 'q1',
      'text': 'Vòng lặp for dùng để làm gì?',
      'options': ['A', 'B', 'C', 'D'],
      'correctIndex': 0,
      'explanation': 'Duyệt qua các phần tử của iterable.',
    };
    final model = QuestionModel.fromJson(json);
    expect(model.id, 'q1');
    expect(model.questionText, 'Vòng lặp for dùng để làm gì?');
    expect(model.options, ['A', 'B', 'C', 'D']);
    expect(model.correctIndex, 0);
    expect(model.explanation, 'Duyệt qua các phần tử của iterable.');
    expect(model.toJson(), json);
  });

  test('AiStudyService.streamGenerateQuiz đọc SSE stream và gắn Bearer token', () async {
    late http.BaseRequest capturedRequest;
    late String capturedBody;
    final mockClient = MockClient.streaming((request, bodyStream) async {
      capturedRequest = request;
      capturedBody = await bodyStream.bytesToString();
      final sse = [
        'data: ${jsonEncode({'type': 'log', 'message': 'Đang phân tích ghi chú...'})}\n\n',
        'data: ${jsonEncode({
          'type': 'result',
          'questions': [
            {
              'id': 'q1',
              'text': 'Câu hỏi 1?',
              'options': ['A1', 'B1', 'C1', 'D1'],
              'correctIndex': 2,
              'explanation': 'Giải thích 1',
            },
          ],
        })}\n\n',
      ].join();
      return http.StreamedResponse(
        Stream.value(utf8.encode(sse)),
        200,
        headers: {'content-type': 'text/event-stream'},
      );
    });

    final service = AiStudyService(
      baseUrl: Uri.parse('https://studymate-note-images.onrender.com'),
      getToken: () async => 'firebase-id-token-123',
      client: mockClient,
    );

    final events = await service
        .streamGenerateQuiz(sampleNote, 5, DifficultyLevel.hard)
        .toList();

    expect(capturedRequest.method, 'POST');
    expect(
      capturedRequest.url.toString(),
      'https://studymate-note-images.onrender.com/v1/ai/quiz/stream',
    );
    expect(capturedRequest.headers['Authorization'], 'Bearer firebase-id-token-123');
    expect(capturedRequest.headers['Content-Type'], 'application/json');
    final sentJson = jsonDecode(capturedBody) as Map<String, dynamic>;
    expect(sentJson['count'], 5);
    expect(sentJson['difficulty'], 'Khó');
    expect(sentJson['note_title'], sampleNote.title);

    expect(events, hasLength(2));
    expect(events.first, isA<AiQuizLogEvent>());
    expect((events.first as AiQuizLogEvent).message, 'Đang phân tích ghi chú...');
    expect(events.last, isA<AiQuizResultEvent>());
    final questions = (events.last as AiQuizResultEvent).questions;
    expect(questions.single.questionText, 'Câu hỏi 1?');
    expect(questions.single.correctIndex, 2);
  });

  test('AiStudyService xử lý event SSE error, lỗi mạng và chưa đăng nhập', () async {
    final sseErrorClient = MockClient.streaming((request, bodyStream) async {
      final sse =
          'data: ${jsonEncode({'type': 'error', 'message': 'Gemini API request failed'})}\n\n';
      return http.StreamedResponse(Stream.value(utf8.encode(sse)), 200);
    });
    final sseErrorService = AiStudyService(
      baseUrl: Uri.parse('https://studymate-note-images.onrender.com'),
      getToken: () async => 'token',
      client: sseErrorClient,
    );
    expect(
      () => sseErrorService
          .streamGenerateQuiz(sampleNote, 5, DifficultyLevel.medium)
          .toList(),
      throwsA(
        isA<AiServiceException>().having(
          (e) => e.message,
          'message',
          'Gemini API request failed',
        ),
      ),
    );

    final offlineClient = MockClient((_) async => throw const SocketException('offline'));
    final offlineService = AiStudyService(
      baseUrl: Uri.parse('https://studymate-note-images.onrender.com'),
      getToken: () async => 'token',
      client: offlineClient,
    );
    expect(
      () => offlineService.summarizeNote(sampleNote),
      throwsA(isA<AiServiceException>()),
    );

    final unauthenticatedService = AiStudyService(
      baseUrl: Uri.parse('https://studymate-note-images.onrender.com'),
      getToken: () async => null,
      client: offlineClient,
    );
    expect(
      () => unauthenticatedService.chatWithTutor(message: 'Xin chào'),
      throwsA(
        isA<AiServiceException>().having(
          (e) => e.message,
          'message',
          contains('đăng nhập'),
        ),
      ),
    );

    final badGatewayClient = MockClient(
      (_) async => http.Response(
        jsonEncode({'detail': 'Gemini API error (400): Invalid argument'}),
        502,
      ),
    );
    final badGatewayService = AiStudyService(
      baseUrl: Uri.parse('https://studymate-note-images.onrender.com'),
      getToken: () async => 'token',
      client: badGatewayClient,
    );
    expect(
      () => badGatewayService.chatWithTutor(message: 'Xin chào'),
      throwsA(
        isA<AiServiceException>().having(
          (e) => e.message,
          'message',
          'Gemini API error (400): Invalid argument',
        ),
      ),
    );
  });

  test('AiStudyService.summarizeNote và chatWithTutor gọi đúng endpoint và JSON', () async {
    final requests = <http.Request>[];
    final mockClient = MockClient((request) async {
      requests.add(request);
      if (request.url.path == '/v1/ai/summary') {
        return http.Response(
          jsonEncode({
            'summary': 'Tóm tắt Python vòng lặp.',
            'bullet_points': ['Ý 1', 'Ý 2'],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path == '/v1/ai/chat') {
        return http.Response(
          jsonEncode({'reply': 'while kiểm tra điều kiện trước khi chạy.'}),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    });

    final service = AiStudyService(
      baseUrl: Uri.parse('https://studymate-note-images.onrender.com'),
      getToken: () async => 'jwt-abc',
      client: mockClient,
    );

    final summary = await service.summarizeNote(sampleNote);
    expect(summary.summary, 'Tóm tắt Python vòng lặp.');
    expect(summary.bulletPoints, ['Ý 1', 'Ý 2']);

    final reply = await service.chatWithTutor(
      message: 'while là gì?',
      noteContext: sampleNote.content,
      history: const [
        {'role': 'user', 'text': 'Chào AI'},
      ],
    );
    expect(reply, 'while kiểm tra điều kiện trước khi chạy.');
    expect(requests[0].headers['Authorization'], 'Bearer jwt-abc');
    expect(requests[1].headers['Authorization'], 'Bearer jwt-abc');
  });

  testWidgets('AiSummaryScreen và AiTutorChatScreen hiển thị kết quả từ AiStudyService', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final db = StudyDatabase(NativeDatabase.memory());

    final mockClient = MockClient((request) async {
      if (request.url.path == '/v1/ai/summary') {
        return http.Response(
          jsonEncode({
            'summary': 'Tóm tắt thật từ Gemini.',
            'bullet_points': ['Ý chính A', 'Ý chính B'],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response(
        jsonEncode({'reply': 'Giải đáp thật từ Gemini Tutor.'}),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final service = AiStudyService(
      baseUrl: Uri.parse('https://studymate-note-images.onrender.com'),
      getToken: () async => 'test-token',
      client: mockClient,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studyDatabaseProvider.overrideWithValue(db),
          aiStudyServiceProvider.overrideWithValue(service),
          studyPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const MaterialApp(home: AiSummaryScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tóm tắt bằng Gemini AI'));
    await tester.pumpAndSettle();
    expect(find.text('Tóm tắt thật từ Gemini.'), findsOneWidget);
    expect(find.text('Ý chính A'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studyDatabaseProvider.overrideWithValue(db),
          aiStudyServiceProvider.overrideWithValue(service),
          studyPreferencesProvider.overrideWithValue(preferences),
        ],
        child: const MaterialApp(home: AiTutorChatScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Nhập câu hỏi cho AI...'),
      'Giải thích while',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Giải đáp thật từ Gemini Tutor.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('Chi tiết giải đáp mở câu trả lời mới nhất cùng ghi chú', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const firstQuestion = 'Giải thích trọng tâm bài này';
    const secondQuestion = 'Cho ví dụ minh họa dễ hiểu';
    const firstReply = 'Giải thích từ Gemini.';
    const secondReply = 'Ví dụ tiếp theo từ Gemini.';
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['note_context'], contains(sampleNote.title));
      return http.Response(
        jsonEncode({
          'reply': body['message'] == firstQuestion ? firstReply : secondReply,
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    addTearDown(client.close);
    final service = AiStudyService(
      baseUrl: Uri.parse('https://studymate-note-images.onrender.com'),
      getToken: () async => 'test-token',
      client: client,
    );
    final router = createAppRouter(initialLocation: '/ai-chat');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localNotesProvider.overrideWith((ref) => Stream.value([sampleNote])),
          aiStudyServiceProvider.overrideWithValue(service),
          studyPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final detailButton = find.byTooltip('Chi tiết giải đáp');
    expect(detailButton, findsNothing);

    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(sampleNote.title).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(firstQuestion));
    await tester.pumpAndSettle();
    await tester.tap(detailButton);
    await tester.pumpAndSettle();
    expect(find.text(firstQuestion), findsOneWidget);
    expect(find.text(firstReply), findsOneWidget);
    expect(find.text(sampleNote.title.toUpperCase()), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, secondQuestion));
    await tester.pumpAndSettle();
    await tester.tap(detailButton);
    await tester.pumpAndSettle();
    expect(find.text(secondQuestion), findsOneWidget);
    expect(find.text(secondReply), findsOneWidget);
    expect(find.text(firstReply), findsNothing);
  });

  testWidgets('AiGeneratorScreen hiển thị badge Gemini AI Studio và lưu quiz từ SSE', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(850, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = StudyDatabase(NativeDatabase.memory());
    final mockClient = MockClient.streaming((request, bodyStream) async {
      final sse = [
        'data: ${jsonEncode({'type': 'log', 'message': 'Đang sinh câu hỏi từ Gemini...'})}\n\n',
        'data: ${jsonEncode({
          'type': 'result',
          'questions': List.generate(
            5,
            (i) => {
              'id': 'q${i + 1}',
              'text': 'Câu hỏi Gemini ${i + 1}?',
              'options': ['A', 'B', 'C', 'D'],
              'correctIndex': 1,
              'explanation': 'Giải thích ${i + 1}',
            },
          ),
        })}\n\n',
      ].join();
      return http.StreamedResponse(Stream.value(utf8.encode(sse)), 200);
    });
    final service = AiStudyService(
      baseUrl: Uri.parse('https://studymate-note-images.onrender.com'),
      getToken: () async => 'test-token',
      client: mockClient,
    );

    final router = GoRouter(
      initialLocation: '/ai-generator',
      routes: [
        GoRoute(
          path: '/ai-generator',
          builder: (_, __) => const AiGeneratorScreen(),
        ),
        GoRoute(
          path: '/quiz-intro/:id',
          builder: (_, state) =>
              Scaffold(body: Text('Quiz Intro: ${state.pathParameters['id']}')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studyDatabaseProvider.overrideWithValue(db),
          aiStudyServiceProvider.overrideWithValue(service),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('GEMINI AI STUDIO'), findsOneWidget);

    final generateBtn = find.text('Tạo câu hỏi bằng AI');
    await tester.ensureVisible(generateBtn);
    await tester.tap(generateBtn);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Quiz Intro:'), findsOneWidget);

    final saved = await tester.runAsync(() => StudyRepository(db).watchQuizzes().first);
    expect(saved, hasLength(1));
    expect(saved!.single.questions, hasLength(5));
    expect(saved.single.questions.first.questionText, 'Câu hỏi Gemini 1?');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.runAsync(db.close);
  });
}
