import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/widgets/mindbridge_button.dart';
import 'package:mindbridge/core/widgets/mindbridge_logo.dart';
import 'package:mindbridge/features/auth/models/auth_user.dart';
import 'package:mindbridge/features/navigation/main_shell_screen.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';
import 'package:mindbridge/features/profile/services/mock_profile_service.dart';
import 'package:mindbridge/features/profile/widgets/profile_preference_selectors.dart';
import 'package:mindbridge/features/profile/widgets/step_progress_bar.dart';

/// Three-step guided onboarding flow to personalize a new user's wellness space.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.user,
    this.initialProfile,
  });

  final AuthUser user;
  final UserProfile? initialProfile;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const int _totalSteps = 3;

  int _currentStep = 1;
  bool _isSaving = false;

  late String _selectedAgeGroup;
  late String _selectedFocus;
  late List<String> _selectedGoals;
  late String _selectedCheckInTime;
  late String _selectedSupportStyle;

  @override
  void initState() {
    super.initState();
    final UserProfile? existing = widget.initialProfile;
    _selectedAgeGroup = existing?.ageGroup ?? ProfileOptions.ageGroups[1];
    _selectedFocus = existing?.currentFocus ?? ProfileOptions.currentFocuses[0];
    _selectedGoals = existing != null && existing.wellnessGoals.isNotEmpty
        ? List<String>.from(existing.wellnessGoals)
        : <String>['Manage Stress', 'Track Daily Moods'];
    _selectedCheckInTime =
        existing?.preferredCheckInTime ?? ProfileOptions.checkInTimes[2];
    _selectedSupportStyle =
        existing?.supportStyle ?? ProfileOptions.supportStyles[0];
  }

  String get _firstName {
    final List<String> parts = widget.user.fullName.trim().split(' ');
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'there';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  void _toggleGoal(String goal) {
    setState(() {
      if (_selectedGoals.contains(goal)) {
        _selectedGoals.remove(goal);
      } else if (_selectedGoals.length >= 3) {
        _showMessage('You can choose up to 3 focus goals for now.');
      } else {
        _selectedGoals.add(goal);
      }
    });
  }

  void _handleBack() {
    if (_currentStep > 1) {
      setState(() => _currentStep -= 1);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleNext() async {
    if (_currentStep == 2 && _selectedGoals.isEmpty) {
      _showMessage('Please pick at least 1 wellness goal to continue.');
      return;
    }

    if (_currentStep < _totalSteps) {
      setState(() => _currentStep += 1);
      return;
    }

    setState(() => _isSaving = true);
    final UserProfile savedProfile = await MockProfileService.instance.saveProfile(
      UserProfile(
        userId: widget.user.id,
        fullName: widget.initialProfile?.fullName ?? widget.user.fullName,
        email: widget.user.email,
        ageGroup: _selectedAgeGroup,
        currentFocus: _selectedFocus,
        wellnessGoals: List<String>.unmodifiable(_selectedGoals),
        preferredCheckInTime: _selectedCheckInTime,
        supportStyle: _selectedSupportStyle,
        onboardingCompleted: true,
      ),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => MainShellScreen(
          user: widget.user,
          initialProfile: savedProfile,
        ),
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canGoBack = _currentStep > 1 || Navigator.of(context).canPop();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const MindBridgeLogo(
                              badgeSize: 34,
                              fontSize: 19,
                              axis: Axis.horizontal,
                            ),
                            if (canGoBack)
                              TextButton.icon(
                                onPressed: _isSaving ? null : _handleBack,
                                icon: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 15,
                                ),
                                label: const Text('Back'),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        StepProgressBar(
                          currentStep: _currentStep,
                          totalSteps: _totalSteps,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: _buildStepBody(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                    child: MindBridgeButton(
                      label: _currentStep == _totalSteps
                          ? 'Finish Setup'
                          : 'Continue',
                      icon: _currentStep == _totalSteps
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                      isLoading: _isSaving,
                      onPressed: _handleNext,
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

  Widget _buildStepBody() {
    switch (_currentStep) {
      case 1:
        return Column(
          key: const ValueKey<int>(1),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hi $_firstName, let’s personalize your space',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 24,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sharing a little context helps MindBridge tailor reflections '
              'and daily support for your routine.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            SingleChoiceGroup(
              title: 'Your age group',
              options: ProfileOptions.ageGroups,
              selectedValue: _selectedAgeGroup,
              onSelected: (String value) {
                setState(() => _selectedAgeGroup = value);
              },
            ),
            const SizedBox(height: 24),
            SingleChoiceGroup(
              title: 'What best describes you right now?',
              options: ProfileOptions.currentFocuses,
              selectedValue: _selectedFocus,
              useTealAccent: true,
              onSelected: (String value) {
                setState(() => _selectedFocus = value);
              },
            ),
          ],
        );
      case 2:
        return Column(
          key: const ValueKey<int>(2),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What brings you to MindBridge?',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 24,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose the areas where you would like gentle guidance and '
              'emotional tracking.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            WellnessGoalsGroup(
              selectedGoals: _selectedGoals,
              onToggleGoal: _toggleGoal,
            ),
          ],
        );
      default:
        return Column(
          key: const ValueKey<int>(3),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Set your daily rhythm',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: 24,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'You can update your check-in preference and support style '
              'anytime in your profile.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            SingleChoiceGroup(
              title: 'Preferred mood check-in time',
              options: ProfileOptions.checkInTimes,
              selectedValue: _selectedCheckInTime,
              useTealAccent: true,
              onSelected: (String value) {
                setState(() => _selectedCheckInTime = value);
              },
            ),
            const SizedBox(height: 24),
            SingleChoiceGroup(
              title: 'How should MindBridge support you?',
              options: ProfileOptions.supportStyles,
              selectedValue: _selectedSupportStyle,
              onSelected: (String value) {
                setState(() => _selectedSupportStyle = value);
              },
            ),
          ],
        );
    }
  }
}
