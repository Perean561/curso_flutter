import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  String? _token;
  String _userId = 'USR01';
  String _username = '';
  String _role = 'MESERO';
  bool _isLoading = false;

  String? get token => _token;
  String get userId => _userId;
  String get username => _username;
  String get role => _role;
  bool get isAdmin => _role.toUpperCase() == 'ADMIN';
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isLoading => _isLoading;

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('jwt_token');
    _userId = prefs.getString('user_id') ?? 'USR01';
    _username = prefs.getString('username') ?? '';
    _role = prefs.getString('user_role') ?? 'MESERO';
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _apiService.login(username, password);
      final jwt = data['jwt'] as String;
      _token = jwt;
      _username = username;
      _userId = (data['id'] as String?) ??
          (!username.contains('@') ? username : 'USR01');
      _role = (data['rol'] as String?) ?? 'MESERO';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', jwt);
      await prefs.setString('username', username);
      await prefs.setString('user_id', _userId);
      await prefs.setString('user_role', _role);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> register({
    required String id,
    required String nombre,
    required String apellido,
    required String telefono,
    required String rol,
    required String correoElectronico,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      return await _apiService.register(
        id: id,
        nombre: nombre,
        apellido: apellido,
        telefono: telefono,
        rol: rol,
        correoElectronico: correoElectronico,
        password: password,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _token = null;
    _role = 'MESERO';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_role');
    notifyListeners();
  }
}