import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tu_app/providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  String nombre = '';
  String email = '';
  String password = '';
  bool acepta = true;
  bool isLoading = false;
  String? errorMessage;

  void _setLoading(bool v) => setState(() => isLoading = v);

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    _setLoading(true);
    setState(() => errorMessage = null);
    final auth = context.read<AuthProvider>();
    try {
      await auth.register(
        nombre: nombre,
        email: email,
        password: password,
        aceptaTerminos: acepta,
        aceptaPrivacidad: acepta,
      );
      Navigator.of(context).pushReplacementNamed('/');
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      _setLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Nombre'),
                      validator: (v) => v != null && v.trim().isNotEmpty ? null : 'Nombre requerido',
                      onSaved: (v) => nombre = v!.trim(),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Correo'),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => v != null && v.contains('@') ? null : 'Email inválido',
                      onSaved: (v) => email = v!.trim(),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Contraseña'),
                      obscureText: true,
                      validator: (v) => v != null && v.length >= 6 ? null : 'Mínimo 6 caracteres',
                      onSaved: (v) => password = v!.trim(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Checkbox(value: acepta, onChanged: (v) => setState(() => acepta = v ?? true)),
                        const Expanded(child: Text('Acepto términos y privacidad')),
                      ],
                    ),
                    if (errorMessage != null) Text(errorMessage!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submit,
                        child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Registrarme'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
