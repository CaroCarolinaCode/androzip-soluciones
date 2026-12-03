import mysql.connector

def get_db_connection():
    connection = mysql.connector.connect(
        host='localhost',
        user='root',       # Ajusta según tu usuario de MySQL/XAMPP
        password='',       # Ajusta tu contraseña si tienes una
        database='androzip_db'
    )
    return connection