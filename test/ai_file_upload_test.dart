import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studymate_ai/data/local/study_database.dart';
import 'package:studymate_ai/data/providers/study_providers.dart';
import 'package:studymate_ai/data/repositories/study_repository.dart';
import 'package:studymate_ai/domain/models/study_models.dart';
import 'package:studymate_ai/features/ai_generator/ai_generator_screen.dart';
import 'package:studymate_ai/features/ai_tools/ai_file_picker.dart';
import 'package:studymate_ai/features/ai_tools/ai_tools_screens.dart';

class _FakeFilePickerService extends AiFilePickerService {
  _FakeFilePickerService(this.fileToReturn);

  final AiUploadedFile? fileToReturn;

  @override
  Future<AiUploadedFile?> pickDocument() async => fileToReturn;
}

class _FakeAiStudyService extends AiStudyService {
  _FakeAiStudyService()
    : super(
        baseUrl: Uri.parse('https://example.test'),
        getToken: () async => 'token',
      );

  NoteModel? lastSummaryNote;
  String? lastChatMessage;
  String? lastChatContext;

  @override
  Future<AiSummaryResult> summarizeNote(NoteModel note) async {
    lastSummaryNote = note;
    return AiSummaryResult(
      summary: 'Tóm tắt từ file: ${note.title}',
      bulletPoints: const ['Ý chính 1 từ tài liệu', 'Ý chính 2 từ tài liệu'],
    );
  }

  @override
  Future<String> chatWithTutor({
    required String message,
    String? noteContext,
    List<Map<String, String>> history = const [],
  }) async {
    lastChatMessage = message;
    lastChatContext = noteContext;
    return 'Đã phân tích file của bạn thành công.';
  }
}

