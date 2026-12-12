import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/figma_scaffold.dart';

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  static const int _initialSeconds = 25 * 60;
  int _remainingSeconds = _initialSeconds;
  bool _isRunning = false;
  Timer? _timer;

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          timer.cancel();
          setState(() => _isRunning = false);
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _initialSeconds;
    });
  }

  String get _formattedTime {
    final mins = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FigmaScaffold(
      orbColor: AppTheme.accentBlue,
      appBar: AppBar(title: const Text('Đồng hồ tập trung')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const FigmaSectionCard(
              badge: 'Pomodoro Mode',
              badgeColor: AppTheme.accentBlue,
              title: 'Tập trung sâu 25 phút',
              subtitle: 'Tạm gác xao nhãng để hoàn thành mục tiêu học tập.',
            ),
            const Spacer(),
            Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.cardOf(context),
                border: Border.all(color: AppTheme.accentBlue, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentBlue.withOpacity(0.25),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _formattedTime,
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ),
            const Spacer(),
            const FigmaSectionCard(
              badge: 'Mục tiêu phiên học',
              badgeColor: AppTheme.accentTeal,
              title: 'Ôn tập Lập trình Python',
              subtitle: '25 phút học tập • 5 phút nghỉ ngơi',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FigmaPrimaryButton(
                    label: 'Đặt lại',
                    color: AppTheme.cardOf(context),
                    onPressed: _resetTimer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FigmaPrimaryButton(
                    label: _isRunning ? 'Tạm dừng' : 'Bắt đầu phiên học',
                    color: AppTheme.accentBlue,
                    onPressed: _toggleTimer,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
