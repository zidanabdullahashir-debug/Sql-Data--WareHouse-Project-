--Create Database 'DataWarehouse'
USE master;
GO

--Drop and Recreate the 'DataWarehouse' database
IF Exists (Select 1 from sys.databases WHERE name ='Datawarehouse')
BEGIN
ALTER DATABASE Datawarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE Datawarehouse;
END;
GO

--Create the 'DataWarehouse' database
CREATE DATABASE  DATAWAREHOUSE;
GO

Use DATAWAREHOUSE;
GO

--Create schemas

Create schema Bronze;
GO

Create schema Silver;
GO

Create schema Gold;
GO
