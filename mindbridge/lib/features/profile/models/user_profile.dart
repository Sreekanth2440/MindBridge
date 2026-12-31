/// Represents a user's wellness preferences and onboarding profile.
///
/// Mirrors the future Django REST Framework `UserProfile` serializer fields.
class UserProfile {
  const UserProfile({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.ageGroup,
    required this.currentFocus,
    required this.wellnessGoals,
    required this.preferredCheckInTime,
    required this.supportStyle,
    required this.onboardingCompleted,
  });

  final String userId;
  final String fullName;
  final String email;
  final String ageGroup;
  final String currentFocus;
  final List<String> wellnessGoals;
  final String preferredCheckInTime;
  final String supportStyle;
  final bool onboardingCompleted;

  UserProfile copyWith({
    String? fullName,
    String? ageGroup,
    String? currentFocus,
    List<String>? wellnessGoals,
    String? preferredCheckInTime,
    String? supportStyle,
    bool? onboardingCompleted,
  }) {
    return UserProfile(
      userId: userId,
      fullName: fullName ?? this.fullName,
      email: email,
      ageGroup: ageGroup ?? this.ageGroup,
      currentFocus: currentFocus ?? this.currentFocus,
      wellnessGoals: wellnessGoals ?? this.wellnessGoals,
      preferredCheckInTime: preferredCheckInTime ?? this.preferredCheckInTime,
      supportStyle: supportStyle ?? this.supportStyle,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  /// Extracts up to two uppercase initials for the profile avatar badge.
  String get initials {
    final List<String> parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'MB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Curated option lists used across Onboarding and Edit Profile screens.
class ProfileOptions {
  ProfileOptions._();

  static const List<String> ageGroups = [
    '16–18 (High School)',
    '18–22 (Undergraduate)',
    '23–26 (Postgraduate)',
    '27+ (Young Adult)',
  ];

  static const List<String> currentFocuses = [
    'University / College',
    'Final-Year Project / Thesis',
    'Preparing for Exams',
    'Working Professional',
  ];

  static const List<String> wellnessGoals = [
    'Manage Stress',
    'Track Daily Moods',
    'Reduce Anxiety',
    'Improve Sleep',
    'Build Mindfulness',
    'Journal Consistently',
  ];

  static const List<String> checkInTimes = [
    'Morning',
    'Afternoon',
    'Evening',
    'Night',
  ];

  static const List<String> supportStyles = [
    'Gentle & Encouraging',
    'Practical Tips',
    'Reflective Questions',
  ];
}
