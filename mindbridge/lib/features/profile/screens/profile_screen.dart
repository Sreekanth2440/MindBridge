import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/auth/models/auth_user.dart';
import 'package:mindbridge/features/consultants/screens/consultants_screen.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';
import 'package:mindbridge/features/profile/screens/edit_profile_screen.dart';
import 'package:mindbridge/features/profile/screens/onboarding_screen.dart';
import 'package:mindbridge/features/profile/services/mock_profile_service.dart';
import 'package:mindbridge/features/support/screens/support_resources_screen.dart';
import 'package:mindbridge/features/welcome/welcome_screen.dart';

/// Clean account management, personal preferences, and privacy settings screen.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    this.initialProfile,
    this.embeddedInShell = false,
    this.onProfileUpdated,
  });

  final AuthUser user;
  final UserProfile? initialProfile;
  final bool embeddedInShell;
  final ValueChanged<UserProfile>? onProfileUpdated;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _profile;
  bool _isLoading = true;
  bool _dailyRemindersEnabled = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialProfile != null) {
      _profile = widget.initialProfile;
      _isLoading = false;
    } else {
      _loadProfile();
    }
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialProfile != null &&
        widget.initialProfile != oldWidget.initialProfile) {
      _profile = widget.initialProfile;
      _isLoading = false;
    }
  }

  Future<void> _loadProfile() async {
    final UserProfile loaded =
        await MockProfileService.instance.getProfile(widget.user);
    if (!mounted) return;
    setState(() {
      _profile = loaded;
      _isLoading = false;
    });
  }

  Future<void> _openEditProfile() async {
    final UserProfile? current = _profile;
    if (current == null) return;

    final UserProfile? updated = await Navigator.of(context).push<UserProfile>(
      MaterialPageRoute<UserProfile>(
        builder: (_) => EditProfileScreen(profile: current),
      ),
    );

    if (updated != null && mounted) {
      setState(() => _profile = updated);
      widget.onProfileUpdated?.call(updated);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Profile updated.'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.deepNavy,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
    }
  }

  void _revisitOnboarding() {
    final UserProfile? current = _profile;
    if (current == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OnboardingScreen(
          user: widget.user,
          initialProfile: current,
        ),
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Privacy & Data Protection',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
            ),
          ),
          content: const Text(
            'Your mood logs and personal reflections are private to your '
            'account. Currently, data is stored locally in session memory for '
            'prototyping and will be secured in your Django + PostgreSQL '
            'backend with token authentication.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Got it'),
            ),
          ],
        );
      },
    );
  }

  void _logOut() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final UserProfile? profile = _profile;

    final Widget content = SafeArea(
      child: _isLoading || profile == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.softPurple),
            )
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Open account header on warm cream canvas
                      _AccountHeader(
                        profile: profile,
                        onEditTap: _openEditProfile,
                      ),
                      const SizedBox(height: 26),

                      // Wellness goals inline tags
                      const _SectionTitle('WELLNESS FOCUS'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: profile.wellnessGoals.map((String goal) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lavenderLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              goal,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.deepPurple,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 26),

                      // Hairline-divided personal preferences (no boxy card)
                      const _SectionTitle('PERSONAL PREFERENCES'),
                      const SizedBox(height: 8),
                      const Divider(height: 1, color: AppColors.borderSoft),
                      _PreferenceRow(
                        label: 'Age Group',
                        value: profile.ageGroup,
                      ),
                      const Divider(height: 1, color: AppColors.borderSoft),
                      _PreferenceRow(
                        label: 'Current Focus',
                        value: profile.currentFocus,
                      ),
                      const Divider(height: 1, color: AppColors.borderSoft),
                      _PreferenceRow(
                        label: 'Check-in Rhythm',
                        value: profile.preferredCheckInTime,
                      ),
                      const Divider(height: 1, color: AppColors.borderSoft),
                      _PreferenceRow(
                        label: 'Support Style',
                        value: profile.supportStyle,
                      ),
                      const Divider(height: 1, color: AppColors.borderSoft),

                      const SizedBox(height: 26),
                      const _SectionTitle('ACCOUNT, PRIVACY & SETTINGS'),
                      const SizedBox(height: 10),
                      Material(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(22),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            _SettingsActionTile(
                              icon: Icons.edit_outlined,
                              title: 'Edit Profile',
                              subtitle: 'Update your name & preferences',
                              onTap: _openEditProfile,
                            ),
                            const Divider(
                              height: 1,
                              indent: 56,
                              color: AppColors.borderSoft,
                            ),
                            _SettingsActionTile(
                              icon: Icons.tune_rounded,
                              title: 'Revisit Onboarding',
                              subtitle: 'Walk through setup steps again',
                              onTap: _revisitOnboarding,
                            ),
                            const Divider(
                              height: 1,
                              indent: 56,
                              color: AppColors.borderSoft,
                            ),
                            SwitchListTile(
                              value: _dailyRemindersEnabled,
                              onChanged: (bool value) {
                                setState(() => _dailyRemindersEnabled = value);
                              },
                              secondary: const Icon(
                                Icons.notifications_none_rounded,
                                color: AppColors.teal,
                              ),
                              activeThumbColor: AppColors.teal,
                              title: const Text(
                                'Check-in Reminders',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepNavy,
                                ),
                              ),
                              subtitle: Text(
                                '${profile.preferredCheckInTime} gentle nudge',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const Divider(
                              height: 1,
                              indent: 56,
                              color: AppColors.borderSoft,
                            ),
                            _SettingsActionTile(
                              icon: Icons.bookmark_outline_rounded,
                              title: 'Saved Consultants',
                              subtitle: 'View your bookmarked professionals',
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ConsultantsScreen(
                                      userId: widget.user.id,
                                      initialSavedOnly: true,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Divider(
                              height: 1,
                              indent: 56,
                              color: AppColors.borderSoft,
                            ),
                            _SettingsActionTile(
                              icon: Icons.health_and_safety_outlined,
                              title: 'Support & Helplines',
                              subtitle: '24/7 crisis & counseling resources',
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const SupportResourcesScreen(),
                                  ),
                                );
                              },
                            ),
                            const Divider(
                              height: 1,
                              indent: 56,
                              color: AppColors.borderSoft,
                            ),
                            _SettingsActionTile(
                              icon: Icons.lock_outline_rounded,
                              title: 'Privacy & Security',
                              subtitle: 'Manage data and safety settings',
                              onTap: _showPrivacyDialog,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Clean log out action
                      TextButton.icon(
                        onPressed: _logOut,
                        icon: const Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: Color(0xFFB35D6A),
                        ),
                        label: const Text(
                          'Log Out',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFB35D6A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );

    if (widget.embeddedInShell) {
      return Container(color: AppColors.warmCream, child: content);
    }

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: AppColors.warmCream,
        surfaceTintColor: Colors.transparent,
        title: const Text('Profile'),
      ),
      body: content,
    );
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({
    required this.profile,
    required this.onEditTap,
  });

  final UserProfile profile;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.deepNavy,
          ),
          alignment: Alignment.center,
          child: Text(
            profile.initials,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.fullName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.deepNavy,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                profile.email,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Edit Profile',
          onPressed: onEditTap,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.white,
            foregroundColor: AppColors.deepNavy,
          ),
          icon: const Icon(Icons.edit_outlined, size: 20),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 1.3,
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.deepNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  const _SettingsActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.deepPurple),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: AppColors.deepNavy,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12.5,
          color: AppColors.textSecondary,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
      ),
    );
  }
}
