/// Représente une série TV au sens générique (catalogue TVMaze), avant
/// qu'elle soit ajoutée à la liste personnelle de l'utilisateur. Séparé de
/// [TrackedShow] pour la même raison que dans Mon Jardin : la connaissance
/// générale (titre, résumé, affiche) est distincte du suivi personnel
/// (progression, date d'ajout, notes).
class TvShow {
  final int tvMazeId;
  final String name;
  final String? posterUrl;
  final String? summary; // contient parfois des balises HTML basiques (<p>, <b>)
  final String? network;
  final String status; // "Running", "Ended", "To Be Determined"...
  final double? rating;
  final int? episodeRuntimeMinutes;
  final List<String> genres;

  const TvShow({
    required this.tvMazeId,
    required this.name,
    this.posterUrl,
    this.summary,
    this.network,
    required this.status,
    this.rating,
    this.episodeRuntimeMinutes,
    this.genres = const [],
  });

  /// Construit un [TvShow] à partir d'un objet JSON "show" de TVMaze.
  /// L'API encapsule parfois le show dans un champ "show" (résultats de
  /// recherche) et parfois le renvoie à plat (détail direct) — voir
  /// [TvShow.fromSearchResultJson] pour le premier cas.
  factory TvShow.fromShowJson(Map<String, dynamic> json) {
    final imageField = json['image'] as Map<String, dynamic>?;
    final ratingField = json['rating'] as Map<String, dynamic>?;
    final networkField = (json['network'] ?? json['webChannel']) as Map<String, dynamic>?;

    return TvShow(
      tvMazeId: json['id'] as int,
      name: json['name'] as String? ?? 'Sans titre',
      posterUrl: imageField?['medium'] as String?,
      summary: json['summary'] as String?,
      network: networkField?['name'] as String?,
      status: json['status'] as String? ?? 'Inconnu',
      rating: (ratingField?['average'] as num?)?.toDouble(),
      episodeRuntimeMinutes: json['averageRuntime'] as int?,
      genres: (json['genres'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }

  /// Les résultats de /search/shows enveloppent chaque show dans
  /// {"score": ..., "show": {...}} — ce wrapper extrait directement le
  /// sous-objet "show" avant de réutiliser le parsing standard.
  factory TvShow.fromSearchResultJson(Map<String, dynamic> json) {
    return TvShow.fromShowJson(json['show'] as Map<String, dynamic>);
  }
}
