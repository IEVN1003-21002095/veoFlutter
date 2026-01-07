import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;

class CheckoutService {
  // Detecta URL según plataforma
  static String get baseUrl {
    if (kIsWeb) {
      return "http://127.0.0.1:5000/api"; // Web
    } else if (Platform.isAndroid) {
      return "http://10.0.2.2:5000/api"; // Android Emulator
    } else if (Platform.isIOS) {
      return "http://127.0.0.1:5000/api"; // iOS
    } else {
      return "http://192.168.1.75:5000/api"; // LAN (ajusta tu IP local)
    }
  }

  // ────────────────────────────────────────────────
  /// Obtener métodos de pago disponibles
  static Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    try {
      final url = Uri.parse("$baseUrl/metodos-pago");
      final response = await http.get(url);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["ok"] == true) {
        return List<Map<String, dynamic>>.from(data["data"]);
      } else {
        throw Exception(data["msg"] ?? "Error al obtener métodos de pago");
      }
    } catch (e) {
      throw Exception("Fallo en getPaymentMethods: $e");
    }
  }

  // ────────────────────────────────────────────────
  /// Obtener opciones de envío
  static Future<List<Map<String, dynamic>>> getShippingOptions(String codigoPostal) async {
    try {
      final url = Uri.parse("$baseUrl/opciones-envio?cp=$codigoPostal");
      final response = await http.get(url);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["ok"] == true) {
        return List<Map<String, dynamic>>.from(data["data"]);
      } else {
        throw Exception(data["msg"] ?? "Error al obtener opciones de envío");
      }
    } catch (e) {
      throw Exception("Fallo en getShippingOptions: $e");
    }
  }

  // ────────────────────────────────────────────────
  /// Calcular totales
  static Future<Map<String, dynamic>> calculateTotals({
    required List<Map<String, dynamic>> items,
    String? tipoEnvio,
    String? cupon,
  }) async {
    try {
      final url = Uri.parse("$baseUrl/calcular-totales");

      final payload = {
        "items": items,
        if (tipoEnvio != null) "tipoEnvio": tipoEnvio,
        if (cupon != null && cupon.trim().isNotEmpty) "cupon": cupon,
      };

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["ok"] == true) {
        return data["totales"];
      } else {
        throw Exception(data["msg"] ?? "Error al calcular totales");
      }
    } catch (e) {
      throw Exception("Fallo en calculateTotals: $e");
    }
  }

  // ────────────────────────────────────────────────
  /// Confirmar pedido completo (checkout)
  static Future<Map<String, dynamic>> confirmOrder(
      Map<String, dynamic> payload) async {
    try {
      final url = Uri.parse("$baseUrl/checkout");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          "ok": true,
          "msg": data["msg"] ?? "Compra registrada correctamente",
          "venta_id": data["venta_id"],
          "direccion_id": data["direccion_id"]
        };
      } else {
        return {
          "ok": false,
          "msg": data["msg"] ?? "Error al confirmar pedido",
          "status": response.statusCode,
        };
      }
    } catch (e) {
      return {
        "ok": false,
        "msg": "Fallo en confirmOrder: $e",
      };
    }
  }

  static Future<List<Map<String, dynamic>>> getUserAddresses(int clienteId) async {
  try {
    final url = Uri.parse("$baseUrl/checkout/direcciones/$clienteId");
    final response = await http.get(url);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data["ok"] == true) {
      return List<Map<String, dynamic>>.from(data["direcciones"]);
    } else {
      throw Exception(data["msg"] ?? "Error al obtener direcciones");
    }
  } catch (e) {
    throw Exception("Fallo en getUserAddresses: $e");
  }
}
}
