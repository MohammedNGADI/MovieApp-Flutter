class Movie {
  final String id;
  final String title;
  final String year;
  final String poster;
  final String type;

  Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.poster,
    required this.type,
  });

  // Optimized to handle TMDB, OMDb, and SQLite data formats
  factory Movie.fromJson(Map<String, dynamic> json) {
    // 1. Handle ID (TMDB uses 'id' as int, OMDb uses 'imdbID' as string)
    String rawId = (json['id'] ?? json['imdbID'] ?? '').toString();

    // 2. Handle Title (TMDB uses 'title' or 'name', OMDb uses 'Title')
    String rawTitle =
        json['title'] ?? json['Title'] ?? json['name'] ?? 'Untitled';

    // 3. Handle Poster (TMDB gives a path like '/abc.jpg', OMDb gives a full URL)
    String rawPoster =
        json['poster_path'] ?? json['poster'] ?? json['Poster'] ?? '';
    String finalPoster;

    if (rawPoster.isEmpty) {
      finalPoster = 'https://via.placeholder.com/500x750?text=No+Image';
    } else if (rawPoster.startsWith('/')) {
      // It's a TMDB relative path
      finalPoster = 'https://image.tmdb.org/t/p/w500$rawPoster';
    } else {
      // It's already a full URL (OMDb or Database)
      finalPoster = rawPoster;
    }

    // 4. Handle Year (TMDB uses 'release_date' YYYY-MM-DD, OMDb uses 'Year')
    String rawDate =
        (json['release_date'] ??
                json['first_air_date'] ??
                json['year'] ??
                json['Year'] ??
                '')
            .toString();
    String finalYear = rawDate.contains('-') ? rawDate.split('-')[0] : rawDate;

    return Movie(
      id: rawId,
      title: rawTitle,
      year: finalYear,
      poster: finalPoster,
      type: json['media_type'] ?? json['type'] ?? 'movie',
    );
  }

  // Convert to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'year': year,
      'poster': poster,
      'type': type,
    };
  }
}
