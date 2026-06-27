import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/tracked_shows_provider.dart';
import '../../models/tracked_show.dart';
import '../../widgets/show_poster_card.dart';
import '../../widgets/onboarding_illustrations.dart';
import '../../utils/cinema_theme.dart';
import '../search/search_screen.dart';
import '../detail/show_detail_screen.dart';
import '../stats/stats_screen.dart';
import '../onboarding/onboarding_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  WatchStatus? _filter;
  String? _userName;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _userName = prefs.getString(userNamePrefsKey));
  }

  @override
  Widget build(BuildContext context) {
    final showsAsync = ref.watch(trackedShowsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_userName != null && _userName!.isNotEmpty
            ? 'Salut $_userName 👋'
            : 'EpisodeLog'),
        actions: [
          IconButton(
            tooltip: 'Statistiques',
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Revoir la présentation',
            icon: const Icon(Icons.help_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OnboardingScreen()),
            ),
          ),
        ],
      ),
      body: showsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: CinemaTheme.burgundyLight),
                const SizedBox(height: 12),
                const Text('Impossible de charger ta liste.',
                    style: TextStyle(color: CinemaTheme.cream)),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => ref.invalidate(trackedShowsProvider),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        ),
        data: (shows) {
          final filtered =
              _filter == null ? shows : shows.where((s) => s.watchStatus == _filter).toList();

          if (shows.isEmpty) {
            return const _EmptyState();
          }

          return Column(
            children: [
              _FilterBar(
                current: _filter,
                onChanged: (status) => setState(() => _filter = status),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'Aucune série dans cette catégorie.',
                          style: TextStyle(color: CinemaTheme.cream.withOpacity(0.55)),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount =
                              (constraints.maxWidth / 160).floor().clamp(2, 6);
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.62,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final show = filtered[index];
                              return ShowPosterCard(
                                show: show,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ShowDetailScreen(show: show),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SearchScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter une série'),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final WatchStatus? current;
  final ValueChanged<WatchStatus?> onChanged;
  const _FilterBar({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip(context, null, 'Toutes'),
          ...WatchStatus.values.map((s) => _chip(context, s, s.label)),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, WatchStatus? status, String label) {
    final isSelected = current == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onChanged(status),
        selectedColor: CinemaTheme.gold,
        backgroundColor: CinemaTheme.card,
        labelStyle: TextStyle(
          color: isSelected ? CinemaTheme.backdrop : CinemaTheme.cream,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TicketIllustration(),
            const SizedBox(height: 16),
            const Text(
              'Ta liste est vide',
              style: TextStyle(
                fontFamily: CinemaTheme.displayFontFamily,
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: CinemaTheme.cream,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ajoute ta première série avec le bouton ci-dessous.',
              textAlign: TextAlign.center,
              style: TextStyle(color: CinemaTheme.cream.withOpacity(0.6)),
            ),
          ],
        ),
      ),
    );
  }
}
