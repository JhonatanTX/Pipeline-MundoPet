USE MundoPet_Stage
GO

IF EXISTS
(
	SELECT name
	FROM sys.procedures
	WHERE name = 'sp_truncate_stg_categoria'
)
DROP PROC sp_truncate_stg_categoria
GO
CREATE PROC sp_truncate_stg_categoria
AS
BEGIN
	DECLARE @ErrorNumber INT
    DECLARE @ErrorSeverity INT
    DECLARE @ErrorState INT
    DECLARE @ErrorProcedure NVARCHAR(128)
    DECLARE @ErrorMessage NVARCHAR(4000)
    DECLARE @ErrorLine INT
    DECLARE @ErrorDate DATETIME

	BEGIN TRANSACTION
		BEGIN TRY
			TRUNCATE TABLE stg.categoria
			COMMIT TRANSACTION;
			PRINT 'Se elimino correctamente la tabla categoria'
			RETURN 0
		END TRY
		BEGIN CATCH
			IF @@TRANCOUNT > 0
			BEGIN
				SELECT
					@ErrorNumber = ERROR_NUMBER(), 
					@ErrorSeverity = ERROR_SEVERITY(), 
					@ErrorState = ERROR_STATE(), 
					@ErrorProcedure = ERROR_PROCEDURE(), 
					@ErrorMessage = ERROR_MESSAGE(), 
					@ErrorLine = ERROR_LINE(), 
					@ErrorDate = GETDATE()
				
				ROLLBACK TRANSACTION;

				INSERT INTO [dbo].[tbl_error_usp]
			    (
				    [ErrorNumber]
				   ,[ErrorSeverity]
				   ,[ErrorState]
				   ,[ErrorProcedure]
				   ,[ErrorMessage]
				   ,[ErrorLine]
				   ,[ErrorDate]
			    )
				VALUES
				   (
					@ErrorNumber, 
					@ErrorSeverity, 
					@ErrorState, 
					@ErrorProcedure, 
					@ErrorMessage, 
					@ErrorLine, 
					@ErrorDate
				   )
				RETURN -1
			END
		END CATCH
END
GO

IF EXISTS
(
	SELECT name
	FROM sys.procedures
	WHERE name = 'sp_truncate_stg_cliente'
)
DROP PROC sp_truncate_stg_cliente
GO
CREATE PROC sp_truncate_stg_cliente
AS
BEGIN
	DECLARE @ErrorNumber INT
    DECLARE @ErrorSeverity INT
    DECLARE @ErrorState INT
    DECLARE @ErrorProcedure NVARCHAR(128)
    DECLARE @ErrorMessage NVARCHAR(4000)
    DECLARE @ErrorLine INT
    DECLARE @ErrorDate DATETIME

	BEGIN TRANSACTION
		BEGIN TRY
			TRUNCATE TABLE stg.cliente
			COMMIT TRANSACTION;
			RETURN 0
		END TRY
		BEGIN CATCH
			IF @@TRANCOUNT > 0
			BEGIN
				SELECT
					@ErrorNumber = ERROR_NUMBER(), 
					@ErrorSeverity = ERROR_SEVERITY(), 
					@ErrorState = ERROR_STATE(), 
					@ErrorProcedure = ERROR_PROCEDURE(), 
					@ErrorMessage = ERROR_MESSAGE(), 
					@ErrorLine = ERROR_LINE(), 
					@ErrorDate = GETDATE()
				
				ROLLBACK TRANSACTION;

				INSERT INTO [dbo].[tbl_error_usp]
			    (
				    [ErrorNumber]
				   ,[ErrorSeverity]
				   ,[ErrorState]
				   ,[ErrorProcedure]
				   ,[ErrorMessage]
				   ,[ErrorLine]
				   ,[ErrorDate]
			    )
				VALUES
				   (
					@ErrorNumber, 
					@ErrorSeverity, 
					@ErrorState, 
					@ErrorProcedure, 
					@ErrorMessage, 
					@ErrorLine, 
					@ErrorDate
				   )
				RETURN -1
			END
		END CATCH
