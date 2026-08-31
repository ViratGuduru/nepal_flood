-- ============================================================
-- 01_schema.sql
-- Nepal Flood & Climate Risk Analysis
-- Star-ish schema: dim_country, fact_climate, fact_disaster_events
-- ============================================================

DROP TABLE IF EXISTS fact_disaster_events;
DROP TABLE IF EXISTS fact_climate;
DROP TABLE IF EXISTS dim_country;
DROP TABLE IF EXISTS stg_climate_raw;
DROP TABLE IF EXISTS stg_disasters_raw;

-- ---------- Staging tables (raw CSV load target) ----------
CREATE TABLE stg_climate_raw (
    country                     TEXT,
    year                        INTEGER,
    iso_code                    TEXT,
    population                  REAL,
    gdp                         REAL,
    co2                         REAL,
    co2_per_capita              REAL,
    coal_co2                    REAL,
    oil_co2                     REAL,
    gas_co2                     REAL,
    cement_co2                  REAL,
    flaring_co2                 REAL,
    land_use_change_co2         REAL,
    methane                     REAL,
    nitrous_oxide               REAL,
    total_ghg                   REAL,
    temperature_change_from_ghg REAL,
    share_global_co2            REAL
);

CREATE TABLE stg_disasters_raw (
    event_id             INTEGER,
    event_name           TEXT,
    disaster_type        TEXT,
    trigger_cause         TEXT,
    start_date            TEXT,
    end_date              TEXT,
    location              TEXT,
    districts_affected    TEXT,
    deaths                INTEGER,
    missing               INTEGER,
    affected_people       INTEGER,
    damage_usd_million    REAL,
    bridges_destroyed     INTEGER,
    roads_km_destroyed    REAL,
    source                TEXT
);

-- ---------- Dimension: country ----------
CREATE TABLE dim_country (
    country_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    country_name  TEXT UNIQUE NOT NULL,
    iso_code      TEXT,
    entity_type   TEXT   -- 'country' | 'aggregate' (World, Asia, EU27)
);

-- ---------- Fact: climate / emissions, one row per country-year ----------
CREATE TABLE fact_climate (
    country_id                  INTEGER REFERENCES dim_country(country_id),
    year                        INTEGER,
    population                  REAL,
    gdp                         REAL,
    co2_total                   REAL,
    co2_per_capita              REAL,
    coal_co2                    REAL,
    oil_co2                     REAL,
    gas_co2                     REAL,
    cement_co2                  REAL,
    flaring_co2                 REAL,
    land_use_change_co2         REAL,
    methane                     REAL,
    nitrous_oxide                REAL,
    total_ghg                   REAL,
    temperature_change_from_ghg REAL,
    share_global_co2            REAL,
    PRIMARY KEY (country_id, year)
);

-- ---------- Fact: Nepal disaster events (flood/landslide/GLOF), one row per event ----------
CREATE TABLE fact_disaster_events (
    event_id             INTEGER PRIMARY KEY,
    event_name           TEXT,
    disaster_type        TEXT,     -- flood | landslide | flood_landslide | glof | glacier_collapse_flood
    trigger_cause         TEXT,     -- monsoon | glacial_lake_outburst | glacier_collapse | monsoon_glof_combined | geological
    start_date            TEXT,     -- ISO date, may be partial (year-month-01 when day unknown)
    end_date              TEXT,
    location               TEXT,
    districts_affected    TEXT,
    deaths                INTEGER,
    missing                INTEGER,
    affected_people       INTEGER,
    damage_usd_million    REAL,
    bridges_destroyed      INTEGER,
    roads_km_destroyed    REAL,
    source                TEXT,
    year                  INTEGER,  -- derived, for joining to fact_climate
    decade                 INTEGER  -- derived
);
