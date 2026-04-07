import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _profile;
  String? _token;
  bool _isLoading = true;

  Map<String, dynamic>? get user => _user;
  Map<String, dynamic>? get profile => _profile;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;
  String get profileId => _profile?['_id'] ?? '';

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');

    if (_token != null) {
      try {
        final res = await ApiService.getMe();
        if (res['success'] == true) {
          _user = res['data']['user'];
          _profile = res['data']['profile'];
        } else {
          await _clearSession();
        }
      } catch (_) {
        await _clearSession();
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    try {
      final res = await ApiService.login(email, password);
      if (res['success'] == true) {
        await _saveSession(res['data']);
        return null;
      }
      return res['message'] ?? 'Error al iniciar sesión';
    } catch (e) {
      return 'Error de conexión al servidor';
    }
  }

  Future<String?> register(Map<String, dynamic> data) async {
    try {
      final res = await ApiService.register(data);
      if (res['success'] == true) {
        await _saveSession(res['data']);
        return null;
      }
      return res['message'] ?? 'Error al crear cuenta';
    } catch (e) {
      return 'Error de conexión al servidor';
    }
  }

  Future<String?> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
      final account = await googleSignIn.signIn();

      if (account == null) return 'Inicio de sesión cancelado';

      final auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null) return 'No se obtuvo el token de Google';

      final res = await ApiService.googleLogin(idToken);
      if (res['success'] == true) {
        await _saveSession(res['data']);
        return null;
      }
      return res['message'] ?? 'Error con Google';
    } catch (e) {
      return 'Error al conectar con Google';
    }
  }

  Future<void> logout() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await _clearSession();
    notifyListeners();
  }

  Future<void> _saveSession(Map<String, dynamic> data) async {
    _user = data['user'];
    _profile = data['profile'];
    _token = data['token'];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _token!);
    notifyListeners();
  }

  Future<void> _clearSession() async {
    _user = null;
    _profile = null;
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}
