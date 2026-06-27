import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tv_show.dart';
import 'tracked_shows_provider.dart';
import 'popular_shows_provider.dart';
import 'service_providers.dart';

/// Provider dérivé : combine trackedShowsProvider (les goûts de
/// l'utilisateur) et popularShowsProvider (le pool de séries candidates)
/// pour produire une liste de recommandations. Ne fait aucun appel réseau
/// supplémentaire — il réutilise les deux providers déjà existants, qui
/// ont chacun leur propre cache Riverpod. Tant que l'un des deux est
/// encore en chargement, ce provider reste lui-même en AsyncLoading.
final recommendationsProvider = FutureProvider<List<TvShow>>((ref) async {
  final trackedShows = await ref.watch(trackedShowsProvider.future);
  final candidatePool = await ref.watch(popularShowsProvider.future);
  final engine = ref.watch(recommendationEngineProvider);

  return engine.recommend(trackedShows: trackedShows, candidatePool: candidatePool);
});
