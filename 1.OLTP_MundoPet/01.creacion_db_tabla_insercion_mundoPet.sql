USE master 
GO

IF EXISTS
(
	SELECT name 
	FROM sysdatabases
	WHERE name = 'MundoPet'
)
DROP DATABASE MundoPet
GO
CREATE DATABASE MundoPet
GO

USE MundoPet
GO

		--CREACION DE SCHEMAS
IF EXISTS
(
	SELECT name 
	FROM sys.schemas
	WHERE name = 'Ventas'
)
DROP SCHEMA Ventas
GO
CREATE SCHEMA Ventas AUTHORIZATION dbo
GO

IF EXISTS
(
	SELECT name 
	FROM sys.schemas
	WHERE name = 'Compras'
)
DROP SCHEMA Compras
GO
CREATE SCHEMA Compras AUTHORIZATION dbo
GO

IF EXISTS
(
	SELECT name 
	FROM sys.schemas
	WHERE name = 'Almacen'
)
DROP SCHEMA Almacen
GO
CREATE SCHEMA Almacen AUTHORIZATION dbo
GO


IF EXISTS
(
	SELECT name 
	FROM sys.schemas
	WHERE name = 'Facturacion'
)
DROP SCHEMA Facturacion
GO
CREATE SCHEMA Facturacion AUTHORIZATION dbo
GO

IF EXISTS
(
	SELECT name 
	FROM sys.schemas
	WHERE name = 'Sistemas'
)
DROP SCHEMA Sistemas
GO
CREATE SCHEMA Sistemas AUTHORIZATION dbo
GO

IF EXISTS
(
	SELECT name 
	FROM sys.schemas
	WHERE name = '´Personal'
)
DROP SCHEMA Personal
GO
CREATE SCHEMA Personal AUTHORIZATION dbo
GO

		--CREACION DE TABLAS

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Ventas' 
		AND 
			t.name= 'Usuario'
)
DROP TABLE Ventas.Usuario
GO
CREATE TABLE Ventas.Usuario(
    id_usu_in INT NOT NULL IDENTITY(1,1),
    ema_usu_vc VARCHAR(150) NOT NULL,
    con_usu_vc VARBINARY(64) NOT NULL,
    fec_reg_usu_da DATE NOT NULL DEFAULT 'GETDATE()'
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Ventas' 
		AND 
			t.name= 'Cliente'
)
DROP TABLE Ventas.Cliente
GO
CREATE TABLE  Ventas.Cliente(
    id_cli_in INT NOT NULL IDENTITY(1,1),
    id_usu_in INT NULL,
    nom_cli_vc VARCHAR(80) NOT NULL,
    ape_cli_vc VARCHAR(80) NOT NULL,
    dir_cli_vc VARCHAR(100) NOT NULL,
    tel_cli_ch CHAR(25) NOT NULL,
	id_dis_in INT NOT NULL,
    update_at DATETIME DEFAULT GETDATE() NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Almacen' 
		AND 
			t.name= 'Categoria'
)
DROP TABLE  Almacen.Categoria
GO
CREATE TABLE Almacen.Categoria(
    id_cat_in INT NOT NULL IDENTITY(1,1),
    nom_cat_vc VARCHAR(100) NOT NULL,
    des_cat_vc VARCHAR(200) NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Almacen' 
		AND 
			t.name= 'Producto'
)
DROP TABLE  Almacen.Producto
GO
CREATE TABLE Almacen.Producto(
    id_pro_in INT NOT NULL IDENTITY(1,1),
    nom_pro_vc VARCHAR(100) NOT NULL,
    cod_pro_vc VARCHAR(25) NOT NULL,
    pre_lis_pro_dc DECIMAL(8, 2) NOT NULL,
    cst_est_pro_dc DECIMAL(8, 2) NOT NULL,
    stk_min_pro_in INT NOT NULL,
    stk_act_pro_in INT NOT NULL,
    id_prv_in INT NOT NULL,
    id_cat_in INT NOT NULL,
    update_at DATETIME DEFAULT GETDATE() NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Compras' 
		AND 
			t.name= 'Proveedor'
)
DROP TABLE  Compras.Proveedor
GO
CREATE TABLE Compras.Proveedor(
    id_prv_in INT NOT NULL IDENTITY(1,1),
    nom_prv_vc VARCHAR(80) NOT NULL,
    ape_prv_vc VARCHAR(80) NOT NULL,
    nom_emp_prv_vc VARCHAR(100) NOT NULL,
    dir_prv_vc VARCHAR(100) NOT NULL,
    pai_emp_prv_vc VARCHAR(50) NOT NULL,
    tel_prv_vc VARCHAR(25) NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Ventas' 
		AND 
			t.name= 'Orden'
)
DROP TABLE  Ventas.Orden
GO
CREATE TABLE Ventas.Orden(
    id_ord_in INT NOT NULL IDENTITY(1,1),
    id_cli_in INT NULL,
    fec_ped_ord_da DATE NULL,
    fec_env_ord_da DATE NULL,
    tip_pag_ord_vc VARCHAR(50) NULL,
    fec_pag_ord_da DATE NULL,
    id_epl_in INT NOT NULL,
    id_est_ord_in INT NOT NULL,
    update_at DATETIME DEFAULT GETDATE() NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Ventas' 
		AND 
			t.name= 'Detalle_de_Orden'
)
DROP TABLE Ventas.Detalle_de_Orden
GO
CREATE TABLE Ventas.Detalle_de_Orden(
    id_ord_in INT NOT NULL,
	id_det_in INT NOT NULL, --**
    id_pro_in INT NOT NULL,
    pre_ord_dc DECIMAL(8, 2) NOT NULL,
    can_ord_in INT NOT NULL,
    des_ord_dc DECIMAL(8, 2) NOT NULL,
    update_at DATETIME DEFAULT GETDATE() NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Facturacion' 
		AND 
			t.name= 'Factura'
)
DROP TABLE Facturacion.Factura
GO
CREATE TABLE Facturacion.Factura(
    id_fac_in INT NOT NULL IDENTITY(1,1),
    id_ord_in INT NOT NULL,
    fec_fac_da DATE NULL,
    igv_fac_dc DECIMAL(8, 2) NULL,
    env_fac_dc DECIMAL(8, 2) NULL,
    update_at DATETIME DEFAULT GETDATE() NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Ventas' 
		AND 
			t.name= 'Estado_de_Orden'
)
DROP TABLE Ventas.Estado_de_Orden
GO
CREATE TABLE Ventas.Estado_de_Orden(
    id_est_ord_in INT NOT NULL,
    nom_est_ord_vc VARCHAR(30) NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Personal' 
		AND 
			t.name= 'Empleado'
)
DROP TABLE Personal.Empleado
GO
CREATE TABLE Personal.Empleado(
    id_epl_in INT NOT NULL IDENTITY(1,1),
    nom_epl_vc VARCHAR(80) NOT NULL,
    ape_epl_vc VARCHAR(80) NOT NULL,
    dni_epl_ch VARCHAR(8) NOT NULL,
    cor_ele_epl_vc VARCHAR(150) NOT NULL,
    crg_epl_vc VARCHAR(100) NOT NULL,
    tel_epl_vc VARCHAR(25) NOT NULL,
    id_rol_in INT NOT NULL,
    update_at DATETIME DEFAULT GETDATE() NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Personal' 
		AND 
			t.name= 'Privilegio_de_empleado'
)
DROP TABLE Personal.Privilegio_de_empleado
GO
CREATE TABLE Personal.Privilegio_de_empleado(
    id_pri_in INT NOT NULL,
    id_epl_in INT NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Sistemas' 
		AND 
			t.name= 'Privilegio'
)
DROP TABLE Sistemas.Privilegio
GO
CREATE TABLE Sistemas.Privilegio(
    id_pri_in INT NOT NULL IDENTITY(1,1),
    nom_pri_vc VARCHAR(60) NOT NULL
);

IF EXISTS
(
	SELECT s.name,t.name
	FROM sys.schemas s JOIN
	sys.tables t ON s.schema_id = t.schema_id
	WHERE 
			s.name = 'Personal' 
		AND 
			t.name= 'Rol'
)
DROP TABLE Personal.Rol
GO
CREATE TABLE Personal.Rol(
    id_rol_in INT NOT NULL IDENTITY(1,1),
    cod_rol_vc VARCHAR(40) NOT NULL,
    nom_rol_vc VARCHAR(60) NOT NULL
);

IF EXISTS
(
	SELECT name 
	FROM sys.tables
	WHERE name = 'Distrito'
)
DROP TABLE Distrito
GO
CREATE TABLE Distrito(
    id_dis_in INT NOT NULL IDENTITY(1,1),
    nom_dis_in VARCHAR(100) NOT NULL
);


		--CREACION DE CONSTRAINTS

-- 1. TABLAS INDEPENDIENTES (PRIMERO PKs Y UKs)

-- Sistemas.Privilegio
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_sistemas_privilegio_id_pri_in'
)
ALTER TABLE Sistemas.Privilegio 
DROP CONSTRAINT pk_sistemas_privilegio_id_pri_in
GO
ALTER TABLE Sistemas.Privilegio 
ADD CONSTRAINT pk_sistemas_privilegio_id_pri_in 
PRIMARY KEY(id_pri_in);
GO

-- Personal.Rol
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_personal_rol_id_rol_in'
)
ALTER TABLE Personal.Rol 
DROP CONSTRAINT pk_personal_rol_id_rol_in
GO
ALTER TABLE Personal.Rol 
ADD CONSTRAINT pk_personal_rol_id_rol_in 
PRIMARY KEY(id_rol_in);
GO

-- Almacen.Categoria
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_almacen_categoria_id_cat_in')
ALTER TABLE Almacen.Categoria 
DROP CONSTRAINT pk_almacen_categoria_id_cat_in
GO
ALTER TABLE Almacen.Categoria 
ADD CONSTRAINT pk_almacen_categoria_id_cat_in 
PRIMARY KEY(id_cat_in);
GO

-- Compras.Proveedor
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_compras_proveedor_id_prv_in'
)
ALTER TABLE Compras.Proveedor
DROP CONSTRAINT pk_compras_proveedor_id_prv_in
GO
ALTER TABLE Compras.Proveedor 
ADD CONSTRAINT pk_compras_proveedor_id_prv_in 
PRIMARY KEY(id_prv_in);
GO

-- Ventas.Estado_de_Orden
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_ventas_estado_de_orden_id_est_ord_in'
)
ALTER TABLE Ventas.Estado_de_Orden 
DROP CONSTRAINT pk_ventas_estado_de_orden_id_est_ord_in
GO
ALTER TABLE Ventas.Estado_de_Orden 
ADD CONSTRAINT pk_ventas_estado_de_orden_id_est_ord_in 
PRIMARY KEY(id_est_ord_in);
GO

-- Ventas.Usuario (con sus UKs)
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_ventas_usuario_id_usu_in'
)
ALTER TABLE Ventas.Usuario 
DROP CONSTRAINT pk_ventas_usuario_id_usu_in
GO
ALTER TABLE Ventas.Usuario 
ADD CONSTRAINT pk_ventas_usuario_id_usu_in 
PRIMARY KEY(id_usu_in);
GO

IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'UQ' AND name = 'ak_ventas_usuario_ema_usu_vc'
)
ALTER TABLE Ventas.Usuario 
DROP CONSTRAINT ak_ventas_usuario_ema_usu_vc
GO
ALTER TABLE Ventas.Usuario 
ADD CONSTRAINT ak_ventas_usuario_ema_usu_vc 
UNIQUE(ema_usu_vc);
GO

IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'UQ' AND name = 'ak_ventas_usuario_con_usu_vc'
)
ALTER TABLE Ventas.Usuario 
DROP CONSTRAINT ak_ventas_usuario_con_usu_vc
GO
ALTER TABLE Ventas.Usuario 
ADD CONSTRAINT ak_ventas_usuario_con_usu_vc 
UNIQUE(con_usu_vc);
GO

-- Distrito (con sus PKs)

IF EXISTS(
	SELECT name
	FROM sysobjects
	WHERE xtype= 'PK' AND name = 'pk_distrito_id_dis_in'
)
ALTER TABLE Distrito
DROP CONSTRAINT pk_distrito_id_dis_in
GO
ALTER TABLE Distrito
ADD CONSTRAINT pk_distrito_id_dis_in
PRIMARY KEY (id_dis_in)
GO

-- 2. TABLAS CON DEPENDENCIAS DE NIVEL 1

-- Personal.Empleado (PK primero)
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_personal_empleado_id_epl_in'
)
ALTER TABLE Personal.Empleado 
DROP CONSTRAINT pk_personal_empleado_id_epl_in
GO
ALTER TABLE Personal.Empleado 
ADD CONSTRAINT pk_personal_empleado_id_epl_in 
PRIMARY KEY(id_epl_in);
GO

-- FK de Empleado a Rol
IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys 
WHERE name = 'fk_personal_empleado_rol_id_rol_in'
)
ALTER TABLE Personal.Empleado 
DROP CONSTRAINT fk_personal_empleado_rol_id_rol_in 
GO
ALTER TABLE Personal.Empleado 
ADD CONSTRAINT fk_personal_empleado_rol_id_rol_in 
FOREIGN KEY (id_rol_in) REFERENCES Personal.Rol(id_rol_in)
GO

-- Almacen.Producto (PK primero)
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_almacen_producto_id_pro_in'
)
ALTER TABLE Almacen.Producto 
DROP CONSTRAINT pk_almacen_producto_id_pro_in
GO
ALTER TABLE Almacen.Producto 
ADD CONSTRAINT pk_almacen_producto_id_pro_in 
PRIMARY KEY(id_pro_in);
GO

-- UK de Producto
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'UQ' AND name = 'ak_almacen_producto_cod_pro_vc'
)
ALTER TABLE Almacen.Producto 
DROP CONSTRAINT ak_almacen_producto_cod_pro_vc
GO
ALTER TABLE Almacen.Producto 
ADD CONSTRAINT ak_almacen_producto_cod_pro_vc 
UNIQUE(cod_pro_vc);
GO

-- FKs de Producto
IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys 
WHERE name = 'fk_almacen_producto_categoria_id_cat_in'
)
ALTER TABLE Almacen.Producto 
DROP CONSTRAINT fk_almacen_producto_categoria_id_cat_in
GO
ALTER TABLE Almacen.Producto 
ADD CONSTRAINT fk_almacen_producto_categoria_id_cat_in 
FOREIGN KEY (id_cat_in) REFERENCES Almacen.Categoria(id_cat_in)
GO

IF EXISTS 
(SELECT name 
FROM sys.foreign_keys 
WHERE name = 'fk_almacen_producto_compras_proveedor_id_prv_in'
)
ALTER TABLE Almacen.Producto 
DROP CONSTRAINT fk_almacen_producto_compras_proveedor_id_prv_in 
GO
ALTER TABLE Almacen.Producto 
ADD CONSTRAINT fk_almacen_producto_compras_proveedor_id_prv_in 
FOREIGN KEY (id_prv_in) REFERENCES Compras.Proveedor(id_prv_in)
GO

-- Ventas.Cliente (PK primero)
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_ventas_cliente_id_cli_in'
)
ALTER TABLE Ventas.Cliente 
DROP CONSTRAINT pk_ventas_cliente_id_cli_in 
GO
ALTER TABLE Ventas.Cliente 
ADD CONSTRAINT pk_ventas_cliente_id_cli_in 
PRIMARY KEY(id_cli_in);
GO

-- FK de Cliente a Usuario
IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys 
WHERE name = 'fk_ventas_cliente_usuario_id_usu_in'
)
ALTER TABLE Ventas.Cliente 
DROP CONSTRAINT fk_ventas_cliente_usuario_id_usu_in
GO
ALTER TABLE Ventas.Cliente 
ADD CONSTRAINT fk_ventas_cliente_usuario_id_usu_in 
FOREIGN KEY (id_usu_in) REFERENCES Ventas.Usuario(id_usu_in)
GO

--FK de Cliente a Distrito
IF EXISTS(
	SELECT name
	FROM sys.foreign_keys
	WHERE name = 'fk_ventas_cliente_dbo_distrito_id_dis_in'
)
ALTER TABLE Ventas.Cliente
DROP CONSTRAINT fk_ventas_cliente_dbo_distrito_id_dis_in
GO
ALTER TABLE Ventas.Cliente
ADD CONSTRAINT fk_ventas_cliente_dbo_distrito_id_dis_in
FOREIGN KEY (id_dis_in) REFERENCES dbo.Distrito(id_dis_in)

-- 3. TABLAS CON MÚLTIPLES DEPENDENCIAS

-- Personal.Privilegio_de_Empleado (PK compuesta)
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_personal_privilegio_de_empleado_id_pri_in_id_epl_in'
)
ALTER TABLE Personal.Privilegio_de_Empleado 
DROP CONSTRAINT pk_personal_privilegio_de_empleado_id_pri_in_id_epl_in
GO
ALTER TABLE Personal.Privilegio_de_Empleado 
ADD CONSTRAINT pk_personal_privilegio_de_empleado_id_pri_in_id_epl_in 
PRIMARY KEY(id_pri_in,id_epl_in);
GO

-- FKs de Privilegio_de_Empleado
IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys 
WHERE name = 'fk_personal_privilegio_de_empleado_empleado_id_epl_in'
)
ALTER TABLE Personal.Privilegio_de_Empleado 
DROP CONSTRAINT fk_personal_privilegio_de_empleado_empleado_id_epl_in
GO
ALTER TABLE Personal.Privilegio_de_Empleado 
ADD CONSTRAINT fk_personal_privilegio_de_empleado_empleado_id_epl_in 
FOREIGN KEY (id_epl_in) REFERENCES Personal.Empleado(id_epl_in)
GO

IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys
WHERE name = 'fk_personal_privilegio_de_empleado_sistemas_privilegio_id_pri_in'
)
ALTER TABLE Personal.Privilegio_de_Empleado 
DROP CONSTRAINT fk_personal_privilegio_de_empleado_sistemas_privilegio_id_pri_in 
GO
ALTER TABLE Personal.Privilegio_de_Empleado 
ADD CONSTRAINT fk_personal_privilegio_de_empleado_sistemas_privilegio_id_pri_in 
FOREIGN KEY (id_pri_in) REFERENCES Sistemas.Privilegio(id_pri_in)
GO

-- Ventas.Orden (PK primero)
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_ventas_orden_id_ord_in'
)
ALTER TABLE Ventas.Orden 
DROP CONSTRAINT pk_ventas_orden_id_ord_in
GO
ALTER TABLE Ventas.Orden 
ADD CONSTRAINT pk_ventas_orden_id_ord_in 
PRIMARY KEY(id_ord_in);
GO

-- FKs de Orden
IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys 
WHERE name = 'fk_ventas_orden_cliente_id_cli_in'
)
ALTER TABLE Ventas.Orden 
DROP CONSTRAINT fk_ventas_orden_cliente_id_cli_in
GO
ALTER TABLE Ventas.Orden 
ADD CONSTRAINT fk_ventas_orden_cliente_id_cli_in 
FOREIGN KEY (id_cli_in) REFERENCES Ventas.Cliente(id_cli_in)
GO

IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys
WHERE name = 'fk_ventas_orden_estado_de_orden_id_est_ord_in'
)
ALTER TABLE Ventas.Orden 
DROP CONSTRAINT fk_ventas_orden_estado_de_orden_id_est_ord_in
GO
ALTER TABLE Ventas.Orden 
ADD CONSTRAINT fk_ventas_orden_estado_de_orden_id_est_ord_in 
FOREIGN KEY (id_est_ord_in) REFERENCES Ventas.Estado_de_Orden(id_est_ord_in)
GO

IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys
WHERE name = 'fk_ventas_orden_personal_empleado_id_epl_in'
)
ALTER TABLE Ventas.Orden 
DROP CONSTRAINT fk_ventas_orden_personal_empleado_id_epl_in 
GO
ALTER TABLE Ventas.Orden 
ADD CONSTRAINT fk_ventas_orden_personal_empleado_id_epl_in 
FOREIGN KEY (id_epl_in) REFERENCES Personal.Empleado(id_epl_in)
GO

-- 4. TABLAS QUE DEPENDEN DE ORDEN

-- Ventas.Detalle_de_Orden (PK primero)
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_ventas_detalle_de_orden_id_ord_in'
)
ALTER TABLE Ventas.Detalle_de_Orden 
DROP CONSTRAINT pk_ventas_detalle_de_orden_id_ord_in_id_det_in
GO
ALTER TABLE Ventas.Detalle_de_Orden 
ADD CONSTRAINT pk_ventas_detalle_de_orden_id_ord_in_id_det_in
PRIMARY KEY(id_ord_in,id_det_in);
GO

-- FKs de Detalle_de_Orden
IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys 
WHERE name = 'fk_ventas_detalle_de_orden_orden_id_ord_in'
)
ALTER TABLE Ventas.Detalle_de_Orden 
DROP CONSTRAINT fk_ventas_detalle_de_orden_orden_id_ord_in 
GO
ALTER TABLE Ventas.Detalle_de_Orden 
ADD CONSTRAINT fk_ventas_detalle_de_orden_orden_id_ord_in 
FOREIGN KEY (id_ord_in) REFERENCES Ventas.Orden(id_ord_in)
GO

IF EXISTS 
(
SELECT name 
FROM sys.foreign_keys 
WHERE name = 'fk_ventas_detalle_de_orden_almacen_producto_id_pro_in'
)
ALTER TABLE Ventas.Detalle_de_Orden 
DROP CONSTRAINT fk_ventas_detalle_de_orden_almacen_producto_id_pro_in
GO
ALTER TABLE Ventas.Detalle_de_Orden 
ADD CONSTRAINT fk_ventas_detalle_de_orden_almacen_producto_id_pro_in 
FOREIGN KEY (id_pro_in) REFERENCES Almacen.Producto(id_pro_in)
GO

-- Facturacion.Factura (PK primero)
IF EXISTS 
(
SELECT name 
FROM sysobjects 
WHERE xtype = 'PK' AND name = 'pk_facturacion_factura_id_fac_in'
)
ALTER TABLE Facturacion.Factura 
DROP CONSTRAINT pk_facturacion_factura_id_fac_in
GO
ALTER TABLE Facturacion.Factura 
ADD CONSTRAINT pk_facturacion_factura_id_fac_in 
PRIMARY KEY(id_fac_in);
GO

-- FK de Factura a Orden
IF EXISTS
(
SELECT name 
FROM sys.foreign_keys 
WHERE name = 'fk_facturacion_factura_ventas_orden_id_ord_in'
)
ALTER TABLE Facturacion.Factura 
DROP CONSTRAINT fk_facturacion_factura_ventas_orden_id_ord_in 
GO
ALTER TABLE Facturacion.Factura 
ADD CONSTRAINT fk_facturacion_factura_ventas_orden_id_ord_in 
FOREIGN KEY (id_ord_in) REFERENCES Ventas.Orden(id_ord_in)
GO

		--INSERCION DE REGISTROS

--INSERCION DE ROLES

INSERT INTO Personal.Rol([cod_rol_vc],[nom_rol_vc]) 
VALUES 
	('R0001','Ventas'),
	('R0002','Compras'),
	('R0003','Almacen'),
	('R0004','Facturacion'),
	('R0005','Personal'),
	('R0006','Sistemas');
GO

-- INSERCION DE DISTRITOS
INSERT INTO Distrito (nom_dis_in) VALUES 
('Lima'),
('Ate'),
('Barranco'),
('Breña'),
('Comas'),
('Chorrillos'),
('El Agustino'),
('Jesús María'),
('La Molina'),
('La Victoria'),
('Lince'),
('Magdalena del Mar'),
('Miraflores'),
('Pueblo Libre'),
('Puente Piedra'),
('Rímac'),
('San Isidro'),
('Independencia'),
('San Juan de Miraflores'),
('San Luis'),
('San Martín de Porres'),
('San Miguel'),
('Santiago de Surco'),
('Surquillo'),
('Villa María del Triunfo'),
('San Juan de Lurigancho'),
('Santa Anita'),
('Los Olivos'),
('San Borja'),
('Villa El Salvador'),
('Santa Rosa'),
('Pucusana'),
('Punta Negra'),
('Punta Hermosa'),
('Lurín'),
('Cieneguilla'),
('Chaclacayo'),
('Chosica'),
('Callao'),
('Bellavista'),
('Carmen de la Legua'),
('La Perla'),
('Ventanilla'),
('Arequipa'),
('Cayma'),
('Cerro Colorado'),
('Trujillo'),
('Victor Larco Herrera'),
('Chiclayo'),
('Pimentel');

--INSERCION DE USUARIOS

INSERT INTO Ventas.Usuario (ema_usu_vc, con_usu_vc, fec_reg_usu_da)
VALUES
('javier.martinez85@gmail.com', HASHBYTES('SHA2_256', 'Jav1er#2023'), '2019-01-15'),
('sofia.garcia92@outlook.com', HASHBYTES('SHA2_256', 'S0f1aG*2022'), '2019-02-03'),
('carlos.rodriguez78@yahoo.com', HASHBYTES('SHA2_256', 'Rodr1guez78'), '2019-02-18'),
('ana.lopez91@gmail.com', HASHBYTES('SHA2_256', 'Ana91L0pez!'), '2019-03-07'),
('miguel.sanchez83@hotmail.com', HASHBYTES('SHA2_256', 'M1gu3lS83@'), '2019-04-22'),
('laura.diaz88@protonmail.com', HASHBYTES('SHA2_256', 'Laur@D1az'), '2019-05-11'),
('david.gomez79@gmail.com', HASHBYTES('SHA2_256', 'D@v1dG0mez'), '2019-06-05'),
('isabel.hernandez94@outlook.com', HASHBYTES('SHA2_256', 'Is@94Hern'), '2019-07-19'),
('jorge.moreno87@yahoo.com', HASHBYTES('SHA2_256', 'Jorg3M87#'), '2019-08-14'),
('elena.ruiz90@gmail.com', HASHBYTES('SHA2_256', '3l3n@Ruiz'), '2019-09-28'),
('francisco.jimenez82@hotmail.com', HASHBYTES('SHA2_256', 'Fr@nJ1m82'), '2019-10-15'),
('carmen.ortiz93@protonmail.com', HASHBYTES('SHA2_256', 'C@rm3nOrt'), '2019-11-02'),
('antonio.serrano84@gmail.com', HASHBYTES('SHA2_256', 'Ant0n10S84'), '2019-12-10'),
('patricia.molina89@outlook.com', HASHBYTES('SHA2_256', 'P@tr1c1a89'), '2020-01-22'),
('manuel.delgado76@yahoo.com', HASHBYTES('SHA2_256', 'M@nu3lD76'), '2020-02-14'),
('raquel.vazquez95@gmail.com', HASHBYTES('SHA2_256', 'R@qu3lV95'), '2020-03-30'),
('jose.iglesias81@hotmail.com', HASHBYTES('SHA2_256', 'J0s3Igles81'), '2020-04-17'),
('teresa.castro86@protonmail.com', HASHBYTES('SHA2_256', 'T3r3s@C86'), '2020-05-09'),
('alberto.mendez80@gmail.com', HASHBYTES('SHA2_256', 'Alb3rt0M80'), '2020-06-25'),
('silvia.nunez97@outlook.com', HASHBYTES('SHA2_256', 'S1lv1@N97'), '2020-07-11'),
('fernando.gutierrez77@yahoo.com', HASHBYTES('SHA2_256', 'F3rn@ndo77'), '2020-08-03'),
('luisa.marquez96@gmail.com', HASHBYTES('SHA2_256', 'Lu1s@M96'), '2020-09-19'),
('victor.ramos75@hotmail.com', HASHBYTES('SHA2_256', 'V1ct0rR75'), '2020-10-28'),
('beatriz.leon89@protonmail.com', HASHBYTES('SHA2_256', 'B3@tr1z89'), '2020-11-15'),
('pablo.morales82@gmail.com', HASHBYTES('SHA2_256', 'P@bl0M82'), '2020-12-07'),
('claudia.medina91@outlook.com', HASHBYTES('SHA2_256', 'Cl@ud1a91'), '2021-01-18'),
('oscar.ferrer78@yahoo.com', HASHBYTES('SHA2_256', '0sc@rF78'), '2021-02-22'),
('natalia.blanco94@gmail.com', HASHBYTES('SHA2_256', 'N@t94Blanco'), '2021-03-09'),
('ruben.soler83@hotmail.com', HASHBYTES('SHA2_256', 'Rub3nS83'), '2021-04-25'),
('irene.marin95@protonmail.com', HASHBYTES('SHA2_256', '1r3n3M95'), '2021-05-14'),
('sergio.romero79@gmail.com', HASHBYTES('SHA2_256', 'S3rg10R79'), '2021-06-03'),
('monica.vidal88@outlook.com', HASHBYTES('SHA2_256', 'M0n1c@V88'), '2021-07-19'),
('jordi.campos76@yahoo.com', HASHBYTES('SHA2_256', 'J0rd1C76'), '2021-08-11'),
('andrea.moya93@gmail.com', HASHBYTES('SHA2_256', 'Andr3@93'), '2021-09-27'),
('guillermo.pastor84@hotmail.com', HASHBYTES('SHA2_256', 'Gu1ll3rm0P'), '2021-10-15'),
('eva.rios87@protonmail.com', HASHBYTES('SHA2_256', '3v@R1os87'), '2021-11-08'),
('adrian.crespo80@gmail.com', HASHBYTES('SHA2_256', 'Adr1@nC80'), '2021-12-22'),
('noelia.benitez97@outlook.com', HASHBYTES('SHA2_256', 'N0el1@97'), '2022-01-14'),
('raul.mateo77@yahoo.com', HASHBYTES('SHA2_256', 'R@ulM77'), '2022-02-28'),
('veronica.galvez96@gmail.com', HASHBYTES('SHA2_256', 'V3r0n1c@96'), '2022-03-15'),
('julio.arias75@hotmail.com', HASHBYTES('SHA2_256', 'Jul10Ar1as'), '2022-04-07'),
('lucia.duran89@protonmail.com', HASHBYTES('SHA2_256', 'Luc1@D89'), '2022-05-19'),
('hugo.ortega82@gmail.com', HASHBYTES('SHA2_256', 'Hug0Or82!'), '2022-06-03'),
('marina.sierra91@outlook.com', HASHBYTES('SHA2_256', 'M@r1n@91'), '2022-07-25'),
('alvaro.bravo78@yahoo.com', HASHBYTES('SHA2_256', '@lvar0B78'), '2022-08-14'),
('cristina.mesa94@gmail.com', HASHBYTES('SHA2_256', 'Cr1st1n@94'), '2022-09-07'),
('gabriel.reyes83@hotmail.com', HASHBYTES('SHA2_256', 'G@br1elR83'), '2022-10-22'),
('olga.cordero95@protonmail.com', HASHBYTES('SHA2_256', '0lg@C95'), '2022-11-15'),
('marcos.lozano79@gmail.com', HASHBYTES('SHA2_256', 'M@rc0sL79'), '2022-12-09'),
('susana.miranda88@outlook.com', HASHBYTES('SHA2_256', 'Sus@n@M88'), '2023-01-18'),
('joaquin.calvo76@yahoo.com', HASHBYTES('SHA2_256', 'J0@qu1n76'), '2023-02-03'),
('lorena.gil93@gmail.com', HASHBYTES('SHA2_256', 'L0r3n@93'), '2023-03-27'),
('ramon.vazquez84@hotmail.com', HASHBYTES('SHA2_256', 'R@m0nV84'), '2023-04-14'),
('rocio.mendez97@protonmail.com', HASHBYTES('SHA2_256', 'R0c10M97'), '2023-05-08'),
('enrique.santos80@gmail.com', HASHBYTES('SHA2_256', 'Enr1qu3S80'), '2023-06-22'),
('celia.pardo89@outlook.com', HASHBYTES('SHA2_256', 'C3l1@P89'), '2023-07-15'),
('felix.gallego77@yahoo.com', HASHBYTES('SHA2_256', 'F3l1xG77'), '2023-08-09'),
('nuria.iglesias96@gmail.com', HASHBYTES('SHA2_256', 'Nur1@I96'), '2023-09-19'),
('arturo.marin75@hotmail.com', HASHBYTES('SHA2_256', 'Artur0M75'), '2023-10-05'),
('miriam.soto88@protonmail.com', HASHBYTES('SHA2_256', 'M1r1@mS88'), '2023-11-28'),
('julian.cabrera82@gmail.com', HASHBYTES('SHA2_256', 'Jul1@nC82'), '2023-12-14'),
('angeles.morales91@outlook.com', HASHBYTES('SHA2_256', '@ng3l3s91'), '2024-01-07'),
('salvador.luna78@yahoo.com', HASHBYTES('SHA2_256', 'S@lv@dor78'), '2024-02-19'),
('concepcion.vidal94@gmail.com', HASHBYTES('SHA2_256', 'C0nc3p94'), '2024-03-05'),
('maria.gonzalez1953@hotmail.com', HASHBYTES('SHA2_256', 'Mari@53!'), '2024-04-22'),
('carlos.lopez1971@yahoo.com', HASHBYTES('SHA2_256', 'Carl0s$71'), '2024-05-15'),
('ana.rodriguez1965@gmail.com', HASHBYTES('SHA2_256', 'AnaR*1965'), '2024-06-03'),
('luis.garcia2020@outlook.com', HASHBYTES('SHA2_256', 'LuisG20#'), '2024-07-19'),
('sofia.martin1988@gmail.com', HASHBYTES('SHA2_256', 'Sofi@1988'), '2024-08-11'),
('juan.perez1958@hotmail.com', HASHBYTES('SHA2_256', 'JuanP*58'), '2024-09-27'),
('laura.sanchez2005@yahoo.com', HASHBYTES('SHA2_256', 'Laura05$'), '2024-10-15'),
('pedro.hernandez1969@gmail.com', HASHBYTES('SHA2_256', 'PedroH#69'), '2024-11-08'),
('isabel.diaz2015@outlook.com', HASHBYTES('SHA2_256', 'IsaD15!'), '2024-12-22'),
('miguel.torres1982@gmail.com', HASHBYTES('SHA2_256', 'MiguelT82*'), '2025-01-14'),
('elena.ruiz1975@hotmail.com', HASHBYTES('SHA2_256', 'Elena75#'), '2025-02-03'),
('david.moreno1999@yahoo.com', HASHBYTES('SHA2_256', 'DavidM99$'), '2025-03-19'),

('carmen.ortega1950@gmail.com', HASHBYTES('SHA2_256', 'Carmen50!'), '2024-04-12'),
('francisco.castro2023@outlook.com', HASHBYTES('SHA2_256', 'Fran23#'), '2024-05-03'),
('teresa.vazquez1963@gmail.com', HASHBYTES('SHA2_256', 'Tere63*'), '2024-06-19'),
('jorge.nunez2008@hotmail.com', HASHBYTES('SHA2_256', 'JorgeN08$'), '2024-07-08'),
('patricia.gomez1980@yahoo.com', HASHBYTES('SHA2_256', 'Patri80!'), '2024-08-22'),
('manuel.serrano1955@gmail.com', HASHBYTES('SHA2_256', 'Manu55#'), '2024-09-15'),
('raquel.iglesias2018@outlook.com', HASHBYTES('SHA2_256', 'Raquel18*'), '2024-10-07'),
('antonio.molina1977@gmail.com', HASHBYTES('SHA2_256', 'Antonio77$'), '2024-11-18'),
('silvia.romero1993@hotmail.com', HASHBYTES('SHA2_256', 'Silvia93!'), '2024-12-05'),
('fernando.alonso1960@yahoo.com', HASHBYTES('SHA2_256', 'Fer60#'), '2025-01-22'),
('natalia.blanco2003@gmail.com', HASHBYTES('SHA2_256', 'Nati03*'), '2025-02-11'),
('oscar.suarez1952@outlook.com', HASHBYTES('SHA2_256', 'Oscar52$'), '2025-03-03'),
('beatriz.mendez2012@gmail.com', HASHBYTES('SHA2_256', 'Bea12!'), '2025-03-18'),
('victor.gil1985@hotmail.com', HASHBYTES('SHA2_256', 'Victor85#'), '2025-03-25'),
('clara.navarro2000@yahoo.com', HASHBYTES('SHA2_256', 'Clara00*'), '2025-03-28'),
('alberto.delgado1973@gmail.com', HASHBYTES('SHA2_256', 'Alberto73$'), '2025-03-29'),
('lucia.cortes1967@outlook.com', HASHBYTES('SHA2_256', 'Lucia67!'), '2025-03-30'),
('jose.martin2025@gmail.com', HASHBYTES('SHA2_256', 'Jose25#'), '2025-03-31'),
('marta.santos1957@hotmail.com', HASHBYTES('SHA2_256', 'Marta57*'), '2025-03-31'),
('pablo.gutierrez1996@yahoo.com', HASHBYTES('SHA2_256', 'Pablo96$'), '2025-03-31'),
('alicia.morales1984@gmail.com', HASHBYTES('SHA2_256', 'Alicia84!'), '2025-03-31'),
('ramon.cabrera2010@outlook.com', HASHBYTES('SHA2_256', 'Ramon10#'), '2025-03-31'),
('eva.marquez1954@gmail.com', HASHBYTES('SHA2_256', 'Eva54*'), '2025-03-31'),
('sergio.ramos2007@hotmail.com', HASHBYTES('SHA2_256', 'Sergio07$'), '2025-03-31'),
('rocio.vidal1979@yahoo.com', HASHBYTES('SHA2_256', 'Rocio79!'), '2025-03-31'),
('angel.campos1962@gmail.com', HASHBYTES('SHA2_256', 'Angel62#'), '2025-03-31'),
('olivia.leon2019@outlook.com', HASHBYTES('SHA2_256', 'Olivia19*'), '2025-03-31');

--INSERCION DE CLIENTES

