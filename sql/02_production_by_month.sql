-- Production by month: energy (valid days), number of stations, data coverage and specific yield
SELECT
    d.year_month,
    d.season,
    ROUND(SUM(f.energy_kwh) / 1000, 1)                               AS energy_mwh,
    COUNT(DISTINCT f.station)                                        AS stations,
    ROUND(AVG(CASE WHEN f.is_valid THEN 1.0 ELSE 0 END), 3)          AS data_coverage,
    ROUND(SUM(CASE WHEN f.kpi_day THEN f.energy_kwh END)
        / SUM(CASE WHEN f.kpi_day THEN f.capacity_kw END), 2)        AS specific_yield
FROM fact_daily AS f
JOIN dim_date AS d ON f.date = d.date
GROUP BY d.year_month, d.season
ORDER BY d.year_month;
