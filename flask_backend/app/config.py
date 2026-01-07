# flask_backend/config.py
import os

class Config:
    SQL_SERVER = os.getenv("SQL_SERVER", "MAMI")
    SQL_DATABASE = os.getenv("SQL_DATABASE", "VeoDatabase")
    SQL_USERNAME = os.getenv("SQL_USERNAME", "")  # Vacío para Windows Auth
    SQL_PASSWORD = os.getenv("SQL_PASSWORD", "")
    SQL_DRIVER = os.getenv("SQL_DRIVER", "ODBC Driver 17 for SQL Server")
    SQL_ENCRYPT = os.getenv("SQL_ENCRYPT", "yes")
    SQL_TRUST_SERVER_CERTIFICATE = os.getenv("SQL_TRUST_SERVER_CERTIFICATE", "yes")
    # JWT settings
    JWT_SECRET_KEY = os.getenv("JWT_SECRET_KEY", "super-secret-key")
    JWT_ACCESS_TOKEN_EXPIRES = int(os.getenv("JWT_ACCESS_TOKEN_EXPIRES", 900))
    JWT_REFRESH_TOKEN_EXPIRES = int(os.getenv("JWT_REFRESH_TOKEN_EXPIRES", 2592000))
