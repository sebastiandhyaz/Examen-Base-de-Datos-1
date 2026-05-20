-- ============================================================
-- NIVEL D – CONSULTAS COMPLEJAS
-- (Múltiples JOINs, vistas, consultas combinadas)
-- ============================================================
USE libreria;

-- ──────────────────────────────────────────────────────────────
-- D1. Reporte completo de ventas: mostrar fecha, cliente,
--     empleado, libro, cantidad, subtotal y método de pago.
-- ──────────────────────────────────────────────────────────────
SELECT v.id_venta,
       DATE_FORMAT(v.fecha_venta, '%d/%m/%Y') AS fecha,
       CONCAT(c.nombre, ' ', c.apellido) AS cliente,
       CONCAT(e.nombre, ' ', e.apellido) AS empleado,
       l.titulo AS libro,
       dv.cantidad,
       dv.subtotal,
       v.metodo_pago
FROM ventas v
INNER JOIN clientes c        ON v.id_cliente  = c.id_cliente
INNER JOIN empleados e       ON v.id_empleado = e.id_empleado
INNER JOIN detalles_venta dv ON v.id_venta    = dv.id_venta
INNER JOIN libros l          ON dv.id_libro   = l.id_libro
ORDER BY v.fecha_venta, v.id_venta;
-- Resultado: Reporte detallado de cada línea de venta con toda la
--            información relacionada (5 tablas unidas).

-- ──────────────────────────────────────────────────────────────
-- D2. Crear una vista con el catálogo completo: libro, autor,
--     editorial y categoría.
-- ──────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vista_catalogo AS
SELECT l.id_libro,
       l.titulo,
       CONCAT(a.nombre, ' ', a.apellido) AS autor,
       ed.nombre AS editorial,
       c.nombre  AS categoria,
       l.isbn,
       l.precio,
       l.stock,
       l.fecha_publicacion
FROM libros l
INNER JOIN autores a      ON l.id_autor     = a.id_autor
INNER JOIN editoriales ed ON l.id_editorial = ed.id_editorial
INNER JOIN categorias c   ON l.id_categoria = c.id_categoria;

-- Consultar la vista:
SELECT * FROM vista_catalogo ORDER BY titulo;
-- Resultado: 12 filas con información completa y legible del catálogo.

-- ──────────────────────────────────────────────────────────────
-- D3. Crear una vista de resumen de ventas por cliente y
--     consultarla para obtener el ranking.
-- ──────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vista_resumen_clientes AS
SELECT c.id_cliente,
       CONCAT(c.nombre, ' ', c.apellido) AS cliente,
       c.email,
       COUNT(DISTINCT v.id_venta) AS total_compras,
       COALESCE(SUM(dv.cantidad), 0) AS libros_comprados,
       COALESCE(SUM(dv.subtotal), 0) AS total_gastado
FROM clientes c
LEFT JOIN ventas v          ON c.id_cliente = v.id_cliente
LEFT JOIN detalles_venta dv ON v.id_venta   = dv.id_venta
GROUP BY c.id_cliente;

-- Ranking de mejores clientes:
SELECT cliente, total_compras, libros_comprados, total_gastado
FROM vista_resumen_clientes
ORDER BY total_gastado DESC;
-- Resultado: Ranking de clientes por gasto total descendente.

-- ──────────────────────────────────────────────────────────────
-- D4. Reporte de inventario con información de último pedido
--     a proveedor por cada libro.
-- ──────────────────────────────────────────────────────────────
SELECT vc.titulo,
       vc.autor,
       vc.stock,
       vc.precio,
       (vc.stock * vc.precio) AS valor_inventario,
       pp.fecha_pedido AS ultimo_pedido,
       pp.estado AS estado_pedido,
       p.nombre_empresa AS proveedor
FROM vista_catalogo vc
LEFT JOIN (
    SELECT pp1.*
    FROM pedidos_proveedor pp1
    INNER JOIN (
        SELECT id_libro, MAX(fecha_pedido) AS max_fecha
        FROM pedidos_proveedor
        GROUP BY id_libro
    ) pp2 ON pp1.id_libro = pp2.id_libro
         AND pp1.fecha_pedido = pp2.max_fecha
) pp ON vc.id_libro = pp.id_libro
LEFT JOIN proveedores p ON pp.id_proveedor = p.id_proveedor
ORDER BY valor_inventario DESC;
-- Resultado: Inventario completo con datos del último pedido
--            realizado a proveedor para cada libro.

