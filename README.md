# Proyecto 3 — Bases de Datos II | BikeStores BI

Solución de inteligencia de negocios para BikeStores, desarrollada con SQL Server, SQL Server Integration Services (SSIS), SQL Server Analysis Services (SSAS) y Power BI.

**Tecnológico de Costa Rica — Ingeniería en Computación, sede Limón**  
**Estado al 2 de diciembre de 2026:** Data Warehouse y ETL implementados, probados y desplegados en SSISDB en el entorno de desarrollo. El orquestador, el cubo y los dashboards están pendientes.

## 1. Objetivo

Centralizar los datos operacionales de BikeStores en un Data Warehouse que permita analizar ventas, descuentos, órdenes, productos, clientes, empleados, sucursales y existencias. La solución utiliza cargas ETL incrementales, dimensiones históricas y capturas diarias de inventario.

## 2. Estado del proyecto

| Componente | Estado |
|---|---|
| Base de datos operacional | Configurada y validada |
| Diseño e implementación del Data Warehouse | Completado |
| Seis dimensiones y dos tablas de hechos | Completado |
| Cuatro tablas de staging | Completado |
| Nueve paquetes SSIS | Completado |
| Control de concurrencia y propagación de errores | Probado localmente |
| Despliegue en SSISDB | Completado y probado en la instancia DEV |
| Job de SQL Server Agent | Pendiente |
| Cubo OLAP | Pendiente |
| Dashboard de ventas | Pendiente |
| Dashboard de inventario | Pendiente |
| Documentación final y validación en otro equipo | Pendiente |

El último commit de implementación del ETL es `a969369`. El despliegue en el servidor es un estado local y no se transfiere mediante Git.

## 3. Arquitectura

```mermaid
flowchart TD
    A["BikeStores — OLTP"] --> B["SSIS — extracción y transformación"]
    B --> C["Staging"]
    C --> D["BikeStores_DW — dimensiones y hechos"]
    B --> D
    E["SSISDB — 00_ETL_Principal"] --> B
    F["SQL Server Agent — pendiente"] -.-> E
    D -.-> G["SSAS — cubo OLAP pendiente"]
    D -.-> H["Power BI — dashboard de ventas pendiente"]
    D -.-> I["Power BI — dashboard de inventario pendiente"]
```

Las líneas discontinuas representan componentes pendientes. Algunas dimensiones se cargan directamente al DW sin staging. Los dashboards deberán consultar el Data Warehouse.

## 4. Requisitos del entorno

| Herramienta | Configuración de referencia |
|---|---|
| SQL Server | 2025 Enterprise Developer, instancia DEV |
| SQL Server Management Studio | 22.11.3 |
| Visual Studio | Community 2022, 17.14.23 |
| Extensión SSIS | SQL Server Integration Services Projects 2022+, versión 2.2 |
| Integration Services | 17.0 |
| Controlador OLE DB | Microsoft OLE DB Driver 19 for SQL Server |
| SQL Server Agent | Instalado y disponible |
| SSAS | SQL Server 2025, modo multidimensional (para la fase pendiente) |
| Extensión SSAS | Microsoft Analysis Services Projects, versión 4.0.0 |
| Power BI Desktop | Instalado para la fase de dashboards |
| Git | Disponible desde PowerShell |

Se recomienda reproducir el entorno de referencia. Si se utiliza otra versión de SQL Server o de SSIS, verificar la compatibilidad del proyecto antes de cambiar `TargetServerVersion` o recompilar.

### 4.1. Servicios

En PowerShell, para la instancia DEV:

```powershell
Get-Service -Name 'MSSQL$DEV','SQLAgent$DEV','MsDtsServer170' |
    Select-Object Name, DisplayName, Status
```

Los tres servicios deben aparecer en `Running`. Adaptar los nombres si se utiliza otra instancia o versión. Para el cubo, verificar también el servicio `MSOLAP$DEV` cuando corresponda.

### 4.2. Conexión a SQL Server

| Propiedad | Valor de referencia |
|---|---|
| Tipo de servidor | Database Engine |
| Servidor | `localhost\DEV` |
| Autenticación | Windows Authentication |
| Cifrado | Obligatorio |
| Confiar en certificado del servidor | Sí, únicamente en desarrollo local |

