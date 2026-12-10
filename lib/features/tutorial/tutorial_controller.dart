import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_theme.dart';
import '../../data/auth/firebase_auth_providers.dart';
import '../../data/providers/study_providers.dart';

class TutorialTargetKeys {
  final headerKey = GlobalKey(debugLabel: 'tutorial_header');
  final progressCardKey = GlobalKey(debugLabel: 'tutorial_progress');
  final quickToolsKey = GlobalKey(debugLabel: 'tutorial_quick_tools');
  final quickActionsKey = GlobalKey(debugLabel: 'tutorial_quick_actions');
  final navSubjectsKey = GlobalKey(debugLabel: 'tutorial_nav_subjects');
  final navHistoryKey = GlobalKey(debugLabel: 'tutorial_nav_history');
  final navProfileKey = GlobalKey(debugLabel: 'tutorial_nav_profile');
}

class TutorialStepItem {
  const TutorialStepItem({
    required this.id,
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    this.targetKey,
    this.primaryActionLabel,
  });

  final String id;
  final String badge;
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final GlobalKey? targetKey;
  final String? primaryActionLabel;
}

class TutorialState {
  const TutorialState({
    required this.isActive,
    required this.stepIndex,
    required this.hasCompleted,
  });

  final bool isActive;
  final int stepIndex;
  final bool hasCompleted;

  TutorialState copyWith({
    bool? isActive,
    int? stepIndex,
    bool? hasCompleted,
  }) {
    return TutorialState(
      isActive: isActive ?? this.isActive,
      stepIndex: stepIndex ?? this.stepIndex,
      hasCompleted: hasCompleted ?? this.hasCompleted,
    );
  }
}

final tutorialTargetKeysProvider = Provider<TutorialTargetKeys>((ref) {
  return TutorialTargetKeys();
});

final tutorialStepsProvider = Provider<List<TutorialStepItem>>((ref) {
  final keys = ref.watch(tutorialTargetKeysProvider);
  return [
    const TutorialStepItem(
      id: 'welcome',
      badge: 'Chào mừng người mới',
      title: 'Khám phá StudyMate AI trong 30 giây',
      description:
          'Trước khi bắt đầu học, hãy cùng điểm qua các khu vực chính của ứng dụng: quản lý môn học ngoại tuyến, tạo quiz AI, thẻ ghi nhớ và đồng bộ đám mây.',
      icon: Icons.auto_awesome_rounded,
      accentColor: AppTheme.primaryPurple,
      primaryActionLabel: 'Bắt đầu hướng dẫn',
    ),
    TutorialStepItem(
      id: 'header',
      badge: 'Tổng quan & Offline-First',
      title: 'Trạng thái học tập & đồng bộ',
      description:
          'Tại đây bạn có thể tìm kiếm toàn cục, xem thông báo và theo dõi trạng thái đồng bộ dữ liệu lên Firestore. Mọi ghi chú vẫn hoạt động bình thường ngay cả khi mất mạng.',
      icon: Icons.cloud_done_rounded,
      accentColor: AppTheme.accentTeal,
      targetKey: keys.headerKey,
    ),
    TutorialStepItem(
      id: 'progress',
      badge: 'Thống kê thực tế',
      title: 'Điểm trung bình & chuỗi ngày học',
      description:
          'Thẻ tiến độ tự động tổng hợp điểm trung bình, số bài quiz đã hoàn thành và chuỗi ngày học (streak) từ dữ liệu lưu trong SQLite trên thiết bị của bạn.',
      icon: Icons.insights_rounded,
      accentColor: AppTheme.primaryPurple,
      targetKey: keys.progressCardKey,
    ),
    TutorialStepItem(
      id: 'quick_tools',
      badge: 'Công cụ AI & Tập trung',
      title: '4 công cụ học tập nhanh',
      description:
          'Mở nhanh AI Quiz để tạo đề từ ghi chú, hỏi bài với AI Tutor, bật đồng hồ Pomodoro tập trung hoặc luyện từ vựng học thuật.',
      icon: Icons.bolt_rounded,
      accentColor: AppTheme.accentAmber,
      targetKey: keys.quickToolsKey,
    ),
    TutorialStepItem(
      id: 'quick_actions',
      badge: 'Lộ trình mỗi ngày',
      title: 'Hành động nhanh & Flashcard 3D',
      description:
          'Truy cập AI Studio, quản lý nhiệm vụ học tập hằng ngày và ôn tập bộ thẻ Flashcard lật 3D theo phương pháp lặp lại ngắt quãng.',
      icon: Icons.style_rounded,
      accentColor: AppTheme.accentBlue,
      targetKey: keys.quickActionsKey,
    ),
    TutorialStepItem(
      id: 'nav_subjects',
      badge: 'Tab Môn học',
      title: 'Quản lý môn học, ghi chú & ảnh',
      description:
          'Tạo môn học, viết ghi chú, đính kèm ảnh ngay cả khi offline. Khi có sửa đổi trùng từ hai thiết bị, bạn có thể so sánh và gộp bản xung đột an toàn.',
      icon: Icons.folder_rounded,
      accentColor: AppTheme.accentBlue,
      targetKey: keys.navSubjectsKey,
    ),
    TutorialStepItem(
      id: 'nav_history',
      badge: 'Tab Lịch sử',
      title: 'Kho đề đã lưu & phân tích môn',
      description:
          'Mở lại các bộ câu hỏi đã lưu để làm bài offline, xem lại lịch sử kết quả chi tiết và theo dõi % hoàn thành của từng môn học.',
      icon: Icons.bar_chart_rounded,
      accentColor: AppTheme.accentTeal,
      targetKey: keys.navHistoryKey,
    ),
    TutorialStepItem(
      id: 'nav_profile',
      badge: 'Tab Cá nhân',
      title: 'Hồ sơ, đồng bộ & cài đặt',
      description:
          'Cập nhật tên, mục tiêu học tập, bấm đồng bộ thủ công lên Firestore, chỉnh ngôn ngữ/nhắc học và xem lại hướng dẫn này bất cứ lúc nào.',
      icon: Icons.person_rounded,
      accentColor: AppTheme.primaryPurple,
      targetKey: keys.navProfileKey,
      primaryActionLabel: 'Bắt đầu sử dụng app',
    ),
  ];
});

