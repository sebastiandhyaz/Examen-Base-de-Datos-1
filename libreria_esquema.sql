-- ============================================================
-- BASE DE DATOS: LIBRERÍA
-- Sistema completo con 10 tablas relacionadas
-- Compatible con MySQL / MariaDB
-- ============================================================

DROP DATABASE IF EXISTS libreria;
CREATE DATABASE libreria CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE libreria;

-- ============================================================
-- 1. TABLA: AUTORES
-- ============================================================
CREATE TABLE autores (
    id_autor        INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(50)  NOT NULL,
    apellido        VARCHAR(50)  NOT NULL,
    nacionalidad    VARCHAR(40),
    fecha_nacimiento DATE,
    biografia       TEXT
) ENGINE=InnoDB;

-- ============================================================
-- 2. TABLA: EDITORIALES
-- ============================================================
CREATE TABLE editoriales (
    id_editorial    INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(100) NOT NULL,
    pais            VARCHAR(40),
    direccion       VARCHAR(150),
    telefono        VARCHAR(20),
    email           VARCHAR(100)
) ENGINE=InnoDB;

-- ============================================================
-- 3. TABLA: CATEGORIAS
-- ============================================================
CREATE TABLE categorias (
    id_categoria    INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(60)  NOT NULL,
    descripcion     TEXT
) ENGINE=InnoDB;

-- ============================================================
-- 4. TABLA: LIBROS
-- ============================================================
CREATE TABLE libros (
    id_libro        INT AUTO_INCREMENT PRIMARY KEY,
    titulo          VARCHAR(200) NOT NULL,
    id_autor        INT          NOT NULL,
    id_editorial    INT          NOT NULL,
    id_categoria    INT          NOT NULL,
    isbn            VARCHAR(20)  UNIQUE,
    precio          DECIMAL(8,2) NOT NULL,
    stock           INT          NOT NULL DEFAULT 0,
    fecha_publicacion DATE,
    num_paginas     INT,
    FOREIGN KEY (id_autor)     REFERENCES autores(id_autor),
    FOREIGN KEY (id_editorial) REFERENCES editoriales(id_editorial),
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
) ENGINE=InnoDB;

-- ============================================================
-- 5. TABLA: CLIENTES
-- ============================================================
CREATE TABLE clientes (
    id_cliente      INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(50)  NOT NULL,
    apellido        VARCHAR(50)  NOT NULL,
    email           VARCHAR(100) UNIQUE,
    telefono        VARCHAR(20),
    direccion       VARCHAR(150),
    fecha_registro  DATE         NOT NULL
) ENGINE=InnoDB;

-- ============================================================
-- 6. TABLA: EMPLEADOS
-- ============================================================
CREATE TABLE empleados (
    id_empleado     INT AUTO_INCREMENT PRIMARY KEY,
    nombre          VARCHAR(50)  NOT NULL,
    apellido        VARCHAR(50)  NOT NULL,
    cargo           VARCHAR(50)  NOT NULL,
    salario         DECIMAL(10,2),
    fecha_contratacion DATE      NOT NULL,
    telefono        VARCHAR(20),
    email           VARCHAR(100) UNIQUE
) ENGINE=InnoDB;

-- ============================================================
-- 7. TABLA: VENTAS
-- ============================================================
CREATE TABLE ventas (
    id_venta        INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente      INT          NOT NULL,
    id_empleado     INT          NOT NULL,
    fecha_venta     DATETIME     NOT NULL,
    metodo_pago     ENUM('Efectivo','Tarjeta','Transferencia') NOT NULL,
    total           DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    FOREIGN KEY (id_cliente)  REFERENCES clientes(id_cliente),
    FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado)
) ENGINE=InnoDB;

-- ============================================================
-- 8. TABLA: DETALLES_VENTA
-- ============================================================
CREATE TABLE detalles_venta (
    id_detalle      INT AUTO_INCREMENT PRIMARY KEY,
    id_venta        INT          NOT NULL,
    id_libro        INT          NOT NULL,
    cantidad        INT          NOT NULL,
    precio_unitario DECIMAL(8,2) NOT NULL,
    subtotal        DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_venta) REFERENCES ventas(id_venta),
    FOREIGN KEY (id_libro) REFERENCES libros(id_libro)
) ENGINE=InnoDB;

