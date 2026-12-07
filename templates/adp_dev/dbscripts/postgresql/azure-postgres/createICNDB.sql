-- create user <username>
CREATE ROLE <username> WITH INHERIT LOGIN ENCRYPTED PASSWORD '<password>';

-- create database icndb
create database icndb owner <username> templates/adp_runtime/dbscripts/postgresql/create_app_engine_db.sql templates/adp_runtime/dbscripts/postgresql/createaeos.sql templates/adp_runtime/dbscripts/postgresql/createdevos1.sql templates/adp_runtime/dbscripts/postgresql/createGCDDB.sql templates/adp_runtime/dbscripts/postgresql/createICNDB.sql templates/adp_runtime/dbscripts/postgresql/createOS1DB.sqltemplate template0 encoding UTF8 ;

\c icndb;

CREATE SCHEMA IF NOT EXISTS <username> AUTHORIZATION <username>;
GRANT ALL ON schema <username> to <username>;

-- create a schema for icndb and set the default
-- connect to the respective database before executing the below commands
SET ROLE <username>;
ALTER DATABASE icndb SET search_path TO <username>;
revoke connect on database icndb from public;