No se necesitan contraseñas almacenadas en Git. En un entorno de producción, utilizar un certificado confiable en lugar de omitir su validación.

## 5. Estructura del repositorio

```text
PY-3-Bases-de-Datos-II/
├── 01_BaseDatosOrigen/
│   ├── 01_CrearBikeStores.sql
│   ├── 02_CrearTablas.sql          # Obtener del proveedor; ignorado por Git
│   └── 03_CargarDatos.sql          # Obtener del proveedor; ignorado por Git
├── 02_DataWarehouse/
│   ├── 01_CrearDataWarehouse.sql
│   ├── Dimensiones/
│   │   ├── 01_DimFecha.sql
│   │   ├── 02_DimProducto.sql
│   │   ├── 03_DimSucursal.sql
│   │   ├── 04_DimCliente.sql
│   │   ├── 05_DimEmpleado.sql
│   │   └── 06_DimOrden.sql
│   ├── Hechos/
│   │   ├── 01_FactVentas.sql
│   │   └── 02_FactInventario.sql
│   └── Staging/
│       ├── 01_StgCliente.sql
│       ├── 02_StgEmpleado.sql
│       ├── 03_StgVentas.sql
│       └── 04_StgInventario.sql
├── 03_ETL/
│   └── BikeStores_ETL/
│       ├── BikeStores_ETL.sln
│       ├── BikeStores_ETL.dtproj
│       ├── Project.params
│       ├── CM_Origen_BikeStores.conmgr
│       ├── CM_Destino_DW.conmgr
│       ├── 00_ETL_Principal.dtsx
│       ├── 01_DimFecha.dtsx
│       ├── 02_DimProducto.dtsx
│       ├── 03_DimSucursal.dtsx
│       ├── 04_DimCliente.dtsx
│       ├── 05_DimEmpleado.dtsx
│       ├── 06_DimOrden.dtsx
│       ├── 07_FactVentas.dtsx
│       └── 08_FactInventario.dtsx
├── .gitignore
└── README.md
```

Se muestran los componentes principales, no todos los archivos auxiliares de Visual Studio. Las carpetas de orquestación, cubo y dashboards se crearán cuando se implementen esas fases. No versionar archivos de compilación (`bin`, `obj`, `.ispac`), respaldos de bases de datos ni credenciales.

## 6. Instalación desde cero

### 6.1. Obtener el repositorio

```powershell
git clone https://github.com/MaikelFn/PY-3-Bases-de-Datos-II.git
Set-Location PY-3-Bases-de-Datos-II
```

Si ya se tiene el repositorio, actualizar la rama `main` desde su carpeta raíz, asegurándose primero de que no existan cambios locales sin guardar:

```powershell
git status
git pull --ff-only origin main
```

### 6.2. Preparar BikeStores

La base operacional proviene del ejemplo oficial del sitio SQL Server Tutorial:

- https://www.sqlservertutorial.net/getting-started/sql-server-sample-database/

Descargar los scripts de creación de tablas y carga de datos desde el proveedor original. No están incluidos en Git porque no se ha confirmado el permiso de redistribución. Conservar sus avisos de autoría.

Para una instalación nueva:

1. En SSMS, ejecutar `01_BaseDatosOrigen/01_CrearBikeStores.sql`.
2. Guardar el script original de creación de objetos como `01_BaseDatosOrigen/02_CrearTablas.sql` y el de carga como `01_BaseDatosOrigen/03_CargarDatos.sql`, localmente.
3. Si el script de tablas incluye `CREATE DATABASE BikeStores;`, sustituir esa instrucción por `USE BikeStores;`, dado que la base ya fue creada en el paso 1. Revisar el contexto de base de datos antes de ejecutar.
4. Ejecutar `02_CrearTablas.sql` y después `03_CargarDatos.sql` en SSMS.

**Si BikeStores ya existe y está cargada, no repetir estos scripts.** Verificar los datos existentes. No eliminar bases de otros proyectos, como BikeStores_Central o las bases de sucursales.

Conteos de referencia del conjunto de datos original:

