import 'package:material_ui/material_ui.dart';

/// Shared minimal pill selector used consistently across filters, sub-view
/// tabs, theme/language toggles, and modal chips.
class MinimalPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? colorDot;
  final TextStyle? textStyle;

  const MinimalPill({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.icon,
    this.colorDot,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = active
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface.withValues(alpha: 0.74);

    final baseStyle = TextStyle(
      fontSize: 12.5,
      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
      color: fg,
    );

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7.5),
        decoration: BoxDecoration(
          color: active
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (colorDot != null) ...[
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: colorDot,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            if (icon != null) ...[
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: textStyle != null
                  ? textStyle!.copyWith(
                      color: fg,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    )
                  : baseStyle,
            ),
          ],
        ),
      ),
    );
  }
}
