-- Fleet-level KPIs for the whole period
SELECT
    COUNT(DISTINCT station)                                          AS stations,
    ROUND(SUM(energy_kwh) / 1000, 1)                                 AS total_energy_mwh,
    -- specific yield: kWh per installed kW per day, KPI days only
    ROUND(SUM(CASE WHEN kpi_day THEN energy_kwh END)
        / SUM(CASE WHEN kpi_day THEN capacity_kw END), 2)            AS specific_yield,
    -- availability: share of days when the station worked and reported
    ROUND(AVG(CASE WHEN status = 'ok' THEN 1.0 ELSE 0 END), 3)       AS availability,
    ROUND(AVG(CASE WHEN is_valid THEN 1.0 ELSE 0 END), 3)            AS data_coverage,
    ROUND(SUM(lost_kwh) / 1000, 1)                                   AS lost_energy_mwh
FROM fact_daily;
