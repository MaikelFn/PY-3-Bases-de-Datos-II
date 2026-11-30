-- Proyecto 3 - Bases de Datos II
-- Dimension Orden - SCD Tipo 1

USE BikeStores_DW;
GO

IF OBJECT_ID('dim.DimOrden', 'U') IS NULL
BEGIN
    CREATE TABLE dim.DimOrden (
        OrdenKey INT IDENTITY(1,1) NOT NULL,
        OrdenID INT NOT NULL,
        EstadoID TINYINT NOT NULL,
        NombreEstado VARCHAR(20) NOT NULL,

        CONSTRAINT PK_DimOrden
            PRIMARY KEY (OrdenKey),

        CONSTRAINT UQ_DimOrden_OrdenID
            UNIQUE (OrdenID),

        CONSTRAINT CK_DimOrden_Estado
            CHECK (EstadoID BETWEEN 1 AND 4)
    );

    PRINT 'DimOrden creada correctamente.';
END
ELSE
BEGIN
    PRINT 'DimOrden ya existe.';
END;
GO