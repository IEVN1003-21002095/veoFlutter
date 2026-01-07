import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tu_app/providers/auth_provider.dart';
import 'package:tu_app/providers/cart_provider.dart';
import 'package:tu_app/services/api_service.dart';

class CartDrawer extends StatelessWidget {
  const CartDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.watch<AuthProvider>();
    final bool isCartEmpty = cart.items.isEmpty;

    return Drawer(
      elevation: 16,
      width: 340,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          bottomLeft: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            const Text(
              'Mi carrito',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 24),

            // Lista de ítems o mensaje vacío
            Expanded(
              child: isCartEmpty
                  ? const Center(child: Text('Tu carrito está vacío'))
                  : ListView.separated(
                      itemCount: cart.items.length,
                      separatorBuilder: (_, __) => const Divider(height: 20),
                      itemBuilder: (_, index) {
                        final item = cart.items[index];
                        final imageUrl = item.imageId != null
                            ? ApiService.getImageUrl(item.imageId)
                            : 'https://via.placeholder.com/150';

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                imageUrl,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.image_not_supported, size: 48),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.nombre,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      Text('Talla: ${item.talla}', style: const TextStyle(fontSize: 12)),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text('Color:', style: TextStyle(fontSize: 12)),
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
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '\$${(item.product.precio * item.cantidad).toStringAsFixed(2)}',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove, size: 20),
                                            onPressed: () => cart.updateCantidad(index, item.cantidad - 1),
                                          ),
                                          Text(item.cantidad.toString()),
                                          IconButton(
                                            icon: const Icon(Icons.add, size: 20),
                                            onPressed: () => cart.updateCantidad(index, item.cantidad + 1),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => cart.removeItem(item.product, item.talla, item.colorId),
                            ),
                          ],
                        );
                      },
                    ),
            ),

            const Divider(height: 24),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                  '\$${cart.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Botón de checkout / login deshabilitado si el carrito está vacío
            ElevatedButton(
              onPressed: isCartEmpty
                  ? null
                  : () {
                      if (auth.user == null) {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Inicia sesión'),
                            content: const Text('Debes iniciar sesión para continuar con tu compra.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Aceptar'),
                              ),
                            ],
                          ),
                        );
                      } else {
                        Navigator.of(context).pop();
                        Future.delayed(const Duration(milliseconds: 200), () {
                          if (context.mounted) Navigator.pushNamed(context, '/checkout');
                        });
                      }
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: Colors.blueGrey,
                disabledBackgroundColor: Colors.grey.shade400,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                isCartEmpty ? 'Agrega productos para continuar' : 'Ir al checkout',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
