# Automatización de BikeStores

## 1. Objetivo

Automatizar la actualización del Data Warehouse y el procesamiento de los cubos OLAP mediante SQL Server Agent.

## 2. Requisitos previos

- SQL Server con SQL Server Agent activo.
- Bases de datos BikeStores y BikeStores_DW.
- Catálogo SSISDB configurado.
- Proyecto BikeStores_ETL publicado en la carpeta BikeStores.
- Base de datos BikeStores_SSAS desplegada en Analysis Services.
- Cuentas de servicio con los permisos correspondientes.

## 3. Archivos

| Archivo | Descripción |
|---|---|
| `01_CrearJob.sql` | Creación y programación del Job. |
| `02_RolProcesamientoSSAS.xmla` | Creación del rol con permisos de procesamiento. |
| `README.md` | Instrucciones de configuración y ejecución. |

## 4. Configuración del rol de procesamiento

1. Abrir SQL Server Management Studio.
2. Conectarse a Analysis Services.
3. Abrir `02_RolProcesamientoSSAS.xmla`.
4. Modificar la cuenta de servicio del Agente SQL Server según la instancia utilizada.
5. Ejecutar el XMLA si el rol todavía no existe.

Para una instancia denominada DEV:

`NT SERVICE\SQLAgent$DEV`

Para una instancia predeterminada con cuenta virtual:

`NT SERVICE\SQLSERVERAGENT`

La cuenta del servicio puede consultarse desde el Motor de base de datos mediante:

```sql
SELECT servicename, service_account
FROM sys.dm_server_services;
```

El rol concede permisos de procesamiento sobre BikeStores_SSAS sin otorgar privilegios administrativos.

## 5. Creación del Job

1. Conectarse al Motor de base de datos mediante SSMS.
2. Abrir `01_CrearJob.sql`.
3. Configurar las variables `@ServidorSQL` y `@ServidorSSAS` según las instancias utilizadas.
4. Ejecutar el script con permisos administrativos.
5. Actualizar la carpeta Trabajos del Agente SQL Server.

El Job creado se denomina `BikeStores_ETL_Diario`.

Los parámetros de conexión del proyecto publicado en SSISDB deben apuntar a las instancias correspondientes.

## 6. Flujo de ejecución

| Paso | Nombre | Función |
|---|---|---|
| 1 | Ejecutar_ETL | Ejecutar 00_ETL_Principal.dtsx y actualizar el Data Warehouse. |
| 2 | Procesar_SSAS | Procesar completamente BikeStores_SSAS. |

El segundo paso únicamente se ejecuta cuando el primero termina exitosamente. Si cualquiera de los pasos falla, el Job finaliza informando del error.

## 7. Programación

- Frecuencia: diaria.
- Hora: 02:00 a. m.
- Fecha de finalización: indefinida.

SQL Server Agent debe permanecer activo para ejecutar la programación.

## 8. Ejecución manual

Desde SQL Server Agent, hacer clic derecho sobre BikeStores_ETL_Diario y seleccionar Iniciar trabajo en el paso.

También puede ejecutarse mediante:

```sql
USE msdb;

EXEC dbo.sp_start_job
    @job_name = N'BikeStores_ETL_Diario';
```

## 9. Verificación

Consultar el historial de ejecución:

```sql
USE msdb;

EXEC dbo.sp_help_jobhistory
    @job_name = N'BikeStores_ETL_Diario',
    @mode = N'FULL';
```

Ambos pasos deben finalizar exitosamente.

## 10. Resultados

La ejecución completa del Job fue comprobada satisfactoriamente en el ambiente de desarrollo, incluyendo la actualización del Data Warehouse y el procesamiento automático de Analysis Services.

Los scripts de instalación fueron adaptados para facilitar su reproducción en otras instancias. Requieren configurar las conexiones y cuentas de servicio correspondientes y todavía no han sido probados desde una instalación limpia.