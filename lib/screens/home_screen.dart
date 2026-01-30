import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/game_service.dart';
import '../services/session_service.dart';
import '../services/battery_service.dart';
import '../models/app_settings.dart';
import '../services/storage_service.dart';
import 'widgets/game_card.dart';
import 'widgets/battery_indicator.dart';
import 'game_form_screen.dart';
import 'game_detail_screen.dart';
import 'settings_screen.dart';
import 'pattern_view_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storageService = StorageService();
  AppSettings _settings = AppSettings();
  bool _hasShownLowBatteryToast = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBatteryWarning();
    });
  }

  Future<void> _loadSettings() async {
    final settings = await _storageService.loadSettings();
    setState(() {
      _settings = settings;
    });
  }

  Future<void> _loadData() async {
    await context.read<GameService>().loadGames();
    await context.read<SessionService>().loadSessions();
  }

  void _checkBatteryWarning() {
    final batteryService = context.read<BatteryService>();
    if (_settings.batteryWarningsEnabled &&
        batteryService.isLowBattery &&
        !batteryService.isCriticalBattery &&
        !_hasShownLowBatteryToast) {
      _hasShownLowBatteryToast = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Low battery: finish saving artifacts soon.'),
          backgroundColor: const Color(0xFF3A1B5A),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final goldenYellow = const Color(0xFFF2C94C);
    final mutedGray = const Color(0xFFBDBDBD);

    return Scaffold(
      backgroundColor: deepBlack,
      appBar: AppBar(
        backgroundColor: deepBlack,
        elevation: 0,
        title: Text(
          'Crowsnal',
          style: TextStyle(
            color: pureWhite,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          const BatteryIndicator(),
          IconButton(
            icon: Icon(Icons.insights, color: pureWhite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PatternViewScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.settings, color: pureWhite),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
              _loadSettings();
            },
          ),
        ],
      ),
      body: Consumer2<GameService, SessionService>(
        builder: (context, gameService, sessionService, child) {
          if (gameService.isLoading) {
            return Center(
              child: CircularProgressIndicator(color: goldenYellow),
            );
          }

          final games = gameService.getSortedGames(
            _settings.sortBy,
            sessionService.sessions,
          );

          if (games.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.sports_esports_outlined,
                    size: 80,
                    color: mutedGray,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Your archive is empty',
                    style: TextStyle(
                      color: pureWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first game',
                    style: TextStyle(color: mutedGray, fontSize: 14),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () => _navigateToAddGame(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: goldenYellow,
                      foregroundColor: deepBlack,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Add Game',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: games.length,
            itemBuilder: (context, index) {
              final game = games[index];
              final totalPlayTime = sessionService.getTotalPlayTimeForGame(
                game.id,
              );
              final lastSession = sessionService.getLastSessionForGame(game.id);

              return GameCard(
                game: game,
                totalPlayTime: totalPlayTime,
                lastPlayed: lastSession?.date,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GameDetailScreen(gameId: game.id),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddGame(),
        backgroundColor: goldenYellow,
        foregroundColor: deepBlack,
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }

  Future<void> _navigateToAddGame() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GameFormScreen()),
    );
  }
}
