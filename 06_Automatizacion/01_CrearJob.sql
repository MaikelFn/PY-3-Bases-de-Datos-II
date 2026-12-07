
-- Proyecto 3 - Bases de Datos II
-- BikeStores - Automatizacion del ETL y SSAS
-- Ejecutar como administrador de SQL Server.

USE msdb;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

-- CONFIGURACION SEGUN EL AMBIENTE
DECLARE @ServidorSQL NVARCHAR(128) = N'localhost\DEV';
DECLARE @ServidorSSAS NVARCHAR(128) = N'localhost\DEV';
DECLARE @Propietario SYSNAME = SUSER_SNAME();
DECLARE @NombreJob SYSNAME = N'BikeStores_ETL_Diario';
DECLARE @FechaInicio INT =
    CONVERT(INT, CONVERT(CHAR(8), GETDATE(), 112));

DECLARE @JobId UNIQUEIDENTIFIER;
DECLARE @ReturnCode INT;
DECLARE @ComandoETL NVARCHAR(MAX);

-- Evitar instalaciones duplicadas
IF EXISTS (
    SELECT 1
    FROM dbo.sysjobs
    WHERE name = @NombreJob
)
BEGIN
    PRINT 'El Job BikeStores_ETL_Diario ya existe.';
    RETURN;
END;

-- Validar existencia del catalogo SSISDB
IF DB_ID(N'SSISDB') IS NULL
BEGIN
    THROW 50001, 'El catalogo SSISDB no existe.', 1;
END;

-- Comando de ejecucion sincronizada del ETL
SET @ComandoETL =
    N'/ISSERVER "\"\SSISDB\BikeStores\BikeStores_ETL\00_ETL_Principal.dtsx\""'
    + N' /SERVER "\"' + @ServidorSQL + N'\""'
    + N' /Par "\"$ServerOption::LOGGING_LEVEL(Int16)\"";1'
    + N' /Par "\"$ServerOption::SYNCHRONIZED(Boolean)\"";True'
    + N' /CALLERINFO SQLAGENT /REPORTING E';

BEGIN TRY

    BEGIN TRANSACTION;

    -- Crear el Job
    EXEC @ReturnCode = dbo.sp_add_job
        @job_name = @NombreJob,
        @enabled = 1,
        @description = N'Ejecuta el ETL principal, actualiza el Data Warehouse y procesa los cubos OLAP de BikeStores.',
        @owner_login_name = @Propietario,
        @job_id = @JobId OUTPUT;

    IF @ReturnCode <> 0
        THROW 50002, 'Error al crear el Job.', 1;

    -- PASO 1: Ejecutar el ETL principal
    EXEC @ReturnCode = dbo.sp_add_jobstep
        @job_id = @JobId,
        @step_id = 1,
        @step_name = N'Ejecutar_ETL',
        @subsystem = N'SSIS',
        @command = @ComandoETL,
        @database_name = N'master',
        @on_success_action = 3,
        @on_fail_action = 2,
        @retry_attempts = 0,
        @flags = 0;

    IF @ReturnCode <> 0
        THROW 50003, 'Error al crear el paso ETL.', 1;

    -- PASO 2: Procesar Analysis Services
    EXEC @ReturnCode = dbo.sp_add_jobstep
        @job_id = @JobId,
        @step_id = 2,
        @step_name = N'Procesar_SSAS',
        @subsystem = N'ANALYSISCOMMAND',
        @command = N'
<Process xmlns="http://schemas.microsoft.com/analysisservices/2003/engine">
    <Object>
        <DatabaseID>BikeStores_SSAS</DatabaseID>
    </Object>
    <Type>ProcessFull</Type>
</Process>',
        @server = @ServidorSSAS,
        @database_name = N'master',
        @on_success_action = 1,
        @on_fail_action = 2,
        @retry_attempts = 0,
        @flags = 0;

    IF @ReturnCode <> 0
        THROW 50004, 'Error al crear el paso SSAS.', 1;

    -- Establecer el paso inicial
    EXEC @ReturnCode = dbo.sp_update_job
        @job_id = @JobId,
        @start_step_id = 1;

    IF @ReturnCode <> 0
        THROW 50005, 'Error al configurar el paso inicial.', 1;

    -- Programacion diaria a las 02:00 a. m.
    EXEC @ReturnCode = dbo.sp_add_jobschedule
        @job_id = @JobId,
        @name = N'Ejecucion_Diaria_BikeStores',
        @enabled = 1,
        @freq_type = 4,
        @freq_interval = 1,
        @freq_subday_type = 1,
        @active_start_date = @FechaInicio,
        @active_end_date = 99991231,
        @active_start_time = 20000,
        @active_end_time = 235959;

    IF @ReturnCode <> 0
        THROW 50006, 'Error al crear la programacion.', 1;

    -- Asociar el Job al servidor local
    EXEC @ReturnCode = dbo.sp_add_jobserver
        @job_id = @JobId,
        @server_name = N'(local)';

    IF @ReturnCode <> 0
        THROW 50007, 'Error al asociar el servidor.', 1;

    COMMIT TRANSACTION;

    PRINT 'Job BikeStores_ETL_Diario creado correctamente.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO
