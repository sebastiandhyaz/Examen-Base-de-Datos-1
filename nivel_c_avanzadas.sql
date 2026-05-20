-- ============================================================
-- NIVEL C – CONSULTAS AVANZADAS
-- (Subconsultas, EXISTS, IN, consultas anidadas)
-- ============================================================
USE libreria;

-- ──────────────────────────────────────────────────────────────
-- C1. Obtener los libros cuyo precio es mayor al promedio
--     general de todos los libros.
-- ──────────────────────────────────────────────────────────────
SELECT titulo, precio
FROM libros
WHERE precio > (SELECT AVG(precio) FROM libros)
ORDER BY precio DESC;
-- Resultado: Libros con precio superior al promedio (~$18.27).
--            Incluye La fiesta del chivo, Cien años de soledad, etc.

-- ──────────────────────────────────────────────────────────────
-- C2. Mostrar los clientes que han comprado al menos un libro
--     de Gabriel García Márquez (id_autor = 1).
-- ──────────────────────────────────────────────────────────────
SELECT DISTINCT CONCAT(c.nombre, ' ', c.apellido) AS cliente
FROM clientes c
WHERE c.id_cliente IN (
    SELECT v.id_cliente
    FROM ventas v
    INNER JOIN detalles_venta dv ON v.id_venta = dv.id_venta
    INNER JOIN libros l ON dv.id_libro = l.id_libro
    WHERE l.id_autor = 1
);
-- Resultado: Clientes que compraron "Cien años de soledad" o
--            "El amor en los tiempos del cólera".

-- ──────────────────────────────────────────────────────────────
-- C3. Listar los autores que NO tienen ningún libro vendido.
-- ──────────────────────────────────────────────────────────────
SELECT CONCAT(a.nombre, ' ', a.apellido) AS autor
FROM autores a
WHERE NOT EXISTS (
    SELECT 1
    FROM libros l
    INNER JOIN detalles_venta dv ON l.id_libro = dv.id_libro
    WHERE l.id_autor = a.id_autor
);
-- Resultado: Autores cuyos libros nunca aparecen en detalles_venta.
--            Pablo Neruda y Laura Esquivel podrían no aparecer
--            si sus libros sí se vendieron; depende de los datos.

-- ──────────────────────────────────────────────────────────────
-- C4. Encontrar el cliente que más dinero ha gastado en total.
-- ──────────────────────────────────────────────────────────────
SELECT CONCAT(c.nombre, ' ', c.apellido) AS cliente,
       SUM(v.total) AS total_gastado
FROM clientes c
INNER JOIN ventas v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente
HAVING SUM(v.total) = (
    SELECT MAX(gasto)
    FROM (
        SELECT SUM(total) AS gasto
        FROM ventas
        GROUP BY id_cliente
    ) AS gastos_por_cliente
);
-- Resultado: El cliente con el mayor gasto acumulado.

-- ──────────────────────────────────────────────────────────────
-- C5. Mostrar libros que pertenecen a categorías con más de
--     2 libros registrados.
-- ──────────────────────────────────────────────────────────────
SELECT l.titulo, c.nombre AS categoria
FROM libros l
INNER JOIN categorias c ON l.id_categoria = c.id_categoria
WHERE l.id_categoria IN (
    SELECT id_categoria
    FROM libros
    GROUP BY id_categoria
    HAVING COUNT(*) > 2
);
-- Resultado: Todos los libros de la categoría "Novela" (tiene 7 libros).

-- ──────────────────────────────────────────────────────────────
-- C6. Obtener los proveedores que tienen pedidos pendientes
--     o enviados (sin entregar).
-- ──────────────────────────────────────────────────────────────
SELECT p.nombre_empresa, p.contacto
FROM proveedores p
WHERE EXISTS (
    SELECT 1
    FROM pedidos_proveedor pp
    WHERE pp.id_proveedor = p.id_proveedor
      AND pp.estado IN ('Pendiente', 'Enviado')
);
-- Resultado: Proveedores con al menos un pedido sin completar.

