import '../models/companion_models.dart';

class AppStrings {
  final bool isBangla;

  const AppStrings(this.isBangla);

  static const Map<String, String> _bnDigits = {
    '0': '০',
    '1': '১',
    '2': '২',
    '3': '৩',
    '4': '৪',
    '5': '৫',
    '6': '৬',
    '7': '৭',
    '8': '৮',
    '9': '৯',
  };

  /// Converts ASCII digits to Bengali digits when Bangla mode is active.
  String digits(Object input) {
    final raw = input.toString();
    if (!isBangla) return raw;
    final buffer = StringBuffer();
    for (final rune in raw.runes) {
      final ch = String.fromCharCode(rune);
      buffer.write(_bnDigits[ch] ?? ch);
    }
    return buffer.toString();
  }

  // App & Navigation
  String get appName => isBangla ? 'পেকোডু' : 'PekoDo';
  String get appVersionFooter =>
      isBangla ? 'পেকোডু · সংস্করণ ১.০.০' : 'PekoDo · Version 1.0.0';
  String get navToday => isBangla ? 'আজ' : 'Today';
  String get navBoards => isBangla ? 'তালিকা' : 'Boards';
  String get navPlanner => isBangla ? 'ফোকাস' : 'Focus';
  String get navSettings => isBangla ? 'সেটিংস' : 'Settings';

  // Titles
  String get todayTitle => isBangla ? 'আজকের কাজ' : 'Today';
  String get boardsTitle => isBangla ? 'তালিকা' : 'Boards';
  String get plannerTitle => isBangla ? 'ফোকাস ও সময়সূচি' : 'Focus & Planner';
  String get settingsTitle => isBangla ? 'সেটিংস' : 'Settings';
  String get notificationsTitle => isBangla ? 'বিজ্ঞপ্তি' : 'Notifications';

  // Filters & Switchers
  String get filterAll => isBangla ? 'সবগুলো' : 'All';
  String get filterPending => isBangla ? 'বাকি' : 'Pending';
  String get filterCompleted => isBangla ? 'সম্পন্ন' : 'Completed';
  String get filterPriority => isBangla ? 'অগ্রাধিকার' : 'Priority';

  // Planner / Focus sub-views
  String get viewTimer => isBangla ? 'টাইমার' : 'Timer';
  String get viewFarm => isBangla ? 'খামার' : 'Farm';
  String get viewSchedule => isBangla ? 'সময়সূচি' : 'Schedule';
  String get viewUpcoming => isBangla ? 'আসন্ন' : 'Upcoming';
  String get viewArchive => isBangla ? 'সম্পন্ন তালিকা' : 'Completed';

  // Categories (strict 1-to-1 parity)
  String get catWork => isBangla ? 'অফিস / কাজ' : 'Office / Work';
  String get catPersonal => isBangla ? 'ব্যক্তিগত' : 'Personal';
  String get catStudy => isBangla ? 'পড়াশোনা' : 'Study';
  String get catErrands => isBangla ? 'দৈনন্দিন কাজ' : 'Errands';

  // Priorities
  String get priorityLow => isBangla ? 'সাধারণ' : 'Low';
  String get priorityMedium => isBangla ? 'মাঝারি' : 'Medium';
  String get priorityHigh => isBangla ? 'জরুরি' : 'High';

  // Due windows
  String get dueToday => isBangla ? 'আজ' : 'Today';
  String get dueTomorrow => isBangla ? 'আগামীকাল' : 'Tomorrow';
  String get dueThisWeek => isBangla ? 'এই সপ্তাহে' : 'This Week';
  String get anytime => isBangla ? 'যেকোনো সময়' : 'Anytime';

  // Overview Hero & Metrics
  String get heroFocusTitle =>
      isBangla ? 'দৈনিক মনোযোগের সারসংক্ষেপ' : 'Daily Focus Summary';

  String homeGreeting(DateTime now) {
    final h = now.hour;
    if (h >= 5 && h < 12) {
      return isBangla ? 'শুভ সকাল' : 'Good Morning';
    }
    if (h >= 12 && h < 17) {
      return isBangla ? 'শুভ দুপুর' : 'Good Afternoon';
    }
    if (h >= 17 && h < 21) {
      return isBangla ? 'শুভ সন্ধ্যা' : 'Good Evening';
    }
    return isBangla ? 'শুভ রাত্রি' : 'Good Night';
  }
  String heroHeadline(int completed, int total) {
    if (total == 0) {
      return isBangla ? 'আজ কোনো কাজ যুক্ত নেই' : 'No tasks scheduled yet';
    }
    if (completed == total) {
      return isBangla
          ? 'সবগুলো কাজ সম্পন্ন হয়েছে'
          : 'All tasks completed for today';
    }
    final remaining = total - completed;
    return isBangla
        ? '${digits(remaining)}টি কাজ এখনো বাকি আছে'
        : '$remaining tasks remaining today';
  }

  String get metricCompleted => isBangla ? 'সম্পন্ন' : 'Completed';
  String get metricRemaining => isBangla ? 'বাকি' : 'Remaining';
  String get metricRate => isBangla ? 'অগ্রগতি' : 'Progress';
  String get newTaskCta => isBangla ? 'নতুন কাজ যোগ করুন' : 'New Task';
  String get sectionTodayTasks => isBangla ? 'কাজের তালিকা' : 'Task List';

