import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/utils/form_validators.dart';
import 'package:mindbridge/core/widgets/mindbridge_button.dart';
import 'package:mindbridge/core/widgets/mindbridge_text_field.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';
import 'package:mindbridge/features/profile/services/mock_profile_service.dart';
import 'package:mindbridge/features/profile/widgets/profile_preference_selectors.dart';

/// Allows the user to update their name and wellness preferences.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.profile,
  });

  final UserProfile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  late String _ageGroup;
  late String _currentFocus;
  late List<String> _wellnessGoals;
  late String _preferredCheckInTime;
  late String _supportStyle;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.fullName);
    _ageGroup = widget.profile.ageGroup;
    _currentFocus = widget.profile.currentFocus;
    _wellnessGoals = List<String>.from(widget.profile.wellnessGoals);
    _preferredCheckInTime = widget.profile.preferredCheckInTime;
    _supportStyle = widget.profile.supportStyle;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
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
      if (_wellnessGoals.contains(goal)) {
        _wellnessGoals.remove(goal);
      } else if (_wellnessGoals.length >= 3) {
        _showMessage('You can keep up to 3 active wellness goals.');
      } else {
        _wellnessGoals.add(goal);
      }
    });
  }

  Future<void> _saveChanges() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_wellnessGoals.isEmpty) {
      _showMessage('Please keep at least 1 wellness goal selected.');
      return;
    }

    setState(() => _isSaving = true);
    final UserProfile updated = await MockProfileService.instance.saveProfile(
      widget.profile.copyWith(
        fullName: _nameController.text.trim(),
        ageGroup: _ageGroup,
        currentFocus: _currentFocus,
        wellnessGoals: List<String>.unmodifiable(_wellnessGoals),
        preferredCheckInTime: _preferredCheckInTime,
        supportStyle: _supportStyle,
      ),
    );

    if (!mounted) return;
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MindBridgeTextField(
                      controller: _nameController,
                      label: 'Full name',
                      hintText: 'Your display name',
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.done,
                      validator: FormValidators.validateFullName,
                    ),
                    const SizedBox(height: 22),
                    SingleChoiceGroup(
                      title: 'Age group',
                      options: ProfileOptions.ageGroups,
                      selectedValue: _ageGroup,
                      onSelected: (String value) {
                        setState(() => _ageGroup = value);
                      },
                    ),
                    const SizedBox(height: 22),
                    SingleChoiceGroup(
                      title: 'Current focus',
                      options: ProfileOptions.currentFocuses,
                      selectedValue: _currentFocus,
                      useTealAccent: true,
                      onSelected: (String value) {
                        setState(() => _currentFocus = value);
                      },
                    ),
                    const SizedBox(height: 22),
                    WellnessGoalsGroup(
                      selectedGoals: _wellnessGoals,
                      onToggleGoal: _toggleGoal,
                      title: 'Wellness goals',
                    ),
                    const SizedBox(height: 22),
                    SingleChoiceGroup(
                      title: 'Preferred check-in time',
                      options: ProfileOptions.checkInTimes,
                      selectedValue: _preferredCheckInTime,
                      useTealAccent: true,
                      onSelected: (String value) {
                        setState(() => _preferredCheckInTime = value);
                      },
                    ),
                    const SizedBox(height: 22),
                    SingleChoiceGroup(
                      title: 'Support style',
                      options: ProfileOptions.supportStyles,
                      selectedValue: _supportStyle,
                      onSelected: (String value) {
                        setState(() => _supportStyle = value);
                      },
                    ),
                    const SizedBox(height: 28),
                    MindBridgeButton(
                      label: 'Save Changes',
                      icon: Icons.check_rounded,
                      isLoading: _isSaving,
                      onPressed: _saveChanges,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
