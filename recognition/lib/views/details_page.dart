import 'package:flutter/material.dart';
import '../widgets/aflami_image.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import '../services/api_service.dart';
import '../providers/favorites_provider.dart';

class DetailsPage extends StatefulWidget {
  final Movie movie;
  const DetailsPage({super.key, required this.movie});

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  int? _selectedPersonId;
  String? _selectedPersonName;

  void _navigateToMovie(BuildContext context, Movie movie) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailsPage(movie: movie)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 500,
            pinned: true,
            backgroundColor: theme.scaffoldBackgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: textColor),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: widget.movie.id,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AflamiImage(
                      imageUrl: widget.movie.poster,
                      fit: BoxFit.cover,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            theme.scaffoldBackgroundColor,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FutureBuilder<MovieDetail?>(
              future: apiService.getMovieDetails(widget.movie.id),
              builder: (context, snapshot) {
                final detail = snapshot.data;

                if (snapshot.connectionState == ConnectionState.done &&
                    detail != null) {
                  _selectedPersonId ??= detail.directorId;
                  _selectedPersonName ??= detail.director;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    context.read<FavoritesProvider>().trackView(
                      widget.movie,
                      detail,
                    );
                  });
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(color: Colors.redAccent),
                    ),
                  );
                }

                if (detail == null) {
                  return Center(
                    child: Text(
                      "Erreur de chargement",
                      style: TextStyle(color: textColor),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(detail, textColor),
                      const SizedBox(height: 20),
                      _buildBadges(detail, textColor),
                      const SizedBox(height: 20),
                      _buildSectionTitle("Synopsis", textColor),
                      Text(
                        detail.plot,
                        style: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[700],
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _buildDirectorSection(detail, isDark),
                      const SizedBox(height: 20),
                      _buildActorsSection(detail, isDark),
                      const SizedBox(height: 40),
                      if (_selectedPersonId != null)
                        _buildDynamicRecommendations(
                          context,
                          _selectedPersonId!,
                          _selectedPersonName!,
                          apiService,
                          textColor,
                          isDark,
                        ),
                      const SizedBox(height: 50),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(MovieDetail detail, Color textColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            widget.movie.title,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        Consumer<FavoritesProvider>(
          builder: (context, favProv, _) => FutureBuilder<bool>(
            future: favProv.isFavorite(widget.movie.id),
            builder: (context, isFav) => IconButton(
              icon: Icon(
                isFav.data == true ? Icons.favorite : Icons.favorite_border,
                color: Colors.redAccent,
                size: 30,
              ),
              onPressed: () => favProv.toggleFavorite(widget.movie),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBadges(MovieDetail detail, Color textColor) {
    return Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFE2B616),
            borderRadius: BorderRadius.circular(5),
          ),
          child: const Text(
            "TMDB",
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        Text(
          "${detail.rating}/10",
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        Text(widget.movie.year, style: const TextStyle(color: Colors.grey)),
        Text(
          detail.genre,
          style: const TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildDirectorSection(MovieDetail detail, bool isDark) {
    bool isSelected = _selectedPersonId == detail.directorId;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPersonId = detail.directorId;
          _selectedPersonName = detail.director;
        });
      },
      child: Row(
        children: [
          const Text(
            "Réalisateur: ",
            style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.redAccent.withOpacity(0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: isSelected ? Colors.redAccent : Colors.transparent,
              ),
            ),
            child: Text(
              detail.director,
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActorsSection(MovieDetail detail, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Acteurs (cliquez pour voir leurs films):",
          style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: detail.actorsList.map((actor) {
            bool isSelected = _selectedPersonId == actor.id;
            return ActionChip(
              backgroundColor: isSelected
                  ? Colors.redAccent
                  : (isDark ? const Color(0xFF252830) : Colors.grey[200]),
              label: Text(
                actor.name,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : Colors.black87),
                  fontSize: 12,
                ),
              ),
              onPressed: () {
                setState(() {
                  _selectedPersonId = actor.id;
                  _selectedPersonName = actor.name;
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDynamicRecommendations(
    BuildContext context,
    int personId,
    String name,
    ApiService api,
    Color textColor,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Plus de films avec $name",
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 200,
          child: FutureBuilder<List<Movie>>(
            key: ValueKey(personId),
            future: api.getMoviesByPersonID(personId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.redAccent),
                );
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Text(
                  "Aucun film trouvé.",
                  style: TextStyle(color: Colors.grey),
                );
              }
              final movies = snapshot.data!;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: movies.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) {
                  final m = movies[i];
                  if (m.id == widget.movie.id) return const SizedBox.shrink();
                  return GestureDetector(
                    onTap: () => _navigateToMovie(context, m),
                    child: SizedBox(
                      width: 130,
                      child: Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: AflamiImage(
                                imageUrl: m.poster,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            m.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isDark ? Colors.white70 : Colors.black87,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
