import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;

  const CustomAppBar({Key? key, this.showBackButton = false}) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);

    return AppBar(
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            )
          : Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: SvgPicture.asset(
                'assets/images/logo.svg',
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                placeholderBuilder: (_) =>
                    const CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      actions: [
        // 🔹 Botón Galería
        TextButton(
          onPressed: () {
            Navigator.pushNamed(context, '/productos');
          },
          child: const Text('Galería'),
        ),

        // 🔹 Botón Scanner
        TextButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Función de escáner próximamente')),
            );
          },
          child: const Text('Scanner'),
        ),

        // 🔹 Pedidos
        IconButton(
          icon: const Icon(Icons.local_shipping_outlined),
          tooltip: 'Ver mis pedidos',
          onPressed: () => Navigator.pushNamed(context, '/mis-pedidos'),
        ),

        // 🔹 Carrito con contador
        Builder(
          builder: (context) => Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined),
                tooltip: 'Carrito',
                onPressed: () => Scaffold.of(context).openEndDrawer(),
              ),
              if (cartProvider.items.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.redAccent,
                    child: Text(
                      cartProvider.items.length.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        // 🔹 Usuario o Log In
        authProvider.isAuthenticated
            ? PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'logout') {
                    // ✅ 1. Cierra sesión
                    await authProvider.logout();

                    // ✅ 2. Limpia el carrito
                    cartProvider.clear();

                    // ✅ 3. Notifica visualmente
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sesión cerrada correctamente')),
                    );

                    // ✅ 4. Regresa a Home
                    if (Navigator.canPop(context)) {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'logout',
                    child: Text('Cerrar sesión'),
                  ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(authProvider.user?['nombre'] ?? 'Usuario'),
                ),
              )
            : TextButton(
                onPressed: () {
                  // Navigate to the dedicated login screen instead of dialog
                  Navigator.of(context).pushNamed('/login');
                },
                child: const Text('Log In'),
              ),
      ],
    );
  }
}
