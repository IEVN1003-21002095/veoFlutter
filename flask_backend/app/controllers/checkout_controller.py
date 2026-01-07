from flask import request, jsonify
from app.db import get_connection
import datetime


def checkout():
    # Manejo de preflight
    if request.method == "OPTIONS":
        response = jsonify({"ok": True, "msg": "Preflight OK"})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "Content-Type, Authorization")
        response.headers.add("Access-Control-Allow-Methods", "GET, POST, OPTIONS, PUT, DELETE")
        return response, 200

    data = request.get_json()
    if not data:
        return jsonify({"ok": False, "msg": "Faltan datos en la solicitud"}), 400

    conn = get_connection()
    cursor = conn.cursor()

    try:
        required_fields = ["usuario_id", "metodo_pago", "direccion", "items", "subtotal", "total"]
        for field in required_fields:
            if field not in data:
                return jsonify({"ok": False, "msg": f"Falta {field}"}), 400

        usuario_id = data["usuario_id"]
        metodo_pago = data["metodo_pago"]
        direccion = data["direccion"]
        items = data["items"]
        subtotal = data["subtotal"]
        descuento = data.get("descuento", 0)
        total = data["total"]

        cursor.execute("SELECT id FROM clientes WHERE usuario_id = ?", (usuario_id,))
        row = cursor.fetchone()
        if not row:
            return jsonify({"ok": False, "msg": "El usuario no está registrado como cliente"}), 400
        cliente_id = row[0]

        cursor.execute("SELECT id FROM metodos_pago WHERE metodo = ?", (metodo_pago,))
        row = cursor.fetchone()
        if not row:
            return jsonify({"ok": False, "msg": f"Método de pago no válido: {metodo_pago}"}), 400
        metodo_pago_id = row[0]

        cursor.execute("""
            INSERT INTO direcciones_cliente 
            (cliente_id, nombre_destinatario, calle, numero_ext, numero_int, colonia,
             codigo_postal, ciudad, estado, telefono, referencia, activo, creado_en)
            OUTPUT INSERTED.id
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?)
        """, (
            cliente_id,
            direccion.get("nombre_destinatario"),
            direccion.get("calle"),
            direccion.get("numero_ext"),
            direccion.get("numero_int"),
            direccion.get("colonia"),
            direccion.get("codigo_postal"),
            direccion.get("ciudad"),
            direccion.get("estado"),
            direccion.get("telefono"),
            direccion.get("referencia", ""),
            datetime.datetime.now()
        ))
        direccion_id = int(cursor.fetchone()[0])

        cursor.execute("""
            INSERT INTO ventas (cliente_id, usuario_id, metodo_pago_id, subtotal, descuento, total, estado, notas, creado_en)
            OUTPUT INSERTED.id
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, (
            cliente_id,
            usuario_id,
            metodo_pago_id,
            subtotal,
            descuento,
            total,
            "pendiente",
            data.get("notas"),
            datetime.datetime.now()
        ))
        venta_id = int(cursor.fetchone()[0])

        cursor.execute("""
            INSERT INTO envios (
                venta_id,
                direccion_envio_id,
                direccion_entrega,
                estado_envio,
                guia_envio,
                fecha_envio,
                fecha_entrega,
                notas,
                empresa_envio,
                numero_guia,
                creado_en,
                actualizado_en
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, (
            venta_id,
            direccion_id,
            f"{direccion.get('calle', '')} {direccion.get('numero_ext', '')}, {direccion.get('colonia', '')}, {direccion.get('ciudad', '')}",
            "pendiente",
            None,
            datetime.datetime.now(),
            None,
            data.get("notas", ""),
            "Por definir",
            None,
            datetime.datetime.now(),
            datetime.datetime.now()
        ))

        cursor.execute("""
            INSERT INTO pagos (venta_id, metodo, referencia, token, monto, fecha)
            VALUES (?, ?, ?, ?, ?, ?)
        """, (
            venta_id,
            metodo_pago,
            data.get("referencia", "REF_TEST"),
            data.get("token", "tok_test"),
            total,
            datetime.datetime.now()
        ))

        for item in items:
            required_item_fields = ["inventario_id", "cantidad", "precio_unitario"]
            for f in required_item_fields:
                if f not in item:
                    return jsonify({"ok": False, "msg": f"Item sin campo requerido: {f}"}), 400

            cursor.execute("SELECT cantidad FROM inventario WHERE id = ?", (item["inventario_id"],))
            stock_row = cursor.fetchone()
            if not stock_row:
                return jsonify({"ok": False, "msg": f"Inventario no válido: {item['inventario_id']}"}), 400

            stock_actual = stock_row[0]
            if stock_actual < item["cantidad"]:
                conn.rollback()
                return jsonify({"ok": False, "msg": f"Stock insuficiente para inventario {item['inventario_id']}"}), 400

            cursor.execute("""
                INSERT INTO venta_detalle (venta_id, inventario_id, cantidad, precio_unitario, descuento_unitario, id_color)
                VALUES (?, ?, ?, ?, ?, ?)
            """, (
                venta_id,
                item["inventario_id"],
                item["cantidad"],
                item["precio_unitario"],
                item.get("descuento_unitario", 0),
                item.get("id_color") or item.get("colorId")
            ))

            cursor.execute("""
                UPDATE inventario
                SET cantidad = cantidad - ?
                WHERE id = ?
            """, (item["cantidad"], item["inventario_id"]))

        conn.commit()
        return jsonify({
            "ok": True,
            "msg": "Checkout completado correctamente",
            "venta_id": venta_id,
            "direccion_id": direccion_id
        }), 201

    except Exception as e:
        conn.rollback()
        return jsonify({"ok": False, "msg": str(e)}), 400

    finally:
        cursor.close()
        conn.close()


def obtener_pedidos_usuario(id_usuario):
    conn = None
    cursor = None
    try:
        conn = get_connection()
        cursor = conn.cursor()

        cursor.execute("""
            SELECT v.id, v.creado_en, v.total, e.estado_envio
            FROM ventas v
            JOIN envios e ON v.id = e.venta_id
            WHERE v.usuario_id = ?
            ORDER BY v.creado_en DESC
        """, (id_usuario,))

        pedidos = []
        for venta in cursor.fetchall():
            venta_id = venta[0]
            cursor.execute("""
                SELECT p.nombre, d.cantidad, d.precio_unitario
                FROM venta_detalle d
                JOIN inventario i ON d.inventario_id = i.id
                JOIN productos p ON i.producto_id = p.id
                WHERE d.venta_id = ?
            """, (venta_id,))
            productos = [
                {"nombre": r[0], "cantidad": r[1], "precio_unitario": float(r[2])}
                for r in cursor.fetchall()
            ]

            pedidos.append({
                "venta_id": venta_id,
                "fecha": venta[1].strftime("%Y-%m-%d %H:%M") if hasattr(venta[1], 'strftime') else venta[1],
                "total": float(venta[2]) if venta[2] is not None else None,
                "estado_envio": venta[3],
                "productos": productos
            })

        return jsonify({"ok": True, "pedidos": pedidos})
    except Exception as e:
        return jsonify({"ok": False, "msg": str(e)}), 500
    finally:
        if cursor:
            cursor.close()
        if conn:
            conn.close()


def get_inventario_id():
    if request.method == "OPTIONS":
        response = jsonify({"ok": True, "msg": "Preflight OK"})
        response.headers.add("Access-Control-Allow-Origin", "*")
        response.headers.add("Access-Control-Allow-Headers", "Content-Type, Authorization")
        response.headers.add("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        return response, 200

    data = request.get_json()
    producto_id = data.get("producto_id")
    color_hex = data.get("color_hex")
    talla = data.get("talla")

    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("""
            SELECT 
                i.id AS inventario_id,
                c.id AS color_id
            FROM inventario i
            INNER JOIN colores c ON i.color_id = c.id
            INNER JOIN tallas t ON i.talla_id = t.id
            WHERE i.producto_id = ? AND c.codigo_hex = ? AND t.talla = ?
        """, (producto_id, color_hex, talla))
        row = cursor.fetchone()

        if not row:
            return jsonify({"ok": False, "msg": "No se encontró inventario"}), 404

        inventario_id, color_id = row
        return jsonify({
            "ok": True,
            "inventario_id": inventario_id,
            "color_id": color_id
        }), 200

    except Exception as e:
        return jsonify({"ok": False, "msg": str(e)}), 500

    finally:
        cursor.close()
        conn.close()
