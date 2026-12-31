import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/breathing/models/breathing_pattern.dart';
import 'package:mindbridge/features/breathing/widgets/breathing_circle.dart';

/// Distraction-free guided breathing and meditation screen.
class BreathingSessionScreen extends StatefulWidget {
  const BreathingSessionScreen({super.key});

  @override
  State<BreathingSessionScreen> createState() => _BreathingSessionScreenState();
}

class _BreathingSessionScreenState extends State<BreathingSessionScreen> {
  static const List<int> _durationMinutes = [1, 3, 5];

  BreathingPattern _selectedPattern = BreathingPattern.presets.first;
  int _selectedMinutes = 3;
  late int _remainingSeconds;
  int _elapsedSeconds = 0;
  bool _isRunning = false;
  bool _isCompleted = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = _selectedMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  BreathingPhaseState get _currentPhaseState {
    if (!_isRunning && _elapsedSeconds == 0) {
      return const BreathingPhaseState(
        phase: BreathingPhase.ready,
        phaseSecondsLeft: 0,
        targetScale: 0.74,
        phaseDurationSeconds: 1,
      );
    }
    return BreathingPhaseState.fromElapsed(
      elapsedCycleSeconds: _elapsedSeconds,
      pattern: _selectedPattern,
    );
  }

  String get _formattedTimer {
    final int mins = _remainingSeconds ~/ 60;
    final int secs = _remainingSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  void _toggleSession() {
    if (_isCompleted) {
      _resetSession();
      _startTimer();
      return;
    }

    if (_isRunning) {
      _pauseTimer();
    } else {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = true;
      _isCompleted = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) return;
      setState(() {
        if (_remainingSeconds <= 1) {
          _remainingSeconds = 0;
          _isRunning = false;
          _isCompleted = true;
          timer.cancel();
        } else {
          _remainingSeconds -= 1;
          _elapsedSeconds += 1;
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetSession() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isCompleted = false;
      _elapsedSeconds = 0;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _selectPattern(BreathingPattern pattern) {
    if (_isRunning) return;
    setState(() {
      _selectedPattern = pattern;
      _elapsedSeconds = 0;
      _isCompleted = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  void _selectDuration(int minutes) {
    if (_isRunning) return;
    setState(() {
      _selectedMinutes = minutes;
      _elapsedSeconds = 0;
      _isCompleted = false;
      _remainingSeconds = minutes * 60;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    final double circleSize = screenHeight < 650
        ? 176
        : screenHeight < 740
            ? 220
            : 264;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.deepNavy,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.deepNavy,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - 36).clamp(0, 2000),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Minimal distraction-free top bar
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                tooltip: 'Close',
                                onPressed: () =>
                                    Navigator.of(context).pop(_isCompleted),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.white,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.navySurface,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _formattedTimer,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.white,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 48),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Pattern heading & breathing centerpiece
                          Column(
                            children: [
                              Text(
                                _selectedPattern.name,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.white,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _isCompleted
                                    ? 'Session complete. Notice how your body feels now.'
                                    : _selectedPattern.subtitle,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.white.withValues(alpha: 0.7),
                                ),
                              ),
                              const SizedBox(height: 22),
                              Center(
                                child: BreathingCircle(
                                  phaseState: _currentPhaseState,
                                  isRunning: _isRunning,
                                  isCompleted: _isCompleted,
                                  maxDiameter: circleSize,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 22),

                          // Pattern/duration pills & minimal controls
                          Column(
                            children: [
                              AnimatedOpacity(
                                duration: const Duration(milliseconds: 220),
                                opacity: _isRunning ? 0.25 : 1.0,
                                child: IgnorePointer(
                                  ignoring: _isRunning,
                                  child: Column(
                                    children: [
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        spacing: 8,
                                        runSpacing: 8,
                                        children:
                                            BreathingPattern.presets.map((
                                          BreathingPattern pattern,
                                        ) {
                                          final bool selected = pattern.name ==
                                              _selectedPattern.name;
                                          return _DarkPillOption(
                                            label: pattern.name,
                                            selected: selected,
                                            onTap: () =>
                                                _selectPattern(pattern),
                                          );
                                        }).toList(),
                                      ),
                                      const SizedBox(height: 12),
                                      Wrap(
                                        alignment: WrapAlignment.center,
                                        spacing: 8,
                                        children:
                                            _durationMinutes.map((int mins) {
                                          return _DarkPillOption(
                                            label: '$mins min',
                                            selected:
                                                _selectedMinutes == mins,
                                            useTeal: true,
                                            onTap: () => _selectDuration(mins),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Minimal bottom controls
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    tooltip: 'Reset timer',
                                    onPressed: _resetSession,
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppColors.navySurface,
                                      foregroundColor: AppColors.white
                                          .withValues(alpha: 0.85),
                                      fixedSize: const Size(48, 48),
                                    ),
                                    icon: const Icon(
                                      Icons.refresh_rounded,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Material(
                                    color: _isCompleted
                                        ? AppColors.teal
                                        : AppColors.white,
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      onTap: _toggleSession,
                                      customBorder: const CircleBorder(),
                                      child: SizedBox(
                                        width: 72,
                                        height: 72,
                                        child: Icon(
                                          _isRunning
                                              ? Icons.pause_rounded
                                              : Icons.play_arrow_rounded,
                                          size: 34,
                                          color: _isCompleted
                                              ? AppColors.white
                                              : AppColors.deepNavy,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  IconButton(
                                    tooltip: 'Finish session',
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppColors.navySurface,
                                      foregroundColor:
                                          const Color(0xFF8BE0DA),
                                      fixedSize: const Size(48, 48),
                                    ),
                                    icon: const Icon(
                                      Icons.check_rounded,
                                      size: 22,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DarkPillOption extends StatelessWidget {
  const _DarkPillOption({
    required this.label,
    required this.selected,
    required this.onTap,
    this.useTeal = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool useTeal;

  @override
  Widget build(BuildContext context) {
    final Color activeColor =
        useTeal ? AppColors.teal : AppColors.softPurple;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.navySurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? activeColor
                : AppColors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? AppColors.white
                : AppColors.white.withValues(alpha: 0.72),
          ),
        ),
      ),
    );
  }
}
