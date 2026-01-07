import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tu_app/screens/checkout_stepper_screen.dart';
import 'package:tu_app/providers/auth_provider.dart';
import 'package:tu_app/providers/cart_provider.dart';
import 'package:tu_app/providers/checkout_provider.dart'; 
import 'package:tu_app/screens/home_screen.dart';
import 'package:tu_app/widgets/app_shell.dart';
import 'package:tu_app/widgets/orders_screen.dart';
import 'package:tu_app/screens/admin/dashboard_screen.dart';
import 'package:tu_app/screens/admin/users_screen.dart';
import 'package:tu_app/screens/admin/products_screen.dart';
import 'package:tu_app/screens/admin/ventas_screen.dart';
import 'package:tu_app/screens/admin/inventory_screen.dart';
import 'package:tu_app/screens/admin/analytics_screen.dart';
import 'package:tu_app/screens/product_gallery_screen.dart';
import 'package:tu_app/screens/customer/orders_screen.dart' as customer_orders;
import 'package:tu_app/screens/customer/profile_screen.dart';
import 'package:tu_app/screens/auth/login_screen.dart';
import 'package:tu_app/screens/auth/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider<CartProvider>(
          create: (_) => CartProvider(),
        ),
        ChangeNotifierProvider<CheckoutProvider>(              
          create: (_) => CheckoutProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VEO Ecommerce',
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blueGrey,
        fontFamily: 'BeVietnam',
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
          bodyMedium: TextStyle(
            fontSize: 14.0,
            fontWeight: FontWeight.normal,
          ),
          labelLarge: TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      home: const AppShell(child: HomeScreen()),
      // Routes map (root + named routes)
      routes: {
        // Auth
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/checkout': (context) => const AppShell(child: CheckoutStepperScreen()),
        '/mis-pedidos': (context) => const AppShell(child: OrdersScreen()), // Pasa el ID del usuario aquí
        // Admin routes (wrapped with AppShell)
        '/admin': (context) => const AppShell(child: AdminDashboardScreen()),
        '/admin/usuarios': (context) => const AppShell(child: AdminUsersScreen()),
        '/admin/productos': (context) => const AppShell(child: AdminProductsScreen()),
        '/admin/ventas': (context) => const AppShell(child: AdminVentasScreen()),
        '/admin/inventario': (context) => const AppShell(child: AdminInventoryScreen()),
        '/admin/analytics/sales-by-day': (context) => const AppShell(child: AdminAnalyticsScreen()),
        '/productos': (context) => const AppShell(child: ProductGalleryScreen()),
        // Customer routes
        '/customer/orders': (context) => const AppShell(child: customer_orders.OrdersScreen()),
        '/customer/profile': (context) => const AppShell(child: ProfileScreen()),
        // más rutas aquí si lo necesitas
      },
    );
  }
}
