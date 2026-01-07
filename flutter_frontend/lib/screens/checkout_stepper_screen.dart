import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Asegúrate de que este import exista y contenga la info del usuario
import 'package:tu_app/providers/auth_provider.dart'; 
import 'package:tu_app/services/api_service.dart';
import '../providers/cart_provider.dart';
import '../services/checkout_service.dart';
import '../providers/checkout_provider.dart';

class CheckoutStepperScreen extends StatefulWidget {
  const CheckoutStepperScreen({super.key});

  @override
  State<CheckoutStepperScreen> createState() => _CheckoutStepperScreenState();
}

class _CheckoutStepperScreenState extends State<CheckoutStepperScreen> {
  // --- Variables de Estado y Keys ---
  bool aceptaTerminos = false;
  int currentStep = 0;

  final GlobalKey<FormState> formDatosKey = GlobalKey<FormState>();
  final GlobalKey<FormState> formPagoKey = GlobalKey<FormState>();

  // --- Controllers para Step 1: Datos personales / dirección (Corregidos/Añadidos) ---
  final TextEditingController nameController = TextEditingController();
  final TextEditingController lastnameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  
  // Nuevos controllers para los campos detallados en el payload
  final TextEditingController addressController = TextEditingController(); // Calle
  final TextEditingController numeroExtController = TextEditingController(); // Número exterior
  final TextEditingController numeroIntController = TextEditingController(); // Número interior (Opcional)
  final TextEditingController coloniaController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController estadoController = TextEditingController(); // Estado
  final TextEditingController referenciaController = TextEditingController(); // Referencia (Opcional)

  // --- Controllers para Step 2: Pago ---
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  String? metodoSeleccionado;

  @override
  void dispose() {
    nameController.dispose();
    lastnameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    numeroExtController.dispose();
    numeroIntController.dispose();
    coloniaController.dispose();
    postalCodeController.dispose();
    cityController.dispose();
    estadoController.dispose();
    referenciaController.dispose();
    cardNumberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

   return Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.1, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            key: ValueKey(currentStep),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: IndexedStack(
                    index: currentStep,
                    children: [
                      _buildStepOne(),
                      _buildStepTwo(cart),
                      _buildStepThree(cart),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
    }

  // --------------------------------------------------------------------------
  // ## Step 1: Datos Personales
  // --------------------------------------------------------------------------

  Widget _buildStepOne() {
    return SingleChildScrollView(
      child: Form(
        key: formDatosKey,
        child: Column(
          children: [
            _buildFormularioPersonal(),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: aceptaTerminos,
                  onChanged: (v) =>
                      setState(() => aceptaTerminos = v ?? false),
                ),
                const Expanded(child: Text('Acepto términos y condiciones')),
              ],
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () {
                  if (formDatosKey.currentState!.validate()) {
                    if (!aceptaTerminos) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text("Debes aceptar los términos y condiciones")),
                      );
                      return;
                    }
                    setState(() => currentStep++);
                  }
                },
                child: const Text('Continuar'),
              ),
            )
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // ## Step 2: Método de Pago
  // --------------------------------------------------------------------------

