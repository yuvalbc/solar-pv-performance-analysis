-- Is a panel-level optimizer worth it?
-- station_group puts Flexible PV in its own group, because they all have no optimizer and are all weak
SELECT
    s.station_group,
    COUNT(DISTINCT f.station)                                     AS stations,
    ROUND(SUM(CASE WHEN f.kpi_day THEN f.energy_kwh END)
        / SUM(CASE WHEN f.kpi_day THEN f.expected_kwh END), 3)    AS rpi,
    ROUND(SUM(CASE WHEN f.kpi_day THEN f.energy_kwh END)
        / SUM(CASE WHEN f.kpi_day THEN f.capacity_kw END), 2)     AS specific_yield,
    ROUND(AVG(CASE WHEN f.status = 'ok' THEN 1.0 ELSE 0 END), 3)  AS availability,
    ROUND(AVG(CASE WHEN f.is_valid THEN 1.0 ELSE 0 END), 3)       AS data_coverage
FROM fact_daily AS f
JOIN dim_station AS s ON f.station = s.station
GROUP BY s.station_group
ORDER BY rpi DESC;