-- ──────────────────────────────────────────────────────────────
-- D5. Comparar el rendimiento de cada empleado: ventas
--     realizadas, monto total y ticket promedio.
-- ──────────────────────────────────────────────────────────────
SELECT CONCAT(e.nombre, ' ', e.apellido) AS empleado,
       e.cargo,
       e.salario,
       COUNT(v.id_venta) AS ventas_atendidas,
       COALESCE(SUM(v.total), 0) AS monto_total_ventas,
       COALESCE(ROUND(AVG(v.total), 2), 0) AS ticket_promedio
FROM empleados e
LEFT JOIN ventas v ON e.id_empleado = v.id_empleado
GROUP BY e.id_empleado
ORDER BY monto_total_ventas DESC;
-- Resultado: Métricas de rendimiento por empleado incluyendo
--            quienes no han hecho ventas (LEFT JOIN).

-- ──────────────────────────────────────────────────────────────
-- D6. Obtener los autores más rentables: ingreso total
--     generado por la venta de sus libros.
-- ──────────────────────────────────────────────────────────────
SELECT CONCAT(a.nombre, ' ', a.apellido) AS autor,
       a.nacionalidad,
       COUNT(DISTINCT l.id_libro) AS libros_en_catalogo,
       COALESCE(SUM(dv.cantidad), 0) AS ejemplares_vendidos,
       COALESCE(SUM(dv.subtotal), 0) AS ingreso_generado
FROM autores a
LEFT JOIN libros l          ON a.id_autor  = l.id_autor
LEFT JOIN detalles_venta dv ON l.id_libro  = dv.id_libro
GROUP BY a.id_autor
ORDER BY ingreso_generado DESC;
-- Resultado: Ranking de autores por ingreso total que generan,
--            incluyendo autores sin ventas.

-- ──────────────────────────────────────────────────────────────
-- D7. Reporte mensual combinado: ventas vs pedidos a proveedor
--     en cada mes de 2024.
-- ──────────────────────────────────────────────────────────────
SELECT meses.mes,
       COALESCE(ventas_mes.ingreso, 0) AS ingreso_ventas,
       COALESCE(pedidos_mes.costo, 0) AS costo_pedidos,
       COALESCE(ventas_mes.ingreso, 0)
         - COALESCE(pedidos_mes.costo, 0) AS balance
FROM (
    SELECT DATE_FORMAT(fecha_venta, '%Y-%m') AS mes FROM ventas
    UNION
    SELECT DATE_FORMAT(fecha_pedido, '%Y-%m') FROM pedidos_proveedor
) meses
LEFT JOIN (
    SELECT DATE_FORMAT(fecha_venta, '%Y-%m') AS mes,
           SUM(total) AS ingreso
    FROM ventas
    GROUP BY DATE_FORMAT(fecha_venta, '%Y-%m')
) ventas_mes ON meses.mes = ventas_mes.mes
LEFT JOIN (
    SELECT DATE_FORMAT(fecha_pedido, '%Y-%m') AS mes,
           SUM(costo_total) AS costo
    FROM pedidos_proveedor
    GROUP BY DATE_FORMAT(fecha_pedido, '%Y-%m')
) pedidos_mes ON meses.mes = pedidos_mes.mes
ORDER BY meses.mes;
-- Resultado: Tabla comparativa mes a mes de ingresos por ventas
--            vs costos de pedidos, con balance neto.

-- ──────────────────────────────────────────────────────────────
-- D8. Encontrar pares de libros que siempre se compran juntos
--     (aparecen en la misma venta).
-- ──────────────────────────────────────────────────────────────
SELECT l1.titulo AS libro_1,
       l2.titulo AS libro_2,
       COUNT(*) AS veces_juntos
FROM detalles_venta dv1
INNER JOIN detalles_venta dv2 ON dv1.id_venta = dv2.id_venta
                              AND dv1.id_libro < dv2.id_libro
INNER JOIN libros l1 ON dv1.id_libro = l1.id_libro
INNER JOIN libros l2 ON dv2.id_libro = l2.id_libro
GROUP BY dv1.id_libro, dv2.id_libro
ORDER BY veces_juntos DESC;
-- Resultado: Pares de libros frecuentemente comprados en la
--            misma transacción (análisis de afinidad).

