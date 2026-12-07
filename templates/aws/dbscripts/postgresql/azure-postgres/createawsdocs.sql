-- create user <username>
CREATE ROLE <username> WITH INHERIT LOGIN ENCRYPTED PASSWORD '<password>'; 
-- create database awsdocs
create database awsdocs owner <username> template template0 encoding UTF8 ;
-- Connect to your database and create schema
\c awsdocs;
CREATE SCHEMA IF NOT EXISTS <username> AUTHORIZATION <username>;
GRANT ALL ON schema <username> to <username>;
-- create a schema for awsdocs and set the default
-- connect to the respective database before executing the below commands
SET ROLE <username>;
ALTER DATABASE awsdocs SET search_path TO <username>;
revoke connect on database awsdocs from public;
