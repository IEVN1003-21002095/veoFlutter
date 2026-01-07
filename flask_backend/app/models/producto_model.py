class Producto:
    def __init__(self, id, nombre, descripcion, precio, tallas, colores, imagenes):
        self.id = id
        self.nombre = nombre
        self.descripcion = descripcion
        self.precio = precio
        self.tallas = tallas
        self.colores = colores
        self.imagenes = imagenes

    def to_dict(self):
        return {
            "id": self.id,
            "nombre": self.nombre,
            "descripcion": self.descripcion,
            "precio": self.precio,
            "tallas": self.tallas,
            "colores": self.colores,
            "imagenes": self.imagenes  # Estos son solo los IDs de las imágenes
        }
