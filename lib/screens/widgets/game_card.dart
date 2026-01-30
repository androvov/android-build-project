import 'package:flutter/material.dart';
import '../../models/game.dart';
import '../../models/session.dart';

class GameCard extends StatelessWidget {
  final Game game;
  final int totalPlayTime;
  final DateTime? lastPlayed;
  final VoidCallback onTap;

  const GameCard({
    super.key,
    required this.game,
    required this.totalPlayTime,
    this.lastPlayed,
    required this.onTap,
  });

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

  String _formatLastPlayed(DateTime? date) {
    if (date == null) return 'Never played';
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays} days ago';
    if (difference.inDays < 30) {
      final weeks = difference.inDays ~/ 7;
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    }
    if (difference.inDays < 365) {
      final months = difference.inDays ~/ 30;
      return months == 1 ? '1 month ago' : '$months months ago';
    }
    final years = difference.inDays ~/ 365;
    return years == 1 ? '1 year ago' : '$years years ago';
  }

  @override
  Widget build(BuildContext context) {
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final goldenYellow = const Color(0xFFF2C94C);
    final freshGreen = const Color(0xFF6FCF97);
    final darkPurple = const Color(0xFF3A1B5A);
    final mutedGray = const Color(0xFFBDBDBD);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: deepBlack,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: darkPurple, width: 1),
      ),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      game.name,
                      style: TextStyle(
                        color: pureWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: game.significance >= 4 ? goldenYellow : freshGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      game.platform,
                      style: TextStyle(
                        color: deepBlack,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.timer_outlined, color: mutedGray, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _formatPlayTime(totalPlayTime),
                    style: TextStyle(color: mutedGray, fontSize: 14),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.history, color: mutedGray, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _formatLastPlayed(lastPlayed),
                    style: TextStyle(color: mutedGray, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    Game.getSignificanceLabel(game.significance),
                    style: TextStyle(color: goldenYellow, fontSize: 13),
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
                      size: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
