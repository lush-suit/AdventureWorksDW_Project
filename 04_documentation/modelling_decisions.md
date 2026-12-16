Databases: aw_staging, aw_dw
Schemas: dim, fact, bridge, etl (audit/control)
Tables: snake_case, singular (dim.product, fact.sales_order_line)
Surrogate_keys: <entity>_key (e.g. product_key)
Natural/business_keys: <entity>_id or <entity>_nk
ETL audit columns on every table: etl_inserted_ts, etl_updated_ts, etl_batch_id

Why two sentinel rows not one — "Not Yet" (-1) means a milestone that will happen in the future (semantically forward-looking); "Unknown" (-2) means a bad or missing source value (semantically backward-looking). Conflating them hides data quality issues in the same bucket as legitimate in-flight records.

Why date_key uses YYYYMMDD rather than an identity surrogate. Trade-off: YYYYMMDD is human-readable in query results and in the accumulating snapshot updates it's trivial to spot whether a ship date is still sentinel. The argument against is that real Kimball purists want meaningless surrogates because future calendar changes shouldn't affect keys. For this project the readability win is worth more than the purity loss.

Why ISO week numbering and Monday-first weekday. Matches UK business conventions and aligns with how Power BI reports will be read by a UK audience. 

## Phase 2 outcome — modelling decisions taken

### Accumulating snapshot data limitation
Source profiling revealed the Sales OrderDate→ShipDate lag is effectively
constant (31,456 of 31,465 orders ship in exactly 7 days). All orders carry
status 5 (Shipped); no in-flight orders exist. The accumulating snapshot
pattern is therefore architecturally sound but analytically degenerate
against unmodified source data.

Decision: build the accumulating snapshot honestly, then run a labelled
simulation script (01_sql_scripts/dw/99_simulate_in_flight_orders.sql) that:
  - reverses ship dates to NULL for ~5% of recent orders (creates true
    "Not Yet" rows that the snapshot must handle)
  - perturbs ship dates on a further sample with truncated-normal noise
    (mean 7, sd 1.5, clipped to [4, 14] days) to give the lag measure
    non-trivial variance for SLA dashboards
The simulation is transparent, reversible, and labelled in every artefact
that depends on it. Limitation discussed in the report.

### Currency dimension
Profiling: 55% USD, 21% AUD, 12% CAD, 10% GBP, 1% EUR plus legacy
Deutsche Mark and French Franc rows. Five active currencies represent
genuine analytical variability. dim_currency included as SCD1.

### Sales Reason — considered and deferred
AW models a many-to-many relationship between sales orders and reasons
via Sales.SalesOrderHeaderSalesReason. Modelled correctly this requires
a bridge table from fact to dimension. Deferred to "future enhancements"
on the basis that (a) the recursive employee bridge already exercises
the bridge-table pattern in this project, (b) the marginal learning is
low, and (c) the time is better invested in accumulating snapshot
rigour and Power BI dashboard quality. Documented as a conscious scoping
decision, not an oversight.

## Phase 3 — dimension load patterns

### Audit framework
Every dimension load package wraps its data flow in Open/Close Audit Batch
Execute SQL Tasks. The package writes one row to etl.load_audit on start
(status=RUNNING, batch_id captured into a package variable), and updates
that row to SUCCESS/FAILED with rows_inserted populated on completion.
This provides operational visibility, idempotency tracking, and a basis
for runtime analysis at write-up time.

Row-level lineage: every dimension row loaded by ETL carries etl_batch_id, 
stamped via a Derived Column from the package's captured batch ID. This 
links any DW row to its originating etl.load_audit record. Sentinel
rows carry NULL, as they're created by DDL rather than ETL.

dim_territory scope: Sales.SalesTerritory also holds SalesYTD, SalesLastYear,
CostYTD and CostLastYear. These are pre-aggregated measures, not descriptive
attributes, so they're excluded from the dimension. Sales measures come from 
the fact tables instead. SalesTerritoryHistory (salesperson territory moves) 
is also out of scope, because territory is modelled as an attribute of the
order, not of the salesperson.

### Idempotency
All dimension packages designed for safe re-execution. Re-running
pkg_dim_currency on populated data inserts 0 rows: Lookup transform
matches every source row to existing dim row and routes to (currently
disconnected) Match output, which is discarded. SUCCESS audit row still
written with rows_inserted=0.

### Junk and status dimensions
dim.junk_order_status combines Sales order status (6 values) and the
online-order flag (2 values) into a 12-row Cartesian product plus sentinel.
RevisionNumber was considered and excluded: it is an unbounded edit counter,
not a low-cardinality flag, so it is retained as a degenerate attribute on
the fact. All combinations are pre-generated (not just those present in the
source) so that simulated in-flight statuses in Phase 5 resolve without
dimension changes.

Keys are deterministic (status_code * 10 + online_flag) rather than IDENTITY,
so a rebuild preserves key meaning for existing fact rows.

Static reference dimensions (junk_order_status, po_status) are deployed by
idempotent SQL scripts rather than SSIS packages: they have no operational
source, and an ETL package would add moving parts without value. Their rows
carry NULL etl_batch_id, consistent with DDL-created sentinel rows.

### USD sentinel deduplication
dim.currency includes a USD sentinel at key=-2 representing "default
currency, no FX row". Lookup pattern correctly deduplicates source
USD against this sentinel without violating the unique constraint —
proven on first load (104 rows inserted from 105 source rows).

### Third date sentinel: Not Applicable (-3)
Added after PO profiling. Three distinct meanings for a missing milestone:
-1 Not Yet (expected, still pending), -2 Unknown (bad or missing source
data), -3 Not Applicable (will never occur, e.g. ship date of a rejected
PO). Conflating these would inflate open-pipeline counts and hide data
quality issues.
