class ItemCheckout {
  final int inventarioId;
  final int cantidad;
  final double precioUnitario;
  final double descuentoUnitario;

  ItemCheckout({
    required this.inventarioId,
    required this.cantidad,
    required this.precioUnitario,
    required this.descuentoUnitario,
  });

  Map<String, dynamic> toJson() => {
        "inventario_id": inventarioId,
        "cantidad": cantidad,
        "precio_unitario": precioUnitario,
        "descuento_unitario": descuentoUnitario,
      };
}
