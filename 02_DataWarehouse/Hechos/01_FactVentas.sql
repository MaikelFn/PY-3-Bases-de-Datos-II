-- Proyecto 3 - Bases de Datos II
-- Tabla de hechos de ventas

USE BikeStores_DW;
GO

IF OBJECT_ID('fact.FactVentas', 'U') IS NULL
BEGIN
    CREATE TABLE fact.FactVentas (

        -- Identificador de la venta
        VentaKey INT IDENTITY(1,1) NOT NULL,

        -- Identificadores dimensionales
        OrdenKey INT NOT NULL,
        ItemID INT NOT NULL,
        ProductoKey INT NOT NULL,
        ClienteKey INT NOT NULL,
        EmpleadoKey INT NOT NULL,
        SucursalKey INT NOT NULL,

        -- Dimensiones temporales
        FechaOrdenKey INT NOT NULL,
        FechaRequeridaKey INT NOT NULL,
        FechaEnvioKey INT NULL,

        -- Medidas
        Cantidad INT NOT NULL,
        PrecioUnitario DECIMAL(10,2) NOT NULL,
        PorcentajeDescuento DECIMAL(4,2) NOT NULL,
        VentaBruta DECIMAL(19,4) NOT NULL,
        MontoDescuento DECIMAL(19,4) NOT NULL,
        VentaNeta DECIMAL(19,4) NOT NULL,

        -- Clave primaria
        CONSTRAINT PK_FactVentas
            PRIMARY KEY (VentaKey),

        -- Evitar detalles duplicados
        CONSTRAINT UQ_FactVentas_OrdenItem
            UNIQUE (OrdenKey, ItemID),

        -- Relaciones dimensionales
        CONSTRAINT FK_FactVentas_Orden
            FOREIGN KEY (OrdenKey)
            REFERENCES dim.DimOrden (OrdenKey),

        CONSTRAINT FK_FactVentas_Producto
            FOREIGN KEY (ProductoKey)
            REFERENCES dim.DimProducto (ProductoKey),

        CONSTRAINT FK_FactVentas_Cliente
            FOREIGN KEY (ClienteKey)
            REFERENCES dim.DimCliente (ClienteKey),

        CONSTRAINT FK_FactVentas_Empleado
            FOREIGN KEY (EmpleadoKey)
            REFERENCES dim.DimEmpleado (EmpleadoKey),

        CONSTRAINT FK_FactVentas_Sucursal
            FOREIGN KEY (SucursalKey)
            REFERENCES dim.DimSucursal (SucursalKey),

        CONSTRAINT FK_FactVentas_FechaOrden
            FOREIGN KEY (FechaOrdenKey)
            REFERENCES dim.DimFecha (FechaKey),

        CONSTRAINT FK_FactVentas_FechaRequerida
            FOREIGN KEY (FechaRequeridaKey)
            REFERENCES dim.DimFecha (FechaKey),

        CONSTRAINT FK_FactVentas_FechaEnvio
            FOREIGN KEY (FechaEnvioKey)
            REFERENCES dim.DimFecha (FechaKey),

        -- Validaciones de medidas
        CONSTRAINT CK_FactVentas_Cantidad
            CHECK (Cantidad > 0),

        CONSTRAINT CK_FactVentas_Precio
            CHECK (PrecioUnitario >= 0),

        CONSTRAINT CK_FactVentas_Descuento
            CHECK (PorcentajeDescuento BETWEEN 0 AND 1),

        CONSTRAINT CK_FactVentas_VentaBruta
            CHECK (VentaBruta >= 0),

        CONSTRAINT CK_FactVentas_MontoDescuento
            CHECK (MontoDescuento BETWEEN 0 AND VentaBruta),

        CONSTRAINT CK_FactVentas_VentaNeta
            CHECK (
                VentaNeta = VentaBruta - MontoDescuento
            )
    );

    PRINT 'FactVentas creada correctamente.';
END
ELSE
BEGIN
    PRINT 'FactVentas ya existe.';
END;
GO