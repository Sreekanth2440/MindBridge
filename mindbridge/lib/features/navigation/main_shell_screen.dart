import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/auth/models/auth_user.dart';
import 'package:mindbridge/features/companion/screens/ai_companion_screen.dart';
import 'package:mindbridge/features/home/screens/home_dashboard_screen.dart';
import 'package:mindbridge/features/insights/screens/insights_screen.dart';
import 'package:mindbridge/features/mood/models/mood_entry.dart';
import 'package:mindbridge/features/mood/screens/mood_tracking_screen.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';
import 'package:mindbridge/features/profile/screens/profile_screen.dart';
import 'package:mindbridge/features/profile/services/mock_profile_service.dart';

/// Main authenticated shell holding the 5-tab bottom navigation bar.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.user,
    this.initialProfile,
  });

  final AuthUser user;
  final UserProfile? initialProfile;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  UserProfile? _profile;
  String? _todayMoodLabel;
  int _moodRefreshToken = 0;

  @override
  void initState() {
    super.initState();
    _profile = widget.initialProfile;
    if (_profile == null) {
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    final UserProfile loaded =
        await MockProfileService.instance.getProfile(widget.user);
    if (!mounted) return;
    setState(() => _profile = loaded);
  }

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _handleProfileUpdated(UserProfile updated) {
    setState(() => _profile = updated);
  }

  void _handleQuickMoodSelected(String moodLabel) {
    setState(() => _todayMoodLabel = moodLabel);
  }

  void _handleMoodLogged(MoodEntry entry) {
    setState(() {
      _todayMoodLabel = entry.moodLabel;
      _moodRefreshToken += 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final UserProfile? profile = _profile;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.warmCream,
        body: profile == null
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.softPurple),
              )
            : IndexedStack(
                index: _currentIndex,
                children: [
                  HomeDashboardScreen(
                    profile: profile,
                    onSelectTab: _selectTab,
                    selectedMood: _todayMoodLabel,
                    onMoodSelected: _handleQuickMoodSelected,
                  ),
                  MoodTrackingScreen(
                    userId: widget.user.id,
                    initialMoodLabel: _todayMoodLabel,
                    onMoodLogged: _handleMoodLogged,
                  ),
                  AiCompanionScreen(
                    profile: profile,
                    currentMood: _todayMoodLabel,
                  ),
                  InsightsScreen(
                    userId: widget.user.id,
                    refreshToken: _moodRefreshToken,
                  ),
                  ProfileScreen(
                    user: widget.user,
                    initialProfile: profile,
                    embeddedInShell: true,
                    onProfileUpdated: _handleProfileUpdated,
                  ),
                ],
              ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            border: const Border(
              top: BorderSide(color: AppColors.borderSoft, width: 0.7),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepNavy.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.mood_outlined),
                selectedIcon: Icon(Icons.mood_rounded),
                label: 'Mood',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(Icons.auto_awesome),
                label: 'AI Companion',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_rounded),
                selectedIcon: Icon(Icons.bar_chart_rounded),
                label: 'Insights',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