END
GO

IF EXISTS
(
	SELECT name 
	FROM sys.procedures
	WHERE name = 'sp_truncate_stg_detalle_de_orden'
)
DROP PROC sp_truncate_stg_detalle_de_orden
GO
CREATE PROC sp_truncate_stg_detalle_de_orden
AS
BEGIN
	DECLARE @ErrorNumber INT
    DECLARE @ErrorSeverity INT
    DECLARE @ErrorState INT
    DECLARE @ErrorProcedure NVARCHAR(128)
    DECLARE @ErrorMessage NVARCHAR(4000)
    DECLARE @ErrorLine INT
    DECLARE @ErrorDate DATETIME

	BEGIN TRANSACTION
		BEGIN TRY
			TRUNCATE TABLE stg.detalle_de_orden
			COMMIT TRANSACTION;
			RETURN 0
		END TRY

		BEGIN CATCH
			IF @@TRANCOUNT > 0
				BEGIN
					SELECT 
						@ErrorNumber = ERROR_NUMBER(), 
						@ErrorSeverity = ERROR_SEVERITY(), 
						@ErrorState = ERROR_STATE(), 
						@ErrorProcedure = ERROR_PROCEDURE(), 
						@ErrorMessage = ERROR_MESSAGE(), 
						@ErrorLine = ERROR_LINE(), 
						@ErrorDate = GETDATE()

					ROLLBACK TRANSACTION

					INSERT INTO [dbo].[tbl_error_usp]
					(
						[ErrorNumber]
					   ,[ErrorSeverity]
					   ,[ErrorState]
					   ,[ErrorProcedure]
					   ,[ErrorMessage]
					   ,[ErrorLine]
					   ,[ErrorDate]
			        )
					VALUES
				    (
						@ErrorNumber, 
						@ErrorSeverity, 
						@ErrorState, 
						@ErrorProcedure, 
						@ErrorMessage, 
						@ErrorLine, 
						@ErrorDate
				    )
					RETURN -1
				END
		END CATCH
END
GO


IF EXISTS
(
	SELECT name 
	FROM sys.procedures
	WHERE name = 'sp_truncate_stg_distrito'
)
DROP PROC sp_truncate_stg_distrito
GO
CREATE PROC sp_truncate_stg_distrito
AS
BEGIN
	DECLARE @ErrorNumber INT
    DECLARE @ErrorSeverity INT
    DECLARE @ErrorState INT
    DECLARE @ErrorProcedure NVARCHAR(128)
    DECLARE @ErrorMessage NVARCHAR(4000)
    DECLARE @ErrorLine INT
    DECLARE @ErrorDate DATETIME

	BEGIN TRANSACTION
		BEGIN TRY
			TRUNCATE TABLE stg.distrito
			COMMIT TRANSACTION;
			RETURN 0
		END TRY

		BEGIN CATCH
			IF @@TRANCOUNT > 0
				BEGIN
					SELECT 
						@ErrorNumber = ERROR_NUMBER(), 
						@ErrorSeverity = ERROR_SEVERITY(), 
						@ErrorState = ERROR_STATE(), 
						@ErrorProcedure = ERROR_PROCEDURE(), 
						@ErrorMessage = ERROR_MESSAGE(), 
						@ErrorLine = ERROR_LINE(), 
						@ErrorDate = GETDATE()

					ROLLBACK TRANSACTION

					INSERT INTO [dbo].[tbl_error_usp]
					(
						[ErrorNumber]
					   ,[ErrorSeverity]
					   ,[ErrorState]
					   ,[ErrorProcedure]
					   ,[ErrorMessage]
					   ,[ErrorLine]
					   ,[ErrorDate]
			        )
					VALUES
				    (
						@ErrorNumber, 
						@ErrorSeverity, 
						@ErrorState, 
						@ErrorProcedure, 
						@ErrorMessage, 
						@ErrorLine, 
						@ErrorDate
				    )
					RETURN -1
				END
		END CATCH