-- ──────────────────────────────────────────────────────────────
-- D9. Vista del estado completo de la cadena de suministro:
--     libro, proveedor, pedido, y stock actual.
-- ──────────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW vista_cadena_suministro AS
SELECT l.titulo,
       l.stock AS stock_actual,
       p.nombre_empresa AS proveedor,
       pp.cantidad AS cantidad_pedida,
       pp.fecha_pedido,
       pp.fecha_entrega,
       pp.estado,
       pp.costo_total
FROM pedidos_proveedor pp
INNER JOIN libros l      ON pp.id_libro     = l.id_libro
INNER JOIN proveedores p ON pp.id_proveedor = p.id_proveedor;

SELECT * FROM vista_cadena_suministro
ORDER BY fecha_pedido DESC;
-- Resultado: Historial completo de pedidos con datos del libro
--            y proveedor, ordenados del más reciente al más antiguo.

-- ──────────────────────────────────────────────────────────────
-- D10. Reporte de clientes con su libro favorito (el que más
--      veces han comprado).
-- ──────────────────────────────────────────────────────────────
SELECT ranked.cliente, ranked.titulo AS libro_favorito,
       ranked.veces_comprado
FROM (
    SELECT CONCAT(c.nombre, ' ', c.apellido) AS cliente,
           l.titulo,
           SUM(dv.cantidad) AS veces_comprado,
           ROW_NUMBER() OVER (
               PARTITION BY c.id_cliente
               ORDER BY SUM(dv.cantidad) DESC
           ) AS rn
    FROM clientes c
    INNER JOIN ventas v          ON c.id_cliente = v.id_cliente
    INNER JOIN detalles_venta dv ON v.id_venta   = dv.id_venta
    INNER JOIN libros l          ON dv.id_libro   = l.id_libro
    GROUP BY c.id_cliente, l.id_libro
) ranked
WHERE ranked.rn = 1
ORDER BY ranked.cliente;
-- Resultado: Cada cliente con el libro que más ha comprado.
--            Usa ROW_NUMBER() para seleccionar el top por cliente.

-- ──────────────────────────────────────────────────────────────
-- D11. Análisis de rentabilidad por categoría: ingresos,
--      unidades vendidas y ticket promedio por categoría.
-- ──────────────────────────────────────────────────────────────
SELECT cat.nombre AS categoria,
       COUNT(DISTINCT l.id_libro) AS libros_disponibles,
       SUM(l.stock) AS stock_total,
       COALESCE(SUM(dv.cantidad), 0) AS unidades_vendidas,
       COALESCE(SUM(dv.subtotal), 0) AS ingreso_total,
       COALESCE(ROUND(AVG(dv.subtotal), 2), 0) AS ticket_promedio
FROM categorias cat
LEFT JOIN libros l          ON cat.id_categoria = l.id_categoria
LEFT JOIN detalles_venta dv ON l.id_libro       = dv.id_libro
GROUP BY cat.id_categoria
ORDER BY ingreso_total DESC;
-- Resultado: Métricas de rentabilidad por categoría.
--            Novela dominará dado que tiene 7 libros.

-- ──────────────────────────────────────────────────────────────
-- D12. Dashboard ejecutivo: resumen general de la librería
--      en una sola consulta combinada con UNION ALL.
-- ──────────────────────────────────────────────────────────────
SELECT 'Total Libros en Catálogo' AS metrica,
       CAST(COUNT(*) AS CHAR) AS valor
FROM libros
UNION ALL
SELECT 'Valor Total del Inventario',
       CONCAT('$', FORMAT(SUM(stock * precio), 2))
FROM libros
UNION ALL
SELECT 'Total Clientes Registrados',
       CAST(COUNT(*) AS CHAR)
FROM clientes
UNION ALL
SELECT 'Total Ventas Realizadas',
       CAST(COUNT(*) AS CHAR)
FROM ventas
UNION ALL
SELECT 'Ingreso Total por Ventas',
       CONCAT('$', FORMAT(SUM(total), 2))
FROM ventas
UNION ALL
SELECT 'Promedio por Venta',
       CONCAT('$', FORMAT(AVG(total), 2))
FROM ventas
UNION ALL
SELECT 'Total Empleados',
       CAST(COUNT(*) AS CHAR)
FROM empleados
UNION ALL
SELECT 'Pedidos Pendientes a Proveedores',
       CAST(COUNT(*) AS CHAR)
FROM pedidos_proveedor
WHERE estado IN ('Pendiente', 'Enviado');
-- Resultado: Dashboard con 8 métricas clave de la librería
--            en formato clave-valor, ideal para reportes gerenciales.
