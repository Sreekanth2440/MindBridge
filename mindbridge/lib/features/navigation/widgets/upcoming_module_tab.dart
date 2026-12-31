import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';

/// Clean, distinct placeholder tab shown until each module is built incrementally.
class UpcomingModuleTab extends StatelessWidget {
  const UpcomingModuleTab({
    super.key,
    required this.badgeLabel,
    required this.title,
    required this.description,
    required this.icon,
    required this.backgroundColor,
    required this.accentColor,
    required this.highlights,
    this.isDark = false,
  });

  final String badgeLabel;
  final String title;
  final String description;
  final IconData icon;
  final Color backgroundColor;
  final Color accentColor;
  final List<String> highlights;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final Color headingColor = isDark ? AppColors.white : AppColors.deepNavy;
    final Color bodyColor = isDark
        ? AppColors.white.withValues(alpha: 0.78)
        : AppColors.textSecondary;

    return Container(
      color: backgroundColor,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(26),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentColor.withValues(alpha: isDark ? 0.24 : 0.14),
                    ),
                    child: Icon(icon, size: 34, color: accentColor),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: headingColor,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.5,
                      color: bodyColor,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: highlights.map((String item) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.white.withValues(alpha: 0.08)
                              : AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDark
                                ? AppColors.white.withValues(alpha: 0.14)
                                : AppColors.borderSoft,
                          ),
                        ),
                        child: Text(
                          item,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: headingColor,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
