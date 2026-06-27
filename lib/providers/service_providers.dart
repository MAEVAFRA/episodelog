import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/tvmaze_service.dart';
import '../services/episodelog_database.dart';
import '../utils/progress_calculator.dart';
import '../utils/recommendation_engine.dart';

/// Provider simple : expose une instance unique de chaque service. Aucun
/// état ici, uniquement de l'injection de dépendance — pattern identique
/// au projet Mon Jardin, conservé car il reste le bon choix pour ce cas.
final tvMazeServiceProvider = Provider<TvMazeService>((ref) => TvMazeService());

final episodeLogDatabaseProvider = Provider<EpisodeLogDatabase>((ref) => EpisodeLogDatabase());

final progressCalculatorProvider = Provider<ProgressCalculator>((ref) => ProgressCalculator());

final recommendationEngineProvider =
    Provider<RecommendationEngine>((ref) => RecommendationEngine());
