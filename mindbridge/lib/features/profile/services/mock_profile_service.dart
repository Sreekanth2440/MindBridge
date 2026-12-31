import 'package:mindbridge/features/auth/models/auth_user.dart';
import 'package:mindbridge/features/profile/models/user_profile.dart';

/// In-memory mock profile store while the Django REST backend is pending.
///
/// Pre-seeds the demo account so login -> profile works immediately,
/// and persists onboarding/profile edits during the app session.
class MockProfileService {
  MockProfileService._();

  static final MockProfileService instance = MockProfileService._();

  final Map<String, UserProfile> _profiles = {
    'demo-user-001': const UserProfile(
      userId: 'demo-user-001',
      fullName: 'Alex Rivera',
      email: 'demo@mindbridge.app',
      ageGroup: '23–26 (Postgraduate)',
      currentFocus: 'Final-Year Project / Thesis',
      wellnessGoals: [
        'Manage Stress',
        'Track Daily Moods',
        'Build Mindfulness',
      ],
      preferredCheckInTime: 'Evening',
      supportStyle: 'Gentle & Encouraging',
      onboardingCompleted: true,
    ),
  };

  /// Simulates `GET /api/profile/` for the signed-in user.
  Future<UserProfile> getProfile(AuthUser user) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    return _profiles[user.id] ??
        UserProfile(
          userId: user.id,
          fullName: user.fullName,
          email: user.email,
          ageGroup: ProfileOptions.ageGroups[1],
          currentFocus: ProfileOptions.currentFocuses[0],
          wellnessGoals: const [],
          preferredCheckInTime: ProfileOptions.checkInTimes[2],
          supportStyle: ProfileOptions.supportStyles[0],
          onboardingCompleted: false,
        );
  }

  /// Simulates `PUT /api/profile/` or `POST /api/onboarding/`.
  Future<UserProfile> saveProfile(UserProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _profiles[profile.userId] = profile;
    return profile;
  }
}
