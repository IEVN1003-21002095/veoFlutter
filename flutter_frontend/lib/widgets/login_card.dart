import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tu_app/providers/auth_provider.dart';
import 'register_card.dart';

typedef OnLoginSuccess = void Function(Map<String, dynamic> usuario);

class LoginCard extends StatefulWidget {
  final OnLoginSuccess onLoginSuccess;
  const LoginCard({Key? key, required this.onLoginSuccess}) : super(key: key);

  @override
  State<LoginCard> createState() => _LoginCardState();
}

class _LoginCardState extends State<LoginCard> {
  final _formKey = GlobalKey<FormState>();
  String email = '', password = '';
  bool isLoading = false;
  String? errorMessage;

  bool _isValidEmail(String input) {
    // Allow longer TLDs (e.g. .local) and general valid email forms.
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(input);
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final auth = context.read<AuthProvider>();
    try {
      await auth.login(email: email, password: password);
      final usuario = auth.user!;
      widget.onLoginSuccess(usuario);
      // Cerrar diálogo primero
      Navigator.of(context).pop();

      // Mostrar notificación
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('¡Bienvenido de nuevo, ${usuario['nombre']}!')),
      );

      // Redirigir según rol
      final rol = usuario['rol'] as String? ?? '';
      if (rol.toLowerCase() == 'administrador') {
        // Ir al dashboard admin
        try {
          Navigator.of(context).pushNamed('/admin');
        } catch (_) {}
      } else {
        // Usuario cliente: ir a mis pedidos
        try {
          Navigator.of(context).pushNamed('/customer/orders');
        } catch (_) {}
      }
    } catch (e) {
      setState(() {
        errorMessage = e is CustomAuthException
            ? e.message
            : 'Error al iniciar sesión';
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _switchToRegister() {
    Navigator.of(context).pop();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: RegisterCard(onRegisterSuccess: widget.onLoginSuccess),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Card(
          elevation: 12,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hola, ¡Bienvenido de nuevo!',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Estamos muy felices de verte otra vez.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Email
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) => v != null && _isValidEmail(v.trim())
                        ? null
                        : 'Email inválido',
                    onSaved: (v) => email = v!.trim(),
                  ),
                  const SizedBox(height: 16),

                  // Password
                  TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Contraseña',
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                    validator: (v) =>
                        v != null && v.length >= 6 ? null : 'Mínimo 6 caracteres',
                    onSaved: (v) => password = v!.trim(),
                  ),
                  const SizedBox(height: 16),

                  if (errorMessage != null)
                    Text(errorMessage!, style: const TextStyle(color: Colors.red)),

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A2342),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isLoading ? null : _login,
                      child: isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2)
                          : const Text('Iniciar sesión'),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Center(
                    child: TextButton(
                      onPressed: _switchToRegister,
                      child: const Text(
                        '¿No tienes cuenta? Regístrate aquí',
                        style: TextStyle(color: Color(0xFF0A2342)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
