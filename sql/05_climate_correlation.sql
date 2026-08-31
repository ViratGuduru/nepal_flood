-- ============================================================
-- 05_climate_correlation.sql
-- Q: Does Nepal disaster frequency/severity track global warming trend?
-- ============================================================

-- ---- Q1: Nepal disaster events joined against world temperature-change-from-GHG, by year ----
WITH nepal_events_by_year AS (
    SELECT year, COUNT(*) AS event_count, SUM(CAST(NULLIF(deaths,'') AS INTEGER)) AS total_deaths
    FROM fact_disaster_events
    GROUP BY year
),
world_temp AS (
    SELECT fc.year, fc.temperature_change_from_ghg, fc.co2_total AS world_co2_total
    FROM fact_climate fc
    JOIN dim_country dc ON dc.country_id = fc.country_id
    WHERE dc.country_name = 'World'
)
SELECT
    wt.year,
    wt.temperature_change_from_ghg AS world_temp_change_c,
    wt.world_co2_total,
    COALESCE(ne.event_count, 0) AS nepal_events_that_year,
    ne.total_deaths
FROM world_temp wt
LEFT JOIN nepal_events_by_year ne ON ne.year = wt.year
WHERE wt.year >= 1975
ORDER BY wt.year;

-- ---- Q2: Decade rollup — disaster count & severity vs decade-average world temp change ----
WITH world_by_decade AS (
    SELECT
        (fc.year / 10) * 10 AS decade,
        AVG(fc.temperature_change_from_ghg) AS avg_temp_change_c,
        AVG(fc.co2_total) AS avg_world_co2
    FROM fact_climate fc
    JOIN dim_country dc ON dc.country_id = fc.country_id
    WHERE dc.country_name = 'World'
    GROUP BY (fc.year / 10) * 10
),
disasters_by_decade AS (
    SELECT
        decade,
        COUNT(*) AS event_count,
        SUM(CAST(NULLIF(deaths,'') AS INTEGER)) AS total_deaths
    FROM fact_disaster_events
    GROUP BY decade
)
SELECT
    w.decade,
    ROUND(w.avg_temp_change_c, 3) AS avg_world_temp_change_c,
    ROUND(w.avg_world_co2, 0) AS avg_world_co2_mt,
    COALESCE(d.event_count, 0) AS nepal_disaster_events,
    d.total_deaths
FROM world_by_decade w
LEFT JOIN disasters_by_decade d ON d.decade = w.decade
ORDER BY w.decade;

-- ---- Q3: Nepal's own emissions vs India/China (context: Nepal is a negligible emitter but bears major impact) ----
SELECT
    dc.country_name,
    fc.year,
    fc.co2_per_capita,
    fc.share_global_co2
FROM fact_climate fc
JOIN dim_country dc ON dc.country_id = fc.country_id
WHERE dc.country_name IN ('Nepal','India','China','World')
  AND fc.year IN (1990, 2000, 2010, 2020, 2023)
ORDER BY fc.year, dc.country_name;

-- ---- Q4: ROLLUP-style grand total — total Nepal disaster deaths/events, all-time vs by decade ----
SELECT
    COALESCE(CAST(decade AS TEXT), 'ALL DECADES') AS decade_label,
    COUNT(*) AS event_count,
    SUM(CAST(NULLIF(deaths,'') AS INTEGER)) AS total_deaths
FROM fact_disaster_events
GROUP BY decade

UNION ALL

SELECT
    'ALL DECADES (TOTAL)',
    COUNT(*),
    SUM(CAST(NULLIF(deaths,'') AS INTEGER))
FROM fact_disaster_events
ORDER BY decade_label;
