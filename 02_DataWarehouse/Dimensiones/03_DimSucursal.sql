-- Proyecto 3 - Bases de Datos II
-- Dimension Sucursal - SCD Tipo 1

USE BikeStores_DW;
GO

IF OBJECT_ID('dim.DimSucursal', 'U') IS NULL
BEGIN
    CREATE TABLE dim.DimSucursal (
        SucursalKey INT IDENTITY(1,1) NOT NULL,
        SucursalID INT NOT NULL,
        NombreSucursal VARCHAR(255) NOT NULL,
        Telefono VARCHAR(25) NULL,
        Correo VARCHAR(255) NULL,
        Direccion VARCHAR(255) NULL,
        Ciudad VARCHAR(255) NULL,
        Estado VARCHAR(10) NULL,
        CodigoPostal VARCHAR(5) NULL,

        CONSTRAINT PK_DimSucursal
            PRIMARY KEY (SucursalKey),

        CONSTRAINT UQ_DimSucursal_SucursalID
            UNIQUE (SucursalID)
    );

    PRINT 'DimSucursal creada correctamente.';
END
ELSE
BEGIN
    PRINT 'DimSucursal ya existe.';
END;
GO