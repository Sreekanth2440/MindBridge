import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';

/// Visual variants supported by [MindBridgeButton].
enum MindBridgeButtonVariant { primary, secondary }

/// Reusable modern pill-shaped Material button with optional loading state
/// and customizable primary fill color for screen-specific visual hierarchy.
class MindBridgeButton extends StatelessWidget {
  const MindBridgeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = MindBridgeButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.primaryColor,
    this.secondaryColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final MindBridgeButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final Color? primaryColor;
  final Color? secondaryColor;

  @override
  Widget build(BuildContext context) {
    final bool isPrimary = variant == MindBridgeButtonVariant.primary;
    final bool isDisabled = onPressed == null || isLoading;
    final Color foregroundColor =
        isPrimary ? AppColors.white : AppColors.deepNavy;

    final Widget content = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: foregroundColor,
                  letterSpacing: 0.15,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, size: 19, color: foregroundColor),
              ],
            ],
          );

    if (!isPrimary) {
      final Color fill = secondaryColor ?? AppColors.warmSand;
      return SizedBox(
        height: 56,
        width: double.infinity,
        child: Material(
          color: isDisabled ? fill.withValues(alpha: 0.55) : fill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: const BorderSide(color: AppColors.borderSoft, width: 1.1),
          ),
          child: InkWell(
            onTap: isDisabled ? null : onPressed,
            borderRadius: BorderRadius.circular(28),
            child: Center(child: content),
          ),
        ),
      );
    }

    final Color basePrimary = primaryColor ?? AppColors.deepPurple;

    return Container(
      height: 56,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: isDisabled ? basePrimary.withValues(alpha: 0.6) : basePrimary,
        boxShadow: isDisabled
            ? []
            : [
                BoxShadow(
                  color: basePrimary.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(28),
          child: Center(child: content),
        ),
      ),
    );
  }
}
