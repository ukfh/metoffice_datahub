--liquibase formatted sql

--changeset Uli Harder:reference-geohash
CREATE TABLE IF NOT EXISTS geohash
(
    lat             DECIMAL(9, 6),
    lon             DECIMAL(9, 6),
    geohash         VARCHAR(12),
    area            VARCHAR(255),
    region          VARCHAR(32),
    country         VARCHAR(100),
    olson_time_zone VARCHAR(100),
    i               INT,
    names           VARCHAR(255),
    lats            DECIMAL(9, 6),
    lons            DECIMAL(9, 6)
);
