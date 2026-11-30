-- Proyecto 3 - Bases de Datos II
-- Dimension de fecha

USE BikeStores_DW;
GO

IF OBJECT_ID('dim.DimFecha', 'U') IS NULL
BEGIN
    CREATE TABLE dim.DimFecha (
        FechaKey INT NOT NULL,
        Fecha DATE NOT NULL,
        Dia TINYINT NOT NULL,
        DiaSemana TINYINT NOT NULL,
        NombreDia VARCHAR(10) NOT NULL,
        Mes TINYINT NOT NULL,
        NombreMes VARCHAR(15) NOT NULL,
        Trimestre TINYINT NOT NULL,
        Semestre TINYINT NOT NULL,
        Anio SMALLINT NOT NULL,
        EsFinSemana BIT NOT NULL,

        CONSTRAINT PK_DimFecha
            PRIMARY KEY (FechaKey),

        CONSTRAINT UQ_DimFecha_Fecha
            UNIQUE (Fecha),

        CONSTRAINT CK_DimFecha_Dia
            CHECK (Dia BETWEEN 1 AND 31),

        CONSTRAINT CK_DimFecha_DiaSemana
            CHECK (DiaSemana BETWEEN 1 AND 7),

        CONSTRAINT CK_DimFecha_Mes
            CHECK (Mes BETWEEN 1 AND 12),

        CONSTRAINT CK_DimFecha_Trimestre
            CHECK (Trimestre BETWEEN 1 AND 4),

        CONSTRAINT CK_DimFecha_Semestre
            CHECK (Semestre BETWEEN 1 AND 2)
    );

    PRINT 'DimFecha creada correctamente.';
END
ELSE
BEGIN
    PRINT 'DimFecha ya existe.';
END;
GO