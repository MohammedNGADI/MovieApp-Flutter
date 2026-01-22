import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:speech_to_text/speech_to_text.dart'
    as stt; // 1. Ajout de l'import
import '../providers/movie_provider.dart';
import 'details_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _yearController = TextEditingController();

  // 2. Variables pour le micro
  late stt.SpeechToText _speech;
  bool _isListening = false;

  String _tempType = 'movie';
  String _tempYear = '';
  double _tempRating = 0.0;

  // 3. Initialisation du micro
  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  @override
  void dispose() {
    _controller.dispose();
    _yearController.dispose();
    super.dispose();
  }

  // 4. Fonction logique du micro
  Future<void> _startListening(MovieProvider movieProv) async {
    bool available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
      onError: (error) {
        setState(() => _isListening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Micro non disponible sur cet appareil"),
          ),
        );
      },
    );

    if (!available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Micro non disponible sur cet appareil")),
      );
      return;
    }

    setState(() => _isListening = true);

    _speech.listen(
      localeId: 'fr_FR',
      onResult: (result) {
        setState(() {
          _controller.text = result.recognizedWords;
        });

        if (result.finalResult && _controller.text.trim().isNotEmpty) {
          movieProv.searchMovies(_controller.text, page: 1);
        }
      },
    );
  }

  void _navigateToDetails(BuildContext context, dynamic movie) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) =>
            DetailsPage(movie: movie),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  void _showFilterSheet(MovieProvider movieProv) {
    _tempType = movieProv.selectedType;
    _tempYear = movieProv.selectedYear;
    _tempRating = movieProv.selectedRating;
    _yearController.text = _tempYear;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1A1D24) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Filtres",
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setModalState(() {
                            _tempType = 'movie';
                            _tempYear = '';
                            _tempRating = 0.0;
                            _yearController.clear();
                          });
                        },
                        child: const Text(
                          "Tout effacer",
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildFilterHeader(
                    "Catégorie",
                    isModified: _tempType != 'movie',
                    onReset: () => setModalState(() => _tempType = 'movie'),
                    isDark: isDark,
                  ),
                  Row(
                    children: [
                      _filterChip(
                        label: "Films",
                        isSelected: _tempType == 'movie',
                        onSelected: (val) =>
                            setModalState(() => _tempType = 'movie'),
                      ),
                      const SizedBox(width: 10),
                      _filterChip(
                        label: "Séries",
                        isSelected: _tempType == 'tv',
                        onSelected: (val) =>
                            setModalState(() => _tempType = 'tv'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  _buildFilterHeader(
                    "Année de sortie ${_tempYear.isNotEmpty ? ': $_tempYear' : ''}",
                    isModified: _tempYear.isNotEmpty,
                    onReset: () {
                      setModalState(() {
                        _tempYear = '';
                        _yearController.clear();
                      });
                    },
                    isDark: isDark,
                  ),
                  TextField(
                    controller: _yearController,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    decoration: InputDecoration(
                      hintText: "Ex: 2024",
                      hintStyle: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.calendar_today,
                        color: Colors.grey,
                        size: 18,
                      ),
                      suffixIcon: _tempYear.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                setModalState(() {
                                  _tempYear = '';
                                  _yearController.clear();
                                });
                              },
                            )
                          : null,
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => setModalState(() => _tempYear = val),
                  ),
                  const SizedBox(height: 25),
                  _buildFilterHeader(
                    "Note minimale : ${_tempRating.toStringAsFixed(1)} / 10",
                    isModified: _tempRating > 0,
                    onReset: () => setModalState(() => _tempRating = 0.0),
                    isDark: isDark,
                  ),
                  Slider(
                    value: _tempRating,
                    min: 0,
                    max: 10,
                    divisions: 10,
                    activeColor: Colors.redAccent,
                    onChanged: (val) => setModalState(() => _tempRating = val),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      if (_tempYear.isNotEmpty) {
                        final year = int.tryParse(_tempYear);
                        if (year == null || year < 1874 || year > 3000) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "L'année doit être comprise entre 1874 et 3000",
                              ),
                              backgroundColor: Colors.orangeAccent,
                              duration: Duration(seconds: 2),
                            ),
                          );
                          return;
                        }
                      }
                      movieProv.updateFilters(
                        type: _tempType,
                        year: _tempYear,
                        rating: _tempRating,
                      );
                      if (_controller.text.isNotEmpty)
                        movieProv.searchMovies(_controller.text, page: 1);
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "Appliquer",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterHeader(
    String title, {
    required bool isModified,
    required VoidCallback onReset,
    required bool isDark,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: isModified
                ? Colors.redAccent
                : (isDark ? Colors.grey : Colors.black54),
            fontWeight: FontWeight.bold,
          ),
        ),
        if (isModified)
          IconButton(
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.history, color: Colors.grey, size: 18),
            onPressed: onReset,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final movieProv = context.watch<MovieProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1D24) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
          decoration: const InputDecoration(
            hintText: "Rechercher...",
            hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
            border: InputBorder.none,
          ),
          onSubmitted: (val) {
            if (val.trim().isNotEmpty) movieProv.searchMovies(val, page: 1);
          },
        ),
        // 5. Mise à jour des Actions de l'AppBar
        actions: [
          IconButton(
            icon: Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              color: Colors.redAccent,
            ),
            onPressed: () => _startListening(movieProv),
          ),
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.redAccent),
            onPressed: () => _showFilterSheet(movieProv),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: Icon(
                Icons.close,
                color: isDark ? Colors.white : Colors.black,
              ),
              onPressed: () => setState(() => _controller.clear()),
            ),
        ],
      ),
      body: Column(
        children: [
          if (movieProv.selectedType != 'movie' ||
              movieProv.selectedYear.isNotEmpty ||
              movieProv.selectedRating > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.redAccent.withOpacity(0.1),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 14,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Filtres actifs: ${movieProv.selectedType == 'tv' ? 'Séries' : 'Films'}${movieProv.selectedYear.isNotEmpty ? ' • ' + movieProv.selectedYear : ''}${movieProv.selectedRating > 0 ? ' • >' + movieProv.selectedRating.toStringAsFixed(1) : ''}",
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: movieProv.isLoading
                ? _buildShimmerLoading()
                : movieProv.movies.isEmpty
                ? _buildEmptyState()
                : _buildMovieGrid(movieProv),
          ),
          if (movieProv.movies.isNotEmpty && !movieProv.isLoading)
            _buildPaginationControls(movieProv),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool isSelected,
    required Function(bool) onSelected,
  }) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: Colors.redAccent,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.grey),
      backgroundColor: Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(color: isSelected ? Colors.redAccent : Colors.grey),
      ),
    );
  }

  Widget _buildMovieGrid(MovieProvider movieProv) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: movieProv.movies.length,
      itemBuilder: (context, index) {
        final movie = movieProv.movies[index];
        return GestureDetector(
          onTap: () => _navigateToDetails(context, movie),
          child: Hero(
            tag: movie.id,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    movie.poster,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      color: Colors.grey[900],
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                  _buildTextOverlay(movie.title, movie.year),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextOverlay(String title, String year) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withOpacity(0.9), Colors.transparent],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              year,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey.withOpacity(0.2)),
          const SizedBox(height: 16),
          const Text(
            "Aucun résultat trouvé",
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.68,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey[900]!,
        highlightColor: Colors.grey[800]!,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildPaginationControls(MovieProvider movieProv) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      color: isDark ? const Color(0xFF1A1D24) : Colors.grey[200],
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _pageButton(
            label: "Précédent",
            isActive: movieProv.currentPage > 1,
            onTap: () => movieProv.goToPage(movieProv.currentPage - 1),
          ),
          Text(
            "Page ${movieProv.currentPage}",
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          _pageButton(
            label: "Suivant",
            isActive: movieProv.movies.length >= 20,
            onTap: () => movieProv.goToPage(movieProv.currentPage + 1),
          ),
        ],
      ),
    );
  }

  Widget _pageButton({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return TextButton(
      onPressed: isActive ? onTap : null,
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.redAccent : Colors.grey,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
