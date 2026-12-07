# Proyecto 3 – Bases de Datos II

## **Integrantes**

| Nombre                | Carné      |
| --------------------- | ---------- |
| Julián Lizano Monge   | 2024188887 |
| Maikel Flores Navarro | 2024148346 |

**Institución:** Tecnológico de Costa Rica (TEC).\
**Carrera:** Ingeniería en Computación.\
**Curso:** Bases de Datos II.\
**Proyecto:** Diseño e implementación de una solución en Inteligencia de Negocios.\
**Fecha de entrega:** 6 de diciembre de 2026.


## Diseño e implementación de una solución en Inteligencia de Negocios

### 1. Descripción

Solución de Inteligencia de Negocios basada en la base de datos BikeStores, orientada al análisis de ventas e inventario mediante herramientas del ecosistema Microsoft.

El proyecto integra procesos ETL, un Data Warehouse, cubos OLAP, automatización de cargas y dashboards interactivos para facilitar la toma de decisiones.

### 2. Tecnologías utilizadas

- Microsoft SQL Server.
- SQL Server Integration Services (SSIS).
- SQL Server Analysis Services (SSAS).
- SQL Server Agent.
- SQL Server Management Studio (SSMS).
- Microsoft Visual Studio 2022.
- Microsoft Power BI Desktop.

### 3. Arquitectura

El flujo de información sigue la siguiente estructura:

`BikeStores → SSIS → BikeStores_DW → SSAS → Power BI`

SQL Server Agent automatiza la ejecución del ETL y el procesamiento posterior de los cubos OLAP.

### 4. Estructura del repositorio

| Directorio | Descripción |
|---|---|
| `01_BaseDatosOrigen` | Configuración de la base de datos BikeStores. |
| `02_DataWarehouse` | Scripts de creación de dimensiones, hechos y staging. |
| `03_ETL` | Proyecto SSIS, transformaciones y orquestador. |
| `04_SSAS` | Proyecto multidimensional y cubos OLAP. |
| `05_Dashboards` | Dashboards de ventas e inventario. |
| `06_Automatizacion` | Scripts de creación del Job y permisos de procesamiento. |

### 5. Base de datos origen

Se utiliza la base de datos BikeStores para SQL Server, disponible en:

https://www.sqlservertutorial.net/getting-started/sql-server-sample-database/

Contiene información de productos, marcas, categorías, clientes, empleados, sucursales, órdenes, detalles de órdenes e inventario.

### 6. Data Warehouse

El almacén de datos `BikeStores_DW` utiliza un modelo dimensional de constelación de hechos, compuesto por seis dimensiones y dos tablas de hechos.

#### 6.1. Dimensiones

| Dimensión | Tipo | Descripción |
|---|---|---|
| DimProducto | SCD1 | Productos, marcas y categorías. |
| DimOrden | SCD1 | Órdenes y sus estados. |
| DimSucursal | SCD1 | Información de las tiendas. |
| DimCliente | SCD2 | Información e historial de clientes. |
| DimEmpleado | SCD2 | Información e historial de empleados. |
| DimFecha | Estática | Calendario con granularidad diaria. |

Las dimensiones de clientes y empleados almacenan el nombre completo en formato nombre y apellidos.

Las dimensiones SCD2 conservan el historial mediante claves sustitutas, fechas de vigencia y un indicador de registro actual.

#### 6.2. Tablas de hechos

**FactVentas**

Almacena una fila por detalle de orden e incluye:

- Cantidad de productos vendidos.
- Precio unitario.
- Porcentaje de descuento.
- Venta bruta.
- Monto de descuento.
- Venta neta.
- Fecha de emisión de la orden.
- Fecha requerida.
- Fecha de envío.

**FactInventario**

Almacena las existencias por producto, sucursal y fecha de captura. Permite conservar fotografías diarias del inventario y consultar las existencias más recientes.

### 7. Procesos ETL

El proyecto `BikeStores_ETL` contiene los siguientes paquetes:

| Paquete | Función |
|---|---|
| `00_ETL_Principal.dtsx` | Orquestación del proceso completo. |
| `01_DimFecha.dtsx` | Generación del calendario. |
| `02_DimProducto.dtsx` | Carga y actualización de productos. |
| `03_DimSucursal.dtsx` | Carga y actualización de sucursales. |
| `04_DimCliente.dtsx` | Carga y gestión del historial de clientes. |
| `05_DimEmpleado.dtsx` | Carga y gestión del historial de empleados. |
| `06_DimOrden.dtsx` | Carga y actualización de órdenes. |
| `07_FactVentas.dtsx` | Carga y cálculo de los indicadores de ventas. |
| `08_FactInventario.dtsx` | Carga diaria de existencias. |

Los procesos implementan cargas mediante inserción y actualización de registros, validaciones de integridad, transformaciones de datos, manejo de errores y prevención de registros duplicados.

### 8. Orquestador

El paquete `00_ETL_Principal.dtsx` controla la ejecución secuencial de los ocho paquetes de carga.

Primero se procesan las dimensiones y posteriormente las tablas de hechos.

El orquestador utiliza un bloqueo de aplicación para prevenir ejecuciones simultáneas del paquete principal. Si una transformación falla, se detiene la ejecución y se informa del error.

El proyecto ETL se encuentra publicado en:

`SSISDB/BikeStores/BikeStores_ETL`

### 9. Cubo OLAP

