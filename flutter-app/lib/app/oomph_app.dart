import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../screens/home_shell.dart';
import '../screens/onboarding_screen.dart';
import '../screens/startup_error_screen.dart';
import '../screens/splash_screen.dart';
import '../services/api_client.dart';
import '../services/local_store.dart';
import '../services/token_store.dart';
import 'app_controller.dart';
import 'theme.dart';

class OomphApp extends StatefulWidget {
  const OomphApp({super.key, required this.store});

  final LocalStore store;

  @override
  State<OomphApp> createState() => _OomphAppState();
}

class _OomphAppState extends State<OomphApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppController(
      store: widget.store,
      api: ApiClient(),
      tokenStore: SecureTokenStore(),
    );
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: MaterialApp(
        title: 'Oomph-it!',
        debugShowCheckedModeBanner: false,
        theme: buildOomphTheme(brightness: Brightness.light),
        darkTheme: buildOomphTheme(brightness: Brightness.dark),
        themeMode: ThemeMode.system,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: const RootGate(),
      ),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    if (controller.isLoading) {
      return const SplashScreen();
    }
    if (controller.startupError != null) {
      return StartupErrorScreen(
        message: controller.startupError!,
        onRetry: controller.initialize,
      );
    }
    if (controller.needsOnboarding) {
      return const OnboardingScreen();
    }
    return const HomeShell();
  }
}