-- ============================================================
-- 9. TABLA: PROVEEDORES
-- ============================================================
CREATE TABLE proveedores (
    id_proveedor    INT AUTO_INCREMENT PRIMARY KEY,
    nombre_empresa  VARCHAR(100) NOT NULL,
    contacto        VARCHAR(80),
    telefono        VARCHAR(20),
    email           VARCHAR(100),
    pais            VARCHAR(40)
) ENGINE=InnoDB;

-- ============================================================
-- 10. TABLA: PEDIDOS_PROVEEDOR
-- ============================================================
CREATE TABLE pedidos_proveedor (
    id_pedido       INT AUTO_INCREMENT PRIMARY KEY,
    id_proveedor    INT          NOT NULL,
    id_libro        INT          NOT NULL,
    cantidad        INT          NOT NULL,
    fecha_pedido    DATE         NOT NULL,
    fecha_entrega   DATE,
    estado          ENUM('Pendiente','Enviado','Entregado','Cancelado') NOT NULL DEFAULT 'Pendiente',
    costo_total     DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_proveedor) REFERENCES proveedores(id_proveedor),
    FOREIGN KEY (id_libro)     REFERENCES libros(id_libro)
) ENGINE=InnoDB;


-- ============================================================
-- INSERCIÓN DE DATOS DE EJEMPLO
-- ============================================================

-- ── AUTORES ──────────────────────────────────────────────────
INSERT INTO autores (nombre, apellido, nacionalidad, fecha_nacimiento, biografia) VALUES
('Gabriel',   'García Márquez',  'Colombiana',   '1927-03-06', 'Premio Nobel de Literatura 1982, máximo exponente del realismo mágico.'),
('Isabel',    'Allende',         'Chilena',      '1942-08-02', 'Autora de novelas como La casa de los espíritus.'),
('Mario',     'Vargas Llosa',    'Peruana',       '1936-03-28', 'Premio Nobel de Literatura 2010, novelista y ensayista.'),
('Jorge Luis','Borges',          'Argentina',     '1899-08-24', 'Maestro del cuento fantástico y la literatura universal.'),
('Carlos',    'Fuentes',         'Mexicana',      '1928-11-11', 'Novelista clave del boom latinoamericano.'),
('Pablo',     'Neruda',          'Chilena',       '1904-07-12', 'Premio Nobel de Literatura 1971, poeta universal.'),
('Julio',     'Cortázar',        'Argentina',     '1914-08-26', 'Autor de Rayuela, maestro del relato corto.'),
('Laura',     'Esquivel',        'Mexicana',      '1950-09-30', 'Autora de Como agua para chocolate.');

-- ── EDITORIALES ──────────────────────────────────────────────
INSERT INTO editoriales (nombre, pais, direccion, telefono, email) VALUES
('Editorial Planeta',       'España',    'Av. Diagonal 662, Barcelona',     '+34 932 280 800', 'contacto@planeta.es'),
('Alfaguara',               'España',    'Calle Torrelaguna 60, Madrid',    '+34 913 446 000', 'info@alfaguara.com'),
('Fondo de Cultura Económica','México',  'Carretera Picacho 227, CDMX',    '+52 55 5449 1800', 'contacto@fce.com.mx'),
('Editorial Sudamericana',  'Argentina', 'Humberto Primo 555, Buenos Aires','+54 11 5235 4400', 'info@sudamericana.com.ar'),
('Seix Barral',             'España',    'Av. Diagonal 662, Barcelona',     '+34 932 280 850', 'contacto@seixbarral.es'),
('Anagrama',                'España',    'Pedró de la Creu 58, Barcelona',  '+34 932 037 652', 'info@anagrama-ed.es');

-- ── CATEGORIAS ───────────────────────────────────────────────
INSERT INTO categorias (nombre, descripcion) VALUES
('Novela',        'Obras de ficción narrativa extensa.'),
('Cuento',        'Colecciones de relatos cortos.'),
('Poesía',        'Obras líricas y poemarios.'),
('Ensayo',        'Textos de análisis y reflexión.'),
('Historia',      'Libros sobre acontecimientos históricos.'),
('Ciencia Ficción','Narrativa especulativa y futurista.'),
('Biografía',     'Relatos de la vida de personajes reales.');

