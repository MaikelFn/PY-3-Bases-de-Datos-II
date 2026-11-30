-- Proyecto 3 - Bases de Datos II
-- Creacion del Data Warehouse

USE master;
GO

IF DB_ID('BikeStores_DW') IS NULL
BEGIN
    CREATE DATABASE BikeStores_DW;
    PRINT 'Data Warehouse creado correctamente.';
END
ELSE
BEGIN
    PRINT 'El Data Warehouse ya existe.';
END;
GO

USE BikeStores_DW;
GO

-- Esquema de dimensiones
IF SCHEMA_ID('dim') IS NULL
    EXEC('CREATE SCHEMA dim');
GO

-- Esquema de tablas de hechos
IF SCHEMA_ID('fact') IS NULL
    EXEC('CREATE SCHEMA fact');
GO

-- Esquema de datos intermedios
IF SCHEMA_ID('stg') IS NULL
    EXEC('CREATE SCHEMA stg');
GO

-- Esquema de control del ETL
IF SCHEMA_ID('etl') IS NULL
    EXEC('CREATE SCHEMA etl');
GO