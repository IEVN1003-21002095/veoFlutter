import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tu_app/providers/auth_provider.dart';
import 'login_card.dart';
import '../services/auth_service.dart';

typedef OnRegisterSuccess = void Function(Map<String, dynamic> usuario);

class RegisterCard extends StatefulWidget {
  final OnRegisterSuccess onRegisterSuccess;
  const RegisterCard({Key? key, required this.onRegisterSuccess}) : super(key: key);

  @override
  State<RegisterCard> createState() => _RegisterCardState();
}

class _RegisterCardState extends State<RegisterCard> {
  final _formKey = GlobalKey<FormState>();
  String email = '', username = '', password = '', phone = '';
  bool aceptaTerminos = false, isLoading = false;
  String? errorMessage;

  bool _isValidEmail(String input) {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(input);
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!aceptaTerminos) {
      setState(() => errorMessage = 'Debes aceptar los términos y privacidad');
      return;
    }

    _formKey.currentState!.save();
    setState(() => isLoading = true);

    final result = await AuthService.register(
      nombre: username,
      correo: email,
      contrasena: password,
      celular: phone,
    );

    setState(() => isLoading = false);

    if (result['success']) {
      _showVerificationDialog();
    } else {
      setState(() => errorMessage = result['error']);
    }
  }

  void _showVerificationDialog() {
    final codeController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Verificación de correo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Se envió un código a tu correo. Escríbelo para continuar.'),
            const SizedBox(height: 12),
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                labelText: 'Código de verificación',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final code = codeController.text.trim();
              final verify = await AuthService.verifyCode(email, code);

              if (verify['success']) {
                Navigator.pop(context); // Cerrar dialog
                Navigator.pop(context); // Cerrar registro
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Correo verificado, inicia sesión')),
                );
                showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: LoginCard(onLoginSuccess: widget.onRegisterSuccess),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(verify['error'])),
                );
              }
            },
            child: const Text('Verificar'),
          ),
        ],
      ),
    );
  }

  void _switchToLogin() {
    Navigator.of(context).pop();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: LoginCard(onLoginSuccess: widget.onRegisterSuccess),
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
                  Text('¡Bienvenido!', style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: Colors.black,
                  )),
                  const SizedBox(height: 24),

                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Correo electrónico', border: OutlineInputBorder()),
                    validator: (v) => v != null && _isValidEmail(v.trim()) ? null : 'Email inválido',
                    onSaved: (v) => email = v!.trim(),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Usuario', border: OutlineInputBorder()),
                    validator: (v) => v != null && v.trim().isNotEmpty ? null : 'Campo requerido',
                    onSaved: (v) => username = v!.trim(),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Contraseña', border: OutlineInputBorder()),
                    obscureText: true,
                    validator: (v) => v != null && v.length >= 8 ? null : 'Mínimo 8 caracteres',
                    onSaved: (v) => password = v!.trim(),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Número de teléfono', border: OutlineInputBorder()),
                    keyboardType: TextInputType.phone,
                    onSaved: (v) => phone = v!.trim(),
                  ),
                  const SizedBox(height: 12),

                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Acepto los Términos de uso y la Política de Privacidad de VËo.',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: aceptaTerminos,
                    onChanged: (v) => setState(() => aceptaTerminos = v ?? false),
                  ),

                  if (errorMessage != null)
                    Text(errorMessage!, style: const TextStyle(color: Colors.red)),

                  const SizedBox(height: 12),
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
                      onPressed: isLoading ? null : _register,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Crear cuenta'),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Center(
                    child: TextButton(
                      onPressed: _switchToLogin,
                      child: const Text('¿Ya tienes una cuenta? Inicia sesión aquí', style: TextStyle(color: Color(0xFF0A2342))),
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
