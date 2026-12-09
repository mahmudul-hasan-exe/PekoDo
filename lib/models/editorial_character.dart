enum EditorialCharacter {
  reader,
  focus,
  celebration,
  journaling,
  plantCare,
  meditation,
  creative,
  nightOwl,
}

extension EditorialCharacterX on EditorialCharacter {
  String get darkAsset => switch (this) {
        EditorialCharacter.reader =>
          'assets/illustrations/home_reader_dark.webp',
        EditorialCharacter.focus =>
          'assets/illustrations/focus_study_dark.webp',
        EditorialCharacter.celebration =>
          'assets/illustrations/tasks_done_dark.webp',
        EditorialCharacter.journaling =>
          'assets/illustrations/journal_writer_dark.webp',
        EditorialCharacter.plantCare =>
          'assets/illustrations/plant_lover_dark.webp',
        EditorialCharacter.meditation =>
          'assets/illustrations/calm_meditator_dark.webp',
        EditorialCharacter.creative =>
          'assets/illustrations/creative_sketch_dark.webp',
        EditorialCharacter.nightOwl =>
          'assets/illustrations/night_owl_dark.webp',
      };

  String get lightAsset => switch (this) {
        EditorialCharacter.reader =>
          'assets/illustrations/home_reader_light.webp',
        EditorialCharacter.focus =>
          'assets/illustrations/focus_study_light.webp',
        EditorialCharacter.celebration =>
          'assets/illustrations/tasks_done_light.webp',
        EditorialCharacter.journaling =>
          'assets/illustrations/journal_writer_light.webp',
        EditorialCharacter.plantCare =>
          'assets/illustrations/plant_lover_light.webp',
        EditorialCharacter.meditation =>
          'assets/illustrations/calm_meditator_light.webp',
        EditorialCharacter.creative =>
          'assets/illustrations/creative_sketch_light.webp',
        EditorialCharacter.nightOwl =>
          'assets/illustrations/night_owl_light.webp',
      };

  String assetFor({required bool isDark}) => isDark ? darkAsset : lightAsset;

  String label(bool isBangla) => switch (this) {
        EditorialCharacter.reader => isBangla ? 'বই পড়া' : 'Book Reader',
        EditorialCharacter.focus => isBangla ? 'মনোযোগী কাজ' : 'Deep Work',
        EditorialCharacter.celebration => isBangla ? 'কফি ব্রেক' : 'Coffee Break',
        EditorialCharacter.journaling => isBangla ? 'ডায়েরি লেখা' : 'Journaling',
        EditorialCharacter.plantCare => isBangla ? 'গাছের যত্ন' : 'Plant Lover',
        EditorialCharacter.meditation => isBangla ? 'প্রশান্ত মন' : 'Calm Mind',
        EditorialCharacter.creative =>
          isBangla ? 'সৃজনশীল স্কেচ' : 'Creative Sketch',
        EditorialCharacter.nightOwl =>
          isBangla ? 'রাতের পড়াশোনা' : 'Night Study',
      };

  String tagline(bool isBangla) => switch (this) {
        EditorialCharacter.reader =>
          isBangla ? 'শান্ত পরিকল্পনা' : 'Calm Planning',
        EditorialCharacter.focus => isBangla ? 'গভীর মনোযোগ' : 'Deep Focus',
        EditorialCharacter.celebration =>
          isBangla ? 'কাজের শেষে বিরতি' : 'Earned Rest',
        EditorialCharacter.journaling => isBangla ? 'দৈনিক নোট' : 'Daily Notes',
        EditorialCharacter.plantCare =>
          isBangla ? 'নিয়মিত অভ্যাস' : 'Steady Habit',
        EditorialCharacter.meditation =>
          isBangla ? 'ধীর শ্বাস-প্রশ্বাস' : 'Mindful Breath',
        EditorialCharacter.creative =>
          isBangla ? 'নতুন ভাবনা' : 'Fresh Ideas',
        EditorialCharacter.nightOwl =>
          isBangla ? 'নীরব রাতের কাজ' : 'Quiet Evening',
      };

  String actionLabel(bool isBangla) => switch (this) {
        EditorialCharacter.reader =>
          isBangla ? 'দ্রুত কাজ যোগ' : 'Quick Plan',
        EditorialCharacter.focus =>
          isBangla ? 'ডিপ ফোকাস শুরু' : 'Start Focus',
        EditorialCharacter.celebration =>
          isBangla ? '২ মি. শ্বাস বিরতি' : '2m Calm Break',
        EditorialCharacter.journaling =>
          isBangla ? 'আজকের ১ লাইন নোট' : 'Daily 1-Line Note',
        EditorialCharacter.plantCare =>
          isBangla ? 'ধারাবাহিকতা দেখুন' : 'View Streak',
        EditorialCharacter.meditation =>
          isBangla ? '২ মি. শ্বাস বিরতি' : '2m Calm Break',
        EditorialCharacter.creative =>
          isBangla ? 'আজকের ১ লাইন নোট' : 'Daily 1-Line Note',
        EditorialCharacter.nightOwl =>
          isBangla ? 'ডিপ ফোকাস শুরু' : 'Start Focus',
      };

