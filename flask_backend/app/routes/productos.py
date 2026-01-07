from flask import Blueprint
from app.controllers.productos_controller import (
    listar_productos,
    obtener_imagen,
    obtener_imagenes_por_color,
    obtener_color_id_por_hex,
)

# Prefijo /api para todos los endpoints de este blueprint
producto_bp = Blueprint("productos", __name__, url_prefix="/api")


# Obtener todos los productos con imágenes agrupadas por color
@producto_bp.route("/productos", methods=["GET"])
def listar_productos_route():
    return listar_productos()


# Obtener imagen binaria
@producto_bp.route("/productos/imagen/<int:imagen_id>", methods=["GET"])
def obtener_imagen_route(imagen_id):
    return obtener_imagen(imagen_id)


# Obtener IDs de imágenes por producto y color
@producto_bp.route('/productos/imagenes', methods=['GET'])
def obtener_imagenes_por_color_route():
    return obtener_imagenes_por_color()


# Obtener el ID de un color dado su código HEX
@producto_bp.route('/colores/id', methods=['GET'])
def obtener_color_id_por_hex_route():
    return obtener_color_id_por_hex()

