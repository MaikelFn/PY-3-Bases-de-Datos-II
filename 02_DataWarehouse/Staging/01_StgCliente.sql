-- Proyecto 3 - Bases de Datos II
-- Tabla intermedia para carga SCD2 de clientes

USE BikeStores_DW;
GO

IF OBJECT_ID('stg.StgCliente', 'U') IS NULL
BEGIN
    CREATE TABLE stg.StgCliente (
        ClienteID INT NOT NULL,
        NombreCompleto VARCHAR(511) NOT NULL,
        Telefono VARCHAR(25) NULL,
        Correo VARCHAR(255) NOT NULL,
        Direccion VARCHAR(255) NULL,
        Ciudad VARCHAR(50) NULL,
        Estado VARCHAR(25) NULL,
        CodigoPostal VARCHAR(5) NULL,

        CONSTRAINT PK_StgCliente
            PRIMARY KEY (ClienteID)
    );

    PRINT 'StgCliente creada correctamente.';
END
ELSE
BEGIN
    PRINT 'StgCliente ya existe.';
END;
GO