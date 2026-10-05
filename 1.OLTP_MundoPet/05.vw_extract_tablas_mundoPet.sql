USE [MundoPet]
GO

IF EXISTS
(
    SELECT name
    FROM sys.views
    WHERE name = 'vw_extract_almacen_categoria'
)
DROP VIEW vw_extract_almacen_categoria
GO
CREATE VIEW vw_extract_almacen_categoria
WITH ENCRYPTION
AS
SELECT [id_cat_in]
        ,[nom_cat_vc]
        ,[des_cat_vc]
FROM [Almacen].[Categoria]
GO


IF EXISTS
(
    SELECT name
    FROM sys.views
    WHERE name = 'vw_extract_ventas_cliente'
)
DROP VIEW vw_extract_ventas_cliente
GO
CREATE VIEW vw_extract_ventas_cliente
WITH ENCRYPTION
AS
SELECT [id_cli_in]
      ,[id_usu_in]
      ,[nom_cli_vc]
      ,[ape_cli_vc]
      ,[dir_cli_vc]
      ,[tel_cli_ch]
      ,[id_dis_in]
      ,[update_at]
  FROM [Ventas].[Cliente]
GO


IF EXISTS
(
    SELECT name
    FROM sys.views
    WHERE name = 'vw_extract_ventas_detalle_de_orden'
)
DROP VIEW vw_extract_ventas_detalle_de_orden
GO
CREATE VIEW vw_extract_ventas_detalle_de_orden
WITH ENCRYPTION
AS
SELECT [id_ord_in]
      ,[id_det_in]
      ,[id_pro_in]
      ,[pre_ord_dc]
      ,[can_ord_in]
      ,[des_ord_dc]
      ,[update_at]
  FROM [Ventas].[Detalle_de_Orden]
GO


IF EXISTS
(
    SELECT name
    FROM sys.views
    WHERE name = 'vw_extract_ventas_orden'
)
DROP VIEW vw_extract_ventas_orden
GO
CREATE VIEW vw_extract_ventas_orden
WITH ENCRYPTION
AS
SELECT [id_ord_in]
      ,[id_cli_in]
      ,[fec_ped_ord_da]
      ,[fec_env_ord_da]
      ,[tip_pag_ord_vc]
      ,[fec_pag_ord_da]
      ,[id_epl_in]
      ,[id_est_ord_in]
      ,[update_at]
  FROM [Ventas].[Orden]
GO


IF EXISTS
(
    SELECT name
    FROM sys.views
    WHERE name = 'vw_extract_almacen_producto'
)
DROP VIEW vw_extract_almacen_producto
GO
CREATE VIEW vw_extract_almacen_producto
WITH ENCRYPTION
AS
SELECT [id_pro_in]
      ,[nom_pro_vc]
      ,[cod_pro_vc]
      ,[pre_lis_pro_dc]
      ,[cst_est_pro_dc]
      ,[stk_min_pro_in]
      ,[stk_act_pro_in]
      ,[id_prv_in]
      ,[id_cat_in]
      ,[update_at]
FROM [Almacen].[Producto]
GO


IF EXISTS
(
    SELECT name
    FROM sys.views
    WHERE name = 'vw_extract_compras_proveedor'
)
DROP VIEW vw_extract_compras_proveedor
GO
CREATE VIEW vw_extract_compras_proveedor
WITH ENCRYPTION
AS
SELECT [id_prv_in]
      ,[nom_prv_vc]
      ,[ape_prv_vc]
      ,[nom_emp_prv_vc]
      ,[dir_prv_vc]
      ,[pai_emp_prv_vc]
      ,[tel_prv_vc]
FROM [Compras].[Proveedor]
GO


IF EXISTS
(
    SELECT name
    FROM sys.views
    WHERE name = 'vw_extract_distrito'
)
DROP VIEW vw_extract_distrito
GO
CREATE VIEW vw_extract_distrito
WITH ENCRYPTION
AS
SELECT [id_dis_in]
      ,[nom_dis_in]
  FROM [dbo].[Distrito]
GO


IF EXISTS
(
    SELECT name
    FROM sys.views
    WHERE name = 'vw_extract_personal_empleado'
)
DROP VIEW vw_extract_personal_empleado
GO
CREATE VIEW vw_extract_personal_empleado
WITH ENCRYPTION
AS
SELECT [id_epl_in]
      ,[nom_epl_vc]
      ,[ape_epl_vc]
      ,[dni_epl_ch]
      ,[cor_ele_epl_vc]
      ,[crg_epl_vc]
      ,[tel_epl_vc]
      ,[id_rol_in]
      ,[update_at]
  FROM [Personal].[Empleado]
GO

