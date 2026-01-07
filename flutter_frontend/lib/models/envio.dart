class Envio {
  final int idVenta;
  final String direccion;
  final String ciudad;
  final String estado;
  final String codigoPostal;
  final String metodoEnvio;
  final String? numeroGuia;

  Envio({
    required this.idVenta,
    required this.direccion,
    required this.ciudad,
    required this.estado,
    required this.codigoPostal,
    required this.metodoEnvio,
    this.numeroGuia,
  });

  Map<String, dynamic> toJson() {
    return {
      "id_venta": idVenta,
      "direccion": direccion,
      "ciudad": ciudad,
      "estado": estado,
      "codigo_postal": codigoPostal,
      "metodo_envio": metodoEnvio,
      "numero_guia": numeroGuia,
    };
  }
}
