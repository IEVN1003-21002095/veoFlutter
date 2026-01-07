import pyodbc
from app.config import Config

def get_connection():
    conn_str = (
        f"DRIVER={{{Config.SQL_DRIVER}}};"
        f"SERVER={Config.SQL_SERVER};"
        f"DATABASE={Config.SQL_DATABASE};"
        f"Trusted_Connection=yes;"
        f"Encrypt={Config.SQL_ENCRYPT};"
        f"TrustServerCertificate={Config.SQL_TRUST_SERVER_CERTIFICATE};"
    )
    return pyodbc.connect(conn_str)
