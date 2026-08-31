-- ============================================================
-- 07_reporting_views.sql
-- ============================================================

DROP VIEW IF EXISTS vw_nepal_disaster_timeline;
DROP VIEW IF EXISTS vw_decade_climate_disaster_rollup;
DROP VIEW IF EXISTS vw_2026_vs_historical;

CREATE VIEW vw_nepal_disaster_timeline AS
SELECT
    event_id,
    event_name,
    year,
    disaster_type,
    trigger_cause,
    deaths,
    missing,
    bridges_destroyed,
    CASE
        WHEN CAST(NULLIF(deaths,'') AS INTEGER) >= 500 THEN 'catastrophic'
        WHEN CAST(NULLIF(deaths,'') AS INTEGER) >= 100 THEN 'severe'
        WHEN CAST(NULLIF(deaths,'') AS INTEGER) >= 1   THEN 'moderate'
        ELSE 'minor_or_unrecorded'
    END AS severity_tier
FROM fact_disaster_events
ORDER BY year;

CREATE VIEW vw_decade_climate_disaster_rollup AS
WITH world_by_decade AS (
    SELECT (fc.year/10)*10 AS decade, AVG(fc.temperature_change_from_ghg) AS avg_temp_change_c
    FROM fact_climate fc JOIN dim_country dc ON dc.country_id = fc.country_id
    WHERE dc.country_name = 'World'
    GROUP BY (fc.year/10)*10
),
disasters AS (
    SELECT decade, COUNT(*) AS event_count, SUM(CAST(NULLIF(deaths,'') AS INTEGER)) AS total_deaths
    FROM fact_disaster_events GROUP BY decade
)
SELECT w.decade, ROUND(w.avg_temp_change_c,3) AS avg_world_temp_change_c,
       COALESCE(d.event_count,0) AS nepal_events, d.total_deaths
FROM world_by_decade w LEFT JOIN disasters d ON d.decade = w.decade
ORDER BY w.decade;

CREATE VIEW vw_2026_vs_historical AS
SELECT
    '2026 event' AS bucket, deaths, missing, bridges_destroyed
FROM fact_disaster_events WHERE event_id = 11
UNION ALL
SELECT
    'all prior events combined',
    SUM(CAST(NULLIF(deaths,'') AS INTEGER)),
    SUM(CAST(NULLIF(missing,'') AS INTEGER)),
    SUM(bridges_destroyed)
FROM fact_disaster_events WHERE event_id != 11;
