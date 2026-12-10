import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';
import '../../data/sync/firestore_sync.dart';
import '../../data/sync/note_image_sync.dart';
import '../tutorial/tutorial_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final stats = ref.watch(studyStatsProvider);
    final keys = ref.watch(tutorialTargetKeysProvider);
    final sync = ref.watch(firestoreSyncProvider);
    final pendingChanges = sync == null
        ? 0
        : (ref.watch(pendingUploadsProvider).valueOrNull ?? 0);
    final pendingImages = sync == null
        ? 0
        : (ref.watch(pendingNoteImagesProvider).valueOrNull ?? 0);
    final syncState = ref.watch(syncRuntimeStateProvider).valueOrNull;
    final totalPending = pendingChanges + pendingImages;
    final unreadCount =
        ref.watch(notificationsProvider).where((n) => !n.isRead).length;
    final shortName = profile.name.trim().isEmpty
        ? 'bạn'
        : profile.name.trim().split(RegExp(r'\s+')).last;

    return FigmaScaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Column(
            key: keys.headerKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Xin chào, $shortName 👋',
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Mục tiêu: ${profile.goal}',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => context.push('/global-search'),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.cardDark,
                    ),
                    icon: const Icon(Icons.search_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () => context.push('/notifications'),
                        style: IconButton.styleFrom(
                          backgroundColor: AppTheme.cardDark,
                        ),
                        icon: const Icon(
                          Icons.notifications_none_rounded,
                          color: AppTheme.accentAmber,
                        ),
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: AppTheme.accentRose,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _SyncStatusChip(
                hasCloudSync: sync != null,
                isSyncing: syncState?.isSyncing ?? false,
                pendingCount: totalPending,
                hasError: syncState?.lastError != null,
                onTap: sync == null
                    ? null
                    : () {
                        sync.syncNow();
                        ref.read(noteImageSyncProvider)?.syncNow();
                      },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Card tiến độ thực tế từ SQLite/Drift
          Container(
            key: keys.progressCardKey,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderDark),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Điểm trung bình thực tế',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      stats.completedQuizzes == 0
                          ? 'Chưa có điểm'
                          : '${stats.averageScoreOutOf10.toStringAsFixed(1)} / 10',
                      style: const TextStyle(
                        color: AppTheme.primaryPurple,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: stats.accuracyRatio.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppTheme.borderDark,
                    color: AppTheme.primaryPurple,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Đã hoàn thành ${stats.completedQuizzes} bài quiz • Chuỗi ${stats.streakDays} ngày • ${stats.subjectCount} môn, ${stats.noteCount} ghi chú',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Hàng 4 phím tắt công cụ trên Figma
          Row(
            key: keys.quickToolsKey,
            children: [
              _MiniToolTile(
                icon: Icons.auto_awesome,
                label: 'AI Quiz',
                color: AppTheme.primaryPurple,
                onTap: () => context.push('/ai-generator'),
              ),
              const SizedBox(width: 10),
              _MiniToolTile(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'AI Tutor',
                color: AppTheme.accentTeal,
                onTap: () => context.push('/ai-chat'),
              ),
              const SizedBox(width: 10),
              _MiniToolTile(
                icon: Icons.timer_outlined,
                label: 'Tập trung',
                color: AppTheme.accentBlue,
                onTap: () => context.push('/pomodoro'),
              ),
              const SizedBox(width: 10),
              _MiniToolTile(
                icon: Icons.translate_rounded,
                label: 'Từ vựng',
                color: AppTheme.accentAmber,
                onTap: () => context.push('/vocab'),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Column(
            key: keys.quickActionsKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Hành động nhanh',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              FigmaSectionCard(
                badge: 'AI Studio',
                title: 'Tạo câu hỏi AI từ ghi chú',
                subtitle: 'Chọn ghi chú, tùy chỉnh 5–10 câu, độ khó & streaming',
                trailing: const Icon(
                  Icons.auto_awesome,
                  color: AppTheme.primaryPurple,
                ),
                onTap: () => context.push('/ai-generator'),
              ),
              const SizedBox(height: 10),
              FigmaSectionCard(
                badge: 'Kế hoạch & Lịch tuần',
                badgeColor: AppTheme.accentTeal,
                title: 'Nhiệm vụ hôm nay & Lịch học tuần',
                subtitle: 'Quản lý mục tiêu học tập và tiến độ từng ngày',
                trailing: const Icon(
                  Icons.calendar_today_rounded,
                  color: AppTheme.accentTeal,
                ),
                onTap: () => context.push('/tasks'),
              ),
              const SizedBox(height: 10),
              FigmaSectionCard(
                badge: 'Ôn tập chủ động',
                badgeColor: AppTheme.accentBlue,
                title: 'Bộ thẻ Flashcard & AI Study Summary',
                subtitle: 'Lật thẻ ghi nhớ 3D và tóm tắt nhanh chương học',
                trailing: const Icon(
                  Icons.style_rounded,
                  color: AppTheme.accentBlue,
                ),
                onTap: () => context.push('/flashcards'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FigmaPrimaryButton(
            label: 'Tạo bài trắc nghiệm AI',
            icon: Icons.bolt_rounded,
            onPressed: () => context.push('/ai-generator'),
          ),
        ],
      ),
    );
  }
}

class _SyncStatusChip extends StatelessWidget {
  const _SyncStatusChip({
    required this.hasCloudSync,
    required this.isSyncing,
    required this.pendingCount,
    required this.hasError,
    required this.onTap,
  });

  final bool hasCloudSync;
  final bool isSyncing;
  final int pendingCount;
  final bool hasError;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color, String label) = !hasCloudSync
        ? (
            Icons.offline_pin_outlined,
            AppTheme.accentTeal,
            'Chế độ lưu ngoại tuyến trên thiết bị',
          )
        : isSyncing
        ? (
            Icons.sync_rounded,
            AppTheme.accentBlue,
            'Đang đồng bộ dữ liệu Firestore…',
          )
        : pendingCount > 0
        ? (
            Icons.cloud_upload_outlined,
            AppTheme.accentAmber,
            '$pendingCount mục đang chờ đồng bộ • Chạm để thử lại',
          )
        : hasError
        ? (
            Icons.cloud_off_rounded,
            AppTheme.accentAmber,
            'Đang ngoại tuyến • Dữ liệu được lưu an toàn trên máy',
          )
        : (
            Icons.cloud_done_outlined,
            AppTheme.accentTeal,
            'Đã đồng bộ Firestore • Sẵn sàng học offline',
          );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniToolTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MiniToolTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.borderDark),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
