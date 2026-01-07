from flask import request, jsonify, Response
from app.db import get_connection
import io
import pandas as pd
import numpy as np


def listar_usuarios():
    page = int(request.args.get("page", 1))
    per_page = int(request.args.get("per_page", 25))
    q = request.args.get("q", "")

    offset = (page - 1) * per_page

    conn = get_connection()
    cursor = conn.cursor()

    try:
        if q:
            like = f"%{q}%"
            cursor.execute("SELECT COUNT(*) FROM usuarios WHERE nombre LIKE ? OR correo LIKE ?", (like, like))
            total = cursor.fetchone()[0]
            cursor.execute("SELECT id, nombre, correo, rol, creado_en FROM usuarios WHERE nombre LIKE ? OR correo LIKE ? ORDER BY creado_en DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY", (like, like, offset, per_page))
        else:
            cursor.execute("SELECT COUNT(*) FROM usuarios", ())
            total = cursor.fetchone()[0]
            cursor.execute("SELECT id, nombre, correo, rol, creado_en FROM usuarios ORDER BY creado_en DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY", (offset, per_page))

        rows = cursor.fetchall()
        usuarios = [
            {"id": r[0], "nombre": r[1], "correo": r[2], "rol": r[3], "creado_en": r[4].strftime("%Y-%m-%d %H:%M") if hasattr(r[4], 'strftime') else r[4]} for r in rows
        ]

        return jsonify({"ok": True, "total": total, "page": page, "per_page": per_page, "usuarios": usuarios}), 200

    except Exception as e:
        return jsonify({"ok": False, "msg": str(e)}), 500

    finally:
        cursor.close()
        conn.close()


def analytics_sales_by_day():
    start = request.args.get('start')
    end = request.args.get('end')
    params = []
    sql = 'SELECT creado_en, total FROM ventas'
    if start and end:
        sql += ' WHERE creado_en BETWEEN ? AND ?'
        params = (start + ' 00:00:00', end + ' 23:59:59')
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute(sql, params)
        rows = cursor.fetchall()
        if not rows:
            return jsonify({'ok': True, 'series': []}), 200

        df = pd.DataFrame(rows, columns=['creado_en', 'total'])
        df['creado_en'] = pd.to_datetime(df['creado_en'])
        df['date'] = df['creado_en'].dt.date
        series = df.groupby('date')['total'].sum().reset_index()
        series['total'] = series['total'].astype(float)
        result = [{'date': str(r['date']), 'total': r['total']} for _, r in series.iterrows()]
        return jsonify({'ok': True, 'series': result}), 200
    except Exception as e:
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def analytics_top_products():
    limit = int(request.args.get('limit', 10))
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("""
            SELECT p.id, p.nombre, d.cantidad, d.precio_unitario
            FROM venta_detalle d
            JOIN inventario i ON d.inventario_id = i.id
            JOIN productos p ON i.producto_id = p.id
        """, ())
        rows = cursor.fetchall()
        if not rows:
            return jsonify({'ok': True, 'top': []}), 200

        df = pd.DataFrame(rows, columns=['producto_id', 'nombre', 'cantidad', 'precio_unitario'])
        df['cantidad'] = df['cantidad'].astype(int)
        df['revenue'] = df['cantidad'] * df['precio_unitario'].astype(float)
        agg = df.groupby(['producto_id', 'nombre']).agg({'cantidad': 'sum', 'revenue': 'sum'}).reset_index()
        agg = agg.sort_values('cantidad', ascending=False).head(limit)
        result = [{'producto_id': int(r['producto_id']), 'nombre': r['nombre'], 'cantidad_vendida': int(r['cantidad']), 'revenue': float(r['revenue'])} for _, r in agg.iterrows()]
        return jsonify({'ok': True, 'top': result}), 200
    except Exception as e:
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def df_to_csv_response(df: pd.DataFrame, filename: str):
    buf = io.StringIO()
    df.to_csv(buf, index=False)
    buf.seek(0)
    return Response(buf.getvalue(), mimetype='text/csv', headers={"Content-Disposition": f"attachment;filename={filename}"})


