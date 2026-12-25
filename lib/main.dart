import 'package:flutter/material.dart';

import 'app.dart';
import 'db.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(App(db: AppDb()));
}
