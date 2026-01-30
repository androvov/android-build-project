import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game.dart';
import '../models/session.dart';
import '../models/app_settings.dart';

class StorageService {
  static const String _gamesKey = 'games_list';
  static const String _sessionsKey = 'sessions_list';
  static const String _settingsKey = 'app_settings';

  // Load games
  Future<List<Game>> loadGames() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final gamesJson = prefs.getString(_gamesKey);
      if (gamesJson == null) return [];

      final List<dynamic> gamesList = jsonDecode(gamesJson);
      return gamesList.map((json) => Game.fromJson(json)).toList();
    } catch (e) {
      print('Error loading games: $e');
      return [];
    }
  }

  // Save games
  Future<bool> saveGames(List<Game> games) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final gamesJson = jsonEncode(games.map((g) => g.toJson()).toList());
      return await prefs.setString(_gamesKey, gamesJson);
    } catch (e) {
      print('Error saving games: $e');
      return false;
    }
  }

  // Load sessions
  Future<List<Session>> loadSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = prefs.getString(_sessionsKey);
      if (sessionsJson == null) return [];

      final List<dynamic> sessionsList = jsonDecode(sessionsJson);
      return sessionsList.map((json) => Session.fromJson(json)).toList();
    } catch (e) {
      print('Error loading sessions: $e');
      return [];
    }
  }

  // Save sessions
  Future<bool> saveSessions(List<Session> sessions) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = jsonEncode(sessions.map((s) => s.toJson()).toList());
      return await prefs.setString(_sessionsKey, sessionsJson);
    } catch (e) {
      print('Error saving sessions: $e');
      return false;
    }
  }

  // Load settings
  Future<AppSettings> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString(_settingsKey);
      if (settingsJson == null) return AppSettings();

      final Map<String, dynamic> settingsMap = jsonDecode(settingsJson);
      return AppSettings.fromJson(settingsMap);
    } catch (e) {
      print('Error loading settings: $e');
      return AppSettings();
    }
  }

  // Save settings
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = jsonEncode(settings.toJson());
      return await prefs.setString(_settingsKey, settingsJson);
    } catch (e) {
      print('Error saving settings: $e');
      return false;
    }
  }

  // Clear all data
  Future<bool> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_gamesKey);
      await prefs.remove(_sessionsKey);
      // Don't remove settings
      return true;
    } catch (e) {
      print('Error clearing data: $e');
      return false;
    }
  }
}
