import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/widgets/mindbridge_button.dart';
import 'package:mindbridge/features/mood/models/mood_entry.dart';
import 'package:mindbridge/features/mood/services/mock_mood_service.dart';

/// Dedicated distraction-free journaling screen on a warm cream writing canvas.
class MoodJournalScreen extends StatefulWidget {
  const MoodJournalScreen({
    super.key,
    required this.userId,
    required this.preset,
    required this.intensity,
    required this.factors,
  });

  final String userId;
  final MoodPreset preset;
  final int intensity;
  final List<String> factors;

  @override
  State<MoodJournalScreen> createState() => _MoodJournalScreenState();
}

class _MoodJournalScreenState extends State<MoodJournalScreen> {
  static const List<String> _prompts = [
    'What contributed most to how you feel right now?',
    'What is taking up most of your headspace today?',
    'What is one small thing that helped you feel grounded recently?',
    'What do you need most over the next few hours?',
  ];

  final TextEditingController _journalController = TextEditingController();
  int _promptIndex = 0;
  bool _isSaving = false;

  @override
  void dispose() {
    _journalController.dispose();
    super.dispose();
  }

  int get _wordCount {
    final String text = _journalController.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  void _cyclePrompt() {
    setState(() => _promptIndex = (_promptIndex + 1) % _prompts.length);
  }

  Future<void> _saveJournal() async {
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    final MoodEntry entry = await MockMoodService.instance.addEntry(
      userId: widget.userId,
      moodLabel: widget.preset.label,
      intensity: widget.intensity,
      factors: widget.factors,
      journalText: _journalController.text,
    );

    if (!mounted) return;
    Navigator.of(context).pop(entry);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: AppColors.warmCream,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.deepNavy,
          ),
          onPressed: _isSaving ? null : () => Navigator.of(context).maybePop(),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: widget.preset.backdropColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.preset.icon,
                size: 16,
                color: widget.preset.accentColor,
              ),
              const SizedBox(width: 6),
              Text(
                '${widget.preset.label} • ${widget.intensity}/10',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepNavy,
                ),
              ),
            ],
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'REFLECTION PROMPT',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.teal,
                                  letterSpacing: 1.3,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: _cyclePrompt,
                              icon: const Icon(
                                Icons.refresh_rounded,
                                size: 16,
                              ),
                              label: const Text('New prompt'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.deepPurple,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _prompts[_promptIndex],
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepNavy,
                            height: 1.3,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (widget.factors.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: widget.factors.map((String factor) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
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
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 18),
                        const Divider(height: 1, color: AppColors.borderSoft),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _journalController,
                          maxLines: null,
                          minLines: 8,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.deepNavy,
                            height: 1.65,
                          ),
                          decoration: const InputDecoration(
                            hintText:
                                'Write freely... No judgment, just your thoughts.',
                            hintStyle: TextStyle(
                              fontSize: 15.5,
                              color: AppColors.textMuted,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '$_wordCount words',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 13.5,
                                color: AppColors.teal,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Private reflection',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      MindBridgeButton(
                        label: 'Save Reflection',
                        icon: Icons.check_rounded,
                        primaryColor: AppColors.deepNavy,
                        isLoading: _isSaving,
                        onPressed: _saveJournal,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
