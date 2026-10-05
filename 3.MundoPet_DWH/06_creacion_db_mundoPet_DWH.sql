USE master
GO

IF EXISTS(
	SELECT name
	FROM sysdatabases
	WHERE name = 'MundoPet_DWH'
)
DROP DATABASE MundoPet_DWH
GO
CREATE DATABASE MundoPet_DWH
ON PRIMARY
(
	NAME = 'mundoPet_DWH-dat',
	FILENAME = 'C:\db\mundoPet_DWH-dat.mdf',
	SIZE = 40MB,
	MAXSIZE = 60MB,
	FILEGROWTH = 10MB
)

LOG ON
(
	NAME = 'C:\db\mundoPet_DWH-log',
	FILENAME = 'C:\db\mundoPet_DWH-log.ldf',
	SIZE = 30MB,
	FILEGROWTH = 10%
)