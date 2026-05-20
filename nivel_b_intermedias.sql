-- ============================================================
-- NIVEL B – CONSULTAS INTERMEDIAS
-- (JOIN, GROUP BY, HAVING, funciones agregadas)
-- ============================================================
USE libreria;

-- ──────────────────────────────────────────────────────────────
-- B1. Mostrar cada libro con el nombre de su autor.
-- ──────────────────────────────────────────────────────────────
SELECT l.titulo,
       CONCAT(a.nombre, ' ', a.apellido) AS autor,
       l.precio
FROM libros l
INNER JOIN autores a ON l.id_autor = a.id_autor
ORDER BY a.apellido, l.titulo;
-- Resultado: 12 filas mostrando cada libro junto al nombre
--            completo de su autor, ordenados por apellido del autor.

-- ──────────────────────────────────────────────────────────────
-- B2. Contar cuántos libros tiene cada categoría.
-- ──────────────────────────────────────────────────────────────
SELECT c.nombre AS categoria,
       COUNT(l.id_libro) AS total_libros
FROM categorias c
LEFT JOIN libros l ON c.id_categoria = l.id_categoria
GROUP BY c.nombre
ORDER BY total_libros DESC;
-- Resultado: Novela (7), Cuento (2), Poesía (2), Ensayo (0),
--            Historia (0), etc.

-- ──────────────────────────────────────────────────────────────
-- B3. Calcular el total de ventas por método de pago.
-- ──────────────────────────────────────────────────────────────
SELECT metodo_pago,
       COUNT(*) AS num_ventas,
       SUM(total) AS monto_total
FROM ventas
GROUP BY metodo_pago
ORDER BY monto_total DESC;
-- Resultado: Tarjeta (4 ventas, ~$179.00), Efectivo (4 ventas, ~$81.60),
--            Transferencia (2 ventas, ~$106.55).

-- ──────────────────────────────────────────────────────────────
-- B4. Mostrar los empleados junto con la cantidad de ventas
--     que ha realizado cada uno.
-- ──────────────────────────────────────────────────────────────
SELECT CONCAT(e.nombre, ' ', e.apellido) AS empleado,
       e.cargo,
       COUNT(v.id_venta) AS ventas_realizadas
FROM empleados e
LEFT JOIN ventas v ON e.id_empleado = v.id_empleado
GROUP BY e.id_empleado
ORDER BY ventas_realizadas DESC;
-- Resultado: Sandra Vega (4 ventas), Diego Paredes (3),
--            Camila Núñez (3), Javier 0, Fernanda 0, Andrés 0.

-- ──────────────────────────────────────────────────────────────
-- B5. Obtener el promedio de precio de los libros por editorial.
-- ──────────────────────────────────────────────────────────────
SELECT ed.nombre AS editorial,
       ROUND(AVG(l.precio), 2) AS precio_promedio,
       COUNT(l.id_libro) AS num_libros
FROM editoriales ed
INNER JOIN libros l ON ed.id_editorial = l.id_editorial
GROUP BY ed.id_editorial
ORDER BY precio_promedio DESC;
-- Resultado: Promedio por editorial, p.ej. Alfaguara ~$21.65,
--            Planeta ~$20.00, etc.

-- ──────────────────────────────────────────────────────────────
-- B6. Mostrar los autores que tienen más de 1 libro registrado.
-- ──────────────────────────────────────────────────────────────
SELECT CONCAT(a.nombre, ' ', a.apellido) AS autor,
       COUNT(l.id_libro) AS total_libros
FROM autores a
INNER JOIN libros l ON a.id_autor = l.id_autor
GROUP BY a.id_autor
HAVING COUNT(l.id_libro) > 1
ORDER BY total_libros DESC;
-- Resultado: García Márquez (2), Vargas Llosa (2),
--            Borges (2), Neruda (2).

-- ──────────────────────────────────────────────────────────────
-- B7. Calcular el ingreso total de la librería por mes en 2024.
-- ──────────────────────────────────────────────────────────────
SELECT DATE_FORMAT(fecha_venta, '%Y-%m') AS mes,
       COUNT(*) AS num_ventas,
       SUM(total) AS ingreso_total
FROM ventas
WHERE YEAR(fecha_venta) = 2024
GROUP BY DATE_FORMAT(fecha_venta, '%Y-%m')
ORDER BY mes;
-- Resultado: Enero ~$74.00, Febrero ~$98.80, Marzo $20.10,
--            Abril ~$55.30, Mayo ~$95.55, Junio $23.40.

-- ──────────────────────────────────────────────────────────────
-- B8. Mostrar el libro más vendido (mayor cantidad total).
-- ──────────────────────────────────────────────────────────────
SELECT l.titulo,
       SUM(dv.cantidad) AS total_vendido
FROM detalles_venta dv
INNER JOIN libros l ON dv.id_libro = l.id_libro
GROUP BY dv.id_libro
ORDER BY total_vendido DESC
LIMIT 1;
-- Resultado: El libro con más unidades vendidas en total.

-- ──────────────────────────────────────────────────────────────
-- B9. Obtener el stock total valorizado de la librería
--     (stock × precio por libro).
-- ──────────────────────────────────────────────────────────────
SELECT SUM(stock) AS unidades_totales,
       SUM(stock * precio) AS valor_inventario
FROM libros;
-- Resultado: Suma de todas las unidades en stock y su valor
--            monetario total.

-- ──────────────────────────────────────────────────────────────
-- B10. Listar cada cliente con el total gastado en la librería.
-- ──────────────────────────────────────────────────────────────
SELECT CONCAT(c.nombre, ' ', c.apellido) AS cliente,
       COUNT(v.id_venta) AS compras,
       COALESCE(SUM(v.total), 0) AS total_gastado
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente
ORDER BY total_gastado DESC;
-- Resultado: Cada cliente con su número de compras y gasto
--            acumulado. María López aparece con 2 compras.

-- ──────────────────────────────────────────────────────────────
-- B11. Mostrar las editoriales y la cantidad total de unidades
--      en stock de sus libros.
-- ──────────────────────────────────────────────────────────────
SELECT ed.nombre AS editorial,
       SUM(l.stock) AS stock_total
FROM editoriales ed
INNER JOIN libros l ON ed.id_editorial = l.id_editorial
GROUP BY ed.id_editorial
HAVING SUM(l.stock) > 30
ORDER BY stock_total DESC;
-- Resultado: Editoriales con más de 30 unidades en stock total.

-- ──────────────────────────────────────────────────────────────
-- B12. Obtener el precio mínimo, máximo y promedio de los
--      libros agrupados por nacionalidad del autor.
-- ──────────────────────────────────────────────────────────────
SELECT a.nacionalidad,
       MIN(l.precio) AS precio_min,
       MAX(l.precio) AS precio_max,
       ROUND(AVG(l.precio), 2) AS precio_promedio
FROM libros l
INNER JOIN autores a ON l.id_autor = a.id_autor
GROUP BY a.nacionalidad
ORDER BY precio_promedio DESC;
-- Resultado: Estadísticas de precio agrupadas por nacionalidad:
--            Peruana, Colombiana, Chilena, Argentina, Mexicana.
