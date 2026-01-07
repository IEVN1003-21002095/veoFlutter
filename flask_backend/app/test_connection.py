# flask_backend/app/test_connection.py

import sys
import os
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from db import get_connection  # ✅ Importa directamente desde app/db.py

try:
    conn = get_connection()
    print("✅ Conexión exitosa a SQL Server")
    conn.close()
except Exception as e:
    print(f"❌ Fallo al conectar: {e}")
