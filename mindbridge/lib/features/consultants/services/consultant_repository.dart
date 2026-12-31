import 'package:mindbridge/features/consultants/models/consultant.dart';

/// Query filters supported by the Consultant Directory.
class ConsultantFilterQuery {
  const ConsultantFilterQuery({
    this.searchText = '',
    this.category = ConsultantCategories.all,
    this.district = KeralaDistricts.all,
    this.language = ConsultantLanguages.all,
    this.savedOnly = false,
  });

  final String searchText;
  final String category;
  final String district;
  final String language;
  final bool savedOnly;

  bool get hasActiveFilters =>
      searchText.trim().isNotEmpty ||
      category != ConsultantCategories.all ||
      district != KeralaDistricts.all ||
      language != ConsultantLanguages.all ||
      savedOnly;
}

/// Abstract repository interface so local mock data can be replaced cleanly
/// with Django REST API calls (`ApiConsultantService`) later.
abstract class ConsultantRepository {
  Future<List<Consultant>> fetchConsultants({
    required String userId,
    ConsultantFilterQuery query = const ConsultantFilterQuery(),
  });

  Future<Set<String>> fetchSavedConsultantIds(String userId);

  Future<bool> toggleSavedConsultant({
    required String userId,
    required String consultantId,
  });
}
