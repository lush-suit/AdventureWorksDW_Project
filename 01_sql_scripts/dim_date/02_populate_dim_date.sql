USE aw_dw;
GO

-- Sentinel rows FIRST so nothing ever accidentally inserts before them
INSERT INTO dim.date (date_key, full_date, day_name, month_name, quarter_name, year_number)
VALUES
    (-1, NULL, 'Not Yet',  'Not Yet',  'NA', NULL),   -- milestone expected, not yet reached
    (-2, NULL, 'Unknown',  'Unknown',  'NA', NULL),   -- for missing/bad source data
    (-3, NULL, 'Not Applicable', 'Not Applicable', 'NA', NULL);   -- milestone will never occur

-- Set English first day of week to Monday for ISO weekday numbering
SET DATEFIRST 1;

;WITH dates AS (
    SELECT CAST('2010-01-01' AS DATE) AS d
    UNION ALL
    SELECT DATEADD(DAY, 1, d) FROM dates WHERE d < '2025-12-31'
)
INSERT INTO dim.date (
    date_key, full_date, day_of_month, day_suffix, day_name, day_of_week, day_of_year,
    is_weekend, week_of_year_iso, month_number, month_name, month_short_name,
    quarter_number, quarter_name, year_number, year_month,
    fiscal_month, fiscal_quarter, fiscal_year
)
SELECT
    CONVERT(INT, CONVERT(VARCHAR(8), d, 112))                              AS date_key,
    d                                                                      AS full_date,
    DAY(d)                                                                 AS day_of_month,
    CASE
        WHEN DAY(d) IN (11,12,13) THEN CAST(DAY(d) AS VARCHAR(2)) + 'th'
        WHEN DAY(d) % 10 = 1 THEN CAST(DAY(d) AS VARCHAR(2)) + 'st'
        WHEN DAY(d) % 10 = 2 THEN CAST(DAY(d) AS VARCHAR(2)) + 'nd'
        WHEN DAY(d) % 10 = 3 THEN CAST(DAY(d) AS VARCHAR(2)) + 'rd'
        ELSE CAST(DAY(d) AS VARCHAR(2)) + 'th'
    END                                                                    AS day_suffix,
    DATENAME(WEEKDAY, d)                                                   AS day_name,
    DATEPART(WEEKDAY, d)                                                   AS day_of_week,
    DATEPART(DAYOFYEAR, d)                                                 AS day_of_year,
    CASE WHEN DATEPART(WEEKDAY, d) IN (6,7) THEN 1 ELSE 0 END              AS is_weekend,
    DATEPART(ISO_WEEK, d)                                                  AS week_of_year_iso,
    MONTH(d)                                                               AS month_number,
    DATENAME(MONTH, d)                                                     AS month_name,
    LEFT(DATENAME(MONTH, d), 3)                                            AS month_short_name,
    DATEPART(QUARTER, d)                                                   AS quarter_number,
    'Q' + CAST(DATEPART(QUARTER, d) AS CHAR(1))                            AS quarter_name,
    YEAR(d)                                                                AS year_number,
    YEAR(d) * 100 + MONTH(d)                                               AS year_month,
    -- Fiscal: July = fiscal month 1
    CASE WHEN MONTH(d) >= 7 THEN MONTH(d) - 6 ELSE MONTH(d) + 6 END        AS fiscal_month,
    CASE
        WHEN MONTH(d) BETWEEN  7 AND  9 THEN 1
        WHEN MONTH(d) BETWEEN 10 AND 12 THEN 2
        WHEN MONTH(d) BETWEEN  1 AND  3 THEN 3
        ELSE 4
    END                                                                    AS fiscal_quarter,
    CASE WHEN MONTH(d) >= 7 THEN YEAR(d) + 1 ELSE YEAR(d) END               AS fiscal_year
FROM dates
OPTION (MAXRECURSION 0);
