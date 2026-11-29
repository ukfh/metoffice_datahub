
CREATE USER 'monitor'@'%' IDENTIFIED BY 'password';

create database staging;
create database processed;

GRANT ALL PRIVILEGES ON staging.* TO 'monitor'@'%' WITH GRANT OPTION;
GRANT ALL PRIVILEGES ON processed.* TO 'monitor'@'%' WITH GRANT OPTION;

SET GLOBAL innodb_flush_log_at_trx_commit = 2;

GRANT SESSION_VARIABLES_ADMIN ON *.* TO 'monitor'@'%';
