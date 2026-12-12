import '../l10n/study_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers/study_providers.dart';
import '../../features/ai_generator/ai_generator_screen.dart';
import '../../features/ai_tools/ai_tools_screens.dart';
import '../../features/auth/auth_screen.dart';
import '../../features/flashcard/flashcard_screens.dart';
import '../../features/focus/focus_screens.dart';
import '../../features/history/history_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/search_and_notifications.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/quiz/quiz_screens.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/subjects/notes_screens.dart';
import '../../features/subjects/note_conflict_screen.dart';
import '../../features/subjects/subjects_screen.dart';
import '../../features/tutorial/tutorial_controller.dart';
import '../../features/tutorial/tutorial_overlay.dart';
import '../theme/app_theme.dart';

final appRouter = createAppRouter();

GoRouter createAppRouter({
  String initialLocation = '/splash',
  bool authOnly = false,
}) => GoRouter(
  initialLocation: initialLocation,
  overridePlatformDefaultLocation: authOnly,
  redirect: (_, state) {
    if (!authOnly) return null;
    const publicRoutes = {'/login', '/forgot-password'};
    return publicRoutes.contains(state.uri.path) ? null : '/login';
  },
  errorBuilder: (context, state) => Scaffold(
    backgroundColor: AppTheme.bgOf(context),
    body: Center(
      child: ElevatedButton(
        onPressed: () => context.go('/home'),
        child: Text(context.tr('Quay về Trang chủ')),
      ),
    ),
  ),
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
    GoRoute(
      path: '/onboarding-goals',
      builder: (_, __) => const OnboardingGoalsScreen(),
    ),
    GoRoute(
      path: '/onboarding-interests',
      builder: (_, __) => const OnboardingInterestsScreen(),
    ),
    GoRoute(path: '/login', builder: (_, __) => const AuthScreen()),
    GoRoute(
      path: '/forgot-password',
      builder: (_, __) => const AuthScreen(resetPassword: true),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        GoRoute(path: '/subjects', builder: (_, __) => const SubjectsScreen()),
        GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
        GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      ],
    ),
    GoRoute(
      path: '/global-search',
      builder: (_, __) => const GlobalSearchScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (_, __) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/subject-detail/:id',
      builder: (_, state) {
        final id = state.pathParameters['id']!;
        return Consumer(
          builder: (context, ref, _) {
            final subjects = ref.watch(subjectsProvider);
            final subject = subjects.where((s) => s.id == id).firstOrNull;
            if (subject == null) {
              return const _NotFoundFallback(message: 'Không tìm thấy môn học');
            }
            return SubjectDetailScreen(subject: subject);
          },
        );
      },
    ),
    GoRoute(
      path: '/notes-library',
      builder: (_, __) => const NotesLibraryScreen(),
    ),
    GoRoute(
      path: '/note-detail/:id',
      builder: (_, state) {
        final id = state.pathParameters['id']!;
        return Consumer(
          builder: (context, ref, _) {
            final notes = ref.watch(notesProvider);
            final note = notes.where((n) => n.id == id).firstOrNull;
            if (note == null) {
              return const _NotFoundFallback(message: 'Không tìm thấy ghi chú');
            }
            return NoteDetailScreen(note: note);
          },
        );
      },
    ),
    GoRoute(
      path: '/note-conflict/:originalId/:copyId',
      builder: (_, state) => NoteConflictScreen(
        originalId: state.pathParameters['originalId']!,
        copyId: state.pathParameters['copyId']!,
      ),
    ),
    GoRoute(
      path: '/note-editor',
      builder: (_, state) {
        final subjectId = state.uri.queryParameters['subjectId'];
        final noteId = state.uri.queryParameters['noteId'];
        return Consumer(
          builder: (context, ref, _) {
            final subject = subjectId == null
                ? null
                : ref
                      .watch(subjectsProvider)
                      .where((s) => s.id == subjectId)
                      .firstOrNull;
            final existingNote = noteId == null
                ? null
                : ref
                      .watch(notesProvider)
                      .where((n) => n.id == noteId)
                      .firstOrNull;
            if (noteId != null && existingNote == null) {
              return const _NotFoundFallback(message: 'Không tìm thấy ghi chú');
            }
            return NoteEditorScreen(
              subject: subject,
              existingNote: existingNote,
            );
          },
        );
      },
    ),
    GoRoute(
      path: '/ai-generator',
      builder: (_, state) {
        final noteId = state.uri.queryParameters['noteId'];
        return Consumer(
          builder: (context, ref, _) {
            final initialNote = noteId == null
                ? null
                : ref
                      .watch(notesProvider)
                      .where((n) => n.id == noteId)
                      .firstOrNull;
            return AiGeneratorScreen(initialNote: initialNote);
          },
        );
      },
    ),
    GoRoute(
      path: '/quiz-intro/:id',
      builder: (_, state) => Consumer(
        builder: (_, ref, __) => _localQuizPage(
          ref.watch(savedQuizProvider(state.pathParameters['id']!)),
          'Không tìm thấy bộ câu hỏi',
          (quiz) => QuizIntroScreen(session: quiz),
        ),
      ),
    ),
    GoRoute(
      path: '/quiz/:id',
      builder: (_, state) => Consumer(
        builder: (_, ref, __) => _localQuizPage(
          ref.watch(savedQuizProvider(state.pathParameters['id']!)),
          'Không tìm thấy bộ câu hỏi',
          (quiz) => QuizScreen(key: ValueKey(quiz.id), quiz: quiz),
        ),
      ),
    ),
    GoRoute(
      path: '/quiz-result/:id',
      builder: (_, state) => Consumer(
        builder: (_, ref, __) => _localQuizPage(
          ref.watch(quizAttemptProvider(state.pathParameters['id']!)),
          'Không tìm thấy kết quả bài làm',
          (result) => QuizResultScreen(result: result),
        ),
      ),
    ),
    GoRoute(
      path: '/flashcards',
      builder: (_, state) => FlashcardDeckScreen(
        deckFilter: state.uri.queryParameters['deck'],
      ),
    ),
    GoRoute(
      path: '/flashcard-study',
      builder: (_, state) {
        return FlashcardStudyScreen(
          cardId: state.uri.queryParameters['id'],
          deckFilter: state.uri.queryParameters['deck'],
        );
      },
    ),
    GoRoute(
      path: '/flashcard-create',
      builder: (_, __) => const FlashcardCreateScreen(),
    ),
    GoRoute(path: '/vocab', builder: (_, __) => const AcademicVocabScreen()),
    GoRoute(path: '/ai-chat', builder: (_, __) => const AiTutorChatScreen()),
    GoRoute(
      path: '/ai-answer-detail',
      builder: (_, state) {
        final answer = state.extra;
        return answer is AiTutorAnswer
            ? AiAnswerDetailScreen(answer: answer)
            : const _NotFoundFallback(
                message: 'Chưa có câu trả lời của Gia sư AI.',
              );
      },
    ),
    GoRoute(path: '/ai-summary', builder: (_, __) => const AiSummaryScreen()),
    GoRoute(path: '/pomodoro', builder: (_, __) => const PomodoroScreen()),
    GoRoute(
      path: '/tasks',
      builder: (_, __) => const StudyTasksAndScheduleScreen(),
    ),
  ],
);

