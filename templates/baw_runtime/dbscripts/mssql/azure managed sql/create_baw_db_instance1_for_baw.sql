-- ============================================================================
-- Create BAW database instance 1 (BAWDB)
-- Azure SQL Managed Instance
-- ============================================================================

-- ============================================================================
-- STEP 1: Connect to the master database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d master

-- 1. Create the BAWDB database
--    NOTE: COLLATE SQL_Latin1_General_CP1_CI_AS is supported in Azure MI.
--          No ON PRIMARY (FILENAME=...) or LOG ON clauses —
--          Azure MI manages storage and file placement automatically.
--          READ_COMMITTED_SNAPSHOT is already ON by default in Azure MI.
CREATE DATABASE BAWDB COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

-- 2. Configure database options
--    NOTE: SET RECOVERY is managed by Azure MI — statement is blocked, removed.
--          READ_COMMITTED_SNAPSHOT is already ON by default in Azure MI.
ALTER DATABASE BAWDB SET AUTO_CREATE_STATISTICS ON;
GO
ALTER DATABASE BAWDB SET AUTO_UPDATE_STATISTICS ON;
GO


-- ============================================================================
-- STEP 2: Connect to the master database to create the login
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d master

-- ⚠️ SKIP THIS ENTIRE STEP IF REUSING AN EXISTING LOGIN ⚠️

-- 3. Connect to the master
USE MASTER
GO

-- 4. Create the server-level login
--    NOTE: SqlJDBCXAUser does NOT exist in Azure MI.
--          XA transaction support is handled by the Microsoft JDBC driver natively.
--          No server-level XA role grant is needed.
CREATE LOGIN <username> WITH PASSWORD = '<password>';
GO

-- 5. Create the user in master mapped to the login
CREATE USER <username> FOR LOGIN <username>;
GO


-- ============================================================================
-- STEP 3: Connect to the BAWDB database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d BAWDB

-- 6. Connect to the BAWDB database
USE BAWDB
GO

-- 7. Create the schema first so it can be assigned as default
CREATE SCHEMA <username>;
GO

-- 8. Create the database-level user mapped to the login
CREATE USER <username> FOR LOGIN <username> WITH DEFAULT_SCHEMA = <username>;
GO

-- 9. Grant required database roles
ALTER ROLE db_ddladmin  ADD MEMBER <username>;
ALTER ROLE db_datareader ADD MEMBER <username>;
ALTER ROLE db_datawriter ADD MEMBER <username>;
GO

-- 10. Allow the user to modify objects within their own schema
GRANT ALTER ON SCHEMA::<username> TO <username>;
GO
