import 'package:mindbridge/features/insights/models/analytics_summary.dart';
import 'package:mindbridge/features/mood/models/mood_entry.dart';
import 'package:mindbridge/features/mood/services/mock_mood_service.dart';

/// Computes weekly and monthly wellness analytics from logged mood entries.
///
/// Merges live session entries from [MockMoodService] with baseline history for
/// the demo account and will later map to `GET /api/analytics/`.
class MockAnalyticsService {
  MockAnalyticsService._();

  static final MockAnalyticsService instance = MockAnalyticsService._();

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const Map<String, double> _moodBaseScores = {
    'Hopeful': 4.6,
    'Serene': 4.4,
    'Reflective': 3.4,
    'Restless': 2.5,
    'Heavy': 2.0,
  };

  Future<AnalyticsSnapshot> getSnapshot({
    required String userId,
    required AnalyticsRange range,
  }) async {
    final List<MoodEntry> entries =
        await MockMoodService.instance.getEntries(userId);

    final DateTime now = DateTime.now();
    final int daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final int firstWeekdayOffset = DateTime(now.year, now.month, 1).weekday - 1;
    final String monthTitle = '${_monthNames[now.month - 1]} ${now.year}';

    final List<TrendPoint> trendPoints =
        range == AnalyticsRange.weekly
            ? _buildWeeklyTrend(entries, now)
            : _buildMonthlyTrend(entries);

    final double avgScore = trendPoints.isEmpty
        ? 3.5
        : trendPoints
                .map((TrendPoint p) => p.score)
                .reduce((double a, double b) => a + b) /
            trendPoints.length;

    final List<MoodDistributionItem> distribution = _buildDistribution(entries);
    final String topMood =
        distribution.isNotEmpty ? distribution.first.moodLabel : 'Serene';

    final List<CalendarDayMood> calendarDays = _buildCalendarDays(
      entries: entries,
      now: now,
      daysInMonth: daysInMonth,
      isDemoUser: userId == 'demo-user-001',
    );

    final int loggedDaysCount =
        calendarDays.where((CalendarDayMood d) => d.moodLabel != null).length;

    final String patternHeadline = range == AnalyticsRange.weekly
        ? 'Steadier mid-week balance'
        : 'Consistent evening reflections';

    final String patternDetail = entries.any(
      (MoodEntry e) => e.factors.contains('Morning walk'),
    )
        ? 'Your calmest check-ins tend to follow morning walks and quiet '
            'breaks. Keeping short breathing pauses is supporting recovery.'
        : 'Logging moods regularly helps spot early stress patterns before '
            'exams or project deadlines build up.';

    return AnalyticsSnapshot(
      streakDays: loggedDaysCount > 0 ? loggedDaysCount.clamp(1, 14) : 1,
      averageScore: avgScore,
      topMood: topMood,
      trendPoints: trendPoints,
      distribution: distribution,
      calendarDays: calendarDays,
      firstWeekdayOffset: firstWeekdayOffset,
      monthTitle: monthTitle,
      patternHeadline: patternHeadline,
      patternDetail: patternDetail,
    );
  }

  List<TrendPoint> _buildWeeklyTrend(List<MoodEntry> entries, DateTime now) {
    const List<String> weekdayLabels = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];
    const List<double> baselineScores = [3.6, 4.2, 3.1, 4.5, 4.0, 4.3, 4.1];
    const List<String> baselineMoods = [
      'Reflective',
      'Serene',
      'Restless',
      'Hopeful',
      'Serene',
      'Hopeful',
      'Serene',
    ];

    final Map<int, MoodEntry> latestByWeekday = {};
    for (final MoodEntry entry in entries) {
      if (now.difference(entry.createdAt).inDays <= 6) {
        latestByWeekday.putIfAbsent(entry.createdAt.weekday, () => entry);
      }
    }

