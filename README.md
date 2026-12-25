# Pandarin

Bare-bones offline Chinese vocabulary trainer (Flutter, Linux + Android + Windows).

- Create cards (Han, Pinyin, Deutsch).
- Drill in three directions: Han → Pinyin/Deutsch, Deutsch → Pinyin/Han, Pinyin → Deutsch.
- Browse the cards of chosen lectures without being asked: tap to turn, swipe to move.
- Pinyin answers accept tone marks or numbers (`nǐ hǎo` = `ni3hao3`).
- Settings → Import / Export lectures as CSV: one file per lecture, header
  `hanzi,pinyin,german`, lecture name = file name (importing an existing name
  replaces its cards). Samples are in `lectures/`. On Linux the file dialogs
  need `zenity` or `kdialog`.

## Fonts

Inter, Noto Sans SC and Noto Serif SC are bundled in `fonts/`, so the app needs no
internet. The Chinese fonts contain the common GB2312 characters; rarer ones use
the system font. To rebuild them: `pip install fonttools && python3 tool/build_fonts.py`.
License: `fonts/OFL.txt`.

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

## Android releases

Actions → **Release APK** → *Run workflow* publishes a signed `pandarin.apk`
under Releases; installing it over the previous one keeps the data.
The APK is built for 64-bit ARM (`arm64-v8a`) devices only.

It needs two repository secrets: `KEYSTORE_BASE64` (`base64 -w0` of the
keystore, key alias `pandarin`) and `KEYSTORE_PASSWORD`. Back up both: without
the same key, updating means uninstalling, which deletes the data.
