-- ============================================================================
-- Create BAWTOS object store database
-- Azure SQL Managed Instance
-- ============================================================================

-- ============================================================================
-- STEP 1: Connect to the master database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d master

-- 1. Create the BAWTOS database
--    NOTE: No ON PRIMARY (FILENAME=...) or LOG ON clauses —
--          Azure MI manages storage and file placement automatically.
--          Custom filegroups with FILENAME are NOT supported in Azure MI.
CREATE DATABASE BAWTOS;
GO

-- 2. Create custom filegroups
--    NOTE: Filegroups are supported in Azure MI but WITHOUT file path/size specs.
--          Files are added automatically by Azure — no ADD FILE needed.
ALTER DATABASE BAWTOS ADD FILEGROUP BAWTOSSA_DATA_FG;
GO
ALTER DATABASE BAWTOS ADD FILEGROUP BAWTOSSA_IDX_FG;
GO

--    NOTE: STEP 3 (ADD FILE to filegroup) and STEP 4 (MODIFY FILE size/growth)
--          are REMOVED. Azure MI auto-manages file sizes and growth.
--          ALTER DATABASE ... ADD FILE (NAME=..., FILENAME=...) is blocked.
--          ALTER DATABASE ... MODIFY FILE for size/growth is not applicable.

-- 3. Configure database options
--    NOTE: SET RECOVERY is managed by Azure MI — statement is blocked, removed.
--          READ_COMMITTED_SNAPSHOT is already ON by default in Azure MI.
ALTER DATABASE BAWTOS SET AUTO_CREATE_STATISTICS ON;
GO
ALTER DATABASE BAWTOS SET AUTO_UPDATE_STATISTICS ON;
GO


-- ============================================================================
-- STEP 2: Connect to the master database to create the login
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d master

-- ⚠️ SKIP THIS ENTIRE STEP IF REUSING AN EXISTING LOGIN ⚠️

-- 4. Connect to the master
USE MASTER
GO

-- 5. Create the server-level login
--    NOTE: SqlJDBCXAUser does NOT exist in Azure MI.
--          XA transaction support is handled by the Microsoft JDBC driver natively.
--          No server-level XA role grant is needed.
--    NOTE: sp_addsrvrolemember 'bulkadmin' is replaced by ALTER SERVER ROLE in Azure MI.
CREATE LOGIN <username> WITH PASSWORD = '<password>';
GO

-- 6. Grant bulkadmin at server level (Azure MI compatible syntax)
ALTER SERVER ROLE bulkadmin ADD MEMBER <username>;
GO

-- 7. Create the user in master mapped to the login
CREATE USER <username> FOR LOGIN <username>;
GO


-- ============================================================================
-- STEP 3: Connect to the BAWTOS database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d BAWTOS

-- 8. Connect to the BAWTOS database
USE BAWTOS
GO

-- 9. Create the schema first so it can be assigned as default
CREATE SCHEMA <username>;
GO

-- 10. Create the database-level user mapped to the login
CREATE USER <username> FOR LOGIN <username> WITH DEFAULT_SCHEMA = <username>;
GO

-- 11. Grant required database roles
ALTER ROLE db_ddladmin    ADD MEMBER <username>;
ALTER ROLE db_datareader  ADD MEMBER <username>;
ALTER ROLE db_datawriter  ADD MEMBER <username>;
ALTER ROLE db_securityadmin ADD MEMBER <username>;
GO

-- 12. Allow the user to modify objects within their own schema
GRANT ALTER ON SCHEMA::<username> TO <username>;
GO
