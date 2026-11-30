USE master;
GO

IF DB_ID('BikeStores') IS NULL
BEGIN
    CREATE DATABASE BikeStores;
    PRINT 'Base de datos BikeStores creada correctamente.';
END
ELSE
BEGIN
    PRINT 'La base de datos BikeStores ya existe.';
END;
GO