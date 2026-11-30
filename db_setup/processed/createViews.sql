--liquibase formatted sql

--changeset Uli Harder:processed-observations-long logicalFilePath:db_setup/processed.sql runOnChange:true
CREATE OR REPLACE VIEW observations_long AS
WITH observations_long AS (
    SELECT CAST(obs_datetime AS DATE) AS dt,
           station_geohash AS name,
           'v' AS metric,
           HOUR(obs_datetime) AS hourkey,
           obs_datetime AS date_time,
           visibility AS value
    FROM processed.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 't', HOUR(obs_datetime),
           obs_datetime, temperature
    FROM processed.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 'h', HOUR(obs_datetime),
           obs_datetime, humidity
    FROM processed.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 'p', HOUR(obs_datetime),
           obs_datetime, mslp
    FROM processed.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 'w', HOUR(obs_datetime),
           obs_datetime, wind_speed
    FROM processed.observations
    UNION ALL
    SELECT CAST(obs_datetime AS DATE), station_geohash, 'dp', HOUR(obs_datetime),
           obs_datetime, NULL
    FROM processed.observations
)
SELECT dt, name, metric, hourkey, date_time, value
FROM observations_long;
