/// Un épisode d'une série, tel que renvoyé par /shows/{id}/episodes.
class TvEpisode {
  final int tvMazeId;
  final int season;
  final int number;
  final String name;
  final String? airDate; // format ISO "YYYY-MM-DD", peut être null si non annoncé
  final int? runtimeMinutes;

  const TvEpisode({
    required this.tvMazeId,
    required this.season,
    required this.number,
    required this.name,
    this.airDate,
    this.runtimeMinutes,
  });

  factory TvEpisode.fromJson(Map<String, dynamic> json) {
    return TvEpisode(
      tvMazeId: json['id'] as int,
      season: json['season'] as int,
      number: json['number'] as int? ?? 0,
      name: json['name'] as String? ?? 'Épisode sans titre',
      airDate: json['airdate'] as String?,
      runtimeMinutes: json['runtime'] as int?,
    );
  }

  /// Libellé court type "S02E05", standard pour repérer un épisode d'un
  /// coup d'œil dans une liste.
  String get shortLabel =>
      'S${season.toString().padLeft(2, '0')}E${number.toString().padLeft(2, '0')}';
}