END
GO


IF EXISTS
(
	SELECT name 
	FROM sys.procedures
	WHERE name = 'sp_truncate_stg_empleado'
)
DROP PROC sp_truncate_stg_empleado
GO
CREATE PROC sp_truncate_stg_empleado
AS
BEGIN
	DECLARE @ErrorNumber INT
    DECLARE @ErrorSeverity INT
    DECLARE @ErrorState INT
    DECLARE @ErrorProcedure NVARCHAR(128)
    DECLARE @ErrorMessage NVARCHAR(4000)
    DECLARE @ErrorLine INT
    DECLARE @ErrorDate DATETIME

	BEGIN TRANSACTION
		BEGIN TRY
			TRUNCATE TABLE stg.empleado
			COMMIT TRANSACTION;
			RETURN 0
		END TRY

		BEGIN CATCH
			IF @@TRANCOUNT > 0
				BEGIN
					SELECT 
						@ErrorNumber = ERROR_NUMBER(), 
						@ErrorSeverity = ERROR_SEVERITY(), 
						@ErrorState = ERROR_STATE(), 
						@ErrorProcedure = ERROR_PROCEDURE(), 
						@ErrorMessage = ERROR_MESSAGE(), 
						@ErrorLine = ERROR_LINE(), 
						@ErrorDate = GETDATE()

					ROLLBACK TRANSACTION

					INSERT INTO [dbo].[tbl_error_usp]
					(
						[ErrorNumber]
					   ,[ErrorSeverity]
					   ,[ErrorState]
					   ,[ErrorProcedure]
					   ,[ErrorMessage]
					   ,[ErrorLine]
					   ,[ErrorDate]
			        )
					VALUES
				    (
						@ErrorNumber, 
						@ErrorSeverity, 
						@ErrorState, 
						@ErrorProcedure, 
						@ErrorMessage, 
						@ErrorLine, 
						@ErrorDate
				    )
					RETURN -1
				END
		END CATCH
END
GO

	
IF EXISTS
(
	SELECT name 
	FROM sys.procedures
	WHERE name = 'sp_truncate_stg_orden'
)
DROP PROC sp_truncate_stg_orden
GO
CREATE PROC sp_truncate_stg_orden
AS
BEGIN
	DECLARE @ErrorNumber INT
    DECLARE @ErrorSeverity INT
    DECLARE @ErrorState INT
    DECLARE @ErrorProcedure NVARCHAR(128)
    DECLARE @ErrorMessage NVARCHAR(4000)
    DECLARE @ErrorLine INT
    DECLARE @ErrorDate DATETIME

	BEGIN TRANSACTION
		BEGIN TRY
			TRUNCATE TABLE stg.orden
			COMMIT TRANSACTION;
			RETURN 0
		END TRY

		BEGIN CATCH
			IF @@TRANCOUNT > 0
				BEGIN
					SELECT 
						@ErrorNumber = ERROR_NUMBER(), 
						@ErrorSeverity = ERROR_SEVERITY(), 
						@ErrorState = ERROR_STATE(), 
						@ErrorProcedure = ERROR_PROCEDURE(), 
						@ErrorMessage = ERROR_MESSAGE(), 
						@ErrorLine = ERROR_LINE(), 
						@ErrorDate = GETDATE()

					ROLLBACK TRANSACTION

					INSERT INTO [dbo].[tbl_error_usp]
					(
						[ErrorNumber]
					   ,[ErrorSeverity]
					   ,[ErrorState]
					   ,[ErrorProcedure]
					   ,[ErrorMessage]
					   ,[ErrorLine]
					   ,[ErrorDate]
			        )
					VALUES
				    (
						@ErrorNumber, 
						@ErrorSeverity, 
						@ErrorState, 
						@ErrorProcedure, 
						@ErrorMessage, 
						@ErrorLine, 
						@ErrorDate
				    )
					RETURN -1
				END
		END CATCH
