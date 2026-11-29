import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/deep_link.dart';
import 'screens/onboarding_screen.dart';
import 'screens/shell.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GuineeEcoApp());
}

class GuineeEcoApp extends StatefulWidget {
  const GuineeEcoApp({super.key});
  @override
  State<GuineeEcoApp> createState() => _GuineeEcoAppState();
}

class _GuineeEcoAppState extends State<GuineeEcoApp> {
  final state = AppState();
  late final Future<void> _ready = Future.wait([state.init(), Future.delayed(const Duration(milliseconds: 1900))]);
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    _ready.then((_) {
      applyDeepLinkSettings(state);
      setState(() => _splashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Guinée Eco',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: state.themeMode,
          locale: const Locale('fr'),
          supportedLocales: const [Locale('fr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            child: !_splashDone
                ? const SplashScreen(key: ValueKey('splash'))
                : deepLink(state) ??
                    (state.onboardingDone ? const Shell(key: ValueKey('shell')) : const OnboardingScreen(key: ValueKey('onboarding'))),
          ),
        ),
      ),
    );
  }
}
