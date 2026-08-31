-- ============================================================
-- 03_transform.sql
-- Populate dim_country, fact_climate, fact_disaster_events
-- from staging tables. Pure SQL transform.
-- ============================================================

-- ---------- dim_country ----------
INSERT INTO dim_country (country_name, iso_code, entity_type)
SELECT DISTINCT
    country,
    iso_code,
    CASE
        WHEN country IN ('World','Asia','European Union (27)') THEN 'aggregate'
        ELSE 'country'
    END
FROM stg_climate_raw;

-- ---------- fact_climate ----------
INSERT INTO fact_climate (
    country_id, year, population, gdp, co2_total, co2_per_capita,
    coal_co2, oil_co2, gas_co2, cement_co2, flaring_co2, land_use_change_co2,
    methane, nitrous_oxide, total_ghg, temperature_change_from_ghg, share_global_co2
)
SELECT
    dc.country_id,
    s.year,
    s.population,
    s.gdp,
    s.co2,
    s.co2_per_capita,
    s.coal_co2,
    s.oil_co2,
    s.gas_co2,
    s.cement_co2,
    s.flaring_co2,
    s.land_use_change_co2,
    s.methane,
    s.nitrous_oxide,
    s.total_ghg,
    s.temperature_change_from_ghg,
    s.share_global_co2
FROM stg_climate_raw s
JOIN dim_country dc ON dc.country_name = s.country;

-- ---------- fact_disaster_events ----------
-- derive year and decade from start_date; all events are Nepal-only in this project
INSERT INTO fact_disaster_events (
    event_id, event_name, disaster_type, trigger_cause, start_date, end_date,
    location, districts_affected, deaths, missing, affected_people,
    damage_usd_million, bridges_destroyed, roads_km_destroyed, source,
    year, decade
)
SELECT
    event_id, event_name, disaster_type, trigger_cause, start_date, end_date,
    location, districts_affected, deaths, missing, affected_people,
    damage_usd_million, bridges_destroyed, roads_km_destroyed, source,
    CAST(SUBSTR(start_date, 1, 4) AS INTEGER) AS year,
    (CAST(SUBSTR(start_date, 1, 4) AS INTEGER) / 10) * 10 AS decade
FROM stg_disasters_raw
WHERE start_date IS NOT NULL AND start_date != '';