| Tabla | Registros |
|---|---:|
| production.brands | 9 |
| production.categories | 7 |
| production.products | 321 |
| production.stocks | 939 |
| sales.customers | 1445 |
| sales.orders | 1615 |
| sales.order_items | 4722 |
| sales.staffs | 10 |
| sales.stores | 3 |

### 6.3. Crear el Data Warehouse

Ejecutar los scripts en este orden, utilizando la instancia de destino:

1. `02_DataWarehouse/01_CrearDataWarehouse.sql`.
2. Todos los scripts de `02_DataWarehouse/Dimensiones/`, en orden numérico (01 a 06).
3. Todos los scripts de `02_DataWarehouse/Hechos/`, en orden numérico (01 a 02).
4. Todos los scripts de `02_DataWarehouse/Staging/`, en orden numérico (01 a 04).

La base se llama `BikeStores_DW` y utiliza los esquemas `dim`, `fact`, `stg` y `etl`. No ejecutar scripts de recreación sobre una base con información histórica sin revisar previamente su contenido y conservar un respaldo.

## 7. Modelo dimensional

| Dimensión | Clave sustituta | Estrategia | Contenido |
|---|---|---|---|
| DimFecha | FechaKey | Calendario incremental | Día, mes, trimestre, semestre, año y fin de semana |
| DimProducto | ProductoKey | SCD1 | Producto, marca, categoría, año modelo y precio de lista |
| DimSucursal | SucursalKey | SCD1 | Sucursal, contacto y ubicación |
| DimCliente | ClienteKey | SCD2 | Nombre completo, contacto, ubicación y vigencia |
| DimEmpleado | EmpleadoKey | SCD2 | Nombre completo, contacto, estado laboral, sucursal, gerente y vigencia |
| DimOrden | OrdenKey | SCD1 | Identificador y estado de la orden |

SCD1 actualiza los atributos sin crear una nueva versión. SCD2 conserva las versiones históricas mediante `FechaInicio`, `FechaFin` y `EsActual`. Los índices únicos filtrados garantizan una sola versión actual por identificador natural. `DimFecha` utiliza claves enteras AAAAMMDD.

### 7.1. FactVentas

Granularidad: una fila por línea de orden (`OrdenKey`, `ItemID`). Relaciona productos, clientes, empleados, sucursales, órdenes y tres roles de fecha: orden, requerida y envío. La fecha de envío puede ser nula.

| Medida | Definición |
|---|---|
| Cantidad | Unidades de la línea |
| PrecioUnitario | Precio de lista de la línea de orden |
| PorcentajeDescuento | Fracción de descuento entre 0 y 1 |
| VentaBruta | Cantidad × PrecioUnitario |
| MontoDescuento | VentaBruta × PorcentajeDescuento |
| VentaNeta | VentaBruta − MontoDescuento |
| Cantidad de órdenes/facturas | Conteo distinto de OrdenKey; la orden es el sustituto de factura disponible en el origen |

Los importes calculados conservan cuatro decimales. Se cargan todas las órdenes. Para los indicadores de ventas efectivas se propone utilizar `DimOrden.EstadoID = 4` (Completada). Los demás estados permanecen disponibles para análisis.

### 7.2. FactInventario

Granularidad: una fila por producto, sucursal y fecha de captura. La combinación `ProductoKey`, `SucursalKey`, `FechaKey` es única.

- Una segunda ejecución durante el mismo día actualiza existencias existentes e inserta nuevas combinaciones sin duplicar filas.
- Una ejecución en otro día crea una nueva captura y conserva las anteriores.
- Para mostrar inventario actual, utilizar la última fecha de captura disponible, no sumar existencias entre fechas.
- El origen no aporta historial previo de inventario; el historial comienza con la primera captura efectiva.

## 8. Proyecto ETL en SSIS

### 8.1. Abrir y configurar

Abrir `03_ETL/BikeStores_ETL/BikeStores_ETL.sln` en Visual Studio. No crear una solución nueva.

En las propiedades del proyecto:

- `TargetServerVersion`: SQL Server 2025.
- `ProtectionLevel`: DontSaveSensitive.
- Configuración de compilación: Development.

En `Project.params` verificar o adaptar:

