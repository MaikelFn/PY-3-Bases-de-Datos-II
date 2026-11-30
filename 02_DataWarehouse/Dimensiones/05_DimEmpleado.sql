-- Proyecto 3 - Bases de Datos II
-- Dimension Empleado - SCD Tipo 2

USE BikeStores_DW;
GO

IF OBJECT_ID('dim.DimEmpleado', 'U') IS NULL
BEGIN
    CREATE TABLE dim.DimEmpleado (
        EmpleadoKey INT IDENTITY(1,1) NOT NULL,
        EmpleadoID INT NOT NULL,
        NombreCompleto VARCHAR(101) NOT NULL,
        Correo VARCHAR(255) NOT NULL,
        Telefono VARCHAR(25) NULL,
        Activo BIT NOT NULL,
        SucursalID INT NOT NULL,
        GerenteID INT NULL,

        -- Control de versiones SCD2
        FechaInicio DATETIME2(0) NOT NULL,
        FechaFin DATETIME2(0) NULL,
        EsActual BIT NOT NULL DEFAULT 1,

        CONSTRAINT PK_DimEmpleado
            PRIMARY KEY (EmpleadoKey),

        CONSTRAINT CK_DimEmpleado_Fechas
            CHECK (
                FechaFin IS NULL
                OR FechaFin > FechaInicio
            ),

        CONSTRAINT CK_DimEmpleado_Vigencia
            CHECK (
                (EsActual = 1 AND FechaFin IS NULL)
                OR
                (EsActual = 0 AND FechaFin IS NOT NULL)
            )
    );

    -- Solo una version actual por empleado
    CREATE UNIQUE INDEX UX_DimEmpleado_Actual
        ON dim.DimEmpleado (EmpleadoID)
        WHERE EsActual = 1;

    PRINT 'DimEmpleado creada correctamente.';
END
ELSE
BEGIN
    PRINT 'DimEmpleado ya existe.';
END;
GO