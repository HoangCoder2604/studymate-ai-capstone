import '../../core/l10n/study_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/providers/study_providers.dart';

// Frame Figma: Tìm kiếm toàn cục
class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  String _kw = '';

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectsProvider);
    final notes = ref.watch(notesProvider);

    final matchedSubjects = subjects
        .where((s) => s.name.toLowerCase().contains(_kw.toLowerCase()))
        .toList();
    final matchedNotes = notes
        .where(
          (n) =>
              n.title.toLowerCase().contains(_kw.toLowerCase()) ||
              n.content.toLowerCase().contains(_kw.toLowerCase()),
        )
        .toList();

    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      appBar: AppBar(title: Text(context.tr("Tìm kiếm toàn cục"))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: context.tr("Tra cứu nhanh"),
            title: context.tr("Bạn đang tìm điều gì?"),
            subtitle: context.tr(
              "Tìm kiếm xuyên suốt môn học, ghi chú và bộ câu hỏi AI.",
            ),
            color: AppTheme.accentBlue,
          ),
          const SizedBox(height: 16),
          TextField(
            autofocus: true,
            onChanged: (v) => setState(() => _kw = v),
            decoration: InputDecoration(
              hintText: context.tr(
                "Nhập từ khóa (vd: Python, vòng lặp, Big-O)...",
              ),
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            context.tr("Môn học ({0})", [matchedSubjects.length]),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...matchedSubjects.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FigmaSectionCard(
                badge: context.tr("Môn học"),
                badgeColor: AppTheme.accentBlue,
                title: s.name,
                subtitle: s.progressText,
                onTap: () => context.push('/subject-detail/${s.id}'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr("Ghi chú ({0})", [matchedNotes.length]),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          ...matchedNotes.map(
            (n) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FigmaSectionCard(
                badge: n.subjectName,
                badgeColor: AppTheme.accentTeal,
                title: n.title,
                subtitle: n.keyTakeaway,
                onTap: () => context.push('/note-detail/${n.id}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Frame Figma: Trung tâm thông báo
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(notificationsProvider);

    return FigmaScaffold(
      orbColor: AppTheme.accentAmber,
      appBar: AppBar(title: Text(context.tr("Trung tâm thông báo"))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FigmaHeroBanner(
            badge: context.tr("Cập nhật học tập"),
            title: context.tr("Bạn đang đi đúng hướng"),
            subtitle: context.tr(
              "Theo dõi nhắc nhở ôn tập và tiến độ đồng bộ dữ liệu.",
            ),
            color: AppTheme.accentAmber,
            textColor: Colors.black,
          ),
          const SizedBox(height: 16),
          ...list.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FigmaSectionCard(
                badge: item.isRead
                    ? context.tr("{0} • Đã đọc", [context.tr(item.badge)])
                    : context.tr(item.badge),
                badgeColor: item.isRead
                    ? AppTheme.textSecondaryOf(context)
                    : AppTheme.accentAmber,
                title: context.tr(item.title),
                subtitle: context.tr(item.subtitle),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: context.tr("Đánh dấu tất cả đã đọc"),
            color: AppTheme.accentAmber,
            textColor: Colors.black,
            onPressed: () =>
                ref.read(notificationsProvider.notifier).markAllRead(),
          ),
        ],
      ),
    );
  }
}
