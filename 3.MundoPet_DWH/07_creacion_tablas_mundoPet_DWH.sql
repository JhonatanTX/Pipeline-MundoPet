/* ============================================================================
   MUNDOPET - DATA WAREHOUSE (Modelo Estrella / Kimball)
   Script: 04_creacion_tablas_mundoPet_DWH.sql
   Base de datos destino: MundoPet_DWH
   ============================================================================

   GRANO DE LA TABLA DE HECHOS (Fact_Ventas):
     Una fila por cada línea de detalle de una orden de venta (un producto
     vendido dentro de una orden). Corresponde 1 a 1 con el grano de
     stg.detalle_de_orden.

   DIMENSIONES DEL MODELO:
     - Dim_Tiempo     : dimensión de rol múltiple (rol-playing). Se usa para
                        fecha de pedido, fecha de envío y fecha de pago.
     - Dim_Producto   : SCD Tipo 2. Se conserva historial porque precio de
                        lista, costo estimado y categoría pueden cambiar en
                        el tiempo y se requiere el valor vigente al momento
                        de cada venta.
     - Dim_Proveedor  : SCD Tipo 1 (sobrescribe). No se requiere historial
                        de datos de contacto del proveedor.
     - Dim_Cliente    : SCD Tipo 1. Incluye atributos de distrito
                        denormalizados (relación 1:N distrito->cliente).
     - Dim_Empleado   : SCD Tipo 1.

   SUPUESTOS DECLARADOS (por ausencia de tabla catálogo en el stage):
     1. stg.orden.id_est_ord_in (estado de la orden) no tiene tabla catálogo
        en el stage entregado -> se modela como atributo degenerado
        (Id_Estado_Orden) directamente en Fact_Ventas.
     2. stg.empleado.id_rol_in (rol del empleado) no tiene tabla catálogo en
        el stage entregado -> se modela como atributo degenerado
        (Id_Rol) dentro de Dim_Empleado.
     3. stg.orden.tip_pag_ord_vc ya es un valor descriptivo (no un código),
        por lo que se modela como atributo degenerado (Tipo_Pago) en
        Fact_Ventas; no amerita una dimensión aparte.
     4. Dim_Proveedor se mantiene como dimensión independiente enlazada
        directamente a Fact_Ventas (aunque el proveedor también podría
        inferirse vía Producto), para permitir análisis "ventas por
        proveedor" sin necesidad de pasar por Dim_Producto.
     5. stk_min_pro_in / stk_act_pro_in se incorporan como atributos
        descriptivos (no aditivos) de Dim_Producto. Si más adelante se
        requiere análisis histórico de inventario (curva de stock en el
        tiempo), se recomienda modelar un Fact_Inventario de tipo snapshot
        periódico, independiente de Fact_Ventas.
     6. Esquema de destino: dbo (no se especificó un esquema propio para el
        DWH). Ajustar si el estándar del proyecto usa otro (ej. dwh.).

   Convenciones de nombres:
     - Dim_<Entidad>            : tabla de dimensión
     - Fact_<Proceso>           : tabla de hechos
     - <Entidad>_SK             : clave subrogada (INT/BIGINT IDENTITY, PK)
     - <Entidad>_BK              : clave de negocio (id del sistema origen)
   ============================================================================ */

USE MundoPet_DWH
GO

-- =========================================================
-- DIM_TIEMPO
-- =========================================================
IF OBJECT_ID('dbo.Dim_Tiempo', 'U') IS NOT NULL
    DROP TABLE dbo.Dim_Tiempo
GO
CREATE TABLE dbo.Dim_Tiempo
(
    Tiempo_SK       INT          NOT NULL,   -- formato YYYYMMDD
    Fecha           DATE         NOT NULL,
    Dia             TINYINT      NOT NULL,
    Mes             TINYINT      NOT NULL,
    NombreMes       VARCHAR(20)  NOT NULL,
    Trimestre       TINYINT      NOT NULL,
    Año             SMALLINT     NOT NULL,
    Semana          SMALLINT     NOT NULL,
    DiaSemana       VARCHAR(20)  NOT NULL,
    NombreDia       VARCHAR(20)  NOT NULL,
    CONSTRAINT PK_Dim_Tiempo PRIMARY KEY (Tiempo_SK)
)
GO

-- =========================================================
-- DIM_PRODUCTO  (SCD Tipo 2)
-- Fuente: stg.producto + stg.categoria (denormalizada)
-- =========================================================
IF OBJECT_ID('dbo.Dim_Producto', 'U') IS NOT NULL
    DROP TABLE dbo.Dim_Producto
