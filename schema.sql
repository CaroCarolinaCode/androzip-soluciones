CREATE DATABASE IF NOT EXISTS androzip_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE androzip_db;

-- Tabla de Usuarios
CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    rol ENUM('administrador', 'tecnico') DEFAULT 'administrador',
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Clientes
CREATE TABLE IF NOT EXISTS clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    documento VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    direccion VARCHAR(150),
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Celulares
CREATE TABLE IF NOT EXISTS celulares (
    id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    imei_sn VARCHAR(50) UNIQUE,
    tipo_sistema ENUM('Android', 'Apple', 'Otro') NOT NULL,
    FOREIGN KEY (cliente_id) REFERENCES clientes(id) ON DELETE CASCADE
);

-- Tabla de Órdenes de Servicio
CREATE TABLE IF NOT EXISTS ordenes_servicio (
    id INT AUTO_INCREMENT PRIMARY KEY,
    celular_id INT NOT NULL,
    falla_reportada TEXT NOT NULL,
    diagnostico TEXT,
    reparacion_realizada TEXT,
    costo DECIMAL(10,2) DEFAULT 0.00,
    costo_estimado DECIMAL(10,2) DEFAULT 0.00,
    estado ENUM('Recibido', 'En Diagnóstico', 'En Reparación', 'Listo', 'Entregado', 'Cancelado') DEFAULT 'Recibido',
    fecha_ingreso TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_entrega DATETIME NULL,
    FOREIGN KEY (celular_id) REFERENCES celulares(id) ON DELETE CASCADE
);

-- Carga inicial de Administrador
INSERT INTO usuarios (nombre, email, password_hash, rol) VALUES
('Administrador Principal', 'admin@androzip.com', 'admin123', 'administrador')
ON DUPLICATE KEY UPDATE id=id;

-- Registro inicial de clientes
INSERT INTO clientes (documento, nombre, telefono, email, direccion) VALUES
('1010123456', 'Carlos Mendoza', '3001234567', 'carlos.mendoza@gmail.com', 'Calle 10 #15-20'),
('1020654321', 'María Gómez', '3159876543', 'maria.gomez@gmail.com', 'Carrera 5 #8-12'),
('1030987654', 'Andrés López', '3104567890', 'andres.lopez@gmail.com', 'Avenida 19 #45-10'),
('1040112233', 'Laura Rodríguez', '3201112233', 'laura.rodriguez@gmail.com', 'Calle 72 #11-40'),
('1050445566', 'Javier Martínez', '3014445566', 'javier.martinez@gmail.com', 'Carrera 15 #33-08'),
('1060778899', 'Diana Torres', '3187778899', 'diana.torres@gmail.com', 'Calle 45 #22-15'),
('1070998877', 'Fernando Vargas', '3029998877', 'fernando.vargas@gmail.com', 'Diagonal 80 #10-05'),
('1080332211', 'Camila Morales', '3133332211', 'camila.morales@gmail.com', 'Transversal 25 #50-30');

-- Dispositivos registrados
INSERT INTO celulares (cliente_id, marca, modelo, imei_sn, tipo_sistema) VALUES
(1, 'Samsung', 'Galaxy S21', '356987123456789', 'Android'),
(2, 'Apple', 'iPhone 12', '012345678912345', 'Apple'),
(3, 'Xiaomi', 'Redmi Note 11', '864201357924680', 'Android'),
(4, 'Motorola', 'Moto G60', '359876123409876', 'Android'),
(5, 'Apple', 'iPhone 13 Pro', '998877665544332', 'Apple'),
(6, 'Samsung', 'Galaxy A53', '112233445566778', 'Android'),
(7, 'Huawei', 'P30 Lite', '556677889900112', 'Android'),
(8, 'Apple', 'iPhone XR', '778899001122334', 'Apple');

-- Órdenes de servicio registradas
INSERT INTO ordenes_servicio (celular_id, falla_reportada, diagnostico, costo, estado) VALUES
(1, 'Pantalla rota y no carga', 'Cambio de módulo display y pin de carga', 150000.00, 'En Reparación'),
(2, 'Batería se descarga rápido', 'Cambio de batería de salud al 70%', 90000.00, 'Listo'),
(3, 'No prende tras caída en agua', 'Mantenimiento preventivo por humedad', 60000.00, 'En Diagnóstico'),
(4, 'Altavoz distorsionado', 'Limpieza interna y cambio de parlante', 45000.00, 'Recibido'),
(5, 'Tapa trasera fisurada', 'Cambio de cristal trasero', 120000.00, 'Entregado'),
(6, 'Fallo en puerto de carga', 'Sustitución de flex de carga', 55000.00, 'En Reparación'),
(7, 'Cámara principal borrosa', 'Cambio de módulo de cámara trasera', 85000.00, 'Listo'),
(8, 'Olvidó código de desbloqueo', 'Restablecimiento de fábrica y restauración', 40000.00, 'Entregado');