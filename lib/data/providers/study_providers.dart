import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/study_models.dart';
import '../auth/firebase_auth_providers.dart';
import '../local/study_database.dart';
import '../repositories/study_repository.dart';

final localSubjectsProvider = StreamProvider<List<SubjectModel>>((ref) {
  return ref.watch(studyRepositoryProvider).watchSubjects();
});

final localNotesProvider = StreamProvider<List<NoteModel>>((ref) {
  return ref.watch(studyRepositoryProvider).watchNotes();
});

final noteResolutionsProvider = StreamProvider<List<NoteResolution>>((ref) {
  return ref.watch(studyRepositoryProvider).watchNoteResolutions();
});

final noteImagesProvider = StreamProvider.autoDispose
    .family<List<LocalNoteImage>, String>((ref, noteId) {
      return ref.watch(studyRepositoryProvider).watchNoteImages(noteId);
    });

class SubjectsNotifier extends Notifier<List<SubjectModel>> {
  @override
  List<SubjectModel> build() =>
      ref.watch(localSubjectsProvider).valueOrNull ?? [];

  Future<void> addSubject(String name, String description) {
    return ref.read(studyRepositoryProvider).addSubject(name, description);
  }

  Future<void> deleteSubject(String id) {
    return ref.read(studyRepositoryProvider).deleteSubject(id);
  }
}

final subjectsProvider = NotifierProvider<SubjectsNotifier, List<SubjectModel>>(
  SubjectsNotifier.new,
);

class NotesNotifier extends Notifier<List<NoteModel>> {
  @override
  List<NoteModel> build() => ref.watch(localNotesProvider).valueOrNull ?? [];

  Future<void> addNote({
    required String subjectId,
    required String title,
    required String content,
    String keyTakeaway = 'Ghi chú học tập mới tạo',
    List<Uint8List> images = const [],
  }) {
    return ref
        .read(studyRepositoryProvider)
        .addNote(
          subjectId: subjectId,
          title: title,
          content: content,
          keyTakeaway: keyTakeaway,
          images: images,
        );
  }

  Future<void> updateNote(
    NoteModel updated, {
    String? subjectId,
    List<Uint8List> images = const [],
  }) {
    return ref
        .read(studyRepositoryProvider)
        .updateNote(updated, subjectId: subjectId, images: images);
  }

  Future<void> deleteNote(String id) {
    return ref.read(studyRepositoryProvider).deleteNote(id);
  }
}

final notesProvider = NotifierProvider<NotesNotifier, List<NoteModel>>(
  NotesNotifier.new,
);

// 3. State quản lý Lịch sử Quiz
final localQuizHistoryProvider = StreamProvider<List<QuizResultModel>>((ref) {
  return ref.watch(studyRepositoryProvider).watchAttempts();
});

final quizHistoryProvider = Provider<List<QuizResultModel>>((ref) {
  return ref.watch(localQuizHistoryProvider).valueOrNull ?? [];
});

final subjectQuizProgressProvider = Provider<Map<String, double>>((ref) {
  final subjects = ref.watch(subjectsProvider);
  final attempts = ref.watch(quizHistoryProvider);
  final subjectIdsByName = <String, String?>{};
  for (final subject in subjects) {
    subjectIdsByName.update(
      subject.name.trim().toLowerCase(),
      (_) => null,
      ifAbsent: () => subject.id,
    );
  }

  final totals = <String, ({int correct, int questions})>{};
  for (final attempt in attempts) {
    // Older quizzes store only the subject name. Match unambiguous names.
    final id =
        attempt.subjectId ??
        subjectIdsByName[attempt.subjectName.trim().toLowerCase()];
    if (id == null || attempt.totalQuestions <= 0) continue;
    final previous = totals[id] ?? (correct: 0, questions: 0);
    totals[id] = (
      correct:
          previous.correct + attempt.score.clamp(0, attempt.totalQuestions),
      questions: previous.questions + attempt.totalQuestions,
    );
  }

  return {
    for (final entry in totals.entries)
      entry.key: entry.value.correct / entry.value.questions,
  };
});

class StudyStats {
  const StudyStats({
    required this.averageScoreOutOf10,
    required this.accuracyRatio,
    required this.completedQuizzes,
    required this.streakDays,
    required this.subjectCount,
    required this.noteCount,
    required this.flashcardCount,
  });

  final double averageScoreOutOf10;
  final double accuracyRatio;
  final int completedQuizzes;
  final int streakDays;
  final int subjectCount;
  final int noteCount;
  final int flashcardCount;