| Parámetro | Tipo | Valor de referencia |
|---|---|---|
| ServidorOrigen | String | `localhost\DEV` |
| BaseDatosOrigen | String | BikeStores |
| ServidorDestino | String | `localhost\DEV` |
| BaseDatosDestino | String | BikeStores_DW |

Todos se definieron como no sensibles y no obligatorios, con valores predeterminados. Cambiar los servidores si el equipo utiliza otra instancia. Las conexiones emplean expresiones sobre estos parámetros y autenticación integrada.

| Connection Manager | Alcance | RetainSameConnection |
|---|---|---|
| CM_Origen_BikeStores | Proyecto | False |
| CM_Destino_DW | Proyecto | False |
| CM_Bloqueo_ETL | Paquete principal | True |

No cambiar la persistencia de la conexión de bloqueo. Se necesita la misma sesión SQL para adquirir y liberar el bloqueo exclusivo. Comprobar las conexiones antes de ejecutar, especialmente si se trabaja en otro equipo.

### 8.2. Paquetes y orden de ejecución

| Paquete | Responsabilidad |
|---|---|
| 00_ETL_Principal | Coordinar las cargas y controlar concurrencia y errores |
| 01_DimFecha | Generar y ampliar el calendario |
| 02_DimProducto | Insertar y actualizar productos, marcas y categorías |
| 03_DimSucursal | Insertar y actualizar sucursales |
| 04_DimCliente | Mantener historial de clientes mediante SCD2 |
| 05_DimEmpleado | Mantener historial de empleados mediante SCD2 |
| 06_DimOrden | Mantener estados de órdenes mediante SCD1 |
| 07_FactVentas | Cargar líneas de órdenes y resolver claves dimensionales |
| 08_FactInventario | Mantener capturas diarias de existencias |

```mermaid
flowchart TD
    L[SQL_Adquirir_Bloqueo] --> A[01_DimFecha]
    A --> B[02_DimProducto]
    B --> C[03_DimSucursal]
    C --> D[04_DimCliente]
    D --> E[05_DimEmpleado]
    E --> F[06_DimOrden]
    F --> G[07_FactVentas]
    G --> H[08_FactInventario]
    H --> U[SQL_Liberar_Bloqueo]
```

El flujo utiliza restricciones de precedencia `Success`, referencias de proyecto y ejecución secuencial. El recurso de bloqueo es `BikeStores_ETL_Principal`, adquirido mediante `sp_getapplock` con propietario `Session`, modo `Exclusive` y espera de cero milisegundos. Si el bloqueo está ocupado, la ejecución se rechaza antes de cargar datos. En una ejecución normal se libera con `sp_releaseapplock`; ante fallos, se libera al finalizar la sesión, comportamiento probado en el entorno local.

La ejecución normal debe iniciarse desde `00_ETL_Principal.dtsx`. No ejecutar paquetes hijos independientemente mientras el ETL principal esté activo, ya que comparten staging y no adquieren individualmente el bloqueo.

### 8.3. Compilar

1. Guardar todos los cambios (`Ctrl + Shift + S`).
2. Clic derecho sobre el proyecto `BikeStores_ETL` → **Rebuild**, o **Build → Rebuild Solution**.
3. Confirmar `0 errors, 0 warnings` en Output.

Se genera:

```text
03_ETL/BikeStores_ETL/bin/Development/BikeStores_ETL.ispac
```

Desde PowerShell se puede verificar con:

```powershell
Get-Item '03_ETL/BikeStores_ETL/bin/Development/BikeStores_ETL.ispac' |
    Select-Object Name, Length, LastWriteTime
```

El `.ispac` contiene los nueve paquetes, dos conexiones de proyecto, parámetros y manifiesto. `CM_Bloqueo_ETL` está incorporada en el paquete principal. El archivo se genera localmente y no se sube a Git.

## 9. Despliegue en SSISDB

Este procedimiento fue ejecutado exitosamente el 2 de diciembre de 2026 en la instancia DEV. En otro equipo debe repetirse; no es necesario volver a programar los paquetes.

### 9.1. Preparar el catálogo

