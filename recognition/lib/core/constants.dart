class Constants {
  // Remplace par ta clé API TMDB (ex: 88f2...)
  static const String apiKey = "e56bc10aaadf3ba52b9728ade00a5776";

  // Nouvelle URL de base pour TMDB v3
  static const String baseUrl = "https://api.themoviedb.org/3";

  // URL pour les images (très utile pour ton modèle Movie)
  static const String baseImageUrl = "https://image.tmdb.org/t/p/w500";

  // Messages d'erreur standards
  static const String errorNetwork = "Erreur de connexion internet.";
  static const String errorNoResults = "Aucun film trouvé.";
  static const String errorUnknown = "Une erreur inattendue est survenue.";
}