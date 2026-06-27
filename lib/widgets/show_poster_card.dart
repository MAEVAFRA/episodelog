import 'package:flutter/material.dart';
import '../models/tracked_show.dart';
import '../utils/cinema_theme.dart';
import '../utils/show_category.dart';

/// Carte affiche-style pour une série suivie. Utilise Expanded (pas
/// AspectRatio fixe) pour la zone image, afin d'éviter le RenderFlex
/// overflow rencontré dans le projet précédent dès qu'un titre est long :
/// la zone image rétrécit pour laisser la place au texte plutôt que de
/// forcer une taille fixe qui pousse le contenu hors de la carte.
class ShowPosterCard extends StatelessWidget {
  final TrackedShow show;
  final VoidCallback onTap;

  const ShowPosterCard({super.key, required this.show, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = CinemaTheme.colorForWatchStatus(show.watchStatus.name);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 150;

        return GestureDetector(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: CinemaTheme.card,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                        child: _Poster(url: show.posterUrl),
                      ),
                      // Badge catégorie en superposition (coin haut-gauche)
                      // plutôt qu'empilé sous le titre : ne consomme aucune
                      // hauteur supplémentaire, donc zéro risque de
                      // RenderFlex overflow quel que soit le titre.
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: CinemaTheme.backdrop.withOpacity(0.78),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            show.category.label,
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: CinemaTheme.gold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(isCompact ? 8 : 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        show.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: CinemaTheme.displayFontFamily,
                          fontWeight: FontWeight.w700,
                          fontSize: isCompact ? 13 : 15,
                          color: CinemaTheme.cream,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          show.watchStatus.label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Poster extends StatelessWidget {
  final String? url;
  const _Poster({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      return Container(
        color: CinemaTheme.backdropLight,
        alignment: Alignment.center,
        child: const Icon(Icons.local_movies_outlined, size: 36, color: CinemaTheme.gold),
      );
    }
    return Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: CinemaTheme.backdropLight,
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image_outlined, size: 32, color: CinemaTheme.gold),
      ),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: CinemaTheme.backdropLight,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: CinemaTheme.gold),
          ),
        );
      },
    );
  }
}
