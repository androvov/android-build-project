import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game.dart';
import '../services/game_service.dart';
import '../services/session_service.dart';
import 'widgets/session_card.dart';
import 'game_form_screen.dart';
import 'session_form_screen.dart';
import 'package:intl/intl.dart';

class GameDetailScreen extends StatelessWidget {
  final String gameId;

  const GameDetailScreen({super.key, required this.gameId});

  String _formatPlayTime(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours < 24) {
      return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
    }
    final days = hours ~/ 24;
    final remainingHours = hours % 24;
    return remainingHours > 0 ? '${days}d ${remainingHours}h' : '${days}d';
  }

  Future<void> _deleteGame(BuildContext context, Game game) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        final darkPurple = const Color(0xFF3A1B5A);
        final pureWhite = const Color(0xFFFFFFFF);
        final freshGreen = const Color(0xFF6FCF97);

        return AlertDialog(
          backgroundColor: darkPurple,
          title: Text('Delete this game?', style: TextStyle(color: pureWhite)),
          content: Text(
            'This will also delete all session history.',
            style: TextStyle(color: pureWhite),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: TextStyle(color: pureWhite)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: freshGreen),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (result == true && context.mounted) {
      await context.read<SessionService>().deleteSessionsForGame(gameId);
      final success = await context.read<GameService>().deleteGame(gameId);

      if (success && context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Game deleted successfully'),
            backgroundColor: Color(0xFF6FCF97),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final goldenYellow = const Color(0xFFF2C94C);
    final darkPurple = const Color(0xFF3A1B5A);
    final mutedGray = const Color(0xFFBDBDBD);

    return Consumer2<GameService, SessionService>(
      builder: (context, gameService, sessionService, child) {
        final game = gameService.getGameById(gameId);
        if (game == null) {
          return Scaffold(
            backgroundColor: deepBlack,
            body: Center(
              child: Text('Game not found', style: TextStyle(color: pureWhite)),
            ),
          );
        }

        final sessions = sessionService.getSessionsForGame(gameId);
        final totalPlayTime = sessionService.getTotalPlayTimeForGame(gameId);
        final avgSessionLength = sessionService.getAverageSessionLength(gameId);

        return Scaffold(
          backgroundColor: deepBlack,
          appBar: AppBar(
            backgroundColor: deepBlack,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: pureWhite),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(game.name, style: TextStyle(color: pureWhite)),
            actions: [
              IconButton(
                icon: Icon(Icons.edit, color: pureWhite),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GameFormScreen(game: game),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(Icons.delete, color: pureWhite),
                onPressed: () => _deleteGame(context, game),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: deepBlack,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: darkPurple),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: game.significance >= 4
                                ? goldenYellow
                                : const Color(0xFF6FCF97),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            game.platform,
                            style: TextStyle(
                              color: deepBlack,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(game.genre, style: TextStyle(color: mutedGray)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text(
                          Game.getSignificanceLabel(game.significance),
                          style: TextStyle(color: goldenYellow, fontSize: 14),
                        ),
                        const SizedBox(width: 8),
                        ...List.generate(
                          5,
                          (index) => Icon(
                            index < game.significance
                                ? Icons.star
                                : Icons.star_border,
                            color: index < game.significance
                                ? goldenYellow
                                : mutedGray,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    if (game.acquisitionDate != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Acquired: ${DateFormat('MMM d, yyyy').format(game.acquisitionDate!)}',
                        style: TextStyle(color: mutedGray, fontSize: 14),
                      ),
                    ],
                    if (game.notes != null && game.notes!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(game.notes!, style: TextStyle(color: pureWhite)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: deepBlack,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: darkPurple),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Statistics',
                      style: TextStyle(
                        color: pureWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildStatRow(
                      'Total Play Time',
                      _formatPlayTime(totalPlayTime),
                      mutedGray,
                      pureWhite,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      'Average Session',
                      _formatPlayTime(avgSessionLength.toInt()),
                      mutedGray,
                      pureWhite,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      'Total Sessions',
                      sessions.length.toString(),
                      mutedGray,
                      pureWhite,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Session History',
                    style: TextStyle(
                      color: pureWhite,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              SessionFormScreen(gameId: gameId),
                        ),
                      );
                    },
                    icon: Icon(Icons.add, color: goldenYellow),
                    label: Text(
                      'Log Session',
                      style: TextStyle(color: goldenYellow),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (sessions.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'No sessions logged yet',
                      style: TextStyle(color: mutedGray),
                    ),
                  ),
                )
              else
                ...sessions.map(
                  (session) =>
                      SessionCard(session: session, gameName: game.name),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatRow(
    String label,
    String value,
    Color labelColor,
    Color valueColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: labelColor, fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
