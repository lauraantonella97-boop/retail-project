-- =========================================================
-- PROYECTO RETAIL - PostgreSQL
-- Base de datos: retail_project
-- =========================================================

-- PASO 1: Ejecutar esta sentencia por separado desde una conexión
-- a otra base (por ejemplo, postgres). CREATE DATABASE no puede
-- ejecutarse dentro de una transacción.


-- PASO 2: Conectarse a la base retail_project y ejecutar desde aquí
-- el resto del archivo.

-- ---------------------------------------------------------
-- DDL: CREACIÓN DE TABLAS
-- ---------------------------------------------------------

CREATE TABLE clientes (
    cliente_id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    edad INTEGER NOT NULL,
    fecha_registro DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT chk_clientes_edad CHECK (edad >= 18 AND edad <= 100)
);

CREATE TABLE productos (
    producto_id SERIAL PRIMARY KEY,
    nombre VARCHAR(120) NOT NULL,
    categoria VARCHAR(60) NOT NULL,
    precio DECIMAL(12, 2) NOT NULL,
    stock INTEGER NOT NULL DEFAULT 0,
    CONSTRAINT chk_productos_precio CHECK (precio > 0),
    CONSTRAINT chk_productos_stock CHECK (stock >= 0)
);

-- La tabla ventas se crea última porque referencia a clientes y productos.
CREATE TABLE ventas (
    venta_id SERIAL PRIMARY KEY,
    cliente_id INTEGER NOT NULL,
    producto_id INTEGER NOT NULL,
    fecha_venta DATE NOT NULL DEFAULT CURRENT_DATE,
    cantidad INTEGER NOT NULL,
    precio_unitario DECIMAL(12, 2) NOT NULL,
    CONSTRAINT fk_ventas_clientes
        FOREIGN KEY (cliente_id) REFERENCES clientes(cliente_id),
    CONSTRAINT fk_ventas_productos
        FOREIGN KEY (producto_id) REFERENCES productos(producto_id),
    CONSTRAINT chk_ventas_cantidad CHECK (cantidad > 0),
    CONSTRAINT chk_ventas_precio CHECK (precio_unitario > 0)
);

-- ---------------------------------------------------------
-- DML: CARGA INICIAL DE DATOS
-- Los INSERT se ejecutan dentro de una transacción explícita.
-- ---------------------------------------------------------

BEGIN;

INSERT INTO clientes (nombre, email, edad, fecha_registro) VALUES
('Ana Torres', 'ana.torres@example.com', 29, '2026-01-10'),
('Bruno Diaz', 'bruno.diaz@example.com', 35, '2026-01-12'),
('Carla Mendez', 'carla.mendez@example.com', 42, '2026-02-01'),
('Diego Fernandez', 'diego.fernandez@example.com', 24, '2026-02-15'),
('Elena Ruiz', 'elena.ruiz@example.com', 31, '2026-03-03');

INSERT INTO productos (nombre, categoria, precio, stock) VALUES
('Auriculares Bluetooth', 'Tecnologia', 45000.00, 30),
('Teclado mecanico', 'Tecnologia', 78000.00, 20),
('Silla ergonomica', 'Muebles', 185000.00, 12),
('Escritorio compacto', 'Muebles', 220000.00, 8),
('Botella termica', 'Accesorios', 18000.00, 50);

INSERT INTO ventas (cliente_id, producto_id, fecha_venta, cantidad, precio_unitario) VALUES
(1, 1, '2026-03-10', 1, 45000.00),
(2, 2, '2026-03-11', 1, 78000.00),
(3, 3, '2026-03-12', 2, 185000.00),
(4, 5, '2026-03-13', 3, 18000.00),
(5, 4, '2026-03-14', 1, 220000.00),
(1, 5, '2026-03-15', 1, 18000.00); -- Registro de prueba para eliminar.

COMMIT;

-- ---------------------------------------------------------
-- DML: MANTENIMIENTO
-- ---------------------------------------------------------

-- UPDATE masivo: aumentar un 10% el precio de los productos
-- pertenecientes a la categoría Accesorios.
-- SELECT previo para verificar las filas afectadas.
SELECT producto_id, nombre, categoria, precio
FROM productos
WHERE categoria = 'Accesorios';

UPDATE productos
SET precio = ROUND(precio * 1.10, 2)
WHERE categoria = 'Accesorios';

-- DELETE: eliminar únicamente la venta de prueba (venta_id = 6).
-- SELECT previo para confirmar el registro que se eliminará.
SELECT venta_id, cliente_id, producto_id, fecha_venta, cantidad
FROM ventas
WHERE venta_id = 6;

DELETE FROM ventas
WHERE venta_id = 6;
SELECT 'clientes' AS tabla, COUNT(*) AS registros FROM clientes
UNION ALL
SELECT 'productos', COUNT(*) FROM productos
UNION ALL
SELECT 'ventas', COUNT(*) FROM ventas;