  // Chick Growth Companion
  String get companionSheetTitle =>
      isBangla ? 'ছানার বেড়ে ওঠার ধাপ' : 'Companion Growth Stages';
  String get companionSheetSubtitle => isBangla
      ? 'আজকের কাজ সম্পন্ন করলে শতকরা হারের সাথে ছানাটি বড় হবে।'
      : 'Complete today’s tasks to help your chick grow larger.';
  String get companionTapHint =>
      isBangla ? 'সবগুলো ধাপ দেখতে ট্যাপ করুন' : 'Tap to view growth stages';
  String get companionCurrentLabel => isBangla ? 'বর্তমান' : 'Current';

  String companionStageName(int stageIndex) {
    switch (stageIndex) {
      case 0:
        return isBangla ? 'ডিম' : 'Egg';
      case 1:
        return isBangla ? 'নবজাতক ছানা' : 'Hatchling';
      case 2:
        return isBangla ? 'ছোট্ট ছানা' : 'Little Chick';
      case 3:
        return isBangla ? 'বাড়ন্ত ছানা' : 'Growing Chick';
      default:
        return isBangla ? 'পূর্ণবয়স্ক মুরগি' : 'Fully Grown';
    }
  }

  String companionStageRange(int stageIndex) {
    switch (stageIndex) {
      case 0:
        return '${digits(0)}%';
      case 1:
        return '${digits(1)}–${digits(29)}%';
      case 2:
        return '${digits(30)}–${digits(59)}%';
      case 3:
        return '${digits(60)}–${digits(99)}%';
      default:
        return '${digits(100)}%';
    }
  }

  String companionStageBadge(int stageIndex, int percent) {
    final step = stageIndex + 1;
    final name = companionStageName(stageIndex);
    return isBangla
        ? 'ধাপ ${digits(step)}/${digits(5)} · $name · ${digits(percent)}%'
        : 'Stage $step/5 · $name · $percent%';
  }

  // Focus Timer & Running Dog Companion
  String get focusTimerTitle =>
      isBangla ? 'মনোযোগ টাইমার' : 'Focus Timer';
  String get focusFreeSession =>
      isBangla ? 'মুক্ত ফোকাস সেশন' : 'Free Focus Session';
  String get focusLinkedTaskLabel =>
      isBangla ? 'নির্বাচিত কাজ' : 'Focusing On';
  String get focusPickTaskHint =>
      isBangla ? 'ফোকাসের জন্য কাজ বেছে নিন' : 'Choose a task to focus on';
  String get focusStartCta => isBangla ? 'শুরু করুন' : 'Start Focus';
  String get focusPauseCta => isBangla ? 'বিরতি' : 'Pause';
  String get focusResumeCta => isBangla ? 'চালিয়ে যান' : 'Resume';
  String get focusResetCta => isBangla ? 'রিসেট' : 'Reset';
  String get focusNewSessionCta =>
      isBangla ? 'নতুন সেশন শুরু করুন' : 'Start New Session';
  String get focusMetricElapsed => isBangla ? 'অতিবাহিত' : 'Elapsed';
  String get focusMetricSessions => isBangla ? 'সেশন' : 'Sessions';
  String get focusStatusRunning =>
      isBangla ? 'কুকুরটি দৌড়াচ্ছে · মনোযোগ চলমান' : 'Running · Focus in progress';
  String get focusStatusPaused =>
      isBangla ? 'বিরতিতে আছে · কুকুরটি বিশ্রাম নিচ্ছে' : 'Paused · Resting gently';
  String get focusStatusReady =>
      isBangla ? 'শুরু করতে প্রস্তুত' : 'Ready to focus';
  String get focusStatusDone =>
      isBangla ? 'ফোকাস সেশন সম্পন্ন হয়েছে!' : 'Focus session complete!';

  String focusMinutesChip(int minutes) =>
      isBangla ? '${digits(minutes)} মি.' : '${minutes}m';
  String get focusCustomChip => isBangla ? 'কাস্টম' : 'Custom';
  String get focusCustomSheetTitle =>
      isBangla ? 'কাস্টম ফোকাস সময়' : 'Custom Focus Time';
  String get focusHoursLabel => isBangla ? 'ঘণ্টা' : 'Hours';
  String get focusMinutesLabel => isBangla ? 'মিনিট' : 'Minutes';
  String focusStayForMinutes(int minutes) => isBangla
      ? '${digits(minutes)} মিনিট মনোযোগ দিন'
      : 'Stay focused for $minutes min';
  String get focusCustomHint =>
      isBangla ? 'মিনিট লিখুন (১–১৮০)' : 'Enter minutes (1–180)';
  String get focusCustomError => isBangla
      ? '১ থেকে ১৮০ মিনিটের মধ্যে সংখ্যা লিখুন'
      : 'Enter a number between 1 and 180';
  String get focusSetDurationCta =>
      isBangla ? 'সময় সেট করুন' : 'Set Duration';

  String formatCountdown(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return isBangla ? '${digits(mins)}:${digits(secs)}' : '$mins:$secs';
  }

  String get dogSheetTitle =>
      isBangla ? 'দৌড়ানো কুকুরের ধাপ' : 'Runner Growth Stages';
  String get dogSheetSubtitle => isBangla
      ? 'ফোকাস টাইমার চলার সাথে সাথে কুকুরটি দৌড়াবে ও বড় হবে।'
      : 'Your dog runs and grows bigger as timer progress increases.';

