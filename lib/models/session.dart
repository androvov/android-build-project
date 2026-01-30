class Session {
  final String id;
  final String gameId;
  final DateTime date;
  final DateTime startTime;
  final DateTime endTime;
  final int durationMinutes;
  final String mood;
  final String? notes;
  final DateTime createdAt;

  Session({
    String? id,
    required this.gameId,
    required this.date,
    required this.startTime,
    required this.endTime,
    int? durationMinutes,
    required this.mood,
    this.notes,
    DateTime? createdAt,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
       durationMinutes =
           durationMinutes ?? endTime.difference(startTime).inMinutes,
       createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gameId': gameId,
      'date': date.toIso8601String(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'durationMinutes': durationMinutes,
      'mood': mood,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['id'] as String,
      gameId: json['gameId'] as String,
      date: DateTime.parse(json['date'] as String),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      durationMinutes: json['durationMinutes'] as int,
      mood: json['mood'] as String,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  static const List<String> moods = ['Great', 'Good', 'Neutral', 'Meh', 'Bad'];

  static const Map<String, String> moodEmojis = {
    'Great': '😊',
    'Good': '🙂',
    'Neutral': '😐',
    'Meh': '😕',
    'Bad': '😞',
  };

  static String getMoodEmoji(String mood) {
    return moodEmojis[mood] ?? '😐';
  }
}
