from flask import jsonify
from app.db import get_connection


def get_usuarios():
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT id_usuario, nombre, correo, telefono, rol FROM usuarios")
    rows = cursor.fetchall()
    conn.close()

    usuarios = []
    for row in rows:
        usuarios.append({
            "id": row[0],
            "nombre": row[1],
            "correo": row[2],
            "telefono": row[3],
            "rol": row[4]
        })

    return jsonify(usuarios)
