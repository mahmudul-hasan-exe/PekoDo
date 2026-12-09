import 'package:material_ui/material_ui.dart';

import '../state/todo_store.dart';
import '../theme/app_theme.dart';
import '../theme/iconly_icons.dart';
import '../widgets/minimal_confirm_dialog.dart';
import '../widgets/minimal_pill.dart';
import '../widgets/task_row.dart';

class NotificationsScreen extends StatelessWidget {
  final TodoStore store;

  const NotificationsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final tr = store.tr;
        final isBangla = store.isBangla;
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;
        final notifications = store.notifications;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(IconlyLight.arrow_left_2, size: 20),
            ),
            title: Text(tr.notificationsTitle),
          ),
          body: notifications.isEmpty
              ? EmptyStateCard(
                  icon: IconlyLight.notification,
                  title: tr.emptyNotificationsTitle,
                  subtitle: tr.emptyNotificationsSubtitle,
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  children: [
                    Row(
                      children: [
                        MinimalPill(
                          label: tr.markAllRead,
                          active: store.unreadNotificationCount > 0,
                          onTap: store.markAllNotificationsRead,
                        ),
                        const SizedBox(width: 8),
                        MinimalPill(
                          label: tr.clearAll,
                          active: false,
                          onTap: () async {
                            if (store.confirmBeforeDelete) {
                              final proceed = await showMinimalConfirmDialog(
                                context: context,
                                title: tr.confirmClearNotificationsTitle,
                                body: tr.confirmClearNotificationsBody,
                                confirmLabel: tr.clearAll,
                                cancelLabel: tr.cancelAction,
                              );
                              if (!proceed || !context.mounted) return;
                            }
                            store.clearNotifications();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < notifications.length; i++) ...[
                        if (i > 0)
                          const Divider(height: 1, indent: 16, endIndent: 16),
                        InkWell(
                          onTap: () => store.markNotificationRead(
                            notifications[i].id,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(
                                    notifications[i].isRead
                                        ? IconlyLight.notification
                                        : IconlyBold.notification,
                                    size: 19,
                                    color: notifications[i].isRead
                                        ? muted
                                        : theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              notifications[i].title(isBangla),
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                fontWeight: notifications[i]
                                                        .isRead
                                                    ? FontWeight.w500
                                                    : FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            tr.relativeTime(
                                              notifications[i].createdAt,
                                            ),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: muted,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        notifications[i].body(isBangla),
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
