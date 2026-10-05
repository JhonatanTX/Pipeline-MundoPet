USE MundoPet_Stage
GO

IF EXISTS
(
	SELECT t.name,s.name
	FROM sys.schemas s
	JOIN sys.tables t ON s.schema_id = t.schema_id
	WHERE t.name = 'categoria'
		AND
		s.name = 'stg'
)
DROP TABLE stg.categoria
GO
CREATE TABLE stg.categoria
(
	id_cat_in INT,
    nom_cat_vc VARCHAR(100) NOT NULL,
    des_cat_vc VARCHAR(200) NOT NULL,
	upload_at DATETIME DEFAULT GETDATE() NOT NULL
)
GO

IF EXISTS
(
	SELECT t.name,s.name
	FROM sys.schemas s
	JOIN sys.tables t ON s.schema_id = t.schema_id
	WHERE t.name = 'producto'
		AND
		s.name = 'stg'
)
DROP TABLE stg.producto
GO
CREATE TABLE stg.[producto](
	[id_pro_in] [int],
	[nom_pro_vc] [varchar](100) NOT NULL,
	[cod_pro_vc] [varchar](25) NOT NULL,
	[pre_lis_pro_dc] [decimal](8, 2) NOT NULL,
	[cst_est_pro_dc] [decimal](8, 2) NOT NULL,
	[stk_min_pro_in] [int] NOT NULL,
	[stk_act_pro_in] [int] NOT NULL,
	[id_prv_in] [int] NOT NULL,
	[id_cat_in] [int] NOT NULL,
	[update_at] [datetime] NOT NULL,
	[upload_at] [datetime] DEFAULT GETDATE() NOT NULL
)
GO

IF EXISTS
(
	SELECT t.name,s.name
	FROM sys.schemas s
	JOIN sys.tables t ON s.schema_id = t.schema_id
	WHERE t.name = 'proveedor'
		AND
		s.name = 'stg'
)
DROP TABLE stg.proveedor
GO
CREATE TABLE stg.[proveedor](
	[id_prv_in] [int],
	[nom_prv_vc] [varchar](80) NOT NULL,
	[ape_prv_vc] [varchar](80) NOT NULL,
	[nom_emp_prv_vc] [varchar](100) NOT NULL,
	[dir_prv_vc] [varchar](100) NOT NULL,
	[pai_emp_prv_vc] [varchar](50) NOT NULL,
	[tel_prv_vc] [varchar](25) NOT NULL,
	[upload_at] [datetime] DEFAULT GETDATE() NOT NULL
)
GO

IF EXISTS
(
	SELECT t.name,s.name
	FROM sys.schemas s
	JOIN sys.tables t ON s.schema_id = t.schema_id
	WHERE t.name = 'distrito'
		AND
		s.name = 'stg'
)
DROP TABLE stg.distrito
GO
CREATE TABLE stg.[distrito](
	[id_dis_in] [int] ,
	[nom_dis_in] [varchar](100) NOT NULL,
	[upload_at] [datetime] DEFAULT GETDATE() NOT NULL
)
GO

IF EXISTS
(
	SELECT t.name,s.name
	FROM sys.schemas s
	JOIN sys.tables t ON s.schema_id = t.schema_id
	WHERE t.name = 'empleado'
		AND
		s.name = 'stg'
)
DROP TABLE stg.empleado
GO
CREATE TABLE stg.[empleado](
	[id_epl_in] [int] ,
	[nom_epl_vc] [varchar](80) NOT NULL,
	[ape_epl_vc] [varchar](80) NOT NULL,
	[dni_epl_ch] [varchar](8) NOT NULL,
	[cor_ele_epl_vc] [varchar](150) NOT NULL,
	[crg_epl_vc] [varchar](100) NOT NULL,
	[tel_epl_vc] [varchar](25) NOT NULL,
	[id_rol_in] [int] NOT NULL,
	[update_at] [datetime] NOT NULL,
	[upload_at] [datetime] DEFAULT GETDATE() NOT NULL
)
GO