-- ── LIBROS ───────────────────────────────────────────────────
INSERT INTO libros (titulo, id_autor, id_editorial, id_categoria, isbn, precio, stock, fecha_publicacion, num_paginas) VALUES
('Cien años de soledad',             1, 1, 1, '978-0307474728', 22.50, 45, '1967-06-05', 471),
('El amor en los tiempos del cólera', 1, 2, 1, '978-0307387264', 19.90, 30, '1985-09-05', 368),
('La casa de los espíritus',          2, 1, 1, '978-0525433477', 21.00, 25, '1982-01-01', 433),
('La ciudad y los perros',            3, 5, 1, '978-8432212024', 18.75, 20, '1963-10-01', 344),
('La fiesta del chivo',               3, 2, 1, '978-8420470580', 23.40, 15, '2000-03-01', 518),
('Ficciones',                          4, 4, 2, '978-0802130303', 15.60, 35, '1944-01-01', 174),
('El Aleph',                           4, 4, 2, '978-0142437889', 14.80, 28, '1949-01-01', 146),
('La muerte de Artemio Cruz',          5, 3, 1, '978-0374532284', 17.90, 18, '1962-01-01', 316),
('Veinte poemas de amor',              6, 5, 3, '978-0142437704', 12.50, 40, '1924-06-01', 64),
('Canto general',                      6, 3, 3, '978-8437601489', 16.30, 22, '1950-03-01', 396),
('Rayuela',                            7, 4, 1, '978-8437604572', 20.10, 32, '1963-06-28', 600),
('Como agua para chocolate',           8, 1, 1, '978-0385474017', 16.50, 27, '1989-01-01', 246);

-- ── CLIENTES ─────────────────────────────────────────────────
INSERT INTO clientes (nombre, apellido, email, telefono, direccion, fecha_registro) VALUES
('María',    'López Hernández',  'maria.lopez@email.com',    '+52 55 1234 5678', 'Calle Reforma 120, CDMX',           '2023-01-15'),
('Carlos',   'Ramírez Torres',   'carlos.ramirez@email.com', '+52 33 9876 5432', 'Av. Vallarta 800, Guadalajara',     '2023-03-22'),
('Ana',      'Martínez Ruiz',    'ana.martinez@email.com',   '+54 11 4567 8901', 'Av. Corrientes 1200, Buenos Aires', '2023-05-10'),
('Pedro',    'González Silva',   'pedro.gonzalez@email.com', '+56 2 2345 6789',  'Calle Providencia 350, Santiago',   '2023-07-08'),
('Lucía',    'Fernández Díaz',   'lucia.fernandez@email.com','+34 91 6789 0123', 'Gran Vía 45, Madrid',               '2023-09-01'),
('Roberto',  'Sánchez Morales',  'roberto.sanchez@email.com','+52 55 3456 7890', 'Av. Insurgentes 500, CDMX',         '2024-01-12'),
('Valentina','Herrera Castro',   'valentina.herrera@email.com','+57 1 2345 6780','Calle 72 No. 10, Bogotá',           '2024-02-28');

-- ── EMPLEADOS ────────────────────────────────────────────────
INSERT INTO empleados (nombre, apellido, cargo, salario, fecha_contratacion, telefono, email) VALUES
('Javier',   'Moreno Castillo',  'Gerente',     3500.00, '2020-01-10', '+52 55 1111 2222', 'javier.moreno@libreria.com'),
('Sandra',   'Vega Ramos',       'Vendedor',    1800.00, '2021-06-15', '+52 55 3333 4444', 'sandra.vega@libreria.com'),
('Diego',    'Paredes Lara',     'Vendedor',    1800.00, '2022-03-01', '+52 55 5555 6666', 'diego.paredes@libreria.com'),
('Fernanda', 'Ríos Aguilar',     'Cajero',      1600.00, '2022-08-20', '+52 55 7777 8888', 'fernanda.rios@libreria.com'),
('Andrés',   'Delgado Peña',     'Almacenista', 1500.00, '2023-02-14', '+52 55 9999 0000', 'andres.delgado@libreria.com'),
('Camila',   'Núñez Ortega',     'Vendedor',    1850.00, '2023-11-01', '+52 55 1212 3434', 'camila.nunez@libreria.com');

