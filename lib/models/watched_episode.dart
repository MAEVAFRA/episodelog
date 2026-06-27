/// Une ligne "tel épisode de telle série a été vu à telle date" — table
/// séparée en relation 1-N avec [TrackedShow], comme watering_events dans
/// Mon Jardin. Permet de retracer l'historique complet de visionnage,
/// pas seulement de savoir "où on en est".
class WatchedEpisode {
  final int? id;
  final int trackedShowId;
  final int episodeTvMazeId;
  final int season;
  final int number;
  final DateTime watchedAt;

  const WatchedEpisode({
    this.id,
    required this.trackedShowId,
    required this.episodeTvMazeId,
    required this.season,
    required this.number,
    required this.watchedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trackedShowId': trackedShowId,
      'episodeTvMazeId': episodeTvMazeId,
      'season': season,
      'number': number,
      'watchedAt': watchedAt.toIso8601String(),
    };
  }

  factory WatchedEpisode.fromMap(Map<String, dynamic> map) {
    return WatchedEpisode(
      id: map['id'] as int?,
      trackedShowId: map['trackedShowId'] as int,
      episodeTvMazeId: map['episodeTvMazeId'] as int,
      season: map['season'] as int,
      number: map['number'] as int,
      watchedAt: DateTime.parse(map['watchedAt'] as String),
    );
  }
}
