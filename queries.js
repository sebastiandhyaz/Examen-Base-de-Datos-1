const Q={
a:[
{t:"Mostrar todos los libros disponibles en la librería",s:`SELECT * FROM libros;`,r:"Devuelve las 12 filas con toda la información de cada libro."},
{t:"Listar nombre y apellido de todos los clientes ordenados alfabéticamente",s:`SELECT nombre, apellido
FROM clientes
ORDER BY apellido ASC;`,r:"7 clientes ordenados de Fernández a Sánchez."},
{t:"Obtener los libros cuyo precio sea mayor a $20.00",s:`SELECT titulo, precio
FROM libros
WHERE precio > 20.00
ORDER BY precio DESC;`,r:"Libros como La fiesta del chivo (23.40), Cien años de soledad (22.50), etc."},
{t:"Mostrar los 5 libros más caros de la tienda",s:`SELECT titulo, precio
FROM libros
ORDER BY precio DESC
LIMIT 5;`,r:"Los 5 libros con mayor precio, encabezados por La fiesta del chivo."},
{t:"Buscar todos los libros de Gabriel García Márquez",s:`SELECT titulo, precio, stock
FROM libros
WHERE id_autor = 1;`,r:"Cien años de soledad y El amor en los tiempos del cólera."},
{t:"Listar empleados cuyo salario sea menor a $1800",s:`SELECT nombre, apellido, cargo, salario
FROM empleados
WHERE salario < 1800
ORDER BY salario ASC;`,r:"Andrés Delgado (1500) y Fernanda Ríos (1600)."},
{t:"Obtener las ventas realizadas en abril de 2024",s:`SELECT id_venta, fecha_venta, metodo_pago, total
FROM ventas
WHERE fecha_venta BETWEEN '2024-04-01'
  AND '2024-04-30 23:59:59';`,r:"Venta 6 (01-abr, $39.70) y Venta 7 (18-abr, $15.60)."},
{t:"Mostrar los proveedores de México",s:`SELECT nombre_empresa, contacto, telefono
FROM proveedores
WHERE pais = 'México';`,r:"Distribuidora Iberoamericana con contacto Luis Mendoza."},
{t:"Listar los libros publicados antes de 1960",s:`SELECT titulo, fecha_publicacion
FROM libros
WHERE fecha_publicacion < '1960-01-01'
ORDER BY fecha_publicacion ASC;`,r:"Veinte poemas de amor (1924), Ficciones (1944), El Aleph (1949), Canto general (1950)."},
{t:"Obtener las categorías disponibles ordenadas por nombre",s:`SELECT id_categoria, nombre
FROM categorias
ORDER BY nombre ASC;`,r:"7 categorías: Biografía, Ciencia Ficción, Cuento, Ensayo, Historia, Novela, Poesía."},
{t:"Mostrar los pedidos a proveedores que están pendientes",s:`SELECT id_pedido, id_proveedor, cantidad,
       fecha_pedido, estado
FROM pedidos_proveedor
WHERE estado = 'Pendiente';`,r:"3 pedidos pendientes (ids 7, 8, 9)."},
{t:"Listar los clientes registrados en 2024",s:`SELECT CONCAT(nombre, ' ', apellido) AS nombre_completo,
       fecha_registro
FROM clientes
WHERE fecha_registro >= '2024-01-01'
ORDER BY fecha_registro ASC;`,r:"Roberto Sánchez Morales (2024-01-12) y Valentina Herrera Castro (2024-02-28)."}
],
b:[
{t:"Mostrar cada libro con el nombre de su autor",s:`SELECT l.titulo,
       CONCAT(a.nombre, ' ', a.apellido) AS autor,
       l.precio
FROM libros l
INNER JOIN autores a ON l.id_autor = a.id_autor
ORDER BY a.apellido, l.titulo;`,r:"12 filas mostrando cada libro junto al nombre completo de su autor."},
{t:"Contar cuántos libros tiene cada categoría",s:`SELECT c.nombre AS categoria,
       COUNT(l.id_libro) AS total_libros
FROM categorias c
LEFT JOIN libros l ON c.id_categoria = l.id_categoria
GROUP BY c.nombre
ORDER BY total_libros DESC;`,r:"Novela (7), Cuento (2), Poesía (2), Ensayo (0), etc."},
{t:"Calcular el total de ventas por método de pago",s:`SELECT metodo_pago,
       COUNT(*) AS num_ventas,
       SUM(total) AS monto_total
FROM ventas
GROUP BY metodo_pago
ORDER BY monto_total DESC;`,r:"Tarjeta (4 ventas, ~$179.00), Efectivo (4, ~$81.60), Transferencia (2, ~$106.55)."},
{t:"Empleados con la cantidad de ventas que ha realizado cada uno",s:`SELECT CONCAT(e.nombre, ' ', e.apellido) AS empleado,
       e.cargo,
       COUNT(v.id_venta) AS ventas_realizadas
FROM empleados e
LEFT JOIN ventas v ON e.id_empleado = v.id_empleado
GROUP BY e.id_empleado
ORDER BY ventas_realizadas DESC;`,r:"Sandra Vega (4), Diego Paredes (3), Camila Núñez (3), otros 0."},
{t:"Promedio de precio de los libros por editorial",s:`SELECT ed.nombre AS editorial,
       ROUND(AVG(l.precio), 2) AS precio_promedio,
       COUNT(l.id_libro) AS num_libros
FROM editoriales ed
INNER JOIN libros l ON ed.id_editorial = l.id_editorial
GROUP BY ed.id_editorial
ORDER BY precio_promedio DESC;`,r:"Promedio por editorial, p.ej. Alfaguara ~$21.65, Planeta ~$20.00."},
{t:"Autores que tienen más de 1 libro registrado",s:`SELECT CONCAT(a.nombre, ' ', a.apellido) AS autor,
       COUNT(l.id_libro) AS total_libros
FROM autores a
INNER JOIN libros l ON a.id_autor = l.id_autor
GROUP BY a.id_autor
HAVING COUNT(l.id_libro) > 1
ORDER BY total_libros DESC;`,r:"García Márquez (2), Vargas Llosa (2), Borges (2), Neruda (2)."},
{t:"Ingreso total de la librería por mes en 2024",s:`SELECT DATE_FORMAT(fecha_venta, '%Y-%m') AS mes,
       COUNT(*) AS num_ventas,
       SUM(total) AS ingreso_total
FROM ventas
WHERE YEAR(fecha_venta) = 2024
GROUP BY DATE_FORMAT(fecha_venta, '%Y-%m')
ORDER BY mes;`,r:"Enero ~$74.00, Febrero ~$98.80, Marzo $20.10, Abril ~$55.30, Mayo ~$95.55, Junio $23.40."},
{t:"Mostrar el libro más vendido (mayor cantidad total)",s:`SELECT l.titulo,
       SUM(dv.cantidad) AS total_vendido
FROM detalles_venta dv
INNER JOIN libros l ON dv.id_libro = l.id_libro
GROUP BY dv.id_libro
ORDER BY total_vendido DESC
LIMIT 1;`,r:"El libro con más unidades vendidas en total."},
{t:"Stock total valorizado de la librería",s:`SELECT SUM(stock) AS unidades_totales,
       SUM(stock * precio) AS valor_inventario
FROM libros;`,r:"Suma de todas las unidades en stock y su valor monetario total."},
{t:"Cada cliente con el total gastado en la librería",s:`SELECT CONCAT(c.nombre, ' ', c.apellido) AS cliente,
       COUNT(v.id_venta) AS compras,
       COALESCE(SUM(v.total), 0) AS total_gastado
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente
ORDER BY total_gastado DESC;`,r:"Cada cliente con su número de compras y gasto acumulado."},
{t:"Editoriales con más de 30 unidades en stock total",s:`SELECT ed.nombre AS editorial,
       SUM(l.stock) AS stock_total
FROM editoriales ed
INNER JOIN libros l ON ed.id_editorial = l.id_editorial
GROUP BY ed.id_editorial
HAVING SUM(l.stock) > 30
ORDER BY stock_total DESC;`,r:"Editoriales con más de 30 unidades en stock total."},
{t:"Precio mínimo, máximo y promedio por nacionalidad del autor",s:`SELECT a.nacionalidad,
       MIN(l.precio) AS precio_min,
       MAX(l.precio) AS precio_max,
       ROUND(AVG(l.precio), 2) AS precio_promedio
FROM libros l
INNER JOIN autores a ON l.id_autor = a.id_autor
GROUP BY a.nacionalidad
ORDER BY precio_promedio DESC;`,r:"Estadísticas de precio por nacionalidad: Peruana, Colombiana, Chilena, Argentina, Mexicana."}
],
c:[
{t:"Libros cuyo precio es mayor al promedio general",s:`SELECT titulo, precio
FROM libros
WHERE precio > (SELECT AVG(precio) FROM libros)
ORDER BY precio DESC;`,r:"Libros con precio superior al promedio (~$18.27)."},
{t:"Clientes que compraron al menos un libro de García Márquez",s:`SELECT DISTINCT
  CONCAT(c.nombre, ' ', c.apellido) AS cliente
FROM clientes c
WHERE c.id_cliente IN (
    SELECT v.id_cliente
    FROM ventas v
    INNER JOIN detalles_venta dv ON v.id_venta = dv.id_venta
    INNER JOIN libros l ON dv.id_libro = l.id_libro
    WHERE l.id_autor = 1
);`,r:"Clientes que compraron Cien años de soledad o El amor en los tiempos del cólera."},
{t:"Autores que NO tienen ningún libro vendido",s:`SELECT CONCAT(a.nombre, ' ', a.apellido) AS autor
FROM autores a
WHERE NOT EXISTS (
    SELECT 1
    FROM libros l
    INNER JOIN detalles_venta dv ON l.id_libro = dv.id_libro
    WHERE l.id_autor = a.id_autor
);`,r:"Autores cuyos libros nunca aparecen en detalles_venta."},
{t:"El cliente que más dinero ha gastado en total",s:`SELECT CONCAT(c.nombre, ' ', c.apellido) AS cliente,
       SUM(v.total) AS total_gastado
FROM clientes c
INNER JOIN ventas v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente
HAVING SUM(v.total) = (
    SELECT MAX(gasto) FROM (
        SELECT SUM(total) AS gasto
        FROM ventas GROUP BY id_cliente
    ) AS gastos_por_cliente
);`,r:"El cliente con el mayor gasto acumulado."},
{t:"Libros en categorías con más de 2 libros registrados",s:`SELECT l.titulo, c.nombre AS categoria
FROM libros l
INNER JOIN categorias c ON l.id_categoria = c.id_categoria
WHERE l.id_categoria IN (
    SELECT id_categoria FROM libros
    GROUP BY id_categoria
    HAVING COUNT(*) > 2
);`,r:"Todos los libros de la categoría Novela (tiene 7 libros)."},
{t:"Proveedores con pedidos pendientes o enviados",s:`SELECT p.nombre_empresa, p.contacto
FROM proveedores p
WHERE EXISTS (
    SELECT 1 FROM pedidos_proveedor pp
    WHERE pp.id_proveedor = p.id_proveedor
      AND pp.estado IN ('Pendiente', 'Enviado')
);`,r:"Proveedores con al menos un pedido sin completar."},
{t:"Libros cuyo stock es menor al promedio de su categoría",s:`SELECT l.titulo, l.stock, c.nombre AS categoria
FROM libros l
INNER JOIN categorias c ON l.id_categoria = c.id_categoria
WHERE l.stock < (
    SELECT AVG(l2.stock) FROM libros l2
    WHERE l2.id_categoria = l.id_categoria
);`,r:"Subconsulta correlacionada que se evalúa por cada fila."},
{t:"Empleados que atendieron ventas superiores a $50",s:`SELECT DISTINCT
  CONCAT(e.nombre, ' ', e.apellido) AS empleado
FROM empleados e
WHERE e.id_empleado IN (
    SELECT v.id_empleado FROM ventas v
    WHERE v.total > 50
);`,r:"Empleados que procesaron al menos una venta > $50."},
{t:"Editoriales con precio promedio superior al promedio general",s:`SELECT ed.nombre AS editorial,
       ROUND(AVG(l.precio), 2) AS precio_promedio
FROM editoriales ed
INNER JOIN libros l ON ed.id_editorial = l.id_editorial
GROUP BY ed.id_editorial
HAVING AVG(l.precio) > (SELECT AVG(precio) FROM libros);`,r:"Editoriales cuyo promedio supera el promedio global."},
{t:"Libros que nunca han sido pedidos a ningún proveedor",s:`SELECT l.titulo, l.stock
FROM libros l
WHERE l.id_libro NOT IN (
    SELECT DISTINCT pp.id_libro
    FROM pedidos_proveedor pp
);`,r:"Libros que no aparecen en la tabla pedidos_proveedor."},
{t:"Clientes que compraron más libros que el promedio",s:`SELECT CONCAT(c.nombre, ' ', c.apellido) AS cliente,
       SUM(dv.cantidad) AS libros_comprados
FROM clientes c
INNER JOIN ventas v ON c.id_cliente = v.id_cliente
INNER JOIN detalles_venta dv ON v.id_venta = dv.id_venta
GROUP BY c.id_cliente
HAVING SUM(dv.cantidad) > (
    SELECT AVG(tot) FROM (
        SELECT SUM(dv2.cantidad) AS tot
        FROM ventas v2
        INNER JOIN detalles_venta dv2 ON v2.id_venta = dv2.id_venta
        GROUP BY v2.id_cliente
    ) AS p
);`,r:"Clientes que compraron más unidades que el promedio."},
{t:"Venta con mayor cantidad de libros diferentes",s:`SELECT v.id_venta, v.fecha_venta, v.total,
  (SELECT COUNT(DISTINCT dv.id_libro)
   FROM detalles_venta dv
   WHERE dv.id_venta = v.id_venta) AS titulos
FROM ventas v
WHERE (SELECT COUNT(DISTINCT dv.id_libro)
       FROM detalles_venta dv
       WHERE dv.id_venta = v.id_venta) = (
    SELECT MAX(cnt) FROM (
        SELECT COUNT(DISTINCT dv2.id_libro) AS cnt
        FROM detalles_venta dv2
        GROUP BY dv2.id_venta
    ) AS conteos
);`,r:"Ventas 1 y 3 con 3 títulos distintos cada una."}
],
d:[
{t:"Reporte completo de ventas con cliente, empleado y libro",s:`SELECT v.id_venta,
  DATE_FORMAT(v.fecha_venta, '%d/%m/%Y') AS fecha,
  CONCAT(c.nombre, ' ', c.apellido) AS cliente,
  CONCAT(e.nombre, ' ', e.apellido) AS empleado,
  l.titulo AS libro, dv.cantidad,
  dv.subtotal, v.metodo_pago
FROM ventas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
INNER JOIN empleados e ON v.id_empleado = e.id_empleado
INNER JOIN detalles_venta dv ON v.id_venta = dv.id_venta
INNER JOIN libros l ON dv.id_libro = l.id_libro
ORDER BY v.fecha_venta;`,r:"Reporte detallado con 5 tablas unidas."},
{t:"Vista del catálogo completo: libro, autor, editorial y categoría",s:`CREATE OR REPLACE VIEW vista_catalogo AS
SELECT l.id_libro, l.titulo,
  CONCAT(a.nombre, ' ', a.apellido) AS autor,
  ed.nombre AS editorial, c.nombre AS categoria,
  l.isbn, l.precio, l.stock, l.fecha_publicacion
FROM libros l
INNER JOIN autores a ON l.id_autor = a.id_autor
INNER JOIN editoriales ed ON l.id_editorial = ed.id_editorial
INNER JOIN categorias c ON l.id_categoria = c.id_categoria;

SELECT * FROM vista_catalogo ORDER BY titulo;`,r:"12 filas con información completa y legible del catálogo."},
{t:"Vista resumen de ventas por cliente con ranking",s:`CREATE OR REPLACE VIEW vista_resumen_clientes AS
SELECT c.id_cliente,
  CONCAT(c.nombre, ' ', c.apellido) AS cliente,
  c.email,
  COUNT(DISTINCT v.id_venta) AS total_compras,
  COALESCE(SUM(dv.cantidad), 0) AS libros_comprados,
  COALESCE(SUM(dv.subtotal), 0) AS total_gastado
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
LEFT JOIN detalles_venta dv ON v.id_venta = dv.id_venta
GROUP BY c.id_cliente;

SELECT * FROM vista_resumen_clientes
ORDER BY total_gastado DESC;`,r:"Ranking de clientes por gasto total descendente."},
{t:"Reporte de inventario con último pedido a proveedor",s:`SELECT vc.titulo, vc.autor, vc.stock, vc.precio,
  (vc.stock * vc.precio) AS valor_inventario,
  pp.fecha_pedido AS ultimo_pedido,
  pp.estado, p.nombre_empresa AS proveedor
FROM vista_catalogo vc
LEFT JOIN (
  SELECT pp1.* FROM pedidos_proveedor pp1
  INNER JOIN (
    SELECT id_libro, MAX(fecha_pedido) AS max_fecha
    FROM pedidos_proveedor GROUP BY id_libro
  ) pp2 ON pp1.id_libro = pp2.id_libro
    AND pp1.fecha_pedido = pp2.max_fecha
) pp ON vc.id_libro = pp.id_libro
LEFT JOIN proveedores p ON pp.id_proveedor = p.id_proveedor
ORDER BY valor_inventario DESC;`,r:"Inventario completo con datos del último pedido."},
{t:"Rendimiento de cada empleado: ventas, monto y ticket promedio",s:`SELECT CONCAT(e.nombre, ' ', e.apellido) AS empleado,
  e.cargo, e.salario,
  COUNT(v.id_venta) AS ventas_atendidas,
  COALESCE(SUM(v.total), 0) AS monto_total,
  COALESCE(ROUND(AVG(v.total), 2), 0) AS ticket_promedio
FROM empleados e
LEFT JOIN ventas v ON e.id_empleado = v.id_empleado
GROUP BY e.id_empleado
ORDER BY monto_total DESC;`,r:"Métricas de rendimiento por empleado incluyendo quienes no han hecho ventas."},
{t:"Autores más rentables por ingreso total generado",s:`SELECT CONCAT(a.nombre, ' ', a.apellido) AS autor,
  a.nacionalidad,
  COUNT(DISTINCT l.id_libro) AS libros_en_catalogo,
  COALESCE(SUM(dv.cantidad), 0) AS ejemplares_vendidos,
  COALESCE(SUM(dv.subtotal), 0) AS ingreso_generado
FROM autores a
LEFT JOIN libros l ON a.id_autor = l.id_autor
LEFT JOIN detalles_venta dv ON l.id_libro = dv.id_libro
GROUP BY a.id_autor
ORDER BY ingreso_generado DESC;`,r:"Ranking de autores por ingreso total que generan."},
{t:"Reporte mensual: ventas vs pedidos a proveedor en 2024",s:`SELECT m.mes,
  COALESCE(v.ingreso, 0) AS ingreso_ventas,
  COALESCE(p.costo, 0) AS costo_pedidos,
  COALESCE(v.ingreso,0) - COALESCE(p.costo,0) AS balance
FROM (
  SELECT DATE_FORMAT(fecha_venta,'%Y-%m') AS mes FROM ventas
  UNION
  SELECT DATE_FORMAT(fecha_pedido,'%Y-%m') FROM pedidos_proveedor
) m
LEFT JOIN (
  SELECT DATE_FORMAT(fecha_venta,'%Y-%m') AS mes, SUM(total) AS ingreso
  FROM ventas GROUP BY DATE_FORMAT(fecha_venta,'%Y-%m')
) v ON m.mes = v.mes
LEFT JOIN (
  SELECT DATE_FORMAT(fecha_pedido,'%Y-%m') AS mes, SUM(costo_total) AS costo
  FROM pedidos_proveedor GROUP BY DATE_FORMAT(fecha_pedido,'%Y-%m')
) p ON m.mes = p.mes
ORDER BY m.mes;`,r:"Tabla comparativa mes a mes con balance neto."},
{t:"Pares de libros que se compran juntos en la misma venta",s:`SELECT l1.titulo AS libro_1,
  l2.titulo AS libro_2,
  COUNT(*) AS veces_juntos
FROM detalles_venta dv1
INNER JOIN detalles_venta dv2
  ON dv1.id_venta = dv2.id_venta
  AND dv1.id_libro < dv2.id_libro
INNER JOIN libros l1 ON dv1.id_libro = l1.id_libro
INNER JOIN libros l2 ON dv2.id_libro = l2.id_libro
GROUP BY dv1.id_libro, dv2.id_libro
ORDER BY veces_juntos DESC;`,r:"Análisis de afinidad: pares frecuentemente comprados juntos."},
{t:"Vista de la cadena de suministro completa",s:`CREATE OR REPLACE VIEW vista_cadena_suministro AS
SELECT l.titulo, l.stock AS stock_actual,
  p.nombre_empresa AS proveedor,
  pp.cantidad AS cantidad_pedida,
  pp.fecha_pedido, pp.fecha_entrega,
  pp.estado, pp.costo_total
FROM pedidos_proveedor pp
INNER JOIN libros l ON pp.id_libro = l.id_libro
INNER JOIN proveedores p ON pp.id_proveedor = p.id_proveedor;

SELECT * FROM vista_cadena_suministro
ORDER BY fecha_pedido DESC;`,r:"Historial completo de pedidos con datos del libro y proveedor."},
{t:"Clientes con su libro favorito (el más comprado)",s:`SELECT r.cliente, r.titulo AS libro_favorito,
  r.veces_comprado
FROM (
  SELECT CONCAT(c.nombre,' ',c.apellido) AS cliente,
    l.titulo, SUM(dv.cantidad) AS veces_comprado,
    ROW_NUMBER() OVER (
      PARTITION BY c.id_cliente
      ORDER BY SUM(dv.cantidad) DESC
    ) AS rn
  FROM clientes c
  INNER JOIN ventas v ON c.id_cliente = v.id_cliente
  INNER JOIN detalles_venta dv ON v.id_venta = dv.id_venta
  INNER JOIN libros l ON dv.id_libro = l.id_libro
  GROUP BY c.id_cliente, l.id_libro
) r WHERE r.rn = 1
ORDER BY r.cliente;`,r:"Cada cliente con el libro que más ha comprado usando ROW_NUMBER()."},
{t:"Análisis de rentabilidad por categoría",s:`SELECT cat.nombre AS categoria,
  COUNT(DISTINCT l.id_libro) AS libros_disponibles,
  SUM(l.stock) AS stock_total,
  COALESCE(SUM(dv.cantidad), 0) AS unidades_vendidas,
  COALESCE(SUM(dv.subtotal), 0) AS ingreso_total,
  COALESCE(ROUND(AVG(dv.subtotal), 2), 0) AS ticket_prom
FROM categorias cat
LEFT JOIN libros l ON cat.id_categoria = l.id_categoria
LEFT JOIN detalles_venta dv ON l.id_libro = dv.id_libro
GROUP BY cat.id_categoria
ORDER BY ingreso_total DESC;`,r:"Métricas de rentabilidad por categoría. Novela domina con 7 libros."},
{t:"Dashboard ejecutivo: resumen general de la librería",s:`SELECT 'Total Libros en Catálogo' AS metrica,
  CAST(COUNT(*) AS CHAR) AS valor FROM libros
UNION ALL
SELECT 'Valor Total del Inventario',
  CONCAT('$', FORMAT(SUM(stock * precio), 2)) FROM libros
UNION ALL
SELECT 'Total Clientes Registrados',
  CAST(COUNT(*) AS CHAR) FROM clientes
UNION ALL
SELECT 'Total Ventas Realizadas',
  CAST(COUNT(*) AS CHAR) FROM ventas
UNION ALL
SELECT 'Ingreso Total por Ventas',
  CONCAT('$', FORMAT(SUM(total), 2)) FROM ventas
UNION ALL
SELECT 'Promedio por Venta',
  CONCAT('$', FORMAT(AVG(total), 2)) FROM ventas
UNION ALL
SELECT 'Total Empleados',
  CAST(COUNT(*) AS CHAR) FROM empleados
UNION ALL
SELECT 'Pedidos Pendientes',
  CAST(COUNT(*) AS CHAR) FROM pedidos_proveedor
  WHERE estado IN ('Pendiente', 'Enviado');`,r:"Dashboard con 8 métricas clave en formato clave-valor."}
]
};
