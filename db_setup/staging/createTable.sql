--liquibase formatted sql

--changeset Uli Harder:staging-obs-tmp logicalFilePath:db_setup/staging.sql
CREATE TABLE IF NOT EXISTS obs_tmp
(
    observations JSON DEFAULT NULL
);

--changeset Uli Harder:staging-observations logicalFilePath:db_setup/staging.sql
CREATE TABLE IF NOT EXISTS observations
(
    report_date_str   VARCHAR(40),
    report_date       DATETIME,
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
    pressure_tendency VARCHAR(10),
    report_key        VARCHAR(100),
    obs_key           VARCHAR(100)
);

--changeset Uli Harder:staging-weather-processed logicalFilePath:db_setup/staging.sql
CREATE TABLE IF NOT EXISTS weather_processed_t
(
    I          VARCHAR(16),
    NAME       VARCHAR(255),
    LAT        DECIMAL(9, 6),
    LON        DECIMAL(9, 6),
    COUNTRY    VARCHAR(100),
    CONTINENT  VARCHAR(100),
    ELEVATION  DECIMAL(9, 2),
    DAYKEY     DATE,
    HOURKEY    DECIMAL(4, 1),
    METRIC     VARCHAR(16),
    VALUE      VARCHAR(255),
    YEAR       SMALLINT,
    MONTH      VARCHAR(2),
    DAY        VARCHAR(2),
    DT         DATE
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4;

--changeset Uli Harder:staging-internal-temperature-tmp logicalFilePath:db_setup/staging.sql
CREATE TABLE IF NOT EXISTS internal_temperature_tmp
(
    EPOCH            BIGINT UNSIGNED NOT NULL,
    T_I              DECIMAL(5, 2) NOT NULL,
    H_I              DECIMAL(5, 2) NOT NULL,
    MYSTERY          TINYINT UNSIGNED NOT NULL,
    DT               CHAR(10) NOT NULL,
    `TIME`           TIME NOT NULL,
    DEW_POINT        DECIMAL(5, 2) NOT NULL,
    WATER_CONTENT    DECIMAL(5, 2) NOT NULL,
    FILENAME         VARCHAR(255) NULL,
    REC_LOAD_DT      DATETIME NULL,
    REC_LOAD_EPOCH   BIGINT UNSIGNED NULL
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4;

--changeset Uli Harder:staging-internal-temperature logicalFilePath:db_setup/staging.sql
CREATE TABLE IF NOT EXISTS internal_temperature
(
    EPOCH            BIGINT UNSIGNED NOT NULL,
    T_I              DECIMAL(5, 2) NOT NULL,
    H_I              DECIMAL(5, 2) NOT NULL,
    MYSTERY          TINYINT UNSIGNED NOT NULL,
    DT               CHAR(10) NOT NULL,
    `TIME`           TIME NOT NULL,
    DEW_POINT        DECIMAL(5, 2) NOT NULL,
    WATER_CONTENT    DECIMAL(5, 2) NOT NULL,
    FILENAME         VARCHAR(255) NOT NULL,
    REC_LOAD_DT      DATETIME NOT NULL,
    REC_LOAD_EPOCH   BIGINT UNSIGNED NOT NULL,
    REC_ADDED_DT     DATETIME NOT NULL,
    PRIMARY KEY (EPOCH)
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4;

--changeset Uli Harder:staging-smartmeter-tmp logicalFilePath:db_setup/staging.sql
CREATE TABLE IF NOT EXISTS smartmeter_tmp
(
    DT                 CHAR(10) NOT NULL,
    ELECTRICITY_KWH    DECIMAL(10, 3) NOT NULL,
    ELECTRICITY_GBP    DECIMAL(10, 2) NOT NULL,
    GAS_KWH            DECIMAL(18, 14) NOT NULL,
    GAS_GBP            DECIMAL(10, 2) NOT NULL,
    FILENAME           VARCHAR(255) NULL,
    REC_LOAD_DT        DATETIME NULL,
    REC_LOAD_EPOCH     BIGINT UNSIGNED NULL
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4;

--changeset Uli Harder:staging-smartmeter logicalFilePath:db_setup/staging.sql
CREATE TABLE IF NOT EXISTS smartmeter
(
    DT                 CHAR(10) NOT NULL,
    ELECTRICITY_KWH    DECIMAL(10, 3) NOT NULL,
    ELECTRICITY_GBP    DECIMAL(10, 2) NOT NULL,
    GAS_KWH            DECIMAL(18, 14) NOT NULL,
    GAS_GBP            DECIMAL(10, 2) NOT NULL,
    FILENAME           VARCHAR(255) NOT NULL,
    REC_LOAD_DT        DATETIME NOT NULL,
    REC_LOAD_EPOCH     BIGINT UNSIGNED NOT NULL,
    REC_ADDED_DT       DATETIME NOT NULL,
    PRIMARY KEY (DT)
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4;
