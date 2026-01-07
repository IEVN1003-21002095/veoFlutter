import 'package:flutter/material.dart';
import '../models/item_checkout.dart';
import '../providers/cart_provider.dart';

class CheckoutProvider with ChangeNotifier {
  List<ItemCheckout> _items = [];
  int? _metodoPagoId;
  int? _clienteId;
  String? _notas;

  // Getters
  List<ItemCheckout> get items => _items;
  int? get metodoPagoId => _metodoPagoId;
  int? get clienteId => _clienteId;
  String? get notas => _notas;

  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.precioUnitario * item.cantidad);
  double get descuento =>
      _items.fold(0, (sum, item) => sum + item.descuentoUnitario);
  double get total => subtotal - descuento;

  // Setters
  void setMetodoPago(int id) {
    _metodoPagoId = id;
    notifyListeners();
  }

  void setCliente(int id) {
    _clienteId = id;
    notifyListeners();
  }

  void setNotas(String value) {
    _notas = value;
    notifyListeners();
  }

  void agregarItemDesdeCarrito(CartItem item) {
    // 🔹 Al pasar del carrito al checkout, convertimos correctamente
    _items.add(ItemCheckout(
      inventarioId: item.inventarioId, // ✅ usa el ID real del inventario
      cantidad: item.cantidad,
      precioUnitario: item.product.precio,
      descuentoUnitario: 0,
    ));
    notifyListeners();
  }

  void limpiarCheckout() {
    _items.clear();
    _metodoPagoId = null;
    _clienteId = null;
    _notas = null;
    notifyListeners();
  }

  // 🔹 Construir el JSON completo con los IDs correctos
  Map<String, dynamic> construirPayload(
      int usuarioId, String metodoPago) {
    return {
      "usuario_id": usuarioId,
      "metodo_pago": metodoPago,
      "subtotal": subtotal,
      "descuento": descuento,
      "total": total,
      "notas": _notas ?? "",
      "items": _items.map((e) => e.toJson()).toList(),
      "direccion": {
        "nombre_destinatario": "Por Definir",
        "calle": "Por Definir",
        "numero_ext": "S/N",
        "numero_int": null,
        "colonia": "Centro",
        "codigo_postal": "00000",
        "ciudad": "CDMX",
        "estado": "MX",
        "telefono": "0000000000",
      }
    };
  }
}
