import mysql.connector
from flask import Flask, render_template, request, redirect, url_for, session, flash
from db_config import get_db_connection

app = Flask(__name__)
app.secret_key = 'clave_secreta_androzip_2026'

@app.route('/')
def inicio():
    if 'usuario_id' in session:
        return redirect(url_for('dashboard'))
    return redirect(url_for('login'))

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        email = request.form['email']
        password = request.form['password']
        
        try:
            conn = get_db_connection()
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT * FROM usuarios WHERE email = %s", (email,))
            usuario = cursor.fetchone()
            cursor.close()
            conn.close()

            if usuario and usuario['password_hash'] == password:
                session['usuario_id'] = usuario['id']
                session['nombre'] = usuario['nombre']
                flash('¡Bienvenido a Androzip Soluciones!', 'exito')
                return redirect(url_for('dashboard'))
            else:
                flash('Correo o contraseña incorrectos', 'error')
        except Exception as e:
            flash(f'Error de conexión con la base de datos: {e}', 'error')

    return render_template('login.html')

@app.route('/dashboard')
def dashboard():
    if 'usuario_id' not in session:
        return redirect(url_for('login'))
    
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT COUNT(*) AS total_clientes FROM clientes")
        clientes_count = cursor.fetchone()['total_clientes']
        
        cursor.execute("SELECT COUNT(*) AS total_ordenes FROM ordenes_servicio WHERE estado != 'Entregado'")
        ordenes_activas = cursor.fetchone()['total_ordenes']
        cursor.close()
        conn.close()
    except Exception:
        clientes_count = 0
        ordenes_activas = 0

    return render_template('dashboard.html', clientes=clientes_count, ordenes=ordenes_activas)

@app.route('/clientes', methods=['GET', 'POST'])
def clientes():
    if 'usuario_id' not in session:
        return redirect(url_for('login'))
        
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        if request.method == 'POST':
            documento = request.form['documento']
            nombre = request.form['nombre']
            telefono = request.form['telefono']
            email = request.form.get('email')
            direccion = request.form.get('direccion')

            cursor.execute(
                "INSERT INTO clientes (documento, nombre, telefono, email, direccion) VALUES (%s, %s, %s, %s, %s)",
                (documento, nombre, telefono, email, direccion)
            )
            conn.commit()
            flash("Cliente registrado exitosamente.", "exito")

        cursor.execute("SELECT * FROM clientes ORDER BY id DESC")
        lista_clientes = cursor.fetchall()
        cursor.close()
        conn.close()
    except mysql.connector.Error as err:
        flash(f"Error al procesar la solicitud: {err}", "error")
        lista_clientes = []

    return render_template('clientes.html', clientes=lista_clientes)

@app.route('/ordenes', methods=['GET', 'POST'])
def ordenes():
    if 'usuario_id' not in session:
        return redirect(url_for('login'))

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    if request.method == 'POST':
        cliente_id = request.form['cliente_id']
        marca = request.form['marca']
        modelo = request.form['modelo']
        imei = request.form.get('imei')
        falla_reportada = request.form['falla_reportada']
        costo = request.form.get('costo', 0)

        try:
            # 1. Registrar el celular
            cursor.execute(
                "INSERT INTO celulares (cliente_id, marca, modelo, imei_sn) VALUES (%s, %s, %s, %s)",
                (cliente_id, marca, modelo, imei)
            )
            celular_id = cursor.lastrowid

            # 2. Registrar la orden de servicio con su costo
            cursor.execute(
                "INSERT INTO ordenes_servicio (celular_id, falla_reportada, costo, estado) VALUES (%s, %s, %s, 'Recibido')",
                (celular_id, falla_reportada, costo)
            )
            conn.commit()
            flash("Orden de servicio registrada exitosamente.", "exito")
        except mysql.connector.Error as err:
            conn.rollback()
            flash(f"Error al registrar la orden: {err}", "error")

    # Obtener lista de clientes para el dropdown
    cursor.execute("SELECT id, nombre, documento FROM clientes ORDER BY nombre ASC")
    clientes = cursor.fetchall()

    # Obtener lista de órdenes registradas incluyendo el costo
    cursor.execute("""
        SELECT o.id, c.nombre AS cliente_nombre, cel.marca, cel.modelo, o.falla_reportada, o.costo, o.estado
        FROM ordenes_servicio o
        JOIN celulares cel ON o.celular_id = cel.id
        JOIN clientes c ON cel.cliente_id = c.id
        ORDER BY o.id DESC
    """)
    lista_ordenes = cursor.fetchall()

    cursor.close()
    conn.close()

    return render_template('ordenes.html', clientes=clientes, lista_ordenes=lista_ordenes)

@app.route('/logout')
def logout():
    session.clear()
    return redirect(url_for('login'))

if __name__ == '__main__':
    app.run(debug=True)