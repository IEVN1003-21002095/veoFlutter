import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// 🔹 Excepción personalizada para errores de autenticación
class CustomAuthException implements Exception {
  final String message;
  CustomAuthException(this.message);
  @override
  String toString() => message;
}

/// 🔹 Configuración de la API (usa IP local o dominio de producción)
class Config {
  static const String baseApi =
      String.fromEnvironment('API_URL', defaultValue: 'http://127.0.0.1:5000/api');
  // Legacy name used by other methods as auth base
  static const String baseUrl = '$baseApi/auth';
}

class AuthProvider with ChangeNotifier {
  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _user;
  bool _isLoading = false;

  bool get isLoading => _isLoading;
  Map<String, dynamic>? get user => _user;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _loadTokens();
  }

  /// 🔹 Carga tokens guardados localmente
  Future<void> _loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('access_token');
    _refreshToken = prefs.getString('refresh_token');

    if (_accessToken != null) {
      await fetchUserProfile();
    }

    notifyListeners();
  }

  /// 🔹 Guarda los tokens localmente
  Future<void> _saveTokens() async {
    final prefs = await SharedPreferences.getInstance();
    if (_accessToken != null) await prefs.setString('access_token', _accessToken!);
    if (_refreshToken != null) await prefs.setString('refresh_token', _refreshToken!);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// 🔹 Petición HTTP genérica con manejo de refresh
  Future<Map<String, dynamic>> _request(String endpoint, Map<String, dynamic> body,
      {bool useRefresh = false}) async {
    final uri = Uri.parse('${Config.baseUrl}/$endpoint');
    final headers = {
      'Content-Type': 'application/json',
      if (_accessToken != null && !useRefresh)
        'Authorization': 'Bearer $_accessToken',
      if (_refreshToken != null && useRefresh)
        'Authorization': 'Bearer $_refreshToken',
    };

    final response = await http.post(uri, headers: headers, body: jsonEncode(body));

    // Si el token expiró, refrescar y reintentar
    if (response.statusCode == 401 && !useRefresh && _refreshToken != null) {
      await _refreshAccessToken();
      return _request(endpoint, body);
    }

    final data = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data as Map<String, dynamic>;
    }

    final msg = data['error'] as String? ?? 'Error desconocido';
    throw CustomAuthException(msg);
  }

  /// 🔹 Refresca el token de acceso
  Future<void> _refreshAccessToken() async {
    final data = await _request('refresh', {}, useRefresh: true);
    _accessToken = data['access_token'] as String?;
    await _saveTokens();
  }

  /// Helper: headers for generic API calls
  Map<String, String> _apiHeaders({bool useRefresh = false}) {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (!useRefresh && _accessToken != null) headers['Authorization'] = 'Bearer $_accessToken';
    if (useRefresh && _refreshToken != null) headers['Authorization'] = 'Bearer $_refreshToken';
    return headers;
  }

  /// Obtener lista de productos
  Future<List<Map<String, dynamic>>> fetchProducts() async {
    final data = await _get('${Config.baseApi}/productos');
    if (data is List) return List<Map<String, dynamic>>.from(data);
    if (data is Map && data.containsKey('productos')) {
      return List<Map<String, dynamic>>.from(data['productos']);
    }
    return [];
  }

  /// Obtener pedidos/ventas del usuario actual
  Future<List<Map<String, dynamic>>> fetchMisPedidos(int idUsuario) async {
    final data = await _get('${Config.baseApi}/checkout/mis-pedidos/$idUsuario');
    if (data is Map && data['ok'] == true && data.containsKey('pedidos')) {
      return List<Map<String, dynamic>>.from(data['pedidos']);
    }
    return [];
  }

  /// Obtener ventas (admin)
  Future<List<Map<String, dynamic>>> fetchAdminVentas() async {
    final data = await _get('${Config.baseApi}/admin/ventas');
    if (data is Map && data['ok'] == true && data.containsKey('ventas')) {
      return List<Map<String, dynamic>>.from(data['ventas']);
    }
    return [];
  }

  /// Generic GET helper that supports auto-refresh on 401 and returns decoded JSON
  Future<dynamic> _get(String url) async {
    Uri uri = Uri.parse(url);
    final headers = _apiHeaders();
    var response = await http.get(uri, headers: headers);
    if (response.statusCode == 401 && _refreshToken != null) {
      // Try refresh and retry once
      await _refreshAccessToken();
      final headers2 = _apiHeaders();
      response = await http.get(uri, headers: headers2);
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    throw CustomAuthException('HTTP ${response.statusCode}: ${response.body}');
  }

  /// Create product (admin)
  Future<Map<String, dynamic>> createProduct(Map<String, dynamic> payload) async {
    final uri = Uri.parse('${Config.baseApi}/admin/productos');
    final response = await http.post(uri, headers: _apiHeaders(), body: jsonEncode(payload));
    if (response.statusCode == 401 && _refreshToken != null) {
      await _refreshAccessToken();
      final r2 = await http.post(uri, headers: _apiHeaders(), body: jsonEncode(payload));
      if (r2.statusCode >= 200 && r2.statusCode < 300) return jsonDecode(r2.body);
      throw CustomAuthException('Error crear producto: ${r2.statusCode}');
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    throw CustomAuthException('Error crear producto: ${response.statusCode}');
  }

  /// Update product (admin)
  Future<Map<String, dynamic>> updateProduct(int id, Map<String, dynamic> payload) async {
    final uri = Uri.parse('${Config.baseApi}/admin/productos/$id');
    final response = await http.put(uri, headers: _apiHeaders(), body: jsonEncode(payload));
    if (response.statusCode == 401 && _refreshToken != null) {
      await _refreshAccessToken();
      final r2 = await http.put(uri, headers: _apiHeaders(), body: jsonEncode(payload));
      if (r2.statusCode >= 200 && r2.statusCode < 300) return jsonDecode(r2.body);
      throw CustomAuthException('Error actualizar producto: ${r2.statusCode}');
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return jsonDecode(response.body);
    throw CustomAuthException('Error actualizar producto: ${response.statusCode}');
  }

  /// Delete product (admin)
  Future<void> deleteProduct(int id) async {
    final uri = Uri.parse('${Config.baseApi}/admin/productos/$id');
    final response = await http.delete(uri, headers: _apiHeaders());
    if (response.statusCode == 401 && _refreshToken != null) {
      await _refreshAccessToken();
      final r2 = await http.delete(uri, headers: _apiHeaders());
      if (r2.statusCode >= 200 && r2.statusCode < 300) return;
      throw CustomAuthException('Error borrar producto: ${r2.statusCode}');
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw CustomAuthException('Error borrar producto: ${response.statusCode}');
  }

  /// 🔹 Login de usuario
  Future<void> login({required String email, required String password}) async {
    _setLoading(true);
    try {
      final resp = await _request('login', {
        'email': email,
        'password': password,
      });
      _accessToken = resp['access_token'] as String?;
      _refreshToken = resp['refresh_token'] as String?;
      _user = resp['usuario'] as Map<String, dynamic>?;
      await _saveTokens();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// 🔹 Registro
  Future<void> register({
    required String nombre,
    required String email,
    required String password,
    required bool aceptaTerminos,
    required bool aceptaPrivacidad,
  }) async {
    _setLoading(true);
    try {
      final resp = await _request('register', {
        'nombre': nombre,
        'email': email,
        'password': password,
        'acepta_terminos': aceptaTerminos,
        'acepta_privacidad': aceptaPrivacidad,
      });
      _accessToken = resp['access_token'] as String?;
      _refreshToken = resp['refresh_token'] as String?;
      _user = resp['usuario'] as Map<String, dynamic>?;
      await _saveTokens();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// 🔹 Obtener perfil del usuario actual
  Future<void> fetchUserProfile() async {
    try {
      final uri = Uri.parse('${Config.baseUrl}/me');
      final response = await http.get(uri, headers: {
        'Content-Type': 'application/json',
        if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
      });

      if (response.statusCode == 200) {
        _user = jsonDecode(response.body) as Map<String, dynamic>?;
      } else {
        _user = null;
      }
    } catch (_) {
      _user = null;
    }
    notifyListeners();
  }

  /// 🔹 Cerrar sesión (limpieza total)
  Future<void> logout() async {
    _accessToken = null;
    _refreshToken = null;
    _user = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }

  /// ✅ Método adicional para limpiar solo usuario (sin borrar prefs)
  void clearUser() {
    _user = null;
    notifyListeners();
  }
}
      