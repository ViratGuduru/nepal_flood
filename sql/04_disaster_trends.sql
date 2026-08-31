-- ============================================================
-- 04_disaster_trends.sql
-- Q: Is flood/landslide frequency and severity in Nepal rising?
-- ============================================================

-- ---- Q1: Event count per decade ----
SELECT
    decade,
    COUNT(*) AS event_count
FROM fact_disaster_events
GROUP BY decade
ORDER BY decade;

-- ---- Q2: Deaths per event, ranked worst-first (only events with reported deaths) ----
SELECT
    event_name,
    year,
    disaster_type,
    trigger_cause,
    deaths,
    missing,
    RANK() OVER (ORDER BY deaths DESC) AS deadliness_rank
FROM fact_disaster_events
WHERE deaths IS NOT NULL AND deaths != ''
ORDER BY deaths DESC;

-- ---- Q3: Running total of deaths over time (cumulative toll) ----
SELECT
    year,
    event_name,
    CAST(deaths AS INTEGER) AS deaths,
    SUM(CAST(deaths AS INTEGER)) OVER (ORDER BY year, event_id) AS cumulative_deaths
FROM fact_disaster_events
WHERE deaths IS NOT NULL AND deaths != ''
ORDER BY year;

-- ---- Q4: Bridges destroyed per event, trend over time ----
SELECT
    year,
    event_name,
    bridges_destroyed,
    SUM(bridges_destroyed) OVER (ORDER BY year, event_id) AS cumulative_bridges_lost
FROM fact_disaster_events
WHERE bridges_destroyed IS NOT NULL AND bridges_destroyed != ''
ORDER BY year;
