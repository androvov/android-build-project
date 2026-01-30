import 'package:flutter/foundation.dart';
import '../models/game.dart';
import '../models/session.dart';
import 'storage_service.dart';

class GameService extends ChangeNotifier {
  final StorageService _storage;
  List<Game> _games = [];
  bool _isLoading = false;

  GameService(this._storage);

  List<Game> get games => _games;
  bool get isLoading => _isLoading;

  Future<void> loadGames() async {
    _isLoading = true;
    notifyListeners();

    _games = await _storage.loadGames();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addGame(Game game) async {
    _games.add(game);
    final success = await _storage.saveGames(_games);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  Future<bool> updateGame(Game updatedGame) async {
    final index = _games.indexWhere((g) => g.id == updatedGame.id);
    if (index == -1) return false;

    _games[index] = updatedGame;
    final success = await _storage.saveGames(_games);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  Future<bool> deleteGame(String gameId) async {
    _games.removeWhere((g) => g.id == gameId);
    final success = await _storage.saveGames(_games);
    if (success) {
      notifyListeners();
    }
    return success;
  }

  Game? getGameById(String id) {
    try {
      return _games.firstWhere((g) => g.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Game> getSortedGames(String sortBy, List<Session> sessions) {
    final gamesList = List<Game>.from(_games);

    switch (sortBy) {
      case 'name':
        gamesList.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'lastPlayed':
        gamesList.sort((a, b) {
          final aLastSession =
              getLastSessionForGame(a.id, sessions)?.date ?? DateTime(1970);
          final bLastSession =
              getLastSessionForGame(b.id, sessions)?.date ?? DateTime(1970);
          return bLastSession.compareTo(aLastSession);
        });
        break;
      case 'playTime':
        gamesList.sort((a, b) {
          final aTime = getTotalPlayTime(a.id, sessions);
          final bTime = getTotalPlayTime(b.id, sessions);
          return bTime.compareTo(aTime);
        });
        break;
      case 'significance':
        gamesList.sort((a, b) => b.significance.compareTo(a.significance));
        break;
    }

    return gamesList;
  }

  Session? getLastSessionForGame(String gameId, List<Session> sessions) {
    final gameSessions = sessions.where((s) => s.gameId == gameId).toList();
    if (gameSessions.isEmpty) return null;
    gameSessions.sort((a, b) => b.date.compareTo(a.date));
    return gameSessions.first;
  }

  int getTotalPlayTime(String gameId, List<Session> sessions) {
    final gameSessions = sessions.where((s) => s.gameId == gameId);
    return gameSessions.fold(
      0,
      (sum, session) => sum + session.durationMinutes,
    );
  }
}