  String dogStageName(int stageIndex) {
    switch (stageIndex) {
      case 0:
        return isBangla ? 'ছোট্ট কুকুরছানা' : 'Tiny Puppy';
      case 1:
        return isBangla ? 'দুরন্ত ছানা' : 'Playful Pup';
      case 2:
        return isBangla ? 'কিশোর কুকুর' : 'Young Runner';
      case 3:
        return isBangla ? 'দৌড়বিদ কুকুর' : 'Swift Hound';
      default:
        return isBangla ? 'চ্যাম্পিয়ন কুকুর' : 'Champion';
    }
  }

  String dogStageRange(int stageIndex) {
    switch (stageIndex) {
      case 0:
        return '${digits(0)}–${digits(19)}%';
      case 1:
        return '${digits(20)}–${digits(44)}%';
      case 2:
        return '${digits(45)}–${digits(69)}%';
      case 3:
        return '${digits(70)}–${digits(99)}%';
      default:
        return '${digits(100)}%';
    }
  }

  String dogStageBadge(int stageIndex, int percent) {
    final step = stageIndex + 1;
    final name = dogStageName(stageIndex);
    return isBangla
        ? 'ধাপ ${digits(step)}/${digits(5)} · $name · ${digits(percent)}%'
        : 'Stage $step/5 · $name · $percent%';
  }

  String get focusThisTaskAction =>
      isBangla ? 'এই কাজে ফোকাস' : 'Focus Timer';

  // Multi-Companion Selector & Growth
  String get changeCompanionAction =>
      isBangla ? 'সঙ্গী বদলান' : 'Change Companion';
  String get pickerSheetTitle =>
      isBangla ? 'পছন্দের সঙ্গী বেছে নিন' : 'Choose Your Companion';
  String get pickerSheetSubtitle => isBangla
      ? 'আপনার কাজ বা টাইমারের সাথে সঙ্গীটি বড় হবে এবং সম্পন্ন হলে খামারে যোগ হবে।'
      : 'Your companion grows as you progress and joins your Farm when complete.';

  String companionKindName(CompanionKind kind) {
    switch (kind) {
      case CompanionKind.chick:
        return isBangla ? 'মুরগির ছানা' : 'Chick';
      case CompanionKind.dog:
        return isBangla ? 'সোনালি কুকুর' : 'Golden Dog';
      case CompanionKind.cat:
        return isBangla ? 'বিড়ালছানা' : 'Cat';
      case CompanionKind.bunny:
        return isBangla ? 'খরগোশ' : 'Bunny';
      case CompanionKind.duck:
        return isBangla ? 'হাঁসের ছানা' : 'Duckling';
      case CompanionKind.bird:
        return isBangla ? 'নীল পাখি' : 'Songbird';
      case CompanionKind.panda:
        return isBangla ? 'পান্ডা' : 'Panda';
      case CompanionKind.fox:
        return isBangla ? 'ছোট্ট শেয়াল' : 'Little Fox';
    }
  }

  String companionKindStageName(CompanionKind kind, int stageIndex) {
    switch (kind) {
      case CompanionKind.chick:
        return companionStageName(stageIndex);
      case CompanionKind.dog:
        return dogStageName(stageIndex);
      case CompanionKind.cat:
        return switch (stageIndex) {
          0 => isBangla ? 'ঘুমন্ত ছানা' : 'Sleepy Kitty',
          1 => isBangla ? 'ছোট্ট মিউ' : 'Tiny Kitty',
          2 => isBangla ? 'দুরন্ত বিড়াল' : 'Playful Cat',
          3 => isBangla ? 'চঞ্চল বিড়াল' : 'Nimble Cat',
          _ => isBangla ? 'রয়্যাল বিড়াল' : 'Royal Cat',
        };
      case CompanionKind.bunny:
        return switch (stageIndex) {
          0 => isBangla ? 'নরম ছানা' : 'Tiny Kit',
          1 => isBangla ? 'ছোট্ট খরগোশ' : 'Little Bunny',
          2 => isBangla ? 'লাফানো খরগোশ' : 'Hopping Bunny',
          3 => isBangla ? 'দ্রুত খরগোশ' : 'Swift Hare',
          _ => isBangla ? 'চাঁদ খরগোশ' : 'Moon Bunny',
        };
      case CompanionKind.duck:
        return switch (stageIndex) {
          0 => isBangla ? 'হাঁসের ডিম' : 'Duck Egg',
          1 => isBangla ? 'ছোট্ট হাঁসছানা' : 'Duckling',
          2 => isBangla ? 'সাঁতারু হাঁস' : 'Paddler',
          3 => isBangla ? 'নদীর হাঁস' : 'River Duck',
          _ => isBangla ? 'রাজহাঁস-ছানা' : 'Graceful Duck',
        };
      case CompanionKind.bird:
        return switch (stageIndex) {
          0 => isBangla ? 'পাখির ডিম' : 'Sky Egg',
          1 => isBangla ? 'নীড়ের ছানা' : 'Fledgling',
          2 => isBangla ? 'ডালে বসা পাখি' : 'Little Bird',
          3 => isBangla ? 'উড়ন্ত পাখি' : 'Sky Flyer',
          _ => isBangla ? 'গায়ক নীল পাখি' : 'Songbird',
        };
      case CompanionKind.panda:
        return switch (stageIndex) {
          0 => isBangla ? 'ছোট্ট পান্ডা' : 'Tiny Cub',
          1 => isBangla ? 'নরম ছানা' : 'Playful Cub',
          2 => isBangla ? 'বাঁশপ্রেমী পান্ডা' : 'Bamboo Panda',
          3 => isBangla ? 'তরুণ পান্ডা' : 'Young Panda',
          _ => isBangla ? 'মাস্টার পান্ডা' : 'Master Panda',
        };
      case CompanionKind.fox:
        return switch (stageIndex) {
          0 => isBangla ? 'শেয়ালছানা' : 'Fox Kit',
          1 => isBangla ? 'কৌতূহলী ছানা' : 'Curious Fox',
          2 => isBangla ? 'চঞ্চল শেয়াল' : 'Agile Fox',
          3 => isBangla ? 'ঝোপালো শেয়াল' : 'Swift Fox',
          _ => isBangla ? 'সোনালি শেয়াল' : 'Golden Fox',
        };
    }
  }

