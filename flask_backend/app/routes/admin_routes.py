from flask import Blueprint, Response
import io
import pandas as pd
from app.controllers.admin_controller import (
    listar_usuarios,
    analytics_sales_by_day,
    analytics_top_products,
    admin_export_usuarios,
    admin_export_productos,
    admin_export_ventas,
    admin_inventario_list,
    admin_inventario_update,
    admin_inventario_low_stock,
    promote_usuario,
    admin_productos,
    admin_producto_modify,
    admin_list_ventas,
    admin_venta_detail,
    admin_dashboard,
)
from app.utils.security import admin_required

admin_bp = Blueprint("admin", __name__, url_prefix="/api/admin")


@admin_bp.route("/usuarios", methods=["GET"])
@admin_required
def listar_usuarios_route():
    return listar_usuarios()


# -------------------- Analítica --------------------
@admin_bp.route('/analytics/sales-by-day', methods=['GET'])
@admin_required
def analytics_sales_by_day_route():
    return analytics_sales_by_day()


@admin_bp.route('/analytics/top-products', methods=['GET'])
@admin_required
def analytics_top_products_route():
    return analytics_top_products()


# -------------------- Export CSV --------------------
def df_to_csv_response(df: pd.DataFrame, filename: str):
    # kept for compatibility; controller also provides df_to_csv_response
    buf = io.StringIO()
    df.to_csv(buf, index=False)
    buf.seek(0)
    return Response(buf.getvalue(), mimetype='text/csv', headers={"Content-Disposition": f"attachment;filename={filename}"})


@admin_bp.route('/export/usuarios', methods=['GET'])
@admin_required
def admin_export_usuarios_route():
    return admin_export_usuarios()


@admin_bp.route('/export/productos', methods=['GET'])
@admin_required
def admin_export_productos_route():
    return admin_export_productos()


@admin_bp.route('/export/ventas', methods=['GET'])
@admin_required
def admin_export_ventas_route():
    return admin_export_ventas()


# -------------------- Inventario --------------------
@admin_bp.route('/inventario', methods=['GET'])
@admin_required
def admin_inventario_list_route():
    return admin_inventario_list()


@admin_bp.route('/inventario/<int:inventario_id>', methods=['PUT'])
@admin_required
def admin_inventario_update_route(inventario_id):
    return admin_inventario_update(inventario_id)


@admin_bp.route('/inventario/low-stock', methods=['GET'])
@admin_required
def admin_inventario_low_stock_route():
    return admin_inventario_low_stock()


@admin_bp.route('/usuarios/<int:usuario_id>/promote', methods=['POST'])
@admin_required
def promote_usuario_route(usuario_id):
    return promote_usuario(usuario_id)


@admin_bp.route('/productos', methods=['GET', 'POST'])
@admin_required
def admin_productos_route():
    from flask import request
    if request.method == 'GET':
        return admin_productos(method='GET')
    else:
        return admin_productos(method='POST')


@admin_bp.route('/productos/<int:producto_id>', methods=['PUT', 'DELETE'])
@admin_required
def admin_producto_modify_route(producto_id):
    from flask import request
    if request.method == 'DELETE':
        return admin_producto_modify(producto_id, method='DELETE')
    else:
        return admin_producto_modify(producto_id, method='PUT')


@admin_bp.route('/ventas', methods=['GET'])
@admin_required
def admin_list_ventas_route():
    return admin_list_ventas()


@admin_bp.route('/ventas/<int:venta_id>', methods=['GET'])
@admin_required
def admin_venta_detail_route(venta_id):
    return admin_venta_detail(venta_id)


@admin_bp.route('/dashboard', methods=['GET'])
@admin_required
def admin_dashboard_route():
    return admin_dashboard()
