import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/features/consultants/models/consultant.dart';
import 'package:mindbridge/features/consultants/screens/consultant_detail_screen.dart';
import 'package:mindbridge/features/consultants/services/consultant_repository.dart';
import 'package:mindbridge/features/consultants/services/mock_consultant_service.dart';
import 'package:mindbridge/features/consultants/widgets/consultant_card.dart';

/// Professional Consultant Directory with search, category, Kerala district,
/// language filters, and bookmarking support.
class ConsultantsScreen extends StatefulWidget {
  ConsultantsScreen({
    super.key,
    required this.userId,
    this.initialSavedOnly = false,
    ConsultantRepository? repository,
  }) : repository = repository ?? MockConsultantService.instance;

  final String userId;
  final bool initialSavedOnly;
  final ConsultantRepository repository;

  @override
  State<ConsultantsScreen> createState() => _ConsultantsScreenState();
}

class _ConsultantsScreenState extends State<ConsultantsScreen> {
  final TextEditingController _searchController = TextEditingController();

  late bool _savedOnly;
  String _selectedCategory = ConsultantCategories.all;
  String _selectedDistrict = KeralaDistricts.all;
  String _selectedLanguage = ConsultantLanguages.all;

  List<Consultant> _consultants = [];
  Set<String> _savedIds = <String>{};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _savedOnly = widget.initialSavedOnly;
    _loadDirectory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  ConsultantFilterQuery get _currentQuery => ConsultantFilterQuery(
        searchText: _searchController.text,
        category: _selectedCategory,
        district: _selectedDistrict,
        language: _selectedLanguage,
        savedOnly: _savedOnly,
      );

