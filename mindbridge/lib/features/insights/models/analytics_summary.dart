import 'package:mindbridge/features/mood/models/mood_entry.dart';

/// Timeframe options for the Wellness Analytics screen.
enum AnalyticsRange { weekly, monthly }

/// Single point on the mood trend chart.
class TrendPoint {
  const TrendPoint({
    required this.label,
    required this.score,
    required this.moodLabel,
  });

  final String label;
  final double score; // 1.0 (low) to 5.0 (high)
  final String moodLabel;
}

/// Share of a given mood in the user's logged entries.
class MoodDistributionItem {
  const MoodDistributionItem({
    required this.moodLabel,
    required this.count,
    required this.fraction,
  });

  final String moodLabel;
  final int count;
  final double fraction;
}

/// Single day cell inside the Mood Calendar.
class CalendarDayMood {
  const CalendarDayMood({
    required this.dayNumber,
    this.moodLabel,
    this.intensity,
    this.note,
  });

  final int dayNumber;
  final String? moodLabel;
  final int? intensity;
  final String? note;

  MoodPreset? get preset =>
      moodLabel != null ? MoodPreset.byLabel(moodLabel!) : null;
}

/// Aggregated analytics snapshot for a chosen range.
class AnalyticsSnapshot {
  const AnalyticsSnapshot({
    required this.streakDays,
    required this.averageScore,
    required this.topMood,
    required this.trendPoints,
    required this.distribution,
    required this.calendarDays,
    required this.firstWeekdayOffset,
    required this.monthTitle,
    required this.patternHeadline,
    required this.patternDetail,
  });

  final int streakDays;
  final double averageScore;
  final String topMood;
  final List<TrendPoint> trendPoints;
  final List<MoodDistributionItem> distribution;
  final List<CalendarDayMood> calendarDays;
  final int firstWeekdayOffset; // 0 = Monday ... 6 = Sunday
  final String monthTitle;
  final String patternHeadline;
  final String patternDetail;
}
