from flask import Blueprint, request
from app.controllers.checkout_controller import (
    checkout as checkout_controller,
    obtener_pedidos_usuario as obtener_pedidos_usuario_controller,
    get_inventario_id as get_inventario_id_controller,
)
from flask_cors import CORS

# =========================================================
# 🔹 Definición del Blueprint
# =========================================================
checkout_bp = Blueprint("checkout", __name__, url_prefix="/api/checkout")

# 🔹 Habilitar CORS global para este Blueprint
CORS(checkout_bp, resources={r"/*": {"origins": "*"}})


# =========================================================
# 🔹 Endpoint principal de checkout
# =========================================================
@checkout_bp.route("", methods=["POST", "OPTIONS"])  # ❌ sin barra final para evitar redirect 308
def checkout_route():
    return checkout_controller()


# =========================================================
# 🔹 Obtener pedidos del usuario
# =========================================================
@checkout_bp.route("/mis-pedidos/<int:id_usuario>", methods=["GET"])
def obtener_pedidos_usuario_route(id_usuario):
    return obtener_pedidos_usuario_controller(id_usuario)



# =========================================================
# 🔹 Obtener inventario_id y color_id
# =========================================================
@checkout_bp.route("/inventario-id", methods=["POST", "OPTIONS"])
def get_inventario_id_route():
    return get_inventario_id_controller()
