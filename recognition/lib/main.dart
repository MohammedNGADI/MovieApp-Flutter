import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme_provider.dart';
import 'providers/movie_provider.dart';
import 'providers/favorites_provider.dart';
import 'views/home_page.dart';
import 'providers/auth_provider.dart';
import 'views/login_page.dart';

void main() {
  // Indispensable pour SharedPreferences et SQLite au démarrage
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => MovieProvider()),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider()..loadFavorites(),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..loadCurrentUser(),
        ),
      ],
      child: const MovieProApp(),
    ),
  );
}

class MovieProApp extends StatelessWidget {
  const MovieProApp({super.key});

  @override
  Widget build(BuildContext context) {
    // On écoute le changement de thème
    final themeProv = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();

    return MaterialApp(
      title: 'MoviePro Premium',
      debugShowCheckedModeBanner: false,

      // On utilise le mode défini dans le provider
      themeMode: themeProv.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      // --- THÈME CLAIR ---
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: Colors.redAccent,
      ),

      // --- THÈME SOMBRE (Netflix Style) ---
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F1014),

        // Correction ici : On utilise CardTheme et non CardThemeData
        cardTheme: CardThemeData(
          color: const Color(0xFF1A1D24),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F1014),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        // On s'assure que les couleurs d'accentuation sont bien rouges
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.redAccent,
          brightness: Brightness.dark,
          primary: Colors.redAccent,
        ),
      ),

      home: HomePage(),
    );
  }
}
