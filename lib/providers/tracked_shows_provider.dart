import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tracked_show.dart';
import 'service_providers.dart';

/// AsyncNotifier : l'état (liste des séries suivies) est mutable, et son
/// chargement initial est lui-même asynchrone (lecture SQLite). Toute la
/// logique de modification du jardin... pardon, de la watchlist, vit ici,
/// jamais dans les écrans.
class TrackedShowsNotifier extends AsyncNotifier<List<TrackedShow>> {
  @override
  Future<List<TrackedShow>> build() async {
    final db = ref.watch(episodeLogDatabaseProvider);
    return db.getAllTrackedShows();
  }

  Future<void> addShow(TrackedShow show) async {
    final db = ref.read(episodeLogDatabaseProvider);
    final existing = await db.getTrackedShowByTvMazeId(show.tvMazeId);
    if (existing != null) return; // déjà suivie, on ignore silencieusement

    final inserted = await db.insertTrackedShow(show);
    final current = state.valueOrNull ?? [];
    state = AsyncValue.data([inserted, ...current]);
  }

  Future<void> updateWatchStatus(int id, WatchStatus status) async {
    final db = ref.read(episodeLogDatabaseProvider);
    await db.updateWatchStatus(id, status);

    final current = state.valueOrNull ?? [];
    state = AsyncValue.data([
      for (final show in current)
        if (show.id == id) show.copyWith(watchStatus: status) else show,
    ]);
  }

  Future<void> updateRating(int id, int rating) async {
    final db = ref.read(episodeLogDatabaseProvider);
    await db.updatePersonalRating(id, rating);

    final current = state.valueOrNull ?? [];
    state = AsyncValue.data([
      for (final show in current)
        if (show.id == id) show.copyWith(personalRating: rating) else show,
    ]);
  }

  Future<void> updateComment(int id, String comment) async {
    final db = ref.read(episodeLogDatabaseProvider);
    await db.updateComment(id, comment);

    final current = state.valueOrNull ?? [];
    state = AsyncValue.data([
      for (final show in current)
        if (show.id == id) show.copyWith(comment: comment) else show,
    ]);
  }

  Future<void> removeShow(int id) async {
    final db = ref.read(episodeLogDatabaseProvider);
    await db.deleteTrackedShow(id);

    final current = state.valueOrNull ?? [];
    state = AsyncValue.data(current.where((s) => s.id != id).toList());
  }
}

final trackedShowsProvider =
    AsyncNotifierProvider<TrackedShowsNotifier, List<TrackedShow>>(
  TrackedShowsNotifier.new,
);
