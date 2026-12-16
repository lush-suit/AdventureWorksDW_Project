USE aw_dw;
GO

CREATE TABLE dim.junk_order_status (
    order_status_key     INT          NOT NULL PRIMARY KEY,   -- deterministic, not IDENTITY
    order_status_code    TINYINT      NOT NULL,
    order_status_desc    VARCHAR(20)  NOT NULL,
    order_status_group   VARCHAR(20)  NOT NULL,               -- Open / Fulfilled / Not fulfilled
    is_online_order      BIT          NOT NULL,
    order_channel        VARCHAR(10)  NOT NULL,               -- Online / Reseller
    etl_inserted_ts      DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    etl_updated_ts       DATETIME2(0) NULL,
    etl_batch_id         INT          NULL,
    CONSTRAINT uq_junk_order_status UNIQUE (order_status_code, is_online_order)
);
GO

-- Sentinel
INSERT INTO dim.junk_order_status
    (order_status_key, order_status_code, order_status_desc, order_status_group, is_online_order, order_channel)
VALUES (-1, 0, 'Unknown', 'Unknown', 0, 'Unknown');
GO

-- Cartesian product: every status x every channel
INSERT INTO dim.junk_order_status
    (order_status_key, order_status_code, order_status_desc, order_status_group, is_online_order, order_channel)
SELECT
    s.code * 10 + f.flag,          -- key 10 = In process/Reseller, 11 = In process/Online, ... 51 = Shipped/Online
    s.code, s.descr, s.grp,
    f.flag, f.channel
FROM (VALUES
        (1, 'In process',  'Open'),
        (2, 'Approved',    'Open'),
        (3, 'Backordered', 'Open'),
        (4, 'Rejected',    'Not fulfilled'),
        (5, 'Shipped',     'Fulfilled'),
        (6, 'Cancelled',   'Not fulfilled')
     ) AS s(code, descr, grp)
CROSS JOIN (VALUES
        (0, 'Reseller'),
        (1, 'Online')
     ) AS f(flag, channel)
WHERE NOT EXISTS (
    SELECT 1 FROM dim.junk_order_status j
    WHERE j.order_status_code = s.code AND j.is_online_order = f.flag
);
GO

SELECT * FROM dim.junk_order_status ORDER BY order_status_key;