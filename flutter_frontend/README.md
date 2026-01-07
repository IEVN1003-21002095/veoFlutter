# 🛍️ VËO - Ecommerce de Ropa con Flutter

**VËO** es una plataforma e-commerce desarrollada con Flutter enfocada en la venta de ropa con funcionalidades avanzadas como selección de color, talla, carrito emergente, checkout paso a paso, login y registro personalizados, y diseño responsivo para escritorio y móvil.

---

## 📦 Características principales

✅ Galería de productos con diseño adaptable  
✅ Carrito emergente (endDrawer) con edición directa  
✅ Checkout multi-step con validación  
✅ Login y Registro en modal con redirección inteligente  
✅ Diferenciación de roles: usuario y administrador  
✅ UI/UX basada en prototipos profesionales  
✅ Soporte para métodos de pago: Visa, Mastercard, PayPal, Oxxo, MercadoPago  
✅ Responsive Design (Desktop y Móvil)  

---

## 🧠 Estructura del proyecto

```bash
lib/
├── main.dart                    # Punto de entrada
│
├── models/                     # Modelos de datos
│   ├── product.dart
│   └── user.dart
│
├── providers/                  # State Management (Provider)
│   ├── auth_provider.dart
│   ├── cart_provider.dart
│   └── order_provider.dart
│
├── screens/                    # Pantallas
│   ├── checkout_stepper_screen.dart
│   ├── home_screen.dart
│   ├── orders_screen.dart
│   ├── product_gallery_screen.dart
│   ├── product_detail_card.dart
│   ├── profile_screen.dart
│   └── error_screen.dart
│
├── services/
│   └── api_service.dart        # Servicio para CRUD/API (placeholder)
│
├── utils/
│   └── constants.dart          # Colores, textos, etc.
│
├── widgets/
│   ├── cart_drawer.dart
│   ├── custom_navbar.dart
│   ├── login_card.dart
│   ├── register_card.dart
│   ├── product_card.dart
│   └── section_title.dart
