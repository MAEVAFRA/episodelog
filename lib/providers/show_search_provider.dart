import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/tv_show.dart';
import 'service_providers.dart';

class ShowSearchState {
  final List<TvShow> results;
  final bool isLoading;
  final String? errorMessage;

  const ShowSearchState({
    this.results = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ShowSearchState copyWith({
    List<TvShow>? results,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ShowSearchState(
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

/// Notifier : état mutable déclenché par une action utilisateur (saisie
/// clavier), avec une initialisation synchrone immédiate (liste vide) —
/// même pattern que SpeciesSearchNotifier dans Mon Jardin.
class ShowSearchNotifier extends Notifier<ShowSearchState> {
  @override
  ShowSearchState build() => const ShowSearchState();

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = const ShowSearchState();
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final service = ref.read(tvMazeServiceProvider);
      final results = await service.searchShows(query);
      state = state.copyWith(results: results, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'La recherche a échoué. Réessaie dans un instant.',
      );
    }
  }

  void clear() => state = const ShowSearchState();
}

final showSearchProvider = NotifierProvider<ShowSearchNotifier, ShowSearchState>(
  ShowSearchNotifier.new,
);
