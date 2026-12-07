import 'package:flutter/material.dart';
import 'src/app.dart';
import 'src/data/datasources/local/database/database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;

  runApp(const App());
}