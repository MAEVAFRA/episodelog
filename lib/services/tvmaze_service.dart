import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tv_show.dart';
import '../models/tv_episode.dart';

class TvMazeException implements Exception {
  final String message;
  TvMazeException(this.message);
  @override
  String toString() => message;
}

/// Client pour l'API publique TVMaze (https://api.tvmaze.com) :
/// - Gratuite, sans clé API, sans inscription
/// - CORS activé (utilisable directement depuis un navigateur)
/// - Rate limit très généreux (~20 requêtes / 10s par IP), largement
///   suffisant pour un usage normal de l'app
///
/// Contrairement à PlantSpeciesService dans le projet précédent, il n'y a
/// volontairement pas de mécanisme de clé à configurer ni de fallback
/// local : l'API ne le nécessite pas, ce qui simplifie cette couche.
class TvMazeService {
  static const _baseUrl = 'https://api.tvmaze.com';

  Future<List<TvShow>> searchShows(String query) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse('$_baseUrl/search/shows?q=${Uri.encodeQueryComponent(query)}');
    final response = await _get(uri);
    final data = jsonDecode(response.body) as List;
    return data.cast<Map<String, dynamic>>().map(TvShow.fromSearchResultJson).toList();
  }

  Future<TvShow> getShowDetails(int tvMazeId) async {
    final uri = Uri.parse('$_baseUrl/shows/$tvMazeId');
    final response = await _get(uri);
    return TvShow.fromShowJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<TvEpisode>> getEpisodes(int tvMazeId) async {
    final uri = Uri.parse('$_baseUrl/shows/$tvMazeId/episodes');
    final response = await _get(uri);
    final data = jsonDecode(response.body) as List;
    return data.cast<Map<String, dynamic>>().map(TvEpisode.fromJson).toList();
  }

  Future<List<TvShow>> getPopularShows() async {
    // TVMaze n'a pas d'endpoint "popular" dédié : /shows renvoie le
    // catalogue complet paginé par ordre d'ID. On prend la première page
    // et on garde les mieux notées, ce qui donne une sélection raisonnable
    // pour peupler l'écran de découverte sans recherche explicite.
    final uri = Uri.parse('$_baseUrl/shows?page=0');
    final response = await _get(uri);
    final data = jsonDecode(response.body) as List;
    final shows = data.cast<Map<String, dynamic>>().map(TvShow.fromShowJson).toList();
    shows.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    return shows.take(20).toList();
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      final response = await http
          .get(uri, headers: {'User-Agent': 'EpisodeLog-Flutter-App'})
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 429) {
        throw TvMazeException('Trop de requêtes envoyées, réessaie dans quelques secondes.');
      }
      if (response.statusCode != 200) {
        throw TvMazeException('TVMaze a répondu avec une erreur (${response.statusCode}).');
      }
      return response;
    } on TvMazeException {
      rethrow;
    } catch (_) {
      throw TvMazeException('Impossible de contacter TVMaze. Vérifie ta connexion.');
    }
  }
}