  Future<void> _loadDirectory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Set<String> saved =
          await widget.repository.fetchSavedConsultantIds(widget.userId);
      final List<Consultant> results = await widget.repository.fetchConsultants(
        userId: widget.userId,
        query: _currentQuery,
      );
      if (!mounted) return;
      setState(() {
        _savedIds = saved;
        _consultants = results;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Unable to load the consultant directory right now. Please retry.';
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshResultsOnly() async {
    try {
      final List<Consultant> results = await widget.repository.fetchConsultants(
        userId: widget.userId,
        query: _currentQuery,
      );
      if (!mounted) return;
      setState(() {
        _consultants = results;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to apply filters. Please try again.';
      });
    }
  }

  Future<bool> _toggleBookmark(Consultant consultant) async {
    final bool isNowSaved = await widget.repository.toggleSavedConsultant(
      userId: widget.userId,
      consultantId: consultant.id,
    );

    if (!mounted) return isNowSaved;
    setState(() {
      final Set<String> next = Set<String>.from(_savedIds);
      if (isNowSaved) {
        next.add(consultant.id);
      } else {
        next.remove(consultant.id);
      }
      _savedIds = next;
    });

    if (_savedOnly) {
      await _refreshResultsOnly();
    }

    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isNowSaved
                  ? 'Saved ${consultant.fullName} to Saved Consultants.'
                  : 'Removed ${consultant.fullName} from Saved Consultants.',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.deepNavy,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
    return isNowSaved;
  }

  Future<void> _openConsultantDetail(Consultant consultant) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ConsultantDetailScreen(
          consultant: consultant,
          initialSaved: _savedIds.contains(consultant.id),
          onToggleSave: () => _toggleBookmark(consultant),
        ),
      ),
    );
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = ConsultantCategories.all;
      _selectedDistrict = KeralaDistricts.all;
      _selectedLanguage = ConsultantLanguages.all;
      _savedOnly = false;
    });
    _refreshResultsOnly();
  }

  Future<void> _openOptionPicker({
    required String title,
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onSelected,
  }) async {
    final String? chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.warmCream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.deepNavy,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.borderSoft),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (BuildContext context, int index) {
                    final String option = options[index];
                    final bool isSelected = option == selectedValue;
                    return ListTile(
                      onTap: () => Navigator.of(sheetContext).pop(option),
                      title: Text(
                        option,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected
                              ? AppColors.deepPurple
                              : AppColors.deepNavy,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppColors.deepPurple,
                            )
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (chosen != null) {
      onSelected(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: AppColors.warmCream,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.deepNavy,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          _savedOnly ? 'Saved Consultants' : 'Consultant Directory',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // All vs Saved switcher
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.warmSand,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ModeTabPill(
                            label: 'All Professionals',
                            selected: !_savedOnly,
                            onTap: () {
                              if (!_savedOnly) return;
                              setState(() => _savedOnly = false);
                              _refreshResultsOnly();
                            },
                          ),
                        ),
                        Expanded(
                          child: _ModeTabPill(
                            label: 'Saved (${_savedIds.length})',
                            selected: _savedOnly,
                            onTap: () {
                              if (_savedOnly) return;
                              setState(() => _savedOnly = true);
                              _refreshResultsOnly();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Search bar + District / Language filter triggers
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (_) {
                          setState(() {});
                          _refreshResultsOnly();
                        },
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: AppColors.deepNavy,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search by name, specialty, or centre...',
                          hintStyle: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textMuted,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.deepPurple,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear search',
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: AppColors.textMuted,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                    _refreshResultsOnly();
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: AppColors.borderSoft,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: AppColors.borderSoft,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: AppColors.deepPurple,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _DropdownFilterPill(
                              icon: Icons.location_on_outlined,
                              label: _selectedDistrict,
                              isActive:
                                  _selectedDistrict != KeralaDistricts.all,
                              onTap: () => _openOptionPicker(
                                title: 'Select Kerala District',
                                options: KeralaDistricts.values,
                                selectedValue: _selectedDistrict,
                                onSelected: (String value) {
                                  setState(() => _selectedDistrict = value);
                                  _refreshResultsOnly();
                                },
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _DropdownFilterPill(
                              icon: Icons.translate_rounded,
                              label: _selectedLanguage,
                              isActive:
                                  _selectedLanguage != ConsultantLanguages.all,
                              onTap: () => _openOptionPicker(
                                title: 'Select Language',
                                options: ConsultantLanguages.values,
                                selectedValue: _selectedLanguage,
                                onSelected: (String value) {
                                  setState(() => _selectedLanguage = value);
                                  _refreshResultsOnly();
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Professional category filter strip
                SizedBox(
                  height: 40,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ConsultantCategories.values.map((
                        String category,
                      ) {
                        final bool selected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: selected,
                            onSelected: (_) {
                              setState(() => _selectedCategory = category);
                              _refreshResultsOnly();
                            },
                            selectedColor: AppColors.deepNavy,
                            backgroundColor: AppColors.white,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.deepNavy
                                  : AppColors.borderSoft,
                            ),
                            labelStyle: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.white
                                  : AppColors.deepNavy,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Main Directory List / States
                Expanded(
                  child: _buildBodyContent(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.deepPurple),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 42,
                color: AppColors.deepPurple,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loadDirectory,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepNavy,
                  foregroundColor: AppColors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_consultants.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _savedOnly
                    ? Icons.bookmark_border_rounded
                    : Icons.person_search_rounded,
                size: 46,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                _savedOnly
                    ? 'No saved consultants yet'
                    : 'No matching professionals found',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepNavy,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _savedOnly
                    ? 'Tap the bookmark icon on any directory profile to save '
                        'them here for quick reference.'
                    : 'Try clearing your search or adjusting the category, '
                        'district, or language filters.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _clearAllFilters,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepNavy,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: Text(
                  _savedOnly ? 'Browse All Professionals' : 'Clear Filters',
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      itemCount: _consultants.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        if (index == 0) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.lavenderLight.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.deepPurple,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Demonstration Directory Data: Sample entries for preview. '
                    'Verified professionals will load from Django Admin.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.deepNavy,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final Consultant consultant = _consultants[index - 1];
        return ConsultantCard(
          consultant: consultant,
          isSaved: _savedIds.contains(consultant.id),
          onTap: () => _openConsultantDetail(consultant),
          onToggleSave: () => _toggleBookmark(consultant),
        );
      },
    );
  }
}

class _ModeTabPill extends StatelessWidget {
  const _ModeTabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? AppColors.deepNavy : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _DropdownFilterPill extends StatelessWidget {
  const _DropdownFilterPill({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.tealLight : AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive ? AppColors.teal : AppColors.borderSoft,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive ? AppColors.teal : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: AppColors.deepNavy,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
