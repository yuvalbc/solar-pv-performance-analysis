-- All KPIs per station: specific yield, RPI, availability and lost energy
WITH per_station AS (
    SELECT
        station,
        COUNT(*)                                                  AS days,
        SUM(energy_kwh)                                           AS energy_kwh,
        SUM(CASE WHEN kpi_day THEN 1 ELSE 0 END)                  AS kpi_days,
        SUM(CASE WHEN kpi_day THEN energy_kwh END)                AS kpi_energy,
        SUM(CASE WHEN kpi_day THEN expected_kwh END)              AS kpi_expected,
        SUM(CASE WHEN status = 'ok' THEN 1 ELSE 0 END)            AS ok_days,
        SUM(CASE WHEN status = 'down' THEN 1 ELSE 0 END)          AS down_days,
        SUM(CASE WHEN status = 'no_data' THEN 1 ELSE 0 END)       AS no_data_days,
        SUM(lost_kwh)                                             AS lost_kwh
    FROM fact_daily
    GROUP BY station
)
SELECT
    s.station,
    s.station_group,
    s.capacity_kw,
    p.days,
    ROUND(p.energy_kwh / 1000, 1)                                 AS energy_mwh,
    ROUND(p.kpi_energy / (s.capacity_kw * p.kpi_days), 2)         AS specific_yield,
    -- RPI as a ratio of sums: total energy divided by total expected energy
    ROUND(p.kpi_energy / p.kpi_expected, 3)                       AS rpi,
    ROUND(p.ok_days * 1.0 / p.days, 3)                            AS availability,
    p.down_days,
    p.no_data_days,
    ROUND(p.lost_kwh / 1000, 2)                                   AS lost_mwh,
    -- how much more it would produce if it were like the typical station (only for stations below 1)
    ROUND(GREATEST(p.kpi_expected - p.kpi_energy, 0) / 1000, 1)   AS gap_to_typical_mwh,
    RANK() OVER (ORDER BY p.kpi_energy / p.kpi_expected DESC)     AS rpi_rank
FROM per_station AS p
JOIN dim_station AS s ON p.station = s.station
ORDER BY rpi;
