from flask import jsonify
from app.db import get_connection


def get_pedidos_por_usuario(usuario_id):
    connection = get_connection()
    cursor = connection.cursor()

    try:
        cursor.execute("""
            SELECT 
                v.id AS venta_id,
                v.fecha,
                v.total,
                v.subtotal,
                v.descuento,
                v.estado AS estado_venta,

                e.id AS envio_id,
                e.estado_envio,
                e.empresa_envio,
                e.numero_guia,
                e.fecha_envio,
                e.fecha_entrega,

                d.calle,
                d.colonia,
                d.ciudad,
                d.estado AS estado_direccion,
                d.codigo_postal,

                vd.id AS detalle_id,
                vd.cantidad,
                vd.precio_unitario,

                p.id AS producto_id,
                p.nombre AS producto_nombre,
                c.id AS color_id,
                c.color AS color_nombre,
                c.codigo_hex AS color_hex,
                t.talla AS talla_nombre,

                img.id AS imagen_id

            FROM ventas v
            LEFT JOIN envios e ON v.id = e.venta_id
            LEFT JOIN direcciones_cliente d ON e.direccion_envio_id = d.id
            LEFT JOIN venta_detalle vd ON v.id = vd.venta_id
            LEFT JOIN inventario i ON vd.inventario_id = i.id
            LEFT JOIN productos p ON i.producto_id = p.id
            LEFT JOIN colores c ON i.color_id = c.id
            LEFT JOIN tallas t ON i.talla_id = t.id
            LEFT JOIN (
                SELECT producto_id, color_id, MIN(id) AS id
                FROM imagenes_producto
                GROUP BY producto_id, color_id
            ) AS img ON img.producto_id = p.id AND img.color_id = c.id
            WHERE v.usuario_id = ?
            ORDER BY v.fecha DESC, vd.id ASC
        """, (usuario_id,))

        rows = cursor.fetchall()
        pedidos = {}

        for row in rows:
            venta_id = row.venta_id

            if venta_id not in pedidos:
                pedidos[venta_id] = {
                    "venta_id": venta_id,
                    "fecha": row.fecha,
                    "subtotal": row.subtotal,
                    "descuento": row.descuento,
                    "total": row.total,
                    "estado_venta": row.estado_venta,
                    "envio": {
                        "envio_id": row.envio_id,
                        "estado_envio": row.estado_envio,
                        "empresa_envio": row.empresa_envio,
                        "numero_guia": row.numero_guia,
                        "fecha_envio": row.fecha_envio,
                        "fecha_entrega": row.fecha_entrega,
                    },
                    "direccion": {
                        "calle": row.calle,
                        "colonia": row.colonia,
                        "ciudad": row.ciudad,
                        "estado": row.estado_direccion,
                        "codigo_postal": row.codigo_postal,
                    },
                    "detalle": []
                }

            if row.detalle_id is not None:
                imagen_url = None
                if row.imagen_id:
                    imagen_url = f"/api/productos/imagen/{row.imagen_id}"

                pedidos[venta_id]["detalle"].append({
                    "detalle_id": row.detalle_id,
                    "cantidad": row.cantidad,
                    "precio_unitario": row.precio_unitario,
                    "producto_id": row.producto_id,
                    "nombre": row.producto_nombre,
                    "color": {
                        "id": row.color_id,
                        "nombre": row.color_nombre,
                        "hex": row.color_hex
                    },
                    "talla": row.talla_nombre,
                    "imagen_url": imagen_url
                })

        return jsonify({
            "ok": True,
            "data": list(pedidos.values())
        }), 200

    except Exception as e:
        print("❌ Error al obtener pedidos:", e)
        return jsonify({"ok": False, "error": str(e)}), 500
    finally:
        cursor.close()
        connection.close()
