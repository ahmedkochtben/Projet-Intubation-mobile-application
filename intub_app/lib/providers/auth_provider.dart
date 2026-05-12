import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import 'dart:io' show Platform;

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Use 10.0.2.2 for Android emulator, else localhost
  String get baseUrl {
    return 'http://192.168.0.228:3000/api';
  }

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _currentUser = User.fromMap(data);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Identifiants invalides';
      }
    } catch (e) {
      _error = 'Erreur de connexion au serveur';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(User user, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': user.email,
          'password': password,
          'name': user.name,
          'specialite': user.specialite,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _currentUser = User.fromMap(data);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Cet email existe déjà';
      }
    } catch (e) {
      _error = 'Erreur de connexion au serveur';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
