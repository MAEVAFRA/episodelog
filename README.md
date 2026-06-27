# EpisodeLog 🎬

Suivi de séries TV : ajoute les séries que tu regardes, marque les épisodes vus,
suis ta progression et tes statistiques de visionnage.

## Stack technique

- **Frontend** : Flutter
- **State management** : Riverpod (`Provider`, `FutureProvider`, `FutureProvider.family`,
  `AsyncNotifier`, `Notifier`)
- **API** : [TVMaze](https://www.tvmaze.com/api) — gratuite, sans clé API, sans inscription,
  CORS activé. Aucun fallback local n'est nécessaire : l'API ne requiert aucune
  configuration et n'a pas de quota contraignant pour un usage normal.
- **Persistance locale** : SQLite (`sqflite`) — deux tables : `tracked_shows` et
  `watched_episodes` (historique relationnel)
- **Préférences** : `shared_preferences` (prénom, onboarding vu)

## Pourquoi cette architecture

- **Séparation des couches** : `models/` → `services/` → `providers/` → `screens/` +
  `widgets/`. Aucun écran n'appelle directement `http` ou `sqflite`.
- **TVMaze plutôt qu'une alternative à clé** : zéro configuration pour l'utilisateur,
  zéro risque de quota dépassé en démo. Documenté comme un choix assumé : pas de
  mécanisme de repli local, parce que l'API elle-même ne le justifie pas ici.
- **Calcul de progression** (`lib/utils/progress_calculator.dart`) : fonction pure,
  testable sans UI, qui croise la liste complète des épisodes (TVMaze) avec
  l'historique de visionnage (SQLite local) pour déterminer le prochain épisode à voir.
- **5 patterns Riverpod illustrés**, chacun choisi pour une raison précise :
  - `Provider` → injection des services (singletons sans état)
  - `FutureProvider` → séries populaires (lecture asynchrone simple)
  - `FutureProvider.family` → épisodes d'une série / épisodes vus d'une série suivie
    (paramétré par un id, mis en cache automatiquement par Riverpod)
  - `AsyncNotifier` → liste des séries suivies (état mutable, chargement initial async)
  - `Notifier` → recherche de séries (état mutable déclenché par une saisie utilisateur)

## Installation

```bash
flutter create .
flutter pub get
flutter run
```

Aucune clé API à configurer : l'app fonctionne immédiatement.

## Arborescence

```
lib/
├── models/        # TvShow, TvEpisode, TrackedShow, WatchedEpisode
├── services/       # TvMazeService (API), EpisodeLogDatabase (SQLite)
├── providers/       # Tout Riverpod
├── screens/         # home, search, detail, stats, onboarding
├── widgets/         # ShowPosterCard, illustrations d'onboarding
└── utils/           # ProgressCalculator (logique métier) + CinemaTheme (thème visuel)
```

## Limites connues

- SQLite (`sqflite`) cible nativement Android/iOS/desktop. Le support web nécessite un
  package séparé (`sqflite_common_ffi_web`) avec une étape de setup manuelle ; ce choix
  n'a volontairement pas été intégré ici pour rester sur une base stable — voir le
  rapport de projet pour le détail de cet arbitrage.
- Le résumé des séries (HTML simplifié de TVMaze) est nettoyé par une regex basique,
  suffisante pour l'affichage mais pas pour du HTML complexe.
