import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';

class AuthService {
  static const String baseUrl = 'http://127.0.0.1:5000/api/auth';

  // 🔹 LOGIN
  static Future<Map<String, dynamic>> login(String correo, String contrasena) async {
    final url = Uri.parse('$baseUrl/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo, 'contrasena': contrasena}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('usuario', jsonEncode(data['usuario']));
      await prefs.setString('access_token', data['access_token']);
      await prefs.setString('refresh_token', data['refresh_token']);
      return {'success': true, 'data': data['usuario']};
    } else {
      return {'success': false, 'error': data['error'] ?? 'Error desconocido'};
    }
  }

  // 🔹 REGISTRO (manda código de verificación al correo)
  static Future<Map<String, dynamic>> register({
    required String nombre,
    required String correo,
    required String contrasena,
    String? celular,
  }) async {
    final url = Uri.parse('$baseUrl/register');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nombre': nombre,
        'correo': correo,
        'celular': celular,
        'contrasena': contrasena,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 201) {
      return {'success': true, 'message': 'Código enviado a tu correo'};
    } else {
      return {'success': false, 'error': data['error'] ?? 'Error al registrar'};
    }
  }

  // 🔹 VERIFICAR CÓDIGO
  static Future<Map<String, dynamic>> verifyCode(String correo, String codigo) async {
    final url = Uri.parse('$baseUrl/verify');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo, 'codigo': codigo}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return {'success': true, 'message': 'Correo verificado'};
    } else {
      return {'success': false, 'error': data['error'] ?? 'Código inválido'};
    }
  }

  // 🔹 LOGOUT
  static Future<void> logout({
    required CartProvider cartProvider,
    required AuthProvider userProvider,
  }) async {
    try {
      cartProvider.clear();
      userProvider.logout();
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('✅ Sesión cerrada completamente.');
    } catch (e) {
      print('⚠️ Error al cerrar sesión: $e');
    }
  }
}
