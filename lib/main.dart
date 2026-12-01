/// Hareg Bingo application entry point.
library;

import 'package:flutter/material.dart';

import 'controllers/bingo_controller.dart';
import 'screens/home_screen.dart';
import 'services/card_storage.dart';
import 'theme/app_theme.dart';

/// Boots the app with preferences loaded before the first frame.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CardStorage.setup();
  runApp(const HaregBingoApp());
}

/// Root of Hareg Bingo - a 75-ball cartela bingo player & optional caller.
class HaregBingoApp extends StatelessWidget {
  const HaregBingoApp({super.key, this.controller});

  final BingoController? controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hareg Bingo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeScreen(controller: controller),
    );
  }
}