def admin_export_usuarios():
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute('SELECT id, nombre, correo, rol, creado_en FROM usuarios', ())
        rows = cursor.fetchall()
        df = pd.DataFrame(rows, columns=['id', 'nombre', 'correo', 'rol', 'creado_en'])
        return df_to_csv_response(df, 'usuarios.csv')
    except Exception as e:
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def admin_export_productos():
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute('SELECT id, nombre, descripcion, precio, activo FROM productos', ())
        rows = cursor.fetchall()
        df = pd.DataFrame(rows, columns=['id', 'nombre', 'descripcion', 'precio', 'activo'])
        return df_to_csv_response(df, 'productos.csv')
    except Exception as e:
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def admin_export_ventas():
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute('SELECT id, creado_en, total, estado, usuario_id FROM ventas', ())
        rows = cursor.fetchall()
        df = pd.DataFrame(rows, columns=['id', 'creado_en', 'total', 'estado', 'usuario_id'])
        return df_to_csv_response(df, 'ventas.csv')
    except Exception as e:
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def admin_inventario_list():
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("""
            SELECT i.id, p.id AS producto_id, p.nombre, c.codigo_hex, t.talla, i.cantidad
            FROM inventario i
            LEFT JOIN productos p ON i.producto_id = p.id
            LEFT JOIN colores c ON i.color_id = c.id
            LEFT JOIN tallas t ON i.talla_id = t.id
            ORDER BY p.nombre
        """, ())
        rows = cursor.fetchall()
        inventario = [
            {"inventario_id": r[0], "producto_id": r[1], "producto": r[2], "color_hex": r[3], "talla": r[4], "cantidad": int(r[5])}
            for r in rows
        ]
        return jsonify({"ok": True, "inventario": inventario}), 200
    except Exception as e:
        return jsonify({"ok": False, "msg": str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def admin_inventario_update(inventario_id):
    data = request.get_json() or {}
    action = data.get('action')
    cantidad = data.get('cantidad')
    if action not in ('set', 'add', 'remove') or cantidad is None:
        return jsonify({'ok': False, 'msg': 'Parámetros inválidos'}), 400

    conn = get_connection()
    cursor = conn.cursor()
    try:
        if action == 'set':
            cursor.execute('UPDATE inventario SET cantidad = ? WHERE id = ?', (cantidad, inventario_id))
        elif action == 'add':
            cursor.execute('UPDATE inventario SET cantidad = cantidad + ? WHERE id = ?', (cantidad, inventario_id))
        else:
            cursor.execute('UPDATE inventario SET cantidad = cantidad - ? WHERE id = ? AND cantidad >= ?', (cantidad, inventario_id, cantidad))

        conn.commit()
        return jsonify({'ok': True, 'msg': 'Stock actualizado'}), 200
    except Exception as e:
        if conn:
            conn.rollback()
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def admin_inventario_low_stock():
    threshold = int(request.args.get('threshold', 5))
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("""
            SELECT i.id, p.nombre, t.talla, c.codigo_hex, i.cantidad
            FROM inventario i
            LEFT JOIN productos p ON i.producto_id = p.id
            LEFT JOIN tallas t ON i.talla_id = t.id
            LEFT JOIN colores c ON i.color_id = c.id
            WHERE i.cantidad <= ?
            ORDER BY i.cantidad ASC
        """, (threshold,))
        rows = cursor.fetchall()
        items = [{"inventario_id": r[0], "producto": r[1], "talla": r[2], "color_hex": r[3], "cantidad": int(r[4])} for r in rows]
        return jsonify({'ok': True, 'threshold': threshold, 'items': items}), 200
    except Exception as e:
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def promote_usuario(usuario_id):
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("UPDATE usuarios SET rol = ? WHERE id = ?", ('admin', usuario_id))
        conn.commit()
        return jsonify({'ok': True, 'msg': 'Usuario promovido a admin'}), 200
    except Exception as e:
        if conn:
            conn.rollback()
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def admin_productos(method=None):
    conn = get_connection()
    cursor = conn.cursor()
    if method == 'GET':
        try:
            cursor.execute("SELECT id, nombre, descripcion, precio, activo FROM productos ORDER BY id DESC", ())
            rows = cursor.fetchall()
            productos = [{"id": r[0], "nombre": r[1], "descripcion": r[2], "precio": float(r[3]) if r[3] is not None else None, "activo": bool(r[4])} for r in rows]
            return jsonify({"ok": True, "productos": productos}), 200
        except Exception as e:
            return jsonify({"ok": False, "msg": str(e)}), 500
        finally:
            cursor.close()
            conn.close()
    else:
        data = request.get_json() or {}
        nombre = data.get('nombre')
        precio = data.get('precio', 0)
        descripcion = data.get('descripcion', '')
        activo = 1 if data.get('activo', True) else 0
        if not nombre:
            return jsonify({'ok': False, 'msg': 'Nombre es requerido'}), 400
        try:
            cursor.execute("""
                INSERT INTO productos (nombre, descripcion, precio, activo)
                OUTPUT INSERTED.id
                VALUES (?, ?, ?, ?)
            """, (nombre, descripcion, precio, activo))
            row = cursor.fetchone()
            prod_id = int(row[0]) if row and row[0] else None
            conn.commit()
            return jsonify({'ok': True, 'producto_id': prod_id}), 201
        except Exception as e:
            if conn:
                conn.rollback()
            return jsonify({'ok': False, 'msg': str(e)}), 500
        finally:
            cursor.close()
            conn.close()


def admin_producto_modify(producto_id, method=None):
    conn = get_connection()
    cursor = conn.cursor()
    if method == 'DELETE':
        try:
            cursor.execute("UPDATE productos SET activo = 0 WHERE id = ?", (producto_id,))
            conn.commit()
            return jsonify({'ok': True, 'msg': 'Producto desactivado'}), 200
        except Exception as e:
            if conn:
                conn.rollback()
            return jsonify({'ok': False, 'msg': str(e)}), 500
        finally:
            cursor.close()
            conn.close()
    else:
        data = request.get_json() or {}
        nombre = data.get('nombre')
        precio = data.get('precio')
        descripcion = data.get('descripcion')
        activo = data.get('activo')
        fields = []
        params = []
        if nombre is not None:
            fields.append('nombre = ?')
            params.append(nombre)
        if descripcion is not None:
            fields.append('descripcion = ?')
            params.append(descripcion)
        if precio is not None:
            fields.append('precio = ?')
            params.append(precio)
        if activo is not None:
            fields.append('activo = ?')
            params.append(1 if activo else 0)
        if not fields:
            return jsonify({'ok': False, 'msg': 'No hay campos para actualizar'}), 400
        params.append(producto_id)
        try:
            sql = f"UPDATE productos SET {', '.join(fields)} WHERE id = ?"
            cursor.execute(sql, tuple(params))
            conn.commit()
            return jsonify({'ok': True, 'msg': 'Producto actualizado'}), 200
        except Exception as e:
            if conn:
                conn.rollback()
            return jsonify({'ok': False, 'msg': str(e)}), 500
        finally:
            cursor.close()
            conn.close()


def admin_list_ventas():
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("""
            SELECT v.id, v.creado_en, v.total, v.estado, u.nombre, u.correo
            FROM ventas v
            LEFT JOIN usuarios u ON v.usuario_id = u.id
            ORDER BY v.creado_en DESC
        """, ())
        rows = cursor.fetchall()
        ventas = [{"id": r[0], "fecha": r[1].strftime('%Y-%m-%d %H:%M') if hasattr(r[1],'strftime') else r[1], "total": float(r[2]) if r[2] is not None else None, "estado": r[3], "cliente": {"nombre": r[4], "correo": r[5]}} for r in rows]
        return jsonify({'ok': True, 'ventas': ventas}), 200
    except Exception as e:
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def admin_venta_detail(venta_id):
    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("SELECT id, creado_en, total, estado, notas FROM ventas WHERE id = ?", (venta_id,))
        venta = cursor.fetchone()
        if not venta:
            return jsonify({'ok': False, 'msg': 'Venta no encontrada'}), 404

        cursor.execute("""
            SELECT p.nombre, d.cantidad, d.precio_unitario
            FROM venta_detalle d
            JOIN inventario i ON d.inventario_id = i.id
            JOIN productos p ON i.producto_id = p.id
            WHERE d.venta_id = ?
        """, (venta_id,))
        detalles = [{'nombre': r[0], 'cantidad': r[1], 'precio_unitario': float(r[2])} for r in cursor.fetchall()]

        return jsonify({'ok': True, 'venta': {'id': venta[0], 'fecha': venta[1].strftime('%Y-%m-%d %H:%M') if hasattr(venta[1],'strftime') else venta[1], 'total': float(venta[2]) if venta[2] is not None else None, 'estado': venta[3], 'notas': venta[4], 'detalles': detalles}}), 200
    except Exception as e:
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()


def admin_dashboard():
    """Return high-level metrics for admin dashboard."""
    conn = get_connection()
    cursor = conn.cursor()
    try:
        # Total users
        cursor.execute('SELECT COUNT(*) FROM usuarios', ())
        total_users = int(cursor.fetchone()[0] or 0)

        # Active products
        cursor.execute('SELECT COUNT(*) FROM productos WHERE activo = 1', ())
        total_products = int(cursor.fetchone()[0] or 0)

        # Orders today and revenue today
        cursor.execute("SELECT COUNT(*), ISNULL(SUM(total),0) FROM ventas WHERE CAST(creado_en AS DATE) = CAST(GETDATE() AS DATE)", ())
        row = cursor.fetchone()
        orders_today = int(row[0] or 0)
        revenue_today = float(row[1] or 0.0)

        # Low stock items (default threshold 5)
        cursor.execute('SELECT COUNT(*) FROM inventario WHERE cantidad <= ?', (5,))
        low_stock = int(cursor.fetchone()[0] or 0)

        # Pending orders (common variants)
        cursor.execute("SELECT COUNT(*) FROM ventas WHERE estado IN ('pendiente','pending','processing','por procesar')", ())
        pending_orders = int(cursor.fetchone()[0] or 0)

        # Top products (by quantity) - limit 5
        cursor.execute('''
            SELECT p.id, p.nombre, SUM(d.cantidad) AS total_qty, SUM(d.cantidad * d.precio_unitario) AS revenue
            FROM venta_detalle d
            JOIN inventario i ON d.inventario_id = i.id
            JOIN productos p ON i.producto_id = p.id
            GROUP BY p.id, p.nombre
            ORDER BY total_qty DESC
        ''', ())
        rows = cursor.fetchall()
        top = []
        for r in rows[:5]:
            top.append({
                'producto_id': int(r[0]),
                'nombre': r[1],
                'cantidad_vendida': int(r[2]) if r[2] is not None else 0,
                'revenue': float(r[3]) if r[3] is not None else 0.0
            })

        return jsonify({
            'ok': True,
            'total_users': total_users,
            'total_products': total_products,
            'orders_today': orders_today,
            'revenue_today': revenue_today,
            'low_stock_count': low_stock,
            'pending_orders': pending_orders,
            'top_products': top
        }), 200

    except Exception as e:
        return jsonify({'ok': False, 'msg': str(e)}), 500
    finally:
        cursor.close()
        conn.close()