  String companionKindStageRange(CompanionKind kind, int stageIndex) {
    if (kind.startsAsEgg) {
      return companionStageRange(stageIndex);
    }
    return dogStageRange(stageIndex);
  }

  String companionKindBadge(CompanionKind kind, int stageIndex, int percent) {
    final step = stageIndex + 1;
    final name = companionKindStageName(kind, stageIndex);
    return isBangla
        ? 'ধাপ ${digits(step)}/${digits(5)} · $name · ${digits(percent)}%'
        : 'Stage $step/5 · $name · $percent%';
  }

  String companionStagesSheetTitle(CompanionKind kind) {
    final label = companionKindName(kind);
    return isBangla ? '$label · বেড়ে ওঠার ধাপ' : '$label · Growth Stages';
  }

  String companionStagesSheetSubtitle(CompanionKind kind) {
    if (kind == CompanionKind.dog || kind == CompanionKind.fox) {
      return isBangla
          ? 'কাজ বা টাইমারের সাথে সাথে সঙ্গীটি দৌড়ে বড় হবে।'
          : 'Your companion runs and grows bigger as progress advances.';
    }
    return isBangla
        ? 'অগ্রগতির সাথে সাথে সঙ্গীটি ধাপে ধাপে বড় হবে।'
        : 'Your companion evolves smoothly as progress advances.';
  }

  // Companion Farm System
  String farmVisitPill(int count) =>
      isBangla ? 'খামার · ${digits(count)}' : 'Farm · $count';
  String get farmContextRow => isBangla
      ? 'মাঠে ট্যাপ করে খাবার দিন অথবা ডিম সংগ্রহ করুন'
      : 'Tap meadow to drop food or collect eggs';
  String get farmFeedCta => isBangla ? 'খাবার দিন' : 'Drop Food';
  String get farmRosterTitle => isBangla ? 'খামারের সদস্যরা' : 'Farm Residents';
  String get farmMetricCompanions => isBangla ? 'প্রাণী' : 'Companions';
  String get farmMetricMeals => isBangla ? 'খাওয়ানো' : 'Meals Fed';
  String get farmMetricSpecies => isBangla ? 'প্রজাতি' : 'Species';
  String get farmCollectionTitle => isBangla ? 'সংগ্রহ' : 'Collection';
  String farmCountSummary(int count, int totalFed, int eggsCount) => isBangla
      ? '${digits(count)}টি প্রাণী · ${digits(totalFed)} বার খাওয়ানো · ${digits(eggsCount)}টি ডিম'
      : '$count companions · fed $totalFed× · $eggsCount eggs';
  String get farmSnackEggCollected =>
      isBangla ? 'খামার থেকে একটি ডিম সংগ্রহ করা হয়েছে' : 'Collected an egg from the Farm';
  String get farmEggReadyLabel =>
      isBangla ? 'ডিম পেড়েছে' : 'Egg ready';
  String farmNextEggLabel(Duration remaining) {
    if (remaining <= Duration.zero) {
      return farmEggReadyLabel;
    }
    if (remaining.inHours >= 1) {
      final h = remaining.inHours;
      return isBangla ? 'পরবর্তী ডিম ${digits(h)} ঘণ্টা পর' : 'Next egg in ${h}h';
    }
    final m = remaining.inMinutes.clamp(1, 59);
    return isBangla ? 'পরবর্তী ডিম ${digits(m)} মি. পর' : 'Next egg in ${m}m';
  }
  String get farmSourceFocus =>
      isBangla ? 'ফোকাস টাইমার থেকে' : 'From Focus Timer';
  String get farmSourceDaily =>
      isBangla ? 'দৈনিক কাজ থেকে' : 'From Daily Tasks';
  String farmFedCount(int count) =>
      isBangla ? '${digits(count)} বার খাওয়ানো' : 'Fed $count×';
  String get farmEmptyTitle =>
      isBangla ? 'খামার এখনো খালি' : 'Your Farm is Empty';
  String get farmEmptySubtitle => isBangla
      ? 'ফোকাস সেশন বা আজকের সব কাজ সম্পন্ন করলে সঙ্গী খামারে যোগ হবে'
      : 'Finish a Focus session or all Daily tasks to invite companions';
  String farmSnackJoined(CompanionKind kind) {
    final name = companionKindName(kind);
    return isBangla
        ? '$name আপনার খামারে যোগ হয়েছে!'
        : '$name joined your Farm!';
  }
  String get farmSnackFed =>
      isBangla ? 'খামারে খাবার দেওয়া হয়েছে' : 'Treats dropped on the meadow';
  String farmFoodLabel(FarmFoodType food) {
    switch (food) {
      case FarmFoodType.corn:
        return isBangla ? 'ভুট্টা' : 'Corn';
      case FarmFoodType.bone:
        return isBangla ? 'হাড়' : 'Bone';
    }
  }