GO
CREATE TABLE dbo.Dim_Producto
(
    Producto_SK         INT IDENTITY(1,1) NOT NULL,
    Producto_BK         INT             NOT NULL,   -- stg.producto.id_pro_in
    CodigoProducto      VARCHAR(25)     NOT NULL,   -- cod_pro_vc
    NombreProducto      VARCHAR(100)    NOT NULL,   -- nom_pro_vc
    Categoria_BK        INT             NOT NULL,   -- stg.categoria.id_cat_in
    NombreCategoria     VARCHAR(100)    NOT NULL,   -- categoria.nom_cat_vc
    DescripcionCategoria VARCHAR(200)   NOT NULL,   -- categoria.des_cat_vc
    PrecioLista         DECIMAL(8,2)    NOT NULL,   -- pre_lis_pro_dc
    CostoEstimado       DECIMAL(8,2)    NOT NULL,   -- cst_est_pro_dc
    FechaInicio         DATE            NOT NULL,
    FechaFin            DATE            NULL,
    FechaCarga          DATETIME2       NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Dim_Producto PRIMARY KEY (Producto_SK),
    INDEX IX_Dim_Producto_BK (Producto_BK)
)
GO

-- =========================================================
-- DIM_PROVEEDOR  (SCD Tipo 1)
-- Fuente: stg.proveedor
-- =========================================================
IF OBJECT_ID('dbo.Dim_Proveedor', 'U') IS NOT NULL
    DROP TABLE dbo.Dim_Proveedor
GO
CREATE TABLE dbo.Dim_Proveedor
(
    Proveedor_SK    INT IDENTITY(1,1)  NOT NULL,
    Proveedor_BK    INT                NOT NULL,   -- id_prv_in
    Nombres         VARCHAR(80)        NOT NULL,   -- nom_prv_vc
    Apellidos       VARCHAR(80)        NOT NULL,   -- ape_prv_vc
    NombreEmpresa   VARCHAR(100)       NOT NULL,   -- nom_emp_prv_vc
    Direccion       VARCHAR(100)       NOT NULL,   -- dir_prv_vc
    Pais            VARCHAR(50)        NOT NULL,   -- pai_emp_prv_vc
    Telefono        VARCHAR(25)        NOT NULL,   -- tel_prv_vc
    FechaCarga      DATETIME2          NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Dim_Proveedor PRIMARY KEY (Proveedor_SK),
    CONSTRAINT UQ_Dim_Proveedor_BK UNIQUE (Proveedor_BK)
)
GO

-- =========================================================
-- DIM_CLIENTE  (SCD Tipo 1)
-- Fuente: stg.cliente + stg.distrito (denormalizada)
-- =========================================================
IF OBJECT_ID('dbo.Dim_Cliente', 'U') IS NOT NULL
    DROP TABLE dbo.Dim_Cliente
GO
CREATE TABLE dbo.Dim_Cliente
(
    Cliente_SK      INT IDENTITY(1,1)  NOT NULL,
    Cliente_BK      INT                NOT NULL,   -- id_cli_in
    Usuario_BK      INT                NULL,        -- id_usu_in (puede no existir)
    Nombres         VARCHAR(80)        NOT NULL,   -- nom_cli_vc
    Apellidos       VARCHAR(80)        NOT NULL,   -- ape_cli_vc
    Direccion       VARCHAR(100)       NOT NULL,   -- dir_cli_vc
    Telefono        CHAR(25)           NOT NULL,   -- tel_cli_ch
    Distrito_BK     INT                NOT NULL,   -- id_dis_in
    NombreDistrito  VARCHAR(100)       NOT NULL,   -- distrito.nom_dis_in
    FechaCarga      DATETIME2          NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Dim_Cliente PRIMARY KEY (Cliente_SK),
    CONSTRAINT UQ_Dim_Cliente_BK UNIQUE (Cliente_BK)
)
GO

-- =========================================================
-- DIM_EMPLEADO  (SCD Tipo 1)
-- Fuente: stg.empleado
-- =========================================================
IF OBJECT_ID('dbo.Dim_Empleado', 'U') IS NOT NULL
    DROP TABLE dbo.Dim_Empleado
