import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/tracked_shows_provider.dart';
import '../../providers/service_providers.dart';
import '../../models/tracked_show.dart';
import '../../utils/cinema_theme.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showsAsync = ref.watch(trackedShowsProvider);
    final db = ref.watch(episodeLogDatabaseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: showsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            const Center(child: Text('Erreur de chargement', style: TextStyle(color: CinemaTheme.cream))),
        data: (shows) {
          final byStatus = <WatchStatus, int>{};
          for (final status in WatchStatus.values) {
            byStatus[status] = shows.where((s) => s.watchStatus == status).length;
          }

          return FutureBuilder<int>(
            future: db.getTotalWatchedEpisodesCount(),
            builder: (context, snapshot) {
              final totalWatched = snapshot.data ?? 0;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Séries suivies',
                          value: '${shows.length}',
                          icon: Icons.local_movies_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          label: 'Épisodes vus',
                          value: '$totalWatched',
                          icon: Icons.check_circle_outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Répartition par statut',
                    style: TextStyle(
                      fontFamily: CinemaTheme.displayFontFamily,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: CinemaTheme.cream,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final status in WatchStatus.values)
                    _StatusBar(
                      status: status,
                      count: byStatus[status] ?? 0,
                      total: shows.isEmpty ? 1 : shows.length,
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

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
          Icon(icon, color: CinemaTheme.gold, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontFamily: CinemaTheme.displayFontFamily,
              fontWeight: FontWeight.w700,
              fontSize: 24,
              color: CinemaTheme.cream,
            ),
          ),
          Text(label, style: TextStyle(color: CinemaTheme.cream.withOpacity(0.6), fontSize: 12)),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  final WatchStatus status;
  final int count;
  final int total;
  const _StatusBar({required this.status, required this.count, required this.total});

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : count / total;
    final color = CinemaTheme.colorForWatchStatus(status.name);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(status.label, style: const TextStyle(color: CinemaTheme.cream, fontSize: 13)),
              Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: CinemaTheme.backdropLight,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
