# chinese_vocab

Bare-bones offline Chinese vocabulary trainer (Flutter, Linux + Android).

- Create cards (Han, Pinyin, Deutsch), optionally filled from the bundled HanDeDict.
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
```

Android builds need a JDK ≤ 25 (e.g. `JAVA_HOME=/opt/android-studio/jbr`) and `ANDROID_HOME=~/Android/Sdk`.

## Dictionary

`assets/handedict.u8.gz` is [HanDeDict](https://handedict.zydeo.net/) (CC BY-SA 3.0),
with the per-entry edit history stripped.