1. Conectarse al motor de SQL Server desde SSMS.
2. Expandir **Catálogos de Integration Services**.
3. Si `SSISDB` no existe, clic derecho sobre el nodo de catálogos → **Crear catálogo**. Habilitar CLR según el asistente, configurar una contraseña segura para la clave de cifrado y conservarla fuera de Git. La creación requiere permisos administrativos.
4. Si `SSISDB` existe, reutilizarlo. No eliminarlo ni recrearlo.
5. Clic derecho sobre `SSISDB` → **Crear carpeta**. Nombre: `BikeStores`. Si ya existe, reutilizarla.

### 9.2. Implementar el proyecto

1. Expandir `SSISDB → BikeStores → Proyectos`.
2. Clic derecho sobre **Proyectos → Implementar proyecto**.
3. En el asistente, seleccionar **Archivo de implementación de proyecto**.
4. Seleccionar el archivo `BikeStores_ETL.ispac` generado en el paso 8.3.
5. Elegir **SSIS en SQL Server** (no Azure).
6. Indicar el servidor de destino y autenticación de Windows.
7. Introducir la ruta de destino:

```text
/SSISDB/BikeStores/BikeStores_ETL
```

8. Revisar el resumen y presionar **Implementar**.
9. Verificar que las cuatro operaciones finalicen correctamente: carga del proyecto, conexión, cambio de nivel de protección e implementación.
10. Cerrar el asistente, actualizar Proyectos y comprobar la presencia de los nueve paquetes.

Si el proyecto ya está desplegado, una nueva implementación reemplazará su versión activa; coordinar el cambio con el equipo y evitar hacerlo durante una ejecución.

### 9.3. Configurar el proyecto desplegado

Clic derecho sobre `BikeStores_ETL` → **Configurar**.

- En **Parameters**, verificar los cuatro valores descritos en la sección 8.1 y adaptarlos al entorno de destino.
- En **Connection Managers**, verificar las tres conexiones. La conexión `CM_Bloqueo_ETL` debe tener `RetainSameConnection = True`.
- No modificar ni sobrescribir las cadenas de conexión sin necesidad. No almacenar contraseñas en texto plano.
- En el entorno local validado no se utilizó una referencia a Environment de SSISDB. Puede configurarse una posteriormente si se requiere separar ambientes.

### 9.4. Ejecutar desde SSISDB

1. Expandir `SSISDB → BikeStores → Proyectos → BikeStores_ETL → Paquetes`.
2. Clic derecho sobre `00_ETL_Principal.dtsx` → **Ejecutar**.
3. Confirmar los parámetros y presionar **Aceptar**.
4. Abrir el informe de ejecución y comprobar el estado **Correcto / Succeeded**.
5. Validar los datos con las consultas de la sección 10.

No es necesario tener Visual Studio abierto para ejecutar el proyecto ya desplegado.

## 10. Validación y resultados

### 10.1. Historial de ejecución del servidor

```sql
USE SSISDB;
GO
SELECT TOP (10)
    execution_id, folder_name, project_name, package_name,
    status, start_time, end_time
FROM catalog.executions
WHERE folder_name = 'BikeStores'
  AND project_name = 'BikeStores_ETL'
  AND package_name = '00_ETL_Principal.dtsx'
ORDER BY execution_id DESC;
```

`status = 7` indica éxito. El identificador de ejecución cambia en cada servidor y ejecución.

Evidencia del despliegue de referencia:

| Indicador | Resultado |
|---|---|
| Execution ID | 23 |
| Fecha | 02/12/2026 |
| Inicio | 13:45:46, UTC−06:00 |
| Finalización | 13:45:51, UTC−06:00 |
| Duración | 5,111 segundos |
| Estado | 7 — Succeeded |
| Tareas del paquete principal | 10/10 correctas |

### 10.2. Conteos del Data Warehouse

```sql
USE BikeStores_DW;
GO
SELECT 'DimFecha' AS Tabla, COUNT(*) AS Registros FROM dim.DimFecha
UNION ALL SELECT 'DimProducto', COUNT(*) FROM dim.DimProducto
UNION ALL SELECT 'DimSucursal', COUNT(*) FROM dim.DimSucursal
UNION ALL SELECT 'DimCliente', COUNT(*) FROM dim.DimCliente
UNION ALL SELECT 'DimEmpleado', COUNT(*) FROM dim.DimEmpleado
UNION ALL SELECT 'DimOrden', COUNT(*) FROM dim.DimOrden
UNION ALL SELECT 'FactVentas', COUNT(*) FROM fact.FactVentas
UNION ALL SELECT 'FactInventario', COUNT(*) FROM fact.FactInventario;
```

