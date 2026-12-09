import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/iconly_icons.dart';

/// Opens a unified Clean Monochrome Editorial confirmation dialog.
Future<bool> showMinimalConfirmDialog({
  required BuildContext context,
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  bool isDestructive = true,
  IconData icon = IconlyLight.delete,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final isDark = theme.brightness == Brightness.dark;
      final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
      final badgeBg = isDestructive
          ? AppColors.cautionText.withValues(alpha: 0.12)
          : theme.colorScheme.surfaceContainerHighest;
      final iconColor =
          isDestructive ? AppColors.cautionText : theme.colorScheme.onSurface;

      return Dialog(
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: theme.colorScheme.outline
                .withValues(alpha: isDark ? 0.45 : 0.5),
            width: 0.75,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: badgeBg,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(icon, size: 18, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: cancelLabel,
                    child: Material(
                      color: theme.colorScheme.surfaceContainerHighest,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: () => Navigator.of(ctx).pop(false),
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: muted,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(cancelLabel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      style: isDestructive
                          ? FilledButton.styleFrom(
                              backgroundColor: AppColors.cautionText,
                              foregroundColor: Colors.white,
                            )
                          : null,
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}
