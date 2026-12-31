import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/consultants/models/consultant.dart';
import 'package:mindbridge/features/consultants/services/consultant_repository.dart';

/// Local demonstration data implementation of [ConsultantRepository].
///
/// All entries are explicitly marked as demonstration sample profiles
/// (`isDemoData: true`, `VerificationStatus.demonstrationSample`) and will be
/// replaced by Django REST + MySQL data managed via Django Admin.
class MockConsultantService implements ConsultantRepository {
  MockConsultantService._();

  static final MockConsultantService instance = MockConsultantService._();

  final Map<String, Set<String>> _savedIdsByUser = {};

  static const List<Consultant> _demoDirectory = [
    Consultant(
      id: 'demo-cons-01',
      fullName: 'Dr. Sample Clinical Psychologist A',
      category: ConsultantCategories.clinicalPsychologists,
      qualifications: 'M.Phil Clinical Psychology, Ph.D. (Sample Entry)',
      credentialsLabel: 'Sample Credential • Demonstration Only',
      specialization: 'Anxiety, Stress & Academic Adjustment',
      experienceYears: 7,
      institution: 'Sample Community Wellness Centre, Kochi',
      district: 'Ernakulam',
      languages: ['Malayalam', 'English'],
      bio:
          'Demonstration profile representing a Clinical Psychologist '
          'supporting university students with exam stress and emotional '
          'regulation. Real verified profiles will load from Django Admin.',
      focusAreas: [
        'CBT Approaches',
        'Exam & Academic Stress',
        'Emotional Regulation',
      ],
      verificationStatus: VerificationStatus.demonstrationSample,
      isDemoData: true,
      accentColor: AppColors.deepNavy,
    ),
    Consultant(
      id: 'demo-cons-02',
      fullName: 'Dr. Sample Psychiatrist B',
      category: ConsultantCategories.psychiatrists,
      qualifications: 'MBBS, MD Psychiatry (Sample Entry)',
      credentialsLabel: 'Sample Credential • Demonstration Only',
      specialization: 'Mood Disorders & Sleep Medicine',
      experienceYears: 9,
      institution: 'Sample District Mental Health Unit, Kozhikode',
      district: 'Kozhikode',
      languages: ['Malayalam', 'English', 'Hindi'],
      bio:
          'Demonstration profile representing a Psychiatrist providing '
          'clinical evaluation and holistic mental healthcare in northern Kerala.',
      focusAreas: [
        'Sleep Disturbances',
        'Clinical Evaluation',
        'Depressive Symptoms',
      ],
      verificationStatus: VerificationStatus.demonstrationSample,
      isDemoData: true,
      accentColor: AppColors.deepPurple,
    ),
    Consultant(
      id: 'demo-cons-03',
      fullName: 'Sample Psychiatric Social Worker C',
      category: ConsultantCategories.psychiatricSocialWorkers,
      qualifications: 'MSW, M.Phil Psychiatric Social Work (Sample Entry)',
      credentialsLabel: 'Sample Credential • Demonstration Only',
      specialization: 'Family Support & Youth Rehabilitation',
      experienceYears: 6,
      institution: 'Sample Medical College Support Desk, Thiruvananthapuram',
      district: 'Thiruvananthapuram',
      languages: ['Malayalam', 'English', 'Tamil'],
      bio:
          'Demonstration profile representing a Psychiatric Social Worker '
          'helping students and families navigate community support resources.',
      focusAreas: [
        'Family Counselling',
        'Crisis Support Planning',
        'Community Resources',
      ],
      verificationStatus: VerificationStatus.demonstrationSample,
      isDemoData: true,
      accentColor: AppColors.teal,
    ),
    Consultant(
      id: 'demo-cons-04',
      fullName: 'Sample Mental Health Nurse D',
      category: ConsultantCategories.mentalHealthNurses,
      qualifications: 'B.Sc Nursing, M.Sc Psychiatric Nursing (Sample Entry)',
      credentialsLabel: 'Sample Credential • Demonstration Only',
      specialization: 'Patient Wellness Care & Psychoeducation',
      experienceYears: 5,
      institution: null,
      district: 'Thrissur',
      languages: ['Malayalam', 'English'],
      bio:
          'Demonstration profile representing a Mental Health Nurse offering '
          'psychoeducation, medication adherence guidance, and supportive care.',
      focusAreas: [
        'Psychoeducation',
        'Stress Management',
        'Care Coordination',
      ],
      verificationStatus: VerificationStatus.demonstrationSample,
      isDemoData: true,
      accentColor: Color(0xFF4C7C6D),
    ),
    Consultant(
      id: 'demo-cons-05',
      fullName: 'Sample Qualified Counsellor E',
      category: ConsultantCategories.qualifiedCounsellors,
      qualifications: 'M.Sc Counselling Psychology (Sample Entry)',
      credentialsLabel: 'Sample Credential • Demonstration Only',
      specialization: 'Student Life Transitions & Burnout',
      experienceYears: 4,
      institution: 'Sample Campus Counselling Cell, Kottayam',
      district: 'Kottayam',
      languages: ['Malayalam', 'English', 'Hindi'],
      bio:
          'Demonstration profile representing a Qualified Counsellor assisting '
          'college students with burnout, self-esteem, and peer challenges.',
      focusAreas: [
        'Career & Study Stress',
        'Peer Relationships',
        'Mindfulness Skills',
      ],
      verificationStatus: VerificationStatus.demonstrationSample,
      isDemoData: true,
      accentColor: Color(0xFF5D5675),
    ),
    Consultant(
      id: 'demo-cons-06',
      fullName: 'Sample Qualified Counsellor F',
      category: ConsultantCategories.qualifiedCounsellors,
      qualifications: 'M.A Applied Psychology (Sample Entry)',
      credentialsLabel: 'Sample Credential • Demonstration Only',
      specialization: 'Youth Wellness & Mindfulness',
      experienceYears: 5,
      institution: null,
      district: 'Kannur',
      languages: ['Malayalam', 'English', 'Kannada'],
      bio:
          'Demonstration profile representing a Qualified Counsellor working '
          'with young adults in Kannur and Kasaragod.',
      focusAreas: [
        'Adjustment Support',
        'Relaxation Strategies',
        'Habit Building',
      ],
      verificationStatus: VerificationStatus.demonstrationSample,
      isDemoData: true,
      accentColor: AppColors.softPurpleDeep,
    ),
  ];

