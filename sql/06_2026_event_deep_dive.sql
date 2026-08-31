-- ============================================================
-- 06_2026_event_deep_dive.sql
-- Q: How does the Aug 2026 Langtang glacier-collapse flood compare
--    to 2024 and 2025 events? What's the human/infra toll?
-- ============================================================

-- ---- Q1: 2024 vs 2025 vs 2026 side-by-side ----
SELECT
    event_name,
    year,
    trigger_cause,
    deaths,
    missing,
    affected_people,
    bridges_destroyed,
    roads_km_destroyed
FROM fact_disaster_events
WHERE year IN (2024, 2025, 2026)
ORDER BY start_date;

-- ---- Q2: Deaths-per-bridge-destroyed as a rough severity-per-infra-loss ratio ----
SELECT
    event_name,
    year,
    CAST(deaths AS INTEGER) AS deaths,
    bridges_destroyed,
    ROUND(CAST(deaths AS REAL) / NULLIF(bridges_destroyed, 0), 1) AS deaths_per_bridge_lost
FROM fact_disaster_events
WHERE bridges_destroyed IS NOT NULL AND bridges_destroyed != '' AND deaths != ''
ORDER BY year;

-- ---- Q3: 2026 event's share of ALL historical recorded deaths and missing in this dataset ----
WITH totals AS (
    SELECT
        SUM(CAST(NULLIF(deaths,'') AS INTEGER)) AS all_time_deaths,
        SUM(CAST(NULLIF(missing,'') AS INTEGER)) AS all_time_missing
    FROM fact_disaster_events
)
SELECT
    fde.event_name,
    fde.deaths,
    fde.missing,
    t.all_time_deaths,
    ROUND(100.0 * CAST(fde.deaths AS REAL) / t.all_time_deaths, 1) AS pct_of_alltime_deaths
FROM fact_disaster_events fde, totals t
WHERE fde.event_id = 11;

-- ---- Q4: Trigger cause breakdown — how many events by cause, and which cause is deadliest on average ----
SELECT
    trigger_cause,
    COUNT(*) AS event_count,
    SUM(CAST(NULLIF(deaths,'') AS INTEGER)) AS total_deaths,
    ROUND(AVG(CAST(NULLIF(deaths,'') AS REAL)), 1) AS avg_deaths_per_event
FROM fact_disaster_events
GROUP BY trigger_cause
ORDER BY total_deaths DESC;

-- ---- Q5: Districts affected by the 2026 event, split out one per row ----
-- (SQLite lacks a native split-to-rows; recursive CTE walks the space-delimited list)
WITH RECURSIVE split(event_id, district, rest) AS (
    SELECT
        event_id,
        '',
        districts_affected || ' '
    FROM fact_disaster_events
    WHERE event_id = 11

    UNION ALL

    SELECT
        event_id,
        SUBSTR(rest, 1, INSTR(rest, ' ') - 1),
        SUBSTR(rest, INSTR(rest, ' ') + 1)
    FROM split
    WHERE rest != ''
)
SELECT district
FROM split
WHERE district != ''
ORDER BY district;