-- ──────────────────────────────────────────────────────────────
-- C7. Listar los libros cuyo stock es menor al promedio
--     de stock de su misma categoría.
-- ──────────────────────────────────────────────────────────────
SELECT l.titulo, l.stock, c.nombre AS categoria
FROM libros l
INNER JOIN categorias c ON l.id_categoria = c.id_categoria
WHERE l.stock < (
    SELECT AVG(l2.stock)
    FROM libros l2
    WHERE l2.id_categoria = l.id_categoria
);
-- Resultado: Libros con stock inferior al promedio de su categoría.
--            Subconsulta correlacionada que se evalúa por cada fila.

-- ──────────────────────────────────────────────────────────────
-- C8. Obtener los empleados que han atendido ventas por un
--     total superior a $50 en una sola transacción.
-- ──────────────────────────────────────────────────────────────
SELECT DISTINCT CONCAT(e.nombre, ' ', e.apellido) AS empleado
FROM empleados e
WHERE e.id_empleado IN (
    SELECT v.id_empleado
    FROM ventas v
    WHERE v.total > 50
);
-- Resultado: Empleados que procesaron al menos una venta > $50.

-- ──────────────────────────────────────────────────────────────
-- C9. Mostrar las editoriales cuyos libros tienen un precio
--     promedio superior al precio promedio general.
-- ──────────────────────────────────────────────────────────────
SELECT ed.nombre AS editorial,
       ROUND(AVG(l.precio), 2) AS precio_promedio
FROM editoriales ed
INNER JOIN libros l ON ed.id_editorial = l.id_editorial
GROUP BY ed.id_editorial
HAVING AVG(l.precio) > (SELECT AVG(precio) FROM libros);
-- Resultado: Editoriales cuyo promedio supera el promedio global.

-- ──────────────────────────────────────────────────────────────
-- C10. Encontrar los libros que nunca han sido pedidos
--      a ningún proveedor.
-- ──────────────────────────────────────────────────────────────
SELECT l.titulo, l.stock
FROM libros l
WHERE l.id_libro NOT IN (
    SELECT DISTINCT pp.id_libro
    FROM pedidos_proveedor pp
);
-- Resultado: Libros que no aparecen en la tabla pedidos_proveedor.

-- ──────────────────────────────────────────────────────────────
-- C11. Listar los clientes que han comprado más libros que
--      el promedio de libros por cliente.
-- ──────────────────────────────────────────────────────────────
SELECT CONCAT(c.nombre, ' ', c.apellido) AS cliente,
       SUM(dv.cantidad) AS libros_comprados
FROM clientes c
INNER JOIN ventas v ON c.id_cliente = v.id_cliente
INNER JOIN detalles_venta dv ON v.id_venta = dv.id_venta
GROUP BY c.id_cliente
HAVING SUM(dv.cantidad) > (
    SELECT AVG(total_libros)
    FROM (
        SELECT SUM(dv2.cantidad) AS total_libros
        FROM ventas v2
        INNER JOIN detalles_venta dv2 ON v2.id_venta = dv2.id_venta
        GROUP BY v2.id_cliente
    ) AS promedios
);
-- Resultado: Clientes que compraron más unidades que el promedio.

-- ──────────────────────────────────────────────────────────────
-- C12. Obtener la venta con mayor cantidad de libros
--      diferentes (distintos títulos en una sola venta).
-- ──────────────────────────────────────────────────────────────
SELECT v.id_venta, v.fecha_venta, v.total,
       (SELECT COUNT(DISTINCT dv.id_libro)
        FROM detalles_venta dv
        WHERE dv.id_venta = v.id_venta) AS titulos_distintos
FROM ventas v
WHERE (SELECT COUNT(DISTINCT dv.id_libro)
       FROM detalles_venta dv
       WHERE dv.id_venta = v.id_venta) = (
    SELECT MAX(cnt)
    FROM (
        SELECT COUNT(DISTINCT dv2.id_libro) AS cnt
        FROM detalles_venta dv2
        GROUP BY dv2.id_venta
    ) AS conteos
);
-- Resultado: La(s) venta(s) que incluyeron más títulos diferentes.
--            La venta 1 y la venta 3 tienen 3 títulos cada una.
