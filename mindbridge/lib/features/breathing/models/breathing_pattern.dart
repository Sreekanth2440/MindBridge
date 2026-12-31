/// Defines a structured breathing cadence (in seconds).
class BreathingPattern {
  const BreathingPattern({
    required this.name,
    required this.subtitle,
    required this.inhaleSeconds,
    required this.holdTopSeconds,
    required this.exhaleSeconds,
    required this.holdBottomSeconds,
  });

  final String name;
  final String subtitle;
  final int inhaleSeconds;
  final int holdTopSeconds;
  final int exhaleSeconds;
  final int holdBottomSeconds;

  int get cycleSeconds =>
      inhaleSeconds + holdTopSeconds + exhaleSeconds + holdBottomSeconds;

  static const List<BreathingPattern> presets = [
    BreathingPattern(
      name: 'Box Calm',
      subtitle: '4-4-4-4 steady focus for exams & study',
      inhaleSeconds: 4,
      holdTopSeconds: 4,
      exhaleSeconds: 4,
      holdBottomSeconds: 4,
    ),
    BreathingPattern(
      name: '4-7-8 Relax',
      subtitle: 'Soothe racing thoughts & prepare for rest',
      inhaleSeconds: 4,
      holdTopSeconds: 7,
      exhaleSeconds: 8,
      holdBottomSeconds: 0,
    ),
    BreathingPattern(
      name: 'Gentle Balance',
      subtitle: '4-6 extended exhale to release tension',
      inhaleSeconds: 4,
      holdTopSeconds: 0,
      exhaleSeconds: 6,
      holdBottomSeconds: 0,
    ),
  ];
}

/// Phase inside a breathing cycle.
enum BreathingPhase { ready, inhale, hold, exhale, rest }

/// Snapshot of the current phase, remaining phase seconds, and circle scale.
class BreathingPhaseState {
  const BreathingPhaseState({
    required this.phase,
    required this.phaseSecondsLeft,
    required this.targetScale,
    required this.phaseDurationSeconds,
  });

  final BreathingPhase phase;
  final int phaseSecondsLeft;
  final double targetScale;
  final int phaseDurationSeconds;

  String get label {
    switch (phase) {
      case BreathingPhase.ready:
        return 'Ready';
      case BreathingPhase.inhale:
        return 'Inhale';
      case BreathingPhase.hold:
        return 'Hold';
      case BreathingPhase.exhale:
        return 'Exhale';
      case BreathingPhase.rest:
        return 'Rest';
    }
  }

  /// Computes phase details for [elapsedCycleSeconds] within [pattern].
  static BreathingPhaseState fromElapsed({
    required int elapsedCycleSeconds,
    required BreathingPattern pattern,
  }) {
    final int t = elapsedCycleSeconds % pattern.cycleSeconds;

    if (t < pattern.inhaleSeconds) {
      return BreathingPhaseState(
        phase: BreathingPhase.inhale,
        phaseSecondsLeft: pattern.inhaleSeconds - t,
        targetScale: 1.0,
        phaseDurationSeconds: pattern.inhaleSeconds,
      );
    }

    final int afterInhale = t - pattern.inhaleSeconds;
    if (afterInhale < pattern.holdTopSeconds) {
      return BreathingPhaseState(
        phase: BreathingPhase.hold,
        phaseSecondsLeft: pattern.holdTopSeconds - afterInhale,
        targetScale: 1.0,
        phaseDurationSeconds: pattern.holdTopSeconds,
      );
    }

    final int afterHoldTop = afterInhale - pattern.holdTopSeconds;
    if (afterHoldTop < pattern.exhaleSeconds) {
      return BreathingPhaseState(
        phase: BreathingPhase.exhale,
        phaseSecondsLeft: pattern.exhaleSeconds - afterHoldTop,
        targetScale: 0.62,
        phaseDurationSeconds: pattern.exhaleSeconds,
      );
    }

    final int afterExhale = afterHoldTop - pattern.exhaleSeconds;
    return BreathingPhaseState(
      phase: BreathingPhase.rest,
      phaseSecondsLeft: pattern.holdBottomSeconds - afterExhale,
      targetScale: 0.62,
      phaseDurationSeconds: pattern.holdBottomSeconds,
    );
  }
}
