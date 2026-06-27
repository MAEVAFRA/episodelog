import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tv_show.dart';
import 'service_providers.dart';

/// FutureProvider : lecture asynchrone simple sans mutation, recalculée
/// entièrement à chaque watch — pattern identique à weatherProvider dans
/// Mon Jardin. Sert à peupler l'écran de recherche avec une sélection par
/// défaut avant même que l'utilisateur tape quoi que ce soit.
final popularShowsProvider = FutureProvider<List<TvShow>>((ref) async {
  final service = ref.watch(tvMazeServiceProvider);
  return service.getPopularShows();
});
