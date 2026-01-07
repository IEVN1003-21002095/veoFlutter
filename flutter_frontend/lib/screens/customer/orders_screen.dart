import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _pedidos = [];

  @override
  void initState() {
    super.initState();
    _loadPedidos();
  }

  Future<void> _loadPedidos() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final user = auth.user;
      if (user == null || user['id'] == null) {
        setState(() {
          _pedidos = [];
        });
        return;
      }
      final id = user['id'] as int;
      final pedidos = await auth.fetchMisPedidos(id);
      setState(() {
        _pedidos = pedidos;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Error: $_error'))
              : _pedidos.isEmpty
                  ? const Center(child: Text('No hay pedidos aún'))
                  : ListView.builder(
                      itemCount: _pedidos.length,
                      itemBuilder: (context, index) {
                        final p = _pedidos[index];
                        return ListTile(
                          title: Text('Pedido #${p['venta_id'] ?? p['ventaId'] ?? ''}'),
                          subtitle: Text('Total: ${p['total'] ?? ''} - Estado: ${p['estado_envio'] ?? ''}'),
                          trailing: Text(p['fecha'] ?? ''),
                        );
                      },
                    ),
    );
  }
}
