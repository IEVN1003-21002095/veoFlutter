import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class AdminVentasScreen extends StatefulWidget {
  const AdminVentasScreen({super.key});

  @override
  State<AdminVentasScreen> createState() => _AdminVentasScreenState();
}

class _AdminVentasScreenState extends State<AdminVentasScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _ventas = [];

  @override
  void initState() {
    super.initState();
    _loadVentas();
  }

  Future<void> _loadVentas() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final ventas = await auth.fetchAdminVentas();
      setState(() {
        _ventas = ventas;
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
              : ListView.builder(
                  itemCount: _ventas.length,
                  itemBuilder: (context, index) {
                    final v = _ventas[index];
                    final cliente = v['cliente'] as Map<String, dynamic>?;
                    return ListTile(
                      title: Text('Venta #${v['id'] ?? v['venta_id'] ?? ''} - ${v['estado'] ?? ''}'),
                      subtitle: Text('Total: ${v['total'] ?? ''} - Cliente: ${cliente?['nombre'] ?? cliente?['correo'] ?? ''}'),
                      trailing: Text(v['fecha'] ?? ''),
                    );
                  },
                ),
    );
  }
}