END
GO


IF EXISTS
(
	SELECT name 
	FROM sys.procedures
	WHERE name = 'sp_truncate_stg_producto'
)
DROP PROC sp_truncate_stg_producto
GO
CREATE PROC sp_truncate_stg_producto
AS
BEGIN
	DECLARE @ErrorNumber INT
    DECLARE @ErrorSeverity INT
    DECLARE @ErrorState INT
    DECLARE @ErrorProcedure NVARCHAR(128)
    DECLARE @ErrorMessage NVARCHAR(4000)
    DECLARE @ErrorLine INT
    DECLARE @ErrorDate DATETIME

	BEGIN TRANSACTION
		BEGIN TRY
			TRUNCATE TABLE stg.producto
			COMMIT TRANSACTION;
			RETURN 0
		END TRY

		BEGIN CATCH
			IF @@TRANCOUNT > 0
				BEGIN
					SELECT 
						@ErrorNumber = ERROR_NUMBER(), 
						@ErrorSeverity = ERROR_SEVERITY(), 
						@ErrorState = ERROR_STATE(), 
						@ErrorProcedure = ERROR_PROCEDURE(), 
						@ErrorMessage = ERROR_MESSAGE(), 
						@ErrorLine = ERROR_LINE(), 
						@ErrorDate = GETDATE()

					ROLLBACK TRANSACTION

					INSERT INTO [dbo].[tbl_error_usp]
					(
						[ErrorNumber]
					   ,[ErrorSeverity]
					   ,[ErrorState]
					   ,[ErrorProcedure]
					   ,[ErrorMessage]
					   ,[ErrorLine]
					   ,[ErrorDate]
			        )
					VALUES
				    (
						@ErrorNumber, 
						@ErrorSeverity, 
						@ErrorState, 
						@ErrorProcedure, 
						@ErrorMessage, 
						@ErrorLine, 
						@ErrorDate
				    )
					RETURN -1
				END
		END CATCH
END
GO


IF EXISTS
(
	SELECT name 
	FROM sys.procedures
	WHERE name = 'sp_truncate_stg_proveedor'
)
DROP PROC sp_truncate_stg_proveedor
GO
CREATE PROC sp_truncate_stg_proveedor
AS
BEGIN
	DECLARE @ErrorNumber INT
    DECLARE @ErrorSeverity INT
    DECLARE @ErrorState INT
    DECLARE @ErrorProcedure NVARCHAR(128)
    DECLARE @ErrorMessage NVARCHAR(4000)
    DECLARE @ErrorLine INT
    DECLARE @ErrorDate DATETIME

	BEGIN TRANSACTION
		BEGIN TRY
			TRUNCATE TABLE stg.proveedor
			COMMIT TRANSACTION;
			RETURN 0
		END TRY

		BEGIN CATCH
			IF @@TRANCOUNT > 0
				BEGIN
					SELECT 
						@ErrorNumber = ERROR_NUMBER(), 
						@ErrorSeverity = ERROR_SEVERITY(), 
						@ErrorState = ERROR_STATE(), 
						@ErrorProcedure = ERROR_PROCEDURE(), 
						@ErrorMessage = ERROR_MESSAGE(), 
						@ErrorLine = ERROR_LINE(), 
						@ErrorDate = GETDATE()

					ROLLBACK TRANSACTION

					INSERT INTO [dbo].[tbl_error_usp]
					(
						[ErrorNumber]
					   ,[ErrorSeverity]
					   ,[ErrorState]
					   ,[ErrorProcedure]
					   ,[ErrorMessage]
					   ,[ErrorLine]
					   ,[ErrorDate]
			        )
					VALUES
				    (
						@ErrorNumber, 
						@ErrorSeverity, 
						@ErrorState, 
						@ErrorProcedure, 
						@ErrorMessage, 
						@ErrorLine, 
						@ErrorDate
				    )
					RETURN -1
				END
		END CATCH
END
GO

