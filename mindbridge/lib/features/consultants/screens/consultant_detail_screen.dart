import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/widgets/mindbridge_button.dart';
import 'package:mindbridge/features/consultants/models/consultant.dart';

/// Profile details screen for a mental health professional in the directory.
class ConsultantDetailScreen extends StatefulWidget {
  const ConsultantDetailScreen({
    super.key,
    required this.consultant,
    required this.initialSaved,
    required this.onToggleSave,
  });

  final Consultant consultant;
  final bool initialSaved;
  final Future<bool> Function() onToggleSave;

  @override
  State<ConsultantDetailScreen> createState() => _ConsultantDetailScreenState();
}

class _ConsultantDetailScreenState extends State<ConsultantDetailScreen> {
  late bool _isSaved;
  bool _isUpdatingBookmark = false;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.initialSaved;
  }

  Future<void> _handleBookmarkTap() async {
    if (_isUpdatingBookmark) return;
    setState(() => _isUpdatingBookmark = true);
    final bool nextSaved = await widget.onToggleSave();
    if (!mounted) return;
    setState(() {
      _isSaved = nextSaved;
      _isUpdatingBookmark = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Consultant c = widget.consultant;
    final bool isVerified =
        c.verificationStatus == VerificationStatus.verified;

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      appBar: AppBar(
        backgroundColor: AppColors.deepNavy,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(_isSaved),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.white,
          ),
        ),
        actions: [
          IconButton(
            tooltip: _isSaved ? 'Remove bookmark' : 'Save consultant',
            onPressed: _handleBookmarkTap,
            icon: Icon(
              _isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_outline_rounded,
              color: _isSaved ? const Color(0xFF8BE0DA) : AppColors.white,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Deep Navy profile header
            Container(
              color: AppColors.deepNavy,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.teal.withValues(alpha: 0.25),
                                border: Border.all(
                                  color: const Color(0xFF8BE0DA),
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                c.initials,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.fullName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    c.category,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          AppColors.white.withValues(alpha: 0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _HeaderBadge(
                              icon: isVerified
                                  ? Icons.verified_outlined
                                  : Icons.info_outline_rounded,
                              label: c.verificationBadgeText,
                              highlight: isVerified,
                            ),
                            _HeaderBadge(
                              icon: Icons.location_on_outlined,
                              label: '${c.district}, Kerala',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Open Warm Cream profile details
            SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (c.isDemoData) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.warmSand,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.science_outlined,
                                  size: 18,
                                  color: AppColors.deepPurple,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Demonstration Data Only: This sample '
                                    'entry is for UI preview. Verified Kerala '
                                    'professionals will be managed through '
                                    'Django Admin.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                      height: 1.45,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                        ],

                        const _SectionLabel('QUALIFICATIONS & CREDENTIALS'),
                        const SizedBox(height: 8),
                        Text(
                          c.qualifications,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepNavy,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          c.credentialsLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.deepPurple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 20),

                        const _SectionLabel('PROFILE OVERVIEW'),
                        const SizedBox(height: 8),
                        const Divider(height: 1, color: AppColors.borderSoft),
                        _DetailRow(
                          label: 'Specialization',
                          value: c.specialization,
                        ),
                        const Divider(height: 1, color: AppColors.borderSoft),
                        _DetailRow(
                          label: 'Experience',
                          value: '${c.experienceYears} years',
                        ),
                        const Divider(height: 1, color: AppColors.borderSoft),
                        _DetailRow(
                          label: 'Institution',
                          value: c.institution ??
                              'Institution details pending verification',
                        ),
                        const Divider(height: 1, color: AppColors.borderSoft),
                        _DetailRow(
                          label: 'District',
                          value: '${c.district}, Kerala',
                        ),
                        const Divider(height: 1, color: AppColors.borderSoft),
                        _DetailRow(
                          label: 'Languages',
                          value: c.languagesSummary,
                        ),
                        const Divider(height: 1, color: AppColors.borderSoft),
                        const SizedBox(height: 20),

                        const _SectionLabel('AREAS OF SUPPORT'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: c.focusAreas.map((String area) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.lavenderLight,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                area,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.deepPurple,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),

                        const _SectionLabel('ABOUT'),
                        const SizedBox(height: 8),
                        Text(
                          c.bio,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 26),

                        MindBridgeButton(
                          label: _isSaved
                              ? 'Saved to Consultants'
                              : 'Save Consultant',
                          icon: _isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_outline_rounded,
                          primaryColor: _isSaved
                              ? AppColors.teal
                              : AppColors.deepPurple,
                          isLoading: _isUpdatingBookmark,
                          onPressed: _handleBookmarkTap,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  const _HeaderBadge({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.teal.withValues(alpha: 0.28)
            : AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: highlight ? const Color(0xFF8BE0DA) : AppColors.white,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: AppColors.textMuted,
        letterSpacing: 1.3,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 14,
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
