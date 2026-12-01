USE BikeStores_DW;
GO

IF OBJECT_ID('stg.StgVentas', 'U') IS NULL
BEGIN
    CREATE TABLE stg.StgVentas (
        OrdenID INT NOT NULL,
        ItemID INT NOT NULL,
        ProductoID INT NOT NULL,
        ClienteID INT NULL,
        EmpleadoID INT NOT NULL,
        SucursalID INT NOT NULL,

        FechaOrden DATE NOT NULL,
        FechaRequerida DATE NOT NULL,
        FechaEnvio DATE NULL,

        Cantidad INT NOT NULL,
        PrecioUnitario DECIMAL(10, 2) NOT NULL,
        PorcentajeDescuento DECIMAL(4, 2) NOT NULL,

        CONSTRAINT PK_StgVentas
            PRIMARY KEY (OrdenID, ItemID),

        CONSTRAINT CK_StgVentas_Cantidad
            CHECK (Cantidad > 0),

        CONSTRAINT CK_StgVentas_PrecioUnitario
            CHECK (PrecioUnitario >= 0),

        CONSTRAINT CK_StgVentas_Descuento
            CHECK (PorcentajeDescuento BETWEEN 0 AND 1)
    );

    PRINT 'Tabla stg.StgVentas creada correctamente.';
END
ELSE
BEGIN
    PRINT 'La tabla stg.StgVentas ya existe.';
END;
GO