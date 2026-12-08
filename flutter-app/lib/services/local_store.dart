import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/catalog.dart';
import '../models/location.dart';
import '../models/profile.dart';
import '../models/program.dart';
import '../models/session.dart';

class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const _profileKey = 'oomph_profile_v1';
  static const _locationsKey = 'oomph_locations_v1';
  static const _programKey = 'oomph_program_v1';
  static const _sessionsKey = 'oomph_sessions_v1';
  static const _catalogKey = 'oomph_catalog_v1';
  static const _activeLocationKey = 'oomph_active_location_v1';
  static const _apiBaseKey = 'oomph_api_base_v1';
  static const _pendingSyncKey = 'oomph_pending_sync_v1';
  static const _proKey = 'oomph_pro_v1';
  static const _authEmailKey = 'oomph_auth_email_v1';

  static Future<LocalStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStore(prefs);
  }

  UserProfile? loadProfile() {
    final raw = _prefs.getString(_profileKey);
    if (raw == null) {
      return null;
    }
    try {
      return UserProfile.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _prefs.setString(_profileKey, jsonEncode(profile.toApiJson()));
  }

  List<LocationProfile> loadLocations() {
    final raw = _prefs.getString(_locationsKey);
    if (raw == null) {
      return const [];
    }
    try {
      final list = jsonDecode(raw) as List;
      return list
          .whereType<Map>()
          .map((item) => LocationProfile.fromJson(item.cast<String, dynamic>()))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveLocations(List<LocationProfile> locations) async {
    await _prefs.setString(
      _locationsKey,
      jsonEncode(locations.map((location) => location.toApiJson()).toList()),
    );
  }

  ProgramPlan? loadProgram() {
    final raw = _prefs.getString(_programKey);
    if (raw == null) {
      return null;
    }
    try {
      return ProgramPlan.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProgram(ProgramPlan? program) async {
    if (program == null) {
      await _prefs.remove(_programKey);
      return;
    }
    await _prefs.setString(_programKey, jsonEncode(program.toApiJson()));
  }

  List<WorkoutSessionRecord> loadSessions() {
    final raw = _prefs.getString(_sessionsKey);
    if (raw == null) {
      return const [];
    }
    try {
      final list = jsonDecode(raw) as List;
      return list
          .whereType<Map>()
          .map((item) =>
              WorkoutSessionRecord.fromJson(item.cast<String, dynamic>()))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveSessions(List<WorkoutSessionRecord> sessions) async {
    await _prefs.setString(
      _sessionsKey,
      jsonEncode(sessions.map((session) => session.toApiJson()).toList()),
    );
  }

  ExerciseCatalog? loadCatalog() {
    final raw = _prefs.getString(_catalogKey);
    if (raw == null) {
      return null;
    }
    try {
      return ExerciseCatalog.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCatalog(ExerciseCatalog catalog) async {
    await _prefs.setString(_catalogKey, jsonEncode(catalog.toJson()));
  }

  String? loadActiveLocationId() => _prefs.getString(_activeLocationKey);

  Future<void> saveActiveLocationId(String? id) async {
    if (id == null) {
      await _prefs.remove(_activeLocationKey);
    } else {
      await _prefs.setString(_activeLocationKey, id);
    }
  }

  String? loadApiBaseUrl() => _prefs.getString(_apiBaseKey);

  Future<void> saveApiBaseUrl(String? url) async {
    if (url == null) {
      await _prefs.remove(_apiBaseKey);
    } else {
      await _prefs.setString(_apiBaseKey, url);
    }
  }

  bool loadPendingSync() => _prefs.getBool(_pendingSyncKey) ?? false;

  Future<void> savePendingSync(bool pending) async {
    await _prefs.setBool(_pendingSyncKey, pending);
  }

  bool loadPro() => _prefs.getBool(_proKey) ?? false;

  Future<void> savePro(bool value) async {
    await _prefs.setBool(_proKey, value);
  }

  String? loadAuthEmail() => _prefs.getString(_authEmailKey);

  Future<void> saveAuthEmail(String? email) async {
    if (email == null) {
      await _prefs.remove(_authEmailKey);
    } else {
      await _prefs.setString(_authEmailKey, email);
    }
  }

  Future<void> clearAll() async {
    await _prefs.remove(_profileKey);
    await _prefs.remove(_locationsKey);
    await _prefs.remove(_programKey);
    await _prefs.remove(_sessionsKey);
    await _prefs.remove(_catalogKey);
    await _prefs.remove(_activeLocationKey);
    await _prefs.remove(_pendingSyncKey);
    await _prefs.remove(_proKey);
    await _prefs.remove(_authEmailKey);
  }
}