INSERT INTO Ventas.Cliente (id_usu_in, nom_cli_vc, ape_cli_vc, dir_cli_vc, tel_cli_ch, id_dis_in, update_at)
VALUES
(NULL, 'Mariana', 'Quispe', 'Av. Los Jardines 123', '+51 912345678', 15),
(28, 'Natalia', 'Blanco', 'Calle Los Anturios 787', '+51 987654348', 31),
(NULL, 'Luis', 'Torres', 'Jr. Las Flores 456', '+51 923456789', 12),
(NULL, 'Carmen', 'Vera', 'Calle Los Pinos 789', '+51 934567890', 28),
(17, 'José', 'Iglesias', 'Av. Las Camelias 555', '+51 987654337', 8),
(5, 'Miguel', 'Sánchez', 'Av. Las Palmeras 202', '+51 987654325', 15),
(NULL, 'Carlos', 'Vega', 'Calle Las Orquídeas 12', '+51 945678321', 28),
(33, 'Jordi', 'Campos', 'Jr. Las Buganvillas 232', '+51 987654353', 20),
(19, 'Alberto', 'Méndez', 'Calle Las Gardenias 777', '+51 987654339', 1),
(NULL, 'Ricardo', 'Mendoza', 'Jr. Los Sauces 101', '+51 945678901', 7),
(NULL, 'Silvia', 'Paredes', 'Av. Las Palmeras 202', '+51 956789012', 15),
(23, 'Víctor', 'Ramos', 'Av. Las Violetas 232', '+51 987654343', 4),
(NULL, 'Gloria', 'Salazar', 'Calle Los Olivos 303', '+51 967890123', 3),
(NULL, 'Oscar', 'Ruiz', 'Jr. Las Margaritas 404', '+51 978901234', 22),
(NULL, 'Patricia', 'López', 'Av. Los Girasoles 505', '+51 989012345', 38),
(NULL, 'Jorge', 'Navarro', 'Calle Los Castaños 606', '+51 990123456', 9),
(8, 'Isabel', 'Hernández', 'Av. Los Girasoles 505', '+51 987654328', 38),
(35, 'Guillermo', 'Pastor', 'Av. Las Adelfas 454', '+51 987654355', 26),
(12, 'Carmen', 'Ortiz', 'Jr. Los Tulipanes 909', '+51 987654332', 30),
(41, 'Julio', 'Arias', 'Av. Las Madreselvas 101', '+51 987654361', 43),
(29, 'Rubén', 'Soler', 'Av. Las Hortencias 898', '+51 987654349', 6),
(50, 'Susana', 'Miranda', 'Av. Los Tulipanes 090', '+51 987654370', 50),
(NULL, 'Roberto', 'Soto', 'Jr. Las Azucenas 707', '+51 901234567', 17),
(2, 'Sofía', 'García', 'Av. Los Álamos 456', '+51 987654322', 12),
(15, 'Manuel', 'Delgado', 'Jr. Las Azucenas 333', '+51 987654335', 11),
(27, 'Óscar', 'Ferrer', 'Jr. Las Petunias 676', '+51 987654347', 23),
(36, 'Eva', 'Ríos', 'Jr. Los Jacintos 565', '+51 987654356', 35),
(44, 'Marina', 'Sierra', 'Av. Los Nenúfares 434', '+51 987654364', 46),
(7, 'David', 'Gómez', 'Calle Las Margaritas 404', '+51 987654327', 22),
(20, 'Silvia', 'Núñez', 'Av. Los Crisantemos 888', '+51 987654340', 14),
(39, 'Raúl', 'Mateo', 'Jr. Las Magnolias 898', '+51 987654359', 40),
(NULL, 'Alfonso', 'Cabrera', 'Calle Los Olmos 808', '+51 912345670', 25),
(NULL, 'Elena', 'González', 'Av. Las Acacias 909', '+51 923456781', 2),
(NULL, 'Pedro', 'Santillán', 'Jr. Los Robles 010', '+51 934567892', 19),
(48, 'Olga', 'Cordero', 'Jr. Los Girasoles 878', '+51 987654368', 41),
(NULL, 'Diego', 'Herrera', 'Av. Las Secuoyas 121', '+51 945678903', 2),
(NULL, 'Ana', 'Rubio', 'Jr. Las Hayas 232', '+51 956789014', 11),
(1, 'Javier', 'Martínez', 'Calle Primavera 123', '+51 987654321', 5),
(24, 'Beatriz', 'León', 'Jr. Los Gladiolos 343', '+51 987654344', 29),
(37, 'Adrián', 'Crespo', 'Calle Las Calas 676', '+51 987654357', 37),
(53, 'Ramón', 'Vázquez', 'Av. Las Azucenas 333', '+51 987654373', 7),
(NULL, 'Claudia', 'Vázquez', 'Av. Las Palmeras 343', '+51 967890125', 28),
(6, 'Laura', 'Díaz', 'Jr. Los Olivos 303', '+51 987654326', 6),
(18, 'Teresa', 'Castro', 'Jr. Los Geranios 666', '+51 987654338', 33),
(30, 'Irene', 'Marín', 'Jr. Los Lirios 909', '+51 987654350', 16),
(45, 'Álvaro', 'Bravo', 'Jr. Las Amapolas 545', '+51 987654365', 47),
(57, 'Félix', 'Gallego', 'Jr. Las Gardenias 777', '+51 987654377', 9),
(NULL, 'Javier', 'Molina', 'Jr. Los Pinos 454', '+51 978901236', 11),
(NULL, 'Sara', 'Guzmán', 'Av. Los Robles 565', '+51 989012347', 27),
(10, 'Elena', 'Ruiz', 'Calle Los Lirios 707', '+51 987654330', 17),
(26, 'Claudia', 'Medina', 'Av. Los Pensamientos 565', '+51 987654346', 18),
(49, 'Marcos', 'Lozano', 'Calle Las Rosas 989', '+51 987654369', 49),
(NULL, 'Ángel', 'Ibáñez', 'Calle Las Acacias 676', '+51 900123458', 8),
(4, 'Ana', 'López', 'Calle Los Pinos 101', '+51 987654324', 7),
(21, 'Fernando', 'Gutiérrez', 'Jr. Las Dalias 999', '+51 987654341', 21),
(34, 'Andrea', 'Moya', 'Calle Los Hibiscos 343', '+51 987654354', 32),
(58, 'Nuria', 'Iglesias', 'Calle Los Crisantemos 888', '+51 987654378', 17),
(NULL, 'Eva', 'Sanz', 'Jr. Los Almendros 787', '+51 911234569', 33),
(NULL, 'Rubén', 'Castro', 'Av. Las Encimas 898', '+51 922345670', 1),
(31, 'Sergio', 'Romero', 'Calle Las Azaleas 010', '+51 987654351', 24),
(NULL, 'Natalia', 'Romero', 'Calle Los Sauces 909', '+51 933456781', 14),
(NULL, 'Adrián', 'Suárez', 'Jr. Las Palmeras 020', '+51 944567892', 21),
(NULL, 'Marina', 'Alonso', 'Av. Los Olmos 131', '+51 955678903', 36),
(11, 'Francisco', 'Jiménez', 'Av. Las Orquídeas 808', '+51 987654331', 25),
(46, 'Cristina', 'Mesa', 'Calle Los Dientes de León 656', '+51 987654366', 48),
(NULL, 'Guillermo', 'Gallego', 'Calle Los Álamos 242', '+51 966789014', 4),
(13, 'Antonio', 'Serrano', 'Calle Las Hortensias 111', '+51 987654333', 2),
(32, 'Mónica', 'Vidal', 'Av. Los Helechos 121', '+51 987654352', 13),
(60, 'Miriam', 'Soto', 'Jr. Los Narcisos 000', '+51 987654380', 30),
(NULL, 'Cristina', 'Pérez', 'Jr. Las Secuoyas 353', '+51 977890125', 24),
(22, 'Luisa', 'Márquez', 'Calle Los Narcisos 121', '+51 987654342', 36),
(51, 'Joaquín', 'Calvo', 'Jr. Las Orquídeas 111', '+51 987654371', 28),
(NULL, 'Víctor', 'Santana', 'Av. Los Abetos 464', '+51 988901236', 10),
(NULL, 'Paula', 'Lorenzo', 'Calle Las Encimas 575', '+51 999012347', 18),
(NULL, 'Alberto', 'Benítez', 'Jr. Los Sauces 686', '+51 910123458', 23),
(NULL, 'Francisco', 'Jiménez', 'Calle Los Olmos 797', '+51 921234569', 29),
(38, 'Noelia', 'Benítez', 'Av. Los Nardos 787', '+51 987654358', 39),
(NULL, 'Elena', 'Ramos', 'Jr. Los Álamos 808', '+51 932345670', 16),
(NULL, 'Jorge', 'Gil', 'Av. Las Secuoyas 919', '+51 943456781', 31),
(NULL, 'Ana', 'Serrano', 'Calle Los Pinos 030', '+51 954567892', 13),
(16, 'Raquel', 'Vázquez', 'Calle Los Jazmines 444', '+51 987654336', 27),
(52, 'Lorena', 'Gil', 'Calle Los Claveles 222', '+51 987654372', 15),
(NULL, 'Roberto', 'López', 'Jr. Las Hayas 141', '+51 965678903', 20),
(40, 'Verónica', 'Gálvez', 'Calle Los Tréboles 909', '+51 987654360', 42),
(3, 'Carlos', 'Rodríguez', 'Jr. Las Flores 789', '+51 987654323', 28),
(14, 'Patricia', 'Molina', 'Av. Los Claveles 222', '+51 987654334', 19),
(NULL, 'Lucía', 'Peña', 'Av. Las Palmeras 012', '+51 987654390', 17),
(47, 'Gabriel', 'Reyes', 'Av. Las Margaritas 767', '+51 987654367', 34),
(9, 'Jorge', 'Moreno', 'Jr. Las Rosas 606', '+51 987654329', 9),
(NULL, 'Fernando', 'Gómez', 'Av. Los Robles 34', '+51 978654321', 38),
(55, 'Enrique', 'Santos', 'Calle Las Camelias 555', '+51 987654375', 22),
(42, 'Lucía', 'Durán', 'Jr. Los Pensamientos 212', '+51 987654362', 44),
(25, 'Pablo', 'Morales', 'Calle Las Begonias 454', '+51 987654345', 10),
(54, 'Rocío', 'Méndez', 'Jr. Los Jazmines 444', '+51 987654374', 3),
(43, 'Hugo', 'Ortega', 'Calle Las Campanillas 323', '+51 987654363', 45),
(7, 'David', 'Gómez', 'Av. Las Flores 125', '+51 987654321', 15),
(NULL, 'Lucía', 'Fernández', 'Jr. Los Pinos 342', '+51 987654322', 7),
(12, 'Carmen', 'Ortiz', 'Calle Primavera 789', '+51 987654323', 22),
(23, 'Víctor', 'Ramos', 'Av. Los Álamos 456', '+51 987654324', 38),
(NULL, 'Roberto', 'Sánchez', 'Jr. Las Palmeras 101', '+51 987654325', 9),
(35, 'Guillermo', 'Pastor', 'Calle Los Olivos 202', '+51 987654326', 17),
(NULL, 'Elena', 'Martínez', 'Av. Los Girasoles 303', '+51 987654327', 25),
(41, 'Julio', 'Arias', 'Jr. Las Margaritas 404', '+51 987654328', 30),
(50, 'Susana', 'Miranda', 'Calle Los Jazmines 505', '+51 987654329', 2),
(NULL, 'Alfonso', 'Torres', 'Av. Las Hortensias 606', '+51 987654330', 19),

(65, 'Mariana', 'Quispe', 'Av. Los Jardines 123', '+51 912345678', 15),
(NULL, 'Renato', 'Cáceres', 'Jr. Las Flores 456', '+51 923456789', 12),
(79, 'Teresa', 'Vázquez', 'Jr. Los Jacintos 565', '+51 987654356', 35),
(94, 'José', 'Martín', 'Calle Los Hibiscos 343', '+51 987654354', 32),
(NULL, 'Valeria', 'Espinoza', 'Av. Las Camelias 555', '+51 987654337', 8),
(68, 'Luis', 'García', 'Calle Las Orquídeas 12', '+51 945678321', 28),
(NULL, 'Giancarlo', 'Paredes', 'Jr. Las Buganvillas 232', '+51 987654353', 20),
(83, 'Raquel', 'Iglesias', 'Jr. Los Robles 010', '+51 934567892', 19),
(NULL, 'Diego', 'Salas', 'Jr. Los Sauces 101', '+51 945678901', 7),
(NULL, 'Liliana', 'Castro', 'Av. Las Violetas 232', '+51 987654343', 4),
(71, 'Laura', 'Sánchez', 'Calle Los Olivos 303', '+51 967890123', 3),
(99, 'Eva', 'Márquez', 'Calle Los Álamos 242', '+51 966789014', 4),
(NULL, 'Oswaldo', 'Chávez', 'Av. Los Girasoles 505', '+51 989012345', 38),
(85, 'Silvia', 'Romero', 'Calle Primavera 123', '+51 987654321', 5),
(NULL, 'Rosa', 'Vega', 'Av. Los Girasoles 505', '+51 987654328', 38),
(NULL, 'Humberto', 'Ríos', 'Jr. Los Tulipanes 909', '+51 987654332', 30),
(75, 'Elena', 'Ruiz', 'Av. Las Madreselvas 101', '+51 987654361', 43),
(67, 'Ana', 'Rodríguez', 'Av. Las Palmeras 202', '+51 987654325', 15),
(NULL, 'César', 'Montesinos', 'Av. Las Hortencias 898', '+51 987654349', 6),
(76, 'David', 'Moreno', 'Av. Los Tulipanes 090', '+51 987654370', 50),
(NULL, 'Pamela', 'Zúñiga', 'Av. Los Álamos 456', '+51 987654322', 12),
(NULL, 'Arturo', 'Delgado', 'Jr. Las Petunias 676', '+51 987654347', 23),
(91, 'Clara', 'Navarro', 'Calle Los Lirios 707', '+51 987654330', 17),
(NULL, 'Mirella', 'Quiroz', 'Av. Los Nenúfares 434', '+51 987654364', 46),
(80, 'Jorge', 'Núñez', 'Calle Las Margaritas 404', '+51 987654327', 22),
(73, 'Isabel', 'Díaz', 'Calle Los Castaños 606', '+51 990123456', 9),
(NULL, 'Fabricio', 'Linares', 'Av. Los Crisantemos 888', '+51 987654340', 14),
(81, 'Patricia', 'Gómez', 'Jr. Las Magnolias 898', '+51 987654359', 40),
(NULL, 'Karla', 'Barrios', 'Av. Las Acacias 909', '+51 923456781', 2),
(69, 'Sofía', 'Martín', 'Calle Las Gardenias 777', '+51 987654339', 1),
(89, 'Beatriz', 'Méndez', 'Jr. Las Amapolas 545', '+51 987654365', 47),
(NULL, 'Sheila', 'Córdova', 'Jr. Las Hayas 232', '+51 956789014', 11),
(72, 'Pedro', 'Hernández', 'Jr. Las Margaritas 404', '+51 978901234', 22),
(NULL, 'Máximo', 'Vera', 'Jr. Los Gladiolos 343', '+51 987654344', 29),
(77, 'Carmen', 'Ortega', 'Jr. Las Azucenas 707', '+51 901234567', 17),
(74, 'Miguel', 'Torres', 'Av. Las Adelfas 454', '+51 987654355', 26),
(NULL, 'Nicolás', 'Samanez', 'Av. Las Azucenas 333', '+51 987654373', 7),
(87, 'Natalia', 'Blanco', 'Av. Las Palmeras 343', '+51 967890125', 28),
(NULL, 'Ronald', 'Ponce', 'Jr. Los Girasoles 878', '+51 987654368', 41),
(NULL, 'Jimena', 'Tello', 'Jr. Los Olivos 303', '+51 987654326', 6),
(96, 'Pablo', 'Gutiérrez', 'Calle Las Azaleas 010', '+51 987654351', 24),
(NULL, 'Óscar', 'Ferrer', 'Jr. Los Lirios 909', '+51 987654350', 16),
(NULL, 'Eva', 'Ríos', 'Jr. Las Gardenias 777', '+51 987654377', 9),
(86, 'Fernando', 'Alonso', 'Calle Las Calas 676', '+51 987654357', 37),
(NULL, 'Marina', 'Sierra', 'Av. Los Robles 565', '+51 989012347', 27),
(NULL, 'Raúl', 'Mateo', 'Av. Los Pensamientos 565', '+51 987654346', 18),
(98, 'Ramón', 'Cabrera', 'Av. Las Orquídeas 808', '+51 987654331', 25),
(NULL, 'Olga', 'Cordero', 'Calle Las Acacias 676', '+51 900123458', 8),
(70, 'Juan', 'Pérez', 'Av. Las Palmeras 202', '+51 956789012', 15),
(93, 'Lucía', 'Cortés', 'Calle Los Pinos 101', '+51 987654324', 7),
(NULL, 'Diego', 'Herrera', 'Jr. Las Dalias 999', '+51 987654341', 21),
(102, 'Ángel', 'Campos', 'Jr. Las Orquídeas 111', '+51 987654371', 28),
(88, 'Oscar', 'Suárez', 'Jr. Los Geranios 666', '+51 987654338', 33),
(NULL, 'Ana', 'Rubio', 'Calle Los Crisantemos 888', '+51 987654378', 17),
(103, 'Olivia', 'León', 'Calle Las Encimas 575', '+51 999012347', 18),
(95, 'Marta', 'Santos', 'Jr. Los Almendros 787', '+51 911234569', 33),
(NULL, 'Claudia', 'Vázquez', 'Calle Las Hortensias 111', '+51 987654333', 2),
(100, 'Sergio', 'Ramos', 'Av. Los Helechos 121', '+51 987654352', 13),
(NULL, 'Luisa', 'Márquez', 'Calle Los Narcisos 121', '+51 987654342', 36),
(92, 'Alberto', 'Delgado', 'Calle Las Rosas 989', '+51 987654369', 49),
(82, 'Manuel', 'Serrano', 'Calle Los Olmos 808', '+51 912345670', 25),
(NULL, 'Irene', 'Marín', 'Av. Los Abetos 464', '+51 988901236', 10);

--INSERCION DE PROVEEDORES

INSERT INTO Compras.Proveedor (nom_prv_vc, ape_prv_vc, nom_emp_prv_vc, dir_prv_vc, pai_emp_prv_vc, tel_prv_vc) VALUES
-- Mezcla de países latinoamericanos y europeos
('Carlos', 'Gutiérrez', 'PetFood Premium', 'Av. Las Flores 123', 'Argentina', '+54 11 2345 6789'),
('Sophie', 'Martin', 'Jouets pour Animaux', 'Rue de Paris 45', 'Francia', '+33 1 2345 6789'),
('Juan', 'Martínez', 'Mundo Mascota', 'Carrera 7 #45-21', 'Colombia', '+57 1 234 5678'),
('Hans', 'Schmidt', 'Tierbedarf Berlin', 'Alexanderplatz 12', 'Alemania', '+49 30 1234 567'),
('Ana', 'Rodríguez', 'Felinos & Cía', 'Av. Libertador 789', 'Venezuela', '+58 212 345 6789'),
('David', 'Brown', 'Pet Paradise', 'Oxford Street 56', 'Reino Unido', '+44 20 7123 4567'),
('Luis', 'Fernández', 'Acuarios Chile', 'Providencia 2100', 'Chile', '+56 2 2345 6789'),
('Maria', 'Garcia', 'Animal House', 'Gran Vía 32', 'España', '+34 91 567 8901'),
('Ricardo', 'Silva', 'Pet Brasil', 'Av. Paulista 1001', 'Brasil', '+55 11 2345 6789'),
('Emma', 'Andersson', 'Nordic Pets', 'Drottninggatan 56', 'Suecia', '+46 8 123 45 678'),

('Pedro', 'Gómez', 'DistriMascotas', 'Av. Corrientes 1234', 'Argentina', '+54 11 3456 7890'),
('Luca', 'Bianchi', 'Animali Felici', 'Via Roma 45', 'Italia', '+39 02 6789 0123'),
('Elena', 'Vargas', 'Pet Colombia', 'Calle 85 #12-34', 'Colombia', '+57 1 345 6789'),
('Thomas', 'Müller', 'Zoohandlung München', 'Marienplatz 8', 'Alemania', '+49 89 2345 678'),
('Fernando', 'Ruiz', 'Peces Tropicales', 'Av. Larco 456', 'Perú', '+51 1 234 5678'),
('Sarah', 'Wilson', 'Pet Essentials', 'George Street 100', 'Australia', '+61 2 1234 5678'),
('Diego', 'González', 'Mascotas ARG', 'Av. Santa Fe 2020', 'Argentina', '+54 11 4567 8901'),
('Paul', 'Dubois', 'Paradis des Animaux', 'Rue de Rivoli 78', 'Francia', '+33 1 3456 7890'),
('Gabriela', 'Morales', 'Pet Ecuador', 'Av. Amazonas 123', 'Ecuador', '+593 2 234 5678'),
('Mark', 'Taylor', 'Kiwi Pets', 'Queen Street 34', 'Nueva Zelanda', '+64 9 123 4567'),

