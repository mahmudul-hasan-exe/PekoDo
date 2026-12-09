# PekoDo

A calm, offline-first **Monochrome Editorial & Bento Minimal** To-Do, Focus Timer, and Daily Story app built with Flutter — featuring seamless Light & Dark modes, strict 1-to-1 **English & Bangla (বাংলা)** localization, **8 Notion-style editorial characters**, and an interactive **Soft Mochi** focus buddy.

## Features

- **Today (`আজ`):**
  - Clean Bento metrics (`Completed`, `Remaining`, `Progress`), quick filter pills (`All`, `Pending`, `Completed`, `Priority`), and swipe/tap task management with subtasks, stars, and auto-detected categories.
  - **8 Monochrome Editorial Characters:** `Book Reader`, `Deep Work`, `Coffee Break`, `Journaling`, `Plant Lover`, `Calm Mind`, `Creative Sketch`, and `Night Study` (WebP Light & Dark variants).
  - **Smart Auto-Mood & Live Character Modes:** Automatically adapts to your daily progress or lets you trigger each character's mode (`Daily 1-Line Reflection`, `2-Minute Calm Breathing Break`, `Habit Streak Garden`, `Start Focus`, or `Quick Plan`) and cycle interactive character whispers.
- **Focus & Journey (`ফোকাস` ও `গল্প`):**
  - **Interactive Soft Mochi Focus Buddy:** 60fps autonomous & touch-reactive desk buddy with 13 expressions (eye-tracking, tap surprise, rapid-tap dizzy, rub/pet happy blush, long-press starry eyes, yawn-to-sleep cycle, singing, and calm focus mode).
  - **Daily Story Chapters (`Journey` / `গল্প`):** Reverse-chronological daily chapters recording your streak, completed tasks, focus sessions, and 1-line reflections.
- **Boards (`বোর্ড`):** Category filter strip with built-in and custom user-created categories.
- **Offline-First & Bilingual:** `Poppins` and `Anek Bangla` fonts bundled offline in `google_fonts/` with full Bengali digit & unit localization (`০–৯`).

## Getting Started

```bash
flutter pub get
flutter analyze
flutter test
```

### Build Release APK (arm64-v8a)

```bash
flutter build apk --release --split-per-abi
```

## License

This project is licensed under the [MIT License](LICENSE).
