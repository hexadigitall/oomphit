import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../engines/progress_calculator.dart';
import '../engines/program_engine.dart';
import '../engines/substitution_engine.dart';
import '../engines/session_adapter.dart';
import '../models/catalog.dart';
import '../models/location.dart';
import '../models/profile.dart';
import '../models/program.dart';
import '../models/progress.dart';
import '../models/session.dart';
import '../services/api_client.dart';
import '../services/local_store.dart';
import '../services/token_store.dart';

class AppController extends ChangeNotifier {
  AppController({
    required LocalStore store,
    required ApiClient api,
    required TokenStore tokenStore,
    ExerciseCatalog? catalogOverride,
  })  : _store = store,
        _api = api,
        _tokenStore = tokenStore,
        _catalogOverride = catalogOverride;

  final LocalStore _store;
  final ApiClient _api;
  final TokenStore _tokenStore;
  final ExerciseCatalog? _catalogOverride;
  final Uuid _uuid = const Uuid();

  bool _isLoading = true;
  String? _startupError;
  ExerciseCatalog? _catalog;
  UserProfile? _profile;
  List<LocationProfile> _locations = [];
  ProgramPlan? _program;
  List<WorkoutSessionRecord> _sessions = [];
  String? _activeLocationId;
  bool _isAuthenticated = false;
  String? _authEmail;
  bool _syncPending = false;
  bool _isSyncing = false;
  bool _isPro = false;
  bool _didPlantDemoSeed = false;

  bool get isLoading => _isLoading;
  String? get startupError => _startupError;
  ExerciseCatalog? get catalog => _catalog;
  UserProfile? get profile => _profile;
  List<LocationProfile> get locations => List.unmodifiable(_locations);
  ProgramPlan? get program => _program;
  List<WorkoutSessionRecord> get sessions => List.unmodifiable(_sessions);
  String? get activeLocationId => _activeLocationId;
  bool get isAuthenticated => _isAuthenticated;
  String? get authEmail => _authEmail;
  bool get syncPending => _syncPending;
  bool get isSyncing => _isSyncing;
  bool get isPro => _isPro;
  bool get needsOnboarding =>
      _profile == null || !_profile!.isOnboarded || _program == null;
  String get apiBaseUrl => _api.baseUrl;

  LocationProfile? get activeLocation {
    if (_locations.isEmpty) {
      return null;
    }
    for (final location in _locations) {
      if (location.id == _activeLocationId && location.isActive) {
        return location;
      }
    }
    for (final location in _locations) {
      if (location.isActive) {
        return location;
      }
    }
    return _locations.first;
  }

  Set<String> get completedDayIds {
    return _sessions
        .where((session) => session.dayId != null && session.completedAt != null)
        .map((session) => session.dayId!)
        .toSet();
  }

  ProgramDay? get nextDay => _program?.nextIncompleteDay(completedDayIds);

  ProgressSummary get progress {
    final catalog = _catalog;
    if (catalog == null) {
      return ProgressSummary.empty();
    }
    return ProgressCalculator(catalog).calculate(_sessions);
  }

  SessionAdapter? get sessionAdapter {
    final catalog = _catalog;
    if (catalog == null) {
      return null;
    }
    return SessionAdapter(
      catalog: catalog,
      substitutionEngine: SubstitutionEngine(catalog),
    );
  }

  String get greetingName {
    final name = _profile?.displayName?.trim();
    if (name == null || name.isEmpty) {
      return 'there';
    }
    return name.split(' ').first;
  }

