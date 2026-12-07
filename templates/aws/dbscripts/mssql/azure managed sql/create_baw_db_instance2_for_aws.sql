-- ============================================================================
-- Create BAW database instance 2 (AWSDB)
-- Azure SQL Managed Instance
-- ============================================================================

-- ============================================================================
-- STEP 1: Connect to the master database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d master

-- 1. Create the AWSDB database
--    NOTE: COLLATE SQL_Latin1_General_CP1_CI_AS is supported in Azure MI.
--          No ON PRIMARY (FILENAME=...) or LOG ON clauses —
--          Azure MI manages storage automatically.
--          READ_COMMITTED_SNAPSHOT is already ON by default in Azure MI.
CREATE DATABASE AWSDB COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

-- 2. Set AUTO_CREATE_STATISTICS ON
--    NOTE: RECOVERY model cannot be changed in Azure MI (managed automatically).
--          READ_COMMITTED_SNAPSHOT is already ON by default in Azure MI.
ALTER DATABASE AWSDB SET AUTO_CREATE_STATISTICS ON;
GO

-- 3. Set AUTO_UPDATE_STATISTICS ON
ALTER DATABASE AWSDB SET AUTO_UPDATE_STATISTICS ON;
GO

-- 4. Create the server-level login
--    NOTE: SQL authentication login — same as on-prem.
CREATE LOGIN <username> WITH PASSWORD = '<password>';
GO

-- 5. Create the user in master mapped to the login
--    NOTE: SqlJDBCXAUser does NOT exist in Azure MI.
--          XA transaction support is provided by the Microsoft JDBC driver
--          via the JTDS/mssql-jdbc driver's built-in XA support.
--          No server-level XA role grant is needed.
CREATE USER <username> FOR LOGIN <username>;
GO


-- ============================================================================
-- STEP 2: Connect to the AWSDB database
-- ============================================================================
-- :connect <azure-mi-endpoint> -U <master_username> -P <master_password> -d AWSDB

-- 1. Connect to the AWSDB database
USE AWSDB
GO

-- 2. Create the schema first so it can be assigned as default
CREATE SCHEMA <username>;
GO

-- 3. Create the database-level user mapped to the login
CREATE USER <username> FOR LOGIN <username> WITH DEFAULT_SCHEMA = <username>;
GO

-- 4. Grant required database roles
ALTER ROLE db_ddladmin  ADD MEMBER <username>;
ALTER ROLE db_datareader ADD MEMBER <username>;
ALTER ROLE db_datawriter ADD MEMBER <username>;
GO

-- 5. Allow the user to modify objects within their own schema
GRANT ALTER ON SCHEMA::<username> TO <username>;
GO
