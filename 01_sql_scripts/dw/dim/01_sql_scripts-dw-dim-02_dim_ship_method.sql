USE aw_dw;
GO

CREATE TABLE dim.ship_method (
    ship_method_key    INT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ship_method_id     INT          NOT NULL,
    ship_method_name   VARCHAR(50)  NOT NULL,
    ship_base_rate     MONEY        NULL,
    ship_rate          MONEY        NULL,
    etl_inserted_ts    DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    etl_updated_ts     DATETIME2(0) NULL,
    etl_batch_id       INT          NULL,
    CONSTRAINT uq_ship_method_id UNIQUE (ship_method_id)
);
GO

SET IDENTITY_INSERT dim.ship_method ON;
INSERT INTO dim.ship_method (ship_method_key, ship_method_id, ship_method_name)
VALUES (-1, 0, 'Unknown');
SET IDENTITY_INSERT dim.ship_method OFF;
GO

SELECT * FROM dim.ship_method;