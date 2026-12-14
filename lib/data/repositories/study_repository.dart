import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models/study_models.dart';
import '../local/study_database.dart';

final studyDatabaseProvider = Provider<StudyDatabase>((ref) {
  final database = StudyDatabase();
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final studyRepositoryProvider = Provider<StudyRepository>((ref) {
  return StudyRepository(ref.watch(studyDatabaseProvider));
});

class StudyRepository {
  StudyRepository(this._database);

  final StudyDatabase _database;
  static const _uuid = Uuid();

  Stream<List<LocalStudyTask>> watchStudyTasks() {
    final query = _database.select(_database.localStudyTasks)
      ..orderBy([
        (task) => OrderingTerm.desc(task.completedAt),
        (task) => OrderingTerm.desc(task.createdAt),
        (task) => OrderingTerm.asc(task.id),
      ]);
    return query.watch();
  }

  Future<void> addStudyTask(String title) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;
    await _database
        .into(_database.localStudyTasks)
        .insert(
          LocalStudyTasksCompanion.insert(
            id: _uuid.v4(),
            title: trimmedTitle,
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<void> setStudyTaskCompleted(String id, bool completed) async {
    final update = _database.update(_database.localStudyTasks)
      ..where((task) => task.id.equals(id));
    await update.write(
      LocalStudyTasksCompanion(
        completedAt: Value(completed ? DateTime.now() : null),
      ),
    );
  }

  Future<void> renameStudyTask(String id, String title) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;
    final update = _database.update(_database.localStudyTasks)
      ..where((task) => task.id.equals(id));
    await update.write(LocalStudyTasksCompanion(title: Value(trimmedTitle)));
  }

  Future<void> clearCompletedStudyTasks() async {
    final delete = _database.delete(_database.localStudyTasks)
      ..where((task) => task.completedAt.isNotNull());
    await delete.go();
  }

  Stream<List<LocalStudySession>> watchStudySchedule() {
    return _database.select(_database.localStudySessions).watch().map((
      sessions,
    ) {
      // A mask's lowest set bit identifies its first scheduled weekday.
      int firstDay(LocalStudySession session) =>
          session.weekdayMask & -session.weekdayMask;

      return [...sessions]..sort((a, b) {
        final dayOrder = firstDay(a).compareTo(firstDay(b));
        if (dayOrder != 0) return dayOrder;
        final timeOrder = a.startMinute.compareTo(b.startMinute);
        return timeOrder == 0 ? a.id.compareTo(b.id) : timeOrder;
      });
    });
  }

  Future<void> saveStudySession({
    String? id,
    required String title,
    required int weekdayMask,
    required int startMinute,
    required int endMinute,
    required String details,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty ||
        weekdayMask < 1 ||
        weekdayMask > 0x7f ||
        startMinute < 0 ||
        endMinute >= 24 * 60 ||
        startMinute >= endMinute) {
      throw ArgumentError('Invalid weekly study session');
    }
    final sessions = _database.localStudySessions;
    final values = LocalStudySessionsCompanion(
      title: Value(trimmedTitle),
      weekdayMask: Value(weekdayMask),
      startMinute: Value(startMinute),
      endMinute: Value(endMinute),
      details: Value(details.trim()),
    );
    if (id == null) {
      await _database
          .into(sessions)
          .insert(values.copyWith(id: Value(_uuid.v4())));
    } else {
      await (_database.update(
        sessions,
      )..where((row) => row.id.equals(id))).write(values);
    }
  }

  Future<void> deleteStudySession(String id) async {
    await (_database.delete(
      _database.localStudySessions,
    )..where((row) => row.id.equals(id))).go();
  }

  Stream<List<FlashcardModel>> watchFlashcards() {
    final query = _database.select(_database.localFlashcards)
      ..orderBy([(card) => OrderingTerm.asc(card.rowId)]);
    return query.watch().map(
      (rows) => [
        for (final card in rows)
          FlashcardModel(
            id: card.id,
            deckName: card.deckName,
            front: card.front,
            back: card.back,
            example: card.example,
            memoryRating: card.memoryRating,
          ),
      ],
    );
  }

  Future<void> addFlashcard({
    required String deckName,
    required String front,
    required String back,
    required String example,
  }) async {
    await _database
        .into(_database.localFlashcards)
        .insert(
          LocalFlashcardsCompanion.insert(
            id: _uuid.v4(),
            deckName: deckName,
            front: front,
            back: back,
            example: example,
          ),
        );
  }

  Future<void> rateCard(String id, String rating) async {
    final updated =
        await (_database.update(_database.localFlashcards)
              ..where((card) => card.id.equals(id)))
            .write(LocalFlashcardsCompanion(memoryRating: Value(rating)));
    if (updated == 0) throw StateError('Không tìm thấy thẻ ghi nhớ.');
  }

  Future<String> saveQuiz({
    required String title,
    required String subjectName,
    String? subjectId,
    required String difficulty,
    required List<QuestionModel> questions,
  }) async {
    final id = _uuid.v4();
    await _database
        .into(_database.localQuizzes)
        .insert(
          LocalQuizzesCompanion.insert(
            id: id,
            title: title,
            subjectName: subjectName,
            subjectId: Value(subjectId),
            difficulty: difficulty,
            questionsJson: jsonEncode([
              for (final question in questions) question.toJson(),
            ]),
            createdAtMicros: DateTime.now().microsecondsSinceEpoch,
          ),
        );
    return id;
  }

  List<QuestionModel> _readQuestions(LocalQuiz quiz) {
    return [
      for (final json in (jsonDecode(quiz.questionsJson) as List))
        QuestionModel.fromJson(Map<String, dynamic>.from(json as Map)),
    ];
  }

  Stream<List<SavedQuiz>> watchQuizzes() {
    final query = _database.select(_database.localQuizzes)
      ..orderBy([(quiz) => OrderingTerm.desc(quiz.createdAtMicros)]);
    return query.watch().map((rows) => rows.map(_readQuiz).toList());
  }

  Future<SavedQuiz?> getQuiz(String id) async {
    final query = _database.select(_database.localQuizzes)
      ..where((quiz) => quiz.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _readQuiz(row);
  }

  SavedQuiz _readQuiz(LocalQuiz quiz) => SavedQuiz(
    id: quiz.id,
    title: quiz.title,
    subjectName: quiz.subjectName,
    difficulty: quiz.difficulty,
    questions: _readQuestions(quiz),
  );

  Future<void> saveAttempt(String quizId, QuizResultModel result) async {
    await _database
        .into(_database.localQuizAttempts)
        .insert(
          LocalQuizAttemptsCompanion.insert(
            id: result.id,
            quizId: quizId,
            score: result.score,
            durationSeconds: result.durationSeconds,
            completedAtMicros: result.completedAt.microsecondsSinceEpoch,
            answersJson: jsonEncode([
              for (var index = 0; index < result.totalQuestions; index++)
                result.userAnswers[index],
            ]),
          ),
        );
  }

  Future<void> saveAttemptWithReviewFlashcards(
    String quizId,
    QuizResultModel result,
  ) {
    return _database.transaction(() async {
      await saveAttempt(quizId, result);
      await _addMissingQuizReviewFlashcards(result);
    });
  }

  Future<void> addQuizReviewFlashcards(QuizResultModel result) {
    return _database.transaction(() => _addMissingQuizReviewFlashcards(result));
  }

  Future<void> _addMissingQuizReviewFlashcards(QuizResultModel result) async {
    final flashcards = _database.localFlashcards;
    final frontQuery = _database.selectOnly(flashcards)
      ..addColumns([flashcards.front]);
    final existingFronts = (await frontQuery.get())
        .map((row) => row.read(flashcards.front)!.trim().toLowerCase())
        .toSet();

    final questions = result.questions;
    final wrongQuestions = [
      for (final (index, question) in questions.indexed)
        if (result.userAnswers[index] != question.correctIndex) question,
    ];

    for (final question
        in wrongQuestions.isEmpty ? questions : wrongQuestions) {
      final front = question.questionText.trim();
      if (front.isEmpty || !existingFronts.add(front.toLowerCase())) continue;
      final correctIndex = question.correctIndex;
      final correctOption =
          correctIndex >= 0 && correctIndex < question.options.length
          ? question.options[correctIndex]
          : '';
      final explanation = question.explanation.trim();

      await addFlashcard(
        deckName: result.quizTitle,
        front: front,
        back: 'Đáp án đúng: $correctOption',
        example: explanation.isEmpty
            ? 'Ôn tập từ bài trắc nghiệm: ${result.quizTitle}'
            : 'Giải thích: $explanation',
      );
    }
  }

  JoinedSelectStatement _attemptsWithQuiz() {
    final attempts = _database.localQuizAttempts;
    final quizzes = _database.localQuizzes;
    return _database.select(attempts).join([
      innerJoin(quizzes, quizzes.id.equalsExp(attempts.quizId)),
    ]);
  }

  Stream<List<QuizResultModel>> watchAttempts() {
    final query = _attemptsWithQuiz()
      ..orderBy([
        OrderingTerm.desc(_database.localQuizAttempts.completedAtMicros),
      ]);
    return query.watch().map((rows) => rows.map(_readAttempt).toList());
  }

  Future<QuizResultModel?> getAttempt(String id) async {
    final query = _attemptsWithQuiz()
      ..where(_database.localQuizAttempts.id.equals(id));
    final row = await query.getSingleOrNull();
    return row == null ? null : _readAttempt(row);
  }

  QuizResultModel _readAttempt(TypedResult row) {
    final quiz = row.readTable(_database.localQuizzes);
    final attempt = row.readTable(_database.localQuizAttempts);
    final questions = _readQuestions(quiz);
    final answers = List<int?>.from(jsonDecode(attempt.answersJson) as List);
    return QuizResultModel(
      id: attempt.id,
      quizTitle: quiz.title,
      subjectName: quiz.subjectName,
      subjectId: quiz.subjectId,
      score: attempt.score,
      totalQuestions: questions.length,
      durationSeconds: attempt.durationSeconds,
      completedAt: DateTime.fromMicrosecondsSinceEpoch(
        attempt.completedAtMicros,
      ),
      questions: questions,
      userAnswers: {
        for (final (index, answer) in answers.indexed)
          if (answer != null) index: answer,
      },
    );
  }

  Stream<({String? name, String? goal})> watchProfile() {
    final query = _database.select(_database.localProfiles)
      ..where((profile) => profile.id.equals(1));
    return query.watchSingleOrNull().map(
      (profile) => (name: profile?.name, goal: profile?.goal),
    );
  }

  Future<void> saveProfile({String? name, String? goal}) async {
    final fields = LocalProfilesCompanion(
      name: Value.absentIfNull(name),
      goal: Value.absentIfNull(goal),
    );
    await _database
        .into(_database.localProfiles)
        .insert(
          fields.copyWith(id: const Value(1)),
          onConflict: DoUpdate((_) => fields),
        );
  }

  Stream<List<SubjectModel>> watchSubjects() {
    final table = _database.localSubjects;
    final query = _database.select(table)
      ..orderBy([(subject) => OrderingTerm.asc(subject.rowId)]);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          SubjectModel(
            id: row.id,
            name: row.name,
            description: row.description,
            progressText: row.progressText,
            mastery: row.mastery,
          ),
      ],
    );
  }

  Future<void> addSubject(String name, String description) async {
    await _database
        .into(_database.localSubjects)
        .insert(
          LocalSubjectsCompanion.insert(
            id: _uuid.v4(),
            name: name,
            description: description,
            progressText: '0 ghi chú • Mới tạo',
            mastery: 0.1,
          ),
        );
  }

  Future<void> deleteSubject(String id) => _database.transaction(() async {
    final childNotes = await (_database.select(
      _database.localNotes,
    )..where((note) => note.subjectId.equals(id))).get();
    for (final note in childNotes) {
      await _ensureNoteIsNotResolving(note.id);
    }
    if (childNotes.isNotEmpty) {
      await (_database.delete(
        _database.localNotes,
      )..where((note) => note.subjectId.equals(id))).go();
    }
    await (_database.delete(
      _database.localSubjects,
    )..where((subject) => subject.id.equals(id))).go();
  });

  Stream<List<NoteModel>> watchNotes() {
    final notes = _database.localNotes;
    final subjects = _database.localSubjects;
    final query =
        _database.select(notes).join([
          innerJoin(subjects, subjects.id.equalsExp(notes.subjectId)),
        ])..orderBy([
          OrderingTerm.desc(notes.updatedAtMicros),
          OrderingTerm.desc(notes.rowId),
        ]);

    return query.watch().map(
      (rows) => [
        for (final result in rows)
          _toNote(result.readTable(notes), result.readTable(subjects).name),
      ],
    );
  }

  NoteModel _toNote(LocalNote row, String subjectName) {
    return NoteModel(
      id: row.id,
      subjectId: row.subjectId,
      subjectName: subjectName,
      title: row.title,
      content: row.content,
      keyTakeaway: row.keyTakeaway,
      updatedAt: DateTime.fromMicrosecondsSinceEpoch(row.updatedAtMicros),
      isSynced: row.isSynced,
      cloudVersion: row.cloudVersion,
      conflictOf: row.conflictOf,
    );
  }

  Stream<List<NoteResolution>> watchNoteResolutions() =>
      _database.select(_database.localNoteResolutions).watch();

  Future<void> queueNoteResolution({
    required NoteModel original,
    required NoteModel copy,
    required NoteModel result,
  }) async {
    final originalVersion = original.cloudVersion;
    final copyVersion = copy.cloudVersion;
    if (originalVersion == null ||
        copyVersion == null ||
        copy.id == original.id) {
      throw StateError('Hãy chờ đồng bộ cả hai bản trước khi xử lý.');
    }
    if (result.title.trim().isEmpty || result.content.trim().isEmpty) {
      throw StateError('Hãy nhập tiêu đề và nội dung cho ghi chú.');
    }

    await _database.transaction(() async {
      final pair = await (_database.select(
        _database.localNotes,
      )..where((note) => note.id.isIn([original.id, copy.id]))).get();
      final currentOriginal = pair
          .where((note) => note.id == original.id)
          .firstOrNull;
      final currentCopy = pair.where((note) => note.id == copy.id).firstOrNull;
      if (currentOriginal?.cloudVersion != originalVersion ||
          currentCopy?.cloudVersion != copyVersion ||
          currentCopy?.conflictOf != original.id ||
          currentOriginal?.isSynced != true ||
          currentCopy?.isSynced != true) {
        throw StateError(
          'Hai bản đã thay đổi. Hãy mở lại phần so sánh trước khi lưu.',
        );
      }
      if (result.subjectId != currentOriginal?.subjectId &&
          result.subjectId != currentCopy?.subjectId) {
        throw StateError('Môn học của bản được chọn đã thay đổi.');
      }
      await _ensureNoteIsNotResolving(original.id);
      await _ensureNoteIsNotResolving(copy.id);
      await _database
          .into(_database.localNoteResolutions)
          .insertOnConflictUpdate(
            LocalNoteResolutionsCompanion.insert(
              copyId: copy.id,
              originalId: original.id,
              operationId: _uuid.v4(),
              originalVersion: originalVersion,
              copyVersion: copyVersion,
              subjectId: result.subjectId,
              title: result.title.trim(),
              content: result.content.trim(),
              keyTakeaway: result.keyTakeaway.trim(),
              requestedAtMicros: DateTime.now().microsecondsSinceEpoch,
              status: NoteResolutionStatus.pending,
            ),
          );
    });
  }

  Future<void> _ensureNoteIsNotResolving(String id) async {
    final pending =
        await (_database.select(_database.localNoteResolutions)
              ..where(
                (row) =>
                    row.status.equalsValue(NoteResolutionStatus.pending) &
                    (row.originalId.equals(id) | row.copyId.equals(id)),
              )
              ..limit(1))
            .getSingleOrNull();
    if (pending != null) {
      throw StateError('Ghi chú đang chờ xử lý xung đột.');
    }
  }

  Future<void> addNote({
    required String subjectId,
    required String title,
    required String content,
    required String keyTakeaway,
    List<Uint8List> images = const [],
  }) async {
    final id = _uuid.v4();
    await _database.transaction(() async {
      await _database
          .into(_database.localNotes)
          .insert(
            LocalNotesCompanion.insert(
              id: id,
              subjectId: subjectId,
              title: title,
              content: content,
              keyTakeaway: keyTakeaway,
              updatedAtMicros: DateTime.now().microsecondsSinceEpoch,
            ),
          );
      await _saveNoteImages(id, images);
    });
  }

  Future<void> updateNote(
    NoteModel note, {
    String? subjectId,
    List<Uint8List> images = const [],
  }) => _database.transaction(() async {
    await _ensureNoteIsNotResolving(note.id);
    final updatedRows =
        await (_database.update(
          _database.localNotes,
        )..where((row) => row.id.equals(note.id))).write(
          LocalNotesCompanion(
            subjectId: Value(subjectId ?? note.subjectId),
            title: Value(note.title),
            content: Value(note.content),
            keyTakeaway: Value(note.keyTakeaway),
            updatedAtMicros: Value(DateTime.now().microsecondsSinceEpoch),
            isSynced: const Value(false),
          ),
        );
    if (updatedRows == 0) {
      throw StateError('Ghi chú đã bị xóa.');
    }
    await _saveNoteImages(note.id, images);
  });

  Future<void> _saveNoteImages(String noteId, List<Uint8List> images) async {
    if (images.isEmpty) return;
    final now = DateTime.now().microsecondsSinceEpoch;
    await _database.batch((batch) {
      batch.insertAll(_database.localNoteImages, [
        for (var index = 0; index < images.length; index++)
          LocalNoteImagesCompanion.insert(
            id: _uuid.v4(),
            noteId: noteId,
            bytes: Value(images[index]),
            createdAtMicros: now + index,
          ),
      ]);
    });
  }

  Stream<List<LocalNoteImage>> watchNoteImages(String noteId) =>
      (_database.select(_database.localNoteImages)
            ..where((image) => image.noteId.equals(noteId))
            ..orderBy([(image) => OrderingTerm.asc(image.createdAtMicros)]))
          .watch();

  Future<void> deleteNote(String id) => _database.transaction(() async {
    await _ensureNoteIsNotResolving(id);
    await (_database.delete(
      _database.localNotes,
    )..where((note) => note.id.equals(id))).go();
  });

  Stream<String> streamGenerateQuestions(
    NoteModel note,
    int count,
    DifficultyLevel difficulty,
  ) async* {
    final steps = [
      'Đang kết nối FastAPI Gateway...',
      'Đang phân tích ghi chú "${note.title}"...',
      'Đang tạo câu hỏi trắc nghiệm (${difficulty.label})...',
      'Câu 1 — Đã tạo xong cấu trúc 4 đáp án',
      'Câu 2 — Đang hoàn thiện lời giải thích...',
      'Hoàn tất $count câu hỏi chuẩn JSON Schema!',
    ];
    for (final s in steps) {
      await Future.delayed(const Duration(milliseconds: 550));
      yield s;
    }
  }

  List<QuestionModel> getPythonQuizQuestions(int count) {
    final pool = [
      QuestionModel(
        id: 'q1',
        questionText: 'Vòng lặp for dùng để làm gì trong Python?',
        options: [
          'Duyệt qua các phần tử của một chuỗi hoặc danh sách',
          'Khai báo một hàm mới',
          'Xử lý ngoại lệ try-except',
          'Kết nối cơ sở dữ liệu SQLite',
        ],
        correctIndex: 0,
        explanation:
            'Vòng lặp for duyệt tuần tự qua từng phần tử của iterable như list, tuple, string hoặc range().',
      ),
      QuestionModel(
        id: 'q2',
        questionText: 'Khi nào vòng lặp while kết thúc?',
        options: [
          'Ngay sau lần chạy đầu tiên',
          'Khi điều kiện kiểm tra trả về False hoặc gặp lệnh break',
          'Khi biến đếm đạt giá trị 10',
          'Không bao giờ kết thúc',
        ],
        correctIndex: 1,
        explanation:
            'Vòng lặp while kiểm tra điều kiện trước mỗi lần lặp; khi điều kiện là False vòng lặp sẽ dừng.',
      ),
      QuestionModel(
        id: 'q3',
        questionText: 'Hàm range(4) sẽ tạo ra dãy số nào?',
        options: ['1, 2, 3, 4', '0, 1, 2, 3', '0, 1, 2, 3, 4', '1, 2, 3'],
        correctIndex: 1,
        explanation: 'range(n) bắt đầu từ 0 và dừng ở n - 1, tức 0, 1, 2, 3.',
      ),
      QuestionModel(
        id: 'q4',
        questionText: 'Sự khác biệt chính giữa List và Tuple là gì?',
        options: [
          'List bất biến, Tuple có thể thay đổi',
          'List linh hoạt (mutable), Tuple bất biến (immutable)',
          'Tuple chỉ chứa số nguyên',
          'List không hỗ trợ chỉ mục (index)',
        ],
        correctIndex: 1,
        explanation:
            'List có thể thêm/sửa/xóa phần tử, còn Tuple không thể chỉnh sửa sau khi tạo.',
      ),
      QuestionModel(
        id: 'q5',
        questionText:
            'Lệnh nào dùng để bỏ qua lần lặp hiện tại và sang vòng tiếp theo?',
        options: ['break', 'pass', 'continue', 'return'],
        correctIndex: 2,
        explanation:
            'continue nhảy sang chu kỳ lặp kế tiếp, còn break thoát hẳn khỏi vòng lặp.',
      ),
    ];
    return List.generate(count, (i) => pool[i % pool.length]);
  }

  Future<void> saveResult(QuizResultModel result) async {
    await _database.transaction(() async {
      final quizId = await saveQuiz(
        title: result.quizTitle,
        subjectName: result.subjectName,
        subjectId: result.subjectId,
        difficulty: 'Chưa phân loại',
        questions: result.questions,
      );
      await saveAttempt(quizId, result);
    });
  }
}
