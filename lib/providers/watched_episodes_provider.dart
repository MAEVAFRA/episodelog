import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/watched_episode.dart';
import 'service_providers.dart';

/// FutureProvider.family : une lecture asynchrone paramétrée par l'id local
/// de la série suivie. Volontairement préféré à un AsyncNotifier paramétré
/// ("family") ici : la classe `FamilyAsyncNotifier` a une signature qui a
/// changé entre versions de Riverpod 2.x/3.x, ce qui en fait un point de
/// fragilité inutile pour ce besoin simple. À la place, les actions de
/// modification (marquer/démarquer un épisode) sont des fonctions
/// top-level qui écrivent en base puis invalident ce provider — Riverpod
/// relance alors automatiquement la lecture, sans avoir à gérer l'état en
/// mémoire à la main.
final watchedEpisodesProvider =
    FutureProvider.family<List<WatchedEpisode>, int>((ref, trackedShowId) async {
  final db = ref.watch(episodeLogDatabaseProvider);
  return db.getWatchedEpisodes(trackedShowId);
});

class WatchedEpisodesActions {
  WatchedEpisodesActions(this.ref);
  final Ref ref;

  Future<void> markWatched({
    required int trackedShowId,
    required int episodeTvMazeId,
    required int season,
    required int number,
  }) async {
    final db = ref.read(episodeLogDatabaseProvider);
    await db.markEpisodeWatched(WatchedEpisode(
      trackedShowId: trackedShowId,
      episodeTvMazeId: episodeTvMazeId,
      season: season,
      number: number,
      watchedAt: DateTime.now(),
    ));
    ref.invalidate(watchedEpisodesProvider(trackedShowId));
  }

  Future<void> unmarkWatched({
    required int trackedShowId,
    required int episodeTvMazeId,
  }) async {
    final db = ref.read(episodeLogDatabaseProvider);
    await db.unmarkEpisodeWatched(trackedShowId, episodeTvMazeId);
    ref.invalidate(watchedEpisodesProvider(trackedShowId));
  }
}

final watchedEpisodesActionsProvider =
    Provider((ref) => WatchedEpisodesActions(ref));

