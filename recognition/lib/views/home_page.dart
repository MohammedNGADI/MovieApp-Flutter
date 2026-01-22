import 'package:flutter/material.dart';
import 'package:tp3/widgets/aflami_image.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../core/theme_provider.dart';
import '../providers/favorites_provider.dart';
import '../services/api_service.dart';
import '../models/movie.dart';
import 'search_page.dart';
import 'favorites_page.dart';
import 'details_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Route _createAnimatedRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 800),
      reverseTransitionDuration: const Duration(milliseconds: 600),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        var curve = Curves.easeInOutQuart;
        var curveTween = CurveTween(curve: curve);

        return FadeTransition(
          opacity: animation.drive(curveTween),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();
    final favProv = context.watch<FavoritesProvider>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 100.0,
            floating: true,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            title: const Text(
              "AFLAMI",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 24,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  themeProv.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                onPressed: () => themeProv.toggleTheme(),
              ),
              IconButton(
                icon: const Icon(
                  Icons.favorite_rounded,
                  color: Colors.redAccent,
                ),
                onPressed: () => Navigator.push(
                  context,
                  _createAnimatedRoute(const FavoritesPage()),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchButton(context),
                _buildHeroBanner(),

                // --- 1. RECOMMANDATIONS PAR GENRES (Texte) ---
                if (favProv.recommendedGenres.isNotEmpty)
                  ...favProv.recommendedGenres
                      .take(3)
                      .map(
                        (genre) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionTitle("Recommandé en $genre"),
                            _buildRecommendationList(query: genre),
                          ],
                        ),
                      ),

                // --- 2. RECOMMANDATION PAR ACTEUR (Utilise l'ID pour l'API) ---
                if (favProv.recommendedActors.isNotEmpty) ...[
                  Builder(
                    builder: (context) {
                      final actor = favProv.recommendedActors.first;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle(
                            "Parce que vous aimez ${actor['name']}",
                          ),
                          _buildRecommendationList(
                            personId: actor['id'] as int,
                          ),
                        ],
                      );
                    },
                  ),
                ],

                // --- 3. RECOMMANDATION PAR RÉALISATEUR (Utilise l'ID pour l'API) ---
                if (favProv.recommendedDirectors.isNotEmpty) ...[
                  Builder(
                    builder: (context) {
                      final director = favProv.recommendedDirectors.first;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle("Réalisé par ${director['name']}"),
                          _buildRecommendationList(
                            personId: director['id'] as int,
                          ),
                        ],
                      );
                    },
                  ),
                ],

                // --- 4. FALLBACK : LES PLUS POPULAIRES ---
                if (favProv.recommendedGenres.isEmpty) ...[
                  _buildSectionTitle("Les plus populaires"),
                  _buildRecommendationList(useTrending: true),
                ],

                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- MODIFIÉ : Support Trending + Search + PersonID ---
  Widget _buildRecommendationList({
    String? query,
    int? personId,
    bool useTrending = false,
  }) {
    return SizedBox(
      height: 220,
      child: FutureBuilder<List<Movie>>(
        future: personId != null
            ? ApiService().getMoviesByPersonID(
                personId,
              ) // Recherche technique précise
            : useTrending
            ? ApiService().getTrendingMovies(1)
            : ApiService().searchMovies(query ?? "", 1), // Recherche textuelle
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildHomeShimmer();
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Aucun film trouvé",
                style: TextStyle(color: Colors.grey),
              ),
            );
          }
          final movies = snapshot.data!;
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            itemCount: movies.length,
            itemBuilder: (context, index) =>
                _buildMovieCard(context, movies[index]),
          );
        },
      ),
    );
  }

  Widget _buildMovieCard(BuildContext context, Movie movie) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        _createAnimatedRoute(DetailsPage(movie: movie)),
      ),
      child: Container(
        width: 140,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Hero(
                  tag: movie.id,
                  child: AflamiImage(
                    imageUrl: movie.poster,
                    width: 140,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Text(
              movie.year,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeShimmer() {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Container(
          width: 140,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[900]!,
            highlightColor: Colors.grey[800]!,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(height: 12, width: 100, color: Colors.black),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      height: 200,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(
          image: NetworkImage(
            "https://images.unsplash.com/photo-1485846234645-a62644f84728?q=80&w=1000",
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withOpacity(0.8), Colors.transparent],
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "À NE PAS MANQUER",
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            Text(
              "Le cinéma dans votre poche",
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: InkWell(
        onTap: () =>
            Navigator.push(context, _createAnimatedRoute(const SearchPage())),
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Row(
            children: [
              Icon(Icons.search_rounded, color: Colors.redAccent),
              SizedBox(width: 15),
              Text(
                "Trouver un film...",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 25, 16, 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              maxLines: 1, // Garde le titre sur une seule ligne
              overflow:
                  TextOverflow.ellipsis, // Ajoute "..." si c'est trop long
            ),
          ),
          const SizedBox(
            width: 10,
          ), // Un petit espace entre le texte et l'icône
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: Colors.grey,
          ),
        ],
      ),
    );
  }
}
