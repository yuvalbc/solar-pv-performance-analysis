-- Specific yield by season and year. Compared per kW, because the number of stations grew over time
SELECT
    d.season,
    ROUND(SUM(CASE WHEN d.year = 2021 AND f.kpi_day THEN f.energy_kwh END)
        / SUM(CASE WHEN d.year = 2021 AND f.kpi_day THEN f.capacity_kw END), 2) AS yield_2021,
    ROUND(SUM(CASE WHEN d.year = 2022 AND f.kpi_day THEN f.energy_kwh END)
        / SUM(CASE WHEN d.year = 2022 AND f.kpi_day THEN f.capacity_kw END), 2) AS yield_2022,
    ROUND(SUM(CASE WHEN d.year = 2023 AND f.kpi_day THEN f.energy_kwh END)
        / SUM(CASE WHEN d.year = 2023 AND f.kpi_day THEN f.capacity_kw END), 2) AS yield_2023,
    ROUND(SUM(CASE WHEN f.kpi_day THEN f.energy_kwh END)
        / SUM(CASE WHEN f.kpi_day THEN f.capacity_kw END), 2)                   AS yield_all
FROM fact_daily AS f
JOIN dim_date AS d ON f.date = d.date
GROUP BY d.season, d.season_order
ORDER BY d.season_order;
