import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movie.dart';
import '../models/user.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'movie_pro_v1.db');
    return await openDatabase(
      path,
      version: 3, // Passage à la V3 pour supporter les IDs
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE movies (
            id TEXT PRIMARY KEY,
            title TEXT,
            year TEXT,
            poster TEXT,
            type TEXT,
            genre TEXT,
            director TEXT,
            director_id INTEGER,
            actor TEXT,
            actor_id INTEGER
          )
        ''');

        await db.execute('''
          CREATE TABLE favorites (
            movie_id TEXT PRIMARY KEY,
            FOREIGN KEY (movie_id) REFERENCES movies (id) ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            movie_id TEXT,
            view_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (movie_id) REFERENCES movies (id) ON DELETE CASCADE
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE movies ADD COLUMN director TEXT');
          await db.execute('ALTER TABLE movies ADD COLUMN actor TEXT');
        }
        if (oldVersion < 3) {
          // Ajout crucial des IDs numériques pour éviter les erreurs de recherche textuelle
          await db.execute('ALTER TABLE movies ADD COLUMN director_id INTEGER');
          await db.execute('ALTER TABLE movies ADD COLUMN actor_id INTEGER');
        }
      },
    );
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    await db.execute('''
    CREATE TABLE IF NOT EXISTS users(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT,
      email TEXT UNIQUE,
      password TEXT
    )
  ''');
    return await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  ///pour la connexion

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return res.isNotEmpty ? res.first : null;
  }
  //Terminisont

  // --- LOGIQUE INSERTION AVEC IDS ---

  Future<void> insertToHistory(
    Movie movie, {
    String? genre,
    String? director,
    int? directorId,
    String? actor,
    int? actorId,
  }) async {
    final db = await database;
    await db.insert('movies', {
      ...movie.toMap(),
      'genre': genre ?? 'Unknown',
      'director': director ?? 'Unknown',
      'director_id': directorId,
      'actor': actor ?? 'Unknown',
      'actor_id': actorId,
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    await db.insert('history', {'movie_id': movie.id});
  }

  // --- LOGIQUE DE RECOMMANDATION PAR ID ---

  // Retourne une liste de Map: [{'name': 'Nolan', 'id': 525}, ...]
  Future<List<Map<String, dynamic>>> getTopPeople(
    String idColumn,
    String nameColumn,
  ) async {
    final db = await database;

    // Calcul des scores : Favoris (3 pts) + Historique (1 pt)
    final List<Map<String, dynamic>> results = await db.rawQuery('''
      SELECT 
        $idColumn as id, 
        $nameColumn as name,
        (
          (SELECT COUNT(*) FROM favorites f WHERE f.movie_id = m.id) * 3 +
          (SELECT COUNT(*) FROM history h WHERE h.movie_id = m.id) * 1
        ) as score
      FROM movies m
      WHERE $idColumn IS NOT NULL AND $idColumn != 0
      GROUP BY $idColumn
      ORDER BY score DESC
      LIMIT 5
    ''');

    return results;
  }

  // Pour les genres, on garde le texte car TMDB utilise des noms ou IDs de genres fixes
  Future<List<String>> getWeightedGenres() async {
    final db = await database;
    final List<Map<String, dynamic>> res = await db.rawQuery('''
      SELECT genre FROM movies 
      INNER JOIN history ON movies.id = history.movie_id
      WHERE genre != 'Unknown'
    ''');

    Map<String, int> counts = {};
    for (var row in res) {
      String g = row['genre'].toString().split(',').first.trim();
      counts[g] = (counts[g] ?? 0) + 1;
    }
    var sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.map((e) => e.key).toList();
  }

  Future<List<Map<String, dynamic>>> getTopActors() =>
      getTopPeople('actor_id', 'actor');
  Future<List<Map<String, dynamic>>> getTopDirectors() =>
      getTopPeople('director_id', 'director');

  // --- LOGIQUE FAVORIS ---

  Future<void> toggleFavorite(Movie movie) async {
    final db = await database;

    await db.insert('movies', {
      ...movie.toMap(),
      'genre': 'Unknown',
      'director': 'Unknown',
      'actor': 'Unknown',
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    if (await isFavorite(movie.id)) {
      await db.delete(
        'favorites',
        where: 'movie_id = ?',
        whereArgs: [movie.id],
      );
    } else {
      await db.insert('favorites', {'movie_id': movie.id});
    }
  }

  Future<bool> isFavorite(String id) async {
    final db = await database;
    final res = await db.query(
      'favorites',
      where: 'movie_id = ?',
      whereArgs: [id],
    );
    return res.isNotEmpty;
  }

  Future<List<Movie>> getFavorites() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT movies.* FROM movies 
      INNER JOIN favorites ON movies.id = favorites.movie_id
    ''');

    return maps
        .map(
          (m) => Movie(
            id: m['id'].toString(),
            title: m['title'] ?? '',
            year: m['year'] ?? '',
            poster: m['poster'] ?? '',
            type: m['type'] ?? 'movie',
          ),
        )
        .toList();
  }
}
