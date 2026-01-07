import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tu_app/providers/auth_provider.dart';
import 'package:tu_app/services/api_service.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({Key? key}) : super(key: key);

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _loading = true;
  List<Map<String, dynamic>> _orders = [];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  /// 🔹 Detecta cambios en el usuario (inicio/cierre de sesión)
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.user == null && _orders.isNotEmpty) {
      // 🔸 Si se cerró sesión, limpiamos los pedidos
      setState(() {
        _orders.clear();
        _loading = false;
      });
    } else if (authProvider.user != null && _orders.isEmpty && !_loading) {
      // 🔸 Si se inicia sesión nuevamente, recargamos los pedidos
      _fetchOrders();
    }
  }

  Future<void> _fetchOrders() async {
    try {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      if (user == null) {
        setState(() {
          _orders.clear();
          _loading = false;
        });
        return;
      }

      final userId = user["usuario_id"] ?? user["id"];
      if (userId == null) return;

      setState(() => _loading = true);
      final orders = await ApiService.fetchUserOrders(userId);
      setState(() => _orders = orders);
    } catch (e) {
      debugPrint("❌ Error al obtener pedidos: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al obtener pedidos")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  Color _getStatusColor(String estado) {
    switch (estado.toLowerCase()) {
      case "pendiente":
        return Colors.orange;
      case "en tránsito":
      case "en envio":
        return Colors.blueAccent;
      case "entregado":
        return Colors.green;
      case "cancelado":
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            "Debes iniciar sesión para ver tus pedidos.",
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      // AppBar provided by AppShell
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _orders.isEmpty
              ? const Center(
                  child: Text(
                    "No tienes pedidos registrados.",
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchOrders,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      final order = _orders[index];
                      final envio = order["envio"] ?? {};
                      final estado = envio["estado_envio"] ?? "Desconocido";
                      final total = _parseDouble(order["total"]);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ExpansionTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(estado),
                            child: const Icon(Icons.local_shipping,
                                color: Colors.white),
                          ),
                          title: Text(
                            "Pedido #${order["venta_id"] ?? '-'} - \$${total.toStringAsFixed(2)}",
                          ),
                          subtitle: Text(
                            "Estado: $estado",
                            style: TextStyle(
                              color: _getStatusColor(estado),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "📦 Productos:",
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  const SizedBox(height: 10),

                                  // ✅ Mostrar todos los productos
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: List.generate(
                                        (order["detalle"] ?? []).length, (i) {
                                      final prod = order["detalle"][i];
                                      final precio =
                                          _parseDouble(prod["precio_unitario"]);
                                      final imagenUrl = prod["imagen_url"];

                                      return Container(
                                        width: 120,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color: Colors.grey[100],
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.grey.withOpacity(0.3),
                                              blurRadius: 3,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                      top: Radius.circular(10)),
                                              child: imagenUrl != null
                                                  ? Image.network(
                                                      "http://127.0.0.1:5000$imagenUrl",
                                                      height: 90,
                                                      width: double.infinity,
                                                      fit: BoxFit.cover,
                                                      errorBuilder:
                                                          (_, __, ___) =>
                                                              const Icon(Icons
                                                                  .image_not_supported),
                                                    )
                                                  : Container(
                                                      height: 90,
                                                      color: Colors.grey[300],
                                                      child: const Icon(
                                                          Icons.image,
                                                          size: 40),
                                                    ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(6),
                                              child: Column(
                                                children: [
                                                  Text(
                                                    prod["nombre"] ??
                                                        "Producto",
                                                    textAlign: TextAlign.center,
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 13),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    "x${prod["cantidad"]} • \$${precio.toStringAsFixed(2)}",
                                                    style: const TextStyle(
                                                        fontSize: 12,
                                                        color: Colors.black54),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ),

                                  const Divider(height: 24),
                                  const Text("🚚 Envío:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  Text(
                                      "Empresa: ${envio["empresa_envio"] ?? 'N/A'}"),
                                  Text(
                                      "Guía: ${envio["numero_guia"] ?? 'Sin asignar'}"),
                                  Text(
                                      "Fecha envío: ${envio["fecha_envio"] ?? '-'}"),
                                  Text(
                                      "Fecha entrega: ${envio["fecha_entrega"] ?? '-'}"),

                                  const Divider(height: 24),
                                  const Text("📍 Dirección:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  Text(
                                    "${order["direccion"]["calle"]}, ${order["direccion"]["colonia"]}, "
                                    "${order["direccion"]["ciudad"]}, ${order["direccion"]["estado"]} "
                                    "CP ${order["direccion"]["codigo_postal"]}",
                                  ),
                                  const Divider(height: 24),
                                  Text(
                                    "Fecha de pedido: ${order["fecha"] ?? '-'}",
                                    style: const TextStyle(
                                        fontStyle: FontStyle.italic),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
