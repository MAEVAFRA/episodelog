import '../models/tv_episode.dart';
import '../models/watched_episode.dart';

class ShowProgress {
  final int totalEpisodes;
  final int watchedCount;
  final TvEpisode? nextToWatch;

  const ShowProgress({
    required this.totalEpisodes,
    required this.watchedCount,
    this.nextToWatch,
  });

  double get ratio => totalEpisodes == 0 ? 0 : watchedCount / totalEpisodes;
  bool get isComplete => totalEpisodes > 0 && watchedCount >= totalEpisodes;
  int get percent => (ratio * 100).round();
}

/// Calcule la progression de visionnage d'une série à partir de la liste
/// complète des épisodes (TVMaze) et de l'historique des épisodes vus
/// (SQLite local). Fonction pure, testable sans dépendre d'aucun widget —
/// même principe que WateringAdvisor dans le projet précédent.
class ProgressCalculator {
  ShowProgress compute(List<TvEpisode> allEpisodes, List<WatchedEpisode> watched) {
    if (allEpisodes.isEmpty) {
      return const ShowProgress(totalEpisodes: 0, watchedCount: 0);
    }

    final watchedIds = watched.map((w) => w.episodeTvMazeId).toSet();

    // Les épisodes sont déjà triés par saison/numéro par l'API ; on trie
    // quand même explicitement pour ne pas dépendre d'un ordre implicite
    // qui pourrait changer côté serveur.
    final sorted = [...allEpisodes]
      ..sort((a, b) {
        final seasonCompare = a.season.compareTo(b.season);
        if (seasonCompare != 0) return seasonCompare;
        return a.number.compareTo(b.number);
      });

    TvEpisode? nextToWatch;
    for (final episode in sorted) {
      if (!watchedIds.contains(episode.tvMazeId)) {
        nextToWatch = episode;
        break;
      }
    }

    return ShowProgress(
      totalEpisodes: allEpisodes.length,
      watchedCount: watchedIds.length,
      nextToWatch: nextToWatch,
    );
  }
}
