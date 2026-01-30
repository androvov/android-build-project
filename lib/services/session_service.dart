import 'package:flutter/foundation.dart';
import '../models/session.dart';
import 'storage_service.dart';

class SessionService extends ChangeNotifier {
  final StorageService _storage;
  List<Session> _sessions = [];
  bool _isLoading = false;

  SessionService(this._storage);

  List<Session> get sessions => _sessions;
  bool get isLoading => _isLoading;

  Future<void> loadSessions() async {
    _isLoading = true;
    notifyListeners();

    _sessions = await _storage.loadSessions();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addSession(Session session) async {
    _sessions.add(session);
    final success = await _storage.saveSessions(_sessions);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  Future<bool> updateSession(Session updatedSession) async {
    final index = _sessions.indexWhere((s) => s.id == updatedSession.id);
    if (index == -1) return false;

    _sessions[index] = updatedSession;
    final success = await _storage.saveSessions(_sessions);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  Future<bool> deleteSession(String sessionId) async {
    _sessions.removeWhere((s) => s.id == sessionId);
    final success = await _storage.saveSessions(_sessions);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  Future<bool> deleteSessionsForGame(String gameId) async {
    _sessions.removeWhere((s) => s.gameId == gameId);
    final success = await _storage.saveSessions(_sessions);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  List<Session> getSessionsForGame(String gameId) {
    return _sessions.where((s) => s.gameId == gameId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Session? getLastSessionForGame(String gameId) {
    final gameSessions = getSessionsForGame(gameId);
    return gameSessions.isEmpty ? null : gameSessions.first;
  }

  int getTotalPlayTimeForGame(String gameId) {
    final gameSessions = _sessions.where((s) => s.gameId == gameId);
    return gameSessions.fold(
      0,
      (sum, session) => sum + session.durationMinutes,
    );
  }

  double getAverageSessionLength(String gameId) {
    final gameSessions = _sessions.where((s) => s.gameId == gameId).toList();
    if (gameSessions.isEmpty) return 0.0;
    final total = gameSessions.fold(
      0,
      (sum, session) => sum + session.durationMinutes,
    );
    return total / gameSessions.length;
  }
}