El proyecto `BikeStores_SSAS` implementa un modelo multidimensional mediante SQL Server Analysis Services.

El cubo utilizado por los dashboards es `BikeStores_OLAP`.

Sus principales medidas son:

- Unidades vendidas.
- Venta bruta.
- Venta neta.
- Monto de descuento.
- Descuento porcentual.
- Total de órdenes distintas.
- Líneas de venta.
- Precio promedio de venta.
- Ticket promedio.
- Cantidad disponible de inventario.

Se utilizan jerarquías temporales, geográficas y de productos para facilitar el análisis multidimensional.

La medida de inventario utiliza la agregación LastNonEmpty para evitar sumar existencias correspondientes a diferentes fechas de captura.

### 10. Automatización

Se implementó el Job `BikeStores_ETL_Diario` mediante SQL Server Agent.

| Paso | Función |
|---|---|
| Ejecutar_ETL | Ejecutar el paquete principal y actualizar el Data Warehouse. |
| Procesar_SSAS | Procesar la base de datos multidimensional. |

El Job se encuentra programado para ejecutarse diariamente a las 02:00 a. m.

El procesamiento de SSAS únicamente se realiza cuando el ETL finaliza correctamente.

Los scripts y las instrucciones de configuración se encuentran en `06_Automatizacion`.

### 11. Dashboards

Ambos dashboards fueron desarrollados en Microsoft Power BI mediante una conexión en vivo al cubo `BikeStores_OLAP`, cuyo origen de datos es el Data Warehouse.

#### 11.1. Dashboard de ventas

Archivo: `Dashboard_Ventas.pbix`

Presenta indicadores de ventas netas, unidades vendidas, órdenes, descuentos y ticket promedio.

Permite analizar ventas y cantidades por:

- Producto.
- Cliente.
- Sucursal.
- Empleado.
- Categoría.

Filtros disponibles:

- Cliente.
- Marca.
- Rango de fechas.

#### 11.2. Dashboard de inventario

Archivo: `Dashboard_Inventario.pbix`

Presenta el total general de existencias y su distribución por:

- Categoría.
- Marca.
- Sucursal.
- Producto.

Filtros disponibles:

- Sucursal.
- Categoría.

### 12. Instalación y configuración

1. Clonar el repositorio.
2. Descargar los scripts originales de BikeStores desde el sitio indicado.
3. Crear y cargar la base de datos BikeStores.
4. Ejecutar los scripts de `02_DataWarehouse`, comenzando por la creación de la base de datos, seguida de las dimensiones, hechos y staging.
5. Abrir el proyecto SSIS en Visual Studio.
6. Configurar las conexiones y parámetros del servidor origen y destino.
7. Publicar el proyecto ETL en SSISDB, dentro de la carpeta BikeStores.
8. Ejecutar el paquete `00_ETL_Principal.dtsx`.
9. Abrir el proyecto SSAS y configurar la conexión a `BikeStores_DW`.
10. Otorgar permisos de lectura sobre el DW a la cuenta de servicio de Analysis Services.
11. Desplegar y procesar la base de datos `BikeStores_SSAS`.
12. Configurar el rol de procesamiento para la cuenta de SQL Server Agent.
13. Crear el Job utilizando los scripts de `06_Automatizacion`.
14. Ejecutar el Job y verificar su historial.
15. Abrir los dashboards en Power BI y actualizar la conexión al servidor SSAS correspondiente.

Los nombres de las instancias y las cuentas de servicio deben ajustarse al ambiente de instalación.

### 13. Pruebas realizadas

Se verificaron las siguientes funcionalidades:

- Carga de dimensiones y tablas de hechos.
- Actualización de dimensiones SCD1.
- Conservación del historial en dimensiones SCD2.
- Prevención de duplicados durante ejecuciones repetidas.
- Conservación de referencias históricas en ventas.
- Actualización diaria del inventario.
- Ejecución completa del orquestador.
- Publicación y procesamiento de los cubos OLAP.
- Correspondencia entre resultados SQL y medidas OLAP.
- Funcionamiento de los filtros de ambos dashboards.
- Ejecución exitosa del Job de SQL Server Agent.

#### Resultados de referencia

| Indicador | Resultado |
|---|---:|
| Productos | 321 |
| Sucursales | 3 |
| Clientes de origen | 1,445 |
| Empleados | 10 |
| Órdenes | 1,615 |
| Líneas de venta | 4,722 |
| Unidades vendidas | 7,078 |
| Venta bruta | 8,578,988.88 |
| Descuentos | 889,872.32 |
| Venta neta | 7,689,116.56 |
| Inventario disponible | 13,511 |

### 14. Consideraciones técnicas

- BikeStores no contiene una tabla específica de facturas, por lo que se utiliza el conteo de órdenes distintas como aproximación.
- Los indicadores de ventas incluyen actualmente todos los estados de las órdenes.
- El inventario se modela como una tabla de hechos debido a su naturaleza cuantitativa y variable en el tiempo.
- La dimensión fecha es estática y posee granularidad diaria.
- Los dashboards consultan indirectamente el Data Warehouse mediante SSAS.
- La programación diaria requiere que SQL Server Agent permanezca activo.
- El Job fue probado satisfactoriamente en el ambiente de desarrollo. Los scripts de instalación adaptados para otros ambientes todavía no han sido probados desde una instalación limpia.

### 15. Créditos

Proyecto académico desarrollado para el curso Bases de Datos II del Tecnológico de Costa Rica.