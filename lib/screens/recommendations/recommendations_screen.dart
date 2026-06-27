import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/recommendations_provider.dart';
import '../../models/tv_show.dart';
import '../../utils/cinema_theme.dart';
import '../detail/show_preview_screen.dart';

class RecommendationsScreen extends ConsumerWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recommendationsAsync = ref.watch(recommendationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Suggestions pour toi')),
      body: recommendationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: CinemaTheme.burgundyLight),
                const SizedBox(height: 12),
                const Text('Impossible de calculer des suggestions.',
                    style: TextStyle(color: CinemaTheme.cream)),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(recommendationsProvider),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
        data: (shows) {
          if (shows.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome_outlined, size: 48, color: CinemaTheme.gold),
                    const SizedBox(height: 16),
                    const Text(
                      'Pas encore assez de données',
                      style: TextStyle(
                        fontFamily: CinemaTheme.displayFontFamily,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: CinemaTheme.cream,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ajoute et note quelques séries (4 ou 5 étoiles) pour '
                      'que l\'app comprenne tes goûts.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: CinemaTheme.cream.withOpacity(0.6)),
                    ),
                  ],
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Basé sur les genres que tu apprécies le plus',
                  style: TextStyle(color: CinemaTheme.cream.withOpacity(0.55), fontSize: 13),
                ),
                const SizedBox(height: 12),
                Expanded(child: _RecommendationList(shows: shows)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RecommendationList extends StatelessWidget {
  final List<TvShow> shows;
  const _RecommendationList({required this.shows});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: shows.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final show = shows[index];
        return ListTile(
          tileColor: CinemaTheme.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: show.posterUrl != null
                ? Image.network(show.posterUrl!, width: 44, height: 60, fit: BoxFit.cover)
                : Container(
                    width: 44,
                    height: 60,
                    color: CinemaTheme.backdropLight,
                    child: const Icon(Icons.local_movies_outlined, color: CinemaTheme.gold),
                  ),
          ),
          title: Text(show.name, style: const TextStyle(color: CinemaTheme.cream)),
          subtitle: Text(
            show.genres.isNotEmpty ? show.genres.join(', ') : (show.network ?? show.status),
            style: TextStyle(color: CinemaTheme.cream.withOpacity(0.55)),
          ),
          trailing: show.rating != null
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 14, color: CinemaTheme.gold),
                    const SizedBox(width: 4),
                    Text('${show.rating}', style: const TextStyle(color: CinemaTheme.gold)),
                  ],
                )
              : null,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ShowPreviewScreen(show: show)),
          ),
        );
      },
    );
  }
}