('Roberto', 'Vargas', 'DoggyStyle', 'Av. Javier Prado 789', 'Perú', '+51 1 345 6789'),
('Anna', 'Rossi', 'Mondo Animale', 'Via Milano 34', 'Italia', '+39 06 7890 1234'),
('Patricia', 'Castro', 'CatLovers', 'Av. Boyacá 456', 'Colombia', '+57 1 456 7890'),
('Daniel', 'Kim', 'K-Pet Supplies', 'Gangnam-daero 132', 'Corea del Sur', '+82 2 123 4567'),
('Carlos', 'Mendoza', 'PetLand CL', 'Las Condes 2100', 'Chile', '+56 2 3456 7890'),
('Olivia', 'Chen', 'Pet Lovers', 'Zhongxiao E. Rd 100', 'Taiwán', '+886 2 1234 5678'),
('Jorge', 'Hernández', 'PetToys', 'Av. Brasil 123', 'Brasil', '+55 21 2345 6789'),
('Eva', 'Johansson', 'Scandinavian Pets', 'Kungsgatan 12', 'Suecia', '+46 8 234 56 789'),
('Miguel', 'Ramírez', 'Aves Exóticas', 'Av. Bolívar 789', 'Venezuela', '+58 212 456 7890'),
('Peter', 'Nielsen', 'Danish Pets', 'Strøget 56', 'Dinamarca', '+45 32 12 34 56'),

('Carmen', 'Torres', 'ReptiLand', 'Av. Desértica 456', 'Perú', '+51 1 456 7890'),
('Victor', 'Ivanov', 'Pet Bulgaria', 'Vitosha Blvd 12', 'Bulgaria', '+359 2 123 4567'),
('Sofía', 'Pérez', 'Premium Pet', 'Av. Las Heras 123', 'Argentina', '+54 11 5678 9012'),
('Fatima', 'Al-Mansoor', 'Pet Oasis', 'King Faisal St 12', 'Arabia Saudita', '+966 1 234 5678'),
('Andrea', 'Schneider', 'Swiss Pets', 'Bahnhofstrasse 45', 'Suiza', '+41 44 123 4567'),
('Juan', 'Perez', 'Pet Uruguay', 'Av. 18 de Julio 456', 'Uruguay', '+598 2 123 4567'),
('Isabella', 'Santos', 'Pet Shop SP', 'Av. Ibirapuera 1001', 'Brasil', '+55 11 3456 7890'),
('Lucas', 'Van Dijk', 'Holland Pets', 'Damrak 12', 'Países Bajos', '+31 20 123 4567'),
('Raul', 'Ortega', 'Pet Paraguay', 'Av. España 789', 'Paraguay', '+595 21 234 567'),
('George', 'Papadopoulos', 'Greek Pets', 'Ermou Street 56', 'Grecia', '+30 210 123 4567'),

('Lucía', 'Sánchez', 'PetMarket', 'Av. Libertad 505', 'Argentina', '+54 11 6789 0123'),
('Marta', 'Kowalska', 'Poland Pet', 'Nowy Świat 23', 'Polonia', '+48 22 123 4567'),
('Alexander', 'Petrov', 'ZooMarket', 'Tverskaya St 15', 'Rusia', '+7 495 123 4567'),
('Ana', 'Silva', 'Pet Portugal', 'Avenida da Liberdade 45', 'Portugal', '+351 21 123 4567'),
('Fernando', 'Hernández', 'Mascotas PAN', 'Via España 78', 'Panamá', '+507 212 3456'),
('Elena', 'Popa', 'Pet Romania', 'Calea Victoriei 45', 'Rumania', '+40 21 123 4567'),
('Laura', 'Gómez', 'Pet Costa Rica', 'Paseo Colón 56', 'Costa Rica', '+506 2234 5678'),
('Yusuf', 'Kaya', 'Pet Istanbul', 'Istiklal Cd. 45', 'Turquía', '+90 212 345 6789'),
('Daniela', 'Suarez', 'Mascotas BOL', 'Av. Arce 321', 'Bolivia', '+591 2 212 3456'),
('Adriana', 'Valdez', 'Mascotas DOM', 'Av. Churchill 951', 'Rep. Dominicana', '+1 809 234 5678'),

('Roberto', 'Espinoza', 'Pet Guatemala', 'Av. Reforma 987', 'Guatemala', '+502 2234 5678'),
('Silvia', 'Navarro', 'Mascotas HND', 'Blvd. Morazán 159', 'Honduras', '+504 2234 5678'),
('Felipe', 'Miranda', 'Pet El Salvador', 'Paseo Escalón 753', 'El Salvador', '+503 2123 4567'),
('Arturo', 'Campos', 'Pet Nicaragua', 'Carretera Masaya 258', 'Nicaragua', '+505 2123 4567'),
('Lorena', 'Juarez', 'Mascotas PR', 'Av. Ashford 357', 'Puerto Rico', '+1 787 234 5678'),
('Carolina', 'Rios', 'Mascotas CUB', 'Calle 23 #456', 'Cuba', '+53 7 123 4567'),
('Enrique', 'Mora', 'Pet Jamaica', 'Knutsford Blvd 12', 'Jamaica', '+1 876 234 5678'),
('Pablo', 'Gimenez', 'Pet Bahamas', 'Bay Street 34', 'Bahamas', '+1 242 234 5678'),
('Isabel', 'Vega', 'Mascotas T&T', 'Ariapita Avenue 56', 'Trinidad y Tobago', '+1 868 234 5678'),
('Alberto', 'Rios', 'Pet Barbados', 'Broad Street 78', 'Barbados', '+1 246 234 5678'),

('Carmen', 'Luna', 'Mascotas BZ', 'Albert Street 90', 'Belice', '+501 223 4567'),
('Roberto', 'Diaz', 'Pet Guyana', 'Main Street 12', 'Guyana', '+592 223 4567'),
('Patricia', 'Castro', 'Mascotas SR', 'Domineestraat 34', 'Surinam', '+597 212 345'),
('Fernando', 'Gomez', 'Pet Haiti', 'Rue Capois 56', 'Haití', '+509 3123 4567'),
('Gabriela', 'Torres', 'Mascotas AW', 'Caya Croes 78', 'Aruba', '+297 123 4567'),
('Ricardo', 'Mendez', 'Pet Curazao', 'Breedestraat 12', 'Curazao', '+599 9 123 4567'),
('Elena', 'Silva', 'Mascotas Bonaire', 'Kaya Grandi 34', 'Bonaire', '+599 7 123 456'),
('Oscar', 'Ramirez', 'Pet Santa Lucía', 'Bridge Street 56', 'Santa Lucía', '+1 758 234 5678'),
('Claudia', 'Ortiz', 'Mascotas SVG', 'Bay Street 78', 'San Vicente', '+1 784 234 5678'),
('Javier', 'Gutierrez', 'Pet Granada', 'Granby Street 90', 'Granada', '+1 473 234 5678'),

('Daniela', 'Morales', 'Mascotas Antigua', 'High Street 12', 'Antigua', '+1 268 234 5678'),
('Hector', 'Lopez', 'Pet SKN', 'Bay Road 34', 'San Cristóbal', '+1 869 234 5678'),
('Veronica', 'Cruz', 'Mascotas SXM', 'Front Street 56', 'San Martín', '+1 721 234 5678'),
('Raul', 'Ortega', 'Pet VIR', 'Main Street 78', 'Islas Vírgenes', '+1 340 234 5678'),
('Silvia', 'Navarro', 'Mascotas AIA', 'The Valley 12', 'Anguila', '+1 264 234 5678'),
('Felipe', 'Miranda', 'Pet CYM', 'Harbour Drive 34', 'Islas Caimán', '+1 345 234 5678'),
('Adriana', 'Valdez', 'Mascotas BMU', 'Front Street 56', 'Bermudas', '+1 441 234 5678'),
('Arturo', 'Campos', 'Pet AND', 'Av. Meritxell 34', 'Andorra', '+376 123 456'),
('Lucia', 'Fernandez', 'Mascotas MCO', 'Avenue des Beaux-Arts 12', 'Mónaco', '+377 12 34 56 78'),
('Pablo', 'Gimenez', 'Pet LIE', 'Städtle 23', 'Liechtenstein', '+423 234 56 78'),

('María', 'Quispe', 'Mascotas Andinas', 'Av. Arequipa 1256', 'Perú', '+51 1 987 6543'),
('Carlos', 'Vargas', 'PetShop Lima', 'Jr. Huancavelica 345', 'Perú', '+51 1 876 5432'),
('Luisa', 'Fernández', 'Acuarios del Pacífico', 'Calle Los Pinos 234', 'Perú', '+51 1 765 4321'),
('Jorge', 'Mendoza', 'Todo para Mascotas', 'Av. Brasil 789', 'Perú', '+51 1 654 3210'),
('Rosa', 'Torres', 'PetHouse Perú', 'Av. La Marina 1234', 'Perú', '+51 1 543 2109'),
('Pedro', 'Ríos', 'DistriMascotas Perú', 'Jr. Ayacucho 567', 'Perú', '+51 1 432 1098'),
('Ana', 'Gómez', 'Mundo Animal CR', 'Calle 42, San José', 'Costa Rica', '+506 2234 8765'),
('Diego', 'Hernández', 'PetShop MX', 'Av. Insurgentes 789', 'México', '+52 55 1234 5678'),
('Sofía', 'López', 'Mascotas Chile', 'Providencia 2345', 'Chile', '+56 2 9876 5432'),
('Juan', 'Castro', 'PetLand ARG', 'Av. Corrientes 1234', 'Argentina', '+54 11 8765 4321'),
('Carmen', 'Santos', 'Acuarios Perú', 'Av. Javier Prado 3456', 'Perú', '+51 1 321 0987'),
('Luis', 'Ramírez', 'Todo para Perros', 'Av. Salaverry 789', 'Perú', '+51 1 210 9876'),
('Elena', 'Chávez', 'PetFood Perú', 'Jr. Carabaya 123', 'Perú', '+51 1 109 8765'),
('Roberto', 'Silva', 'Mascotas VIP', 'Av. Benavides 4567', 'Perú', '+51 1 098 7654'),
('Patricia', 'Ruiz', 'Animal House PE', 'Calle Las Begonias 234', 'Perú', '+51 1 987 0123'),
('Fernando', 'Morales', 'PetShop Colombia', 'Carrera 15 #32-45', 'Colombia', '+57 1 765 4321'),
('Lucía', 'Díaz', 'Mundo Felino', 'Av. Circunvalación 567', 'Perú', '+51 1 876 1234'),
('Ricardo', 'Ortiz', 'DistriPet', 'Av. Petit Thouars 890', 'Perú', '+51 1 765 2345'),
('Valeria', 'Paredes', 'Acuarios del Norte', 'Av. Túpac Amaru 123', 'Perú', '+51 1 654 3456'),
('Oscar', 'Guzmán', 'Pet Uruguay', 'Av. 18 de Julio 789', 'Uruguay', '+598 2 987 6543'),
('Gabriela', 'Vega', 'Mascotas Ecuador', 'Av. Amazonas 456', 'Ecuador', '+593 2 345 6789'),
('Hugo', 'Flores', 'Pet Paraguay', 'Av. España 123', 'Paraguay', '+595 21 456 7890'),
('Isabel', 'Rojas', 'Todo para Gatos', 'Jr. de la Unión 456', 'Perú', '+51 1 543 4567'),
('Mario', 'Salazar', 'Pet Venezuela', 'Av. Libertador 789', 'Venezuela', '+58 212 987 6543'),
('Claudia', 'Medina', 'Mascotas Bolivia', 'Av. Arce 567', 'Bolivia', '+591 2 345 6789'),
('Raúl', 'Córdova', 'Pet República Dominicana', 'Av. Winston Churchill 123', 'República Dominicana', '+1 809 765 4321'),
('Silvia', 'Ponce', 'Mundo Acuático', 'Av. La Molina 2345', 'Perú', '+51 1 432 5678'),
('Felipe', 'Cabrera', 'Pet Guatemala', 'Av. Reforma 789', 'Guatemala', '+502 2234 5678'),
('Daniela', 'Aguirre', 'Mascotas Panamá', 'Via España 456', 'Panamá', '+507 212 3456'),
('Alberto', 'Miranda', 'PetShop Nicaragua', 'Carretera Masaya 123', 'Nicaragua', '+505 2123 4567');

--INSERCION DE CATEGORIAS

INSERT INTO Almacen.Categoria (nom_cat_vc, des_cat_vc) VALUES
('Alimentos para perros', 'Comida seca, húmeda y snacks para perros de todas las edades y razas'),
('Alimentos para gatos', 'Comida seca, húmeda y golosinas para gatos'),
('Juguetes para perros', 'Pelotas, mordedores y juguetes interactivos'),
('Juguetes para gatos', 'Rascadores, plumas y juguetes con catnip'),
('Camas para mascotas', 'Camas, colchonetas y almohadones para perros y gatos'),
('Correas y collares', 'Correas, arneses y collares para paseo'),
('Higiene y cuidado', 'Shampoo, cepillos y productos de limpieza'),
('Arena para gatos', 'Arenas sanitarias y bandejas'),
('Transportadoras', 'Jaulas y bolsos para transporte seguro'),
('Comederos y bebederos', 'Platos, dispensadores y fuentes de agua'),
('Productos para roedores', 'Alimentos y accesorios para hámsters y conejos'),
('Productos para aves', 'Alimentos y jaulas para pájaros'),
('Acuarios y peceras', 'Tanques y accesorios para peces'),
('Medicamentos', 'Vitaminas y productos veterinarios básicos'),
('Control de plagas', 'Antipulgas y antigarrapatas'),
('Ropa para perros', 'Abrigos y vestimenta para climas fríos'),
('Adiestramiento', 'Productos para entrenamiento y educación'),
('Snacks y premios', 'Golosinas y recompensas para entrenamiento'),
('Productos para cachorros', 'Alimentos y accesorios especiales para perros jóvenes'),
('Productos para gatitos', 'Alimentos y accesorios especiales para gatos jóvenes'),
('Cuidado dental', 'Cepillos, pastas y snacks para higiene bucal'),
('Productos para mascotas senior', 'Artículos para animales mayores'),
('Alimentos hipoalergénicos', 'Dietas para mascotas con alergias alimentarias'),
('Alimentos sin grano', 'Comida libre de cereales para perros y gatos'),
('Alimentos húmedos', 'Latas y sobres de comida blanda'),
('Alimentos secos', 'Croquetas y pienso para mascotas'),
('Premios naturales', 'Snacks saludables sin conservantes artificiales'),
('Juguetes interactivos', 'Juguetes que estimulan mentalmente'),
('Rascadores para gatos', 'Postes y superficies para afilar uñas'),
('Chalecos para perros', 'Arnéses y chalecos de seguridad'),
('Placas identificadoras', 'Chapas con información del dueño'),
('Camas ortopédicas', 'Camas especiales para mascotas con problemas articulares'),
('Camas elevadas', 'Camas con base elevada para mejor ventilación'),
('Pañales para mascotas', 'Para perros ancianos o en celo'),
('Toallas sanitarias', 'Protectores para camas y muebles'),
('Perfumes para mascotas', 'Fragancias y desodorantes'),
('Cortauñas y limas', 'Herramientas para cuidado de uñas'),
('Cepillos y peines', 'Para diferentes tipos de pelaje'),
('Champús medicados', 'Para problemas de piel específicos'),
('Acondicionadores', 'Para pelaje suave y brillante'),
('Gotas para oídos', 'Limpieza y tratamiento ótico'),
('Gotas para ojos', 'Solución para limpieza ocular'),
('Suplementos vitamínicos', 'Vitaminas y minerales adicionales'),
('Productos para articulaciones', 'Glucosamina y condroitina'),
('Probióticos', 'Para salud digestiva');

--INSERCION DE PRODUCTOS 

INSERT INTO Almacen.Producto (nom_pro_vc, cod_pro_vc, pre_lis_pro_dc, cst_est_pro_dc, stk_min_pro_in, stk_act_pro_in, id_prv_in, id_cat_in, update_at) VALUES
-- Alimentos para perros (Categoría 1)
('Croquetas Premium Adulto', 'PROD001', 120.50, 80.25, 20, 150, 15, 1),
('Alimento Húmedo Carne', 'PROD002', 25.90, 15.50, 30, 200, 3, 1),
('Snacks Dental Canino', 'PROD003', 45.75, 28.30, 40, 180, 27, 18),
('Alimento Cachorro Razas Pequeñas', 'PROD004', 135.80, 90.45, 15, 120, 8, 19),
('Dieta Hipoalergénica', 'PROD005', 180.00, 120.75, 10, 80, 42, 23),

-- Alimentos para gatos (Categoría 2)
('Pienso Adulto Pescado', 'PROD006', 110.25, 75.60, 25, 170, 12, 2),
('Latas Atún y Vegetales', 'PROD007', 18.50, 10.80, 50, 300, 35, 2),
('Snacks para Gatos', 'PROD008', 32.90, 19.75, 35, 220, 19, 18),
('Alimento Gatitos', 'PROD009', 95.60, 65.30, 20, 150, 7, 20),
('Dieta Renal Felina', 'PROD010', 210.00, 150.50, 8, 5, 23, 2),

-- Juguetes para perros (Categoría 3)
('Pelota Resistente', 'PROD011', 35.90, 22.40, 30, 200, 5, 3),
('Mordedor Hueso', 'PROD012', 55.25, 35.80, 25, 20, 31, 3),
('Juguete Interactivo', 'PROD013', 75.50, 50.25, 15, 100, 14, 27),
('Frisbee', 'PROD014', 42.75, 28.90, 20, 150, 9, 3),
('Cuerda para Jalar', 'PROD015', 28.30, 18.50, 40, 250, 38, 3),

-- Juguetes para gatos (Categoría 4)
('Rascador Torre', 'PROD016', 320.00, 220.50, 10, 50, 16, 4),
('Pluma con Catnip', 'PROD017', 22.90, 14.50, 60, 300, 22, 4),
('Túnel para Gatos', 'PROD018', 150.75, 95.80, 12, 70, 11, 4),
('Ratón de Juguete', 'PROD019', 15.50, 9.90, 80, 400, 29, 4),
('Pelota con Sonido', 'PROD020', 18.75, 12.30, 70, 350, 4, 4),

-- Camas para mascotas (Categoría 5)
('Cama Ovalada Mediana', 'PROD021', 180.90, 120.75, 15, 90, 17, 5),
('Colchón Ortopédico', 'PROD022', 250.00, 180.50, 8, 45, 33, 31),
('Cama Elevada Grande', 'PROD023', 210.75, 150.25, 10, 60, 26, 32),
('Almohadón Suave', 'PROD024', 95.50, 65.80, 20, 15, 2, 5),
('Cama Iglú', 'PROD025', 135.25, 95.60, 12, 10, 40, 5),

-- Correas y collares (Categoría 6)
('Correa Retráctil', 'PROD026', 85.90, 55.75, 25, 150, 13, 6),
('Arnés Ajustable', 'PROD027', 120.50, 85.25, 20, 130, 24, 6),
('Collar Antipulgas', 'PROD028', 65.75, 45.90, 30, 200, 36, 6),
('Correa Nylon', 'PROD029', 45.25, 30.50, 40, 250, 1, 6),
('Chaleco Salvavidas', 'PROD030', 175.00, 125.75, 8, 50, 30, 29),

-- Higiene y cuidado (Categoría 7)
('Shampoo Hidratante', 'PROD031', 55.90, 38.50, 25, 180, 21, 7),
('Cepillo Deslanador', 'PROD032', 45.25, 30.75, 30, 200, 34, 37),
('Cortauñas Profesional', 'PROD033', 65.00, 45.25, 15, 100, 28, 36),
('Perfume Mascotas', 'PROD034', 75.50, 55.90, 20, 150, 6, 35),
('Toallitas Húmedas', 'PROD035', 32.90, 22.50, 50, 300, 10, 7),

