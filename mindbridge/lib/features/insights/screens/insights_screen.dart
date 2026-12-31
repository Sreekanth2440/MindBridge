import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/insights/models/analytics_summary.dart';
import 'package:mindbridge/features/insights/services/mock_analytics_service.dart';
import 'package:mindbridge/features/insights/widgets/mood_calendar_grid.dart';
import 'package:mindbridge/features/insights/widgets/mood_trend_chart.dart';
import 'package:mindbridge/features/mood/models/mood_entry.dart';

/// Wellness Analytics screen matching MindBridge's Warm Cream, Soft Lavender,
/// Teal Mist, and Navy Ink design system.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({
    super.key,
    required this.userId,
    this.refreshToken = 0,
  });

  final String userId;
  final int refreshToken;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  AnalyticsRange _range = AnalyticsRange.weekly;
  AnalyticsSnapshot? _snapshot;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSnapshot();
  }

  @override
  void didUpdateWidget(covariant InsightsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken ||
        oldWidget.userId != widget.userId) {
      _loadSnapshot();
    }
  }

  Future<void> _loadSnapshot() async {
    final AnalyticsSnapshot data = await MockAnalyticsService.instance
        .getSnapshot(userId: widget.userId, range: _range);
    if (!mounted) return;
    setState(() {
      _snapshot = data;
      _isLoading = false;
    });
  }

  void _changeRange(AnalyticsRange nextRange) {
    if (_range == nextRange) return;
    setState(() => _range = nextRange);
    _loadSnapshot();
  }

  @override
  Widget build(BuildContext context) {
    final AnalyticsSnapshot? snapshot = _snapshot;

    return Container(
      color: AppColors.warmCream,
      child: SafeArea(
        bottom: false,
        child: _isLoading || snapshot == null
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.deepPurple),
              )
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Open Editorial Header + Weekly/Monthly Toggle
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Wellness analytics · Trends',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.25,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Emotional Insights',
                                  style: TextStyle(
                                    fontSize: 25,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepNavy,
                                    letterSpacing: -0.25,
                                  ),
                                ),
                              ],
                            ),
                            _RangeToggle(
                              selected: _range,
                              onChanged: _changeRange,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Open 3-column summary metric strip
                        _HeroMetricsStrip(snapshot: snapshot),
                        const SizedBox(height: 22),

                        // Smooth cubic Bezier trend chart
                        MoodTrendChart(
                          points: snapshot.trendPoints,
                          title: _range == AnalyticsRange.weekly
                              ? 'Weekly Mood Flow'
                              : 'Monthly Mood Flow',
                        ),
                        const SizedBox(height: 20),

                        // Interactive Mood Calendar
                        MoodCalendarGrid(
                          monthTitle: snapshot.monthTitle,
                          firstWeekdayOffset: snapshot.firstWeekdayOffset,
                          days: snapshot.calendarDays,
                        ),
                        const SizedBox(height: 24),

                        // Horizontal distribution bars directly on Warm Cream
                        _MoodMixSection(distribution: snapshot.distribution),
                        const SizedBox(height: 20),

                        // Teal Mist Pattern Insight band
                        _TealPatternCallout(
                          headline: snapshot.patternHeadline,
                          detail: snapshot.patternDetail,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _RangeToggle extends StatelessWidget {
  const _RangeToggle({
    required this.selected,
    required this.onChanged,
  });

  final AnalyticsRange selected;
  final ValueChanged<AnalyticsRange> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.lavenderLight,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SegmentButton(
            label: 'Weekly',
            isSelected: selected == AnalyticsRange.weekly,
            onTap: () => onChanged(AnalyticsRange.weekly),
          ),
          _SegmentButton(
            label: 'Monthly',
            isSelected: selected == AnalyticsRange.monthly,
            onTap: () => onChanged(AnalyticsRange.monthly),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.deepPurple : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isSelected ? AppColors.white : AppColors.deepPurple,
          ),
        ),
      ),
    );
  }
}

class _HeroMetricsStrip extends StatelessWidget {
  const _HeroMetricsStrip({required this.snapshot});

  final AnalyticsSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final MoodPreset topPreset = MoodPreset.byLabel(snapshot.topMood);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.lavenderLight.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _MetricCell(
                label: 'Active Days',
                value: '${snapshot.streakDays}d',
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.borderSoft),
            Expanded(
              child: _MetricCell(
                label: 'Avg Balance',
                value: '${snapshot.averageScore.toStringAsFixed(1)}/5',
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.borderSoft),
            Expanded(
              child: _MetricCell(
                label: 'Top Mood',
                value: snapshot.topMood,
                icon: topPreset.icon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: AppColors.deepPurple),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepNavy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodMixSection extends StatelessWidget {
  const _MoodMixSection({required this.distribution});

  final List<MoodDistributionItem> distribution;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Emotional Mix',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(height: 12),
        ...distribution.map((MoodDistributionItem item) {
          final MoodPreset preset = MoodPreset.byLabel(item.moodLabel);
          final int percent = (item.fraction * 100).round();

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(preset.icon, size: 16, color: preset.accentColor),
                        const SizedBox(width: 8),
                        Text(
                          item.moodLabel,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepNavy,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '$percent%',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    height: 8,
                    color: AppColors.warmSand,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: item.fraction.clamp(0.06, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: preset.accentColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _TealPatternCallout extends StatelessWidget {
  const _TealPatternCallout({
    required this.headline,
    required this.detail,
  });

  final String headline;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.tealLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 17,
                color: AppColors.teal,
              ),
              SizedBox(width: 6),
              Text(
                'PATTERN INSIGHT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teal,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            headline,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: AppColors.onTealMist,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            detail,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.onTealMist,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
