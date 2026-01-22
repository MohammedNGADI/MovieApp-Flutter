import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class AflamiImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const AflamiImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    // TMDB peut renvoyer une chaîne vide ou "null" si le poster n'existe pas
    if (imageUrl.isEmpty || imageUrl == "N/A" || imageUrl.contains("null")) {
      return _buildPlaceholder();
    }

    // Utilisation de CachedNetworkImage pour sauvegarder les images localement
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      // On utilise ton Shimmer pendant le chargement pour rester cohérent avec le design
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: Colors.grey[900]!,
        highlightColor: Colors.grey[800]!,
        child: Container(width: width, height: height, color: Colors.black),
      ),
      // Si le lien est mort (404), on affiche ton beau placeholder dégradé
      errorWidget: (context, url, error) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.grey[900]!, Colors.grey[850]!],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.movie_creation_outlined,
              color: Colors.white24,
              size: (width != null && width! < 60) ? 20 : 40,
            ),
            if (width == null || width! >= 60) ...[
              const SizedBox(height: 4),
              const Text(
                "PAS D'IMAGE",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white24, fontSize: 10),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
