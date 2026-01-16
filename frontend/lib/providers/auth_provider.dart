import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  String? _token;
  final ApiService _apiService = ApiService();

  User? get user => _user;
  String? get token => _token;

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('token')) return;

    _token = prefs.getString('token');
    _user = await ApiService().fetchProfile(_token!);
    notifyListeners();
  }

  Future<String> login(String email, String password) async {
    try {
      final token = await _apiService.login(email, password);

      if (token != null) {
        _token = token;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);

        final userData = await _apiService.fetchProfile(token);

        if (userData != null) {
          _user = userData;
          notifyListeners();
          return "SUCCESS";
        }
        return "Gagal mengambil data profil";
      }
      return "Email atau Password salah";
    } catch (e) {
      return "Terjadi kesalahan: $e";
    }
  }

  void logout() async {
    _token = null;
    _user = null;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }
}