Widget _localQuizPage<T>(
  AsyncValue<T?> value,
  String missingMessage,
  Widget Function(T) buildPage,
) {
  return value.when(
    data: (data) => data == null
        ? _NotFoundFallback(message: missingMessage)
        : buildPage(data),
    loading: () =>
        const Scaffold(body: Center(child: CircularProgressIndicator())),
    error: (_, __) => const _NotFoundFallback(
      message: 'Không đọc được dữ liệu bài kiểm tra.',
    ),
  );
}

class _NotFoundFallback extends StatelessWidget {
  final String message;
  const _NotFoundFallback({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgOf(context),
      appBar: AppBar(title: Text(context.tr("Thông báo"))),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.tr(message), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/home'),
                child: Text(context.tr("Về Trang chủ")),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _index(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    if (loc.startsWith('/subjects')) return 1;
    if (loc.startsWith('/history')) return 2;
    if (loc.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keys = ref.watch(tutorialTargetKeysProvider);
    final selectedIndex = _index(context);
    final tutorialActive = ref.watch(
      tutorialControllerProvider.select((state) => state.isActive),
    );

    return Stack(
      children: [
        Scaffold(
          body: child,
          bottomNavigationBar: NavigationBar(
            backgroundColor: AppTheme.cardOf(context),
            indicatorColor: AppTheme.primaryPurple.withValues(alpha: 0.22),
            selectedIndex: selectedIndex,
            onDestinationSelected: (i) {
              if (i == 0) context.go('/home');
              if (i == 1) context.go('/subjects');
              if (i == 2) context.go('/history');
              if (i == 3) context.go('/profile');
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: context.tr("Trang chủ"),
              ),
              NavigationDestination(
                icon: KeyedSubtree(
                  key: keys.navSubjectsKey,
                  child: const Icon(Icons.folder_outlined),
                ),
                selectedIcon: const Icon(Icons.folder_rounded),
                label: context.tr("Môn học"),
              ),
              NavigationDestination(
                icon: KeyedSubtree(
                  key: keys.navHistoryKey,
                  child: const Icon(Icons.bar_chart_outlined),
                ),
                selectedIcon: const Icon(Icons.bar_chart_rounded),
                label: context.tr("Lịch sử"),
              ),
              NavigationDestination(
                icon: KeyedSubtree(
                  key: keys.navProfileKey,
                  child: const Icon(Icons.person_outline),
                ),
                selectedIcon: const Icon(Icons.person_rounded),
                label: context.tr("Cá nhân"),
              ),
            ],
          ),
        ),
        if (tutorialActive && selectedIndex == 0)
          const SpotlightTutorialOverlay(),
      ],
    );
  }
}
