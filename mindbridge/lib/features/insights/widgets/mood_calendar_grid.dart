import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/insights/models/analytics_summary.dart';
import 'package:mindbridge/features/mood/models/mood_entry.dart';

/// Monthly mood heatmap calendar styled in Warm Cream, Soft Lavender, and Teal Mist.
class MoodCalendarGrid extends StatefulWidget {
  const MoodCalendarGrid({
    super.key,
    required this.monthTitle,
    required this.firstWeekdayOffset,
    required this.days,
  });

  final String monthTitle;
  final int firstWeekdayOffset;
  final List<CalendarDayMood> days;

  @override
  State<MoodCalendarGrid> createState() => _MoodCalendarGridState();
}

class _MoodCalendarGridState extends State<MoodCalendarGrid> {
  CalendarDayMood? _selectedDay;

  @override
  void initState() {
    super.initState();
    _pickInitialDay();
  }

  @override
  void didUpdateWidget(covariant MoodCalendarGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.days != widget.days) {
      _pickInitialDay();
    }
  }

  void _pickInitialDay() {
    final Iterable<CalendarDayMood> logged =
        widget.days.where((CalendarDayMood d) => d.moodLabel != null);
    _selectedDay = logged.isNotEmpty ? logged.last : null;
  }

  @override
  Widget build(BuildContext context) {
    const List<String> weekdayHeaders = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final int totalCells = widget.firstWeekdayOffset + widget.days.length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.warmCreamLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft.withValues(alpha: 0.75)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Mood Calendar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepNavy,
                ),
              ),
              Text(
                widget.monthTitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.deepPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Weekday headers
          Row(
            children: weekdayHeaders.map((String day) {
              return Expanded(
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (BuildContext context, int index) {
              if (index < widget.firstWeekdayOffset) {
                return const SizedBox.shrink();
              }

              final CalendarDayMood day =
                  widget.days[index - widget.firstWeekdayOffset];
              final MoodPreset? preset = day.preset;
              final bool isSelected =
                  _selectedDay?.dayNumber == day.dayNumber && preset != null;

              return GestureDetector(
                onTap: preset == null
                    ? null
                    : () => setState(() => _selectedDay = day),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: preset != null
                        ? (isSelected
                            ? preset.accentColor
                            : preset.backdropColor)
                        : AppColors.white,
                    border: Border.all(
                      color: isSelected
                          ? preset.accentColor
                          : AppColors.borderSoft.withValues(alpha: 0.55),
                      width: isSelected ? 1.5 : 0.9,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${day.dayNumber}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          preset != null ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.white
                          : preset != null
                              ? AppColors.deepNavy
                              : AppColors.textMuted,
                    ),
                  ),
                ),
              );
            },
          ),
          if (_selectedDay != null && _selectedDay!.preset != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.borderSoft.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _selectedDay!.preset!.icon,
                    size: 18,
                    color: _selectedDay!.preset!.accentColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Day ${_selectedDay!.dayNumber} • ${_selectedDay!.note ?? _selectedDay!.moodLabel}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.deepNavy,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
