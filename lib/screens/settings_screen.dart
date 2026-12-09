import 'package:material_ui/material_ui.dart';

import '../state/todo_store.dart';
import '../theme/app_theme.dart';
import '../theme/iconly_icons.dart';
import '../widgets/legal_sheets.dart';
import '../widgets/minimal_confirm_dialog.dart';
import '../widgets/minimal_pill.dart';

class SettingsScreen extends StatelessWidget {
  final TodoStore store;

  const SettingsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final tr = store.tr;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        _SectionHeader(title: tr.sectionAppearance),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    tr.themeLabel,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                  ),
                ),
                MinimalPill(
                  label: tr.lightMode,
                  icon: IconlyLight.show,
                  active: !store.isDark,
                  onTap: () => store.setDark(false),
                ),
                const SizedBox(width: 8),
                MinimalPill(
                  label: tr.darkMode,
                  icon: IconlyLight.hide,
                  active: store.isDark,
                  onTap: () => store.setDark(true),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        _SectionHeader(title: tr.sectionLanguage),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    tr.languageLabel,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                  ),
                ),
                MinimalPill(
                  label: tr.englishLabel,
                  active: !store.isBangla,
                  onTap: () => store.setBangla(false),
                ),
                const SizedBox(width: 8),
                MinimalPill(
                  label: tr.banglaLabel,
                  active: store.isBangla,
                  onTap: () => store.setBangla(true),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        _SectionHeader(title: tr.sectionPreferences),
        Card(
          child: Column(
            children: [
              _PreferenceSwitchRow(
                title: tr.prefShowCompletedTitle,
                subtitle: tr.prefShowCompletedSubtitle,
                value: store.showCompletedInToday,
                onChanged: store.setShowCompletedInToday,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _PreferenceSwitchRow(
                title: tr.prefRemindersTitle,
                subtitle: tr.prefRemindersSubtitle,
                value: store.remindersEnabled,
                onChanged: store.setRemindersEnabled,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _PreferenceSwitchRow(
                title: tr.prefConfirmDeleteTitle,
                subtitle: tr.prefConfirmDeleteSubtitle,
                value: store.confirmBeforeDelete,
                onChanged: store.setConfirmBeforeDelete,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        _SectionHeader(title: tr.sectionData),
        Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              if (store.completedTotalCount == 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(tr.snackNoCompletedToClear)),
                );
                return;
              }
              if (store.confirmBeforeDelete) {
                final proceed = await showMinimalConfirmDialog(
                  context: context,
                  title: tr.confirmClearCompletedTitle,
                  body: tr.confirmClearCompletedBody,
                  confirmLabel: tr.deleteAction,
                  cancelLabel: tr.cancelAction,
                );
                if (!proceed || !context.mounted) return;
              }
              final removed = store.clearCompleted();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(tr.snackClearedCompleted(removed))),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
              child: Row(
                children: [
                  Icon(IconlyLight.delete, size: 19, color: muted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tr.clearCompletedDataLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(IconlyLight.arrow_right_2, size: 18, color: muted),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _SectionHeader(title: tr.sectionLegal),
        Card(
          child: Column(
            children: [
              _SettingsLinkRow(
                icon: IconlyLight.document,
                title: tr.privacyPolicyLabel,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                onTap: () => showPrivacyPolicySheet(context, tr),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _SettingsLinkRow(
                icon: IconlyLight.info_circle,
                title: tr.termsLabel,
                onTap: () => showTermsSheet(context, tr),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              _SettingsLinkRow(
                icon: IconlyLight.bookmark,
                title: tr.aboutAppLabel,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
                onTap: () => showAboutAppSheet(context, tr),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Text(
            tr.appVersionFooter,
            style: theme.textTheme.bodySmall?.copyWith(
              color: muted,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsLinkRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final BorderRadius? borderRadius;
  final VoidCallback onTap;

  const _SettingsLinkRow({
    required this.icon,
    required this.title,
    this.borderRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return InkWell(
      borderRadius: borderRadius ?? BorderRadius.zero,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, size: 19, color: muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(IconlyLight.arrow_right_2, size: 18, color: muted),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PreferenceSwitchRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PreferenceSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch.adaptive(
            value: value,
            activeTrackColor: theme.colorScheme.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
