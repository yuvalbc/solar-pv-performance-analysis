-- Availability over time: how many station-days were ok, down or without data, each month
SELECT
    d.year_month,
    COUNT(*)                                                      AS station_days,
    ROUND(AVG(CASE WHEN f.status = 'ok' THEN 1.0 ELSE 0 END), 3)  AS availability,
    SUM(CASE WHEN f.status = 'down' THEN 1 ELSE 0 END)            AS down_days,
    SUM(CASE WHEN f.status = 'no_data' THEN 1 ELSE 0 END)         AS no_data_days,
    ROUND(SUM(f.lost_kwh) / 1000, 2)                              AS lost_mwh
FROM fact_daily AS f
JOIN dim_date AS d ON f.date = d.date
GROUP BY d.year_month
ORDER BY d.year_month;
