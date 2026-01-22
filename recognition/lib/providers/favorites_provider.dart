import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import '../services/database_service.dart';

class FavoritesProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  List<Movie> _favorites = [];
  List<String> _recommendedGenres = [];

  // On stocke des Maps [{'id': 123, 'name': 'Nolan'}, ...]
  List<Map<String, dynamic>> _recommendedActors = [];
  List<Map<String, dynamic>> _recommendedDirectors = [];

  List<Movie> get favorites => _favorites;
  List<String> get recommendedGenres => _recommendedGenres;
  List<Map<String, dynamic>> get recommendedActors => _recommendedActors;
  List<Map<String, dynamic>> get recommendedDirectors => _recommendedDirectors;

  Future<void> loadFavorites() async {
    _favorites = await _dbService.getFavorites();
    await _updateAllRecommendations();
    notifyListeners();
  }

  Future<void> _updateAllRecommendations() async {
    _recommendedGenres = await _dbService.getWeightedGenres();

    // Utilisation des noms exacts définis dans DatabaseService
    _recommendedActors = await _dbService.getTopActors();
    _recommendedDirectors = await _dbService.getTopDirectors();
  }

  Future<void> toggleFavorite(Movie movie) async {
    await _dbService.toggleFavorite(movie);
    await loadFavorites();
  }

  Future<bool> isFavorite(String id) async {
    return await _dbService.isFavorite(id);
  }

  /// CORRECTION : Utilise les données du modèle MovieDetail mis à jour
  Future<void> trackView(Movie movie, MovieDetail detail) async {
    // 1. Nettoyage du genre (premier de la liste)
    String cleanGenre = detail.genre.split(',').first.trim();

    // 2. Récupération du premier acteur et de son ID
    String actorName = "Unknown";
    int? actorId;
    if (detail.actorsList.isNotEmpty) {
      actorName = detail.actorsList.first.name;
      actorId = detail.actorsList.first.id;
    }

    // 3. Récupération du réalisateur et de son ID
    String directorName = detail.director;
    int? directorId = detail.directorId;

    // Appel de la méthode insertToHistory du DatabaseService
    // Note: Assurez-vous que les paramètres correspondent au DatabaseService
    await _dbService.insertToHistory(
      movie,
      genre: cleanGenre,
      director: directorName,
      directorId: directorId,
      actor: actorName,
      actorId: actorId,
    );

    await _updateAllRecommendations();
    notifyListeners();
  }
}