    return List<TrendPoint>.generate(7, (int index) {
      final int weekday = index + 1;
      final MoodEntry? logged = latestByWeekday[weekday];
      if (logged != null) {
        return TrendPoint(
          label: weekdayLabels[index],
          score: _scoreForEntry(logged),
          moodLabel: logged.moodLabel,
        );
      }
      return TrendPoint(
        label: weekdayLabels[index],
        score: baselineScores[index],
        moodLabel: baselineMoods[index],
      );
    });
  }

  List<TrendPoint> _buildMonthlyTrend(List<MoodEntry> entries) {
    final double recentScore =
        entries.isNotEmpty ? _scoreForEntry(entries.first) : 4.4;
    final String recentMood =
        entries.isNotEmpty ? entries.first.moodLabel : 'Serene';

    return [
      const TrendPoint(label: 'Wk 1', score: 3.4, moodLabel: 'Reflective'),
      const TrendPoint(label: 'Wk 2', score: 4.0, moodLabel: 'Serene'),
      const TrendPoint(label: 'Wk 3', score: 3.8, moodLabel: 'Serene'),
      TrendPoint(label: 'Wk 4', score: recentScore, moodLabel: recentMood),
    ];
  }

  double _scoreForEntry(MoodEntry entry) {
    final double base = _moodBaseScores[entry.moodLabel] ?? 3.5;
    final double adjustment = (entry.intensity - 5) * 0.08;
    return (base + adjustment).clamp(1.2, 5.0);
  }

  List<MoodDistributionItem> _buildDistribution(List<MoodEntry> entries) {
    final Map<String, int> counts = {};
    for (final MoodEntry entry in entries) {
      counts[entry.moodLabel] = (counts[entry.moodLabel] ?? 0) + 1;
    }

    if (counts.isEmpty) {
      return const [
        MoodDistributionItem(moodLabel: 'Serene', count: 3, fraction: 0.5),
        MoodDistributionItem(moodLabel: 'Hopeful', count: 2, fraction: 0.33),
        MoodDistributionItem(moodLabel: 'Reflective', count: 1, fraction: 0.17),
      ];
    }

    final int total = counts.values.reduce((int a, int b) => a + b);
    final List<MapEntry<String, int>> sorted = counts.entries.toList()
      ..sort(
        (MapEntry<String, int> a, MapEntry<String, int> b) =>
            b.value.compareTo(a.value),
      );

    return sorted.map((MapEntry<String, int> item) {
      return MoodDistributionItem(
        moodLabel: item.key,
        count: item.value,
        fraction: item.value / total,
      );
    }).toList();
  }

  List<CalendarDayMood> _buildCalendarDays({
    required List<MoodEntry> entries,
    required DateTime now,
    required int daysInMonth,
    required bool isDemoUser,
  }) {
    final Map<int, MoodEntry> byDay = {};
    for (final MoodEntry entry in entries) {
      if (entry.createdAt.year == now.year &&
          entry.createdAt.month == now.month) {
        byDay.putIfAbsent(entry.createdAt.day, () => entry);
      }
    }

    const List<String> demoBackfill = [
      'Serene',
      'Hopeful',
      'Reflective',
      'Serene',
      'Hopeful',
    ];

    return List<CalendarDayMood>.generate(daysInMonth, (int index) {
      final int day = index + 1;
      final MoodEntry? logged = byDay[day];
      if (logged != null) {
        return CalendarDayMood(
          dayNumber: day,
          moodLabel: logged.moodLabel,
          intensity: logged.intensity,
          note: logged.journalText.isNotEmpty
              ? logged.journalText
              : 'Logged ${logged.moodLabel} (${logged.intensity}/10)',
        );
      }

      if (isDemoUser && day < now.day && (day % 2 == 0 || day > now.day - 6)) {
        final String mood = demoBackfill[day % demoBackfill.length];
        return CalendarDayMood(
          dayNumber: day,
          moodLabel: mood,
          intensity: 7,
          note: 'Previous check-in • Felt $mood',
        );
      }

      return CalendarDayMood(dayNumber: day);
    });
  }
}
