# app/routes/auth_routes.py
from flask import Blueprint
from app.controllers.auth_controller import (
    register_user,
    login_user,
    refresh_token,
    get_profile,
    logout_user,
)
from flask_jwt_extended import jwt_required

auth_bp = Blueprint("auth", __name__, url_prefix="/api/auth")


@auth_bp.route("/register", methods=["POST"])
def register():
    return register_user()


@auth_bp.route("/login", methods=["POST"])
def login():
    return login_user()


@auth_bp.route("/refresh", methods=["POST"])
@jwt_required(refresh=True)
def refresh():
    return refresh_token()


@auth_bp.route("/me", methods=["GET"])
@jwt_required()
def me():
    return get_profile()


@auth_bp.route("/logout", methods=["POST"])
@jwt_required(optional=True)
def logout():
    return logout_user()