  Future<void> initialize() async {
    _isLoading = true;
    _startupError = null;
    notifyListeners();
    try {
      final bundled = _catalogOverride ?? await _loadBundledCatalog();
      final cached = _store.loadCatalog();
      _catalog = cached != null && cached.version >= bundled.version
          ? cached
          : bundled;
      if (_catalog != bundled) {
        await _store.saveCatalog(_catalog!);
      }

      _profile = _store.loadProfile();
      _locations = _store.loadLocations();
      _program = _store.loadProgram();
      _sessions = _store.loadSessions();
      _activeLocationId = _store.loadActiveLocationId();
      _syncPending = _store.loadPendingSync();
      _isPro = _store.loadPro();
      _authEmail = _store.loadAuthEmail();

      final savedBaseUrl = _store.loadApiBaseUrl();
      if (savedBaseUrl != null && savedBaseUrl.isNotEmpty) {
        _api.updateBaseUrl(savedBaseUrl);
      }

      final token = await _tokenStore.read();
      if (token != null && token.isNotEmpty) {
        _isAuthenticated = true;
        _api.setToken(token);
      }

      if (_profile != null && _locations.isEmpty) {
        _locations = LocationProfile.defaults();
        await _store.saveLocations(_locations);
      }

      if (_activeLocationId == null ||
          !_locations.any((location) => location.id == _activeLocationId)) {
        _activeLocationId =
            _locations.isNotEmpty ? _locations.first.id : null;
      }

      _isLoading = false;
      notifyListeners();
      unawaited(_backgroundRefresh());
    } catch (error) {
      _startupError = 'Oomph-it! could not open your local data. $error';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ExerciseCatalog> _loadBundledCatalog() async {
    final raw = await rootBundle.loadString('assets/data/exercises.json');
    return ExerciseCatalog.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  Future<void> _backgroundRefresh() async {
    await refreshCatalog();
    if (!_isAuthenticated) {
      return;
    }

    if (_syncPending) {
      final synced = await syncNow();
      if (!synced) {
        return;
      }
    }

    await _bootstrapFromServer();
  }

  Future<void> refreshCatalog() async {
    try {
      final json = await _api.fetchCatalog();
      final remote = ExerciseCatalog.fromJson(json);
      if (_catalog == null || remote.version >= _catalog!.version) {
        _catalog = remote;
        await _store.saveCatalog(remote);
        notifyListeners();
      }
    } on ApiException {
      // Offline is a supported state.
    }
  }

  Future<void> completeOnboarding({
    required UserProfile profile,
    required List<LocationProfile> locations,
    required String activeLocationId,
  }) async {
    final completedProfile = profile.copyWith(
      onboardingCompletedAt: DateTime.now(),
    );
    _profile = completedProfile;
    _locations = locations;
    _activeLocationId = activeLocationId;

    await _store.saveProfile(completedProfile);
    await _store.saveLocations(locations);
    await _store.saveActiveLocationId(activeLocationId);

    _generatePlan();
    await _store.saveProgram(_program);
    notifyListeners();
    await _markAndSync();
  }

  void _generatePlan() {
    final profile = _profile;
    final location = activeLocation;
    final catalog = _catalog;
    if (profile == null || location == null || catalog == null) {
      return;
    }

    final result = ProgramEngine(catalog).generate(
      profile: profile,
      location: location,
    );
    _program = result.program;
  }

  Future<void> regenerateProgram() async {
    final profile = _profile;
    final location = activeLocation;
    if (profile == null || location == null) {
      return;
    }
    _generatePlan();
    await _store.saveProgram(_program);
    notifyListeners();
    await _markAndSync();
  }

  Future<void> updateProfile(
    UserProfile updated, {
    bool regenerate = false,
  }) async {
    _profile = updated.copyWith(
      onboardingCompletedAt:
          updated.onboardingCompletedAt ?? DateTime.now(),
    );
    await _store.saveProfile(_profile!);
    if (regenerate) {
      await regenerateProgram();
    } else {
      notifyListeners();
      await _markAndSync();
    }
  }

  Future<void> saveLocations(List<LocationProfile> locations) async {
    if (locations.isEmpty) {
      return;
    }
    _locations = locations
        .map((location) => location.copyWith(
              equipment: <String>{
                'bodyweight',
                ...location.equipment,
              }.toList(),
            ))
        .toList();
    await _store.saveLocations(_locations);

    if (_activeLocationId == null ||
        !_locations.any((location) => location.id == _activeLocationId)) {
      _activeLocationId = _locations.first.id;
      await _store.saveActiveLocationId(_activeLocationId);
    }

    notifyListeners();
    await _markAndSync();
  }

  Future<void> setActiveLocation(String id) async {
    _activeLocationId = id;
    await _store.saveActiveLocationId(id);
    notifyListeners();
  }

  Future<void> saveSession(WorkoutSessionRecord session) async {
    _sessions = [
      ..._sessions.where((item) => item.id != session.id),
      session,
    ]..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    _advanceWeekIfNeeded();
    await _store.saveSessions(_sessions);
    await _store.saveProgram(_program);
    notifyListeners();
    await _markAndSync();
  }

  void _advanceWeekIfNeeded() {
    final program = _program;
    if (program == null) {
      return;
    }
    final completed = completedDayIds;
    var currentWeek = program.totalWeeks;
    for (var week = 1; week <= program.totalWeeks; week++) {
      final weekDays = program.daysForWeek(week);
      if (weekDays.any((day) => !completed.contains(day.id))) {
        currentWeek = week;
        break;
      }
    }
    if (currentWeek != program.currentWeek) {
      _program = program.copyWith(currentWeek: currentWeek);
    }
  }

  Future<bool> syncNow() async {
    if (!_isAuthenticated) {
      return false;
    }

    _isSyncing = true;
    notifyListeners();

    try {
      await _api.syncAll(_syncPayload());
      _syncPending = false;
      await _store.savePendingSync(false);
      return true;
    } on ApiException {
      _syncPending = true;
      await _store.savePendingSync(true);
      return false;
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> _syncPayload() {
    return {
      if (_profile != null) 'profile': _profile!.toApiJson(),
      'locations':
          _locations.map((location) => location.toApiJson()).toList(),
      if (_program != null) 'program': _program!.toApiJson(),
      'sessions': _sessions.map((session) => session.toApiJson()).toList(),
    };
  }

  Future<void> _markAndSync() async {
    if (!_isAuthenticated) {
      return;
    }
    _syncPending = true;
    await _store.savePendingSync(true);
    await syncNow();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _api.login(email: email, password: password);
    await _adoptSession(response, email);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _api.register(
      name: name,
      email: email,
      password: password,
    );
    await _adoptSession(response, email);
    if (_profile == null) {
      _profile = UserProfile.defaults().copyWith(displayName: name);
      await _store.saveProfile(_profile!);
    }
    final locations = _locations.isEmpty ? LocationProfile.defaults() : _locations;
    _locations = locations;
    await _store.saveLocations(_locations);
    _activeLocationId ??= _locations.first.id;
    await _store.saveActiveLocationId(_activeLocationId);
    notifyListeners();
    await _markAndSync();
  }

  Future<void> _adoptSession(
    Map<String, dynamic> response,
    String email,
  ) async {
    final token = response['token'] as String?;
    if (token == null || token.isEmpty) {
      throw ApiException('The server did not return a sign-in token.');
    }

    _api.setToken(token);
    await _tokenStore.write(token);
    _isAuthenticated = true;
    _authEmail = email;
    await _store.saveAuthEmail(email);
    notifyListeners();

    await _bootstrapFromServer();
    await _markAndSync();
  }

  Future<void> _bootstrapFromServer() async {
    try {
      final response = await _api.bootstrap();
      await _mergeBootstrap(response);
    } on ApiException {
      _syncPending = true;
      await _store.savePendingSync(true);
    }
    notifyListeners();
  }

  Future<void> _mergeBootstrap(Map<String, dynamic> response) async {
    final serverProfileJson = response['profile'];
    if (serverProfileJson is Map) {
      final serverProfile = UserProfile.fromJson(
        serverProfileJson.cast<String, dynamic>(),
      );
      if (_profile == null || !_profile!.isOnboarded) {
        _profile = serverProfile;
      } else if (!serverProfile.isOnboarded) {
        _profile = _profile;
      }
    }

    final serverLocations = (response['locations'] as List?)
            ?.whereType<Map>()
            .map((item) =>
                LocationProfile.fromJson(item.cast<String, dynamic>()))
            .toList() ??
        const <LocationProfile>[];
    if (_locations.isEmpty) {
      _locations = serverLocations;
    } else {
      final existing = {for (final location in _locations) location.id};
      _locations = [
        ..._locations,
        ...serverLocations.where((location) => !existing.contains(location.id)),
      ];
    }

    final serverProgramJson = response['program'];
    if (_program == null && serverProgramJson is Map) {
      _program = ProgramPlan.fromJson(
        serverProgramJson.cast<String, dynamic>(),
      );
    }

    final serverSessions = (response['sessions'] as List?)
            ?.whereType<Map>()
            .map((item) =>
                WorkoutSessionRecord.fromJson(item.cast<String, dynamic>()))
            .toList() ??
        const <WorkoutSessionRecord>[];
    if (serverSessions.isNotEmpty) {
      final merged = <String, WorkoutSessionRecord>{
        for (final session in serverSessions) session.id: session,
        for (final session in _sessions) session.id: session,
      };
      _sessions = merged.values.toList()
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    }

    if (_activeLocationId == null ||
        !_locations.any((location) => location.id == _activeLocationId)) {
      _activeLocationId =
          _locations.isNotEmpty ? _locations.first.id : null;
    }

    await _store.saveProfileIfPresent(_profile);
    await _store.saveLocations(_locations);
    await _store.saveProgram(_program);
    await _store.saveSessions(_sessions);
    await _store.saveActiveLocationId(_activeLocationId);
  }

  Future<void> signOut() async {
    try {
      await _api.logout();
    } catch (_) {
      // Local sign-out still needs to succeed offline.
    }
    await _tokenStore.write(null);
    _api.setToken(null);
    _isAuthenticated = false;
    _authEmail = null;
    _syncPending = false;
    await _store.saveAuthEmail(null);
    await _store.savePendingSync(false);
    notifyListeners();
  }

  Future<bool> updateApiBaseUrl(String url) async {
    _api.updateBaseUrl(url);
    await _store.saveApiBaseUrl(_api.baseUrl);
    notifyListeners();
    try {
      await _api.health();
      await refreshCatalog();
      return true;
    } on ApiException {
      return false;
    }
  }

  Future<void> setProDemo(bool value) async {
    _isPro = value;
    await _store.savePro(value);
    notifyListeners();
  }

  Future<void> plantDemoProgress() async {
    if (_didPlantDemoSeed || _program == null) {
      return;
    }
    _didPlantDemoSeed = true;

    final now = DateTime.now();
    final program = _program!;
    final completedDays = program.days.take(2).toList(growable: false);
    final sessions = <WorkoutSessionRecord>[];

    for (var i = 0; i < completedDays.length; i++) {
      final day = completedDays[i];
      final sets = <SetRecord>[];
      for (final exercise in day.exercises.take(4)) {
        for (var set = 1; set <= 2; set++) {
          sets.add(SetRecord(
            exerciseSlug: exercise.exerciseSlug,
            setNumber: set,
            weightKg: 20 + (i * 5) + (set * 2.5),
            reps: exercise.repMax,
          ));
        }
      }
      sessions.add(WorkoutSessionRecord(
        id: _uuid.v4(),
        programId: program.id,
        dayId: day.id,
        locationId: _activeLocationId,
        locationName: activeLocation?.name ?? 'Gym',
        startedAt: now.subtract(Duration(days: 3 - i, hours: 1)),
        completedAt: now.subtract(Duration(days: 3 - i)),
        durationSeconds: 28 * 60,
        perceivedEffort: 7,
        sets: sets,
      ));
    }

    _sessions = [...sessions, ..._sessions]
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    _advanceWeekIfNeeded();
    await _store.saveSessions(_sessions);
    await _store.saveProgram(_program);
    await _markAndSync();
    notifyListeners();
  }

  Future<void> clearLocalData() async {
    await _tokenStore.write(null);
    await _store.clearAll();
    _api.setToken(null);
    _profile = null;
    _locations = [];
    _program = null;
    _sessions = [];
    _activeLocationId = null;
    _isAuthenticated = false;
    _authEmail = null;
    _syncPending = false;
    _isPro = false;
    notifyListeners();
  }
}

extension on LocalStore {
  Future<void> saveProfileIfPresent(UserProfile? profile) async {
    if (profile != null) {
      await saveProfile(profile);
    }
  }
}
