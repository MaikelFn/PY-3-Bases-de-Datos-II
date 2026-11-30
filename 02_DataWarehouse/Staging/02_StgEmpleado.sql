USE BikeStores_DW;
GO

IF OBJECT_ID('stg.StgEmpleado', 'U') IS NULL
BEGIN
    CREATE TABLE stg.StgEmpleado (
        EmpleadoID INT NOT NULL,
        NombreCompleto VARCHAR(101) NOT NULL,
        Correo VARCHAR(255) NOT NULL,
        Telefono VARCHAR(25) NULL,
        Activo BIT NOT NULL,
        SucursalID INT NOT NULL,
        GerenteID INT NULL,

        CONSTRAINT PK_StgEmpleado
            PRIMARY KEY (EmpleadoID)
    );

    PRINT 'Tabla stg.StgEmpleado creada correctamente.';
END
ELSE
BEGIN
    PRINT 'La tabla stg.StgEmpleado ya existe.';
END;
GO