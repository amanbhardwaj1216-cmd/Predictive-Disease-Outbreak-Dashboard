import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:outbreak_dashboard/services/api_service.dart';
import 'package:outbreak_dashboard/config/api_config.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _token;
  String? _userId;
  String? _email;
  String? _error;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;
  String? get userId => _userId;
  String? get email => _email;
  String? get error => _error;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    _userId = prefs.getString('user_id');
    _email = prefs.getString('email');
    if (_token != null) {
      ApiService.setToken(_token!);
      _isAuthenticated = true;
    }
    notifyListeners();
  }

  Future<bool> signup(String email, String password, String fullName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.post(ApiConfig.signup, body: {
        'email': email,
        'password': password,
        'full_name': fullName,
        'role': 'viewer',
      });

      _token = res['access_token'];
      _userId = res['user_id'];
      _email = res['email'];

      if (_token != null && _token!.isNotEmpty) {
        ApiService.setToken(_token!);
        _isAuthenticated = true;
        await _saveSession();
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Connection failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.post(ApiConfig.login, body: {
        'email': email,
        'password': password,
      });

      _token = res['access_token'];
      _userId = res['user_id'];
      _email = res['email'];

      ApiService.setToken(_token!);
      _isAuthenticated = true;
      await _saveSession();

      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Connection failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _token = null;
    _userId = null;
    _email = null;
    _isAuthenticated = false;
    ApiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  Future<void> _saveSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) await prefs.setString('auth_token', _token!);
    if (_userId != null) await prefs.setString('user_id', _userId!);
    if (_email != null) await prefs.setString('email', _email!);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
