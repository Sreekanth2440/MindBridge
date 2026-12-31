import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';

/// Verification status managed via Django Admin once backend is connected.
enum VerificationStatus {
  verified,
  pendingReview,
  demonstrationSample,
}

/// Supported mental health professional categories in MindBridge.
class ConsultantCategories {
  ConsultantCategories._();

  static const String all = 'All';
  static const String clinicalPsychologists = 'Clinical Psychologists';
  static const String psychiatrists = 'Psychiatrists';
  static const String psychiatricSocialWorkers = 'Psychiatric Social Workers';
  static const String mentalHealthNurses = 'Mental Health Nurses';
  static const String qualifiedCounsellors = 'Qualified Counsellors';

  static const List<String> values = [
    all,
    clinicalPsychologists,
    psychiatrists,
    psychiatricSocialWorkers,
    mentalHealthNurses,
    qualifiedCounsellors,
  ];
}

/// Kerala districts supported for regional filtering.
class KeralaDistricts {
  KeralaDistricts._();

  static const String all = 'All Districts';

  static const List<String> values = [
    all,
    'Thiruvananthapuram',
    'Kollam',
    'Pathanamthitta',
    'Alappuzha',
    'Kottayam',
    'Idukki',
    'Ernakulam',
    'Thrissur',
    'Palakkad',
    'Malappuram',
    'Kozhikode',
    'Wayanad',
    'Kannur',
    'Kasaragod',
  ];
}

/// Languages supported for filtering mental health professionals.
class ConsultantLanguages {
  ConsultantLanguages._();

  static const String all = 'All Languages';

  static const List<String> values = [
    all,
    'Malayalam',
    'English',
    'Hindi',
    'Tamil',
    'Kannada',
  ];
}

/// Represents a mental health professional profile in the directory.
///
/// Structured to map directly to future Django REST Framework + MySQL models.
class Consultant {
  const Consultant({
    required this.id,
    required this.fullName,
    required this.category,
    required this.qualifications,
    required this.credentialsLabel,
    required this.specialization,
    required this.experienceYears,
    required this.institution,
    required this.district,
    required this.languages,
    required this.bio,
    required this.focusAreas,
    required this.verificationStatus,
    required this.isDemoData,
    required this.accentColor,
  });

  final String id;
  final String fullName;
  final String category;
  final String qualifications;
  final String credentialsLabel;
  final String specialization;
  final int experienceYears;
  final String? institution;
  final String district;
  final List<String> languages;
  final String bio;
  final List<String> focusAreas;
  final VerificationStatus verificationStatus;
  final bool isDemoData;
  final Color accentColor;

  String get initials {
    final List<String> parts = fullName
        .replaceAll('Dr. ', '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'MB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get verificationBadgeText {
    switch (verificationStatus) {
      case VerificationStatus.verified:
        return 'Verified Professional';
      case VerificationStatus.pendingReview:
        return 'Verification Pending';
      case VerificationStatus.demonstrationSample:
        return 'Demo Sample • Unverified';
    }
  }

  String get languagesSummary => languages.join(', ');

  /// Maps from future Django REST JSON payloads.
  factory Consultant.fromJson(Map<String, dynamic> json) {
    final String statusRaw = (json['verification_status'] as String?) ?? '';
    final VerificationStatus status = switch (statusRaw) {
      'verified' => VerificationStatus.verified,
      'pending_review' => VerificationStatus.pendingReview,
      _ => VerificationStatus.demonstrationSample,
    };

    return Consultant(
      id: json['id'].toString(),
      fullName: (json['full_name'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      qualifications: (json['qualifications'] as String?) ?? '',
      credentialsLabel: (json['credentials_label'] as String?) ?? '',
      specialization: (json['specialization'] as String?) ?? '',
      experienceYears: (json['experience_years'] as int?) ?? 0,
      institution: json['institution'] as String?,
      district: (json['district'] as String?) ?? '',
      languages: List<String>.from(
        (json['languages'] as List<dynamic>?) ?? const <String>[],
      ),
      bio: (json['bio'] as String?) ?? '',
      focusAreas: List<String>.from(
        (json['focus_areas'] as List<dynamic>?) ?? const <String>[],
      ),
      verificationStatus: status,
      isDemoData: (json['is_demo_data'] as bool?) ?? false,
      accentColor: AppColors.deepNavy,
    );
  }
}