-- Arena para gatos (Categoría 8)
('Arena Aglomerante', 'PROD036', 85.75, 60.25, 30, 20, 18, 8),
('Arena Perfumada', 'PROD037', 75.25, 55.90, 35, 220, 32, 8),
('Bandeja Sanitaria', 'PROD038', 120.00, 85.75, 15, 90, 25, 8),
('Arena Ecológica', 'PROD039', 95.50, 70.25, 25, 150, 39, 8),
('Tapete Absorbente', 'PROD040', 45.90, 32.50, 40, 250, 20, 34),

-- Transportadoras (Categoría 9)
('Transportadora Pequeña', 'PROD041', 220.00, 160.75, 10, 60, 37, 9),
('Bolsón Transporte', 'PROD042', 180.50, 130.25, 15, 80, 41, 9),
('Jaula Plegable', 'PROD043', 350.75, 280.90, 8, 45, 43, 9),
('Transportadora Aérea', 'PROD044', 420.00, 350.50, 5, 30, 44, 9),
('Mochila Transporte', 'PROD045', 195.25, 150.75, 12, 70, 45, 9),

-- Comederos y bebederos (Categoría 10)
('Comedero Doble', 'PROD046', 65.90, 45.25, 30, 200, 40, 10),
('Fuente de Agua', 'PROD047', 185.75, 140.50, 12, 75, 21, 10),
('Dispensador Automático', 'PROD048', 320.00, 250.75, 8, 5, 14, 10),
('Plato Acero Inoxidable', 'PROD049', 45.25, 32.90, 50, 30, 16, 10),
('Bebedero Flotante', 'PROD050', 28.90, 19.50, 60, 350, 27, 10),

-- Productos para roedores (Categoría 11)
('Alimento Conejos', 'PROD051', 85.50, 60.25, 20, 150, 18, 11),
('Jaula Hámster', 'PROD052', 150.75, 110.90, 15, 9, 13, 11),
('Rueda Ejercicio', 'PROD053', 65.25, 45.90, 30, 200, 34, 11),
('Henos y Hierbas', 'PROD054', 42.90, 30.50, 40, 250, 20, 11),
('Túnel para Roedores', 'PROD055', 55.75, 40.25, 25, 180, 10, 11),

-- Productos para aves (Categoría 12)
('Alimento Canarios', 'PROD056', 65.90, 45.25, 30, 20, 56, 12),
('Jaula Grande', 'PROD057', 280.00, 220.75, 8, 50, 41, 12),
('Snacks Semillas', 'PROD058', 32.50, 22.90, 50, 300, 79, 12),
('Bebedero Automático', 'PROD059', 45.75, 32.50, 40, 250, 80, 12),
('Columpio para Aves', 'PROD060', 28.90, 19.50, 60, 350, 67, 12),

-- Acuarios y peceras (Categoría 13)
('Acuario 50L', 'PROD061', 450.00, 380.75, 5, 30, 39, 13),
('Filtro Externo', 'PROD062', 320.50, 250.25, 8, 45, 60, 13),
('Calentador 100W', 'PROD063', 95.75, 70.90, 15, 90, 45, 13),
('Decoración Coral', 'PROD064', 65.25, 45.90, 30, 200, 16, 13),
('Alimento Peces Tropicales', 'PROD065', 42.90, 30.50, 40, 250, 65, 13),

-- Medicamentos (Categoría 14)
('Vitaminas Complejas', 'PROD066', 85.50, 60.25, 20, 150, 47, 14),
('Antiparasitario Interno', 'PROD067', 65.75, 45.90, 30, 200, 29, 14),
('Gotas Óticas', 'PROD068', 55.25, 40.50, 25, 180, 15, 40),
('Shampoo Medicado', 'PROD069', 75.90, 55.75, 20, 150, 18, 38),
('Suplemento Articulaciones', 'PROD070', 120.00, 90.25, 15, 100, 52, 42),

-- Control de plagas (Categoría 15)
('Pipeta Antipulgas', 'PROD071', 95.50, 70.25, 30, 200, 70, 15),
('Spray Repelente', 'PROD072', 65.25, 45.90, 40, 250, 57, 15),
('Collar Antiparasitario', 'PROD073', 85.75, 60.50, 25, 180, 39, 15),
('Talco Desinfectante', 'PROD074', 45.90, 32.50, 50, 300, 47, 15),
('Shampoo Antipulgas', 'PROD075', 55.25, 40.75, 35, 220, 43, 15),

-- Ropa para perros (Categoría 16)
('Abrigo Impermeable', 'PROD076', 120.50, 85.25, 20, 150, 60, 16),
('Suéter Lana', 'PROD077', 95.75, 70.90, 25, 180, 31, 16),
('Vestido Fiesta', 'PROD078', 85.25, 60.50, 30, 200, 40, 16),
('Botines Protección', 'PROD079', 65.90, 45.25, 35, 220, 29, 16),
('Bandana Estampada', 'PROD080', 22.50, 15.90, 80, 400, 54, 16),

-- Adiestramiento (Categoría 17)
('Clicker Entrenamiento', 'PROD081', 28.90, 19.50, 60, 350, 11, 17),
('Silbato Ultrasonido', 'PROD082', 45.25, 32.90, 40, 250, 5, 17),
('Spray Educativo', 'PROD083', 65.75, 45.90, 30, 200, 8, 17),
('Libro Adiestramiento', 'PROD084', 95.50, 70.25, 20, 150, 8, 17),
('Juguete Inteligente', 'PROD085', 120.00, 90.75, 15, 100, 12, 17),

-- Snacks y premios (Categoría 18)
('Hueso Dental', 'PROD086', 45.25, 32.90, 50, 300, 27, 18),
('Galletas Naturales', 'PROD087', 32.50, 22.90, 60, 35, 22, 18),
('Barritas Energéticas', 'PROD088', 28.90, 19.50, 70, 400, 34, 18),
('Snacks Deshidratados', 'PROD089', 55.75, 40.25, 40, 250, 9, 18),
('Premios Entrenamiento', 'PROD090', 22.50, 15.90, 80, 450, 34, 18),

-- Productos para cachorros (Categoría 19)
('Alimento Cachorro Razas Grandes', 'PROD091', 140.50, 95.25, 20, 150, 31, 19),
('Kit Cachorro', 'PROD092', 220.00, 180.75, 10, 60, 64, 19),
('Juguetes Mordedores', 'PROD093', 45.25, 32.90, 40, 250, 45, 19),
('Cama Cachorro', 'PROD094', 95.50, 70.25, 25, 180, 12, 19),
('Shampoo Cachorro', 'PROD095', 55.90, 38.50, 30, 200, 23, 19),

-- Productos para gatitos (Categoría 20)
('Alimento Gatitos', 'PROD096', 110.25, 75.60, 25, 170, 5, 20),
('Arena Gatitos', 'PROD097', 65.75, 45.90, 35, 22, 2, 20),
('Juguetes Suaves', 'PROD098', 28.90, 19.50, 60, 350, 60, 20),
('Rascador Pequeño', 'PROD099', 95.50, 70.25, 20, 150, 60, 20),
('Cama Calentita', 'PROD100', 85.25, 60.50, 25, 180, 65, 20),

-- Cuidado dental (Categoría 21)
('Cepillo Dental', 'PROD101', 45.25, 32.90, 40, 25, 15, 21),
('Pasta Dental', 'PROD102', 55.75, 40.25, 35, 220, 27, 21),
('Snacks Dentales', 'PROD103', 65.90, 45.25, 50, 300, 38, 21),
('Enjuague Bucal', 'PROD104', 75.50, 55.90, 25, 180, 42, 21),
('Juguete Dental', 'PROD105', 32.50, 22.90, 60, 350, 8, 21),

-- Productos para mascotas senior (Categoría 22)
('Alimento Senior', 'PROD106', 150.75, 110.90, 15, 90, 12, 22),
('Cama Ortopédica', 'PROD107', 280.00, 220.75, 8, 50, 35, 22),
('Suplemento Senior', 'PROD108', 95.50, 70.25, 20, 150, 19, 22),
('Pañales Geriátricos', 'PROD109', 65.25, 45.90, 30, 200, 7, 33),
('Shampoo Suave', 'PROD110', 55.90, 38.50, 25, 180, 23, 22),

-- Alimentos hipoalergénicos (Categoría 23)
('Dieta Cordero', 'PROD111', 180.00, 130.75, 10, 60, 3, 23),
('Alimento Sin Gluten', 'PROD112', 160.50, 120.25, 15, 80, 27, 23),
('Pienso Pescado', 'PROD113', 170.75, 130.90, 12, 70, 42, 23),
('Dieta Hidrolizada', 'PROD114', 210.00, 180.50, 8, 45, 8, 23),
('Snacks Hipoalergénicos', 'PROD115', 65.25, 45.90, 30, 200, 15, 23),

-- Alimentos sin grano (Categoría 24)
('Pienso Grain Free', 'PROD116', 175.50, 130.25, 15, 90, 19, 24),
('Alimento Natural', 'PROD117', 185.75, 140.90, 12, 7, 35, 24),
('Dieta Proteica', 'PROD118', 195.00, 150.75, 10, 60, 7, 24),
('Snacks Sin Cereales', 'PROD119', 45.25, 32.90, 40, 250, 23, 24),
('Comida Húmeda GF', 'PROD120', 32.50, 22.90, 50, 300, 12, 24),

-- Alimentos húmedos (Categoría 25)
('Latas Pollo', 'PROD121', 22.90, 15.50, 60, 350, 3, 25),
('Sobres Carne', 'PROD122', 18.50, 12.90, 70, 400, 27, 25),
('Paté Pescado', 'PROD123', 20.75, 15.90, 50, 300, 42, 25),
('Comida Gourmet', 'PROD124', 25.50, 18.90, 40, 250, 8, 25),
('Dieta Veterinaria', 'PROD125', 28.90, 22.50, 30, 200, 15, 25),

-- Alimentos secos (Categoría 26)
('Croquetas Estandar', 'PROD126', 110.25, 75.60, 30, 200, 19, 26),
('Pienso Light', 'PROD127', 120.50, 85.25, 25, 180, 35, 26),
('Alimento Performance', 'PROD128', 135.75, 100.90, 20, 150, 7, 26),
('Dieta Especial', 'PROD129', 150.00, 120.75, 15, 100, 23, 26),
('Snacks Secos', 'PROD130', 45.25, 32.90, 50, 300, 12, 26),

-- Premios naturales (Categoría 27)
('Huesos Naturales', 'PROD131', 55.75, 40.25, 40, 250, 3, 27),
('Barritas Frutas', 'PROD132', 32.50, 22.90, 60, 350, 27, 27),
('Snacks Orgánicos', 'PROD133', 28.90, 19.50, 70, 40, 42, 27),
('Premios Deshidratados', 'PROD134', 45.25, 32.90, 50, 300, 8, 27),
('Galletas Integrales', 'PROD135', 22.50, 15.90, 80, 450, 15, 27),

-- Juguetes interactivos (Categoría 28)
('Rompecabezas Comida', 'PROD136', 95.50, 70.25, 20, 150, 19, 28),
('Pelota Dispensadora', 'PROD137', 65.25, 45.90, 30, 200, 35, 28),
('Juguete Inteligente', 'PROD138', 85.75, 60.50, 25, 180, 7, 28),
('Laberinto Comida', 'PROD139', 120.00, 90.75, 15, 100, 23, 28),
('Puzzle Canino', 'PROD140', 75.50, 55.90, 20, 150, 12, 28),

-- Rascadores para gatos (Categoría 29)
('Rascador Grande', 'PROD141', 250.00, 190.75, 8, 50, 3, 29),
('Poste Fibra Sisal', 'PROD142', 180.50, 130.25, 12, 70, 27, 29),
('Rascador con Plataformas', 'PROD143', 320.75, 250.90, 6, 40, 42, 29),
('Rascador Económico', 'PROD144', 95.50, 70.25, 20, 150, 8, 29),
('Combo Rascador y Juguete', 'PROD145', 135.25, 100.50, 15, 90, 15, 29),

-- Chalecos para perros (Categoría 30)
('Arnés Reflectante', 'PROD146', 120.50, 85.25, 20, 150, 19, 30),
('Chaleco Ajustable', 'PROD147', 95.75, 70.90, 25, 18, 35, 30),
('Arnés de Paseo', 'PROD148', 85.25, 60.50, 30, 200, 7, 30),
('Chaleco Táctico', 'PROD149', 150.00, 120.75, 15, 100, 23, 30),
('Arnés Pecho Ancho', 'PROD150', 65.90, 45.25, 35, 220, 12, 30),

-- Placas identificadoras (Categoría 31)
('Chapa Grabada', 'PROD151', 45.25, 32.90, 50, 30, 3, 31),
('Placa Personalizada', 'PROD152', 55.75, 40.25, 40, 250, 27, 31),
('Medallón Reflectante', 'PROD153', 32.50, 22.90, 60, 35, 42, 31),
('Placa con QR', 'PROD154', 65.90, 45.25, 35, 220, 8, 31),
('Chapa Premium', 'PROD155', 75.50, 55.90, 30, 200, 15, 31),

-- Camas ortopédicas (Categoría 32)
('Cama Memory Foam', 'PROD156', 280.00, 220.75, 8, 50, 19, 32),
('Colchón Terapéutico', 'PROD157', 220.50, 180.25, 10, 60, 35, 32),
('Cama Rehabilitación', 'PROD158', 350.75, 280.90, 6, 40, 7, 32),
('Almohada Ortopédica', 'PROD159', 150.00, 120.75, 15, 100, 23, 32),
('Base Elevada Ortopédica', 'PROD160', 195.25, 150.50, 12, 70, 12, 32),

-- Camas elevadas (Categoría 33)
('Cama Elevada Mediana', 'PROD161', 180.90, 130.75, 15, 90, 3, 33),
('Base Elevada Grande', 'PROD162', 210.50, 160.25, 12, 70, 27, 33),
('Cama Redonda Elevada', 'PROD163', 175.75, 140.90, 15, 90, 42, 33),
('Cama Elevada Plegable', 'PROD164', 150.00, 120.75, 20, 120, 8, 33),
('Base Ajustable', 'PROD165', 195.25, 150.50, 10, 60, 15, 33),

-- Pañales para mascotas (Categoría 34)
('Pañales Talla M', 'PROD166', 85.50, 60.25, 30, 200, 19, 34),
('Protecciones Desechables', 'PROD167', 65.25, 45.90, 40, 250, 35, 34),
('Pañales Reusables', 'PROD168', 95.75, 70.50, 25, 180, 7, 34),
('Protección para Cama', 'PROD169', 45.90, 32.50, 50, 30, 23, 34),
('Pañales Postoperatorios', 'PROD170', 55.25, 40.75, 35, 220, 12, 34),

-- Toallas sanitarias (Categoría 35)
('Toallas Absorbentes', 'PROD171', 32.50, 22.90, 60, 350, 3, 35),
('Protector de Cama', 'PROD172', 45.25, 32.90, 50, 300, 27, 35),
('Forro Impermeable', 'PROD173', 55.75, 40.25, 40, 250, 42, 35),
('Toallas Desechables', 'PROD174', 28.90, 19.50, 70, 400, 8, 35),
('Protector de Asiento', 'PROD175', 65.90, 45.25, 35, 22, 15, 35),

-- Perfumes para mascotas (Categoría 36)
('Perfume Frescor', 'PROD176', 55.90, 38.50, 30, 200, 19, 36),
('Spray Neutralizador', 'PROD177', 45.25, 32.90, 40, 250, 35, 36),
('Colonia Suave', 'PROD178', 65.75, 45.90, 35, 220, 7, 36),
('Perfume Larga Duración', 'PROD179', 75.50, 55.90, 25, 180, 23, 36),
('Spray Desodorante', 'PROD180', 42.90, 30.50, 50, 300, 12, 36),

-- Cortauñas y limas (Categoría 37)
('Cortauñas Profesional', 'PROD181', 45.25, 32.90, 40, 250, 3, 37),
('Tijera Especial', 'PROD182', 55.75, 40.25, 35, 220, 27, 37),
('Kit Completo', 'PROD183', 85.50, 60.25, 25, 18, 42, 37),
('Lima Electrónica', 'PROD184', 120.00, 90.75, 15, 100, 8, 37),
('Cortauñas Pequeño', 'PROD185', 32.50, 22.90, 60, 350, 15, 37),

-- Cepillos y peines (Categoría 38)
('Cepillo de Cerdas', 'PROD186', 28.90, 19.50, 60, 350, 19, 38),
('Peine Metálico', 'PROD187', 22.50, 15.90, 70, 400, 35, 38),
('Guante Masajeador', 'PROD188', 35.90, 25.50, 50, 300, 7, 38),
('Kit Cuidado Pelo', 'PROD189', 65.25, 45.90, 30, 200, 23, 38),
('Cepillo Desenredante', 'PROD190', 45.25, 32.90, 40, 250, 12, 38),

-- Champús medicados (Categoría 39)
('Shampoo Antihongos', 'PROD191', 75.50, 55.90, 25, 180, 3, 39),
('Shampoo Antialérgico', 'PROD192', 65.25, 45.90, 30, 200, 27, 39),
('Tratamiento Sarna', 'PROD193', 85.75, 60.50, 20, 150, 42, 39),
('Shampoo Hidratante', 'PROD194', 55.90, 38.50, 35, 220, 8, 39),
('Shampoo Seco', 'PROD195', 45.25, 32.90, 40, 25, 15, 39),

-- Acondicionadores (Categoría 40)
('Acondicionador Pelo Largo', 'PROD196', 55.75, 40.25, 35, 220, 19, 40),
('Spray Desenredante', 'PROD197', 45.25, 32.90, 40, 250, 35, 40),
('Mascarilla Nutritiva', 'PROD198', 65.90, 45.25, 30, 200, 7, 40),
('Acondicionador Seco', 'PROD199', 42.90, 30.50, 50, 300, 23, 40),
('Spray Brillante', 'PROD200', 32.50, 22.90, 60, 350, 12, 40);

--INSERCION DE ESTADO DE ORDEN 
INSERT INTO [Ventas].[Estado_de_Orden]([id_est_ord_in],[nom_est_ord_vc]) VALUES (1,'Pendiente'),
(2,'Nuevo'),
(3,'Facturado'),
(4,'Enviado'),
(5,'Cerrado');


--INSERCION DE EMPLEADOS

