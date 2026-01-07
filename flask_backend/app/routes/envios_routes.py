from flask import Blueprint
from app.controllers.envios_controller import get_pedidos_por_usuario

envios_bp = Blueprint('envios_bp', __name__)


@envios_bp.route('/api/pedidos/usuario/<int:usuario_id>', methods=['GET'])
def get_pedidos_por_usuario_route(usuario_id):
    return get_pedidos_por_usuario(usuario_id)
