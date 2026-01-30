import 'package:flutter/material.dart';
import '../../models/session.dart';
import 'package:intl/intl.dart';

class SessionCard extends StatelessWidget {
  final Session session;
  final String gameName;

  const SessionCard({super.key, required this.session, required this.gameName});

  String _formatDuration(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
  }

  @override
  Widget build(BuildContext context) {
    final deepBlack = const Color(0xFF0A0A0A);
    final pureWhite = const Color(0xFFFFFFFF);
    final darkPurple = const Color(0xFF3A1B5A);
    final mutedGray = const Color(0xFFBDBDBD);

    final dateFormat = DateFormat('MMM d, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: deepBlack,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: darkPurple, width: 1),
      ),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  Session.getMoodEmoji(session.mood),
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateFormat.format(session.date),
                        style: TextStyle(
                          color: pureWhite,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${timeFormat.format(session.startTime)} - ${timeFormat.format(session.endTime)}',
                        style: TextStyle(color: mutedGray, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatDuration(session.durationMinutes),
                  style: TextStyle(
                    color: pureWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (session.notes != null && session.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                session.notes!,
                style: TextStyle(color: mutedGray, fontSize: 13),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
