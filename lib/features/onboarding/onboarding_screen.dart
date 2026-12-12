import '../../core/l10n/study_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                StudyMateLogo(size: 42, showText: false),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'StudyMate AI',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      context.tr("Người bạn đồng hành học tập thông minh"),
                      style: TextStyle(
                        color: AppTheme.textSecondaryOf(context),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            FigmaSectionCard(
              badge: context.tr("Tính năng 01"),
              title: context.tr("Học tập hiệu quả"),
              subtitle: context.tr(
                "Tổ chức ghi chú theo từng môn học khoa học, dễ dàng tra cứu mọi lúc.",
              ),
            ),
            const SizedBox(height: 12),
            FigmaSectionCard(
              badge: context.tr("Tính năng 02"),
              badgeColor: AppTheme.accentTeal,
              title: context.tr("AI tạo câu hỏi"),
              subtitle: context.tr(
                "Biến nội dung bài giảng thành bộ câu hỏi trắc nghiệm và flashcard trong vài giây.",
              ),
            ),
            const SizedBox(height: 12),
            FigmaSectionCard(
              badge: context.tr("Tính năng 03"),
              badgeColor: AppTheme.accentAmber,
              title: context.tr("Hoạt động ngoại tuyến"),
              subtitle: context.tr(
                "Xem ghi chú, ôn flashcard và làm bài quiz ngay cả khi không có Internet.",
              ),
            ),
            const Spacer(),
            FigmaPrimaryButton(
              label: context.tr("Bắt đầu học ngay"),
              onPressed: () => context.push('/onboarding-goals'),
            ),
            const SizedBox(height: 12),
            FigmaPrimaryButton(
              label: context.tr("Đã có tài khoản"),
              color: AppTheme.cardOf(context),
              onPressed: () => context.go('/login'),
            ),
          ],
        ),
      ),
    );
  }
}

// Frame Figma: Chọn mục tiêu học tập
class OnboardingGoalsScreen extends ConsumerStatefulWidget {
  const OnboardingGoalsScreen({super.key});

  @override
  ConsumerState<OnboardingGoalsScreen> createState() =>
      _OnboardingGoalsScreenState();
}

class _OnboardingGoalsScreenState extends ConsumerState<OnboardingGoalsScreen> {
  late String _selectedGoal = ref.read(userProfileProvider).goal;
  bool _savingGoal = false;

  final _goals = const [
    {
      'title': 'Ôn thi & Nâng cao GPA',
      'sub': 'Tạo bộ câu hỏi trắc nghiệm sát đề cương môn học',
    },
    {
      'title': 'Ghi nhớ kiến thức dài hạn',
      'sub': 'Luyện tập Flashcard lặp lại ngắt quãng mỗi ngày',
    },
    {
      'title': 'Tóm tắt tài liệu nhanh',
      'sub': 'Dùng AI trích xuất ý chính từ bài giảng dài',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      appBar: AppBar(title: Text(context.tr("Chọn mục tiêu học tập"))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            FigmaHeroBanner(
              badge: context.tr("Bước 1 / 2"),
              title: context.tr("Học theo cách của riêng bạn"),
              subtitle: context.tr(
                "StudyMate AI sẽ cá nhân hóa lộ trình ôn tập phù hợp với mục tiêu của bạn.",
              ),
            ),
            const SizedBox(height: 18),
            ..._goals.map((g) {
              final selected = _selectedGoal == g['title'];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FigmaSectionCard(
                  badge: selected
                      ? context.tr("Đang chọn")
                      : context.tr("Mục tiêu"),
                  badgeColor: selected
                      ? AppTheme.primaryPurple
                      : AppTheme.textSecondaryOf(context),
                  title: context.tr(g['title']!),
                  subtitle: context.tr(g['sub']!),
                  borderColor: selected
                      ? AppTheme.primaryPurple
                      : AppTheme.borderOf(context),
                  trailing: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selected
                        ? AppTheme.primaryPurple
                        : AppTheme.textSecondaryOf(context),
                  ),
                  onTap: () => setState(() => _selectedGoal = g['title']!),
                ),
              );
            }),
            const Spacer(),
            FigmaPrimaryButton(
              label: context.tr("Tiếp tục"),
              onPressed: _savingGoal
                  ? null
                  : () async {
                      setState(() => _savingGoal = true);
                      try {
                        await ref
                            .read(userProfileProvider.notifier)
                            .updateProfile(goal: _selectedGoal);
                        if (context.mounted) {
                          context.push('/onboarding-interests');
                        }
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.tr("Không lưu được mục tiêu học tập."),
                              ),
                            ),
                          );
                        }
                      } finally {
                        if (mounted) setState(() => _savingGoal = false);
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
}

// Frame Figma: Chọn lĩnh vực quan tâm
class OnboardingInterestsScreen extends ConsumerStatefulWidget {
  const OnboardingInterestsScreen({super.key});

  @override
  ConsumerState<OnboardingInterestsScreen> createState() =>
      _OnboardingInterestsScreenState();
}

class _OnboardingInterestsScreenState
    extends ConsumerState<OnboardingInterestsScreen> {
  final Set<String> _selected = {'Công nghệ & Lập trình', 'Toán & Khoa học'};

  final _topics = const [
    {
      'title': 'Công nghệ & Lập trình',
      'sub': 'Python, Flutter, AI, Cơ sở dữ liệu',
    },
    {'title': 'Toán & Khoa học', 'sub': 'Giải tích, Đại số, Xác suất thống kê'},
    {
      'title': 'Ngoại ngữ & Kỹ năng',
      'sub': 'Tiếng Anh học thuật, IELTS, TOEIC',
    },
    {
      'title': 'Kinh doanh & Quản trị',
      'sub': 'Kinh tế vi mô, Marketing, Quản lý dự án',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      orbColor: AppTheme.accentTeal,
      appBar: AppBar(title: Text(context.tr("Chọn lĩnh vực quan tâm"))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            FigmaHeroBanner(
              badge: context.tr("Bước 2 / 2"),
              title: context.tr("Chọn lĩnh vực yêu thích"),
              subtitle: context.tr(
                "Chọn ít nhất 1 lĩnh vực để khởi tạo kho học liệu mẫu.",
              ),
              color: AppTheme.accentTeal,
              textColor: Colors.black,
            ),
            const SizedBox(height: 18),
            ..._topics.map((t) {
              final title = t['title']!;
              final active = _selected.contains(title);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FigmaSectionCard(
                  badge: active
                      ? context.tr("Đã chọn")
                      : context.tr("Lĩnh vực"),
                  badgeColor: active
                      ? AppTheme.accentTeal
                      : AppTheme.textSecondaryOf(context),
                  title: context.tr(title),
                  subtitle: context.tr(t['sub']!),
                  borderColor: active
                      ? AppTheme.accentTeal
                      : AppTheme.borderOf(context),
                  trailing: Icon(
                    active ? Icons.check_circle : Icons.circle_outlined,
                    color: active
                        ? AppTheme.accentTeal
                        : AppTheme.textSecondaryOf(context),
                  ),
                  onTap: () {
                    setState(() {
                      if (active && _selected.length > 1) {
                        _selected.remove(title);
                      } else {
                        _selected.add(title);
                      }
                    });
                  },
                ),
              );
            }),
            const Spacer(),
            FigmaPrimaryButton(
              label: context.tr("Hoàn tất thiết lập"),
              color: AppTheme.accentTeal,
              textColor: Colors.black,
              onPressed: () async {
                await ref
                    .read(userProfileProvider.notifier)
                    .updateProfile(interests: _selected.toList());
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}
