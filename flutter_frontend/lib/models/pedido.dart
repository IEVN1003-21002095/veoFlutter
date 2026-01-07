class Pedido {
  final int idPedido;
  final int idUsuario;
  final String estado;
  final List<dynamic> productos;

  Pedido({
    required this.idPedido,
    required this.idUsuario,
    required this.estado,
    required this.productos,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      idPedido: json['id_pedido'],
      idUsuario: json['id_usuario'],
      estado: json['estado'],
      productos: json['productos'] ?? [],
    );
  }
}
