-- Proyecto 3 - Bases de Datos II
-- Tabla de hechos de inventario

USE BikeStores_DW;
GO

IF OBJECT_ID('fact.FactInventario', 'U') IS NULL
BEGIN
    CREATE TABLE fact.FactInventario (

        -- Identificador del registro
        InventarioKey INT IDENTITY(1,1) NOT NULL,

        -- Identificadores dimensionales
        ProductoKey INT NOT NULL,
        SucursalKey INT NOT NULL,
        FechaKey INT NOT NULL,

        -- Medida de inventario
        CantidadDisponible INT NOT NULL,

        -- Clave primaria
        CONSTRAINT PK_FactInventario
            PRIMARY KEY (InventarioKey),

        -- Evitar capturas duplicadas
        CONSTRAINT UQ_FactInventario_Captura
            UNIQUE (ProductoKey, SucursalKey, FechaKey),

        -- Relaciones dimensionales
        CONSTRAINT FK_FactInventario_Producto
            FOREIGN KEY (ProductoKey)
            REFERENCES dim.DimProducto (ProductoKey),

        CONSTRAINT FK_FactInventario_Sucursal
            FOREIGN KEY (SucursalKey)
            REFERENCES dim.DimSucursal (SucursalKey),

        CONSTRAINT FK_FactInventario_Fecha
            FOREIGN KEY (FechaKey)
            REFERENCES dim.DimFecha (FechaKey),

        -- Validacion de existencias
        CONSTRAINT CK_FactInventario_Cantidad
            CHECK (CantidadDisponible >= 0)
    );

    PRINT 'FactInventario creada correctamente.';
END
ELSE
BEGIN
    PRINT 'FactInventario ya existe.';
END;
GO