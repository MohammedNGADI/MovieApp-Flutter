import 'movie.dart';

// Petit modèle interne pour gérer les acteurs individuellement
class Actor {
  final int id;
  final String name;
  Actor({required this.id, required this.name});
}

class MovieDetail {
  final String id;
  final String title;
  final String year;
  final String poster;
  final String plot;
  final String genre;
  final String director;
  final int? directorId;
  final List<Actor>
  actorsList; // CHANGEMENT : Liste d'objets Actor au lieu d'un String
  final String rating;

  MovieDetail({
    required this.id,
    required this.title,
    required this.year,
    required this.poster,
    required this.plot,
    required this.genre,
    required this.director,
    this.directorId,
    required this.actorsList,
    required this.rating,
  });

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    final genresList =
        (json['genres'] as List?)?.map((g) => g['name']).toList() ?? [];
    final genreString = genresList.join(', ');

    String directorName = 'N/A';
    int? foundDirectorId;
    List<Actor> foundActors = []; // Liste temporaire

    if (json['credits'] != null) {
      // 1. RÉALISATEUR (CREW)
      final crew = json['credits']['crew'] as List?;
      if (crew != null) {
        final directorData = crew.firstWhere(
          (member) => member['job'] == 'Director',
          orElse: () => null,
        );
        if (directorData != null) {
          directorName = directorData['name'] ?? 'N/A';
          foundDirectorId = directorData['id'];
        }
      }

      // 2. ACTEURS (CAST) - ON RÉCUPÈRE LES ID ET LES NOMS
      final cast = json['credits']['cast'] as List?;
      if (cast != null) {
        foundActors = cast.take(5).map((actor) {
          return Actor(id: actor['id'], name: actor['name'] ?? 'Inconnu');
        }).toList();
      }
    }

    String posterPath = json['poster_path'] ?? '';
    String fullPosterUrl = posterPath.isNotEmpty
        ? 'https://image.tmdb.org/t/p/w500$posterPath'
        : 'https://via.placeholder.com/500x750?text=No+Image';

    return MovieDetail(
      id: json['id']?.toString() ?? '',
      title:
          json['title'] ?? json['name'] ?? json['original_title'] ?? 'Inconnu',
      year:
          (json['release_date'] != null &&
              json['release_date'].toString().length >= 4)
          ? json['release_date'].toString().substring(0, 4)
          : (json['first_air_date'] != null &&
                json['first_air_date'].toString().length >= 4)
          ? json['first_air_date'].toString().substring(0, 4)
          : 'N/A',
      poster: fullPosterUrl,
      plot: json['overview'] ?? 'Pas de description disponible.',
      genre: genreString.isEmpty ? 'N/A' : genreString,
      director: directorName,
      directorId: foundDirectorId,
      actorsList: foundActors, // On passe la liste d'objets
      rating: json['vote_average']?.toStringAsFixed(1) ?? 'N/A',
    );
  }

  // Pour garder la compatibilité si vous affichez encore une ligne de texte
  String get actorsNames => actorsList.map((a) => a.name).join(', ');

  Movie toSimpleMovie() {
    return Movie(
      id: id,
      title: title,
      year: year,
      poster: poster,
      type: 'movie',
    );
  }
}