  String get rankTitle {
    if (completedQuizzes == 0) return 'Người mới bắt đầu 🌱';
    if (completedQuizzes >= 10 && accuracyRatio >= 0.85) {
      return 'Bậc thầy StudyMate 👑';
    }
    if (completedQuizzes >= 3 && accuracyRatio >= 0.7) {
      return 'Học giả triển vọng 🏆';
    }
    return 'Học viên chăm chỉ 🔥';
  }
}

int computeStudyStreakDays(List<DateTime> completedDates, {DateTime? now}) {
  if (completedDates.isEmpty) return 0;
  final reference = now ?? DateTime.now();
  DateTime dayOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
  final uniqueDays = {for (final dt in completedDates) dayOnly(dt)};
  var cursor = dayOnly(reference);
  if (!uniqueDays.contains(cursor)) {
    cursor = cursor.subtract(const Duration(days: 1));
    if (!uniqueDays.contains(cursor)) return 0;
  }
  var streak = 0;
  while (uniqueDays.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return streak;
}

final studyStatsProvider = Provider<StudyStats>((ref) {
  final attempts = ref.watch(quizHistoryProvider);
  final subjects = ref.watch(subjectsProvider);
  final notes = ref.watch(notesProvider);
  final flashcards = ref.watch(flashcardsProvider);

  var totalCorrect = 0;
  var totalQuestions = 0;
  for (final attempt in attempts) {
    if (attempt.totalQuestions <= 0) continue;
    totalCorrect += attempt.score.clamp(0, attempt.totalQuestions);
    totalQuestions += attempt.totalQuestions;
  }
  final ratio = totalQuestions == 0 ? 0.0 : totalCorrect / totalQuestions;
  final streak = computeStudyStreakDays([
    for (final attempt in attempts) attempt.completedAt,
  ]);

  return StudyStats(
    averageScoreOutOf10: ratio * 10.0,
    accuracyRatio: ratio,
    completedQuizzes: attempts.length,
    streakDays: streak,
    subjectCount: subjects.length,
    noteCount: notes.length,
    flashcardCount: flashcards.length,
  );
});

final savedQuizzesProvider = StreamProvider<List<SavedQuiz>>((ref) {
  return ref.watch(studyRepositoryProvider).watchQuizzes();
});

final savedQuizProvider = FutureProvider.autoDispose.family<SavedQuiz?, String>(
  (ref, id) {
    return ref.watch(studyRepositoryProvider).getQuiz(id);
  },
);

final quizAttemptProvider = FutureProvider.autoDispose
    .family<QuizResultModel?, String>((ref, id) {
      return ref.watch(studyRepositoryProvider).getAttempt(id);
    });

// 4. State quản lý Flashcard + Spaced Repetition
final localFlashcardsProvider = StreamProvider<List<FlashcardModel>>((ref) {
  return ref.watch(studyRepositoryProvider).watchFlashcards();
});

class FlashcardsNotifier extends Notifier<List<FlashcardModel>> {
  @override
  List<FlashcardModel> build() {
    return ref.watch(localFlashcardsProvider).valueOrNull ?? [];
  }

  Future<void> addFlashcard(
    String deckName,
    String front,
    String back,
    String example,
  ) {
    return ref
        .read(studyRepositoryProvider)
        .addFlashcard(
          deckName: deckName,
          front: front,
          back: back,
          example: example,
        );
  }

  Future<void> rateCard(String id, String rating) {
    return ref.read(studyRepositoryProvider).rateCard(id, rating);
  }
}

final flashcardsProvider =
    NotifierProvider<FlashcardsNotifier, List<FlashcardModel>>(
      FlashcardsNotifier.new,
    );

// 5. State Thông báo
class NotificationsNotifier extends StateNotifier<List<AppNotificationItem>> {
  NotificationsNotifier()
    : super([
        AppNotificationItem(
          id: 'noti1',
          badge: 'Chuỗi học tập',
          title: 'Bạn đang đi đúng hướng!',
          subtitle:
              'Duy trì 12 ngày streak liên tiếp. Hoàn thành 1 quiz nữa để đạt huy hiệu mới.',
        ),
        AppNotificationItem(
          id: 'noti2',
          badge: 'AI Generator',
          title: 'Bộ câu hỏi Python đã sẵn sàng',
          subtitle:
              '5 câu hỏi từ ghi chú "Vòng lặp và câu điều kiện" đã lưu cục bộ.',
        ),
        AppNotificationItem(
          id: 'noti3',
          badge: 'Nhắc ôn tập',
          title: '3 thẻ Flashcard đến hạn ôn lại',
          subtitle: 'Ôn tập ngắt quãng giúp tăng 80% khả năng ghi nhớ dài hạn.',
        ),
      ]);

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotificationItem>>(
      (ref) => NotificationsNotifier(),
    );

// 6. User Profile State
final studyPreferencesProvider = Provider<SharedPreferences?>((ref) => null);
const _languageKey = 'study.language';
const _dailyReminderKey = 'study.dailyReminder';
const _interestsKey = 'study.interests';

class UserProfileState {
  final String name;
  final String email;
  final String goal;
  final List<String> interests;
  final String language;
  final bool dailyReminder;

  UserProfileState({
    this.name = 'Nguyễn Văn Minh',
    this.email = 'student@studymate.ai',
    this.goal = 'Ôn thi & Nâng cao GPA',
    this.interests = const ['Lập trình & AI', 'Toán & Logic'],
    this.language = 'Tiếng Việt',
    this.dailyReminder = true,
  });

  UserProfileState copyWith({
    String? name,
    String? email,
    String? goal,
    List<String>? interests,
    String? language,
    bool? dailyReminder,
  }) {
    return UserProfileState(
      name: name ?? this.name,
      email: email ?? this.email,
      goal: goal ?? this.goal,
      interests: interests ?? this.interests,
      language: language ?? this.language,
      dailyReminder: dailyReminder ?? this.dailyReminder,
    );
  }
}

class UserProfileNotifier extends StateNotifier<UserProfileState> {
  UserProfileNotifier(
    this._repository,
    this._preferences,
    UserProfileState initial,
  ) : super(initial);

  final StudyRepository _repository;
  final SharedPreferences? _preferences;

  void applyStoredProfile(({String? name, String? goal}) profile) {
    final defaults = UserProfileState();
    state = state.copyWith(
      name: profile.name ?? defaults.name,
      goal: profile.goal ?? defaults.goal,
    );
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? goal,
    List<String>? interests,
  }) async {
    if (name != null || goal != null) {
      await _repository.saveProfile(name: name, goal: goal);
    }
    if (interests != null) {
      await _preferences?.setStringList(_interestsKey, interests);
    }
    if (mounted) {
      state = state.copyWith(email: email, interests: interests);
    }
  }

  Future<void> setLanguage(String language) async {
    if (await _preferences?.setString(_languageKey, language) != true) {
      throw StateError('Không lưu được ngôn ngữ.');
    }
    if (mounted) state = state.copyWith(language: language);
  }

  Future<void> toggleReminder(bool enabled) async {
    if (await _preferences?.setBool(_dailyReminderKey, enabled) != true) {
      throw StateError('Không lưu được tùy chọn nhắc học.');
    }
    if (mounted) state = state.copyWith(dailyReminder: enabled);
  }
}

final localProfileProvider = StreamProvider<({String? name, String? goal})>((
  ref,
) {
  return ref.watch(studyRepositoryProvider).watchProfile();
});

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfileState>((ref) {
      final profile = ref.read(localProfileProvider).valueOrNull;
      final preferences = ref.watch(studyPreferencesProvider);
      final displayName = ref.watch(accountDisplayNameProvider)?.trim();
      final savedInterests = preferences?.getStringList(_interestsKey);
      final notifier = UserProfileNotifier(
        ref.watch(studyRepositoryProvider),
        preferences,
        UserProfileState().copyWith(
          email: ref.watch(accountEmailProvider),
          name: profile?.name ?? (displayName?.isNotEmpty == true ? displayName : null),
          goal: profile?.goal,
          interests: savedInterests != null && savedInterests.isNotEmpty
              ? savedInterests
              : null,
          language: preferences?.getString(_languageKey),
          dailyReminder: preferences?.getBool(_dailyReminderKey),
        ),
      );
      ref.listen(localProfileProvider, (_, current) {
        final profile = current.valueOrNull;
        if (profile != null) notifier.applyStoredProfile(profile);
      });
      return notifier;
    });

// Service tạo câu hỏi AI & Từ vựng
class AiStudyService {
  static Stream<String> streamGenerateQuestions(
    NoteModel note,
    int count,
    DifficultyLevel difficulty,
  ) async* {
    final steps = [
      'Kết nối FastAPI Gateway (HTTPS)...',
      'Trích xuất ngữ cảnh từ "${note.title}"...',
      'Gọi mô hình LLM (Độ khó: ${difficulty.label})...',
      'Câu 1 — Đã sinh câu hỏi và 4 phương án A, B, C, D',
      'Câu 2 — Đang xác thực đáp án đúng & giải thích...',
      'Hoàn tất $count câu hỏi chuẩn JSON Schema!',
    ];
    for (final step in steps) {
      await Future.delayed(const Duration(milliseconds: 480));
      yield step;
    }
  }

  static List<QuestionModel> buildQuestionsFromNote(NoteModel note, int count) {
    final base = [
      QuestionModel(
        id: 'q1',
        questionText:
            'Theo ghi chú "${note.title}", phát biểu nào sau đây chính xác nhất?',
        options: [
          note.keyTakeaway,
          'Không cần kiểm tra điều kiện dừng trong mọi trường hợp',
          'Chỉ áp dụng được khi thiết bị có kết nối Internet',
          'Dữ liệu luôn bị xóa sau khi tắt ứng dụng',
        ],
        correctIndex: 0,
        explanation:
            'Nội dung trọng tâm của bài học nhấn mạnh: ${note.keyTakeaway}',
      ),
      QuestionModel(
        id: 'q2',
        questionText:
            'Vòng lặp for trong Python thường được sử dụng để làm gì?',
        options: [
          'Duyệt tuần tự qua các phần tử của chuỗi, list, tuple hoặc range()',
          'Định nghĩa một lớp đối tượng mới',
          'Tạo kết nối trực tiếp tới Firebase Firestore',
          'Biên dịch mã nguồn sang tệp APK',
        ],
        correctIndex: 0,
        explanation:
            'Vòng lặp for duyệt qua từng phần tử của một đối tượng iterable.',
      ),
      QuestionModel(
        id: 'q3',
        questionText: 'Sự khác biệt cốt lõi giữa List và Tuple là gì?',
        options: [
          'List bất biến, Tuple có thể chỉnh sửa',
          'List linh hoạt (mutable), Tuple bất biến (immutable)',
          'Tuple chỉ lưu trữ được kiểu số thực',
          'List không hỗ trợ truy xuất theo chỉ mục',
        ],
        correctIndex: 1,
        explanation:
            'List dùng [] và thay đổi được phần tử; Tuple dùng () và cố định sau khi tạo.',
      ),
      QuestionModel(
        id: 'q4',
        questionText: 'Khi nào vòng lặp while dừng thực thi?',
        options: [
          'Khi biểu thức điều kiện trả về False hoặc gặp lệnh break',
          'Ngay sau lần lặp đầu tiên',
          'Khi gặp lệnh continue',
          'Khi bộ nhớ RAM đầy',
        ],
        correctIndex: 0,
        explanation:
            'while tiếp tục chạy khi điều kiện là True và dừng khi điều kiện là False.',
      ),
      QuestionModel(
        id: 'q5',
        questionText:
            'Độ phức tạp thời gian trung bình của thuật toán tìm kiếm nhị phân là bao nhiêu?',
        options: ['O(n²)', 'O(n)', 'O(log n)', 'O(n!)'],
        correctIndex: 2,
        explanation:
            'Mỗi bước tìm kiếm nhị phân chia đôi không gian tìm kiếm nên độ phức tạp là O(log n).',
      ),
    ];
    return List.generate(count, (i) => base[i % base.length]);
  }

  static List<VocabItem> getAcademicVocab() => [
    VocabItem(
      word: 'Prerequisite',
      phonetic: '/ˌpriːˈrekwɪzɪt/',
      meaning: 'Điều kiện tiên quyết, kiến thức nền tảng bắt buộc',
      example: 'Data structures is a prerequisite for advanced algorithms.',
      options: [
        'Điều kiện tiên quyết',
        'Kết quả cuối cùng',
        'Sự trùng lặp dữ liệu',
        'Giao diện người dùng',
      ],
      correctIndex: 0,
    ),
    VocabItem(
      word: 'Immutable',
      phonetic: '/ɪˈmjuːtəbl/',
      meaning: 'Bất biến, không thể thay đổi trạng thái sau khi khởi tạo',
      example: 'In Python, a tuple is an immutable sequence type.',
      options: [
        'Có thể mở rộng',
        'Bất biến, không thể sửa đổi',
        'Chạy song song đa luồng',
        'Tự động đồng bộ hóa',
      ],
      correctIndex: 1,
    ),
    VocabItem(
      word: 'Heuristic',
      phonetic: '/hjʊˈrɪstɪk/',
      meaning: 'Phương pháp giải quyết vấn đề dựa trên kinh nghiệm thực nghiệm',
      example: 'A* search uses a heuristic function to guide pathfinding.',
      options: [
        'Thuật toán vét cạn',
        'Hàm ước lượng kinh nghiệm',
        'Cơ sở dữ liệu quan hệ',
        'Lỗi tràn bộ nhớ',
      ],
      correctIndex: 1,
    ),
  ];
}
