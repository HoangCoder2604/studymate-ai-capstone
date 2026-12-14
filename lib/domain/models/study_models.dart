enum DifficultyLevel { easy, medium, hard }

extension DifficultyExt on DifficultyLevel {
  String get label {
    switch (this) {
      case DifficultyLevel.easy:
        return 'Dễ';
      case DifficultyLevel.medium:
        return 'Trung bình';
      case DifficultyLevel.hard:
        return 'Khó';
    }
  }
}

class SubjectModel {
  final String id;
  final String name;
  final String description;
  final String progressText;
  final double mastery;

  SubjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.progressText,
    required this.mastery,
  });

  SubjectModel copyWith({
    String? name,
    String? description,
    String? progressText,
    double? mastery,
  }) {
    return SubjectModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      progressText: progressText ?? this.progressText,
      mastery: mastery ?? this.mastery,
    );
  }
}

class NoteModel {
  final String id;
  final String subjectId;
  final String subjectName;
  final String title;
  final String content;
  final String keyTakeaway;
  final DateTime updatedAt;
  final bool isSynced;
  final String? cloudVersion;
  final String? conflictOf;

  NoteModel({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.title,
    required this.content,
    required this.keyTakeaway,
    required this.updatedAt,
    this.isSynced = true,
    this.cloudVersion,
    this.conflictOf,
  });

  NoteModel copyWith({
    String? title,
    String? content,
    String? keyTakeaway,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return NoteModel(
      id: id,
      subjectId: subjectId,
      subjectName: subjectName,
      title: title ?? this.title,
      content: content ?? this.content,
      keyTakeaway: keyTakeaway ?? this.keyTakeaway,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
      cloudVersion: cloudVersion,
      conflictOf: conflictOf,
    );
  }
}

class QuestionModel {
  final String id;
  final String questionText;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  QuestionModel({
    required this.id,
    required this.questionText,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final options = rawOptions is List
        ? rawOptions.map((item) => item.toString()).toList()
        : <String>[];
    final id = json['id']?.toString() ?? '';
    final text = (json['text'] ?? json['questionText'])?.toString() ?? '';
    final explanation = json['explanation']?.toString() ?? '';
    final rawIndex = json['correctIndex'];
    final correctIndex = rawIndex is int
        ? rawIndex
        : int.tryParse(rawIndex?.toString() ?? '') ?? -1;
    if (id.isEmpty ||
        text.isEmpty ||
        options.length < 2 ||
        correctIndex < 0 ||
        correctIndex >= options.length) {
      throw const FormatException('Dữ liệu câu hỏi không hợp lệ.');
    }
    return QuestionModel(
      id: id,
      questionText: text,
      options: options,
      correctIndex: correctIndex,
      explanation: explanation,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': questionText,
    'options': options,
    'correctIndex': correctIndex,
    'explanation': explanation,
  };
}

class AiSummaryResult {
  final String summary;
  final List<String> bulletPoints;

  const AiSummaryResult({
    required this.summary,
    required this.bulletPoints,
  });

  factory AiSummaryResult.fromJson(Map<String, dynamic> json) {
    final summary = json['summary']?.toString().trim() ?? '';
    final rawBullets = json['bullet_points'];
    final bulletPoints = rawBullets is List
        ? rawBullets
            .map((item) => item.toString().trim())
            .where((item) => item.isNotEmpty)
            .toList()
        : <String>[];
    if (summary.isEmpty) {
      throw const FormatException('Dữ liệu tóm tắt từ AI không hợp lệ.');
    }
    return AiSummaryResult(summary: summary, bulletPoints: bulletPoints);
  }
}

sealed class AiQuizStreamEvent {
  const AiQuizStreamEvent();
}

class AiQuizLogEvent extends AiQuizStreamEvent {
  final String message;
  const AiQuizLogEvent(this.message);
}

class AiQuizResultEvent extends AiQuizStreamEvent {
  final List<QuestionModel> questions;
  const AiQuizResultEvent(this.questions);
}

class SavedQuiz {
  final String id;
  final String title;
  final String subjectName;
  final String difficulty;
  final List<QuestionModel> questions;

  SavedQuiz({
    required this.id,
    required this.title,
    required this.subjectName,
    required this.difficulty,
    required this.questions,
  });
}

class QuizResultModel {
  final String id;
  final String quizTitle;
  final String subjectName;
  final String? subjectId;
  final int score;
  final int totalQuestions;
  final int durationSeconds;
  final DateTime completedAt;
  final List<QuestionModel> questions;
  final Map<int, int> userAnswers;

  QuizResultModel({
    required this.id,
    required this.quizTitle,
    required this.subjectName,
    this.subjectId,
    required this.score,
    required this.totalQuestions,
    required this.durationSeconds,
    required this.completedAt,
    required this.questions,
    required this.userAnswers,
  });
}

class FlashcardModel {
  final String id;
  final String deckName;
  final String front;
  final String back;
  final String example;
  final String memoryRating; // Chưa học, Khó, Tốt, Dễ

  FlashcardModel({
    required this.id,
    required this.deckName,
    required this.front,
    required this.back,
    required this.example,
    this.memoryRating = 'Chưa đánh giá',
  });

  FlashcardModel copyWith({String? memoryRating}) {
    return FlashcardModel(
      id: id,
      deckName: deckName,
      front: front,
      back: back,
      example: example,
      memoryRating: memoryRating ?? this.memoryRating,
    );
  }
}

class VocabItem {
  final String word;
  final String phonetic;
  final String meaning;
  final String example;

  VocabItem({
    required this.word,
    required this.phonetic,
    required this.meaning,
    required this.example,
  });

  factory VocabItem.fromJson(Map<String, dynamic> json) => VocabItem(
    word: (json['word'] as String).trim(),
    phonetic: json['phonetic'] as String,
    meaning: (json['meaning'] as String).trim(),
    example: json['example'] as String,
  );
}

class AppNotificationItem {
  final String id;
  final String badge;
  final String title;
  final String subtitle;
  final bool isRead;

  AppNotificationItem({
    required this.id,
    required this.badge,
    required this.title,
    required this.subtitle,
    this.isRead = false,
  });

  AppNotificationItem copyWith({bool? isRead}) => AppNotificationItem(
    id: id,
    badge: badge,
    title: title,
    subtitle: subtitle,
    isRead: isRead ?? this.isRead,
  );
}
