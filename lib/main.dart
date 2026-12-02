import 'package:flutter/material.dart';

import 'app.dart';
import 'db.dart';

void main() {
  // buildTheme() loads fonts, which needs the bindings; runApp would be too late.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(App(db: AppDb()));
}
