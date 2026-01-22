import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/database_service.dart';

class AuthProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  User? _user;
  User? get user => _user;
  bool get isAuthenticated => _user != null;

  Future<void> loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('current_user_id');
    if (id != null) {
      final map = await _db.getUserById(id);
      if (map != null) _user = User.fromMap(map);
      notifyListeners();
    }
  }

  String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  Future<String?> signUp(String name, String email, String password) async {
    final existing = await _db.getUserByEmail(email);
    if (existing != null) return 'Email déjà utilisé';
    final hash = _hash(password);
    final user = User(name: name, email: email, passwordHash: hash);
    try {
      final id = await _db.insertUser(user);
      final prefs = await SharedPreferences.getInstance();
      prefs.setInt('current_user_id', id);
      _user = user.copyWith(id: id);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Erreur inscription';
    }
  }

  Future<String?> signIn(String email, String password) async {
    final map = await _db.getUserByEmail(email);
    if (map == null) return 'Utilisateur introuvable';
    final hash = _hash(password);
    if (map['password'] != hash) return 'Mot de passe incorrect';
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('current_user_id', map['id'] as int);
    _user = User.fromMap(map);
    notifyListeners();
    return null;
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
    _user = null;
    notifyListeners();
  }
}