  @override
  Future<List<Consultant>> fetchConsultants({
    required String userId,
    ConsultantFilterQuery query = const ConsultantFilterQuery(),
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));

    final Set<String> savedIds =
        _savedIdsByUser[userId] ?? const <String>{};
    final String lowerSearch = query.searchText.trim().toLowerCase();

    return _demoDirectory.where((Consultant item) {
      if (query.savedOnly && !savedIds.contains(item.id)) {
        return false;
      }
      if (query.category != ConsultantCategories.all &&
          item.category != query.category) {
        return false;
      }
      if (query.district != KeralaDistricts.all &&
          item.district != query.district) {
        return false;
      }
      if (query.language != ConsultantLanguages.all &&
          !item.languages.contains(query.language)) {
        return false;
      }
      if (lowerSearch.isNotEmpty) {
        final bool matchesName =
            item.fullName.toLowerCase().contains(lowerSearch);
        final bool matchesSpecialization =
            item.specialization.toLowerCase().contains(lowerSearch);
        final bool matchesInstitution =
            (item.institution ?? '').toLowerCase().contains(lowerSearch);
        if (!matchesName && !matchesSpecialization && !matchesInstitution) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Future<Set<String>> fetchSavedConsultantIds(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return Set<String>.unmodifiable(
      _savedIdsByUser[userId] ?? const <String>{},
    );
  }

  @override
  Future<bool> toggleSavedConsultant({
    required String userId,
    required String consultantId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final Set<String> saved =
        _savedIdsByUser.putIfAbsent(userId, () => <String>{});
    if (saved.contains(consultantId)) {
      saved.remove(consultantId);
      return false;
    } else {
      saved.add(consultantId);
      return true;
    }
  }
}
