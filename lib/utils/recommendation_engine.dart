import '../models/tracked_show.dart';
import '../models/tv_show.dart';
import 'show_category.dart';

/// Génère des suggestions de séries à partir des goûts de l'utilisateur,
/// sans dépendre d'un endpoint "recommandations" — TVMaze n'en propose
/// pas. La logique, volontairement simple et déterministe pour rester
/// défendable à l'oral :
/// 1. Repérer la ou les catégories dominantes parmi les séries notées
///    4 ou 5 étoiles par l'utilisateur (ses meilleurs avis).
/// 2. Parcourir un large échantillon de séries TVMaze (déjà récupéré via
///    getPopularShows) et ne garder que celles dont la catégorie mappée
///    correspond à une catégorie dominante.
/// 3. Exclure les séries déjà suivies (peu importe leur statut).
/// 4. Trier par note TVMaze décroissante, pour proposer les mieux notées
///    en premier au sein des catégories pertinentes.
class RecommendationEngine {
  final ShowCategoryMapper _mapper;
  RecommendationEngine({ShowCategoryMapper? mapper}) : _mapper = mapper ?? ShowCategoryMapper();

  List<TvShow> recommend({
    required List<TrackedShow> trackedShows,
    required List<TvShow> candidatePool,
    int maxResults = 12,
  }) {
    final favoriteCategories = _dominantCategories(trackedShows);
    if (favoriteCategories.isEmpty) return const [];

    final trackedTvMazeIds = trackedShows.map((s) => s.tvMazeId).toSet();

    final matches = candidatePool.where((show) {
      if (trackedTvMazeIds.contains(show.tvMazeId)) return false;
      final category = _mapper.map(show.genres);
      return favoriteCategories.contains(category);
    }).toList();

    matches.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    return matches.take(maxResults).toList();
  }

  /// Catégories des séries notées 4 ou 5 étoiles. Si aucune série n'a de
  /// note (utilisateur qui n'a pas encore noté), on retombe sur les
  /// catégories de toutes les séries suivies plutôt que de ne rien
  /// proposer du tout.
  Set<ShowCategory> _dominantCategories(List<TrackedShow> trackedShows) {
    final highlyRated = trackedShows.where((s) => (s.personalRating ?? 0) >= 4);
    final source = highlyRated.isNotEmpty ? highlyRated : trackedShows;
    return source.map((s) => s.category).toSet();
  }
}
