/// Hareg Bingo application entry point.
library;

import 'package:flutter/material.dart';

import 'controllers/bingo_controller.dart';
import 'l10n/l10n.dart';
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
///
/// Owns the controller when none is supplied so the [MaterialApp.locale] can
/// follow the language chosen in the app and persist across restarts.
class HaregBingoApp extends StatefulWidget {
  const HaregBingoApp({super.key, this.controller});

  final BingoController? controller;

  @override
  State<HaregBingoApp> createState() => _HaregBingoAppState();
}

class _HaregBingoAppState extends State<HaregBingoApp> {
  late final BingoController _controller;
  late final bool _ownsController;
  late String _languageCode;
  late String _themeModeCode;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? BingoController();
    _languageCode = _controller.languageCode;
    _themeModeCode = _controller.themeModeCode;
    _controller.addListener(_syncPreferences);
  }

  /// Rebuilds only when the language or theme preference changes.
  void _syncPreferences() {
    final String code = _controller.languageCode;
    final String theme = _controller.themeModeCode;
    if ((code != _languageCode || theme != _themeModeCode) && mounted) {
      setState(() {
        _languageCode = code;
        _themeModeCode = theme;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_syncPreferences);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  ThemeMode _themeMode(String code) => switch (code) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (BuildContext context) =>
          AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: Locale(_languageCode),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode(_themeModeCode),
      home: HomeScreen(controller: _controller),
    );
  }
}