  // Inline context row
  String todayContextSummary(DateTime date, int pendingCount) {
    final dateText = formatShortDate(date);
    return isBangla
        ? '$dateText · ${digits(pendingCount)}টি বাকি'
        : '$dateText · $pendingCount pending';
  }

  // Boards summary
  String boardsSummary(int boardCount, int totalPending) {
    return isBangla
        ? '${digits(boardCount)}টি তালিকা · ${digits(totalPending)}টি কাজ বাকি'
        : '$boardCount lists · $totalPending tasks remaining';
  }

  String boardTaskCount(int completed, int total) {
    return isBangla
        ? '${digits(completed)}/${digits(total)} সম্পন্ন'
        : '$completed/$total done';
  }

  // Planner & Search
  String get searchHint =>
      isBangla ? 'শিরোনাম বা নোট খুঁজুন...' : 'Search tasks or notes...';
  String get clearCompletedAction =>
      isBangla ? 'সম্পন্নগুলো মুছুন' : 'Clear Completed';
  String get noSearchMatches => isBangla
      ? 'আপনার খোঁজার সাথে মেলে এমন কোনো কাজ নেই'
      : 'No tasks match your search';

  // Empty States
  String get emptyTodayTitle =>
      isBangla ? 'এখানে কোনো কাজ নেই' : 'No tasks here yet';
  String get emptyTodaySubtitle => isBangla
      ? 'নতুন কাজ যোগ করতে নিচের বোতামে ট্যাপ করুন'
      : 'Tap New Task to plan your day calmly';
  String get emptyUpcomingTitle =>
      isBangla ? 'আসন্ন কোনো কাজ নেই' : 'No upcoming tasks';
  String get emptyUpcomingSubtitle => isBangla
      ? 'আগামীকাল বা এই সপ্তাহের কাজ এখানে দেখাবে'
      : 'Tasks scheduled for tomorrow or this week appear here';
  String get emptyCompletedTitle =>
      isBangla ? 'এখনো কোনো কাজ সম্পন্ন হয়নি' : 'No completed tasks yet';
  String get emptyCompletedSubtitle => isBangla
      ? 'সম্পন্ন করা কাজগুলো এখানে সংরক্ষিত থাকবে'
      : 'Tasks you finish will be archived here';
  String get emptyNotificationsTitle =>
      isBangla ? 'কোনো নতুন বিজ্ঞপ্তি নেই' : 'No notifications yet';
  String get emptyNotificationsSubtitle => isBangla
      ? 'কাজের সময়সূচি ও অগ্রগতির বার্তা এখানে পাবেন'
      : 'Task reminders and progress updates appear here';

  // Form & Detail Sheets
  String get createTaskTitle => isBangla ? 'নতুন কাজ' : 'New Task';
  String get editTaskTitle => isBangla ? 'কাজ সম্পাদনা' : 'Edit Task';
  String get fieldTitleLabel => isBangla ? 'কাজের শিরোনাম' : 'Task Title';
  String get fieldTitleHint => isBangla
      ? 'যেমন: প্রজেক্ট রিপোর্ট জমা দেওয়া'
      : 'e.g. Submit project report';
  String get fieldNotesLabel => isBangla ? 'নোট (ঐচ্ছিক)' : 'Notes (Optional)';
  String get fieldNotesHint => isBangla
      ? 'সংক্ষিপ্ত বিবরণ বা প্রসঙ্গ লিখুন...'
      : 'Add brief context or details...';
  String get fieldCategoryLabel => isBangla ? 'তালিকা' : 'Board';
  String get fieldCategoryPickerLabel => isBangla ? 'ক্যাটাগরি' : 'Category';
  String get autoDetectedBadge => isBangla ? 'অটো' : 'Auto';
  String get newCategoryTitle => isBangla ? 'নতুন ক্যাটাগরি' : 'New Category';
  String get addCategoryPill => isBangla ? 'ক্যাটাগরি' : 'Category';
  String get categoryNameHint => isBangla
      ? 'যেমন: স্বাস্থ্য, ফিন্যান্স, ফ্রিল্যান্স'
      : 'e.g. Health, Finance, Freelance';
  String get categoryColorLabel =>
      isBangla ? 'রঙ নির্বাচন করুন' : 'Accent Color';
  String get createCategoryCta =>
      isBangla ? 'ক্যাটাগরি তৈরি করুন' : 'Create Category';
  String get categoryNameError => isBangla
      ? 'অনুগ্রহ করে ক্যাটাগরির নাম লিখুন'
      : 'Please enter a category name';
  String get snackCategoryAdded =>
      isBangla ? 'নতুন ক্যাটাগরি যোগ করা হয়েছে' : 'Category created';
  String get snackCategoryDeleted =>
      isBangla ? 'ক্যাটাগরি মুছে ফেলা হয়েছে' : 'Category deleted';
  String get fieldPriorityLabel => isBangla ? 'অগ্রাধিকার' : 'Priority';
  String get fieldScheduleLabel => isBangla ? 'সময়সূচি' : 'Schedule';
  String get pickDateLabel => isBangla ? 'তারিখ বাছুন' : 'Pick Date';
  String get fieldTimeLabel => isBangla ? 'নির্ধারিত সময়' : 'Time Slot';
  String get pickTimeLabel => isBangla ? 'সময় বাছুন' : 'Pick Time';
  String get fieldSubtasksLabel => isBangla ? 'উপ-ধাপ' : 'Subtasks';
  String get addSubtaskHint =>
      isBangla ? 'নতুন উপ-ধাপ লিখুন...' : 'Add a subtask...';
  String get addSubtaskButton => isBangla ? 'যোগ' : 'Add';
  String get saveTaskCta => isBangla ? 'সংরক্ষণ করুন' : 'Save Task';
  String get updateTaskCta => isBangla ? 'আপডেট করুন' : 'Update Task';
  String get titleValidationError => isBangla
      ? 'অনুগ্রহ করে কাজের শিরোনাম লিখুন'
      : 'Please enter a task title';

