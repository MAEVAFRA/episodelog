import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tv_episode.dart';
import 'service_providers.dart';

/// FutureProvider paramétré (".family") : un FutureProvider distinct est
/// créé par tvMazeId, mis en cache automatiquement par Riverpod. Évite de
/// retélécharger la liste d'épisodes à chaque rebuild de l'écran détail.
final showEpisodesProvider = FutureProvider.family<List<TvEpisode>, int>((ref, tvMazeId) async {
  final service = ref.watch(tvMazeServiceProvider);
  return service.getEpisodes(tvMazeId);
});
