import 'package:material_ui/material_ui.dart';

import 'screens/app_shell.dart';
import 'state/todo_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await TodoStore.load();
  runApp(MinimalTodoApp(store: store));
}

class MinimalTodoApp extends StatefulWidget {
  final TodoStore store;

  const MinimalTodoApp({super.key, required this.store});

  @override
  State<MinimalTodoApp> createState() => _MinimalTodoAppState();
}

class _MinimalTodoAppState extends State<MinimalTodoApp> {
  @override
  void initState() {
    super.initState();
    // Warm up both Light and Dark themes for instant, lag-free toggling.
    AppTheme.build(isDark: false, isBangla: widget.store.isBangla);
    AppTheme.build(isDark: true, isBangla: widget.store.isBangla);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: store.tr.appName,
          theme: AppTheme.build(isDark: false, isBangla: store.isBangla),
          darkTheme: AppTheme.build(isDark: true, isBangla: store.isBangla),
          themeMode: store.isDark ? ThemeMode.dark : ThemeMode.light,
          themeAnimationDuration: const Duration(milliseconds: 180),
          themeAnimationCurve: Curves.easeOutCubic,
          home: AppShell(store: store),
        );
      },
    );
  }
}
