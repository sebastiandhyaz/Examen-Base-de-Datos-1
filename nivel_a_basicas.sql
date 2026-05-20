-- ============================================================
-- NIVEL A – CONSULTAS BÁSICAS
-- (SELECT, WHERE, ORDER BY, LIMIT)
-- ============================================================
USE libreria;

-- ──────────────────────────────────────────────────────────────
-- A1. Mostrar todos los libros disponibles en la librería.
-- ──────────────────────────────────────────────────────────────
SELECT * FROM libros;
-- Resultado: Devuelve las 12 filas con toda la información de cada libro.

-- ──────────────────────────────────────────────────────────────
-- A2. Listar nombre y apellido de todos los clientes
--     ordenados alfabéticamente por apellido.
-- ──────────────────────────────────────────────────────────────
SELECT nombre, apellido
FROM clientes
ORDER BY apellido ASC;
-- Resultado: 7 clientes ordenados de Fernández a Sánchez.

-- ──────────────────────────────────────────────────────────────
-- A3. Obtener los libros cuyo precio sea mayor a $20.00.
-- ──────────────────────────────────────────────────────────────
SELECT titulo, precio
FROM libros
WHERE precio > 20.00
ORDER BY precio DESC;
-- Resultado: Libros como La fiesta del chivo (23.40),
--            Cien años de soledad (22.50), La casa de los espíritus (21.00),
--            Rayuela (20.10).

-- ──────────────────────────────────────────────────────────────
-- A4. Mostrar los 5 libros más caros de la tienda.
-- ──────────────────────────────────────────────────────────────
SELECT titulo, precio
FROM libros
ORDER BY precio DESC
LIMIT 5;
-- Resultado: Los 5 libros con mayor precio, encabezados por
--            La fiesta del chivo (23.40).

-- ──────────────────────────────────────────────────────────────
-- A5. Buscar todos los libros del autor con id_autor = 1
--     (Gabriel García Márquez).
-- ──────────────────────────────────────────────────────────────
SELECT titulo, precio, stock
FROM libros
WHERE id_autor = 1;
-- Resultado: "Cien años de soledad" y
--            "El amor en los tiempos del cólera".

-- ──────────────────────────────────────────────────────────────
-- A6. Listar empleados cuyo salario sea menor a $1800.
-- ──────────────────────────────────────────────────────────────
SELECT nombre, apellido, cargo, salario
FROM empleados
WHERE salario < 1800
ORDER BY salario ASC;
-- Resultado: Andrés Delgado (1500) y Fernanda Ríos (1600).

-- ──────────────────────────────────────────────────────────────
-- A7. Obtener las ventas realizadas en el mes de abril de 2024.
-- ──────────────────────────────────────────────────────────────
SELECT id_venta, fecha_venta, metodo_pago, total
FROM ventas
WHERE fecha_venta BETWEEN '2024-04-01' AND '2024-04-30 23:59:59';
-- Resultado: Venta 6 (01-abr, $39.70) y Venta 7 (18-abr, $15.60).

-- ──────────────────────────────────────────────────────────────
-- A8. Mostrar los proveedores de México.
-- ──────────────────────────────────────────────────────────────
SELECT nombre_empresa, contacto, telefono
FROM proveedores
WHERE pais = 'México';
-- Resultado: "Distribuidora Iberoamericana" con contacto Luis Mendoza.

-- ──────────────────────────────────────────────────────────────
-- A9. Listar los libros publicados antes del año 1960.
-- ──────────────────────────────────────────────────────────────
SELECT titulo, fecha_publicacion
FROM libros
WHERE fecha_publicacion < '1960-01-01'
ORDER BY fecha_publicacion ASC;
-- Resultado: Veinte poemas de amor (1924), Ficciones (1944),
--            El Aleph (1949), Canto general (1950).

-- ──────────────────────────────────────────────────────────────
-- A10. Obtener las categorías disponibles ordenadas por nombre.
-- ──────────────────────────────────────────────────────────────
SELECT id_categoria, nombre
FROM categorias
ORDER BY nombre ASC;
-- Resultado: 7 categorías: Biografía, Ciencia Ficción, Cuento,
--            Ensayo, Historia, Novela, Poesía.

-- ──────────────────────────────────────────────────────────────
-- A11. Mostrar los pedidos a proveedores que están pendientes.
-- ──────────────────────────────────────────────────────────────
SELECT id_pedido, id_proveedor, cantidad, fecha_pedido, estado
FROM pedidos_proveedor
WHERE estado = 'Pendiente';
-- Resultado: 3 pedidos pendientes (ids 7, 8, 9).

-- ──────────────────────────────────────────────────────────────
-- A12. Listar los clientes registrados en 2024, mostrando
--      nombre completo y fecha de registro.
-- ──────────────────────────────────────────────────────────────
SELECT CONCAT(nombre, ' ', apellido) AS nombre_completo,
       fecha_registro
FROM clientes
WHERE fecha_registro >= '2024-01-01'
ORDER BY fecha_registro ASC;
-- Resultado: Roberto Sánchez Morales (2024-01-12) y
--            Valentina Herrera Castro (2024-02-28).
