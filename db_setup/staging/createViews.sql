--liquibase formatted sql

--changeset Uli Harder:staging-extract-observations logicalFilePath:db_setup/staging.sql runOnChange:true
CREATE OR REPLACE VIEW extract_observations AS
WITH observations AS (
    SELECT JSON_EXTRACT(o.observations, '$.report_date') AS report_date,
           JSON_EXTRACT(o.observations, '$.station_geohash') AS station_geohash,
           oi.mslp,
           oi.datetime,
           oi.visibility,
           oi.humidity,
           oi.wind_speed,
           oi.temperature,
           oi.weather_code,
           oi.wind_direction,
           oi.pressure_tendency
    FROM staging.obs_tmp o,
         JSON_TABLE(JSON_EXTRACT(o.observations, '$.observation'),
                    '$[*]' COLUMNS (
                        mslp JSON PATH '$.mslp',
                        datetime JSON PATH '$.datetime',
                        humidity JSON PATH '$.humidity',
                        visibility JSON PATH '$.visibility',
                        wind_speed JSON PATH '$.wind_speed',
                        temperature JSON PATH '$.temperature',
                        weather_code JSON PATH '$.weather_code',
                        wind_direction JSON PATH '$.wind_direction',
                        pressure_tendency JSON PATH '$.pressure_tendency'
                    )) oi
),
input_for_table AS (
    SELECT TRIM(BOTH '"' FROM report_date) AS report_date,
           TRIM(BOTH '"' FROM station_geohash) AS station_geohash,
           mslp,
           TRIM(BOTH '"' FROM datetime) AS datetime,
           visibility,
           humidity,
           wind_speed,
           temperature,
           weather_code,
           TRIM(BOTH '"' FROM wind_direction) AS wind_direction,
           TRIM(BOTH '"' FROM pressure_tendency) AS pressure_tendency
    FROM observations
)
SELECT report_date AS report_date_str,
       STR_TO_DATE(report_date, '%Y-%m-%dT%TZ') AS report_date,
       station_geohash,
       mslp,
       datetime AS obs_datetime_str,
       STR_TO_DATE(datetime, '%Y-%m-%dT%TZ') AS obs_datetime,
       visibility,
       humidity,
       wind_speed,
       temperature,
       weather_code,
       wind_direction,
       pressure_tendency,
       CONCAT(report_date, '-', station_geohash) AS report_key,
       CONCAT(datetime, '-', station_geohash) AS obs_key
FROM input_for_table;

--changeset Uli Harder:staging-observations-long logicalFilePath:db_setup/staging.sql runOnChange:true
CREATE OR REPLACE VIEW observations_long AS
WITH observations_long AS (
    SELECT CAST(obs_datetime AS DATE) AS dt,
           station_geohash AS name,
           'v' AS metric,
           HOUR(obs_datetime) AS hourkey,
           obs_datetime AS date_time,
           visibility AS value
    FROM staging.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 't', HOUR(obs_datetime),
           obs_datetime, temperature
    FROM staging.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 'h', HOUR(obs_datetime),
           obs_datetime, humidity
    FROM staging.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 'p', HOUR(obs_datetime),
           obs_datetime, mslp
    FROM staging.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 'w', HOUR(obs_datetime),
           obs_datetime, wind_speed
    FROM staging.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 'dp', HOUR(obs_datetime),
           obs_datetime, NULL
    FROM staging.observations
)
SELECT dt, name, metric, hourkey, date_time, value
FROM observations_long;
