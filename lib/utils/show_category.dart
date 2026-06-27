/// Catégorie maison simplifiée, pensée pour un filtre rapide côté
/// utilisateur. TVMaze expose jusqu'à une dizaine de genres bruts par
/// série (Drama, Crime, Thriller...), souvent redondants pour un usage
/// de tri simple — cette catégorie en réduit la diversité à un choix
/// unique et lisible par série.
enum ShowCategory { action, scifi, anime, comedy, drama, horror, romance, other }

extension ShowCategoryLabel on ShowCategory {
  String get label {
    switch (this) {
      case ShowCategory.action:
        return 'Action';
      case ShowCategory.scifi:
        return 'SF & Fantasy';
      case ShowCategory.anime:
        return 'Anime';
      case ShowCategory.comedy:
        return 'Comédie';
      case ShowCategory.drama:
        return 'Drame';
      case ShowCategory.horror:
        return 'Horreur';
      case ShowCategory.romance:
        return 'Romance';
      case ShowCategory.other:
        return 'Autre';
    }
  }
}

/// Convertit la liste brute des genres TVMaze (ex: ["Drama", "Crime",
/// "Thriller"]) en UNE catégorie maison représentative. Logique volontai-
/// rement simple et déterministe : priorité fixe entre catégories quand
/// plusieurs genres bruts matchent, pour qu'une même série retombe
/// toujours sur la même catégorie d'un appel à l'autre. Cette fonction
/// pure est testable indépendamment de l'UI, comme ProgressCalculator.
class ShowCategoryMapper {
  // Ordre de priorité volontaire : une série "Action/Drama" tombera dans
  // Action plutôt que Drama, parce que l'action est listée en premier.
  static const _priorityOrder = <ShowCategory, List<String>>{
    ShowCategory.anime: ['anime'],
    ShowCategory.horror: ['horror', 'supernatural'],
    ShowCategory.scifi: ['science-fiction', 'fantasy'],
    ShowCategory.action: ['action', 'adventure', 'espionage', 'crime', 'thriller', 'war'],
    ShowCategory.comedy: ['comedy'],
    ShowCategory.romance: ['romance'],
    ShowCategory.drama: ['drama'],
  };

  ShowCategory map(List<String> tvMazeGenres) {
    final normalized = tvMazeGenres.map((g) => g.toLowerCase().trim()).toSet();

    for (final entry in _priorityOrder.entries) {
      if (entry.value.any(normalized.contains)) {
        return entry.key;
      }
    }
    return ShowCategory.other;
  }
}
