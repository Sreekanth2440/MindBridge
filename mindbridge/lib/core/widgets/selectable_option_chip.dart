import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';

/// Reusable calming selectable pill/card for onboarding and profile settings.
class SelectableOptionChip extends StatelessWidget {
  const SelectableOptionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.useTealAccent = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool useTealAccent;

  @override
  Widget build(BuildContext context) {
    final Color activeColor =
        useTealAccent ? AppColors.teal : AppColors.softPurple;
    final Color activeTint =
        useTealAccent ? AppColors.tealLight : AppColors.lavenderLight;

    return Material(
      color: selected ? activeTint : AppColors.surfaceTint,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? activeColor : AppColors.borderSoft,
              width: selected ? 1.6 : 1.1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 18,
                  color: selected ? activeColor : AppColors.textMuted,
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.check_circle_rounded,
                  size: 17,
                  color: activeColor,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