Uint8List _buildMinimalDocx(String xmlBody) {
  final archive = Archive();
  final xmlBytes = utf8.encode(
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
    '<w:body>$xmlBody</w:body></w:document>',
  );
  archive.addFile(ArchiveFile('word/document.xml', xmlBytes.length, xmlBytes));
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('parseAiUploadedFile', () {
    test('Đọc file .txt UTF-8 có BOM và giữ nguyên tiếng Việt', () {
      final bytes = Uint8List.fromList([
        0xEF,
        0xBB,
        0xBF,
        ...utf8.encode('Chương 1: Hệ điều hành\nTiến trình & Luồng'),
      ]);
      final parsed = parseAiUploadedFile(fileName: 'bai_hoc.txt', bytes: bytes);
      expect(parsed.displayTitle, 'bai_hoc');
      expect(parsed.extension, 'txt');
      expect(parsed.extractedText, 'Chương 1: Hệ điều hành\nTiến trình & Luồng');
      expect(parsed.wasTruncated, isFalse);
    });

    test('Trích xuất văn bản từ file Word (.docx) kèm ký tự XML', () {
      final docxBytes = _buildMinimalDocx(
        '<w:p><w:r><w:t>Cơ sở dữ liệu &amp; SQL</w:t></w:r></w:p>'
        '<w:p><w:r><w:t>Khóa chính &lt;PK&gt;</w:t></w:r></w:p>',
      );
      final parsed = parseAiUploadedFile(
        fileName: 'DeCuong.docx',
        bytes: docxBytes,
      );
      expect(parsed.displayTitle, 'DeCuong');
      expect(parsed.extractedText, contains('Cơ sở dữ liệu & SQL'));
      expect(parsed.extractedText, contains('Khóa chính <PK>'));
    });

    test('Trích xuất văn bản từ file PDF có lớp chữ BT...ET', () {
      final pdfBytes = Uint8List.fromList(
        latin1.encode(
          '%PDF-1.4\n1 0 obj\n<< /Length 44 >>\nstream\n'
          'BT /F1 12 Tf (Hello StudyMate PDF) Tj ET\n'
          'endstream\nendobj\n%%EOF',
        ),
      );
      final parsed = parseAiUploadedFile(fileName: 'notes.pdf', bytes: pdfBytes);
      expect(parsed.extractedText, contains('Hello StudyMate PDF'));
    });

    test('Cắt gọn nội dung quá 14.500 ký tự và gắn cờ wasTruncated', () {
      final longText = 'A' * 16000;
      final parsed = parseAiUploadedFile(
        fileName: 'long.md',
        bytes: Uint8List.fromList(utf8.encode(longText)),
      );
      expect(parsed.wasTruncated, isTrue);
      expect(parsed.extractedText.length, aiMaxExtractedChars);
    });

    test('Từ chối file rỗng và file vượt quá 10 MB', () {
      expect(
        () => parseAiUploadedFile(fileName: 'empty.txt', bytes: Uint8List(0)),
        throwsA(isA<AiFileException>()),
      );
      expect(
        () => parseAiUploadedFile(
          fileName: 'huge.txt',
          bytes: Uint8List(aiMaxFileBytes + 1),
        ),
        throwsA(isA<AiFileException>()),
      );
    });
  });

  group('Widget AI tải file', () {
    testWidgets('AiGeneratorScreen cho phép chuyển sang tab Tải file và chọn tài liệu', (
      tester,
    ) async {
      final db = StudyDatabase(NativeDatabase.memory());
      const fakeFile = AiUploadedFile(
        name: 'OnTap_Flutter.docx',
        extension: 'docx',
        sizeBytes: 2048,
        extractedText: 'Riverpod quản lý state cho Flutter và hỗ trợ test tốt.',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            studyDatabaseProvider.overrideWithValue(db),
            aiFilePickerProvider.overrideWithValue(
              _FakeFilePickerService(fakeFile),
            ),
          ],
          child: const MaterialApp(home: AiGeneratorScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('ai_generator_upload_tab')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ai_upload_file_card')), findsOneWidget);

      await tester.tap(find.text('Chọn file'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ai_uploaded_file_summary')), findsOneWidget);
      expect(find.text('OnTap_Flutter.docx'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    });

    testWidgets('AiSummaryScreen tóm tắt trực tiếp từ file tải lên', (
      tester,
    ) async {
      final db = StudyDatabase(NativeDatabase.memory());
      final fakeAi = _FakeAiStudyService();
      const fakeFile = AiUploadedFile(
        name: 'MangMayTinh.txt',
        extension: 'txt',
        sizeBytes: 1024,
        extractedText: 'Mô hình OSI gồm 7 tầng từ Vật lý đến Ứng dụng.',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            studyDatabaseProvider.overrideWithValue(db),
            aiStudyServiceProvider.overrideWithValue(fakeAi),
            aiFilePickerProvider.overrideWithValue(
              _FakeFilePickerService(fakeFile),
            ),
          ],
          child: const MaterialApp(home: AiSummaryScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('ai_summary_upload_tab')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn file'));
      await tester.pumpAndSettle();
      expect(find.text('MangMayTinh.txt'), findsOneWidget);

      await tester.tap(find.text('Tóm tắt bằng Gemini AI'));
      await tester.pumpAndSettle();

      expect(fakeAi.lastSummaryNote?.title, 'MangMayTinh');
      expect(
        fakeAi.lastSummaryNote?.content,
        contains('Mô hình OSI gồm 7 tầng'),
      );
      expect(find.text('Tóm tắt từ file: MangMayTinh'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    });

    testWidgets('AiTutorChatScreen đính kèm file và gửi nội dung file làm ngữ cảnh', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final db = StudyDatabase(NativeDatabase.memory());
      final fakeAi = _FakeAiStudyService();
      const fakeFile = AiUploadedFile(
        name: 'SQLite_Drift.md',
        extension: 'md',
        sizeBytes: 512,
        extractedText: 'Drift là thư viện ORM an toàn kiểu dữ liệu cho SQLite.',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            studyDatabaseProvider.overrideWithValue(db),
            studyPreferencesProvider.overrideWithValue(prefs),
            aiStudyServiceProvider.overrideWithValue(fakeAi),
            aiFilePickerProvider.overrideWithValue(
              _FakeFilePickerService(fakeFile),
            ),
          ],
          child: const MaterialApp(home: AiTutorChatScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('ai_chat_attach_file_btn')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ai_chat_attached_file_chip')), findsOneWidget);
      expect(find.textContaining('SQLite_Drift.md'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        'Giải thích Drift trong file này',
      );
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(fakeAi.lastChatMessage, 'Giải thích Drift trong file này');
      expect(fakeAi.lastChatContext, contains('SQLite_Drift.md'));
      expect(
        fakeAi.lastChatContext,
        contains('Drift là thư viện ORM an toàn kiểu dữ liệu'),
      );
      expect(find.text('Đã phân tích file của bạn thành công.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    });
  });
}
