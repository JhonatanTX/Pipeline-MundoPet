USE MundoPet_DWH
GO

--EXEC sp_msforeachtable 'ALTER TABLE ? NOCHECK CONSTRAINT ALL';
--EXEC sp_msforeachtable 'ALTER TABLE ? CHECK CONSTRAINT ALL';

GO
--DIM TIEMPO

IF EXISTS(
    SELECT name
    FROM sys.procedures
    WHERE name = 'sp_cc_dim_tiempo'
)
DROP PROCEDURE sp_cc_dim_tiempo
GO
CREATE PROCEDURE sp_cc_dim_tiempo
AS
BEGIN
    BEGIN TRANSACTION
        BEGIN TRY
            DECLARE @MinDate DATE,@MaxDate DATE
            DECLARE @StartDate DATE,@EndDate DATE
            
            SELECT @MinDate = MIN(fec_ped_ord_da),
            	   @MaxDate = MAX(fec_ped_ord_da)
            FROM MundoPet_Stage.stg.orden
            
            	--AJUSTE DE TIEMPO
            SET @StartDate = DATEFROMPARTS(YEAR(@MinDate),1,1);
            SET @EndDate = DATEFROMPARTS(YEAR(@MaxDate),12,31);
            
            IF EXISTS (SELECT 1 FROM dbo.Dim_Tiempo)
            BEGIN
                SELECT @StartDate = DATEADD(DAY, 1, MAX(Fecha)) 
                FROM dbo.Dim_Tiempo;
            END

            	--BUCLE PARA INSERTAR LOS DIAS
            WHILE @StartDate <= @EndDate
            BEGIN
                IF NOT EXISTS (SELECT 1 FROM dbo.Dim_Tiempo WHERE Tiempo_SK = CONVERT(INT, FORMAT(@StartDate, 'yyyyMMdd')))
                    BEGIN
            	    INSERT INTO [dbo].[Dim_Tiempo]
                           ([Tiempo_SK]
                           ,[Fecha]
                           ,[Dia]
                           ,[Mes]
                           ,[NombreMes]
                           ,[Trimestre]
                           ,[Año]
                           ,[Semana]
                           ,[DiaSemana]
                           ,[NombreDia])
                     VALUES 
                           (CONVERT(INT,FORMAT(@StartDate,'yyyyMMdd'))
                           ,@StartDate
                           ,DAY(@StartDate)
                           ,MONTH(@StartDate)
                           ,DATENAME(MONTH,@StartDate)
                           ,DATEPART(QUARTER,@StartDate)
                           ,YEAR(@StartDate)
                           ,DATEPART(WEEK,@StartDate)
                           ,DATEPART(WEEKDAY,@StartDate)
                           ,DATENAME(WEEKDAY,@StartDate))
            END
                SET @StartDate = DATEADD(DAY,1,@StartDate)
            END
            COMMIT TRANSACTION
            RETURN 0
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION
            RETURN -1
        END CATCH
END

-- CARGA DIM PRODUCTO
IF EXISTS(
    SELECT name 
    FROM sys.procedures
    WHERE name = 'sp_ci_dim_producto'
)
DROP PROCEDURE sp_ci_dim_producto
GO
CREATE PROCEDURE sp_ci_dim_producto
AS 
BEGIN
    DECLARE @FechaInicio DATE = GETDATE() ;
    DECLARE @FechaFin DATE = '9999-12-31';
    BEGIN TRANSACTION
        BEGIN TRY
            --PASO 1 Cerrar registros antiguos
            UPDATE Dim_Producto
            SET FechaFin = @FechaInicio
            FROM Dim_Producto Destino
            INNER JOIN (
                       SELECT p.[id_pro_in] AS Producto_BK
                      ,p.[cod_pro_vc] AS CodigoProducto
                      ,p.[nom_pro_vc] AS NombreProducto
                      ,c.[id_cat_in] AS Categoria_BK
                      ,c.[nom_cat_vc] AS NombreCategoria
                      ,c.[des_cat_vc] AS DescripcionCategoria
                      ,p.[pre_lis_pro_dc] AS PrecioLista
                      ,p.[cst_est_pro_dc] AS CostoEstimado
                FROM [MundoPet_Stage].[stg].[producto] p
                LEFT JOIN [MundoPet_Stage].[stg].[categoria] c 
                ON p.id_cat_in = c.id_cat_in
                WHERE p.id_pro_in IS NOT NULL  
            ) Origen
            ON Destino.Producto_BK = Origen.Producto_BK
            WHERE Destino.FechaFin = '9999-12-31' AND (Destino.CodigoProducto <> Origen.CodigoProducto OR 
                                                       Destino.NombreProducto <> Origen.NombreProducto OR
                                                       Destino.NombreCategoria <> Origen.NombreCategoria OR
                                                       Destino.DescripcionCategoria <> Origen.DescripcionCategoria OR
                                                       Destino.PrecioLista <> Origen.PrecioLista OR
                                                       Destino.CostoEstimado <> Origen.CostoEstimado
                                                       );

            --PASO 2 Insertar datos nuevos o actualizados
            INSERT INTO Dim_Producto(
                                      Producto_BK,
                                      CodigoProducto,
                                      NombreProducto,
                                      Categoria_BK,
                                      NombreCategoria,
                                      DescripcionCategoria,
                                      PrecioLista,
                                      CostoEstimado,
                                      FechaInicio,
                                      FechaFin
                                     )
            SELECT Origen.Producto_BK,
                   Origen.CodigoProducto,
                   Origen.NombreProducto,
                   Origen.Categoria_BK,
                   Origen.NombreCategoria,
                   Origen.DescripcionCategoria,
                   Origen.PrecioLista,
                   Origen.CostoEstimado,
                   @FechaInicio,
                   @FechaFin
            FROM (
                   SELECT p.[id_pro_in] AS Producto_BK
                         ,p.[cod_pro_vc] AS CodigoProducto
                         ,p.[nom_pro_vc] AS NombreProducto
                         ,c.[id_cat_in] AS Categoria_BK
                         ,c.[nom_cat_vc] AS NombreCategoria
                         ,c.[des_cat_vc] AS DescripcionCategoria
                         ,p.[pre_lis_pro_dc] AS PrecioLista
                         ,p.[cst_est_pro_dc] AS CostoEstimado
                    FROM [MundoPet_Stage].[stg].[producto] p
                    LEFT JOIN [MundoPet_Stage].[stg].[categoria] c 
                    ON p.id_cat_in = c.id_cat_in
                    WHERE p.id_pro_in IS NOT NULL
                   ) Origen
            LEFT JOIN Dim_Producto Destino ON Origen.Producto_BK = Destino.Producto_BK 
                                           AND Destino.FechaFin = '9999-12-31'
            WHERE Destino.Producto_BK IS NULL  -- Nuevo producto o producto actualizado

            COMMIT TRANSACTION;
            RETURN 0
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            RETURN -1
        END CATCH