INSERT INTO Personal.Empleado(nom_epl_vc, ape_epl_vc, dni_epl_ch, cor_ele_epl_vc, crg_epl_vc, tel_epl_vc, id_rol_in, update_at)
VALUES
    ('Juan Carlos', 'García López', '71234567', 'juan.garcia@tiendamascotas.com', 'Asesor de Ventas Senior', '987654321', 1),
    ('María Fernanda', 'Rodríguez Vargas', '76543218', 'maria.rodriguez@tiendamascotas.com', 'Gerente de Compras', '987123456', 2),
    ('Luis Alberto', 'Martínez Soto', '65432178', 'luis.martinez@tiendamascotas.com', 'Jefe de Almacén', '987789123', 3),
    ('Ana Cecilia', 'Pérez Mendoza', '87654321', 'ana.perez@tiendamascotas.com', 'Supervisor de Facturación', '987456789', 4),
    ('Carlos Enrique', 'Torres Díaz', '54321678', 'carlos.torres@tiendamascotas.com', 'Director de RH', '987321654', 5),
    ('Sofía Alejandra', 'Gómez Ruiz', '43218765', 'sofia.gomez@tiendamascotas.com', 'Jefe de Sistemas', '987654987', 6),
    ('Pedro Antonio', 'Sanchez Vega', '32187654', 'pedro.sanchez@tiendamascotas.com', 'Asesor de Ventas', '987987654', 1),
    ('Federico José', 'Espinosa Guzmán', '78945612', 'f.espinosa@tiendamascotas.com', 'Subgerente de Compras', '987456789', 2),
    ('Jorge Luis', 'Díaz Herrera', '18765432', 'jorge.diaz@tiendamascotas.com', 'Supervisor de Almacén', '987123789', 3),
    ('Lucía Patricia', 'Vargas Rios', '87651234', 'lucia.vargas@tiendamascotas.com', 'Contador Senior', '987789456', 4),
    ('Miguel Ángel', 'Ramírez Cordova', '76512348', 'miguel.ramirez@tiendamascotas.com', 'Especialista en RH', '987456123', 5),
    ('Elena Beatriz', 'Silva Paredes', '65123487', 'elena.silva@tiendamascotas.com', 'Administrador de Sistemas', '987321987', 6),
    ('Ricardo José', 'Mendoza Palacios', '51234876', 'ricardo.mendoza@tiendamascotas.com', 'Asesor de Ventas', '987987321', 1),
    ('Carmen Rosa', 'Quispe Huaman', '12348765', 'carmen.quispe@tiendamascotas.com', 'Asistente de Compras', '987654456', 2),
    ('Oscar Fernando', 'Castro Rojas', '23487651', 'oscar.castro@tiendamascotas.com', 'Almacenero', '987123123', 3),
    ('Patricia Lorena', 'Salas Benavides', '34876512', 'patricia.salas@tiendamascotas.com', 'Asistente Contable', '987789789', 4),
    ('Javier Ernesto', 'Ruiz Medina', '48765123', 'javier.ruiz@tiendamascotas.com', 'Reclutador', '987456456', 5),
    ('Daniela Alejandra', 'Chávez Farfán', '87651239', 'daniela.chavez@tiendamascotas.com', 'Soporte Técnico', '987321321', 6),
    ('Jimena Alexandra', 'Beltrán Montes', '14725836', 'j.beltran@tiendamascotas.com', 'Contralor', '987147258', 4),
    ('Silvia Elena', 'Paredes Zavaleta', '65123948', 'silvia.paredes@tiendamascotas.com', 'Comprador Junior', '987654654', 2),
    ('Fernando Andrés', 'Rios Cabrera', '51239487', 'fernando.rios@tiendamascotas.com', 'Auxiliar de Almacén', '987123456', 3),
    ('Gabriela Nicole', 'Herrera Torres', '12394876', 'gabriela.herrera@tiendamascotas.com', 'Practicante Contable', '987789123', 4),
    ('José Manuel', 'Cordova Pacheco', '23948765', 'jose.cordova@tiendamascotas.com', 'Asistente de RH', '987456789', 5),
    ('Mariana Isabel', 'Benites Salazar', '39487652', 'mariana.benites@tiendamascotas.com', 'Desarrollador Web', '987321654', 6),
    ('Alberto Jesús', 'Palacios Navarro', '94876523', 'alberto.palacios@tiendamascotas.com', 'Asesor de Ventas', '987987321', 1),
    ('Rosa María', 'Huamaní Quispe', '48765239', 'rosa.huamani@tiendamascotas.com', 'Asistente de Compras', '987654123', 2),
    ('Gustavo Adolfo', 'Rojas Villegas', '87652394', 'gustavo.rojas@tiendamascotas.com', 'Almacenero', '987123789', 3),
    ('Claudia Vanessa', 'Benavides Cáceres', '76523948', 'claudia.benavides@tiendamascotas.com', 'Asistente Contable', '987789456', 4),
    ('Francisco Javier', 'Medina Bravo', '65239487', 'francisco.medina@tiendamascotas.com', 'Analista de Nóminas', '987456123', 5),
    ('Humberto Luis', 'Quiroga Salinas', '36914725', 'h.quiroga@tiendamascotas.com', 'Administrador de Sistemas Senior', '987258369', 6),
    ('Diego Armando', 'Montesinos Larrea', '23948769', 'diego.montes@tiendamascotas.com', 'Asesor de Ventas', '987987654', 1),
    ('Nancy Elizabeth', 'Zavaleta Ríos', '39487695', 'nancy.zavaleta@tiendamascotas.com', 'Comprador Junior', '987654321', 2),
    ('Hugo Alejandro', 'Cabrera Peña', '94876958', 'hugo.cabrera@tiendamascotas.com', 'Auxiliar de Almacén', '987123456', 3),
    ('Verónica Patricia', 'Torres Gil', '48769584', 'veronica.torres@tiendamascotas.com', 'Practicante Contable', '987789123', 4),
    ('Raúl Eduardo', 'Pacheco Flores', '87695847', 'raul.pacheco@tiendamascotas.com', 'Asistente de RH', '987456789', 5),
    ('Cecilia Margarita', 'Salazar Dávila', '76958473', 'cecilia.salazar@tiendamascotas.com', 'Analista de Datos', '987321654', 6),
    ('Arturo Miguel', 'Navarro Sifuentes', '69584736', 'arturo.navarro@tiendamascotas.com', 'Asesor de Ventas', '987987321', 1),
    ('Gladys Mercedes', 'Quispe Mendoza', '95847365', 'gladys.quispe@tiendamascotas.com', 'Asistente de Compras', '987654123', 2),
    ('Renzo Paolo', 'Villegas Castillo', '58473659', 'renzo.villegas@tiendamascotas.com', 'Almacenero', '987123789', 3),
    ('Fiorella Alessandra', 'Cáceres Romero', '84736594', 'fiorella.caceres@tiendamascotas.com', 'Asistente Contable', '987789456', 4),
    ('Mario Augusto', 'Bravo Salinas', '47365948', 'mario.bravo@tiendamascotas.com', 'Especialista en Capacitación', '987456123', 5),
    ('Liliana Beatriz', 'Espinoza Rivas', '73659483', 'liliana.espinoza@tiendamascotas.com', 'Soporte Técnico', '987321987', 6),
    ('Gabriela del Pilar', 'Suárez Velasco', '25814736', 'g.suarez@tiendamascotas.com', 'Gerente Comercial', '987369147', 1),
    ('Diana Carolina', 'Ríos Ponce', '65948375', 'diana.rios@tiendamascotas.com', 'Comprador Junior', '987654321', 2),
    ('Omar Andrés', 'Peña Valdivia', '59483756', 'omar.pena@tiendamascotas.com', 'Auxiliar de Almacén', '987123456', 3),
    ('Karla Susana', 'Gil Vargas', '94837564', 'karla.gil@tiendamascotas.com', 'Practicante Contable', '987789123', 4),
    ('Luis Fernando', 'Flores Gamarra', '48375649', 'luis.flores@tiendamascotas.com', 'Asistente de RH', '987456789', 5),
    ('Maritza Roxana', 'Dávila Cordero', '83756493', 'maritza.davila@tiendamascotas.com', 'Desarrollador Frontend', '987321654', 6),
    ('Jorge Alberto', 'Sifuentes Torre', '37564938', 'jorge.sifuentes@tiendamascotas.com', 'Asesor de Ventas', '987987321', 1),
    ('Rosa Angelica', 'Mendoza Huarcaya', '75649387', 'rosa.mendoza@tiendamascotas.com', 'Asistente de Compras', '987654123', 2),
    ('Julio César', 'Castillo Rojas', '56493875', 'julio.castillo@tiendamascotas.com', 'Almacenero', '987123789', 3),
    ('Susana Margarita', 'Romero Paredes', '64938756', 'susana.romero@tiendamascotas.com', 'Asistente Contable', '987789456', 4),
    ('Alonso Javier', 'Salinas Quiroz', '49387564', 'alonso.salinas@tiendamascotas.com', 'Analista de Bienestar', '987456123', 5),
    ('Gina Maribel', 'Rivas Pezo', '93875649', 'gina.rivas@tiendamascotas.com', 'Diseñador Gráfico', '987321987', 6),
    ('Félix Antonio', 'Delgado Moscoso', '38756493', 'felix.delgado@tiendamascotas.com', 'Asesor de Ventas', '987987654', 1),
    ('Rodrigo Arturo', 'Villanueva Prado', '74185296', 'r.villanueva@tiendamascotas.com', 'Jefe de Operaciones', '987963258', 3),
    ('Walter Renato', 'Valdivia Campos', '75649385', 'walter.valdivia@tiendamascotas.com', 'Auxiliar de Almacén', '987123456', 3),
    ('Natalia Estefanía', 'Vargas Morán', '56493857', 'natalia.vargas@tiendamascotas.com', 'Practicante Contable', '987789123', 4),
    ('Hernán Roberto', 'Gamarra Salas', '64938574', 'hernan.gamarra@tiendamascotas.com', 'Asistente de RH', '987456789', 5),
    ('Lidia Rosario', 'Cordero Vela', '49385746', 'lidia.cordero@tiendamascotas.com', 'Analista de Sistemas', '987321654', 6),
    ('Ernesto Francisco', 'Torre Velarde', '93857463', 'ernesto.torre@tiendamascotas.com', 'Asesor de Ventas', '987987321', 1),
    ('Yolanda Patricia', 'Huarcaya Zúñiga', '38574639', 'yolanda.huarcaya@tiendamascotas.com', 'Asistente de Compras', '987654123', 2),
    ('Ronald Eduardo', 'Rojas Peñaranda', '85746395', 'ronald.rojas@tiendamascotas.com', 'Almacenero', '987123789', 3),
    ('Sandra Luz', 'Paredes Bustamante', '57463958', 'sandra.paredes@tiendamascotas.com', 'Asistente Contable', '987789456', 4),
    ('Mauricio Javier', 'Quiroz Tapia', '74639584', 'mauricio.quiroz@tiendamascotas.com', 'Especialista en Desarrollo', '987456123', 5),
    ('Viviana Alejandra', 'Pezo Mendoza', '46395847', 'viviana.pezo@tiendamascotas.com', 'Soporte de TI', '987321987', 6),
    ('Pablo Emilio', 'Moscoso Ríos', '63958473', 'pablo.moscoso@tiendamascotas.com', 'Asesor de Ventas', '987987654', 1),
    ('Ruth Elizabeth', 'León García', '39584736', 'ruth.leon@tiendamascotas.com', 'Comprador Junior', '987654321', 2),
    ('Samuel David', 'Campos Vilchez', '95847368', 'samuel.campos@tiendamascotas.com', 'Auxiliar de Almacén', '987123456', 3),
    ('Jessica Milagros', 'Morán Soto', '58473689', 'jessica.moran@tiendamascotas.com', 'Practicante Contable', '987789123', 4),
    ('Víctor Hugo', 'Salas Paredes', '84736895', 'victor.salas@tiendamascotas.com', 'Asistente de RH', '987456789', 5),
    ('Valeria Estefanía', 'Del Carpio Ríos', '96325874', 'v.delcarpio@tiendamascotas.com', 'Directora Financiera', '987741852', 4),
    ('Ricardo Alfonso', 'Velarde Rojas', '73689547', 'ricardo.velarde@tiendamascotas.com', 'Asesor de Ventas', '987987321', 1),
    ('Carmen Rosa', 'Zúñiga Flores', '36895473', 'carmen.zuniga@tiendamascotas.com', 'Asistente de Compras', '987654123', 2),
    ('Oswaldo Javier', 'Peñaranda Torres', '68954736', 'oswaldo.penaranda@tiendamascotas.com', 'Almacenero', '987123789', 3),
    ('Claudia Rosario', 'Bustamante Ruiz', '89547369', 'claudia.bustamante@tiendamascotas.com', 'Asistente Contable', '987789456', 4),
    ('Felipe Andrés', 'Tapia Mendoza', '95473698', 'felipe.tapia@tiendamascotas.com', 'Analista de Compensaciones', '987456123', 5),
    ('Daniela Fernanda', 'Mendoza Salazar', '54736984', 'daniela.mendoza@tiendamascotas.com', 'Especialista en Redes', '987321987', 6),
    ('Héctor Manuel', 'Ríos Paredes', '47369854', 'hector.rios@tiendamascotas.com', 'Asesor de Ventas', '987987654', 1),
     ('Alonso Ricardo', 'Montenegro Bravo', '85236974', 'a.montenegro@tiendamascotas.com', 'Gerente General', '987852963', 2),
    ('Edwin Rolando', 'Vilchez Castro', '36985473', 'edwin.vilchez@tiendamascotas.com', 'Auxiliar de Almacén', '987123456', 3),
    ('Marisol Guadalupe', 'Soto Rivas', '69854736', 'marisol.soto@tiendamascotas.com', 'Practicante Contable', '987789123', 4),
    ('Joaquín Antonio', 'Paredes López', '98547368', 'joaquin.paredes@tiendamascotas.com', 'Asistente de RH', '987456789', 5),
    ('Esther María', 'Castillo Díaz', '85473689', 'esther.castillo@tiendamascotas.com', 'Analista de Calidad', '987321654', 6),
    ('Leonardo Fabián', 'Rojas Quispe', '54736895', 'leonardo.rojas@tiendamascotas.com', 'Asesor de Ventas', '987987321', 1),
    ('Martha Cecilia', 'Flores Salas', '47368957', 'martha.flores@tiendamascotas.com', 'Asistente de Compras', '987654123', 2),
    ('Ramiro Jesús', 'Torres Vela', '73689574', 'ramiro.torres@tiendamascotas.com', 'Almacenero', '987123789', 3),
    ('Leticia Ana', 'Ruiz Cordero', '36895746', 'leticia.ruiz@tiendamascotas.com', 'Asistente Contable', '987789456', 4),
        ('Camila Renata', 'Loyola Vergara', '45612378', 'c.loyola@tiendamascotas.com', 'Auditor Interno', '987123456', 5),
    ('Paola Vanessa', 'Salazar Moscoso', '89574639', 'paola.salazar@tiendamascotas.com', 'Administrador de Base de Datos', '987321987', 6),
    ('César Augusto', 'Paredes León', '95746398', 'cesar.paredes@tiendamascotas.com', 'Asesor de Ventas', '987987654', 1),
    ('Silvana Patricia', 'Huaman Campos', '57463985', 'silvana.huaman@tiendamascotas.com', 'Comprador Junior', '987654321', 2),
    ('Renato Alonso', 'Castro Morán', '74639857', 'renato.castro@tiendamascotas.com', 'Auxiliar de Almacén', '987123456', 3),
    ('Glenda Marisol', 'Rivas Soto', '46398574', 'glenda.rivas@tiendamascotas.com', 'Practicante Contable', '987789123', 4),
    ('Efraín José', 'López Paredes', '63985746', 'efrain.lopez@tiendamascotas.com', 'Asistente de RH', '987456789', 5),
    ('Rocío del Pilar', 'Díaz Castillo', '39857463', 'rocio.diaz@tiendamascotas.com', 'Especialista en Seguridad', '987321654', 6);

--INSERCION DE ORDEN

INSERT INTO Ventas.Orden (id_cli_in, fec_ped_ord_da, fec_env_ord_da, tip_pag_ord_vc, fec_pag_ord_da, id_epl_in, id_est_ord_in, update_at)
VALUES
-- Primer bloque de órdenes (solo empleados de ventas)
(11, '2023-08-15 11:11:11', '2023-08-17 15:45:00', 'Transferencia bancaria', '2023-08-15 11:15:00', 1, 5),
(46, '2024-11-09 09:09:09', NULL, 'Efectivo', '2024-11-09 09:10:00', 7, 3),
(13, '2022-05-01 12:00:00', '2022-05-03 14:15:00', 'Tarjeta de crédito', '2022-05-01 12:05:00', 13, 4),
(32, '2025-02-18 16:20:45', '2025-02-21 09:30:00', 'Transferencia bancaria', '2025-02-18 16:25:00', 25, 5),
(60, '2021-12-24 10:00:00', NULL, 'Efectivo', '2021-12-24 10:05:00', 31, 2),
(22, '2024-03-14 14:14:14', '2024-03-16 09:30:00', 'Tarjeta de débito', '2024-03-14 14:16:00', 37, 4),
(51, '2023-09-15 15:15:15', '2023-09-17 11:45:00', 'Transferencia bancaria', '2023-09-15 15:17:00', 43, 5),
(16, '2025-01-31 16:15:45', '2025-02-03 11:30:00', 'Tarjeta de crédito', '2025-01-31 16:18:00', 49, 4),
(38, '2025-03-03 03:03:03', NULL, 'Efectivo', '2025-03-03 03:05:00', 55, 1),
(52, '2023-08-07 07:07:07', '2023-08-09 09:45:00', 'Transferencia bancaria', '2023-08-07 07:10:00', 61, 5),
(40, '2024-06-05 15:15:15', NULL, 'Efectivo', '2024-06-05 15:20:00', 67, 3),
(3, '2025-01-01 00:01:00', '2025-01-04 14:00:00', 'Tarjeta de débito', '2025-01-01 00:03:00', 73, 4),
(14, '2023-07-18 16:20:45', '2023-07-20 14:45:00', 'Transferencia bancaria', '2023-07-18 16:25:00', 79, 5),
(47, '2024-03-14 14:14:14', NULL, 'Efectivo', '2024-03-14 14:15:00', 85, 2),
(9, '2023-12-11 11:11:11', '2023-12-13 15:30:00', 'Tarjeta de crédito', '2023-12-11 11:13:00', 91, 4),
(55, '2022-12-24 10:00:00', '2022-12-27 14:00:00', 'Transferencia bancaria', '2022-12-24 10:05:00', 1, 5),
(25, '2025-06-05 15:15:15', '2025-06-07 13:45:00', 'Tarjeta de débito', '2025-06-05 15:17:00', 7, 4),
(42, '2024-04-03 03:03:03', NULL, 'Efectivo', '2024-04-03 03:05:00', 13, 3),
(54, '2023-05-01 12:00:00', '2023-05-03 14:15:00', 'Transferencia bancaria', '2023-05-01 12:05:00', 25, 5),
(43, '2025-10-15 15:15:15', NULL, 'Efectivo', '2025-10-15 15:20:00', 31, 1),

(5, '2020-08-12 09:23:45', '2020-08-15 14:30:00', 'Tarjeta de crédito', '2020-08-12 09:25:00', 37, 4),
(12, '2019-11-30 15:45:22', '2019-12-02 10:15:00', 'Transferencia bancaria', '2019-11-30 16:30:00', 43, 4),

