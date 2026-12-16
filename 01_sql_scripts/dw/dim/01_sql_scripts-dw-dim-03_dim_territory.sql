USE aw_dw;
GO

CREATE TABLE dim.territory (
    territory_key        INT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    territory_id         INT          NOT NULL,
    territory_name       VARCHAR(50)  NOT NULL,
    country_region_code  VARCHAR(3)   NOT NULL,
    territory_group      VARCHAR(50)  NOT NULL,
    etl_inserted_ts      DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    etl_updated_ts       DATETIME2(0) NULL,
    etl_batch_id         INT          NULL,
    CONSTRAINT uq_territory_id UNIQUE (territory_id)
);
GO

SET IDENTITY_INSERT dim.territory ON;
INSERT INTO dim.territory (territory_key, territory_id, territory_name, country_region_code, territory_group)
VALUES (-1, 0, 'Unknown', 'UNK', 'Unknown');
SET IDENTITY_INSERT dim.territory OFF;
GO

SELECT * FROM dim.territory;