| Tabla | Conteo de referencia |
|---|---:|
| DimFecha | 4383 |
| DimProducto | 321 |
| DimSucursal | 3 |
| DimCliente | 1446 (incluye cliente desconocido) |
| DimEmpleado | 10 |
| DimOrden | 1615 |
| FactVentas | 4722 |
| FactInventario | 1878 (dos capturas reales) |

En una instalación nueva, FactInventario comienza con 939 filas si el origen no cambia. Las dimensiones SCD2 pueden acumular versiones legítimas y el calendario puede ampliarse según la fecha del servidor. Los conteos no son constantes de la lógica ETL.

### 10.3. Ventas

```sql
SELECT COUNT(*) AS TotalRegistros,
       COUNT(DISTINCT OrdenKey) AS TotalOrdenes,
       SUM(Cantidad) AS TotalUnidades,
       SUM(VentaBruta) AS VentaBruta,
       SUM(MontoDescuento) AS TotalDescuentos,
       SUM(VentaNeta) AS VentaNeta
FROM fact.FactVentas;
```

| Indicador | Todos los estados | Solo completadas (estado 4) |
|---|---:|---:|
| Líneas | 4722 | 4214 |
| Órdenes | 1615 | 1445 |
| Unidades | 7078 | 6318 |
| Venta bruta | 8578988.8800 | 7438010.0600 |
| Descuentos | 889872.3224 | 775394.8159 |
| Venta neta | 7689116.5576 | 6662615.2441 |

Para verificar solamente órdenes completadas, agregar un `INNER JOIN dim.DimOrden` por `OrdenKey` y filtrar por `EstadoID = 4`, calificando las columnas con sus alias correspondientes.

### 10.4. Inventario

```sql
SELECT FechaKey, COUNT(*) AS TotalRegistros,
       COUNT(DISTINCT ProductoKey) AS ProductosUnicos,
       COUNT(DISTINCT SucursalKey) AS SucursalesUnicas,
       SUM(CantidadDisponible) AS TotalUnidades
FROM fact.FactInventario
GROUP BY FechaKey
ORDER BY FechaKey;
```

Capturas reales obtenidas:

| FechaKey | Registros | Productos | Sucursales | Unidades |
|---|---:|---:|---:|---:|
| 20261201 | 939 | 313 | 3 | 13511 |
| 20261202 | 939 | 313 | 3 | 13511 |

### 10.5. Integridad y concurrencia

```sql
-- Sin filas duplicadas en ventas.
SELECT OrdenKey, ItemID, COUNT(*) AS Cantidad
FROM fact.FactVentas
GROUP BY OrdenKey, ItemID
HAVING COUNT(*) > 1;

-- Sin filas duplicadas en inventario por día.
SELECT ProductoKey, SucursalKey, FechaKey, COUNT(*) AS Cantidad
FROM fact.FactInventario
GROUP BY ProductoKey, SucursalKey, FechaKey
HAVING COUNT(*) > 1;

-- Debe devolver 1 cuando no existe una ejecución que mantenga el bloqueo.
SELECT APPLOCK_TEST('public', 'BikeStores_ETL_Principal',
                    'Exclusive', 'Session') AS BloqueoDisponible;

-- Comprobaciones de integridad (sin opciones de reparación).
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
DBCC CHECKDB ('BikeStores_DW') WITH NO_INFOMSGS, ALL_ERRORMSGS;
```

Pruebas realizadas: cargas iniciales, idempotencia, actualizaciones SCD1, cambios históricos SCD2, actualización de ventas e inventario, conservación de claves, cliente desconocido, capturas diarias, rechazo de ejecución concurrente, propagación de fallos, disponibilidad del bloqueo tras fallos y ejecución exitosa desde SSISDB. Las pruebas temporales se restauraron antes de los commits.

