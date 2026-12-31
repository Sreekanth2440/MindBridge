import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/assessment/models/wellness_assessment.dart';
import 'package:mindbridge/features/assessment/screens/assessment_screen.dart';
import 'package:mindbridge/features/assessment/services/mock_assessment_service.dart';
import 'package:mindbridge/features/breathing/screens/breathing_session_screen.dart';
import 'package:mindbridge/features/consultants/screens/consultants_screen.dart';
import 'package:mindbridge/features/home/widgets/daily_mood_summary.dart';
import 'package:mindbridge/features/home/widgets/featured_insight_banner.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';
import 'package:mindbridge/features/support/screens/support_resources_screen.dart';

/// Editorial Home Dashboard on a warm cream canvas with distinct visual sections.
class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({
    super.key,
    required this.profile,
    required this.onSelectTab,
    this.selectedMood,
    this.onMoodSelected,
  });

  final UserProfile profile;
  final ValueChanged<int> onSelectTab;
  final String? selectedMood;
  final ValueChanged<String>? onMoodSelected;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  String? _localMood;
  bool _dailyActivityDone = false;

  String? get _effectiveMood => widget.selectedMood ?? _localMood;

  String get _firstName {
    final List<String> parts = widget.profile.fullName.trim().split(' ');
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'Friend';
  }

  String get _timeGreeting {
    final int hour = DateTime.now().hour;
    if (hour < 12) return 'GOOD MORNING';
    if (hour < 17) return 'GOOD AFTERNOON';
    return 'GOOD EVENING';
  }

  Future<void> _openBreathingSession() async {
    final bool? completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const BreathingSessionScreen(),
      ),
    );
    if (completed == true && mounted) {
      setState(() => _dailyActivityDone = true);
    }
  }

  Future<void> _openAssessment() async {
    await Navigator.of(context).push<AssessmentResult>(
      MaterialPageRoute<AssessmentResult>(
        builder: (_) => AssessmentScreen(
          userId: widget.profile.userId,
          onNavigateTab: widget.onSelectTab,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _openSupportResources() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SupportResourcesScreen(),
      ),
    );
  }

  void _openConsultants() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConsultantsScreen(userId: widget.profile.userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String primaryGoal = widget.profile.wellnessGoals.isNotEmpty
        ? widget.profile.wellnessGoals.first
        : 'Manage Stress';

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Open personalized greeting directly on warm cream canvas
                _GreetingHeader(
                  timeLabel: _timeGreeting,
                  firstName: _firstName,
                  focusLabel: widget.profile.currentFocus,
                  initials: widget.profile.initials,
                  onAvatarTap: () => widget.onSelectTab(4),
                ),
                const SizedBox(height: 22),

                // 2. Soft lavender interactive mood pulse band
                DailyMoodSummary(
                  selectedMood: _effectiveMood,
                  onMoodSelected: (String mood) {
                    setState(() => _localMood = mood);
                    widget.onMoodSelected?.call(mood);
                  },
                  onOpenMoodTab: () => widget.onSelectTab(1),
                ),
                const SizedBox(height: 20),

                // 3. High-contrast deep navy featured wellness insight
                FeaturedInsightBanner(
                  primaryGoal: primaryGoal,
                  onReflectTap: () => widget.onSelectTab(2),
                ),
                const SizedBox(height: 24),

                // 4. Quick access asymmetric shortcut grid (no repetitive white cards)
                const Text(
                  'Quick Access',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepNavy,
                  ),
                ),
                const SizedBox(height: 12),
                _QuickAccessGrid(
                  onMoodTap: () => widget.onSelectTab(1),
                  onCompanionTap: () => widget.onSelectTab(2),
                  onInsightsTap: () => widget.onSelectTab(3),
                  onBreatheTap: _openBreathingSession,
                ),
                const SizedBox(height: 26),

                // 5. Open hairline-separated daily wellness activity row
                _DailyActivitySection(
                  isCompleted: _dailyActivityDone,
                  preferredTime: widget.profile.preferredCheckInTime,
                  onToggle: () {
                    setState(() => _dailyActivityDone = !_dailyActivityDone);
                  },
                ),
                const SizedBox(height: 18),

                // 6. Wellness Check-in, Professional Care & Emergency Support links
                _AssessmentPromptRow(
                  latestResult: MockAssessmentService.instance
                      .getLatestResult(widget.profile.userId),
                  onTap: _openAssessment,
                ),
                const SizedBox(height: 12),
                _ConsultantsPromptRow(onTap: _openConsultants),
                const SizedBox(height: 14),
                Center(
                  child: Material(
                    color: AppColors.tealLight,
                    borderRadius: BorderRadius.circular(24),
                    child: InkWell(
                      onTap: _openSupportResources,
                      borderRadius: BorderRadius.circular(24),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.health_and_safety_outlined,
                              size: 17,
                              color: AppColors.teal,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Support & Helplines',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.teal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Quiet disclaimer footer
                const Text(
                  'MindBridge supports everyday emotional wellness and is not a '
                  'replacement for professional healthcare or emergency services.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                    height: 1.45,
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

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({
    required this.timeLabel,
    required this.firstName,
    required this.focusLabel,
    required this.initials,
    required this.onAvatarTap,
  });

  final String timeLabel;
  final String firstName;
  final String focusLabel;
  final String initials;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                timeLabel,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teal,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Hello, $firstName.',
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepNavy,
                  letterSpacing: -0.8,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                focusLabel,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: onAvatarTap,
          child: Container(
            width: 50,
            height: 50,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.lavender, AppColors.tealSoft],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepNavy.withValues(alpha: 0.14),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.deepNavy,
              ),
              alignment: Alignment.center,
              child: Text(
                initials,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid({
    required this.onMoodTap,
    required this.onCompanionTap,
    required this.onInsightsTap,
    required this.onBreatheTap,
  });

  final VoidCallback onMoodTap;
  final VoidCallback onCompanionTap;
  final VoidCallback onInsightsTap;
  final VoidCallback onBreatheTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _QuickAccessTile(
                title: 'Log Mood',
                subtitle: 'Check in & journal',
                icon: Icons.edit_note_rounded,
                backgroundColor: AppColors.white,
                iconBgColor: AppColors.lavenderLight,
                iconColor: AppColors.deepPurple,
                onTap: onMoodTap,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAccessTile(
                title: 'AI Support',
                subtitle: 'Talk it through',
                icon: Icons.chat_bubble_outline_rounded,
                backgroundColor: AppColors.tealLight,
                iconBgColor: AppColors.white,
                iconColor: AppColors.teal,
                onTap: onCompanionTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickAccessTile(
                title: 'Breathe',
                subtitle: '3-min calm reset',
                icon: Icons.air_rounded,
                backgroundColor: AppColors.warmSand,
                iconBgColor: AppColors.white,
                iconColor: AppColors.deepNavy,
                onTap: onBreatheTap,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAccessTile(
                title: 'Insights',
                subtitle: 'Mood patterns',
                icon: Icons.insights_rounded,
                backgroundColor: AppColors.white,
                iconBgColor: AppColors.tealLight,
                iconColor: AppColors.teal,
                onTap: onInsightsTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickAccessTile extends StatelessWidget {
  const _QuickAccessTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.iconBgColor,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final Color iconBgColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.borderSoft.withValues(alpha: 0.45),
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: 0.045),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                        ),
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

/// Hairline-separated activity row directly on the warm cream background.
class _DailyActivitySection extends StatelessWidget {
  const _DailyActivitySection({
    required this.isCompleted,
    required this.preferredTime,
    required this.onToggle,
  });

  final bool isCompleted;
  final String preferredTime;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daily Wellness Activity',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(height: 10),
        const Divider(height: 1, color: AppColors.borderSoft),
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? AppColors.teal : Colors.transparent,
                    border: Border.all(
                      color: isCompleted ? AppColors.teal : AppColors.deepPurple,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_rounded : Icons.play_arrow_rounded,
                    color: isCompleted ? AppColors.white : AppColors.deepPurple,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '3-Minute Grounding Pause',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepNavy,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isCompleted
                            ? 'Completed for your $preferredTime routine.'
                            : 'Scheduled for your $preferredTime routine • Tap to complete',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.borderSoft),
      ],
    );
  }
}

class _AssessmentPromptRow extends StatelessWidget {
  const _AssessmentPromptRow({
    required this.latestResult,
    required this.onTap,
  });

  final AssessmentResult? latestResult;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmSand,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.borderSoft.withValues(alpha: 0.45),
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepPurple.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 21,
                    color: AppColors.deepPurple,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Stress & Wellness Check-in',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        latestResult == null
                            ? '6-question check-in with personalized tips'
                            : 'Latest: ${latestResult!.levelTitle} • Tap to retake',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: AppColors.deepNavy,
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

class _ConsultantsPromptRow extends StatelessWidget {
  const _ConsultantsPromptRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.borderSoft.withValues(alpha: 0.45),
          width: 0.9,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepNavy.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.tealLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.medical_services_outlined,
                    size: 21,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Consultant Directory',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepNavy,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Browse mental health professionals in Kerala',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.tealLight.withValues(alpha: 0.65),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: AppColors.teal,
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
