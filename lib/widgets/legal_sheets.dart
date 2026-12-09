import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import 'minimal_bottom_sheet.dart';

Future<void> showPrivacyPolicySheet(BuildContext context, AppStrings tr) {
  return _showLegalDocumentSheet(
    context: context,
    title: tr.privacyPolicyLabel,
    effectiveDate: tr.legalEffectiveDate,
    sections: tr.privacySections,
    closeLabel: tr.cancelAction,
    ctaLabel: tr.understoodCta,
  );
}

Future<void> showTermsSheet(BuildContext context, AppStrings tr) {
  return _showLegalDocumentSheet(
    context: context,
    title: tr.termsLabel,
    effectiveDate: tr.legalEffectiveDate,
    sections: tr.termsSections,
    closeLabel: tr.cancelAction,
    ctaLabel: tr.understoodCta,
  );
}

Future<void> _showLegalDocumentSheet({
  required BuildContext context,
  required String title,
  required String effectiveDate,
  required List<({String title, String body})> sections,
  required String closeLabel,
  required String ctaLabel,
}) {
  return showMinimalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final isDark = theme.brightness == Brightness.dark;
      final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
      final softLine = theme.colorScheme.outline.withValues(
        alpha: isDark ? 0.45 : 0.55,
      );

      return MinimalBottomSheetShell(
        title: title,
        closeLabel: closeLabel,
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              effectiveDate,
              style: theme.textTheme.labelMedium?.copyWith(
                color: muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: softLine, width: 0.75),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < sections.length; i++) ...[
                    if (i > 0)
                      Divider(
                        height: 1,
                        indent: 14,
                        endIndent: 14,
                        thickness: 0.75,
                        color: softLine,
                      ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sections[i].title,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            sections[i].body,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 13,
                              color: muted,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        footer: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(ctaLabel),
          ),
        ),
      );
    },
  );
}

Future<void> showAboutAppSheet(BuildContext context, AppStrings tr) {
  return showMinimalBottomSheet<void>(
    context: context,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final isDark = theme.brightness == Brightness.dark;
      final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
      final softLine = theme.colorScheme.outline.withValues(
        alpha: isDark ? 0.45 : 0.55,
      );

      return MinimalBottomSheetShell(
        title: tr.aboutAppLabel,
        closeLabel: tr.cancelAction,
        body: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: softLine, width: 0.75),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr.appName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                tr.appVersionFooter,
                style: theme.textTheme.labelMedium?.copyWith(color: muted),
              ),
              const SizedBox(height: 12),
              Text(
                tr.aboutAppDescription,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: muted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