IF EXISTS
(
	SELECT t.name,s.name
	FROM sys.schemas s
	JOIN sys.tables t ON s.schema_id = t.schema_id
	WHERE t.name = 'cliente'
		AND
		s.name = 'stg'
)
DROP TABLE stg.cliente
GO
CREATE TABLE stg.[cliente](
	[id_cli_in] [int],
	[id_usu_in] [int] NULL,
	[nom_cli_vc] [varchar](80) NOT NULL,
	[ape_cli_vc] [varchar](80) NOT NULL,
	[dir_cli_vc] [varchar](100) NOT NULL,
	[tel_cli_ch] [char](25) NOT NULL,
	[id_dis_in] [int] NOT NULL,
	[update_at] [datetime] NOT NULL,
	[upload_at] [datetime] DEFAULT GETDATE() NOT NULL
)
GO

IF EXISTS
(
	SELECT t.name,s.name
	FROM sys.schemas s
	JOIN sys.tables t ON s.schema_id = t.schema_id
	WHERE t.name = 'detalle_de_orden'
		AND
		s.name = 'stg'
)
DROP TABLE stg.detalle_de_orden
GO
CREATE TABLE stg.[detalle_de_orden](
	[id_ord_in] [int] NOT NULL,
	[id_det_in] [int] NOT NULL,
	[id_pro_in] [int] NOT NULL,
	[pre_ord_dc] [decimal](8, 2) NOT NULL,
	[can_ord_in] [int] NOT NULL,
	[des_ord_dc] [decimal](8, 2) NOT NULL,
	[update_at] [datetime] NOT NULL,
	[upload_at] [datetime] DEFAULT GETDATE() NOT NULL
)
GO

IF EXISTS
(
	SELECT t.name,s.name
	FROM sys.schemas s
	JOIN sys.tables t ON s.schema_id = t.schema_id
	WHERE t.name = 'orden'
		AND
		s.name = 'stg'
)
DROP TABLE stg.orden
GO
CREATE TABLE stg.[orden](
	[id_ord_in] [int],
	[id_cli_in] [int] NULL,
	[fec_ped_ord_da] [date] NULL,
	[fec_env_ord_da] [date] NULL,
	[tip_pag_ord_vc] [varchar](50) NULL,
	[fec_pag_ord_da] [date] NULL,
	[id_epl_in] [int] NOT NULL,
	[id_est_ord_in] [int] NOT NULL,
	[update_at] [datetime] NOT NULL,
	[upload_at] [datetime] DEFAULT GETDATE() NOT NULL
)
GO

IF EXISTS
(
	SELECT name
	FROM sys.tables 
	WHERE name = 'log_auditoria'
)
DROP TABLE log_auditoria
GO
CREATE TABLE log_auditoria
(
	id_aud_in INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	nom_paq_vc VARCHAR(100) NOT NULL,
	tab_des_vc VARCHAR(100) NOT NULL,
	fec_ini_dt DATETIME DEFAULT GETDATE(),
	fec_fin_dt DATETIME NOT NULL,
	est_tra_vc VARCHAR(20) DEFAULT 'en proceso',
	men_err_vc VARCHAR(200) NULL,
)
GO


IF EXISTS
(
	SELECT name
	FROM sys.tables 
	WHERE name = 'tbl_error_usp'
)
DROP TABLE tbl_error_usp
GO
--CREA UNA TABLA SIN TENER QUE USAR EL CREATE--
SELECT ERROR_NUMBER() AS ErrorNumber,
		ERROR_SEVERITY() AS ErrorSeverity,
		ERROR_STATE() AS ErrorState,
		ERROR_PROCEDURE() AS ErrorProcedure,
		ERROR_MESSAGE() AS ErrorMessage,
		ERROR_LINE() AS ErrorLine,
		GETDATE() AS ErrorDate
INTO tbl_error_usp
GO
TRUNCATE TABLE tbl_error_usp
GO