(28, '2024-07-18 11:12:33', NULL, 'Efectivo', '2024-07-18 11:15:00', 49, 2),
(33, '2023-04-22 16:20:18', '2023-04-25 09:45:00', 'Tarjeta de débito', '2023-04-22 16:22:00', 55, 5),
(17, '2025-10-05 14:33:07', '2025-10-07 11:20:00', 'Transferencia bancaria', '2025-10-05 14:35:00', 61, 5),
(19, '2024-12-24 10:05:41', '2024-12-27 15:00:00', 'Efectivo', '2024-12-24 10:10:00', 67, 4),
(60, '2023-12-15 11:30:00', '2023-12-17 14:45:00', 'Efectivo', '2023-12-15 11:35:00', 73, 5),
(51, '2025-04-08 10:20:33', '2025-04-10 09:30:00', 'Transferencia bancaria', '2025-04-08 10:25:00', 79, 4),
(38, '2024-11-30 16:15:45', '2024-12-03 11:00:00', 'Efectivo', '2024-11-30 16:20:00', 85, 5),
(22, '2022-08-22 14:45:22', NULL, 'Tarjeta de crédito', '2022-08-22 14:48:00', 91, 3),
(16, '2023-10-01 09:10:12', NULL, 'Tarjeta de débito', NULL, 1, 2),
(52, '2023-06-05 15:55:55', '2023-06-07 13:15:00', 'Transferencia bancaria', '2023-06-05 16:00:00', 7, 4),
(40, '2025-11-11 11:11:11', '2025-11-13 15:30:00', 'Efectivo', '2025-11-11 11:15:00', 13, 5),
(3, '2024-03-28 13:25:33', '2024-03-30 10:45:00', 'Tarjeta de crédito', '2024-03-28 13:28:00', 25, 4),
(47, '2022-08-15 08:30:00', '2022-08-18 09:15:00', 'Efectivo', '2022-08-15 08:35:00', 31, 5),
(14, '2025-05-20 16:40:19', NULL, 'Transferencia bancaria', '2025-05-20 16:45:00', 37, 3),
(9, '2023-09-08 08:08:08', '2023-09-10 10:30:00', 'Tarjeta de débito', '2023-09-08 08:10:00', 43, 4),
(55, '2024-12-24 10:00:00', '2024-12-27 14:00:00', 'Transferencia bancaria', '2024-12-24 10:05:00', 49, 5),
(42, '2025-07-18 14:18:36', NULL, 'Efectivo', '2025-07-18 14:20:00', 55, 1),
(25, '2023-06-15 12:15:33', '2023-06-17 11:45:00', 'Tarjeta de crédito', '2023-06-15 12:18:00', 61, 4),
(54, '2025-01-01 00:01:00', '2025-01-04 09:30:00', 'Transferencia bancaria', '2025-01-01 00:05:00', 67, 5),
(7, '2024-04-03 03:03:03', '2024-04-05 10:15:00', 'Tarjeta de débito', '2024-04-03 03:05:00', 73, 5),
(43, '2023-11-10 10:10:10', NULL, 'Efectivo', '2023-11-10 10:15:00', 79, 2),
(12, '2025-10-15 16:45:22', '2025-10-18 14:30:00', 'Transferencia bancaria', '2025-10-15 16:50:00', 85, 4),
(28, '2022-03-14 14:20:45', NULL, 'Efectivo', '2022-03-14 14:25:00', 91, 3),
(33, '2024-05-01 09:15:33', '2024-05-03 11:00:00', 'Tarjeta de crédito', '2024-05-01 09:18:00', 1, 5),
(17, '2023-08-04 11:11:11', '2023-08-06 13:45:00', 'Transferencia bancaria', '2023-08-04 11:15:00', 7, 4),
(23, '2025-12-11 11:11:11', '2025-12-14 09:15:00', 'Tarjeta de débito', '2025-12-11 11:13:00', 13, 5),
(19, '2024-09-20 15:30:00', NULL, 'Efectivo', '2024-09-20 15:35:00', 25, 2),
(2, '2023-06-25 14:25:33', '2023-06-27 10:30:00', 'Transferencia bancaria', '2023-06-25 14:30:00', 31, 4),
(27, '2025-12-31 23:59:59', '2026-01-03 14:00:00', 'Tarjeta de crédito', '2025-12-31 23:59:59', 37, 5),
(36, '2024-04-03 03:03:03', '2024-04-05 11:15:00', 'Transferencia bancaria', '2024-04-03 03:05:00', 43, 4),
(15, '2023-02-15 10:15:45', NULL, 'Efectivo', '2023-02-15 10:20:00', 49, 3),
(44, '2025-10-09 09:09:09', NULL, 'Efectivo', '2025-10-09 09:10:00', 55, 1),
(7, '2024-03-14 14:14:14', '2024-03-16 09:30:00', 'Tarjeta de débito', '2024-03-14 14:16:00', 61, 5),
(20, '2023-07-18 16:20:45', '2023-07-20 14:45:00', 'Transferencia bancaria', '2023-07-18 16:25:00', 67, 4),
(48, '2023-05-04 04:04:04', '2023-05-07 10:15:00', 'Tarjeta de crédito', '2023-05-04 04:05:00', 73, 5),
(1, '2025-12-25 09:00:00', '2025-12-28 11:30:00', 'Transferencia bancaria', '2025-12-25 09:05:00', 79, 4),
(39, '2024-08-07 07:07:07', NULL, 'Efectivo', '2024-08-07 07:10:00', 85, 3),
(24, '2023-11-10 10:10:10', NULL, 'Efectivo', '2023-11-10 10:15:00', 91, 2),
(37, '2023-06-05 15:15:15', '2023-06-09 09:45:00', 'Tarjeta de débito', '2023-06-05 15:17:00', 1, 5),
(53, '2025-01-01 00:01:00', '2025-01-03 14:30:00', 'Transferencia bancaria', '2025-01-01 00:05:00', 7, 4),
(6, '2024-09-15 12:30:45', NULL, 'Efectivo', '2024-09-15 12:35:00', 13, 3),
(26, '2025-04-03 03:03:03', NULL, 'Efectivo', '2025-04-03 03:05:00', 25, 3),
(18, '2023-12-11 11:11:11', '2023-12-14 16:45:00', 'Tarjeta de crédito', '2023-12-11 11:13:00', 31, 5),
(30, '2024-03-28 14:45:22', '2024-03-30 10:15:00', 'Transferencia bancaria', '2024-03-28 14:50:00', 37, 4),
(45, '2025-06-15 15:15:15', NULL, 'Efectivo', '2025-06-15 15:20:00', 43, 1),
(57, '2023-05-22 10:30:33', '2023-05-24 14:30:00', 'Tarjeta de débito', '2023-05-22 10:32:00', 49, 5),
(10, '2025-11-10 10:10:10', '2025-11-12 11:45:00', 'Transferencia bancaria', '2025-11-10 10:15:00', 55, 4),
(49, '2023-08-07 07:07:07', '2023-08-09 09:30:00', 'Tarjeta de crédito', '2023-08-07 07:09:00', 61, 5),
(4, '2024-12-12 12:12:12', '2024-12-14 15:45:00', 'Transferencia bancaria', '2024-12-12 12:15:00', 67, 4),
(34, '2023-06-05 15:15:15', '2023-06-08 10:15:00', 'Tarjeta de débito', '2023-06-05 15:17:00', 73, 5),
(21, '2025-01-01 00:01:00', NULL, 'Efectivo', '2025-01-01 00:05:00', 79, 2),
(58, '2024-03-29 10:30:45', '2024-03-31 14:30:00', 'Transferencia bancaria', '2024-03-29 10:35:00', 85, 4),
(46, '2023-10-09 09:09:09', '2023-10-11 11:45:00', 'Tarjeta de crédito', '2023-10-09 09:11:00', 91, 5),
(11, '2022-12-11 11:11:11', NULL, 'Efectivo', '2022-12-11 11:15:00', 1, 3),
(13, '2025-05-01 12:00:00', '2025-05-04 09:15:00', 'Transferencia bancaria', '2025-05-01 12:05:00', 7, 4),
(32, '2024-07-18 16:20:45', NULL, 'Efectivo', '2024-07-18 16:25:00', 13, 1),
(51, '2023-09-15 15:15:15', NULL, 'Efectivo', '2023-09-15 15:20:00', 25, 3),
(60, '2024-12-24 10:00:00', '2024-12-27 14:00:00', 'Tarjeta de débito', '2024-12-24 10:05:00', 31, 5),
(22, '2025-03-14 14:14:14', '2025-03-16 09:30:00', 'Transferencia bancaria', '2025-03-14 14:16:00', 37, 4),
(38, '2024-04-03 03:03:03', '2024-04-05 10:45:00', 'Tarjeta de crédito', '2024-04-03 03:05:00', 43, 5),
(16, '2023-11-30 16:15:45', '2023-12-03 11:30:00', 'Transferencia bancaria', '2023-11-30 16:20:00', 49, 4),
(52, '2022-08-07 07:07:07', NULL, 'Efectivo', '2022-08-07 07:10:00', 55, 2),
(40, '2024-06-05 15:15:15', '2024-06-07 13:45:00', 'Tarjeta de débito', '2024-06-05 15:17:00', 61, 5),
(3, '2025-01-01 00:01:00', '2025-01-03 14:15:00', 'Transferencia bancaria', '2025-01-01 00:05:00', 67, 4),
(47, '2024-03-14 14:14:14', '2024-03-16 09:30:00', 'Tarjeta de crédito', '2024-03-14 14:16:00', 73, 5),
(14, '2023-07-18 16:20:45', NULL, 'Efectivo', '2023-07-18 16:25:00', 79, 3),
(9, '2025-12-11 11:11:11', '2025-12-13 15:45:00', 'Transferencia bancaria', '2025-12-11 11:15:00', 85, 4),
(55, '2024-12-24 10:00:00', NULL, 'Efectivo', '2024-12-24 10:05:00', 91, 1),
(42, '2023-04-03 03:03:03', '2023-04-05 10:15:00', 'Tarjeta de débito', '2023-04-03 03:05:00', 1, 5),
(25, '2025-08-07 07:07:07', '2025-08-10 09:30:00', 'Transferencia bancaria', '2025-08-07 07:10:00', 7, 4),
(54, '2024-05-01 12:00:00', NULL, 'Efectivo', '2024-05-01 12:05:00', 13, 3),
(43, '2023-10-15 15:15:15', '2023-10-17 11:45:00', 'Tarjeta de crédito', '2023-10-15 15:17:00', 25, 5),
(7, '2025-03-14 14:14:14', '2025-03-16 09:30:00', 'Transferencia bancaria', '2025-03-14 14:16:00', 31, 4),
(28, '2023-06-05 15:15:15', '2023-06-08 10:15:00', 'Tarjeta de débito', '2023-06-05 15:17:00', 37, 5),
(12, '2025-11-10 10:10:10', NULL, 'Efectivo', '2025-11-10 10:15:00', 43, 2),
(33, '2024-12-11 11:11:11', '2024-12-14 16:45:00', 'Transferencia bancaria', '2024-12-11 11:15:00', 49, 4),
(17, '2023-07-04 11:11:11', NULL, 'Efectivo', '2023-07-04 11:15:00', 55, 3),
(2, '2025-05-25 14:25:33', NULL, 'Efectivo', '2025-05-25 14:30:00', 61, 1),
(36, '2023-03-03 03:03:03', NULL, 'Efectivo', '2023-03-03 03:05:00', 67, 3),
(19, '2024-08-20 15:30:00', '2024-08-22 14:45:00', 'Tarjeta de crédito', '2024-08-20 15:32:00', 73, 5),
(23, '2023-11-11 11:11:11', '2023-11-13 15:30:00', 'Transferencia bancaria', '2023-11-11 11:15:00', 79, 4),
(15, '2024-01-15 10:15:45', '2024-01-17 09:30:00', 'Tarjeta de débito', '2024-01-15 10:17:00', 85, 5),
(27, '2025-12-31 23:59:59', '2026-01-04 14:00:00', 'Transferencia bancaria', '2025-12-31 23:59:59', 91, 4),
(44, '2023-09-09 09:09:09', '2023-09-11 11:45:00', 'Tarjeta de crédito', '2023-09-09 09:11:00', 1, 5),
(20, '2024-06-18 16:20:45', NULL, 'Efectivo', '2024-06-18 16:25:00', 7, 2),
(7, '2025-02-14 14:14:14', '2025-02-16 09:30:00', 'Transferencia bancaria', '2025-02-14 14:16:00', 13, 4),
(39, '2023-07-07 07:07:07', '2023-07-09 09:45:00', 'Tarjeta de débito', '2023-07-07 07:09:00', 25, 5),
(48, '2024-04-04 04:04:04', '2024-04-06 10:15:00', 'Transferencia bancaria', '2024-04-04 04:05:00', 31, 4),
(1, '2023-12-25 09:00:00', NULL, 'Efectivo', '2023-12-25 09:05:00', 37, 3),
(24, '2025-10-10 10:10:10', '2025-10-12 14:30:00', 'Tarjeta de crédito', '2025-10-10 10:12:00', 43, 5),
(37, '2024-05-05 15:15:15', '2024-05-09 09:45:00', 'Transferencia bancaria', '2024-05-05 15:17:00', 49, 4),
(53, '2025-01-01 00:01:00', NULL, 'Efectivo', '2025-01-01 00:05:00', 55, 1),
(6, '2023-08-15 12:30:45', '2023-08-17 11:45:00', 'Tarjeta de débito', '2023-08-15 12:32:00', 61, 5),
(18, '2024-11-11 11:11:11', '2024-11-14 16:45:00', 'Transferencia bancaria', '2024-11-11 11:15:00', 67, 4),
(45, '2025-05-15 15:15:15', '2025-05-17 13:45:00', 'Tarjeta de crédito', '2025-05-15 15:17:00', 73, 5),
(30, '2023-02-28 14:45:22', NULL, 'Efectivo', '2023-02-28 14:50:00', 79, 3),
(57, '2024-04-22 10:30:33', '2024-04-24 14:30:00', 'Transferencia bancaria', '2024-04-22 10:35:00', 85, 4),
(10, '2022-10-10 10:10:10', NULL, 'Efectivo', '2022-10-10 10:15:00', 91, 2),
(26, '2025-03-03 03:03:03', '2025-03-05 10:15:00', 'Tarjeta de débito', '2025-03-03 03:05:00', 1, 5),
(49, '2023-07-07 07:07:07', '2023-07-09 09:30:00', 'Transferencia bancaria', '2023-07-07 07:10:00', 7, 4),
(4, '2024-12-12 12:12:12', NULL, 'Efectivo', '2024-12-12 12:15:00', 13, 3),
(58, '2025-02-28 10:30:45', NULL, 'Efectivo', '2025-02-28 10:35:00', 25, 1),
(21, '2023-01-01 00:01:00', '2023-01-03 14:15:00', 'Tarjeta de crédito', '2023-01-01 00:03:00', 31, 5),
(34, '2024-05-05 15:15:15', '2024-05-08 10:15:00', 'Transferencia bancaria', '2024-05-05 15:17:00', 37, 4);

--INSERCION DETALLE DE ORDEN

INSERT INTO Ventas.Detalle_de_Orden (id_ord_in,id_det_in,id_pro_in,pre_ord_dc,can_ord_in,des_ord_dc, update_at)
VALUES
-- Orden 1
(1, 1, 187, 22.50, 3, 0.00),
(1, 2, 106, 150.75, 5, 0.00),

-- Orden 2
(2, 1, 199, 42.90, 5, 0.15),
(2, 2, 6, 110.25, 2, 0.15),
(2, 3, 127, 120.50, 4, 0.15),

-- Orden 3
(3, 1, 137, 65.25, 4, 0.00),

-- Orden 4
(4, 1, 80, 22.50, 5, 0.00),
(4, 2, 190, 45.25, 2, 0.00),

-- Orden 5
(5, 1, 3, 45.75, 5, 0.20),
(5, 2, 166, 85.50, 2, 0.20),
(5, 3, 193, 85.75, 5, 0.20),

-- Orden 6
(6, 1, 178, 65.75, 2, 0.10),

-- Orden 7
(7, 1, 23, 210.75, 5, 0.25),
(7, 2, 130, 45.25, 2, 0.25),

-- Orden 8
(8, 1, 94, 95.50, 4, 0.00),
(8, 2, 82, 45.25, 1, 0.00),
(8, 3, 174, 28.90, 4, 0.00),

-- Orden 9
(9, 1, 139, 120.00, 3, 0.15),

-- Orden 10
(10, 1, 28, 65.75, 5, 0.10),
(10, 2, 131, 55.75, 3, 0.10),

-- Orden 11
(11, 1, 167, 65.25, 4, 0.20),
(11, 2, 70, 120.00, 1, 0.20),
(11, 3, 21, 180.90, 3, 0.20),

-- Orden 12
(12, 1, 121, 22.90, 4, 0.00),

-- Orden 13
(13, 1, 90, 22.50, 5, 0.00),
(13, 2, 131, 55.75, 1, 0.00),

-- Orden 14
(14, 1, 148, 85.25, 2, 0.15),
(14, 2, 124, 25.50, 5, 0.15),
(14, 3, 174, 28.90, 5, 0.15),

-- Orden 15
(15, 1, 40, 45.90, 5, 0.10),

-- Orden 16
(16, 1, 139, 120.00, 3, 0.20),
(16, 2, 57, 280.00, 2, 0.20),

-- Orden 17
(17, 1, 79, 65.90, 3, 0.15),
(17, 2, 196, 55.75, 5, 0.15),
(17, 3, 27, 120.50, 1, 0.15),

-- Orden 18
(18, 1, 103, 65.90, 5, 0.00),

-- Orden 19
(19, 1, 135, 22.50, 2, 0.10),
(19, 2, 78, 85.25, 5, 0.10),

-- Orden 20
(20, 1, 78, 85.25, 3, 0.15),
(20, 2, 2, 25.90, 3, 0.15),
(20, 3, 68, 55.25, 3, 0.15),

-- Orden 21
(21, 1, 107, 280.00, 4, 0.20),

-- Orden 22
(22, 1, 53, 65.25, 3, 0.10),
(22, 2, 38, 120.00, 4, 0.10),

-- Orden 23
(23, 1, 93, 45.25, 4, 0.15),
(23, 2, 51, 85.50, 5, 0.15),
(23, 3, 4, 135.80, 5, 0.15),

-- Orden 24
(24, 1, 193, 85.75, 5, 0.00),

-- Orden 25
(25, 1, 186, 28.90, 3, 0.10),
(25, 2, 162, 210.50, 3, 0.10),

-- Orden 26
(26, 1, 134, 45.25, 1, 0.15),
(26, 2, 163, 175.75, 1, 0.15),
(26, 3, 168, 95.75, 5, 0.15),

-- Orden 27
(27, 1, 121, 22.90, 5, 0.10),

-- Orden 28
(28, 1, 33, 65.00, 2, 0.20),
(28, 2, 66, 85.50, 4, 0.20),

-- Orden 29
(29, 1, 68, 55.25, 1, 0.15),
(29, 2, 167, 65.25, 4, 0.15),
(29, 3, 163, 175.75, 5, 0.15),

-- Orden 30
(30, 1, 50, 28.90, 2, 0.10),

-- Orden 31
(31, 1, 51, 85.50, 1, 0.00),
(31, 2, 105, 32.50, 4, 0.00),

-- Orden 32
(32, 1, 17, 22.90, 1, 0.15),
(32, 2, 39, 95.50, 2, 0.15),
(32, 3, 146, 120.50, 5, 0.15),

-- Orden 33
(33, 1, 90, 22.50, 2, 0.10),

-- Orden 34
(34, 1, 93, 45.25, 3, 0.00),
(34, 2, 173, 55.75, 2, 0.00),

-- Orden 35
(35, 1, 74, 45.90, 5, 0.20),
(35, 2, 196, 55.75, 2, 0.20),
(35, 3, 96, 110.25, 2, 0.20),

-- Orden 36
(36, 1, 34, 75.50, 5, 0.00),

-- Orden 37
(37, 1, 30, 175.00, 1, 0.15),
(37, 2, 111, 180.00, 1, 0.15),

-- Orden 38
(38, 1, 7, 18.50, 2, 0.10),
(38, 2, 134, 45.25, 3, 0.10),
(38, 3, 114, 210.00, 3, 0.10),

-- Orden 39
(39, 1, 142, 180.50, 3, 0.00),

-- Orden 40
(40, 1, 23, 210.75, 3, 0.15),
(40, 2, 192, 65.25, 3, 0.15),

-- Orden 41
(41, 1, 96, 110.25, 2, 0.20),
(41, 2, 185, 32.50, 1, 0.20),
(41, 3, 113, 170.75, 3, 0.20),

-- Orden 42
(42, 1, 109, 65.25, 2, 0.00),

-- Orden 43
(43, 1, 122, 18.50, 5, 0.10),
(43, 2, 182, 55.75, 4, 0.10),

-- Orden 44
(44, 1, 18, 150.75, 3, 0.15),
(44, 2, 31, 55.90, 5, 0.15),
(44, 3, 1, 120.50, 2, 0.15),

