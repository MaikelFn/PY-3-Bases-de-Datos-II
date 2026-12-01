USE BikeStores_DW;
GO

IF OBJECT_ID('stg.StgInventario', 'U') IS NULL
BEGIN
    CREATE TABLE stg.StgInventario (
        ProductoID INT NOT NULL,
        SucursalID INT NOT NULL,
        CantidadDisponible INT NOT NULL,

        CONSTRAINT PK_StgInventario
            PRIMARY KEY (ProductoID, SucursalID),

        CONSTRAINT CK_StgInventario_Cantidad
            CHECK (CantidadDisponible >= 0)
    );

    PRINT 'Tabla stg.StgInventario creada correctamente.';
END
ELSE
BEGIN
    PRINT 'La tabla stg.StgInventario ya existe.';
END;
GO