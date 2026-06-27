import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/tracked_show.dart';
import '../../models/tv_episode.dart';
import '../../providers/show_episodes_provider.dart';
import '../../providers/watched_episodes_provider.dart';
import '../../providers/tracked_shows_provider.dart';
import '../../providers/service_providers.dart';
import '../../utils/progress_calculator.dart';
import '../../utils/cinema_theme.dart';

class ShowDetailScreen extends ConsumerWidget {
  final TrackedShow show;
  const ShowDetailScreen({super.key, required this.show});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `show` (paramètre du widget) est un instantané pris au moment du tap
    // sur la carte dans HomeScreen. Sans relire trackedShowsProvider ici,
    // les changements de statut/note appliqués sur CET écran (via
    // _StatusSelector / _RatingSelector) ne se reflèteraient jamais
    // visuellement : la liste globale serait à jour en base, mais ce
    // widget continuerait d'afficher l'ancien statut figé. On retrouve
    // donc la version courante par id, avec repli sur le paramètre initial
    // si la liste n'est pas encore chargée (cas du tout premier rendu).
    final showsAsync = ref.watch(trackedShowsProvider);
    final currentShow = showsAsync.valueOrNull
            ?.firstWhere((s) => s.id == show.id, orElse: () => show) ??
        show;

    final episodesAsync = ref.watch(showEpisodesProvider(currentShow.tvMazeId));
    final watchedAsync = ref.watch(watchedEpisodesProvider(currentShow.id!));
    final calculator = ref.watch(progressCalculatorProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(currentShow.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
      body: episodesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: CinemaTheme.burgundyLight),
                const SizedBox(height: 12),
                const Text('Impossible de charger les épisodes.',
                    style: TextStyle(color: CinemaTheme.cream)),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(showEpisodesProvider(currentShow.tvMazeId)),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
        data: (episodes) {
          return watchedAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) =>
                const Center(child: Text('Erreur de chargement', style: TextStyle(color: CinemaTheme.cream))),
            data: (watched) {
              final progress = calculator.compute(episodes, watched);
              final watchedIds = watched.map((w) => w.episodeTvMazeId).toSet();

              final bySeasons = <int, List<TvEpisode>>{};
              for (final ep in episodes) {
                bySeasons.putIfAbsent(ep.season, () => []).add(ep);
              }
              final seasonNumbers = bySeasons.keys.toList()..sort();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _ProgressHeader(progress: progress, show: currentShow),
                  const SizedBox(height: 16),
                  _StatusSelector(show: currentShow),
                  const SizedBox(height: 16),
                  _RatingSelector(show: currentShow),
                  const SizedBox(height: 24),
                  for (final season in seasonNumbers) ...[
                    Text(
                      'Saison $season',
                      style: const TextStyle(
                        fontFamily: CinemaTheme.displayFontFamily,
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                        color: CinemaTheme.cream,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final episode in bySeasons[season]!)
                      _EpisodeRow(
                        episode: episode,
                        isWatched: watchedIds.contains(episode.tvMazeId),
                        trackedShowId: currentShow.id!,
                      ),
                    const SizedBox(height: 16),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: CinemaTheme.card,
        title: const Text('Retirer cette série ?', style: TextStyle(color: CinemaTheme.cream)),
        content: Text(
          '"${show.name}" sera retirée de ta liste avec son historique de visionnage.',
          style: TextStyle(color: CinemaTheme.cream.withOpacity(0.8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              ref.read(trackedShowsProvider.notifier).removeShow(show.id!);
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Retirer', style: TextStyle(color: CinemaTheme.burgundyLight)),
          ),
        ],
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  final ShowProgress progress;
  final TrackedShow show;
  const _ProgressHeader({required this.progress, required this.show});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CinemaTheme.card,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${progress.watchedCount} / ${progress.totalEpisodes} épisodes',
                style: const TextStyle(color: CinemaTheme.cream, fontWeight: FontWeight.w600),
              ),
              Text(
                '${progress.percent}%',
                style: const TextStyle(color: CinemaTheme.gold, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress.ratio,
              minHeight: 8,
              backgroundColor: CinemaTheme.backdropLight,
              color: CinemaTheme.gold,
            ),
          ),
          if (progress.nextToWatch != null) ...[
            const SizedBox(height: 12),
            Builder(builder: (context) {
              final next = progress.nextToWatch!;
              return Text(
                'Prochain épisode : ${next.shortLabel} — ${next.name}',
                style: TextStyle(color: CinemaTheme.cream.withOpacity(0.75), fontSize: 13),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _StatusSelector extends ConsumerWidget {
  final TrackedShow show;
  const _StatusSelector({required this.show});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: 8,
      children: WatchStatus.values.map((status) {
        final isSelected = show.watchStatus == status;
        return ChoiceChip(
          label: Text(status.label),
          selected: isSelected,
          onSelected: (_) =>
              ref.read(trackedShowsProvider.notifier).updateWatchStatus(show.id!, status),
          selectedColor: CinemaTheme.colorForWatchStatus(status.name),
          backgroundColor: CinemaTheme.card,
          labelStyle: TextStyle(
            color: isSelected ? CinemaTheme.backdrop : CinemaTheme.cream,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        );
      }).toList(),
    );
  }
}

class _RatingSelector extends ConsumerWidget {
  final TrackedShow show;
  const _RatingSelector({required this.show});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Text('Ta note : ', style: TextStyle(color: CinemaTheme.cream.withOpacity(0.7))),
        ...List.generate(5, (i) {
          final starValue = i + 1;
          final isFilled = (show.personalRating ?? 0) >= starValue;
          return IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(
              isFilled ? Icons.star : Icons.star_border,
              color: CinemaTheme.gold,
              size: 22,
            ),
            onPressed: () =>
                ref.read(trackedShowsProvider.notifier).updateRating(show.id!, starValue),
          );
        }),
      ],
    );
  }
}

class _EpisodeRow extends ConsumerWidget {
  final TvEpisode episode;
  final bool isWatched;
  final int trackedShowId;
  const _EpisodeRow({
    required this.episode,
    required this.isWatched,
    required this.trackedShowId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Checkbox(
        value: isWatched,
        activeColor: CinemaTheme.gold,
        onChanged: (checked) {
          final actions = ref.read(watchedEpisodesActionsProvider);
          if (checked == true) {
            actions.markWatched(
              trackedShowId: trackedShowId,
              episodeTvMazeId: episode.tvMazeId,
              season: episode.season,
              number: episode.number,
            );
          } else {
            actions.unmarkWatched(
              trackedShowId: trackedShowId,
              episodeTvMazeId: episode.tvMazeId,
            );
          }
        },
      ),
      title: Text(
        '${episode.shortLabel} · ${episode.name}',
        style: TextStyle(
          color: isWatched ? CinemaTheme.cream.withOpacity(0.5) : CinemaTheme.cream,
          decoration: isWatched ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: episode.airDate != null
          ? Text(episode.airDate!, style: TextStyle(color: CinemaTheme.cream.withOpacity(0.4)))
          : null,
    );
  }
}
