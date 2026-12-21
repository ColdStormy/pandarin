# Pandarin

Bare-bones offline Chinese vocabulary trainer (Flutter, Linux + Android + Windows).

- Create cards (Han, Pinyin, Deutsch).
- Drill in three directions: Han → Pinyin/Deutsch, Deutsch → Pinyin/Han, Pinyin → Deutsch.
- Pinyin answers accept tone marks or numbers (`nǐ hǎo` = `ni3hao3`).
- Settings → Import / Export lectures as CSV: one file per lecture, header
  `hanzi,pinyin,german`, lecture name = file name (importing an existing name
  replaces its cards). Samples are in `lectures/`. On Linux the file dialogs
  need `zenity` or `kdialog`.

## Development

```bash
dart run build_runner build   # after changing lib/db.dart
flutter test
flutter run -d linux
flutter run -d linux -t lib/main_demo.dart   # sample data with statistics, separate database; desktop only, run from the project folder
flutter run -d windows        # or: flutter build windows
```

Windows builds need Visual Studio with the "Desktop development with C++" workload.

Android builds need a JDK ≤ 25 (e.g. `JAVA_HOME=/opt/android-studio/jbr`) and `ANDROID_HOME=~/Android/Sdk`.
