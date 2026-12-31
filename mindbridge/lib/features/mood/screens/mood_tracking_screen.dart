import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/mood/models/mood_entry.dart';
import 'package:mindbridge/features/mood/services/mock_mood_service.dart';
import 'package:mindbridge/features/mood/widgets/expressive_mood_selector.dart';
import 'package:mindbridge/features/mood/widgets/mood_intensity_slider.dart';
import 'package:mindbridge/features/support/screens/support_resources_screen.dart';

/// Mood Tracking & inline Daily Journal screen inspired by the Stitch design.
class MoodTrackingScreen extends StatefulWidget {
  const MoodTrackingScreen({
    super.key,
    required this.userId,
    this.initialMoodLabel,
    this.onMoodLogged,
  });

  final String userId;
  final String? initialMoodLabel;
  final ValueChanged<MoodEntry>? onMoodLogged;

  @override
  State<MoodTrackingScreen> createState() => _MoodTrackingScreenState();
}

class _MoodTrackingScreenState extends State<MoodTrackingScreen> {
  static const List<String> _contextTags = [
    'Morning walk',
    'Good sleep',
    'Deep work',
    'Quiet tea',
  ];

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final TextEditingController _journalController = TextEditingController();
  late MoodPreset _selectedPreset;
  int _intensity = 7;
  final List<String> _selectedTags = ['Morning walk'];
  List<MoodEntry> _entries = [];
  bool _isLoadingHistory = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedPreset = widget.initialMoodLabel != null
        ? MoodPreset.byLabel(widget.initialMoodLabel!)
        : MoodPreset.all.first;
    _loadEntries();
  }

  @override
  void didUpdateWidget(covariant MoodTrackingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialMoodLabel != null &&
        widget.initialMoodLabel != oldWidget.initialMoodLabel) {
      _selectedPreset = MoodPreset.byLabel(widget.initialMoodLabel!);
    }
  }

  @override
  void dispose() {
    _journalController.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    final List<MoodEntry> loaded =
        await MockMoodService.instance.getEntries(widget.userId);
    if (!mounted) return;
    setState(() {
      _entries = loaded;
      _isLoadingHistory = false;
    });
  }

  int get _wordCount {
    final String text = _journalController.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  String get _headerDateLabel {
    final DateTime now = DateTime.now();
    final String dayName = _weekdays[now.weekday - 1];
    final String monthName = _months[now.month - 1];
    return '$dayName, $monthName ${now.day} · Check-in';
  }

  String get _headerTimeLabel {
    final DateTime now = DateTime.now();
    final int hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final String hourStr = hour12.toString().padLeft(2, '0');
    final String minStr = now.minute.toString().padLeft(2, '0');
    final String period = now.hour >= 12 ? 'PM' : 'AM';
    return '$hourStr:$minStr $period';
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  Future<void> _saveCheckIn() async {
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    final MoodEntry saved = await MockMoodService.instance.addEntry(
      userId: widget.userId,
      moodLabel: _selectedPreset.label,
      intensity: _intensity,
      factors: List<String>.from(_selectedTags),
      journalText: _journalController.text,
    );

    if (!mounted) return;
    setState(() {
      _entries = [saved, ..._entries];
      _journalController.clear();
      _isSaving = false;
    });
    widget.onMoodLogged?.call(saved);

    if (saved.needsSupportGuidance) {
      _showSupportAlertDialog();
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Saved ${_selectedPreset.label} ($_intensity/10) check-in.',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.deepNavy,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
    }
  }

  void _showSupportAlertDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Extra Support Is Available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
            ),
          ),
          content: const Text(
            'Your reflection sounds especially heavy right now. Please know '
            'you don’t have to carry it alone—free 24/7 counselors and '
            'helpline numbers are available anytime.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SupportResourcesScreen(),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.teal,
                foregroundColor: AppColors.white,
              ),
              child: const Text('View Helplines'),
            ),
          ],
        );
      },
    );
  }

  void _openEntryDetail(MoodEntry entry) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: entry.preset.backdropColor,
                      ),
                      child: Icon(
                        entry.preset.icon,
                        size: 22,
                        color: entry.preset.accentColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${entry.moodLabel} • Intensity ${entry.intensity}/10',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.deepNavy,
                            ),
                          ),
                          Text(
                            _formatRelativeDate(entry.createdAt),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (entry.factors.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: entry.factors.map((String factor) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          factor,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepPurple,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  entry.journalText.isNotEmpty
                      ? entry.journalText
                      : 'Quick mood check-in without a journal note.',
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textSecondary,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatRelativeDate(DateTime date) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime target = DateTime(date.year, date.month, date.day);
    final int diffDays = today.difference(target).inDays;

    if (diffDays <= 0) return 'Today';
    if (diffDays == 1) return 'Yesterday';
    return '$diffDays days ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.warmCream,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Open Editorial Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _headerDateLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                  letterSpacing: 0.25,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'How are you feeling?',
                                style: TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepNavy,
                                  letterSpacing: -0.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _headerTimeLabel,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepPurple,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Expressive Mood Face Orb + 5-Emotion Selector
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
                    child: ExpressiveMoodSelector(
                      selectedPreset: _selectedPreset,
                      onSelect: (MoodPreset preset) {
                        setState(() => _selectedPreset = preset);
                      },
                    ),
                  ),

                  // Teal Mist Intensity Slider Band
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: MoodIntensitySlider(
                      intensity: _intensity,
                      onChanged: (int value) {
                        setState(() => _intensity = value);
                      },
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Context Tags
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'What shaped this moment?',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepNavy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _contextTags.map((String tag) {
                            final bool selected = _selectedTags.contains(tag);
                            return Material(
                              color: selected
                                  ? AppColors.deepPurple
                                  : AppColors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                                side: BorderSide(
                                  color: selected
                                      ? AppColors.deepPurple
                                      : AppColors.borderSoft,
                                ),
                              ),
                              child: InkWell(
                                onTap: () => _toggleTag(tag),
                                borderRadius: BorderRadius.circular(24),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  child: Text(
                                    tag,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? AppColors.white
                                          : AppColors.deepNavy,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Full-width Warm Paper Journal Surface
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      border: Border(
                        top: BorderSide(
                          color: AppColors.borderSoft,
                          width: 0.9,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Daily journal',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepNavy,
                                ),
                              ),
                            ),
                            Text(
                              'Private & encrypted',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _journalController,
                          minLines: 4,
                          maxLines: 6,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.deepNavy,
                            height: 1.5,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'What’s sitting on your mind this morning? Even a single sentence helps...',
                            hintStyle: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                            filled: true,
                            fillColor: AppColors.warmCreamLow,
                            contentPadding: const EdgeInsets.all(16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.borderSoft,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.borderSoft,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.deepPurple,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$_wordCount words',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            FilledButton(
                              onPressed: _isSaving ? null : _saveCheckIn,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.deepPurple,
                                foregroundColor: AppColors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28),
                                ),
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Save check-in',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Recent Check-ins Timeline below
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'RECENT CHECK-INS',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                            letterSpacing: 1.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_isLoadingHistory)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.deepPurple,
                              ),
                            ),
                          )
                        else if (_entries.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'Your logged moods and reflections will appear here.',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          )
                        else
                          Column(
                            children: _entries.map((MoodEntry entry) {
                              return Column(
                                children: [
                                  const Divider(
                                    height: 1,
                                    color: AppColors.borderSoft,
                                  ),
                                  InkWell(
                                    onTap: () => _openEntryDetail(entry),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: entry.preset.backdropColor,
                                            ),
                                            alignment: Alignment.center,
                                            child: Icon(
                                              entry.preset.icon,
                                              size: 20,
                                              color: entry.preset.accentColor,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        '${entry.moodLabel} • ${entry.intensity}/10',
                                                        style: const TextStyle(
                                                          fontSize: 14.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: AppColors
                                                              .deepNavy,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      _formatRelativeDate(
                                                        entry.createdAt,
                                                      ),
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        color:
                                                            AppColors.textMuted,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                if (entry.sentimentLabel !=
                                                    null) ...[
                                                  const SizedBox(height: 5),
                                                  Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: entry
                                                              .needsSupportGuidance
                                                          ? const Color(
                                                              0xFFF9E4E7,
                                                            )
                                                          : AppColors
                                                              .lavenderLight,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        10,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      entry.sentimentLabel!,
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: entry
                                                                .needsSupportGuidance
                                                            ? const Color(
                                                                0xFF9F3B4B,
                                                              )
                                                            : AppColors
                                                                .deepPurple,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                                if (entry.journalText
                                                    .isNotEmpty) ...[
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    entry.journalText,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13.5,
                                                      color: AppColors
                                                          .textSecondary,
                                                      height: 1.4,
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                      ],
                    ),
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
