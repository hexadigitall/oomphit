import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:oomph_it/app/app_controller.dart';
import 'package:oomph_it/app/theme.dart';
import 'package:oomph_it/models/catalog.dart';
import 'package:oomph_it/models/enums.dart';
import 'package:oomph_it/models/location.dart';
import 'package:oomph_it/models/profile.dart';
import 'package:oomph_it/screens/home_shell.dart';
import 'package:oomph_it/screens/onboarding_screen.dart';
import 'package:oomph_it/services/api_client.dart';
import 'package:oomph_it/services/local_store.dart';
import 'package:oomph_it/services/token_store.dart';

Future<ExerciseCatalog> _loadCatalog() async {
  final raw = File('assets/data/exercises.json').readAsStringSync();
  return ExerciseCatalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

Future<AppController> _controller() async {
  SharedPreferences.setMockInitialValues({});
  final store = await LocalStore.create();
  final api = ApiClient(
    client: MockClient((request) async {
      return http.Response(
        jsonEncode({'message': 'Offline in test'}),
        503,
        headers: {'content-type': 'application/json'},
      );
    }),
  );
  final controller = AppController(
    store: store,
    api: api,
    tokenStore: MemoryTokenStore(),
    catalogOverride: await _loadCatalog(),
  );
  await controller.initialize();
  return controller;
}

UserProfile _profile() {
  return UserProfile(
    displayName: 'Alex',
    goal: Goal.generalHealth,
    experience: Experience.beginner,
    daysPerWeek: 3,
    sessionMinutes: 30,
    unitSystem: UnitSystem.kg,
    limitations: const [],
    timezone: 'UTC',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('guest can finish onboarding and generate a plan', (tester) async {
    final controller = await _controller();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: MaterialApp(
          theme: buildOomphTheme(brightness: Brightness.light),
          home: const OnboardingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Build my plan'), findsOneWidget);
    await tester.tap(find.text('Build my plan'));
    await tester.pumpAndSettle();

    expect(find.textContaining('What should this'), findsOneWidget);
    await tester.tap(find.text('Lose fat'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Intermediate'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Create my 4-week plan'), findsOneWidget);
    await tester.tap(find.text('Create my 4-week plan'));
    await tester.pump();
    await tester.runAsync(() async {
      for (var i = 0; i < 100 && controller.needsOnboarding; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();

    expect(controller.program, isNotNull);
    expect(controller.program!.days, hasLength(12));
    expect(controller.needsOnboarding, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home, preview, and workout logging work end to end',
      (tester) async {
    final controller = await _controller();
    addTearDown(controller.dispose);

    final locations = LocationProfile.defaults();
    await controller.completeOnboarding(
      profile: _profile(),
      locations: locations,
      activeLocationId: locations.first.id,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: MaterialApp(
          theme: buildOomphTheme(brightness: Brightness.light),
          home: const HomeShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Start workout'), findsOneWidget);
    await tester.tap(find.text('Start workout'));
    await tester.pumpAndSettle();

    expect(find.text('Start workout'), findsOneWidget);
    await tester.tap(find.text('Start workout'));
    await tester.pumpAndSettle();

    expect(find.text('Log this set'), findsOneWidget);
    await tester.ensureVisible(find.text('Log this set'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log this set'));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.flag_outlined));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Save this workout?'), findsOneWidget);
    expect(find.textContaining('1 set'), findsOneWidget);
    await tester.tap(find.text('Save workout'));
    await tester.pumpAndSettle();

    expect(controller.sessions, hasLength(1));
    expect(controller.completedDayIds, isNotEmpty);
    expect(tester.takeException(), isNull);
  });
}
