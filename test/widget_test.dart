import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:minimal_todo/l10n/app_strings.dart';
import 'package:minimal_todo/main.dart';
import 'package:minimal_todo/models/companion_models.dart';
import 'package:minimal_todo/models/editorial_character.dart';
import 'package:minimal_todo/models/todo_models.dart';
import 'package:minimal_todo/state/todo_store.dart';
import 'package:minimal_todo/theme/app_theme.dart';
import 'package:minimal_todo/theme/iconly_icons.dart';
import 'package:minimal_todo/widgets/character_mode_sheets.dart';
import 'package:minimal_todo/widgets/editorial_home_illustration.dart';
import 'package:minimal_todo/widgets/focus_face_buddy.dart';

Future<void> settleFrames(WidgetTester tester, {int frames = 18}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 32));
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AppStrings bilingual parity & isolation', () {
    test('English mode contains no Bangla Unicode characters', () {
      const tr = AppStrings(false);
      final bnRegex = RegExp(r'[\u0980-\u09FF]');
      final samples = [
        tr.appName,
        tr.todayTitle,
        tr.boardsTitle,
        tr.plannerTitle,
        tr.settingsTitle,
        tr.notificationsTitle,
        tr.viewTimer,
        tr.viewFarm,
        tr.farmFeedCta,
        tr.farmMetricCompanions,
        tr.farmMetricMeals,
        tr.farmMetricSpecies,
        tr.farmCollectionTitle,
        tr.pickDateLabel,
        tr.pickTimeLabel,
        tr.fieldCategoryPickerLabel,
        tr.autoDetectedBadge,
        tr.newCategoryTitle,
        tr.addCategoryPill,
        tr.categoryNameHint,
        tr.categoryColorLabel,
        tr.createCategoryCta,
        tr.categoryNameError,
        tr.snackCategoryAdded,
        tr.snackCategoryDeleted,
        tr.focusCustomChip,
        tr.focusCustomSheetTitle,
        tr.focusHoursLabel,
        tr.focusMinutesLabel,
        tr.focusStayForMinutes(25),
        tr.focusCustomHint,
        tr.confirmDeleteCategoryTitle,
        tr.confirmDeleteCategoryBody,
        tr.confirmClearCompletedTitle,
        tr.confirmClearCompletedBody,
        tr.confirmClearNotificationsTitle,
        tr.confirmClearNotificationsBody,
        tr.snackNoCompletedToClear,
        tr.sectionLegal,
        tr.privacyPolicyLabel,
        tr.termsLabel,
        tr.aboutAppLabel,
        tr.openSourceLicensesLabel,
        tr.legalEffectiveDate,
        tr.aboutAppDescription,
        tr.understoodCta,
        for (final s in tr.privacySections) ...[s.title, s.body],
        for (final s in tr.termsSections) ...[s.title, s.body],
        tr.confirmDeleteCategoryTitle,
        tr.confirmDeleteCategoryBody,
        tr.confirmClearCompletedTitle,
        tr.confirmClearCompletedBody,
        tr.confirmClearNotificationsTitle,
        tr.confirmClearNotificationsBody,
        tr.snackNoCompletedToClear,
        tr.sectionLegal,
        tr.privacyPolicyLabel,
        tr.termsLabel,
        tr.aboutAppLabel,
        tr.openSourceLicensesLabel,
        tr.legalEffectiveDate,
        tr.aboutAppDescription,
        tr.understoodCta,
        for (final s in tr.privacySections) ...[s.title, s.body],
        for (final s in tr.termsSections) ...[s.title, s.body],
        tr.focusCustomError,
        tr.focusSetDurationCta,
        tr.homeGreeting(DateTime(2026, 12, 8, 9)),
        tr.homeGreeting(DateTime(2026, 12, 8, 14)),
        tr.homeGreeting(DateTime(2026, 12, 8, 19)),
        tr.homeGreeting(DateTime(2026, 12, 8, 22)),
        tr.formatShortDate(DateTime(2026, 12, 7)),
        tr.formatTime(9, 30),
        tr.formatTime(15, 0),
        tr.todayContextSummary(DateTime(2026, 12, 7), 3),
        tr.boardsSummary(4, 5),
        for (final kind in CompanionKind.values) tr.companionKindName(kind),
      ];
      for (final s in samples) {
        expect(bnRegex.hasMatch(s), isFalse, reason: 'Bangla leaked in "$s"');
      }
    });

    test('Bangla mode converts all digits and localizes units/periods', () {
      const tr = AppStrings(true);
      final asciiDigitRegex = RegExp(r'[0-9]');
      final samples = [
        tr.digits('0123456789'),
        tr.formatShortDate(DateTime(2026, 12, 7)),
        tr.formatTime(9, 30),
        tr.formatTime(14, 15),
        tr.formatTime(19, 0),
        tr.formatCountdown(25 * 60),
        tr.farmCountSummary(3, 7, 2),
        tr.farmFedCount(4),
        tr.farmSnackEggCollected,
        tr.farmMetricCompanions,
        tr.farmMetricMeals,
        tr.farmMetricSpecies,
        tr.farmCollectionTitle,
        tr.companionKindBadge(CompanionKind.cat, 2, 50),
        tr.pickDateLabel,
        tr.pickTimeLabel,
        tr.fieldCategoryPickerLabel,
        tr.autoDetectedBadge,
        tr.newCategoryTitle,
        tr.addCategoryPill,
        tr.categoryNameHint,
        tr.categoryColorLabel,
        tr.createCategoryCta,
        tr.categoryNameError,
        tr.snackCategoryAdded,
        tr.snackCategoryDeleted,
        tr.focusCustomChip,
        tr.focusCustomSheetTitle,
        tr.focusHoursLabel,
        tr.focusMinutesLabel,
        tr.focusStayForMinutes(25),
        tr.focusCustomHint,
        tr.confirmDeleteCategoryTitle,
        tr.confirmDeleteCategoryBody,
        tr.confirmClearCompletedTitle,
        tr.confirmClearCompletedBody,
        tr.confirmClearNotificationsTitle,
        tr.confirmClearNotificationsBody,
        tr.snackNoCompletedToClear,
        tr.sectionLegal,
        tr.privacyPolicyLabel,
        tr.termsLabel,
        tr.aboutAppLabel,
        tr.openSourceLicensesLabel,
        tr.legalEffectiveDate,
        tr.aboutAppDescription,
        tr.understoodCta,
        for (final s in tr.privacySections) ...[s.title, s.body],
        for (final s in tr.termsSections) ...[s.title, s.body],
        tr.confirmDeleteCategoryTitle,
        tr.confirmDeleteCategoryBody,
        tr.confirmClearCompletedTitle,
        tr.confirmClearCompletedBody,
        tr.confirmClearNotificationsTitle,
        tr.confirmClearNotificationsBody,
        tr.snackNoCompletedToClear,
        tr.sectionLegal,
        tr.privacyPolicyLabel,
        tr.termsLabel,
        tr.aboutAppLabel,
        tr.openSourceLicensesLabel,
        tr.legalEffectiveDate,
        tr.aboutAppDescription,
        tr.understoodCta,
        for (final s in tr.privacySections) ...[s.title, s.body],
        for (final s in tr.termsSections) ...[s.title, s.body],
        tr.focusCustomError,
        tr.focusSetDurationCta,
        tr.homeGreeting(DateTime(2026, 12, 8, 9)),
        tr.homeGreeting(DateTime(2026, 12, 8, 14)),
        tr.homeGreeting(DateTime(2026, 12, 8, 19)),
        tr.homeGreeting(DateTime(2026, 12, 8, 22)),
      ];
      for (final s in samples) {
        expect(
          asciiDigitRegex.hasMatch(s),
          isFalse,
          reason: 'ASCII digit leaked in "$s"',
        );
        expect(s.contains('AM'), isFalse);
        expect(s.contains('PM'), isFalse);
      }
      expect(tr.digits('2026'), '২০২৬');
      expect(tr.formatCountdown(25 * 60), '২৫:০০');
      expect(tr.appName, 'পেকোডু');
      expect(const AppStrings(false).appName, 'PekoDo');
    });

    test('TodoCategoryX.detectFromText auto-detects English & Bangla categories',
        () {
      expect(
        TodoCategoryX.detectFromText('Prepare office meeting report'),
        TodoCategory.work,
      );
      expect(
        TodoCategoryX.detectFromText('অফিস মিটিং প্রেজেন্টেশন'),
        TodoCategory.work,
      );
      expect(
        TodoCategoryX.detectFromText('Math exam chapter 4 study'),
        TodoCategory.study,
      );
      expect(
        TodoCategoryX.detectFromText('পরীক্ষার জন্য বই পড়া'),
        TodoCategory.study,
      );
      expect(
        TodoCategoryX.detectFromText('Buy grocery from market'),
        TodoCategory.errands,
      );
      expect(
        TodoCategoryX.detectFromText('বাজার থেকে ওষুধ কেনা'),
        TodoCategory.errands,
      );
      expect(
        TodoCategoryX.detectFromText('Morning gym workout'),
        TodoCategory.personal,
      );
      expect(
        TodoCategoryX.detectFromText('ব্যায়াম ও ডাক্তার দেখানো'),
        TodoCategory.personal,
      );
      expect(TodoCategoryX.detectFromText('xyz123'), isNull);
    });
  });

  group('MinimalTodoApp UI, Companions & Farm', () {
    testWidgets('Renders Light/Dark and English/Bangla across all tabs', (
      tester,
    ) async {
      final store = TodoStore.inMemory();
      await tester.pumpWidget(MinimalTodoApp(store: store));
      await settleFrames(tester);

      expect(find.text('PekoDo'), findsOneWidget);
      expect(find.text('Today'), findsWidgets);
      expect(find.text('Daily Focus Summary'), findsNothing);
      expect(find.text('New Task'), findsOneWidget);
      expect(find.textContaining('pending'), findsNothing);
      expect(find.textContaining('Stage '), findsNothing);
      expect(find.text('Change Companion'), findsNothing);
      expect(find.textContaining('Farm ·'), findsNothing);

      await tester.tap(find.text('Boards'));
      await settleFrames(tester);
      expect(find.byType(GridView), findsNothing);
      expect(find.byIcon(IconlyBold.notification), findsNothing);
      expect(find.byIcon(IconlyLight.notification), findsNothing);
      expect(find.text('Office / Work'), findsWidgets);

      await tester.tap(find.text('Focus'));
      await settleFrames(tester);
      expect(find.text('Timer'), findsOneWidget);
      expect(find.text('Farm'), findsNothing);
      expect(find.textContaining('Stage '), findsNothing);
      expect(find.text('Change Companion'), findsNothing);
      expect(find.textContaining('Farm ·'), findsNothing);

      await tester.tap(find.text('Settings'));
      await settleFrames(tester);

      await tester.tap(find.text('Dark'));
      await settleFrames(tester);
      expect(store.isDark, isTrue);
      expect(
        Theme.of(tester.element(find.byType(Scaffold).first))
            .scaffoldBackgroundColor,
        AppColors.darkBg,
      );

      await tester.tap(find.text('বাংলা'));
      await settleFrames(tester);
      expect(store.isBangla, isTrue);
      expect(find.text('সেটিংস'), findsWidgets);

      await tester.dragFrom(const Offset(400, 300), const Offset(0, -350));
      await settleFrames(tester);
      expect(find.text('পেকোডু · সংস্করণ ১.০.০'), findsOneWidget);

      await tester.tap(find.text('আজ'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await settleFrames(tester);
      expect(find.text('পেকোডু'), findsOneWidget);
    });

    testWidgets(
      'Add task, open detail sheet, toggle subtask, and open notifications',
      (tester) async {
        final now = DateTime.now();
        final store = TodoStore.inMemory(
          initialTasks: [
            TodoItem(
              id: 'seed_1',
              titleEn: 'Finalize quarterly design audit',
              titleBn: 'ত্রৈমাসিক ডিজাইন নিরীক্ষা চূড়ান্ত করা',
              category: TodoCategory.work,
              priority: TodoPriority.high,
              dueDate: DateTime(now.year, now.month, now.day),
              subtasks: const [
                SubTask(
                  id: 'seed_1_s1',
                  titleEn: 'Check Light & Dark monochrome tokens',
                  titleBn: 'লাইট ও ডার্ক মনোক্রোম টোকেন যাচাই',
                  isDone: true,
                ),
                SubTask(
                  id: 'seed_1_s2',
                  titleEn: 'Verify bilingual labels and digits',
                  titleBn: 'দ্বিভাষিক লেবেল ও সংখ্যা পরীক্ষা',
                  isDone: false,
                ),
              ],
              createdAt: now,
            ),
          ],
          initialNotifications: [
            AppNotification(
              id: 'n_1',
              titleEn: 'Focus ready',
              titleBn: 'ফোকাস প্রস্তুত',
              bodyEn: 'Ready to start',
              bodyBn: 'শুরু করতে প্রস্তুত',
              createdAt: now,
              isRead: false,
            ),
          ],
        );
        await tester.pumpWidget(MinimalTodoApp(store: store));
        await settleFrames(tester);

        final initialCount = store.tasks.length;

      await tester.dragFrom(const Offset(400, 300), const Offset(0, -180));
      await settleFrames(tester);
      await tester.tap(find.text('New Task'));
      await settleFrames(tester);
      expect(find.text('Save Task'), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(find.text('Task Title'), findsNothing);
      expect(find.text('Notes (Optional)'), findsOneWidget);
      expect(find.text('Board'), findsNothing);
      expect(find.text('Priority'), findsWidgets);
      expect(find.text('Category'), findsWidgets);
      expect(find.text('Schedule'), findsOneWidget);
      expect(find.text('Pick Date'), findsOneWidget);
      expect(find.text('Pick Time'), findsOneWidget);

        await tester.enterText(
          find.byType(TextFormField).first,
          'Write release checklist',
        );
        await tester.ensureVisible(find.text('Save Task'));
        await tester.tap(find.text('Save Task'));
        await settleFrames(tester);

        expect(store.tasks.length, initialCount + 1);

        await tester.pump(const Duration(seconds: 5));
        await settleFrames(tester);
        await tester.dragFrom(const Offset(400, 300), const Offset(0, -300));
        await settleFrames(tester);

        expect(find.text('Write release checklist'), findsOneWidget);

        await tester.tap(find.text('Finalize quarterly design audit'));
        await settleFrames(tester);
        expect(find.text('Subtasks'), findsOneWidget);
        expect(find.text('Focus Timer'), findsNothing);
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
        await tester.tap(find.text('Verify bilingual labels and digits'));
        await settleFrames(tester);
        expect(
          store.tasks.firstWhere((t) => t.id == 'seed_1').completedSubtaskCount,
          2,
        );

        await tester.ensureVisible(find.text('Delete'));
        await tester.tap(find.text('Delete'));
        await settleFrames(tester);
        expect(find.text('Delete task?'), findsOneWidget);
        await tester.tap(find.text('Delete').last);
        await settleFrames(tester);
        expect(store.tasks.any((t) => t.id == 'seed_1'), isFalse);

        await tester.tap(find.byIcon(IconlyBold.notification));
        await settleFrames(tester);
        expect(find.text('Notifications'), findsOneWidget);
      },
    );

    testWidgets('User can pick any of the 6 editorial characters for Today & Focus', (
      tester,
    ) async {
      final store = TodoStore.inMemory();
      await tester.pumpWidget(MinimalTodoApp(store: store));
      await settleFrames(tester);

      await tester.tap(find.byType(EditorialHomeIllustration));
      await settleFrames(tester);
      expect(find.text('Choose Your Character'), findsOneWidget);
      expect(find.text('Book Reader'), findsOneWidget);
      expect(find.text('Deep Work'), findsOneWidget);

      await tester.ensureVisible(find.text('Journaling'));
      await tester.tap(find.text('Journaling'));
      await settleFrames(tester);
      expect(store.selectedTodayCharacter, EditorialCharacter.journaling);
      expect(find.byType(EditorialHomeIllustration), findsOneWidget);
    });

    testWidgets('BoardsScreen has no grid and lets user create a custom category',
        (tester) async {
      final store = TodoStore.inMemory();
      await tester.pumpWidget(MinimalTodoApp(store: store));
      await settleFrames(tester);

      await tester.tap(find.text('Boards'));
      await settleFrames(tester);
      expect(find.byType(GridView), findsNothing);

      final addCategoryPill = find.text('Category');
      await tester.ensureVisible(addCategoryPill);
      await tester.tap(addCategoryPill);
      await settleFrames(tester);

      expect(find.text('New Category'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Health');
      await tester.tap(find.text('Create Category'));
      await settleFrames(tester);

      expect(store.customCategories.length, 1);
      expect(store.customCategories.first.name, 'Health');
      expect(find.text('Health'), findsOneWidget);
    });

    testWidgets('Focus timer lets user set a custom duration', (tester) async {
      final store = TodoStore.inMemory();
      await tester.pumpWidget(MinimalTodoApp(store: store));
      await settleFrames(tester);

      await tester.tap(find.text('Focus'));
      await settleFrames(tester);

      await tester.dragFrom(const Offset(400, 300), const Offset(0, -240));
      await settleFrames(tester);
      await tester.tap(find.text('Custom'));
      await settleFrames(tester);

      expect(find.text('Custom Focus Time'), findsOneWidget);
      expect(find.text('Stay focused for 25 min'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add_rounded));
      await settleFrames(tester);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await settleFrames(tester);

      expect(find.text('Stay focused for 27 min'), findsOneWidget);
      await tester.tap(find.text('Set Duration'));
      await settleFrames(tester);

      expect(store.focusDurationMinutes, 27);
      expect(find.text('27m'), findsOneWidget);
    });

    test('Completing Focus session and 100% Daily Tasks graduate companions to Farm', () {
      final store = TodoStore.inMemory();
      expect(store.tasks, isEmpty);
      expect(store.notifications, isEmpty);
      expect(store.farmResidents, isEmpty);

      // Graduate Focus companion (Panda)
      store.selectFocusCompanion(CompanionKind.panda);
      store.selectFocusMinutes(15);
      store.advanceFocusTick(15 * 60);
      expect(store.farmResidents.length, 1);
      expect(store.farmResidents.first.kind, CompanionKind.panda);
      expect(store.farmResidents.first.source, FarmSource.focus);

      // Graduate Today companion (Bunny) by completing a Today task (100%)
      store.selectTodayCompanion(CompanionKind.bunny);
      store.addTask(
        title: 'Finish daily goal',
        category: TodoCategory.work,
        priority: TodoPriority.medium,
        dueWindow: TodoDueWindow.today,
      );
      store.toggleTask(store.tasks.first.id);
      expect(store.todayCompletionRate, 1.0);
      expect(store.farmResidents.length, 2);
      expect(store.farmResidents.first.kind, CompanionKind.bunny);
      expect(store.farmResidents.first.source, FarmSource.dailyTasks);
    });

    testWidgets(
      'Settings switches work and Reset Sample Tasks is removed',
      (tester) async {
        final store = TodoStore.inMemory();
        store.addTask(
          title: 'Completed sample check',
          category: TodoCategory.personal,
          priority: TodoPriority.low,
          dueWindow: TodoDueWindow.today,
        );
        final taskId = store.tasks.first.id;
        store.toggleTask(taskId);
        final notifsAfterComplete = store.notifications.length;
        expect(notifsAfterComplete, greaterThanOrEqualTo(1));
        expect(store.todayTasks().length, 1);

        store.setShowCompletedInToday(false);
        expect(store.todayTasks(), isEmpty);
        store.setShowCompletedInToday(true);
        expect(store.todayTasks().length, 1);

        store.setRemindersEnabled(false);
        store.addTask(
          title: 'No notif task',
          category: TodoCategory.personal,
          priority: TodoPriority.low,
          dueWindow: TodoDueWindow.today,
        );
        store.toggleTask(store.tasks.first.id);
        expect(store.notifications.length, notifsAfterComplete);

        await tester.pumpWidget(MinimalTodoApp(store: store));
        await settleFrames(tester);

        await tester.tap(find.text('Settings'));
        await settleFrames(tester);
        await tester.dragFrom(const Offset(400, 300), const Offset(0, -350));
        await settleFrames(tester);

        expect(find.text('Reset Sample Tasks'), findsNothing);
        expect(find.text('Clear All Completed Tasks'), findsOneWidget);
        await tester.tap(find.text('Clear All Completed Tasks'));
        await settleFrames(tester);
        expect(find.text('Clear completed tasks?'), findsOneWidget);
        await tester.tap(find.text('Delete'));
        await settleFrames(tester);
        expect(store.completedTotalCount, 0);

        await tester.dragFrom(const Offset(400, 300), const Offset(0, -350));
        await settleFrames(tester);
        expect(find.text('Privacy Policy'), findsOneWidget);
        expect(find.text('Terms & Conditions'), findsOneWidget);
        expect(find.text('About PekoDo'), findsOneWidget);

        await tester.tap(find.text('Privacy Policy'));
        await settleFrames(tester);
        expect(find.text('Got It'), findsOneWidget);
        await tester.tap(find.text('Got It'));
        await settleFrames(tester);
      },
    );

    test('FarmFoodType dietary isolation (corn & bone only) and 24-hour chicken egg cycle', () {
      expect(FarmFoodType.values, const [FarmFoodType.corn, FarmFoodType.bone]);

      expect(FarmFoodType.corn.eatenBy(CompanionKind.chick), isTrue);
      expect(FarmFoodType.corn.eatenBy(CompanionKind.duck), isTrue);
      expect(FarmFoodType.corn.eatenBy(CompanionKind.bird), isTrue);
      expect(FarmFoodType.corn.eatenBy(CompanionKind.bunny), isTrue);
      expect(FarmFoodType.corn.eatenBy(CompanionKind.panda), isTrue);
      expect(FarmFoodType.corn.eatenBy(CompanionKind.dog), isFalse);
      expect(FarmFoodType.corn.eatenBy(CompanionKind.fox), isFalse);
      expect(FarmFoodType.corn.eatenBy(CompanionKind.cat), isFalse);

      expect(FarmFoodType.bone.eatenBy(CompanionKind.dog), isTrue);
      expect(FarmFoodType.bone.eatenBy(CompanionKind.fox), isTrue);
      expect(FarmFoodType.bone.eatenBy(CompanionKind.cat), isTrue);
      expect(FarmFoodType.bone.eatenBy(CompanionKind.chick), isFalse);
      expect(FarmFoodType.bone.eatenBy(CompanionKind.duck), isFalse);
      expect(FarmFoodType.bone.eatenBy(CompanionKind.bunny), isFalse);

      const en = AppStrings(false);
      const bn = AppStrings(true);
      expect(en.farmFoodLabel(FarmFoodType.corn), 'Corn');
      expect(bn.farmFoodLabel(FarmFoodType.corn), 'ভুট্টা');
      expect(en.farmFoodLabel(FarmFoodType.bone), 'Bone');
      expect(bn.farmFoodLabel(FarmFoodType.bone), 'হাড়');
      expect(en.farmNextEggLabel(const Duration(hours: 24)), 'Next egg in 24h');
      expect(
        bn.farmNextEggLabel(const Duration(hours: 24)),
        'পরবর্তী ডিম ২৪ ঘণ্টা পর',
      );

      final now = DateTime.now();
      final store = TodoStore.inMemory(
        initialFarmResidents: [
          FarmResident(
            id: 'farm_seed_chick',
            kind: CompanionKind.chick,
            source: FarmSource.dailyTasks,
            joinedAt: now.subtract(const Duration(days: 1)),
            lastEggLaidAt: now.subtract(const Duration(hours: 24)),
            hasUncollectedEgg: true,
          ),
        ],
      );
      expect(store.farmReadyEggsCount, 1);
      store.collectFarmEgg('farm_seed_chick');
      expect(store.farmEggsCollected, 1);
      expect(store.farmReadyEggsCount, 0);

      // Before 24h elapses, no new egg is laid
      final before24h = DateTime.now().add(const Duration(hours: 23));
      expect(store.syncDailyEggs(now: before24h), isFalse);
      expect(store.farmReadyEggsCount, 0);

      // After 24h elapses, the chick lays a fresh daily egg
      final after24h = DateTime.now().add(
        const Duration(hours: 24, minutes: 1),
      );
      expect(store.syncDailyEggs(now: after24h), isTrue);
      expect(store.farmReadyEggsCount, 1);
    });

    testWidgets(
      'Character action modes, 1-line reflection, and Journey Story Chapters work',
      (tester) async {
        final store = TodoStore.inMemory();
        await tester.pumpWidget(MinimalTodoApp(store: store));
        await settleFrames(tester);

        // Select Journaling character and save a 1-line reflection via its mode sheet
        store.selectTodayCharacter(EditorialCharacter.journaling);
        await settleFrames(tester);
        expect(find.text('Daily 1-Line Note'), findsOneWidget);

        await tester.tap(find.text('Daily 1-Line Note'));
        await settleFrames(tester);
        expect(find.text('Daily 1-Line Reflection'), findsOneWidget);

        await tester.enterText(
          find.byType(TextField).last,
          'Wrapped up my deep work calmly',
        );
        await tester.tap(find.text('Save Reflection'));
        await settleFrames(tester);
        expect(store.todayReflection, 'Wrapped up my deep work calmly');

        // Navigate to Focus -> Journey Story Chapters
        await tester.tap(find.text('Focus'));
        await settleFrames(tester);
        expect(find.byType(FocusFaceBuddy), findsOneWidget);
        await tester.tap(find.byType(FocusFaceBuddy));
        await settleFrames(tester);
        await tester.drag(find.byType(FocusFaceBuddy), const Offset(36, 0));
        await settleFrames(tester);
        await tester.tap(find.text('Journey'));
        await settleFrames(tester);
        expect(find.text('Chapter 1'), findsOneWidget);
        expect(find.textContaining('Wrapped up my deep work calmly'), findsOneWidget);

        // Verify Streak Garden & Breathing Break sheets render cleanly
        final ctx = tester.element(find.byType(Scaffold).first);
        showStreakGardenSheet(ctx, store);
        await settleFrames(tester);
        expect(find.text('Habit Streak Garden'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded).last);
        await settleFrames(tester);

        showBreathingBreakSheet(ctx, isBangla: false);
        await settleFrames(tester);
        expect(find.text('2-Minute Calm Break'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded).last);
        await settleFrames(tester);
      },
    );
  });
}
