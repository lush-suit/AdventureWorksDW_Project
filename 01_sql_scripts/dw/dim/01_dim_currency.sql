USE aw_dw;
GO

CREATE TABLE dim.currency (
    currency_key       INT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    currency_code      CHAR(3)      NOT NULL,
    currency_name      VARCHAR(50)  NOT NULL,
    etl_inserted_ts    DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    etl_updated_ts     DATETIME2(0) NULL,
    etl_batch_id       INT          NULL,
    CONSTRAINT uq_currency_code UNIQUE (currency_code)
);

-- Sentinel
SET IDENTITY_INSERT dim.currency ON;
INSERT INTO dim.currency (currency_key, currency_code, currency_name)
VALUES
    (-1, 'UNK', 'Unknown'),
    (-2, 'USD', 'United States Dollar (default — no FX row)');
SET IDENTITY_INSERT dim.currency OFF;