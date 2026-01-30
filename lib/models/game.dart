class Game {
  final String id;
  final String name;
  final String platform;
  final int significance;
  final String genre;
  final DateTime? acquisitionDate;
  final String? notes;
  final String? coverImagePath;
  final DateTime createdAt;
  final DateTime updatedAt;

  Game({
    String? id,
    required this.name,
    required this.platform,
    required this.significance,
    required this.genre,
    this.acquisitionDate,
    this.notes,
    this.coverImagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'platform': platform,
      'significance': significance,
      'genre': genre,
      'acquisitionDate': acquisitionDate?.toIso8601String(),
      'notes': notes,
      'coverImagePath': coverImagePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] as String,
      name: json['name'] as String,
      platform: json['platform'] as String,
      significance: json['significance'] as int,
      genre: json['genre'] as String,
      acquisitionDate: json['acquisitionDate'] != null
          ? DateTime.parse(json['acquisitionDate'] as String)
          : null,
      notes: json['notes'] as String?,
      coverImagePath: json['coverImagePath'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Game copyWith({
    String? name,
    String? platform,
    int? significance,
    String? genre,
    DateTime? acquisitionDate,
    String? notes,
    String? coverImagePath,
  }) {
    return Game(
      id: id,
      name: name ?? this.name,
      platform: platform ?? this.platform,
      significance: significance ?? this.significance,
      genre: genre ?? this.genre,
      acquisitionDate: acquisitionDate ?? this.acquisitionDate,
      notes: notes ?? this.notes,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  static const List<String> platforms = [
    'PC',
    'PlayStation',
    'Xbox',
    'Nintendo Switch',
    'Mobile',
    'VR',
    'Retro',
    'Other',
  ];

  static const List<String> genres = [
    'Action',
    'RPG',
    'Strategy',
    'Puzzle',
    'Adventure',
    'Simulation',
    'Sports',
    'Other',
  ];

  static String getSignificanceLabel(int significance) {
    switch (significance) {
      case 1:
        return 'Casual';
      case 2:
        return 'Regular';
      case 3:
        return 'Favorite';
      case 4:
        return 'Important';
      case 5:
        return 'Ritual';
      default:
        return 'Casual';
    }
  }
}
