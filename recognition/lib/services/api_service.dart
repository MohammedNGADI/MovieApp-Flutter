import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';
import '../models/movie_detail.dart';

class ApiService {
  static const String _apiKey = "e56bc10aaadf3ba52b9728ade00a5776";
  static const String _baseUrl = "https://api.themoviedb.org/3";

  /// 1. RECHERCHE AVEC FILTRES (Film/Série, Année, Note)
  /// Cette fonction cherche uniquement par TITRE de film.
  Future<List<Movie>> searchMovies(
    String query,
    int page, {
    String type = 'movie', // 'movie' ou 'tv'
    String? year,
    double? minRating,
  }) async {
    if (query.isEmpty) {
      return getTrendingMovies(page);
    }

    // Choix de l'endpoint
    String endpoint = type == 'tv' ? '/search/tv' : '/search/movie';

    // Construction de l'URL
    String url =
        "$_baseUrl$endpoint?api_key=$_apiKey&query=$query&page=$page&language=fr-FR";

    // Filtre Année
    if (year != null && year.isNotEmpty) {
      if (type == 'tv') {
        url += "&first_air_date_year=$year";
      } else {
        url += "&primary_release_year=$year";
      }
    }

    // Filtre Note Minimale
    if (minRating != null && minRating > 0) {
      url += "&vote_average.gte=$minRating";
    }

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((item) => Movie.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      print("Erreur recherche : $e");
      return [];
    }
  }

  /// 2. RÉCUPÉRER LES DÉTAILS (+ Crédits et Recommandations natives)
  Future<MovieDetail?> getMovieDetails(String id, {bool isTv = false}) async {
    final String typePath = isTv ? 'tv' : 'movie';
    // Ajout de 'recommendations' dans append_to_response pour avoir les films similaires natifs
    final String url =
        "$_baseUrl/$typePath/$id?api_key=$_apiKey&append_to_response=credits,recommendations&language=fr-FR";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return MovieDetail.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 3. [NOUVEAU] RÉCUPÉRER LES FILMS PAR ID DE PERSONNE (Acteur ou Réalisateur)
  /// Utilise cette fonction dans ta DetailsPage quand on clique sur un acteur/réalisateur.
  /// Elle utilise 'with_people' pour trouver les films liés à l'ID (ex: ID de Christopher Nolan),
  /// et non pas son nom textuel.
  Future<List<Movie>> getMoviesByPersonID(int personId) async {
    final String url =
        "$_baseUrl/discover/movie?api_key=$_apiKey&with_people=$personId&language=fr-FR&sort_by=popularity.desc";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((item) => Movie.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// 4. RÉCUPÉRER LES TENDANCES
  Future<List<Movie>> getTrendingMovies(int page) async {
    final String url =
        "$_baseUrl/trending/movie/day?api_key=$_apiKey&page=$page&language=fr-FR";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'] ?? [];
        return results.map((item) => Movie.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
