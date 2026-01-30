import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/game_service.dart';
import '../services/session_service.dart';

class PatternViewScreen extends StatelessWidget {
  const PatternViewScreen({super.key});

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

  Map<String, int> _getMoodDistribution(List sessions) {
    final distribution = <String, int>{};
    for (final session in sessions) {
      distribution[session.mood] = (distribution[session.mood] ?? 0) + 1;
    }
    return distribution;
  }

  @override
  Widget build(BuildContext context) {
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final goldenYellow = const Color(0xFFF2C94C);
    final freshGreen = const Color(0xFF6FCF97);
    final darkPurple = const Color(0xFF3A1B5A);
    final mutedGray = const Color(0xFFBDBDBD);

    return Scaffold(
      backgroundColor: deepBlack,
      appBar: AppBar(
        backgroundColor: deepBlack,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: pureWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Patterns', style: TextStyle(color: pureWhite)),
      ),
      body: Consumer2<GameService, SessionService>(
        builder: (context, gameService, sessionService, child) {
          final games = gameService.games;
          final sessions = sessionService.sessions;

          final totalGames = games.length;
          final totalSessions = sessions.length;
          final totalPlayTime = sessions.fold<int>(
            0,
            (sum, session) => sum + session.durationMinutes,
          );
          final avgSessionLength = sessions.isEmpty
              ? 0.0
              : totalPlayTime / sessions.length;

          final moodDistribution = _getMoodDistribution(sessions);
          final mostCommonMood = moodDistribution.entries.isEmpty
              ? null
              : moodDistribution.entries
                    .reduce((a, b) => a.value > b.value ? a : b)
                    .key;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Overall Statistics',
                style: TextStyle(
                  color: pureWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: deepBlack,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: darkPurple),
                ),
                child: Column(
                  children: [
                    _buildStatRow(
                      'Total Games',
                      totalGames.toString(),
                      mutedGray,
                      pureWhite,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      'Total Sessions',
                      totalSessions.toString(),
                      mutedGray,
                      pureWhite,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      'Total Play Time',
                      _formatPlayTime(totalPlayTime),
                      mutedGray,
                      goldenYellow,
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      'Average Session',
                      _formatPlayTime(avgSessionLength.toInt()),
                      mutedGray,
                      pureWhite,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Mood Patterns',
                style: TextStyle(
                  color: pureWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (moodDistribution.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: deepBlack,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: darkPurple),
                  ),
                  child: Center(
                    child: Text(
                      'No mood data available yet',
                      style: TextStyle(color: mutedGray),
                    ),
                  ),
                )
              else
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
                      if (mostCommonMood != null) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Most Common Mood',
                              style: TextStyle(color: mutedGray, fontSize: 14),
                            ),
                            Row(
                              children: [
                                Text(
                                  mostCommonMood,
                                  style: TextStyle(
                                    color: pureWhite,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${((moodDistribution[mostCommonMood]! / totalSessions) * 100).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    color: freshGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: Color(0xFF3A1B5A)),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        'Mood Distribution',
                        style: TextStyle(color: mutedGray, fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      ...moodDistribution.entries.map((entry) {
                        final percentage = (entry.value / totalSessions * 100)
                            .toInt();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.key,
                                    style: TextStyle(color: pureWhite),
                                  ),
                                  Text(
                                    '${entry.value} ($percentage%)',
                                    style: TextStyle(color: mutedGray),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: entry.value / totalSessions,
                                  backgroundColor: darkPurple,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    entry.key == mostCommonMood
                                        ? goldenYellow
                                        : freshGreen,
                                  ),
                                  minHeight: 8,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                'Top Games by Play Time',
                style: TextStyle(
                  color: pureWhite,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (games.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: deepBlack,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: darkPurple),
                  ),
                  child: Center(
                    child: Text(
                      'No games added yet',
                      style: TextStyle(color: mutedGray),
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: deepBlack,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: darkPurple),
                  ),
                  child: Column(
                    children: () {
                      final gamePlayTimes = games
                          .map((game) {
                            final playTime = sessionService
                                .getTotalPlayTimeForGame(game.id);
                            return {'game': game, 'playTime': playTime};
                          })
                          .where((item) => item['playTime'] as int > 0)
                          .toList();

                      gamePlayTimes.sort(
                        (a, b) => (b['playTime'] as int).compareTo(
                          a['playTime'] as int,
                        ),
                      );

                      return gamePlayTimes.map((item) {
                        final game = item['game'];
                        final playTime = item['playTime'] as int;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  (game as dynamic).name,
                                  style: TextStyle(color: pureWhite),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                _formatPlayTime(playTime),
                                style: TextStyle(
                                  color: goldenYellow,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList();
                    }(),
                  ),
                ),
            ],
          );
        },
      ),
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
