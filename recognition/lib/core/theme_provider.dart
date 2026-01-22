import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  bool _isDarkMode = true; // Par défaut en sombre pour une app de films
  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    _loadTheme();
  }

  // --- LES THÈMES DÉFINIS ---

  // Thème Sombre (Le style Netflix/Aflami)
  ThemeData get darkTheme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0F1014),
    primaryColor: Colors.redAccent,
    colorScheme: const ColorScheme.dark(
      primary: Colors.redAccent,
      secondary: Colors.redAccent,
      surface: Color(0xFF1A1D24),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0F1014),
      elevation: 0,
    ),
  );

  // Thème Clair
  ThemeData get lightTheme => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.white,
    primaryColor: Colors.redAccent,
    colorScheme: const ColorScheme.light(
      primary: Colors.redAccent,
      secondary: Colors.redAccent,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: Colors.black),
    ),
  );

  // --- LOGIQUE ---

  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isDarkMode', _isDarkMode);
    notifyListeners();
  }

  void _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? true; // Défaut à true
    notifyListeners();
  }
}