## 11. Trabajo pendiente

### 11.1. Orquestador SQL Server Agent

Crear un Job (nombre sugerido: `JOB_BikeStores_ETL`) que ejecute el paquete principal publicado en:

```text
\SSISDB\BikeStores\BikeStores_ETL\00_ETL_Principal.dtsx
```

Configurar el paso SSIS utilizando el catálogo SSISDB, la identidad de ejecución y los parámetros apropiados. Verificar los permisos de dicha identidad sobre SSISDB, BikeStores y BikeStores_DW. Definir la frecuencia de ejecución, configurar el comportamiento ante fallos, ejecutar manualmente el Job y comprobar su historial. Documentar o versionar el script de creación del Job sin credenciales.

La ejecución manual desde SSISDB ya fue validada, pero **todavía no se ha creado ni probado el Job**. Una ejecución manual exitosa no garantiza que la cuenta del Agent tenga los permisos necesarios.

### 11.2. Cubo OLAP

Crear el proyecto de Analysis Services multidimensional, conectar con BikeStores_DW, definir el modelo de dimensiones y grupos de medidas, incluyendo los roles de fecha y el conteo distinto de órdenes. Implementar y procesar el cubo en SSAS. Verificar las medidas contra SQL y documentar la configuración. El inventario no es aditivo a través del tiempo.

### 11.3. Dashboards

Conectar Power BI Desktop al Data Warehouse.

| Dashboard | Indicadores y análisis | Filtros requeridos |
|---|---|---|
| Ventas | Total de ventas y cantidad por producto, cliente, sucursal, empleado y categoría | Cliente, marca y rango de fechas |
| Inventario | Existencias totales por categoría, marca y sucursal | Sucursal y categoría |

Utilizar la última captura para el inventario actual y documentar el criterio de ventas efectivas. Validar los filtros, totales y resultados con consultas SQL. El diseño de los informes y el código de estos componentes todavía están pendientes.

## 12. Limitaciones y decisiones técnicas

- **Concurrencia:** el bloqueo se aplica al paquete principal; los paquetes hijos no deben ejecutarse de forma independiente durante una carga. La protección no cubre procesos externos que escriban en las mismas tablas sin respetar el bloqueo.
- **Inventario:** si una combinación producto/sucursal desaparece del origen durante el mismo día, el ETL no elimina automáticamente su fila de la captura de ese día. El origen sin registros se considera error. Las capturas históricas se conservan.
- **Ventas:** las líneas eliminadas en el origen no se eliminan automáticamente del DW. Se mantienen las claves históricas de cliente y empleado de hechos existentes mientras sus identificadores naturales no cambien.
- **SCD2:** la vigencia se registra desde el momento de detección del cambio; no reconstruye un historial que el origen no proporciona. Para ventas anteriores a la primera versión disponible se utiliza la versión más antigua conocida. Una fecha de orden corregida no reasigna automáticamente las claves históricas si los identificadores naturales se mantienen.
- **Modelo de inventario:** se implementó una tabla de hechos con dimensiones de producto, sucursal y fecha; confirmar con el profesor si la referencia del enunciado a una dimensión de inventario exige una tabla dimensional adicional.
- **Seguridad:** `Trust Server Certificate = True` es una decisión de desarrollo local; no equivale a validar el certificado del servidor.
- **Portabilidad:** la instalación y ejecución en un segundo equipo y bajo la identidad del SQL Server Agent siguen pendientes de validación.
- **Nomenclatura:** algunos nombres internos de paquetes (por ejemplo, `03_` y `Package1`) difieren del nombre del archivo; no impidieron la ejecución validada.

## 13. Referencia de datos y colaboración

- Datos de ejemplo BikeStores: SQL Server Tutorial, https://www.sqlservertutorial.net/getting-started/sql-server-sample-database/.
- Los scripts originales del proveedor se obtienen por separado; este repositorio conserva el código desarrollado para la solución BI.
- Repositorio: https://github.com/MaikelFn/PY-3-Bases-de-Datos-II.
- Antes de subir cambios, revisar `git status` y los diffs; mantener separados los componentes y evitar incluir archivos generados, credenciales o datos de prueba.
