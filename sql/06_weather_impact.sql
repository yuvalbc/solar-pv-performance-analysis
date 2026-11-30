-- Weather impact on the specific yield of the typical station (fleet median) on each day
WITH days AS (
    SELECT DISTINCT date, fleet_median_sy
    FROM fact_daily
    WHERE fleet_median_sy IS NOT NULL
)
SELECT
    'rain'                                                        AS factor,
    w.rain_band                                                   AS band,
    COUNT(*)                                                      AS days,
    ROUND(AVG(d.fleet_median_sy), 2)                              AS avg_yield
FROM days AS d
JOIN weather_daily AS w ON d.date = w.date
WHERE w.rain_band IS NOT NULL
GROUP BY w.rain_band

UNION ALL

-- temperature: dry days only, so the rain doesn't confuse the picture
SELECT
    'temperature (dry days)',
    w.temp_band,
    COUNT(*),
    ROUND(AVG(d.fleet_median_sy), 2)
FROM days AS d
JOIN weather_daily AS w ON d.date = w.date
WHERE w.rain_mm < 1 AND w.temp_band IS NOT NULL
GROUP BY w.temp_band

ORDER BY factor, avg_yield;
