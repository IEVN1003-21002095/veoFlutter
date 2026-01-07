import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
// CartDrawer and CustomAppBar are provided by AppShell

class ProductGalleryScreen extends StatefulWidget {
  const ProductGalleryScreen({super.key});

  @override
  State<ProductGalleryScreen> createState() => _ProductGalleryScreenState();
}

class _ProductGalleryScreenState extends State<ProductGalleryScreen> {
  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;

    return Scaffold(
      body: FutureBuilder<List<Product>>(
        future: ApiService.fetchProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final products = snapshot.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 4 : 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.7,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              final firstColor = product.colores.isNotEmpty ? product.colores.first : null;
              final firstImageId = firstColor != null && product.imagenes[firstColor]?.isNotEmpty == true
                  ? product.imagenes[firstColor]!.first
                  : null;

              final imageUrl = firstImageId != null
                  ? ApiService.getImageUrl(firstImageId)
                  : 'https://via.placeholder.com/150';

              return GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (_) {
                      Color selectedColor = _colorFromHex(product.colores.first);
                      String selectedTalla = product.tallas.first;
                      int quantity = 1;
                      String hex = '#${selectedColor.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
                      List<int> imagenesVisibles = product.imagenes[hex] ?? [];

                      return StatefulBuilder(
                        builder: (context, setState) {
                          return Dialog(
                            insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: SingleChildScrollView(
                              child: Container(
                                width: isDesktop ? 800 : double.infinity,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    ProductDetailSection(
                                      product: product,
                                      selectedColor: selectedColor,
                                      selectedTalla: selectedTalla,
                                      quantity: quantity,
                                      onColorChanged: (color) {
                                        final newHex = '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
                                        final nuevasImagenes = product.imagenes[newHex] ?? [];
                                        setState(() {
                                          selectedColor = color;
                                          imagenesVisibles = nuevasImagenes;
                                        });
                                      },
                                      onTallaChanged: (t) => setState(() => selectedTalla = t),
                                      onCantidadChanged: (q) => setState(() => quantity = q >= 1 ? q : 1),
                                      onAdd: () async {
                                        final hex = '#${selectedColor.value.toRadixString(16)
                                            .padLeft(8, '0')
                                            .substring(2)
                                            .toUpperCase()}';
                                        final imageId = product.imagenes[hex]?.first ?? 0;

                                        try {
                                          final response = await ApiService.fetchInventarioId(
                                            productoId: product.id,
                                            colorHex: hex,
                                            talla: selectedTalla,
                                          );

                                          final inventarioId = response["inventario_id"];
                                          final colorId = response["color_id"];

                                          if (inventarioId == null || inventarioId == 0) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Inventario no encontrado para esa combinación.')),
                                            );
                                            return;
                                          }

                                          cart.addCustomItem(
                                            product,
                                            selectedTalla,
                                            selectedColor,
                                            quantity,
                                            imageId,
                                            inventarioId,
                                            colorId,
                                          );

                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Producto añadido al carrito')),
                                          );
                                        } catch (e) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Error al obtener inventario: $e')),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          child: Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(product.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('\$${product.precio.toStringAsFixed(2)}', style: const TextStyle(color: Colors.teal)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Color _colorFromHex(String hexColor) {
  final hexCode = hexColor.replaceAll('#', '');
  return Color(int.parse('FF$hexCode', radix: 16));
}

class ProductDetailSection extends StatefulWidget {
  final Product product;
  final Color selectedColor;
  final String selectedTalla;
  final int quantity;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<String> onTallaChanged;
  final ValueChanged<int> onCantidadChanged;
  final VoidCallback onAdd;

  const ProductDetailSection({
    super.key,
    required this.product,
    required this.selectedColor,
    required this.selectedTalla,
    required this.quantity,
    required this.onColorChanged,
    required this.onTallaChanged,
    required this.onCantidadChanged,
    required this.onAdd,
  });

  @override
  State<ProductDetailSection> createState() => _ProductDetailSectionState();
}

class _ProductDetailSectionState extends State<ProductDetailSection> {
  int _currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final String selectedHex = '#${widget.selectedColor.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
    final List<int> imagenes = widget.product.imagenes[selectedHex] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (imagenes.isNotEmpty) ...[
          CarouselSlider(
            items: imagenes.map((imgId) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  ApiService.getImageUrl(imgId),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                ),
              );
            }).toList(),
            options: CarouselOptions(
              height: 300,
              enlargeCenterPage: true,
              enableInfiniteScroll: false,
              onPageChanged: (index, reason) {
                setState(() {
                  _currentImageIndex = index;
                });
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: imagenes.asMap().entries.map((entry) {
              return Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentImageIndex == entry.key ? Colors.teal : Colors.grey[300],
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 20),
        Text(widget.product.nombre, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text(widget.product.descripcion),
        const SizedBox(height: 12),
        const Text('COLORES DISPONIBLES:'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: widget.product.colores.map((hex) {
            final color = _colorFromHex(hex);
            final isSelected = widget.selectedColor == color;
            return GestureDetector(
              onTap: () {
                widget.onColorChanged(color);
                setState(() => _currentImageIndex = 0);
              },
              child: CircleAvatar(
                backgroundColor: color,
                radius: 16,
                child: isSelected
                    ? Icon(Icons.check, color: color == Colors.white ? Colors.black : Colors.white, size: 16)
                    : null,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        const Text('TALLAS DISPONIBLES:'),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: widget.product.tallas.map((talla) {
            final isSelected = talla == widget.selectedTalla;
            return ChoiceChip(
              label: Text(talla),
              selected: isSelected,
              onSelected: (_) => widget.onTallaChanged(talla),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        const Text('CANTIDAD:'),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () {
                if (widget.quantity > 1) widget.onCantidadChanged(widget.quantity - 1);
              },
              icon: const Icon(Icons.remove),
            ),
            Text(widget.quantity.toString()),
            IconButton(
              onPressed: () => widget.onCantidadChanged(widget.quantity + 1),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('\$${widget.product.precio.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, color: Colors.teal)),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: widget.onAdd,
          icon: const Icon(Icons.shopping_bag_outlined),
          label: const Text('Añadir al carrito'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueGrey,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          ),
        ),
        const SizedBox(height: 12),
        const Text('© 2025 Veo. Todos los derechos reservados.', style: TextStyle(color: Colors.grey), textAlign: TextAlign.center),
      ],
    );
  }
}
