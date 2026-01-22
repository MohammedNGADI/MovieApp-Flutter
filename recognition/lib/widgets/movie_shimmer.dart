import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class MovieShimmer extends StatelessWidget {
  final bool isGrid;

  const MovieShimmer({super.key, this.isGrid = true});

  @override
  Widget build(BuildContext context) {
    // Configuration des couleurs pour le mode sombre
    final baseColor = Colors.grey[900]!;
    final highlightColor = Colors.grey[800]!;

    if (isGrid) {
      // Version Grille (pour SearchPage)
      return GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.68,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: 6,
        itemBuilder: (context, index) =>
            _buildShimmerCard(baseColor, highlightColor),
      );
    } else {
      // Version Liste Horizontale (pour HomePage)
      return SizedBox(
        height: 220,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          itemCount: 5,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SizedBox(
              width: 140,
              child: _buildShimmerCard(baseColor, highlightColor),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildShimmerCard(Color base, Color highlight) {
    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
