USE aw_dw;
GO

CREATE TABLE dim.vendor (
    vendor_key            INT          IDENTITY(1,1) NOT NULL PRIMARY KEY,
    vendor_id             INT          NOT NULL,
    vendor_account_number VARCHAR(15)  NOT NULL,
    vendor_name           VARCHAR(50)  NOT NULL,
    credit_rating         TINYINT      NOT NULL,
    credit_rating_desc    VARCHAR(20)  NOT NULL,
    is_preferred_vendor   BIT          NOT NULL,
    is_active             BIT          NOT NULL,
    etl_inserted_ts       DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    etl_updated_ts        DATETIME2(0) NULL,
    etl_batch_id          INT          NULL,
    CONSTRAINT uq_vendor_id UNIQUE (vendor_id)
);
GO

SET IDENTITY_INSERT dim.vendor ON;
INSERT INTO dim.vendor (vendor_key, vendor_id, vendor_account_number, vendor_name,
                        credit_rating, credit_rating_desc, is_preferred_vendor, is_active)
VALUES (-1, 0, 'UNKNOWN', 'Unknown', 0, 'Unknown', 0, 0);
SET IDENTITY_INSERT dim.vendor OFF;
GO

SELECT * FROM dim.vendor;