class TutorialController extends StateNotifier<TutorialState> {
  TutorialController(
    this._preferences,
    this._storageKey,
    this._totalSteps,
  ) : super(_initialState(_preferences, _storageKey));

  final SharedPreferences? _preferences;
  final String _storageKey;
  final int _totalSteps;

  static TutorialState _initialState(
    SharedPreferences? preferences,
    String storageKey,
  ) {
    if (preferences == null) {
      return const TutorialState(
        isActive: false,
        stepIndex: 0,
        hasCompleted: true,
      );
    }
    final completed = preferences.getBool(storageKey) ?? false;
    return TutorialState(
      isActive: !completed,
      stepIndex: 0,
      hasCompleted: completed,
    );
  }

  void nextStep() {
    if (!state.isActive) return;
    if (state.stepIndex + 1 >= _totalSteps) {
      complete();
      return;
    }
    state = state.copyWith(stepIndex: state.stepIndex + 1);
  }

  void previousStep() {
    if (!state.isActive || state.stepIndex <= 0) return;
    state = state.copyWith(stepIndex: state.stepIndex - 1);
  }

  Future<void> skip() => complete();

  Future<void> complete() async {
    await _preferences?.setBool(_storageKey, true);
    if (mounted) {
      state = state.copyWith(
        isActive: false,
        stepIndex: 0,
        hasCompleted: true,
      );
    }
  }

  void restart() {
    state = state.copyWith(isActive: true, stepIndex: 0);
  }
}

final tutorialControllerProvider =
    StateNotifierProvider<TutorialController, TutorialState>((ref) {
      final preferences = ref.watch(studyPreferencesProvider);
      final uid = ref.watch(accountUidProvider);
      final totalSteps = ref.watch(tutorialStepsProvider).length;
      final storageKey = 'study.tutorialCompleted.${uid ?? 'local'}';
      return TutorialController(preferences, storageKey, totalSteps);
    });
