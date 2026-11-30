-- Watchlist: stations whose RPI dropped in the last quarter compared with the same quarter a year earlier.
-- Comparing the same months removes the effect of the season
WITH per_quarter AS (
    SELECT
        station,
        SUM(CASE WHEN kpi_day AND date BETWEEN '2023-10-01' AND '2023-12-31' THEN energy_kwh END)
            / SUM(CASE WHEN kpi_day AND date BETWEEN '2023-10-01' AND '2023-12-31' THEN expected_kwh END) AS rpi_q4_2023,
        SUM(CASE WHEN kpi_day AND date BETWEEN '2022-10-01' AND '2022-12-31' THEN energy_kwh END)
            / SUM(CASE WHEN kpi_day AND date BETWEEN '2022-10-01' AND '2022-12-31' THEN expected_kwh END) AS rpi_q4_2022
    FROM fact_daily
    GROUP BY station
)
SELECT
    station,
    ROUND(rpi_q4_2022, 3)                                         AS rpi_q4_2022,
    ROUND(rpi_q4_2023, 3)                                         AS rpi_q4_2023,
    ROUND(rpi_q4_2023 / rpi_q4_2022 - 1, 3)                       AS change
FROM per_quarter
WHERE rpi_q4_2022 IS NOT NULL
  AND rpi_q4_2023 IS NOT NULL
  AND rpi_q4_2023 / rpi_q4_2022 - 1 < -0.10                       -- a drop of more than 10%
ORDER BY change;
