import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';

class MovieProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Movie> _movies = [];
  bool _isLoading = false;
  int _currentPage = 1;
  String _currentQuery = "";

  // --- ÉTATS POUR LES FILTRES ---
  String _selectedType = 'movie';
  String _selectedYear =
      ''; // Initialisé à vide au lieu de null pour éviter les erreurs de type
  double _selectedRating = 0.0; // Correspond au _tempRating de la SearchPage

  List<Movie> get movies => _movies;
  bool get isLoading => _isLoading;
  int get currentPage => _currentPage;

  // --- AJOUT DES GETTERS MANQUANTS ---
  String get selectedType => _selectedType;
  String get selectedYear => _selectedYear;
  double get selectedRating => _selectedRating;

  // Méthode mise à jour pour notifier l'UI lors du reset depuis le bandeau
  void updateFilters({String? type, String? year, double? rating}) {
    if (type != null) _selectedType = type;
    if (year != null) _selectedYear = year;
    if (rating != null) _selectedRating = rating;

    // Crucial : on notifie ici pour que le bandeau disparaisse/change immédiatement
    notifyListeners();

    // Si une recherche était déjà en cours, on la relance avec les nouveaux filtres
    if (_currentQuery.isNotEmpty) {
      searchMovies(_currentQuery, page: 1);
    }
  }

  Future<void> searchMovies(String query, {int page = 1}) async {
    if (query.trim().isEmpty) {
      _movies = [];
      _isLoading = false;
      _currentQuery = ""; // On vide la requête actuelle
      notifyListeners();
      return;
    }

    _isLoading = true;
    _currentQuery = query;
    _currentPage = page;
    notifyListeners();

    try {
      final results = await _apiService.searchMovies(
        query,
        page,
        type: _selectedType,
        year: _selectedYear.isEmpty ? null : _selectedYear,
        minRating: _selectedRating == 0 ? null : _selectedRating,
      );
      _movies = results;
    } catch (e) {
      debugPrint("Erreur MovieProvider: $e");
      _movies = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> goToPage(int page) async {
    if (page < 1 || _currentQuery.isEmpty) return;
    await searchMovies(_currentQuery, page: page);
  }
}
