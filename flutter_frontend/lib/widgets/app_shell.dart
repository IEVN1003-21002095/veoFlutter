import 'package:flutter/material.dart';
import 'package:tu_app/widgets/custom_appbar.dart';
import 'package:tu_app/widgets/cart_drawer.dart';

/// AppShell: a common scaffold that provides a shared AppBar + BottomNavigationBar
/// Wrap any screen with `AppShell(child: YourScreen())` to get consistent nav.
class AppShell extends StatefulWidget {
  final Widget child;
  final bool showBottomNav;
  final int currentIndex;

  const AppShell({Key? key, required this.child, this.showBottomNav = true, this.currentIndex = 0}) : super(key: key);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.currentIndex;
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0:
        Navigator.of(context).pushReplacementNamed('/');
        break;
      case 1:
        Navigator.of(context).pushReplacementNamed('/checkout');
        break;
      case 2:
        Navigator.of(context).pushReplacementNamed('/customer/orders');
        break;
      case 3:
        Navigator.of(context).pushReplacementNamed('/customer/profile');
        break;
      default:
        Navigator.of(context).pushReplacementNamed('/');
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      endDrawer: const CartDrawer(),
      body: SafeArea(child: widget.child),
      bottomNavigationBar: widget.showBottomNav
          ? BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
                BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Checkout'),
                BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Pedidos'),
                BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
              ],
            )
          : null,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blueGrey),
              child: Text('Menú', style: TextStyle(color: Colors.white, fontSize: 20)),
            ),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings),
              title: const Text('Admin Dashboard'),
              onTap: () => Navigator.of(context).pushNamed('/admin'),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar sesión'),
              onTap: () {
                // optionally wire logout flow here
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