-- ── VENTAS ────────────────────────────────────────────────────
INSERT INTO ventas (id_cliente, id_empleado, fecha_venta, metodo_pago, total) VALUES
(1, 2, '2024-01-10 10:30:00', 'Tarjeta',       51.50),
(2, 3, '2024-01-15 14:20:00', 'Efectivo',       22.50),
(3, 2, '2024-02-05 11:00:00', 'Transferencia',  65.30),
(4, 6, '2024-02-20 16:45:00', 'Tarjeta',        33.50),
(5, 3, '2024-03-12 09:15:00', 'Efectivo',       20.10),
(1, 2, '2024-04-01 12:00:00', 'Tarjeta',        39.70),
(6, 6, '2024-04-18 17:30:00', 'Efectivo',       15.60),
(7, 3, '2024-05-02 10:00:00', 'Transferencia',  41.25),
(2, 2, '2024-05-20 15:40:00', 'Tarjeta',        54.30),
(3, 6, '2024-06-10 13:10:00', 'Efectivo',       23.40);

-- ── DETALLES_VENTA ───────────────────────────────────────────
INSERT INTO detalles_venta (id_venta, id_libro, cantidad, precio_unitario, subtotal) VALUES
(1,  1, 1, 22.50, 22.50),
(1,  9, 1, 12.50, 12.50),
(1, 12, 1, 16.50, 16.50),
(2,  1, 1, 22.50, 22.50),
(3, 11, 1, 20.10, 20.10),
(3,  6, 1, 15.60, 15.60),
(3,  7, 2, 14.80, 29.60),
(4,  3, 1, 21.00, 21.00),
(4,  9, 1, 12.50, 12.50),
(5, 11, 1, 20.10, 20.10),
(6,  5, 1, 23.40, 23.40),
(6, 10, 1, 16.30, 16.30),
(7,  6, 1, 15.60, 15.60),
(8,  4, 1, 18.75, 18.75),
(8,  1, 1, 22.50, 22.50),
(9,  2, 1, 19.90, 19.90),
(9,  8, 1, 17.90, 17.90),
(9, 12, 1, 16.50, 16.50),
(10, 5, 1, 23.40, 23.40);

-- ── PROVEEDORES ──────────────────────────────────────────────
INSERT INTO proveedores (nombre_empresa, contacto, telefono, email, pais) VALUES
('Distribuidora Iberoamericana',  'Luis Mendoza',     '+52 55 4500 1234', 'ventas@distibero.com',   'México'),
('Libros del Sur S.A.',           'Carolina Pérez',    '+54 11 5600 7890', 'pedidos@librosdelsur.ar','Argentina'),
('Comercial Literaria Andina',    'Jorge Huamán',      '+51 1 3200 4567',  'ventas@litandina.pe',   'Perú'),
('Editorial Distribuciones España','Marta García',     '+34 91 7800 1234', 'info@distespana.es',    'España'),
('Red de Libros Centroamérica',   'Oscar Reyes',       '+502 2300 5678',   'contacto@redlibros.gt', 'Guatemala');

-- ── PEDIDOS_PROVEEDOR ────────────────────────────────────────
INSERT INTO pedidos_proveedor (id_proveedor, id_libro, cantidad, fecha_pedido, fecha_entrega, estado, costo_total) VALUES
(1,  1, 50, '2024-01-05', '2024-01-20', 'Entregado',  625.00),
(1,  2, 30, '2024-01-05', '2024-01-22', 'Entregado',  390.00),
(2, 11, 40, '2024-02-10', '2024-02-28', 'Entregado',  520.00),
(3,  4, 25, '2024-03-01', '2024-03-18', 'Entregado',  312.50),
(4,  9, 60, '2024-03-15', '2024-04-01', 'Entregado',  450.00),
(4,  5, 20, '2024-04-10', NULL,         'Enviado',     312.00),
(5,  3, 30, '2024-05-01', NULL,         'Pendiente',   420.00),
(2,  6, 35, '2024-05-15', NULL,         'Pendiente',   364.00),
(1, 12, 25, '2024-06-01', NULL,         'Pendiente',   275.00);