  String get editAction => isBangla ? 'সম্পাদনা' : 'Edit';
  String get deleteAction => isBangla ? 'মুছে ফেলুন' : 'Delete';
  String get markDoneAction => isBangla ? 'সম্পন্ন চিহ্নিত করুন' : 'Mark Complete';
  String get markUndoneAction =>
      isBangla ? 'অসম্পন্ন হিসেবে ফিরিয়ে নিন' : 'Mark Pending';
  String get confirmDeleteTitle => isBangla ? 'কাজটি মুছে ফেলবেন?' : 'Delete task?';
  String get confirmDeleteBody => isBangla
      ? 'এই কাজটি এবং এর সকল উপ-ধাপ স্থায়ীভাবে মুছে যাবে।'
      : 'This task and its subtasks will be permanently removed.';
  String get confirmDeleteCategoryTitle =>
      isBangla ? 'ক্যাটাগরিটি মুছে ফেলবেন?' : 'Delete category?';
  String get confirmDeleteCategoryBody => isBangla
      ? 'এই ক্যাটাগরিটি মুছে যাবে এবং এর কাজগুলো সাধারণ তালিকায় থাকবে।'
      : 'This category will be removed and its tasks will stay in your list.';
  String get confirmClearCompletedTitle =>
      isBangla ? 'সম্পন্ন সব কাজ মুছে ফেলবেন?' : 'Clear completed tasks?';
  String get confirmClearCompletedBody => isBangla
      ? 'সম্পন্ন হওয়া সকল কাজ স্থায়ীভাবে মুছে যাবে।'
      : 'All completed tasks will be permanently removed.';
  String get confirmClearNotificationsTitle =>
      isBangla ? 'সব বিজ্ঞপ্তি মুছে ফেলবেন?' : 'Clear all notifications?';
  String get confirmClearNotificationsBody => isBangla
      ? 'ইনবক্সের সকল বিজ্ঞপ্তি স্থায়ীভাবে মুছে যাবে।'
      : 'All notifications in your inbox will be permanently removed.';
  String get cancelAction => isBangla ? 'বাতিল' : 'Cancel';

  String subtaskProgressLabel(int done, int total) {
    return isBangla
        ? '${digits(done)}/${digits(total)} ধাপ সম্পন্ন'
        : '$done/$total steps done';
  }

  // Notifications
  String get markAllRead => isBangla ? 'সব পঠিত করুন' : 'Mark All Read';
  String get clearAll => isBangla ? 'সব মুছুন' : 'Clear All';

  // Settings
  String get sectionAppearance => isBangla ? 'দৃশ্যমানতা' : 'Appearance';
  String get sectionLanguage => isBangla ? 'ভাষা' : 'Language';
  String get sectionPreferences => isBangla ? 'পছন্দসমূহ' : 'Preferences';
  String get sectionData => isBangla ? 'তথ্য ব্যবস্থাপনা' : 'Data';
  String get sectionLegal => isBangla ? 'আইনি ও তথ্য' : 'Legal & About';

  String get privacyPolicyLabel =>
      isBangla ? 'গোপনীয়তা নীতি' : 'Privacy Policy';
  String get termsLabel => isBangla ? 'শর্তাবলি' : 'Terms & Conditions';
  String get aboutAppLabel => isBangla ? 'পেকোডু সম্পর্কে' : 'About PekoDo';
  String get openSourceLicensesLabel =>
      isBangla ? 'ওপেন-সোর্স লাইসেন্স' : 'Open-Source Licenses';
  String get legalEffectiveDate =>
      isBangla ? 'কার্যকর তারিখ: ডিসেম্বর ২০২৬' : 'Effective: December 2026';
  String get aboutAppDescription => isBangla
      ? 'পেকোডু একটি অফলাইন-ফার্স্ট মিনিমাল টু-ডু, ফোকাস টাইমার এবং ২ডি কম্প্যানিয়ন ফার্ম অ্যাপ। আপনার সব তথ্য সম্পূর্ণ ব্যক্তিগতভাবে আপনার ডিভাইসেই সংরক্ষিত থাকে।'
      : 'PekoDo is an offline-first minimal to-do, focus timer, and 2D companion farm app. All your data stays privately on your device.';
  String get understoodCta => isBangla ? 'বুঝেছি' : 'Got It';

