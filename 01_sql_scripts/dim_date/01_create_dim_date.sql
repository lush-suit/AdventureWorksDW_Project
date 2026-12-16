USE aw_dw;
GO

CREATE TABLE dim.date (
    date_key           INT         NOT NULL PRIMARY KEY,  -- YYYYMMDD, or -1 for 'Not Yet'
    full_date          DATE        NULL,
    day_of_month       TINYINT     NULL,
    day_suffix         VARCHAR(4)  NULL,   -- 1st, 2nd, 3rd
    day_name           VARCHAR(20) NULL,
    day_of_week        TINYINT     NULL,   -- 1=Mon ... 7=Sun (ISO)
    day_of_year        SMALLINT    NULL,
    is_weekend         BIT         NULL,
    week_of_year_iso   TINYINT     NULL,
    month_number       TINYINT     NULL,
    month_name         VARCHAR(20) NULL,
    month_short_name   CHAR(3)     NULL,
    quarter_number     TINYINT     NULL,
    quarter_name       CHAR(2)     NULL,   -- Q1, Q2, Q3, Q4
    year_number        SMALLINT    NULL,
    year_month         INT         NULL,   -- YYYYMM, useful for Power BI sort
    -- Fiscal (AW: July = fiscal month 1)
    fiscal_month       TINYINT     NULL,
    fiscal_quarter     TINYINT     NULL,
    fiscal_year        SMALLINT    NULL,
    -- Audit
    etl_inserted_ts    DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME()
);
