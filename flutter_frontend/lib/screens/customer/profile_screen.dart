import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tu_app/providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: user == null
            ? const Center(child: Text('No autenticado'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Nombre: ${user['nombre'] ?? ''}'),
                  const SizedBox(height: 8),
                  Text('Correo: ${user['correo'] ?? ''}'),
                  const SizedBox(height: 8),
                  Text('Rol: ${user['rol'] ?? ''}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      await auth.logout();
                      Navigator.pushReplacementNamed(context, '/');
                    },
                    child: const Text('Cerrar sesión'),
                  )
                ],
              ),
      ),
    );
  }
}