-- Orden 45
(45, 1, 67, 65.75, 2, 0.10),

-- Orden 46
(46, 1, 14, 42.75, 3, 0.00),
(46, 2, 83, 65.75, 1, 0.00),

-- Orden 47
(47, 1, 124, 25.50, 5, 0.15),
(47, 2, 193, 85.75, 2, 0.15),
(47, 3, 104, 75.50, 5, 0.15),

-- Orden 48
(48, 1, 41, 220.00, 3, 0.00),

-- Orden 49
(49, 1, 59, 45.75, 1, 0.10),
(49, 2, 31, 55.90, 3, 0.10),

-- Orden 50
(50, 1, 144, 95.50, 5, 0.15),
(50, 2, 125, 28.90, 5, 0.15),
(50, 3, 67, 65.75, 2, 0.15),
-- Orden 51
(51, 1, 95, 55.90, 4, 0.00),  -- Cambiado a 0.00 como solicitado

-- Orden 52
(52, 1, 182, 55.75, 5, 0.00),  -- Cambiado a 0.00
(52, 2, 21, 180.90, 4, 0.00),  -- Cambiado a 0.00

-- Orden 53
(53, 1, 17, 22.90, 1, 0.00),
(53, 2, 69, 75.90, 3, 0.00),
(53, 3, 61, 450.00, 5, 0.00),

-- Orden 54
(54, 1, 77, 95.75, 2, 0.15),

-- Orden 55
(55, 1, 93, 45.25, 2, 0.00),  -- Cambiado a 0.00
(55, 2, 118, 195.00, 1, 0.00),  -- Cambiado a 0.00

-- Orden 56
(56, 1, 171, 32.50, 2, 0.10),
(56, 2, 200, 32.50, 3, 0.10),
(56, 3, 198, 65.90, 3, 0.10),

-- Orden 57
(57, 1, 46, 65.90, 3, 0.00),

-- Orden 58
(58, 1, 78, 85.25, 4, 0.00),  -- Cambiado a 0.00
(58, 2, 42, 180.50, 5, 0.00),  -- Cambiado a 0.00

-- Orden 59
(59, 1, 197, 45.25, 5, 0.20),
(59, 2, 47, 185.75, 5, 0.20),
(59, 3, 177, 45.25, 2, 0.20),

-- Orden 60
(60, 1, 150, 65.90, 5, 0.00),  -- Cambiado a 0.00

-- Orden 61
(61, 1, 5, 180.00, 5, 0.00),
(61, 2, 118, 195.00, 2, 0.00),

-- Orden 62
(62, 1, 123, 20.75, 1, 0.00),
(62, 2, 92, 220.00, 2, 0.00),
(62, 3, 91, 140.50, 4, 0.00),

-- Orden 63
(63, 1, 160, 195.25, 3, 0.15),

-- Orden 64
(64, 1, 11, 35.90, 1, 0.10),
(64, 2, 89, 55.75, 1, 0.10),

-- Orden 65
(65, 1, 118, 195.00, 3, 0.20),
(65, 2, 156, 280.00, 4, 0.20),
(65, 3, 186, 28.90, 2, 0.20),

-- Orden 66
(66, 1, 103, 65.90, 1, 0.00),  -- Cambiado a 0.00

-- Orden 67
(67, 1, 67, 65.75, 5, 0.15),
(67, 2, 138, 85.75, 4, 0.15),

-- Orden 68
(68, 1, 96, 110.25, 5, 0.10),
(68, 2, 74, 45.90, 1, 0.10),
(68, 3, 22, 250.00, 1, 0.10),

-- Orden 69
(69, 1, 67, 65.75, 3, 0.00),

-- Orden 70
(70, 1, 47, 185.75, 4, 0.00),  -- Cambiado a 0.00
(70, 2, 112, 160.50, 2, 0.00),  -- Cambiado a 0.00

-- Orden 71
(71, 1, 108, 95.50, 5, 0.00),
(71, 2, 111, 180.00, 2, 0.00),
(71, 3, 63, 95.75, 2, 0.00),

-- Orden 72
(72, 1, 106, 150.75, 2, 0.00),

-- Orden 73
(73, 1, 124, 25.50, 2, 0.10),
(73, 2, 174, 28.90, 3, 0.10),

-- Orden 74
(74, 1, 108, 95.50, 5, 0.00),  -- Cambiado a 0.00
(74, 2, 155, 75.50, 2, 0.00),  -- Cambiado a 0.00
(74, 3, 113, 170.75, 3, 0.00),  -- Cambiado a 0.00

-- Orden 75
(75, 1, 38, 120.00, 4, 0.15),

-- Orden 76
(76, 1, 40, 45.90, 3, 0.00),
(76, 2, 100, 85.25, 2, 0.00),

-- Orden 77
(77, 1, 189, 65.25, 4, 0.00),
(77, 2, 191, 75.50, 3, 0.00),
(77, 3, 5, 180.00, 1, 0.00),

-- Orden 78
(78, 1, 156, 280.00, 2, 0.00),

-- Orden 79
(79, 1, 192, 65.25, 2, 0.10),
(79, 2, 168, 95.75, 1, 0.10),

-- Orden 80
(80, 1, 67, 65.75, 4, 0.15),
(80, 2, 138, 85.75, 4, 0.15),
(80, 3, 150, 65.90, 3, 0.15),

-- Orden 81
(81, 1, 15, 28.30, 4, 0.00),  -- Cambiado a 0.00

-- Orden 82
(82, 1, 72, 65.25, 1, 0.20),
(82, 2, 22, 250.00, 1, 0.20),

-- Orden 83
(83, 1, 136, 95.50, 1, 0.00),
(83, 2, 68, 55.25, 5, 0.00),
(83, 3, 106, 150.75, 2, 0.00),

-- Orden 84
(84, 1, 114, 210.00, 2, 0.10),

-- Orden 85
(85, 1, 20, 18.75, 5, 0.15),
(85, 2, 173, 55.75, 2, 0.15),

-- Orden 86
(86, 1, 152, 55.75, 2, 0.00),
(86, 2, 103, 65.90, 1, 0.00),
(86, 3, 99, 95.50, 2, 0.00),

-- Orden 87
(87, 1, 47, 185.75, 1, 0.20),

-- Orden 88
(88, 1, 4, 135.80, 3, 0.00),
(88, 2, 69, 75.90, 1, 0.00),

-- Orden 89
(89, 1, 32, 45.25, 2, 0.15),
(89, 2, 96, 110.25, 4, 0.15),
(89, 3, 154, 65.90, 1, 0.15),

-- Orden 90
(90, 1, 110, 55.90, 2, 0.00),  -- Cambiado a 0.00

-- Orden 91
(91, 1, 28, 65.75, 4, 0.00),
(91, 2, 98, 28.90, 5, 0.00),

-- Orden 92
(92, 1, 7, 18.50, 1, 0.10),
(92, 2, 197, 45.25, 1, 0.10),
(92, 3, 92, 220.00, 3, 0.10),

-- Orden 93
(93, 1, 165, 195.25, 1, 0.20),

-- Orden 94
(94, 1, 61, 450.00, 4, 0.15),
(94, 2, 4, 135.80, 5, 0.15),

-- Orden 95
(95, 1, 5, 180.00, 4, 0.00),
(95, 2, 32, 45.25, 3, 0.00),
(95, 3, 170, 55.25, 2, 0.00),

-- Orden 96
(96, 1, 104, 75.50, 2, 0.10),

-- Orden 97
(97, 1, 194, 55.90, 1, 0.15),
(97, 2, 162, 210.50, 1, 0.15),

-- Orden 98
(98, 1, 27, 120.50, 1, 0.00),
(98, 2, 9, 95.60, 5, 0.00),
(98, 3, 65, 42.90, 1, 0.00),

-- Orden 99
(99, 1, 55, 55.75, 4, 0.00),  -- Cambiado a 0.00

-- Orden 100
(100, 1, 149, 150.00, 4, 0.20),
(100, 2, 111, 180.00, 5, 0.20),
-- Orden 101
(101, 1, 155, 75.50, 5, 0.00),
(101, 2, 126, 110.25, 4, 0.00),
(101, 3, 16, 320.00, 3, 0.00),

-- Orden 102
(102, 1, 66, 85.50, 5, 0.15),

-- Orden 103
(103, 1, 35, 32.90, 1, 0.00),
(103, 2, 104, 75.50, 1, 0.00),

-- Orden 104
(104, 1, 31, 55.90, 1, 0.00),
(104, 2, 113, 170.75, 1, 0.00),
(104, 3, 172, 45.25, 3, 0.00),

-- Orden 105
(105, 1, 99, 95.50, 5, 0.10),

-- Orden 106
(106, 1, 73, 85.75, 1, 0.20),
(106, 2, 85, 120.00, 4, 0.20),

-- Orden 107
(107, 1, 114, 210.00, 5, 0.15),
(107, 2, 44, 420.00, 2, 0.15),
(107, 3, 96, 110.25, 4, 0.15),

-- Orden 108
(108, 1, 86, 45.25, 5, 0.00),

-- Orden 109
(109, 1, 31, 55.90, 3, 0.10),
(109, 2, 91, 140.50, 1, 0.10),

-- Orden 110
(110, 1, 181, 45.25, 2, 0.00),
(110, 2, 3, 45.75, 1, 0.00),
(110, 3, 8, 32.90, 3, 0.00),

-- Orden 111
(111, 1, 152, 55.75, 4, 0.00),

-- Orden 112
(112, 1, 75, 55.25, 5, 0.15),
(112, 2, 58, 32.50, 2, 0.15),

-- Orden 113
(113, 1, 80, 22.50, 3, 0.00),
(113, 2, 129, 150.00, 1, 0.00),
(113, 3, 198, 65.90, 1, 0.00),

-- Orden 114
(114, 1, 126, 110.25, 3, 0.00),

-- Orden 115
(115, 1, 90, 22.50, 4, 0.10),
(115, 2, 76, 120.50, 5, 0.10),

-- Orden 116
(116, 1, 50, 28.90, 2, 0.15),

-- Orden 117
(117, 1, 20, 18.75, 2, 0.00),

-- Orden 118
(118, 1, 45, 195.25, 4, 0.20),
(118, 2, 150, 65.90, 1, 0.20),

-- Orden 119
(119, 1, 134, 45.25, 2, 0.15),
(119, 2, 26, 85.90, 3, 0.15),
(119, 3, 110, 55.90, 5, 0.15),

-- Orden 120
(120, 1, 184, 120.00, 3, 0.00),

-- Orden 121
(121, 1, 179, 75.50, 1, 0.10),
(121, 2, 77, 95.75, 3, 0.10),

-- Orden 122
(122, 1, 75, 55.25, 4, 0.00),
(122, 2, 13, 75.50, 3, 0.00),
(122, 3, 159, 150.00, 4, 0.00),

-- Orden 123
(123, 1, 144, 95.50, 3, 0.00),

-- Orden 124
(124, 1, 106, 150.75, 3, 0.15),
(124, 2, 124, 25.50, 1, 0.15),

-- Orden 125
(125, 1, 118, 195.00, 5, 0.20),
(125, 2, 128, 135.75, 3, 0.20);


--INSERCION DE FACTURAS

INSERT INTO Facturacion.Factura (id_ord_in, fec_fac_da, igv_fac_dc, env_fac_dc, update_at) VALUES
(15, '2023-12-11 11:20:00', 18.00, NULL),
(72, '2023-06-05 15:25:00', NULL, 12.50),
(3, '2022-05-01 12:15:00', 18.00, 10.00),
(89, '2025-12-11 11:25:00', NULL, NULL),
(42, '2024-04-03 03:15:00', 18.00, 8.50),
(27, '2023-12-15 11:45:00', 18.00, 12.00),
(56, '2023-07-18 16:35:00', NULL, 10.50),
(98, '2024-12-11 11:25:00', 18.00, 18.00),
(33, '2025-11-11 11:25:00', 18.00, NULL),
(105, '2025-12-31 23:59:59', NULL, 15.00),
(8, '2025-01-31 16:28:00', 18.00, 12.00),
(61, '2023-06-05 15:27:00', 18.00, NULL),
(117, '2025-06-15 15:27:00', NULL, 15.00),
(22, '2019-11-30 16:40:00', 18.00, 12.50),
(47, '2023-08-04 11:25:00', 18.00, NULL),
(92, '2025-08-07 07:20:00', NULL, NULL),
(34, '2024-03-28 13:38:00', 18.00, 0.00),
(79, '2023-09-15 15:30:00', NULL, NULL),
(16, '2022-12-24 10:15:00', 18.00, 15.00),
(5, '2021-12-24 10:15:00', NULL, 10.00),
(38, '2024-04-03 03:15:00', 18.00, NULL),
(67, '2025-06-15 15:30:00', NULL, NULL),
(102, '2024-08-20 15:42:00', 18.00, 12.00),
(50, '2023-06-25 14:40:00', NULL, 8.00),
(83, '2023-11-30 16:30:00', 18.00, NULL),
(94, '2023-10-15 15:27:00', 18.00, 15.00),
(25, '2025-10-05 14:45:00', NULL, NULL),
(110, '2024-04-04 04:15:00', 18.00, 10.00),
(68, '2023-05-22 10:42:00', NULL, 12.50),
(119, '2024-04-22 10:45:00', 18.00, NULL),
(40, '2023-06-15 12:28:00', NULL, NULL),
(12, '2025-01-01 00:03:00', 18.00, 8.00),
(95, '2025-03-14 14:26:00', NULL, 8.00),
(77, '2025-05-01 12:15:00', 18.00, NULL),
(29, '2024-11-30 16:30:00', NULL, 15.00),
(65, '2023-12-11 11:23:00', 18.00, NULL),
(106, '2023-09-09 09:21:00', NULL, 10.00),
(51, '2025-12-31 23:59:59', 18.00, NULL),
(87, '2024-03-14 14:26:00', NULL, 8.00),
(113, '2024-05-05 15:27:00', 18.00, 20.00),
(70, '2023-08-07 07:19:00', NULL, NULL),
(7, '2023-09-15 15:27:00', 18.00, 10.00),
(9, '2025-03-03 03:15:00', NULL, 0.00),
(10, '2025-11-10 10:20:00', 18.00, 12.50),
(11, '2024-06-05 15:30:00', NULL, NULL),
(13, '2023-07-18 16:35:00', 18.00, 10.00),
(14, '2024-03-14 14:25:00', NULL, 8.00),
(17, '2025-06-05 15:27:00', 18.00, NULL),
(18, '2024-04-03 03:15:00', NULL, 0.00),
(19, '2024-12-24 10:15:00', 18.00, 12.00),
(20, '2025-10-15 15:30:00', NULL, NULL),
(21, '2023-01-01 00:03:00', 18.00, 15.00),
(23, '2024-07-18 11:25:00', NULL, 10.00),
(24, '2023-04-22 16:32:00', 18.00, NULL),
(26, '2024-12-24 10:20:00', NULL, NULL),
(28, '2025-04-08 10:35:00', 18.00, 12.00),
(30, '2022-08-22 14:58:00', NULL, 0.00),
(31, '2023-10-01 09:20:00', 18.00, NULL);

--INSERCION DE PRIVILEGIOS

INSERT INTO Sistemas.Privilegio (nom_pri_vc) VALUES
-- Privilegios de Nivel Gerencial
('Administración Total del Sistema'),
('Acceso a Reportes Financieros'),
('Gestión de Usuarios y Permisos'),
('Aprobación de Compras Mayores'),
('Visualización de Datos Sensibles'),

-- Privilegios para Ventas
('Registro de Ventas'),
('Aplicación de Descuentos'),
('Gestión de Clientes'),
('Consulta de Inventario'),
('Devoluciones y Ajustes'),

-- Privilegios para Compras
('Gestión de Proveedores'),
('Creación de Órdenes de Compra'),
('Aprobación de Pedidos'),
('Seguimiento de Entregas'),
('Control de Precios de Compra'),

-- Privilegios para Almacén
('Gestión de Inventario'),
('Registro de Entradas/Salidas'),
('Ajustes de Stock'),
('Control de Caducidad'),
('Gestión de Traslados'),

-- Privilegios para Contabilidad/Finanzas
('Registro de Facturas'),
('Conciliación Bancaria'),
('Generación de Estados Financieros'),
('Control de Gastos'),
('Gestión de Impuestos'),

-- Privilegios para Recursos Humanos
('Gestión de Nóminas'),
('Acceso a Datos Personales'),
('Control de Asistencias'),
('Gestión de Beneficios'),
('Reclutamiento y Selección'),

-- Privilegios para Sistemas/TI
('Administración de Infraestructura'),
('Respaldo y Recuperación'),
('Soporte Técnico'),
('Desarrollo de Software'),
('Seguridad Informática');

--INSERCION DE PRIVILEGIOS DE EMPLEADOS

-- Asignación de privilegios a empleados con cargos importantes
INSERT INTO Personal.Privilegio_de_empleado (id_pri_in, id_epl_in) VALUES
-- Gerente General (id_epl_in = 80)
(1, 80), (2, 80), (3, 80), (4, 80), (5, 80), (6, 80), (7, 80), (8, 80), (9, 80), (10, 80),
(11, 80), (12, 80), (13, 80), (14, 80), (15, 80), (16, 80), (17, 80), (18, 80), (19, 80), (20, 80),
(21, 80), (22, 80), (23, 80), (24, 80), (25, 80), (26, 80), (27, 80), (28, 80), (29, 80), (30, 80),
(31, 80), (32, 80), (33, 80), (34, 80), (35, 80),

-- Directora Financiera (id_epl_in = 72)
(2, 72), (21, 72), (22, 72), (23, 72), (24, 72), (25, 72),

-- Gerente Comercial (id_epl_in = 43)
(6, 43), (7, 43), (8, 43), (9, 43), (10, 43), (16, 43), (17, 43), (18, 43), (19, 43), (20, 43),

-- Gerente de Compras (id_epl_in = 2)
(4, 2), (11, 2), (12, 2), (13, 2), (14, 2), (15, 2),

-- Jefe de Almacén (id_epl_in = 3)
(9, 3), (16, 3), (17, 3), (18, 3), (19, 3), (20, 3),

-- Jefe de Sistemas (id_epl_in = 6)
(31, 6), (32, 6), (33, 6), (34, 6), (35, 6),

-- Director de RH (id_epl_in = 5)
(26, 5), (27, 5), (28, 5), (29, 5), (30, 5),

-- Contralor (id_epl_in = 19)
(2, 19), (21, 19), (22, 19), (23, 19), (24, 19), (25, 19),

-- Jefe de Operaciones (id_epl_in = 56)
(9, 56), (16, 56), (17, 56), (18, 56), (19, 56), (20, 56),

-- Administrador de Sistemas Senior (id_epl_in = 30)
(31, 30), (32, 30), (33, 30), (34, 30), (35, 30),

-- Auditor Interno (id_epl_in = 89)
(2, 89), (21, 89), (22, 89), (23, 89), (24, 89), (25, 89),

-- Subgerente de Compras (id_epl_in = 8)
(4, 8), (11, 8), (12, 8), (13, 8), (14, 8), (15, 8),

-- Supervisor de Facturación (id_epl_in = 4)
(21, 4), (22, 4), (23, 4), (24, 4), (25, 4),

-- Supervisor de Almacén (id_epl_in = 9)
(9, 9), (16, 9), (17, 9), (18, 9), (19, 9), (20, 9),

-- Contador Senior (id_epl_in = 10)
(2, 10), (21, 10), (22, 10), (23, 10), (24, 10), (25, 10),

-- Especialista en RH (id_epl_in = 11)
(26, 11), (27, 11), (28, 11), (29, 11), (30, 11),

-- Administrador de Sistemas (id_epl_in = 12)
(31, 12), (32, 12), (33, 12), (34, 12), (35, 12);