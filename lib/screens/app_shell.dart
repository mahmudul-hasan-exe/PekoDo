import 'package:material_ui/material_ui.dart';

import '../state/todo_store.dart';
import '../theme/app_theme.dart';
import '../theme/iconly_icons.dart';
import '../widgets/minimal_confirm_dialog.dart';
import 'boards_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'planner_screen.dart';
import 'settings_screen.dart';

class AppShell extends StatelessWidget {
  final TodoStore store;

  const AppShell({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final tr = store.tr;
    final theme = Theme.of(context);
    final unread = store.unreadNotificationCount;
    final selectedIndex = store.selectedTabIndex;

    final titles = [
      tr.appName,
      tr.boardsTitle,
      tr.plannerTitle,
      tr.settingsTitle,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[selectedIndex]),
        actions: [
          if (selectedIndex == 0)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => NotificationsScreen(store: store),
                    ),
                  );
                },
                icon: unread > 0
                    ? Badge(
                        label: Text(
                          tr.digits(unread),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        backgroundColor: theme.colorScheme.primary,
                        textColor: theme.colorScheme.onPrimary,
                        child: const Icon(IconlyBold.notification, size: 21),
                      )
                    : const Icon(IconlyLight.notification, size: 21),
              ),
            )
          else if (selectedIndex == 2 &&
              store.plannerSubView == PlannerSubView.archive &&
              store.completedTotalCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: IconButton(
                tooltip: tr.clearCompletedAction,
                onPressed: () async {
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
                  final count = store.clearCompleted();
                  if (count > 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tr.snackClearedCompleted(count))),
                    );
                  }
                },
                icon: const Icon(
                  IconlyLight.delete,
                  size: 21,
                  color: AppColors.cautionText,
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: [
          TickerMode(
            enabled: selectedIndex == 0,
            child: HomeScreen(store: store),
          ),
          TickerMode(
            enabled: selectedIndex == 1,
            child: BoardsScreen(store: store),
          ),
          TickerMode(
            enabled: selectedIndex == 2,
            child: PlannerScreen(store: store),
          ),
          TickerMode(
            enabled: selectedIndex == 3,
            child: SettingsScreen(store: store),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.dividerColor, width: 0.75),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: store.setSelectedTabIndex,
          destinations: [
            NavigationDestination(
              icon: const Icon(IconlyLight.home),
              selectedIcon: const Icon(IconlyBold.home),
              label: tr.navToday,
            ),
            NavigationDestination(
              icon: const Icon(IconlyLight.category),
              selectedIcon: const Icon(IconlyBold.category),
              label: tr.navBoards,
            ),
            NavigationDestination(
              icon: const Icon(IconlyLight.time_circle),
              selectedIcon: const Icon(IconlyBold.time_circle),
              label: tr.navPlanner,
            ),
            NavigationDestination(
              icon: const Icon(IconlyLight.setting),
              selectedIcon: const Icon(IconlyBold.setting),
              label: tr.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
