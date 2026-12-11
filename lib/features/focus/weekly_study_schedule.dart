import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/study_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';
import '../../data/local/study_database.dart';
import '../../data/repositories/study_repository.dart';

const _weekdayLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

final _weeklyStudyScheduleProvider =
    StreamProvider.autoDispose<List<LocalStudySession>>(
      (ref) => ref.watch(studyRepositoryProvider).watchStudySchedule(),
    );

TimeOfDay _timeAt(int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

int _minutesAt(TimeOfDay time) => time.hour * 60 + time.minute;

class WeeklyStudySchedule extends ConsumerWidget {
  const WeeklyStudySchedule({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(_weeklyStudyScheduleProvider);
    final repository = ref.watch(studyRepositoryProvider);

    void openEditor([LocalStudySession? session]) {
      showDialog<void>(
        context: context,
        builder: (_) =>
            _StudySessionDialog(repository: repository, session: session),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('Lịch học tuần này'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: openEditor,
          icon: const Icon(Icons.event_available_outlined),
          label: Text(context.tr('Thêm buổi học')),
        ),
        const SizedBox(height: 10),
        schedule.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Column(
            children: [
              Text(context.tr('Không mở được lịch học.')),
              TextButton(
                onPressed: () => ref.invalidate(_weeklyStudyScheduleProvider),
                child: Text(context.tr('Thử lại')),
              ),
            ],
          ),
          data: (sessions) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (sessions.isEmpty)
                Text(context.tr('Chưa có buổi học trong lịch tuần.')),
              for (final session in sessions)
                Padding(
                  key: ValueKey(session.id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FigmaSectionCard(
                    badge: [
                      for (var day = 0; day < _weekdayLabels.length; day++)
                        if ((session.weekdayMask & (1 << day)) != 0)
                          context.tr(_weekdayLabels[day]),
                    ].join(' · '),
                    badgeColor: AppTheme.accentBlue,
                    title: session.id.startsWith('weekly-')
                        ? context.tr(session.title)
                        : session.title,
                    subtitle: [
                      '${_timeAt(session.startMinute).format(context)} – '
                          '${_timeAt(session.endMinute).format(context)}',
                      if (session.details.isNotEmpty)
                        session.id.startsWith('weekly-')
                            ? context.tr(session.details)
                            : session.details,
                    ].join(' • '),
                    trailing: const Icon(Icons.edit_outlined, size: 19),
                    onTap: () => openEditor(session),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StudySessionDialog extends StatefulWidget {
  const _StudySessionDialog({required this.repository, this.session});

  final StudyRepository repository;
  final LocalStudySession? session;

  @override
  State<_StudySessionDialog> createState() => _StudySessionDialogState();
}

class _StudySessionDialogState extends State<_StudySessionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.session?.title);
  late final _details = TextEditingController(text: widget.session?.details);
  late int _days =
      widget.session?.weekdayMask ?? (1 << (DateTime.now().weekday - 1));
  late TimeOfDay _start = _timeAt(widget.session?.startMinute ?? 19 * 60);
  late TimeOfDay _end = _timeAt(widget.session?.endMinute ?? 20 * 60);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool start}) async {
    FocusScope.of(context).unfocus();
    final time = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (!mounted || time == null) return;
    setState(() {
      if (start) {
        _start = time;
      } else {
        _end = time;
      }
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_days == 0) {
      setState(() => _error = 'Chọn ít nhất một ngày học.');
      return;
    }
    if (_minutesAt(_start) >= _minutesAt(_end)) {
      setState(() => _error = 'Giờ kết thúc phải sau giờ bắt đầu.');
      return;
    }
    await _apply(
      () => widget.repository.saveStudySession(
        id: widget.session?.id,
        title: _title.text,
        weekdayMask: _days,
        startMinute: _minutesAt(_start),
        endMinute: _minutesAt(_end),
        details: _details.text,
      ),
      'Không lưu được buổi học. Hãy thử lại.',
    );
  }

  Future<void> _delete(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Xóa buổi học?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Hủy')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Xóa')),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _apply(
      () => widget.repository.deleteStudySession(id),
      'Không xóa được buổi học. Hãy thử lại.',
    );
  }

  Future<void> _apply(
    Future<void> Function() change,
    String failedMessage,
  ) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await change();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _error = failedMessage);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      constraints: const BoxConstraints(maxWidth: 500),
      scrollable: true,
      title: Text(
        context.tr(session == null ? 'Thêm buổi học' : 'Chỉnh sửa buổi học'),
      ),
      content: SizedBox(
        width: 452,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _title,
                enabled: !_saving,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: context.tr('Tên buổi học'),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? context.tr('Nhập tên buổi học.')
                    : null,
              ),
              const SizedBox(height: 16),
              Text(context.tr('Lặp lại vào các ngày')),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (var day = 0; day < _weekdayLabels.length; day++)
                    FilterChip(
                      label: Text(context.tr(_weekdayLabels[day])),
                      selected: (_days & (1 << day)) != 0,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() {
                              _days ^= 1 << day;
                              _error = null;
                            }),
                    ),
                ],
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('Giờ bắt đầu')),
                trailing: Text(_start.format(context)),
                onTap: _saving ? null : () => _pickTime(start: true),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('Giờ kết thúc')),
                trailing: Text(_end.format(context)),
                onTap: _saving ? null : () => _pickTime(start: false),
              ),
              TextFormField(
                controller: _details,
                enabled: !_saving,
                minLines: 2,
                maxLines: 3,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  labelText: context.tr('Ghi chú (tùy chọn)'),
                  alignLabelWithHint: true,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  context.tr(_error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (session != null)
          TextButton(
            onPressed: _saving ? null : () => _delete(session.id),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(context.tr('Xóa')),
          ),
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(context.tr('Hủy')),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(context.tr('Lưu')),
        ),
      ],
    );
  }
}
