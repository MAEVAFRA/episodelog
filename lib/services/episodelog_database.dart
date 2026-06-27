import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/tracked_show.dart';
import '../models/watched_episode.dart';

/// Couche d'accès à la base SQLite locale, séparée des providers Riverpod
/// (même principe architectural que le projet Mon Jardin). Deux tables
/// liées par une clé étrangère :
/// - tracked_shows : les séries que l'utilisateur suit
/// - watched_episodes : l'historique des épisodes vus, en relation 1-N
///
/// Le package sqflite "pur" ne fonctionne nativement que sur Android/iOS
/// (et macOS) — Linux et Windows nécessitent sqflite_common_ffi, qui
/// fournit l'implémentation SQLite via FFI. C'est pourquoi _ensureFfiInit
/// bascule la databaseFactory globale UNIQUEMENT sur ces deux plateformes,
/// avant tout appel à openDatabase.
class EpisodeLogDatabase {
  static Database? _db;
  static bool _ffiInitialized = false;

  void _ensureFfiInit() {
    if (_ffiInitialized || kIsWeb) return;
    if (Platform.isLinux || Platform.isWindows) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    _ffiInitialized = true;
  }

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    _ensureFfiInit();

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'episodelog.db');

    return openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tracked_shows (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tvMazeId INTEGER NOT NULL UNIQUE,
            name TEXT NOT NULL,
            posterUrl TEXT,
            status TEXT NOT NULL,
            watchStatus TEXT NOT NULL,
            addedAt TEXT NOT NULL,
            personalRating INTEGER,
            category TEXT NOT NULL DEFAULT 'other',
            comment TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE watched_episodes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            trackedShowId INTEGER NOT NULL,
            episodeTvMazeId INTEGER NOT NULL,
            season INTEGER NOT NULL,
            number INTEGER NOT NULL,
            watchedAt TEXT NOT NULL,
            FOREIGN KEY (trackedShowId) REFERENCES tracked_shows (id) ON DELETE CASCADE,
            UNIQUE(trackedShowId, episodeTvMazeId)
          )
        ''');
      },
      // Migrations successives : v1->v2 a ajouté "category", v2->v3 ajoute
      // "comment". Chaque palier ne s'applique que si la base vient d'une
      // version antérieure, pour rester idempotent sur des installations
      // à différents stades.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE tracked_shows ADD COLUMN category TEXT NOT NULL DEFAULT 'other'",
          );
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE tracked_shows ADD COLUMN comment TEXT');
        }
      },
    );
  }

  Future<List<TrackedShow>> getAllTrackedShows() async {
    final db = await database;
    final rows = await db.query('tracked_shows', orderBy: 'addedAt DESC');
    return rows.map(TrackedShow.fromMap).toList();
  }

  Future<TrackedShow?> getTrackedShowByTvMazeId(int tvMazeId) async {
    final db = await database;
    final rows = await db.query(
      'tracked_shows',
      where: 'tvMazeId = ?',
      whereArgs: [tvMazeId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TrackedShow.fromMap(rows.first);
  }

  Future<TrackedShow> insertTrackedShow(TrackedShow show) async {
    final db = await database;
    final id = await db.insert('tracked_shows', show.toMap()..remove('id'));
    return show.copyWith(id: id);
  }

  Future<void> updateWatchStatus(int id, WatchStatus status) async {
    final db = await database;
    await db.update(
      'tracked_shows',
      {'watchStatus': status.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updatePersonalRating(int id, int rating) async {
    final db = await database;
    await db.update(
      'tracked_shows',
      {'personalRating': rating},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateComment(int id, String comment) async {
    final db = await database;
    await db.update(
      'tracked_shows',
      {'comment': comment},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTrackedShow(int id) async {
    final db = await database;
    await db.delete('tracked_shows', where: 'id = ?', whereArgs: [id]);
  }

  /// Marque un épisode comme vu. Idempotent grâce à la contrainte UNIQUE
  /// (trackedShowId, episodeTvMazeId) : un INSERT OR IGNORE évite une
  /// exception si l'utilisateur retape sur "vu" deux fois par erreur.
  Future<void> markEpisodeWatched(WatchedEpisode episode) async {
    final db = await database;
    await db.insert(
      'watched_episodes',
      episode.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> unmarkEpisodeWatched(int trackedShowId, int episodeTvMazeId) async {
    final db = await database;
    await db.delete(
      'watched_episodes',
      where: 'trackedShowId = ? AND episodeTvMazeId = ?',
      whereArgs: [trackedShowId, episodeTvMazeId],
    );
  }

  Future<List<WatchedEpisode>> getWatchedEpisodes(int trackedShowId) async {
    final db = await database;
    final rows = await db.query(
      'watched_episodes',
      where: 'trackedShowId = ?',
      whereArgs: [trackedShowId],
      orderBy: 'season ASC, number ASC',
    );
    return rows.map(WatchedEpisode.fromMap).toList();
  }

  /// Nombre total d'épisodes vus, toutes séries confondues — utilisé par
  /// l'écran de statistiques.
  Future<int> getTotalWatchedEpisodesCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM watched_episodes');
    return (result.first['count'] as int?) ?? 0;
  }
}
