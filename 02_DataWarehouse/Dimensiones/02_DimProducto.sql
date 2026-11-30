-- Proyecto 3 - Bases de Datos II
-- Dimension Producto - SCD Tipo 1

USE BikeStores_DW;
GO

IF OBJECT_ID('dim.DimProducto', 'U') IS NULL
BEGIN
    CREATE TABLE dim.DimProducto (
        ProductoKey INT IDENTITY(1,1) NOT NULL,
        ProductoID INT NOT NULL,
        NombreProducto VARCHAR(255) NOT NULL,
        MarcaID INT NOT NULL,
        NombreMarca VARCHAR(255) NOT NULL,
        CategoriaID INT NOT NULL,
        NombreCategoria VARCHAR(255) NOT NULL,
        AnioModelo SMALLINT NOT NULL,
        PrecioLista DECIMAL(10,2) NOT NULL,

        CONSTRAINT PK_DimProducto
            PRIMARY KEY (ProductoKey),

        CONSTRAINT UQ_DimProducto_ProductoID
            UNIQUE (ProductoID),

        CONSTRAINT CK_DimProducto_PrecioLista
            CHECK (PrecioLista >= 0)
    );

    PRINT 'DimProducto creada correctamente.';
END
ELSE
BEGIN
    PRINT 'DimProducto ya existe.';
END;
GO