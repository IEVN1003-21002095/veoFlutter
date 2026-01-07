
from flask import jsonify, send_file, request
from io import BytesIO
from app.db import get_connection


def listar_productos():
    """Lista productos básicos: id, nombre, descripcion, precio, activo."""
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("SELECT id, nombre, descripcion, precio, activo FROM productos ORDER BY id DESC", ())
        rows = cursor.fetchall()
        productos = [
            {"id": r[0], "nombre": r[1], "descripcion": r[2], "precio": float(r[3]) if r[3] is not None else None, "activo": bool(r[4])}
            for r in rows
        ]
        return jsonify(productos)
    finally:
        cursor.close()
        conn.close()


def obtener_imagen(imagen_id):
    """Intenta recuperar la imagen binaria y su formato desde la tabla `imagenes_producto`.
    Busca automáticamente la columna que contiene bytes y una columna de formato si existe.
    """
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("SELECT * FROM imagenes_producto WHERE id = ?", (imagen_id,))
        row = cursor.fetchone()
        if not row:
            return None, None

        cols = [c[0].lower() for c in cursor.description]

        # Buscar columna que contenga datos binarios
        imagen_data = None
        for idx, colname in enumerate(cols):
            val = row[idx]
            if isinstance(val, (bytes, bytearray)):
                imagen_data = val
                break

        # Buscar columna probable de formato
        formato = None
        for candidate in ("formato", "extension", "tipo", "mime", "mime_type"):
            if candidate in cols:
                formato = row[cols.index(candidate)]
                break

        # Fallbacks
        if imagen_data is None:
            return None, None
        if not formato:
            formato = "png"

        return imagen_data, formato
    finally:
        cursor.close()
        conn.close()


def obtener_imagenes_por_color():
    producto_id = request.args.get('producto_id', type=int)
    color_id = request.args.get('color_id', type=int)

    if not producto_id or not color_id:
        return jsonify({"error": "Faltan parámetros producto_id o color_id"}), 400

    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT id
        FROM imagenes_producto
        WHERE producto_id = ? AND color_id = ?
    """, (producto_id, color_id))

    imagenes = [f"/productos/imagen/{row[0]}" for row in cursor.fetchall()]
    conn.close()

    return jsonify(imagenes)


def obtener_color_id_por_hex():
    hex_code = request.args.get('hex', type=str)
    if not hex_code:
        return jsonify({"error": "Falta el parámetro 'hex'"}), 400

    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT id FROM colores WHERE codigo_hex = ?", (hex_code.upper(),))
    row = cursor.fetchone()
    conn.close()

    if row:
        return jsonify({"color_id": row[0]})
    else:
        return jsonify({"error": "Color no encontrado"}), 404
