import '../../core/l10n/study_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/auth/firebase_auth_providers.dart';
import '../../data/providers/study_providers.dart';
import '../../data/sync/firestore_sync.dart';
import '../../data/sync/note_image_sync.dart';
import '../tutorial/tutorial_controller.dart';

// Frames Figma: Hồ sơ cá nhân, Chỉnh sửa hồ sơ, Cài đặt & Giao diện/Ngôn ngữ
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _savePreference(
    BuildContext context,
    Future<void> Function() save,
  ) async {
    try {
      await save();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr("Không lưu được cài đặt. Hãy thử lại.")),
        ),
      );
    }
  }

  void _showEditProfileSheet(BuildContext context, UserProfileState profile) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.cardDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditProfileSheet(profile: profile),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final leaveAccount = ref.watch(leaveAccountProvider);
    final sync = ref.watch(firestoreSyncProvider);
    final imageSync = ref.watch(noteImageSyncProvider);
    final pending = sync == null
        ? null
        : ref.watch(pendingUploadsProvider).valueOrNull;
    final pendingImages = sync == null
        ? 0
        : (ref.watch(pendingNoteImagesProvider).valueOrNull ?? 0);
    final syncState = ref.watch(syncRuntimeStateProvider).valueOrNull;

    String syncSubtitle() {
      if (sync == null) return context.tr("Dữ liệu cục bộ trên thiết bị.");
      if (syncState?.isSyncing == true) {
        return context.tr("Đang đồng bộ dữ liệu với Firestore…");
      }
      final parts = <String>[];
      if (pending == null) {
        parts.add(context.tr("Đang kiểm tra hàng đợi đồng bộ…"));
      } else if (pending == 0 && pendingImages == 0) {
        parts.add(context.tr("Đã đồng bộ toàn bộ thay đổi của tài khoản này."));
      } else {
        if (pending > 0)
          parts.add(context.tr("{0} thay đổi chờ gửi Firestore", [pending]));
        if (pendingImages > 0)
          parts.add(context.tr("{0} ảnh chờ tải lên", [pendingImages]));
      }
      final last = syncState?.lastSyncedAt;
      if (last != null) {
        final hh = last.hour.toString().padLeft(2, '0');
        final mm = last.minute.toString().padLeft(2, '0');
        parts.add(context.tr("Lần cuối: {0}:{1}", [hh, mm]));
      }
      return parts.join(' • ');
    }

    return FigmaScaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            context.tr("Hồ sơ cá nhân"),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          FigmaSectionCard(
            badge: context.tr("Tài khoản sinh viên"),
            title: profile.name,
            subtitle: context.tr("{0} • Mục tiêu: {1}", [
              profile.email,
              profile.goal,
            ]),
            trailing: IconButton(
              tooltip: context.tr("Chỉnh sửa hồ sơ"),
              icon: const Icon(
                Icons.edit_outlined,
                color: AppTheme.primaryPurple,
              ),
              onPressed: () => _showEditProfileSheet(context, profile),
            ),
          ),
          const SizedBox(height: 12),
          FigmaSectionCard(
            badge: sync == null
                ? context.tr("Lưu trên thiết bị")
                : context.tr("Đồng bộ Firestore"),
            badgeColor: AppTheme.accentTeal,
            title: context.tr("Dữ liệu học tập ngoại tuyến"),
            subtitle: syncSubtitle(),
            trailing: sync == null
                ? null
                : IconButton(
                    tooltip: context.tr("Đồng bộ ngay"),
                    icon: Icon(
                      syncState?.isSyncing == true
                          ? Icons.hourglass_top_rounded
                          : Icons.sync_rounded,
                      color: AppTheme.accentTeal,
                    ),
                    onPressed: syncState?.isSyncing == true
                        ? null
                        : () {
                            sync.syncNow();
                            imageSync?.syncNow();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  context.tr(
                                    "Đang đồng bộ dữ liệu lên đám mây…",
                                  ),
                                ),
                              ),
                            );
                          },
                  ),
          ),
          const SizedBox(height: 12),
          FigmaSectionCard(
            badge: context.tr("Hướng dẫn người mới"),
            badgeColor: AppTheme.primaryPurple,
            title: context.tr("Xem lại hướng dẫn sử dụng"),
            subtitle: context.tr(
              "Mở lại phần highlight giới thiệu từng tính năng của StudyMate AI",
            ),
            trailing: const Icon(
              Icons.help_outline_rounded,
              color: AppTheme.primaryPurple,
            ),
            onTap: () {
              ref.read(tutorialControllerProvider.notifier).restart();
              context.go('/home');
            },
          ),
          const SizedBox(height: 20),
          Text(
            context.tr("Giao diện & Ngôn ngữ"),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderDark),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr("Ngôn ngữ ứng dụng"),
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 10),
                Row(
                  children: ['Tiếng Việt', 'English'].map((lang) {
                    final active = profile.language == lang;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Center(child: Text(lang)),
                          selected: active,
                          selectedColor: AppTheme.primaryPurple,
                          backgroundColor: AppTheme.bgDark,
                          onSelected: (selected) {
                            if (selected) {
                              _savePreference(
                                context,
                                () => ref
                                    .read(userProfileProvider.notifier)
                                    .setLanguage(lang),
                              );
                            }
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Divider(height: 24, color: AppTheme.borderDark),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      context.tr("Nhắc nhở học tập hằng ngày"),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      context.tr("Thông báo lúc 20:00 mỗi tối"),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    value: profile.dailyReminder,
                    activeThumbColor: AppTheme.accentTeal,
                    onChanged: (v) => _savePreference(
                      context,
                      () => ref
                          .read(userProfileProvider.notifier)
                          .toggleReminder(v),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FigmaPrimaryButton(
            label: context.tr("Đăng xuất"),
            color: AppTheme.cardDark,
            onPressed: () async {
              if (leaveAccount == null) {
                context.go('/login');
                return;
              }
              try {
                await leaveAccount();
              } catch (_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      context.tr("Không đăng xuất được. Hãy thử lại."),
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet({required this.profile});

  final UserProfileState profile;

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _goal = TextEditingController(text: widget.profile.goal);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _goal.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final name = _name.text.trim();
    final goal = _goal.text.trim();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(userProfileProvider.notifier)
          .updateProfile(name: name, goal: goal);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = context.tr("Không lưu được hồ sơ. Hãy thử lại.");
      });
      return;
    }
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr("Chỉnh sửa hồ sơ"),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: context.tr("Họ và tên")),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _goal,
            decoration: InputDecoration(
              labelText: context.tr("Mục tiêu học tập"),
            ),
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: AppTheme.accentRose)),
          const SizedBox(height: 16),
          FigmaPrimaryButton(
            label: _saving
                ? context.tr("Đang lưu hồ sơ…")
                : context.tr("Lưu thay đổi"),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
