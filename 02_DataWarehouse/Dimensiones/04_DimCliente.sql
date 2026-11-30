-- Proyecto 3 - Bases de Datos II
-- Dimension Cliente - SCD Tipo 2

USE BikeStores_DW;
GO

IF OBJECT_ID('dim.DimCliente', 'U') IS NULL
BEGIN
    CREATE TABLE dim.DimCliente (
        ClienteKey INT IDENTITY(1,1) NOT NULL,
        ClienteID INT NOT NULL,
        NombreCompleto VARCHAR(511) NOT NULL,
        Telefono VARCHAR(25) NULL,
        Correo VARCHAR(255) NOT NULL,
        Direccion VARCHAR(255) NULL,
        Ciudad VARCHAR(50) NULL,
        Estado VARCHAR(25) NULL,
        CodigoPostal VARCHAR(5) NULL,

        -- Control de versiones SCD2
        FechaInicio DATETIME2(0) NOT NULL,
        FechaFin DATETIME2(0) NULL,
        EsActual BIT NOT NULL DEFAULT 1,

        CONSTRAINT PK_DimCliente
            PRIMARY KEY (ClienteKey),

        CONSTRAINT CK_DimCliente_Fechas
            CHECK (
                FechaFin IS NULL
                OR FechaFin > FechaInicio
            ),

        CONSTRAINT CK_DimCliente_Vigencia
            CHECK (
                (EsActual = 1 AND FechaFin IS NULL)
                OR
                (EsActual = 0 AND FechaFin IS NOT NULL)
            )
    );

    -- Solo una version actual por cliente
    CREATE UNIQUE INDEX UX_DimCliente_Actual
        ON dim.DimCliente (ClienteID)
        WHERE EsActual = 1;

    PRINT 'DimCliente creada correctamente.';
END
ELSE
BEGIN
    PRINT 'DimCliente ya existe.';
END;
GO