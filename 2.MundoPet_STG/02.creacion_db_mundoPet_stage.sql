-------------------------------------------
-- Verificacion
-------------------------------------------

USE master
GO

IF EXISTS(
	SELECT name 
	FROM sysdatabases
	WHERE name = 'MundoPet_Stage'
)
DROP DATABASE MundoPet_Stage
GO
CREATE DATABASE MundoPet_Stage
ON PRIMARY
(
	NAME = 'mundoPet_stage-dat',
	FILENAME = 'C:\db\mundoPet_stage-dat.mdf',
	SIZE = 30MB,
	MAXSIZE = 50MB,
	FILEGROWTH = 10MB


)

LOG ON
(
	NAME = 'mundoPet_stage-log',
	FILENAME = 'C:\db\mundoPet_stage-log.ldf',
	SIZE = 10MB,
	FILEGROWTH = 10%
)