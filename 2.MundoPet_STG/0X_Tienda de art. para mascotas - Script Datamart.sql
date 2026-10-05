
-------------------------------------------
-- Verificacion
-------------------------------------------

USE master
GO

IF EXISTS(
	SELECT name 
	FROM sysdatabases
	WHERE name = 'MundoPet_DataMart'
)
DROP DATABASE MundoPet_DataMart
GO
-------------------------------------------
-- Creacion
-------------------------------------------
SET LANGUAGE Spanish
GO
CREATE DATABASE MundoPet_DataMart
GO

USE MundoPet_DataMart
GO
-------------------------------------------
-- Crear Tablas Dimensiones
-------------------------------------------

-- Crear Dim_Cliente
CREATE TABLE Dim_Clientes (
    ClienteSK INT IDENTITY(1,1) PRIMARY KEY,
    ClienteID INT,
    Nombre VARCHAR(80),
    Distrito VARCHAR(100)
)
GO


-- Crear Dim_Empleado
CREATE TABLE Dim_Empleados (
    EmpleadoSK INT IDENTITY(1,1) PRIMARY KEY,
    EmpleadoID INT,
    Nombre VARCHAR(200),
    Dni VARCHAR(8)
)
GO


-- Crear Dim_Productos (ya contiene nombre de categoria y proveedor)
CREATE TABLE Dim_Productos (
    ProductoSK INT IDENTITY(1,1) PRIMARY KEY,
    ProductoID INT,
    NombreProducto VARCHAR(100),
    PrecioUnitario DECIMAL(8, 2),
    NombreCategoria VARCHAR(100),
    NombreCompañiaProveedor VARCHAR(100)
)
GO


-- Crear Dim_Fechas
CREATE TABLE Dim_Fechas (
    FechaKey INT PRIMARY KEY,
    Fecha DATE,
    Day INT,
    Month INT,
    MonthName VARCHAR(15),
    Quarter INT,
    Year INT,
    Week INT,
    DayOfWeek INT,
    DayName VARCHAR(15)
)
GO


-- Crear Fact_Sales
CREATE TABLE Fact_Sales (
    SalesSK INT IDENTITY(1,1) PRIMARY KEY,
    OrdenID INT,
    ProductoSK INT,
    ClienteSK INT,
    EmpleadoSK INT,
    FechaOrden DATE,
    PrecioUnitario DECIMAL(8, 2),
    Cantidad INT,
    Descuento DECIMAL(8, 2),
    Total DECIMAL(8, 2),
    FechaKey INT
)
GO



-------------------------------------------
-- Poblar las dimensiones 
-------------------------------------------

-- Poblar Dim_Clientes
INSERT INTO Dim_Clientes (ClienteID, Nombre, Distrito)
SELECT DISTINCT c.cliente_id, c.nombre, d.nombre
FROM MundoPet_Stage.dbo.Stage_Cliente c
LEFT JOIN MundoPet_Stage.dbo.Stage_Distrito d ON c.distrito_id = d.distrito_id
WHERE cliente_id IS NOT NULL
GO


-- Poblar Dim_Empleados
INSERT INTO Dim_Empleados (EmpleadoID, Nombre, Dni)
SELECT DISTINCT 
    empleado_id,
    nombre + ' ' + apellido AS [Nombre Completo],
    dni
FROM MundoPet_Stage.dbo.Stage_Empleado
WHERE empleado_id IS NOT NULL
GO


-- Poblar Dim_Productos (ya incluye nombre de categoria y proveedor)
INSERT INTO 
Dim_Productos (ProductoID, NombreProducto, PrecioUnitario, NombreCategoria, NombreCompañiaProveedor)
SELECT 
    p.producto_id,
    p.nombre,
    p.precio_lista,
    c.nombre,
    s.nombre_empresa
FROM MundoPet_Stage.dbo.Stage_Producto p
LEFT JOIN MundoPet_Stage.dbo.Stage_Categoria c ON p.categoria_id= c.categoria_id
LEFT JOIN MundoPet_Stage.dbo.Stage_Proveedor s ON p.proveedor_id = s.proveedor_id
WHERE p.producto_id IS NOT NULL
GO


