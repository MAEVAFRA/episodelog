import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/tv_show.dart';
import '../../models/tracked_show.dart';
import '../../providers/tracked_shows_provider.dart';
import '../../utils/cinema_theme.dart';
import '../../utils/show_category.dart';
import '../home/home_screen.dart';

class ShowPreviewScreen extends ConsumerStatefulWidget {
  final TvShow show;
  const ShowPreviewScreen({super.key, required this.show});

  @override
  ConsumerState<ShowPreviewScreen> createState() => _ShowPreviewScreenState();
}

class _ShowPreviewScreenState extends ConsumerState<ShowPreviewScreen> {
  bool _saving = false;

  Future<void> _addToList() async {
    setState(() => _saving = true);
    final show = widget.show;

    final tracked = TrackedShow(
      tvMazeId: show.tvMazeId,
      name: show.name,
      posterUrl: show.posterUrl,
      status: show.status,
      watchStatus: WatchStatus.planning,
      addedAt: DateTime.now(),
      category: ShowCategoryMapper().map(show.genres),
    );

    await ref.read(trackedShowsProvider.notifier).addShow(tracked);

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => route.isFirst,
    );
  }

  /// Le résumé TVMaze contient des balises HTML basiques (<p>, <b>...).
  /// On les retire de façon simple pour un affichage texte propre, sans
  /// dépendre d'un package de parsing HTML pour un besoin aussi limité.
  String _stripHtml(String? html) {
    if (html == null) return 'Pas de résumé disponible.';
    return html.replaceAll(RegExp(r'<[^>]*>'), '');
  }

  @override
  Widget build(BuildContext context) {
    final show = widget.show;

    return Scaffold(
      appBar: AppBar(title: Text(show.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: show.posterUrl != null
                    ? Image.network(show.posterUrl!, width: 110, height: 150, fit: BoxFit.cover)
                    : Container(
                        width: 110,
                        height: 150,
                        color: CinemaTheme.card,
                        child: const Icon(Icons.local_movies_outlined,
                            size: 36, color: CinemaTheme.gold),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _InfoRow(label: 'Statut', value: show.status),
                    if (show.network != null) _InfoRow(label: 'Chaîne', value: show.network!),
                    if (show.rating != null)
                      _InfoRow(label: 'Note TVMaze', value: '${show.rating} / 10'),
                    if (show.episodeRuntimeMinutes != null)
                      _InfoRow(label: 'Durée moyenne', value: '${show.episodeRuntimeMinutes} min'),
                    if (show.genres.isNotEmpty)
                      _InfoRow(label: 'Genres', value: show.genres.join(', ')),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Résumé',
            style: TextStyle(
              fontFamily: CinemaTheme.displayFontFamily,
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: CinemaTheme.cream,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _stripHtml(show.summary),
            style: TextStyle(color: CinemaTheme.cream.withOpacity(0.8), height: 1.4),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: _saving ? null : _addToList,
            icon: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: CinemaTheme.backdrop),
                  )
                : const Icon(Icons.add),
            label: Text(_saving ? 'Ajout en cours…' : 'Ajouter à ma liste'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(color: CinemaTheme.cream.withOpacity(0.5), fontSize: 11)),
          Text(value, style: const TextStyle(color: CinemaTheme.cream, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