  Widget _buildStepTwo(CartProvider cart) {
    return SingleChildScrollView(
      child: Form(
        key: formPagoKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Método de pago',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            // Opción Tarjeta
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Radio<String>(
                value: "tarjeta",
                groupValue: metodoSeleccionado,
                onChanged: (v) => setState(() => metodoSeleccionado = v),
              ),
              title: const Text("Tarjeta (Crédito / Débito / STP)"),
              onTap: () => setState(() => metodoSeleccionado = "tarjeta"),
            ),
            // Opción PayPal
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Radio<String>(
                value: "paypal",
                groupValue: metodoSeleccionado,
                onChanged: (v) => setState(() => metodoSeleccionado = v),
              ),
              title: const Text("PayPal"),
              onTap: () => setState(() => metodoSeleccionado = "paypal"),
            ),

            if (metodoSeleccionado == "tarjeta") ...[
              TextFormField(
                controller: cardNumberController,
                decoration:
                    const InputDecoration(labelText: 'Número de tarjeta'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.isEmpty ? "Campo requerido" : null,
              ),
              TextFormField(
                controller: expiryController,
                decoration: const InputDecoration(
                    labelText: 'Fecha de expiración (MM/AA)'),
                keyboardType: TextInputType.text, // Mejor usar tipo texto para formato MM/AA
                validator: (v) =>
                    v == null || v.isEmpty ? "Campo requerido" : null,
              ),
              TextFormField(
                controller: cvvController,
                decoration: const InputDecoration(labelText: 'CVV'),
                obscureText: true,
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.isEmpty ? "Campo requerido" : null,
              ),
            ],
            
            const SizedBox(height: 24),

            _buildResumen(cart),
            
            const SizedBox(height: 24),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: () => setState(() => currentStep--),
                  child: const Text("Atrás"),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (metodoSeleccionado == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Selecciona un método de pago")),
                      );
                      return;
                    }
                    if (metodoSeleccionado == "tarjeta" &&
                        !formPagoKey.currentState!.validate()) {
                      return;
                    }
                    setState(() => currentStep++);
                  },
                  child: const Text("Continuar"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // ## Step 3: Confirmación y Envío
  // --------------------------------------------------------------------------

  Widget _buildStepThree(CartProvider cart) {
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Confirma tu información",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          // Resumen de Datos Personales (Actualizado con más campos)
          Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Datos personales",
                      style: Theme.of(context).textTheme.titleMedium),
                  const Divider(),
                  Text("Nombre: ${nameController.text} ${lastnameController.text}"),
                  Text("Teléfono: ${phoneController.text}"),
                  Text("Email: ${emailController.text}"),
                  const SizedBox(height: 8),
                  Text("Dirección de envío",
                      style: Theme.of(context).textTheme.titleMedium),
                  const Divider(),
                  // Muestra los nuevos campos de dirección
                  Text("Calle: ${addressController.text}"),
                  Text("Núm. Ext/Int: ${numeroExtController.text} / ${numeroIntController.text.isNotEmpty ? numeroIntController.text : 'N/A'}"),
                  Text("Colonia: ${coloniaController.text}"),
                  Text("C.P.: ${postalCodeController.text}"),
                  Text("Ciudad/Estado: ${cityController.text}, ${estadoController.text}"),
                  Text("Referencia: ${referenciaController.text.isNotEmpty ? referenciaController.text : 'N/A'}"),
                  const SizedBox(height: 8),
                  Text("Método de Pago:",
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(metodoSeleccionado == 'tarjeta'
                      ? 'Tarjeta (requiere implementación real de pago)'
                      : metodoSeleccionado == 'paypal'
                          ? 'PayPal'
                          : 'No seleccionado'),
                ],
              ),
            ),
          ),
            _buildResumen(cart),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: () => setState(() => currentStep--),
                child: const Text("Atrás"),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (cart.items.isEmpty) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("El carrito está vacío")),
                    );
                    return;
                  }

                  // Validación de campos
                  final camposCompletos = [
                    nameController.text, lastnameController.text, phoneController.text, emailController.text,
                    addressController.text, numeroExtController.text, coloniaController.text, 
                    postalCodeController.text, cityController.text, estadoController.text
                  ].every((v) => v.trim().isNotEmpty);

                  if (!camposCompletos) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Completa todos los datos de envío y contacto (excluyendo Número Interior y Referencia)")),
                    );
                    return;
                  }

                  final checkout = Provider.of<CheckoutProvider>(context, listen: false);
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  
                  // Sincronizar carrito
                  checkout.limpiarCheckout();
                  for (var item in cart.items) {
                    checkout.agregarItemDesdeCarrito(item);
                  }

                  // Crear el Payload con los datos de los controllers (Corregido)
                  final Map<String, dynamic> orderData = {
                      "usuario_id": auth.user?['id'] ?? 0, // Usar el ID del AuthProvider
                      "metodo_pago": metodoSeleccionado ?? 'tarjeta',
                      "subtotal": cart.total,
                      "descuento": 0,
                      "total": cart.total + 80,
                      "direccion": {
                        "nombre_destinatario": "${nameController.text} ${lastnameController.text}",
                        "calle": addressController.text,
                        "numero_ext": numeroExtController.text,
                        "numero_int": numeroIntController.text.isNotEmpty ? numeroIntController.text : null,
                        "colonia": coloniaController.text,
                        "codigo_postal": postalCodeController.text,
                        "ciudad": cityController.text,
                        "estado": estadoController.text,
                        "telefono": phoneController.text,
                        "referencia": referenciaController.text.isNotEmpty ? referenciaController.text : null,
                      },
                      // Mapeo de items: Asegúrate que CartItem tiene `inventarioId`, `product.precio` y `id_color`
                      "items": cart.items.map((item) => {
                        "inventario_id": item.inventarioId, 
                        "cantidad": item.cantidad,
                        "precio_unitario": item.product.precio,
                        "descuento_unitario": 0,
                        "id_color": item.colorId,  // Asume que CartItem tiene esta propiedad
                      }).toList(),
                      "notas": "Compra desde app Flutter"
                    };
                    
                  if (!mounted) return; // Validación antes de mostrar el diálogo
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const Center(child: CircularProgressIndicator()),
                  );
                  
                  // Envío de la orden
                   try {
                    final response = await CheckoutService.confirmOrder(orderData);

                    if (!mounted) return;
                    Navigator.pop(context); // Cierra el diálogo de carga

                    if (response["ok"] == true) {
                      cart.clear(); 
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Compra exitosa 🎉"),
                          content: Text(
                            "Tu pedido se ha confirmado correctamente.\n\n"
                            "ID de venta: ${response["venta_id"] }",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                              child: const Text("Volver al inicio"),
                            ),
                          ],
                        ),
                      );
                    } else {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Error en la compra 😔"),
                          content: Text(response["msg"] ?? "No se pudo procesar tu pedido."),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cerrar"),
                            ),
                          ],
                        ),
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;
                    Navigator.pop(context); // Cierra el diálogo de carga
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Error inesperado 🐛"),
                        content: Text("Ocurrió un error al procesar el pedido. Detalle: $e"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cerrar"),
                          ),
                        ],
                      ),
                    );
                  }
                },
                child: const Text("Finalizar compra"),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormularioPersonal() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Información personal',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        // Nombre y Apellido
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Requerido' : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: lastnameController,
                decoration: const InputDecoration(labelText: 'Apellido'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Requerido' : null,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        TextFormField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Teléfono'),
          validator: (value) => value == null || value.isEmpty ? 'Requerido' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Correo electrónico'),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Requerido';
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value))
              return 'Email inválido';
            return null;
          },
        ),

        const SizedBox(height: 24),
        const Text('Detalles de entrega',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        // Campos de dirección detallados
        TextFormField(
          controller: addressController,
          decoration: const InputDecoration(labelText: 'Calle'),
          validator: (value) =>
              value == null || value.isEmpty ? 'Requerido' : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: numeroExtController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(labelText: 'Número exterior'),
                 validator: (value) =>
                  value == null || value.isEmpty ? 'Requerido' : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: numeroIntController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(labelText: 'Número interior (Opcional)'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: coloniaController,
          decoration: const InputDecoration(labelText: 'Colonia'),
          validator: (value) =>
              value == null || value.isEmpty ? 'Requerido' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: postalCodeController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Código Postal'),
          validator: (value) =>
              value == null || value.isEmpty ? 'Requerido' : null,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: cityController,
                decoration: const InputDecoration(labelText: 'Ciudad'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Requerido' : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: estadoController,
                decoration: const InputDecoration(labelText: 'Estado'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Requerido' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: referenciaController,
          decoration: const InputDecoration(labelText: 'Referencia (e.g., color de la casa, entre calles)'),
        ),
      ],
    );
  }

  // El widget de resumen es correcto.
  Widget _buildResumen(CartProvider cart) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Resumen de pedido',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Consumer<CartProvider>(
          builder: (context, cart, child) {
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cart.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (_, index) {
                final item = cart.items[index];
                final selectedHex =
                    '#${item.color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
                final imageId = item.product.imagenes[selectedHex]?.first; 
                final imageUrl = imageId != null
                    ? ApiService.getImageUrl(imageId) 
                    : 'https://via.placeholder.com/150';

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        imageUrl,
                        width: isMobile ? 48 : 64,
                        height: isMobile ? 48 : 64,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            SizedBox(
                              width: isMobile ? 48 : 64,
                              height: isMobile ? 48 : 64,
                              child: const Icon(Icons.image_not_supported),
                            ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.product.nombre,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            children: [
                              Text('Talla: ${item.talla}',
                                  style: const TextStyle(fontSize: 12)),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('Color:',
                                      style: TextStyle(fontSize: 12)),
                                  const SizedBox(width: 4),
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: item.color,
                                      border: Border.all(color: Colors.black26),
                                    ),
                                  ),
                                ],
                              ),
                              Text('Cantidad: ${item.cantidad}',
                                  style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '\$${(item.product.precio * item.cantidad).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                );
              },
            );
          },
        ),
        const Divider(),
        Text('Subtotal: \$${cart.total.toStringAsFixed(2)}'),
        const Text('Envío: \$80.00'),
        Text('Total: \$${(cart.total + 80).toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}