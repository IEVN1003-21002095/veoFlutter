from flask import Flask
from flask_cors import CORS
from flask_jwt_extended import JWTManager
from app.config import Config
from app.routes.productos import producto_bp
from app.routes.auth_routes import auth_bp
from app.routes.usuarios import usuarios_bp
from app.routes.checkout_routes import checkout_bp
from app.routes.envios_routes import envios_bp
from app.routes.admin_routes import admin_bp


def create_app():
    app = Flask(__name__)

    # Cargar configuración desde Config
    app.config.from_object(Config)

    # Valores por defecto para JWT si no están en Config
    app.config.setdefault("JWT_SECRET_KEY", "super-secret-key")
    app.config.setdefault("JWT_ACCESS_TOKEN_EXPIRES", 900)
    app.config.setdefault("JWT_REFRESH_TOKEN_EXPIRES", 2592000)

    # Inicializar JWT
    jwt = JWTManager(app)

    # ✅ Configuración CORS global
    CORS(
        app,
        resources={r"/api/*": {"origins": "*"}},
        supports_credentials=True,
        allow_headers=["Content-Type", "Authorization"],
        methods=["GET", "POST", "OPTIONS", "PUT", "DELETE"]
    )

    # Registrar Blueprints
    app.register_blueprint(producto_bp)
    app.register_blueprint(auth_bp)
    app.register_blueprint(usuarios_bp)
    app.register_blueprint(checkout_bp)
    app.register_blueprint(envios_bp)
    app.register_blueprint(admin_bp)

    return app
