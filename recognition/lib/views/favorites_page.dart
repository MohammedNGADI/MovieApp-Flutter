import 'package:flutter/material.dart';
import 'package:tp3/widgets/aflami_image.dart';
import '../providers/favorites_provider.dart';
import 'details_page.dart';
import 'package:provider/provider.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // On écoute les changements dans le provider des favoris
    final favProv = context.watch<FavoritesProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Mes Favoris"),
        elevation: 0,
        centerTitle: true,
      ),
      body: favProv.favorites.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: favProv.favorites.length,
              itemBuilder: (context, index) {
                final movie = favProv.favorites[index];

                // On utilise Dismissible pour supprimer d'un simple swipe
                return Dismissible(
                  key: Key(movie.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.redAccent,
                    child: const Icon(
                      Icons.delete_sweep,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  onDismissed: (direction) {
                    favProv.toggleFavorite(movie);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${movie.title} retiré des favoris"),
                      ),
                    );
                  },
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: Hero(
                      tag: movie.id, // Animation Hero fluide vers DetailsPage
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: AflamiImage(
                          imageUrl: movie.poster,
                          width: 60,
                          height: 90,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    title: Text(
                      movie.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        movie.year,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Colors.grey,
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailsPage(movie: movie),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border_rounded,
            size: 80,
            color: Colors.grey.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          const Text(
            "Aucun favori pour le moment.",
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