  List<({String title, String body})> get privacySections => isBangla
      ? const [
          (
            title: '১. ডিভাইসে স্থানীয় সংরক্ষণ',
            body:
                'আপনার সকল কাজ, কাস্টম ক্যাটাগরি, ফোকাস সেশন, ফার্ম কম্প্যানিয়ন এবং অ্যাপ সেটিংস শুধুমাত্র আপনার ডিভাইসের স্থানীয় স্টোরেজে সংরক্ষিত থাকে।',
          ),
          (
            title: '২. ব্যক্তিগত তথ্য সংগ্রহ নয়',
            body:
                'পেকোডু কোনো অ্যাকাউন্ট তৈরি, লগইন, অ্যানালিটিক্স ট্র্যাকিং বা তৃতীয় পক্ষের বিজ্ঞাপন ব্যবহার করে না এবং আপনার কোনো ব্যক্তিগত তথ্য সার্ভারে পাঠায় না।',
          ),
          (
            title: '৩. ফন্ট ও নেটওয়ার্ক ব্যবহার',
            body:
                'অ্যাপের টাইপোগ্রাফির জন্য গুগল ফন্টস প্রথমবার লোড হওয়ার পর ডিভাইসে ক্যাশ হয়ে যায়; এরপর সম্পূর্ণ অফলাইনেই অ্যাপ ব্যবহার করা যায়।',
          ),
          (
            title: '৪. আপনার তথ্যের পূর্ণ নিয়ন্ত্রণ',
            body:
                'আপনি যেকোনো সময় অ্যাপের ভেতর থেকে কাজ, ক্যাটাগরি বা বিজ্ঞপ্তি মুছে ফেলতে পারেন, অথবা অ্যাপ আনইনস্টল করলে ডিভাইস থেকে সব তথ্য স্থায়ীভাবে মুছে যাবে।',
          ),
        ]
      : const [
          (
            title: '1. Local-First Storage',
            body:
                'All your tasks, custom categories, focus sessions, Farm companions, and preferences are stored locally on your device.',
          ),
          (
            title: '2. Zero Personal Data Collection',
            body:
                'PekoDo requires no account or login, runs no analytics or ad trackers, and never transmits your personal tasks or notes to external servers.',
          ),
          (
            title: '3. Typography & Network',
            body:
                'App fonts may be cached on first launch via Google Fonts, after which the app works completely offline.',
          ),
          (
            title: '4. Your Data Control',
            body:
                'You can delete any task, category, or notification inside the app at any time, or uninstall the app to remove all locally stored data.',
          ),
        ];

  List<({String title, String body})> get termsSections => isBangla
      ? const [
          (
            title: '১. শর্তাবলি গ্রহণ',
            body:
                'পেকোডু ব্যবহার করার মাধ্যমে আপনি এই শর্তাবলি এবং আমাদের গোপনীয়তা নীতিতে সম্মতি প্রদান করছেন।',
          ),
          (
            title: '২. ব্যক্তিগত ব্যবহার',
            body:
                'অ্যাপটি আপনার দৈনন্দিন কাজ ও সময় ব্যবস্থাপনার ব্যক্তিগত সহায়ক হিসেবে তৈরি করা হয়েছে।',
          ),
          (
            title: '৩. স্থানীয় তথ্যের দায়িত্ব',
            body:
                'যেহেতু সব তথ্য শুধুমাত্র আপনার ডিভাইসেই সংরক্ষিত থাকে, তাই ডিভাইস পরিবর্তন বা অ্যাপ আনইনস্টল করলে পূর্বের তথ্য পুনরুদ্ধারযোগ্য নয়।',
          ),
          (
            title: '৪. মেধাস্বত্ব',
            body:
                'পেকোডুর ডিজাইন, কম্প্যানিয়ন চরিত্রসমূহ এবং ইন্টারফেস উপাদানসমূহ প্রযোজ্য মেধাস্বত্ব আইন দ্বারা সুরক্ষিত; ওপেন-সোর্স লাইব্রেরিসমূহ নিজ নিজ লাইসেন্সের অধীন।',
          ),
          (
            title: '৫. নীতিমালার পরিবর্তন',
            body:
                'অ্যাপের নতুন ফিচার যুক্ত হলে প্রয়োজনে এই শর্তাবলি ও গোপনীয়তা নীতি আপডেট করা হতে পারে, যা এই সেকশনেই দেখা যাবে।',
          ),
        ]
      : const [
          (
            title: '1. Acceptance of Terms',
            body:
                'By using PekoDo, you agree to these Terms & Conditions and our Privacy Policy.',
          ),
          (
            title: '2. Personal Use',
            body:
                'PekoDo is provided as a personal productivity, focus timer, and companion app for lawful everyday use.',
          ),
          (
            title: '3. Local Data Responsibility',
            body:
                'Because all data is stored strictly on your device without cloud sync, uninstalling the app or clearing app storage permanently removes your data.',
          ),
          (
            title: '4. Intellectual Property',
            body:
                'The PekoDo interface, companion artwork, and branding are protected; third-party packages remain under their respective open-source licenses.',
          ),
          (
            title: '5. Updates',
            body:
                'These terms may be updated alongside future app releases and will always be accessible from Settings.',
          ),
        ];

