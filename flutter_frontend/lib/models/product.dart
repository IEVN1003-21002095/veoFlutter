class Product {
  final int id;
  final int inventarioId; // ⚡ NUEVO campo
  final String nombre;
  final String descripcion;
  final double precio;
  final List<String> tallas;
  final List<String> colores; 
  final Map<String, List<int>> imagenes;

  Product({
    required this.id,
    required this.inventarioId, // ⚡ agregado al constructor
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.tallas,
    required this.colores,
    required this.imagenes,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0, // si viene null, usamos 0
      inventarioId: json['inventarioId'] ?? 0, // agregado para cumplir con el parámetro requerido
      nombre: json['nombre'] ?? "Sin nombre",
      descripcion: json['descripcion'] ?? "",
      precio: (json['precio'] ?? 0).toDouble(),
      tallas: json['tallas'] != null ? List<String>.from(json['tallas']) : [],
      colores: json['colores'] != null ? List<String>.from(json['colores']) : [],
      imagenes: json['imagenes'] != null
          ? Map<String, List<int>>.fromEntries(
              (json['imagenes'] as Map<String, dynamic>).entries.map(
                (entry) => MapEntry(entry.key, List<int>.from(entry.value)),
              ),
            )
          : {},
    );
  }
}