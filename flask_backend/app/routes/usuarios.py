from flask import Blueprint
from app.controllers.usuarios_controller import get_usuarios

usuarios_bp = Blueprint('usuarios', __name__, url_prefix='/api/usuarios')


@usuarios_bp.route('/', methods=['GET'])
def get_usuarios_route():
    return get_usuarios()
