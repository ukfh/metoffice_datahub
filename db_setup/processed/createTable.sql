--liquibase formatted sql

--changeset Uli Harder:processed-observations logicalFilePath:db_setup/processed.sql
CREATE TABLE IF NOT EXISTS observations
(
    station_geohash   VARCHAR(10),
    mslp              INTEGER,
    obs_datetime_str  VARCHAR(40),
    obs_datetime      DATETIME,
    visibility        DOUBLE,
    humidity          INTEGER,
    wind_speed        DOUBLE,
    temperature       DOUBLE,
    weather_code      INTEGER,
    wind_direction    VARCHAR(10),
    pressure_tendency VARCHAR(10)
);
