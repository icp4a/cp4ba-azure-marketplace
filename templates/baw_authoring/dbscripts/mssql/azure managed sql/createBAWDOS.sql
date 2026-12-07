-- ============================================================================
-- Create BAWDOS object store database
-- Azure SQL Managed Instance
-- ============================================================================

-- ============================================================================
-- STEP 1: Connect to the master database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d master

-- 1. Create the BAWDOS database
--    NOTE: No ON PRIMARY (FILENAME=...) or LOG ON clauses —
--          Azure MI manages storage automatically.
CREATE DATABASE BAWDOS;
GO

-- 2. Create custom filegroups
--    NOTE: Filegroups are supported in Azure MI but WITHOUT file path/size specs.
--          Files are added automatically by Azure — no ADD FILE needed.
ALTER DATABASE BAWDOS ADD FILEGROUP BAWDOSSA_DATA_FG;
GO
ALTER DATABASE BAWDOS ADD FILEGROUP BAWDOSSA_IDX_FG;
GO

-- 3. Set AUTO_CREATE_STATISTICS ON
--    NOTE: RECOVERY model cannot be changed in Azure MI (managed automatically).
--          READ_COMMITTED_SNAPSHOT is already ON by default in Azure MI.
ALTER DATABASE BAWDOS SET AUTO_CREATE_STATISTICS ON;
GO

-- 4. Set AUTO_UPDATE_STATISTICS ON
ALTER DATABASE BAWDOS SET AUTO_UPDATE_STATISTICS ON;
GO

-- 5. Create the server-level login
--    NOTE: SQL authentication login — same as on-prem.
--    NOTE: sp_addsrvrolemember 'bulkadmin' replaced by ALTER SERVER ROLE in Azure MI.
CREATE LOGIN <username> WITH PASSWORD = '<password>';
GO

-- 6. Grant bulkadmin at server level (Azure MI compatible syntax)
ALTER SERVER ROLE bulkadmin ADD MEMBER <username>;
GO

-- 7. Create the user in master mapped to the login
--    NOTE: SqlJDBCXAUser does NOT exist in Azure MI.
--          XA transaction support is provided by the Microsoft JDBC driver
--          via the JTDS/mssql-jdbc driver's built-in XA support.
--          No server-level XA role grant is needed.
CREATE USER <username> FOR LOGIN <username>;
GO


-- ============================================================================
-- STEP 2: Connect to the BAWDOS database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d BAWDOS

-- 1. Connect to the BAWDOS database
USE BAWDOS
GO

-- 2. Create the schema first so it can be assigned as default
CREATE SCHEMA <username>;
GO

-- 3. Create the database-level user mapped to the login
CREATE USER <username> FOR LOGIN <username> WITH DEFAULT_SCHEMA = <username>;
GO

-- 4. Grant required database roles
ALTER ROLE db_ddladmin    ADD MEMBER <username>;
ALTER ROLE db_datareader  ADD MEMBER <username>;
ALTER ROLE db_datawriter  ADD MEMBER <username>;
ALTER ROLE db_securityadmin ADD MEMBER <username>;
GO

-- 5. Allow the user to modify objects within their own schema
GRANT ALTER ON SCHEMA::<username> TO <username>;
GO
