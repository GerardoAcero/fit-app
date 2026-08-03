import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  ApiService? _apiService;
  User? _user;
  bool _isLoading = true;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  void updateApiService(ApiService api) {
    _apiService = api;
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userData = prefs.getString('user_data');

    if (token != null && userData != null && _apiService != null) {
      _apiService!.setToken(token);
      _user = User.fromJson(userData);
      _isLoading = false;
      notifyListeners();
    } else {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      if (_apiService == null) return 'Servicio no disponible';

      final response = await _apiService!.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['token'];
        final userData = User.fromJson(
          Map<String, dynamic>.from(data['user']),
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await prefs.setString('user_data', userData.toJson());

        _apiService!.setToken(token);
        _user = userData;
        notifyListeners();
        return null;
      }
      return response.data['message'] ?? 'Error al iniciar sesión';
    } catch (e) {
      return 'Error de conexión: ${e.toString()}';
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');

    _apiService?.setToken(null);
    _user = null;
    notifyListeners();
  }
}
