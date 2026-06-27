import '../utils/show_category.dart';

/// Une série que l'utilisateur a ajoutée à sa liste de suivi. Duplique
/// volontairement les champs essentiels du [TvShow] générique (même
/// principe que GardenPlant dans Mon Jardin) : si l'API change ou devient
/// indisponible plus tard, la série déjà suivie reste affichable.
class TrackedShow {
  final int? id; // identifiant local SQLite, null avant insertion
  final int tvMazeId;
  final String name;
  final String? posterUrl;
  final String status;
  final WatchStatus watchStatus;
  final DateTime addedAt;
  final int? personalRating; // note personnelle sur 5, optionnelle
  final ShowCategory category;
  final String? comment; // avis personnel libre, optionnel

  const TrackedShow({
    this.id,
    required this.tvMazeId,
    required this.name,
    this.posterUrl,
    required this.status,
    required this.watchStatus,
    required this.addedAt,
    this.personalRating,
    this.category = ShowCategory.other,
    this.comment,
  });

  TrackedShow copyWith({
    int? id,
    WatchStatus? watchStatus,
    int? personalRating,
    String? comment,
  }) {
    return TrackedShow(
      id: id ?? this.id,
      tvMazeId: tvMazeId,
      name: name,
      posterUrl: posterUrl,
      status: status,
      watchStatus: watchStatus ?? this.watchStatus,
      addedAt: addedAt,
      personalRating: personalRating ?? this.personalRating,
      category: category,
      comment: comment ?? this.comment,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tvMazeId': tvMazeId,
      'name': name,
      'posterUrl': posterUrl,
      'status': status,
      'watchStatus': watchStatus.name,
      'addedAt': addedAt.toIso8601String(),
      'personalRating': personalRating,
      'category': category.name,
      'comment': comment,
    };
  }

  factory TrackedShow.fromMap(Map<String, dynamic> map) {
    return TrackedShow(
      id: map['id'] as int?,
      tvMazeId: map['tvMazeId'] as int,
      name: map['name'] as String,
      posterUrl: map['posterUrl'] as String?,
      status: map['status'] as String,
      watchStatus: WatchStatus.values.firstWhere(
        (s) => s.name == map['watchStatus'],
        orElse: () => WatchStatus.planning,
      ),
      addedAt: DateTime.parse(map['addedAt'] as String),
      personalRating: map['personalRating'] as int?,
      category: ShowCategory.values.firstWhere(
        (c) => c.name == map['category'],
        orElse: () => ShowCategory.other,
      ),
      comment: map['comment'] as String?,
    );
  }
}

/// Statut de visionnage global d'une série, distinct du statut de
/// diffusion (status: "Running"/"Ended"). C'est l'utilisateur qui décide
/// où il en est dans son visionnage, indépendamment de la diffusion réelle.
enum WatchStatus { planning, watching, completed, dropped }

extension WatchStatusLabel on WatchStatus {
  String get label {
    switch (this) {
      case WatchStatus.planning:
        return 'À regarder';
      case WatchStatus.watching:
        return 'En cours';
      case WatchStatus.completed:
        return 'Terminée';
      case WatchStatus.dropped:
        return 'Abandonnée';
    }
  }
}
