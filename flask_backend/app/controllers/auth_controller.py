from flask import request, jsonify
from werkzeug.security import generate_password_hash, check_password_hash
from app.db import get_connection
from flask_jwt_extended import (
    create_access_token,
    create_refresh_token,
    jwt_required,
    get_jwt_identity,
    unset_jwt_cookies
)
import datetime


def register_user():
    data = request.get_json() or {}
    nombre = data.get("nombre")
    correo = data.get("correo") or data.get("email")
    contrasena = data.get("contrasena") or data.get("password")
    telefono = data.get("telefono")
    direccion = data.get("direccion")
    acepta_terminos = bool(data.get("acepta_terminos", True))
    acepta_privacidad = bool(data.get("acepta_privacidad", True))
    # No soportamos Google Sign-In: siempre usar método 'manual'
    google_id = None
    metodo = 'manual'

    if not nombre:
        return jsonify({"error": "El campo 'nombre' es obligatorio"}), 400
    if not correo:
        return jsonify({"error": "El campo 'correo' es obligatorio"}), 400
    if metodo == "manual":
        if not contrasena or len(contrasena) < 8:
            return jsonify({"error": "Contraseña mínima 8 caracteres"}), 400
    if not acepta_terminos or not acepta_privacidad:
        return jsonify({"error": "Debes aceptar términos y privacidad"}), 400

    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()

        if correo:
            cursor.execute("SELECT id FROM usuarios WHERE correo = ?", (correo,))
            if cursor.fetchone():
                return jsonify({"error": "El correo ya está registrado"}), 409
        # Evitar duplicado de teléfono entre usuarios
        if telefono:
            try:
                cursor.execute("SELECT id FROM usuarios WHERE telefono = ?", (telefono,))
                if cursor.fetchone():
                    return jsonify({"error": "El teléfono ya está registrado"}), 409
            except Exception:
                # si la columna no existe en `usuarios`, ignorar y probar en `clientes`
                pass
            try:
                cursor.execute("SELECT usuario_id FROM clientes WHERE telefono = ?", (telefono,))
                if cursor.fetchone():
                    return jsonify({"error": "El teléfono ya está registrado"}), 409
            except Exception:
                # si tabla/columna no existe, ignorar (la DB idealmente debería imponer constraint)
                pass
        # No se valida google_id porque ya no se soporta inicio por Google

        hashed_pw = generate_password_hash(contrasena) if contrasena else None

        cursor.execute("""
            INSERT INTO usuarios
            (nombre, correo, contrasena, rol, activo, ultimo_acceso, creado_en, actualizado_en, google_id, metodo_autenticacion)
            OUTPUT INSERTED.id
            VALUES (?, ?, ?, 'cliente', 1, NULL, GETDATE(), GETDATE(), ?, ?)
        """, (nombre, correo, hashed_pw, None, metodo))

        row = cursor.fetchone()
        usuario_id = int(row[0]) if row and row[0] else None

        if not usuario_id:
            raise Exception("No se pudo obtener el ID del usuario recién insertado")

        cursor.execute("""
            INSERT INTO clientes
              (usuario_id, direccion, telefono, fecha_registro, acepta_terminos, acepta_privacidad,
               fecha_aceptacion_terminos, fecha_aceptacion_privacidad)
            VALUES (?, ?, ?, GETDATE(), ?, ?,
                    CASE WHEN ?=1 THEN GETDATE() ELSE NULL END,
                    CASE WHEN ?=1 THEN GETDATE() ELSE NULL END)
        """, (
            usuario_id,
            direccion,
            telefono,
            int(acepta_terminos),
            int(acepta_privacidad),
            int(acepta_terminos),
            int(acepta_privacidad)
        ))

        conn.commit()

        usuario_resp = {
            "id": usuario_id,
            "nombre": nombre,
            "correo": correo,
            "rol": "cliente",
            "metodo_autenticacion": metodo
        }

        access_token = create_access_token(identity=usuario_id, additional_claims={"rol": "cliente"}, expires_delta=datetime.timedelta(minutes=15))
        refresh_token = create_refresh_token(identity=usuario_id, additional_claims={"rol": "cliente"})

        return jsonify({
            "message": "Usuario registrado exitosamente",
            "usuario": usuario_resp,
            "access_token": access_token,
            "refresh_token": refresh_token
        }), 201

    except Exception as e:
        if conn:
            conn.rollback()
        return jsonify({"error": str(e)}), 500

    finally:
        if conn:
            conn.close()


def login_user():
    data = request.get_json() or {}
    correo = data.get("correo") or data.get("email")
    contrasena = data.get("contrasena") or data.get("password")

    if not (correo and contrasena):
        return jsonify({"error": "Credenciales incompletas"}), 400

    conn = None
    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("SELECT id, nombre, correo, contrasena, rol, activo FROM usuarios WHERE correo = ?", (correo,))
        row = cursor.fetchone()
        if not row:
            return jsonify({"error": "Credenciales inválidas"}), 401
        usuario_id, nombre, correo_db, hashed_pw, rol, activo = row

        if not hashed_pw or not check_password_hash(hashed_pw, contrasena):
            return jsonify({"error": "Credenciales inválidas"}), 401

        cursor.execute("UPDATE usuarios SET ultimo_acceso = GETDATE() WHERE id = ?", (usuario_id,))
        conn.commit()

        usuario = {
            "id": usuario_id,
            "nombre": nombre,
            "correo": correo_db,
            "rol": rol,
            "activo": bool(activo)
        }

        access_token = create_access_token(identity=usuario_id, additional_claims={"rol": rol}, expires_delta=datetime.timedelta(minutes=15))
        refresh_token = create_refresh_token(identity=usuario_id, additional_claims={"rol": rol})

        return jsonify({
            "message": "Login exitoso",
            "usuario": usuario,
            "access_token": access_token,
            "refresh_token": refresh_token
        }), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        if conn:
            conn.close()


def refresh_token():
    # This function expects JWT plumbing (@jwt_required) to be handled by the route
    user_id = get_jwt_identity()
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT rol FROM usuarios WHERE id = ?", (user_id,))
    row = cursor.fetchone()
    conn.close()
    rol = row[0] if row else None

    new_access_token = create_access_token(identity=user_id, additional_claims={"rol": rol}, expires_delta=datetime.timedelta(minutes=15))
    return jsonify({"access_token": new_access_token}), 200


def get_profile():
    user_id = get_jwt_identity()
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT id, nombre, correo, rol, activo FROM usuarios WHERE id = ?", (user_id,))
    row = cursor.fetchone()
    conn.close()
    if not row:
        return jsonify({"error": "Usuario no encontrado"}), 404

    return jsonify({
        "id": row[0],
        "nombre": row[1],
        "correo": row[2],
        "rol": row[3],
        "activo": bool(row[4])
    }), 200


def logout_user():
    try:
        response = jsonify({"message": "Sesión cerrada correctamente"})
        unset_jwt_cookies(response)
        return response, 200
    except Exception as e:
        return jsonify({"error": str(e)}), 500