  String get themeLabel => isBangla ? 'থিম মোড' : 'Theme Mode';
  String get lightMode => isBangla ? 'লাইট' : 'Light';
  String get darkMode => isBangla ? 'ডার্ক' : 'Dark';

  String get languageLabel => isBangla ? 'অ্যাপের ভাষা' : 'App Language';
  String get englishLabel => 'English';
  String get banglaLabel => 'বাংলা';

  String get prefShowCompletedTitle =>
      isBangla ? 'আজকের তালিকায় সম্পন্ন কাজ দেখান' : 'Show Completed in Today';
  String get prefShowCompletedSubtitle => isBangla
      ? 'সম্পন্ন হওয়া কাজগুলো আজকের কার্ডে রেখে দিন'
      : 'Keep finished items visible inside Today list';

  String get prefRemindersTitle =>
      isBangla ? 'অগ্রগতি বিজ্ঞপ্তি' : 'Activity Notifications';
  String get prefRemindersSubtitle => isBangla
      ? 'কাজ সম্পন্ন হলে ইনবক্সে সংক্ষিপ্ত বার্তা যোগ করুন'
      : 'Log brief updates when tasks are completed';

  String get prefConfirmDeleteTitle =>
      isBangla ? 'মুছে ফেলার আগে নিশ্চিতকরণ' : 'Confirm Before Delete';
  String get prefConfirmDeleteSubtitle => isBangla
      ? 'কাজ মুছে ফেলার পূর্বে সতর্কতা বার্তা দেখান'
      : 'Ask confirmation before removing a task';

  String get resetDemoDataLabel =>
      isBangla ? 'নমুনা তালিকা পুনরায় সেট করুন' : 'Reset Sample Tasks';
  String get clearCompletedDataLabel =>
      isBangla ? 'সম্পন্ন হওয়া সব কাজ মুছুন' : 'Clear All Completed Tasks';

  // Snackbars
  String get snackTaskAdded =>
      isBangla ? 'নতুন কাজ যোগ করা হয়েছে' : 'Task added';
  String get snackTaskUpdated =>
      isBangla ? 'কাজটি আপডেট করা হয়েছে' : 'Task updated';
  String get snackTaskDeleted =>
      isBangla ? 'কাজটি মুছে ফেলা হয়েছে' : 'Task deleted';
  String snackClearedCompleted(int count) => isBangla
      ? '${digits(count)}টি সম্পন্ন কাজ মুছে ফেলা হয়েছে'
      : 'Cleared $count completed tasks';
  String get snackNoCompletedToClear => isBangla
      ? 'মুছে ফেলার মতো কোনো সম্পন্ন কাজ নেই'
      : 'No completed tasks to clear';
  String get snackResetDone =>
      isBangla ? 'নমুনা তালিকা পুনরায় লোড করা হয়েছে' : 'Sample tasks restored';

  // Date & Time Formatting (Strict zero cross-language leakage)
  String formatShortDate(DateTime date) {
    const enMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const bnMonths = [
      'জানু',
      'ফেব্রু',
      'মার্চ',
      'এপ্রিল',
      'মে',
      'জুন',
      'জুলাই',
      'আগস্ট',
      'সেপ্টে',
      'অক্টো',
      'নভে',
      'ডিসে',
    ];
    const enWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const bnWeekdays = ['সোম', 'মঙ্গল', 'বুধ', 'বৃহঃ', 'শুক্র', 'শনি', 'রবি'];

    final wd = date.weekday - 1;
    final mo = date.month - 1;
    if (isBangla) {
      return '${bnWeekdays[wd]}, ${digits(date.day)} ${bnMonths[mo]}';
    }
    return '${enWeekdays[wd]}, ${enMonths[mo]} ${date.day}';
  }

  String formatTime(int? hour, int? minute) {
    if (hour == null || minute == null) return anytime;
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    if (isBangla) {
      final period = _banglaDayPeriod(hour);
      return '$period ${digits(h12)}:${digits(mm)}';
    }
    final period = hour < 12 ? 'AM' : 'PM';
    return '$h12:$mm $period';
  }

  String _banglaDayPeriod(int hour) {
    if (hour >= 5 && hour < 12) return 'সকাল';
    if (hour >= 12 && hour < 16) return 'দুপুর';
    if (hour >= 16 && hour < 18) return 'বিকাল';
    if (hour >= 18 && hour < 20) return 'সন্ধ্যা';
    return 'রাত';
  }

  String relativeTime(DateTime timestamp, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final diff = ref.difference(timestamp);
    if (diff.inMinutes < 1) {
      return isBangla ? 'এইমাত্র' : 'Just now';
    }
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return isBangla ? '${digits(m)} মি. আগে' : '${m}m ago';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      return isBangla ? '${digits(h)} ঘণ্টা আগে' : '${h}h ago';
    }
    final d = diff.inDays;
    return isBangla ? '${digits(d)} দিন আগে' : '${d}d ago';
  }
}
