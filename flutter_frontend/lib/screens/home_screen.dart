import 'package:flutter/material.dart';
import 'package:tu_app/screens/product_gallery_screen.dart';
// CartDrawer is provided by AppShell; child screens should not import it directly
// custom appbar is provided by AppShell; no direct import needed here
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
  builder: (context, constraints) {
    final isMobile = constraints.maxWidth < 600;
    final cardHeight = isMobile ? 400.0 : 420.0;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
  elevation: 4,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  clipBehavior: Clip.antiAlias,
  child: AspectRatio(
    aspectRatio: isMobile ? 16 / 9 : 16 / 6,
    child: Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/BGveo.jpg',
            fit: BoxFit.fitWidth,
          ),
        ),
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black54, 
                ],
              ),
            ),
          ),
        ),

        const Center(
  child: Text(
    'VEO',
    style: TextStyle(
      color: Colors.white,
      fontSize: 36,
      fontWeight: FontWeight.bold,
      shadows: [
        Shadow(
          offset: Offset(0, 2),
          blurRadius: 6,
          color: Colors.black45,
        ),
      ],
    ),
  ),
),

      ],
    ),
  ),
  ),
const SizedBox(height: 24),
Column(
  crossAxisAlignment: CrossAxisAlignment.center,
  children: const [
    Text(
      'Sobre nosotros',
      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      textAlign: TextAlign.center,
    ),
    SizedBox(height: 12),
    Text(
      'Veo es una marca de ropa con esencia artística y tecnológica. '
      'Combinamos diseño de moda con experiencias inmersivas en realidad aumentada, '
      'creando prendas que cuentan una historia más allá de lo visual.',
      style: TextStyle(fontSize: 16),
      textAlign: TextAlign.center,
    ),
    SizedBox(height: 24),
  ],
),

 Card(
  elevation: 4,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  clipBehavior: Clip.antiAlias,
  child: AspectRatio(
    aspectRatio: isMobile ? 16 / 9 : 16 / 6, // 👈 más bajo en escritorio
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/IRISBG1080.jpg',
            fit: BoxFit.fitWidth,
          ),
        ),
      ],
    ),
  ),
  ),
  
  const Text(
              'Sé Iris , ve más de lo que imaginas',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Iris es la primera colección de Veo,'
              'centrada en la mirada y la observación. '
              'Explora la conexión entre el portador y el observador',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            isMobile
              ? Column(
                  children: [
                    buildIrisCard1(cardHeight),
                    const SizedBox(height: 24),
                    buildIrisCard2(cardHeight),
                    const SizedBox(height: 24),
                    buildIrisCard3(cardHeight),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: buildIrisCard1(cardHeight)),
                    const SizedBox(width: 24),
                    Expanded(child: buildIrisCard2(cardHeight)),
                    const SizedBox(width: 24),
                    Expanded(child: buildIrisCard3(cardHeight)),
                  ],
                ),

            const SizedBox(height: 24),
            isMobile
                ? Column(
                    children: [
                      _buildProcesoCreativoCard(cardHeight),
                      const SizedBox(height: 24),
                      _buildNovedadesCard(context, cardHeight),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildProcesoCreativoCard(cardHeight)),
                      const SizedBox(width: 24),
                      Expanded(child: _buildNovedadesCard(context, cardHeight)),
                    ],
                  ),

            const SizedBox(height: 32),
            

            // Footer limpio
            const Text(
              '© 2025 Veo. Todos los derechos reservados.',
              style: TextStyle(color: Colors.grey, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  },
),
    );
  }
 Widget _buildProcesoCreativoCard(double height) {
  return SizedBox(
    height: height,
    child: Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            flex: 7, // 70% imagen
            child: Image.asset(
              'assets/images/img1.jpg',
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            flex: 3, // 30% texto
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: const Text(
                'Cada prenda VEO nace de un proceso creativo único: desde el primer boceto a mano '
                'hasta la integración de realidad aumentada, todo es 100% original y hecho con propósito.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildNovedadesCard(BuildContext context, double height) {
  return SizedBox(
    height: height,
    child: Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            flex: 7, // 70% imagen
            child: Image.asset(
              'assets/images/l2.jpg',
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            flex: 3, // 30% botón
            child: Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Ver novedades'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  textStyle: const TextStyle(fontSize: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductGalleryScreen(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
Widget buildIrisCard1(double height) {
  return SizedBox(
    height: height,
    child: Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            flex: 7,
            child: Image.asset(
              'assets/images/bgChek.png', // ← Cambia si usas otra imagen
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            flex: 3,
            child: const Center(
              child: Text(
                'Robachan muestra una boca entreabierta que revela un ojo inquietante en su interior. Con un mensaje de ser observado, fusionando lo cotidiano con lo extraño.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildIrisCard2(double height) {
  return SizedBox(
    height: height,
    child: Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            flex: 7,
            child: Image.asset(
              'assets/images/bglog.png', // ← Cambia si usas otra imagen
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            flex: 3,
            child: const Center(
              child: Text(
                'Este diseño muestra un conejo alternativo que cuenta con tres ojos. El tercer ojo, ubicado en la frente, es notablemente más grande que los otros dos, resaltando como un punto de percepción expandida.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildIrisCard3(double height) {
  return SizedBox(
    height: height,
    child: Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
  children: [
    Expanded(
      flex: 7,
      child: Image.asset(
        'assets/images/bgchek3.png',
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    ),
    Expanded(
      flex: 3,
      child: const Center(
        child: Text(
          'En este diseño, Robachan presenta una representación visual de la mitosis, donde dos estrellitas con ojos expresivos ilustran la fase final del proceso: la división perfecta en dos masas iguales.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ),
    ),
  ],
),

    ),
  );
}
}
