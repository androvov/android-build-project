class AppSettings {
  final String sortBy;
  final bool batteryWarningsEnabled;

  AppSettings({this.sortBy = 'name', this.batteryWarningsEnabled = true});

  Map<String, dynamic> toJson() {
    return {'sortBy': sortBy, 'batteryWarningsEnabled': batteryWarningsEnabled};
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      sortBy: json['sortBy'] as String? ?? 'name',
      batteryWarningsEnabled: json['batteryWarningsEnabled'] as bool? ?? true,
    );
  }

  AppSettings copyWith({String? sortBy, bool? batteryWarningsEnabled}) {
    return AppSettings(
      sortBy: sortBy ?? this.sortBy,
      batteryWarningsEnabled:
          batteryWarningsEnabled ?? this.batteryWarningsEnabled,
    );
  }

  static const List<String> sortOptions = [
    'name',
    'lastPlayed',
    'playTime',
    'significance',
  ];

  static String getSortLabel(String sortBy) {
    switch (sortBy) {
      case 'name':
        return 'Name';
      case 'lastPlayed':
        return 'Last Played';
      case 'playTime':
        return 'Play Time';
      case 'significance':
        return 'Significance';
      default:
        return 'Name';
    }
  }
}
