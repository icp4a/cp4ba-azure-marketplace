-- ============================================================================
-- Create BAWDOCS object store database
-- Azure SQL Managed Instance
-- ============================================================================

-- ============================================================================
-- STEP 1: Connect to the master database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d master

-- 1. Create the BAWDOCS database
--    NOTE: No ON PRIMARY (FILENAME=...) or LOG ON clauses —
--          Azure MI manages storage and file placement automatically.
--          Custom filegroups with FILENAME are NOT supported in Azure MI.
CREATE DATABASE BAWDOCS;
GO

-- 2. Create custom filegroups
--    NOTE: Filegroups are supported in Azure MI but WITHOUT file path/size specs.
--          Files are added automatically by Azure — no ADD FILE needed.
ALTER DATABASE BAWDOCS ADD FILEGROUP BAWDOCSSA_DATA_FG;
GO
ALTER DATABASE BAWDOCS ADD FILEGROUP BAWDOCSSA_IDX_FG;
GO

--    NOTE: STEP 3 (ADD FILE to filegroup) and STEP 4 (MODIFY FILE size/growth)
--          are REMOVED. Azure MI auto-manages file sizes and growth.
--          ALTER DATABASE ... ADD FILE (NAME=..., FILENAME=...) is blocked.
--          ALTER DATABASE ... MODIFY FILE for size/growth is not applicable.

-- 3. Configure database options
--    NOTE: SET RECOVERY is managed by Azure MI — statement is blocked, removed.
--          READ_COMMITTED_SNAPSHOT is already ON by default in Azure MI.
ALTER DATABASE BAWDOCS SET AUTO_CREATE_STATISTICS ON;
GO
ALTER DATABASE BAWDOCS SET AUTO_UPDATE_STATISTICS ON;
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
CREATE LOGIN <username> WITH PASSWORD = '<password>';
GO

-- 6. Create the user in master mapped to the login
CREATE USER <username> FOR LOGIN <username>;
GO


-- ============================================================================
-- STEP 3: Connect to the BAWDOCS database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d BAWDOCS

-- 7. Connect to the BAWDOCS database
USE BAWDOCS
GO

-- 8. Create the schema first so it can be assigned as default
CREATE SCHEMA <username>;
GO

-- 9. Create the database-level user mapped to the login
CREATE USER <username> FOR LOGIN <username> WITH DEFAULT_SCHEMA = <username>;
GO

-- 10. Grant required database roles
ALTER ROLE db_ddladmin  ADD MEMBER <username>;
ALTER ROLE db_datareader ADD MEMBER <username>;
ALTER ROLE db_datawriter ADD MEMBER <username>;
GO

-- 11. Allow the user to modify objects within their own schema
GRANT ALTER ON SCHEMA::<username> TO <username>;
GO