-- Poblar Dim_Date con rango ajustado al año completo
DECLARE @MinDate DATE, @MaxDate DATE
DECLARE @StartDate DATE, @EndDate DATE

-- Obtener fechas minima y maxima de los pedidos
SELECT 
    @MinDate = MIN(fecha_orden), 
    @MaxDate = MAX(fecha_orden)
FROM MundoPet_Stage.dbo.Stage_Orden
WHERE fecha_orden IS NOT NULL;

-- Ajustar a inicio y fin de año
SET @StartDate = DATEFROMPARTS(YEAR(@MinDate), 1, 1);
SET @EndDate = DATEFROMPARTS(YEAR(@MaxDate), 12, 31);

-- Bucle para insertar dias
WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO Dim_Fechas(
        FechaKey, Fecha, Day, Month, MonthName, Quarter,
        Year, Week, DayOfWeek, DayName
    )
    VALUES (
        CONVERT(INT, FORMAT(@StartDate, 'yyyyMMdd')), --MM en mayusculas es por meses
        @StartDate,                                   --si colocas mm da minutos
        DAY(@StartDate),
        MONTH(@StartDate),
        DATENAME(MONTH, @StartDate),
        DATEPART(QUARTER, @StartDate),
        YEAR(@StartDate),
        DATEPART(WEEK, @StartDate),
        DATEPART(WEEKDAY, @StartDate),
        DATENAME(WEEKDAY, @StartDate)
    )

    SET @StartDate = DATEADD(DAY, 1, @StartDate)
END
GO


-- Poblar Fact_Sales
INSERT INTO Fact_Sales (
    OrdenID, ProductoSK, ClienteSK, EmpleadoSK,
    FechaOrden, PrecioUnitario, Cantidad, Descuento, Total, FechaKey
)
SELECT
    o.orden_id,
    dp.ProductoSK,
    dc.ClienteSK,
    de.EmpleadoSK,
    o.fecha_orden,
    od.precio,
    od.cantidad,
    od.descuento,
    od.precio * od.cantidad* (1 - od.descuento),
    CONVERT(INT, FORMAT(o.fecha_orden, 'yyyyMMdd'))
FROM MundoPet_Stage.dbo.Stage_Detalle_de_Orden AS od
JOIN MundoPet_Stage.dbo.Stage_Orden AS o ON od.orden_id= o.orden_id
JOIN Dim_Productos AS dp ON dp.ProductoID = od.producto_id
JOIN Dim_Clientes AS dc ON dc.ClienteID = o.cliente_id
JOIN Dim_Empleados AS de ON de.EmpleadoID = o.empleado_id
WHERE od.producto_id IS NOT NULL AND o.fecha_orden IS NOT NULL
GO



-------------------------------------------
-- Creacion de Constraints
-------------------------------------------

-- Relaciones Foreign Key
ALTER TABLE Fact_Sales
ADD CONSTRAINT FK_FactSales_Products 
FOREIGN KEY (ProductoSK) 
REFERENCES Dim_Productos(ProductoSK)
GO

ALTER TABLE Fact_Sales
ADD CONSTRAINT FK_FactSales_Customers 
FOREIGN KEY (ClienteSK) 
REFERENCES Dim_Clientes(ClienteSK)
GO

ALTER TABLE Fact_Sales
ADD CONSTRAINT FK_FactSales_Employees 
FOREIGN KEY (EmpleadoSK) 
REFERENCES Dim_Empleados(EmpleadoSK)
GO

ALTER TABLE Fact_Sales
ADD CONSTRAINT FK_FactSales_Date 
FOREIGN KEY (FechaKey) 
REFERENCES Dim_Fechas(FechaKey)
GO



-------------------------------------------
-- Verificacion
-------------------------------------------

SELECT * FROM Dim_Clientes
SELECT * FROM Dim_Empleados
SELECT * FROM Dim_Productos
SELECT * FROM Dim_Fechas
SELECT * FROM Fact_Sales
GO