END
GO


--CARGA DIM EMPLEADO
TRUNCATE TABLE Dim_Empleado
GO 

INSERT INTO [dbo].[Dim_Empleado]
                                ([Empleado_BK]
                                ,[Nombres]
                                ,[Apellidos]
                                ,[DNI]
                                ,[CorreoElectronico]
                                ,[Cargo]
                                ,[Telefono]
                                ,[Id_Rol]
                                )
       SELECT Origen.id_epl_in
             ,Origen.nom_epl_vc
             ,Origen.ape_epl_vc
             ,Origen.dni_epl_ch
             ,Origen.cor_ele_epl_vc
             ,Origen.crg_epl_vc
             ,Origen.tel_epl_vc
             ,Origen.id_rol_in
       FROM MundoPet_Stage.stg.empleado
GO

--CARGA DE DIM CLIENTE
IF EXISTS(
    SELECT name
    FROM sys.procedures
    WHERE name = 'sp_ci_dim_cliente'
)
DROP PROCEDURE sp_ci_dim_cliente
GO
CREATE PROCEDURE sp_ci_dim_cliente
AS
BEGIN
    BEGIN TRANSACTION
        BEGIN TRY
            MERGE Dim_Cliente AS Destino
            USING (
                SELECT
                    c.id_cli_in,
                    c.id_usu_in,
                    c.nom_cli_vc,
                    c.ape_cli_vc,
                    c.dir_cli_vc,
                    c.tel_cli_ch,
                    c.id_dis_in,
                    dis.nom_dis_in
                FROM MundoPet_Stage.stg.cliente c
                JOIN MundoPet_Stage.stg.distrito dis ON dis.id_dis_in = c.id_dis_in
            ) AS Origen
            ON Destino.Cliente_BK = Origen.id_cli_in

            WHEN MATCHED AND (
                 ISNULL(destino.Usuario_BK, -1) <> ISNULL(origen.id_usu_in, -1)
                 OR Destino.Nombres        <> Origen.nom_cli_vc
                 OR Destino.Apellidos      <> Origen.ape_cli_vc
                 OR Destino.Direccion      <> Origen.dir_cli_vc
                 OR Destino.Telefono       <> Origen.tel_cli_ch
                 OR Destino.Distrito_BK    <> Origen.id_dis_in
                 OR Destino.NombreDistrito <> Origen.nom_dis_in
            )
            THEN UPDATE SET
                Usuario_BK     = Origen.id_usu_in,
                Nombres        = Origen.nom_cli_vc,
                Apellidos      = Origen.ape_cli_vc,
                Direccion      = Origen.dir_cli_vc,
                Telefono       = Origen.tel_cli_ch,
                Distrito_BK    = Origen.id_dis_in,
                NombreDistrito = Origen.nom_dis_in,
                FechaCarga     = SYSDATETIME()

            WHEN NOT MATCHED BY TARGET THEN
                INSERT (
                        Cliente_BK, 
                        Usuario_BK, 
                        Nombres, 
                        Apellidos, 
                        Direccion, 
                        Telefono, 
                        Distrito_BK, 
                        NombreDistrito
                        )
                VALUES (
                        Origen.id_cli_in, 
                        Origen.id_usu_in, 
                        Origen.nom_cli_vc, 
                        Origen.ape_cli_vc,
                        Origen.dir_cli_vc, 
                        Origen.tel_cli_ch, 
                        Origen.id_dis_in, 
                        Origen.nom_dis_in
                        );
            COMMIT TRANSACTION;
            RETURN 0;
        END TRY

        BEGIN CATCH
            IF  @@TRANCOUNT>0
            ROLLBACK TRANSACTION;
            RETURN -1
        END CATCH
END
GO


--CARGA DIM PROVEEDOR 

TRUNCATE TABLE Dim_Proveedor
GO

INSERT INTO Dim_Proveedor(
                            Proveedor_BK
                           ,Nombres
                           ,Apellidos
                           ,NombreEmpresa
                           ,Direccion
                           ,Pais
                           ,Telefono
                           )
        SELECT (
                Origen.id_prv_in
               ,Origen.nom_prv_vc
               ,Origen.ape_prv_vc
               ,Origen.nom_emp_prv_vc
               ,Origen.dir_prv_vc
               ,Origen.pai_emp_prv_vc
               ,Origen.tel_prv_vc
               )
        FROM MundoPet_Stage.stg.proveedor Origen
GO


