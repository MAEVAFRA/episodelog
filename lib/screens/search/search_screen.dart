import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/show_search_provider.dart';
import '../../providers/popular_shows_provider.dart';
import '../../models/tv_show.dart';
import '../../utils/cinema_theme.dart';
import '../detail/show_preview_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(showSearchProvider);
    final hasQuery = _controller.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter une série')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _controller,
              autofocus: true,
              style: const TextStyle(color: CinemaTheme.cream),
              decoration: InputDecoration(
                hintText: 'Breaking Bad, The Office, Severance...',
                hintStyle: TextStyle(color: CinemaTheme.cream.withOpacity(0.4)),
                prefixIcon: const Icon(Icons.search, color: CinemaTheme.gold),
                filled: true,
                fillColor: CinemaTheme.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {});
                ref.read(showSearchProvider.notifier).search(value);
              },
            ),
          ),
          Expanded(
            child: hasQuery ? _buildSearchResults(searchState) : _buildPopularShows(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(ShowSearchState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.errorMessage != null) {
      return Center(
        child: Text(state.errorMessage!,
            style: const TextStyle(color: CinemaTheme.cream), textAlign: TextAlign.center),
      );
    }
    if (state.results.isEmpty) {
      return Center(
        child: Text('Aucun résultat.', style: TextStyle(color: CinemaTheme.cream.withOpacity(0.55))),
      );
    }
    return _ShowList(shows: state.results);
  }

  Widget _buildPopularShows() {
    final popularAsync = ref.watch(popularShowsProvider);
    return popularAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Impossible de charger les suggestions. Utilise la recherche ci-dessus.',
            textAlign: TextAlign.center,
            style: TextStyle(color: CinemaTheme.cream.withOpacity(0.6)),
          ),
        ),
      ),
      data: (shows) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'Séries les mieux notées',
              style: TextStyle(
                color: CinemaTheme.cream.withOpacity(0.6),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(child: _ShowList(shows: shows)),
        ],
      ),
    );
  }
}

class _ShowList extends StatelessWidget {
  final List<TvShow> shows;
  const _ShowList({required this.shows});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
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
            show.network ?? show.status,
            style: TextStyle(color: CinemaTheme.cream.withOpacity(0.55)),
          ),
          trailing: const Icon(Icons.chevron_right, color: CinemaTheme.gold),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ShowPreviewScreen(show: show)),
          ),
        );
      },
    );
  }
}