  List<String> whispers(bool isBangla) => switch (this) {
        EditorialCharacter.reader => isBangla
            ? const [
                'একটি কাজ দিয়েই দিন শুরু করুন।',
                'ধীরে এবং স্থিরভাবে এগোনোই যথেষ্ট।',
                'আজকের সবচেয়ে জরুরি কাজটি আগে নিন।',
              ]
            : const [
                'Start your day with one clear step.',
                'Slow and steady is more than enough.',
                'Pick what matters most right now.',
              ],
        EditorialCharacter.focus => isBangla
            ? const [
                'মনোযোগ ধরে রাখুন, ফল আসবেই।',
                'এক সময়ে শুধু একটি কাজেই মন দিন।',
                'গভীর কাজের প্রতিটি মিনিট মূল্যবান।',
              ]
            : const [
                'Stay with one task at a time.',
                'Quiet focus turns effort into progress.',
                'Protect this block of deep work.',
              ],
        EditorialCharacter.celebration => isBangla
            ? const [
                'দারুণ! এবার একটু প্রশান্তির বিরতি নিন।',
                'আজকের লক্ষ্য সুন্দরভাবে সম্পন্ন হয়েছে।',
                'কাজের পর নিজের জন্য একটু সময় রাখুন।',
              ]
            : const [
                'Well done. Take a calm breath.',
                'Everything planned is neatly wrapped up.',
                'Enjoy an unhurried break now.',
              ],
        EditorialCharacter.journaling => isBangla
            ? const [
                'লিখে রাখলে চিন্তা অনেক হালকা হয়।',
                'ছোট ছোট নোটই বড় পরিকল্পনা গড়ে।',
                'আজকের জরুরি কথাগুলো গুছিয়ে নিন।',
              ]
            : const [
                'Writing it down clears your mind.',
                'Small notes build big clarity.',
                'Sketch out the next simple move.',
              ],
        EditorialCharacter.plantCare => isBangla
            ? const [
                'প্রতিদিনের ছোট যত্নেই বড় পরিবর্তন আসে।',
                'নিয়মিত অভ্যাসই সাফল্যের চাবিকাঠি।',
                'ধৈর্য ধরে নিজের গতিতে এগিয়ে যান।',
              ]
            : const [
                'Small daily care grows lasting habits.',
                'Consistency beats rushing every time.',
                'Keep growing at your own calm pace.',
              ],
        EditorialCharacter.meditation => isBangla
            ? const [
                'মন শান্ত থাকলে কাজ সহজ হয়।',
                'গভীর শ্বাস নিন, তাড়াহুড়ো করবেন না।',
                'নীরব কয়েক মিনিটই শক্তি ফিরিয়ে আনে।',
              ]
            : const [
                'A calm mind makes every task lighter.',
                'Breathe steadily without rushing.',
                'A quiet minute resets your energy.',
              ],
        EditorialCharacter.creative => isBangla
            ? const [
                'নতুন আইডিয়া লিখে বা এঁকে রাখুন।',
                'প্রতিটি ছোট ভাবনা থেকেই বড় সৃষ্টি।',
                'নিজের সৃজনশীলতাকে সময় দিন।',
              ]
            : const [
                'Capture fresh ideas before they fade.',
                'Every big project starts as a sketch.',
                'Give your curiosity room to explore.',
              ],
        EditorialCharacter.nightOwl => isBangla
            ? const [
                'রাতের নীরবতায় মনোযোগ সবচেয়ে গভীর হয়।',
                'শান্ত পরিবেশে একটি সেশন শেষ করুন।',
                'ঘুমের আগে দিনের কাজ গুছিয়ে নিন।',
              ]
            : const [
                'Quiet nights bring the deepest focus.',
                'Finish one calm session before rest.',
                'Wrap up tonight with clear peace of mind.',
              ],
      };
}

class DailyStoryChapter {
  final String dateKey;
  final DateTime date;
  final int chapterNumber;
  final int completedTasks;
  final int totalTasks;
  final int focusSessions;
  final String? reflection;
  final EditorialCharacter character;

  const DailyStoryChapter({
    required this.dateKey,
    required this.date,
    required this.chapterNumber,
    required this.completedTasks,
    required this.totalTasks,
    required this.focusSessions,
    required this.reflection,
    required this.character,
  });
}
