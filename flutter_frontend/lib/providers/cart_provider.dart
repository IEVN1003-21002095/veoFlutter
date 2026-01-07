import 'package:flutter/material.dart';
import '../models/product.dart';

class CartItem {
  final int inventarioId;
  final Product product;
  final String talla;
  final Color color;
  final int cantidad;
  final int imageId;
  final int colorId; // ✅ ahora obligatorio (no nullable)

  CartItem({
    required this.inventarioId,
    required this.product,
    required this.talla,
    required this.color,
    required this.cantidad,
    required this.imageId,
    required this.colorId,
  });
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  double get total => _items.fold(
      0, (sum, item) => sum + item.product.precio * item.cantidad);

  /// ✅ Agregar producto al carrito
  void addCustomItem(
    Product product,
    String talla,
    Color color,
    int cantidad,
    int imageId,
    int inventarioId,
    int colorId, // 👈 nuevo parámetro
  )
   {
    final existingIndex = _items.indexWhere((item) =>
        item.product.id == product.id &&
        item.talla == talla &&
        item.colorId == colorId);

    if (existingIndex != -1) {
      // ✅ Si ya existe, solo incrementamos cantidad
      _items[existingIndex] = CartItem(
        inventarioId: inventarioId,
        product: product,
        talla: talla,
        color: color,
        cantidad: _items[existingIndex].cantidad + cantidad,
        imageId: _items[existingIndex].imageId,
        colorId: colorId,
      );
    } else {
      // ✅ Si no existe, se agrega nuevo
      _items.add(CartItem(
        inventarioId: inventarioId,
        product: product,
        talla: talla,
        color: color,
        cantidad: cantidad,
        imageId: imageId,
        colorId: colorId,
      ));
    }

    notifyListeners();
  }

  /// ✅ Actualizar cantidad de un producto
  void updateCantidad(int index, int nuevaCantidad) {
    if (nuevaCantidad < 1) return;

    _items[index] = CartItem(
      inventarioId: _items[index].inventarioId,
      product: _items[index].product,
      talla: _items[index].talla,
      color: _items[index].color,
      cantidad: nuevaCantidad,
      imageId: _items[index].imageId,
      colorId: _items[index].colorId,
    );

    notifyListeners();
  }

  /// ✅ Eliminar producto del carrito
  void removeItem(Product product, String talla, int colorId) {
    _items.removeWhere((item) =>
        item.product.id == product.id &&
        item.talla == talla &&
        item.colorId == colorId);
    notifyListeners();
  }

  /// ✅ Vaciar carrito
  void clear() {
    _items.clear();
    notifyListeners();
  }
}