GO
CREATE TABLE dbo.Dim_Empleado
(
    Empleado_SK     INT IDENTITY(1,1)  NOT NULL,
    Empleado_BK     INT                NOT NULL,   -- id_epl_in
    Nombres         VARCHAR(80)        NOT NULL,   -- nom_epl_vc
    Apellidos       VARCHAR(80)        NOT NULL,   -- ape_epl_vc
    DNI             VARCHAR(8)         NOT NULL,   -- dni_epl_ch
    CorreoElectronico VARCHAR(150)     NOT NULL,   -- cor_ele_epl_vc
    Cargo           VARCHAR(100)       NOT NULL,   -- crg_epl_vc
    Telefono        VARCHAR(25)        NOT NULL,   -- tel_epl_vc
    Id_Rol          INT                NOT NULL,   -- id_rol_in (sin catálogo fuente, ver supuesto 2)
    FechaCarga      DATETIME2          NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Dim_Empleado PRIMARY KEY (Empleado_SK),
    CONSTRAINT UQ_Dim_Empleado_BK UNIQUE (Empleado_BK)
)
GO

-- =========================================================
-- FACT_VENTAS
-- Grano: una fila por línea de detalle de orden (producto x orden)
-- Fuente: stg.detalle_de_orden + stg.orden
-- =========================================================
IF OBJECT_ID('dbo.Fact_Ventas', 'U') IS NOT NULL
    DROP TABLE dbo.Fact_Ventas
GO
CREATE TABLE dbo.Fact_Ventas
(
    Venta_SK            BIGINT IDENTITY(1,1) NOT NULL,

    -- Dimensiones degeneradas (identificadores del sistema origen, no forman su propia dimensión)
    Orden_BK            INT             NOT NULL,   -- id_ord_in
    Detalle_BK          INT             NOT NULL,   -- id_det_in
    Id_Estado_Orden     INT             NOT NULL,   -- id_est_ord_in (ver supuesto 1)
    Tipo_Pago           VARCHAR(50)     NULL,        -- tip_pag_ord_vc (ver supuesto 3)

    -- Claves subrogadas de dimensiones
    Cliente_SK          INT             NULL,        -- orden.id_cli_in es NULL-able en el stage
    Producto_SK          INT            NOT NULL,
    Proveedor_SK         INT            NOT NULL,     -- ver supuesto 4
    Empleado_SK          INT            NOT NULL,
    Tiempo_SK     INT            NULL,         -- fec_ped_ord_da (rol-playing Dim_Tiempo)
    --Tiempo_Envio_SK      INT            NULL,         -- fec_env_ord_da
    --Tiempo_Pago_SK       INT            NULL,         -- fec_pag_ord_da

    -- Medidas
    Cantidad            INT             NOT NULL,     -- can_ord_in            (aditiva)
    PrecioUnitario       DECIMAL(8,2)   NOT NULL,     -- pre_ord_dc             (semi-aditiva)
    Descuento            DECIMAL(8,2)   NOT NULL,     -- des_ord_dc             (aditiva)
    MontoVenta           DECIMAL(12,2)  NOT NULL,     -- calculado en ETL: (Cantidad*PrecioUnitario) - Descuento  (aditiva)

    FechaCarga           DATETIME2      NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT PK_Fact_Ventas PRIMARY KEY (Venta_SK),
    CONSTRAINT FK_FactVentas_Cliente     FOREIGN KEY (Cliente_SK)      REFERENCES dbo.Dim_Cliente(Cliente_SK),
    CONSTRAINT FK_FactVentas_Producto    FOREIGN KEY (Producto_SK)     REFERENCES dbo.Dim_Producto(Producto_SK),
    CONSTRAINT FK_FactVentas_Proveedor   FOREIGN KEY (Proveedor_SK)    REFERENCES dbo.Dim_Proveedor(Proveedor_SK),
    CONSTRAINT FK_FactVentas_Empleado    FOREIGN KEY (Empleado_SK)     REFERENCES dbo.Dim_Empleado(Empleado_SK),
    CONSTRAINT FK_FactVentas_Tiempo FOREIGN KEY (Tiempo_SK) REFERENCES dbo.Dim_Tiempo(Tiempo_SK),
    --CONSTRAINT FK_FactVentas_TiempoEnvio  FOREIGN KEY (Tiempo_Envio_SK)  REFERENCES dbo.Dim_Tiempo(Tiempo_SK),
    --CONSTRAINT FK_FactVentas_TiempoPago   FOREIGN KEY (Tiempo_Pago_SK)   REFERENCES dbo.Dim_Tiempo(Tiempo_SK),
    INDEX IX_FactVentas_Cliente   (Cliente_SK),
    INDEX IX_FactVentas_Producto  (Producto_SK),
    INDEX IX_FactVentas_Proveedor (Proveedor_SK),
    INDEX IX_FactVentas_Empleado  (Empleado_SK),
    INDEX IX_FactVentas_Tiempo (Tiempo_SK),
    INDEX IX_FactVentas_OrdenDetalle (Orden_BK, Detalle_BK)
)
GO
