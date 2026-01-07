import 'package:flutter/material.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Placeholder: aquí conectaremos con /api/admin/usuarios
    return Scaffold(
      body: const Center(
        child: Text('Listado de usuarios (placeholder)'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Acción para crear usuario o abrir formulario
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
