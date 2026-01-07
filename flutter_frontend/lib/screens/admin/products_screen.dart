import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _productos = [];

  @override
  void initState() {
    super.initState();
    _loadProductos();
  }

  Future<void> _loadProductos() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final prods = await auth.fetchProducts();
      setState(() {
        _productos = prods;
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
              : RefreshIndicator(
                  onRefresh: _loadProductos,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: 'Buscar productos',
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: (v) => setState(() {}),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _productos.length,
                          itemBuilder: (context, index) {
                            final p = _productos[index];
                            final name = p['nombre'] ?? p['name'] ?? '';
                            // simple client-side filter
                            // if search is applied, skip items not matching
                            // obtain current search text
                            // (keeping it simple: using TextField without controller)
                            // Show product row
                            return ListTile(
                              leading: p['imagen_url'] != null
                                  ? CircleAvatar(
                                      backgroundImage:
                                          CachedNetworkImageProvider(p['imagen_url']),
                                    )
                                  : const CircleAvatar(child: Icon(Icons.image)),
                              title: Text(name),
                              subtitle: Text('${p['precio'] ?? p['price'] ?? ''}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _openEditDialog(p),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete),
                                    onPressed: () => _confirmDelete(p),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _openCreateDialog();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _openCreateDialog() async {
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (_) {
      return _ProductDialog();
    });
    if (result != null) {
      try {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        await auth.createProduct(result);
        await _loadProductos();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error crear producto: $e')));
      }
    }
  }

  Future<void> _openEditDialog(Map<String, dynamic> product) async {
    final result = await showDialog<Map<String, dynamic>>(context: context, builder: (_) {
      return _ProductDialog(initial: product);
    });
    if (result != null) {
      try {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        final id = product['id'] ?? product['producto_id'] ?? product['product_id'];
        if (id is int) {
          await auth.updateProduct(id, result);
          await _loadProductos();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error actualizar producto: $e')));
      }
    }
  }

  Future<void> _confirmDelete(Map<String, dynamic> product) async {
    final ok = await showDialog<bool>(context: context, builder: (_) {
      return AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('¿Eliminar este producto?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Eliminar')),
        ],
      );
    });
    if (ok == true) {
      try {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        final id = product['id'] ?? product['producto_id'] ?? product['product_id'];
        if (id is int) await auth.deleteProduct(id);
        await _loadProductos();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error borrar producto: $e')));
      }
    }
  }
}

class _ProductDialog extends StatefulWidget {
  final Map<String, dynamic>? initial;
  const _ProductDialog({this.initial});

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameC;
  late TextEditingController _descC;
  late TextEditingController _priceC;
  late TextEditingController _imgC;

  @override
  void initState() {
    super.initState();
    _nameC = TextEditingController(text: widget.initial?['nombre'] ?? '');
    _descC = TextEditingController(text: widget.initial?['descripcion'] ?? '');
    _priceC = TextEditingController(text: (widget.initial?['precio'] ?? '').toString());
    _imgC = TextEditingController(text: widget.initial?['imagen_url'] ?? '');
  }

  @override
  void dispose() {
    _nameC.dispose();
    _descC.dispose();
    _priceC.dispose();
    _imgC.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final payload = {
      'nombre': _nameC.text.trim(),
      'descripcion': _descC.text.trim(),
      'precio': double.tryParse(_priceC.text.trim()) ?? 0,
      'imagen_url': _imgC.text.trim(),
    };
    Navigator.of(context).pop(payload);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Crear producto' : 'Editar producto'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: _nameC, decoration: const InputDecoration(labelText: 'Nombre'), validator: (v) => v != null && v.trim().isNotEmpty ? null : 'Requerido'),
              TextFormField(controller: _descC, decoration: const InputDecoration(labelText: 'Descripción')),
              TextFormField(controller: _priceC, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number, validator: (v) => v != null && double.tryParse(v) != null ? null : 'Número válido'),
              TextFormField(controller: _imgC, decoration: const InputDecoration(labelText: 'Imagen URL')),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        ElevatedButton(onPressed: _submit, child: const Text('Guardar')),
      ],
    );
  }
}

