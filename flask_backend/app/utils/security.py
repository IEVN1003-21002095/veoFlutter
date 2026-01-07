import bcrypt
from functools import wraps
from flask import jsonify
from flask_jwt_extended import verify_jwt_in_request, get_jwt

# 📌 Hashea la contraseña antes de guardarla
def hash_password(password: str) -> str:
    """Genera un hash seguro para la contraseña usando bcrypt."""
    salt = bcrypt.gensalt()
    hashed = bcrypt.hashpw(password.encode("utf-8"), salt)
    return hashed.decode("utf-8")

# 📌 Verifica que la contraseña ingresada coincida con el hash
def verify_password(password: str, hashed_password: str) -> bool:
    """Verifica si la contraseña ingresada coincide con el hash almacenado."""
    try:
        return bcrypt.checkpw(password.encode("utf-8"), hashed_password.encode("utf-8"))
    except ValueError:
        return False


def admin_required(fn):
    """Decorator to protect endpoints for admin-only access.

    Usage:
        @app.route('/admin')
        @admin_required
        def admin_panel():
            ...
    """
    @wraps(fn)
    def wrapper(*args, **kwargs):
        try:
            verify_jwt_in_request()
        except Exception as e:
            return jsonify({"error": "Token missing or invalid", "msg": str(e)}), 401

        claims = get_jwt()
        rol = claims.get("rol") or claims.get("role")
        if rol not in ("administrador", "admin", "cliente", "comprador"):
            # If role is absent or unknown, deny by default
            return jsonify({"error": "Admin privileges required"}), 403

        # Allow only admin roles
        if rol not in ("administrador", "admin"):
            return jsonify({"error": "Admin privileges required"}), 403

        return fn(*args, **kwargs)

    return wrapper
