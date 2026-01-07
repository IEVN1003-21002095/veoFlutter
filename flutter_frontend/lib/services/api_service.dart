import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return "http://127.0.0.1:5000/api"; // Web / navegador
    } else if (Platform.isAndroid) {
      return "http://10.0.2.2:5000/api"; // Emulador Android
    } else if (Platform.isIOS) {
      return "http://127.0.0.1:5000/api"; // iOS Simulator
    } else {
      return "http://192.168.1.75:5000/api"; // Dispositivo físico / LAN local
    }
  }

  // 🛍️ Productos
  static Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse('$baseUrl/productos'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Error al cargar productos: ${response.statusCode}');
    }
  }

  static String getImageUrl(dynamic imageId) {
    if (imageId.toString().startsWith('/')) {
      return '$baseUrl$imageId';
    }
    return '$baseUrl/productos/imagen/$imageId';
  }

  static Future<List<String>> fetchImagesByProductAndColor(
      int productId, int colorId) async {
    final uri = Uri.parse(
      '$baseUrl/productos/imagenes?producto_id=$productId&color_id=$colorId',
    );
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      return List<String>.from(jsonDecode(response.body));
    } else {
      return [];
    }
  }

  // 🎨 Colores
  static Future<int?> getColorIdFromHex(String hex) async {
    final uri = Uri.parse('$baseUrl/colores/id?hex=$hex');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['color_id'];
    }
    return null;
  }

  // 📦 Inventario
  static Future<Map<String, dynamic>> fetchInventarioId({
    required int productoId,
    required String colorHex,
    required String talla,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/checkout/inventario-id');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "producto_id": productoId,
          "color_hex": colorHex,
          "talla": talla,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "inventario_id": data["inventario_id"],
          "color_id": data["color_id"],
        };
      } else {
        throw Exception('Error al obtener inventario: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception("Error de conexión al obtener inventario: $e");
    }
  }

  // 🚚 Envíos - Crear nuevo envío
  static Future<Map<String, dynamic>> createShipment({
    required int ventaId,
    required int direccionEnvioId,
    required String empresaEnvio,
    required String estadoEnvio,
    String? numeroGuia,
    String? guiaEnvio,
    String? fechaEnvio,
    String? fechaEntrega,
    String? notas,
  }) async {
    final url = Uri.parse('$baseUrl/envios/crear');
    final body = {
      "venta_id": ventaId,
      "direccion_envio_id": direccionEnvioId,
      "empresa_envio": empresaEnvio,
      "estado_envio": estadoEnvio,
      "numero_guia": numeroGuia,
      "guia_envio": guiaEnvio,
      "fecha_envio": fechaEnvio,
      "fecha_entrega": fechaEntrega,
      "notas": notas,
    };

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    return jsonDecode(response.body);
  }

  // 🔐 Autenticación
  static Future<Map<String, dynamic>> registerUser({
    required String nombre,
    String? email,
    String? telefono,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "nombre": nombre,
        "email": email,
        "telefono": telefono,
        "password": password,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );
    return jsonDecode(response.body);
  }

  // 📋 Pedidos (Pedidos + Envío + Detalle)
  static Future<List<Map<String, dynamic>>> fetchUserOrders(int userId) async {
    try {
      final url = Uri.parse('$baseUrl/pedidos/usuario/$userId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data["ok"] == true && data["data"] != null) {
          return List<Map<String, dynamic>>.from(data["data"]);
        } else {
          return [];
        }
      } else {
        throw Exception(
            'Error al obtener pedidos: ${response.statusCode} ${response.reasonPhrase}');
      }
    } catch (e) {
      throw Exception("Error de conexión al obtener pedidos: $e");
    }
  }
}
