2. Reconstructed SQL Query
Based on your IDE screenshot, here is the exact query you are currently running:

SQL
WITH base AS (
    SELECT 
        r.pk,
        r.latestcomment, 
        r.system, 
        r.activity_id, 
        r.trade_id, 
        r.ispendingmatch,
        r.transactionstatus
    FROM statradeaffirmation.records r
    WHERE r.activestatus = 0
    ORDER BY r.pk DESC
    LIMIT 50
)
SELECT 
    b.latestcomment IS NOT NULL AS has_comments, 
    b.latestcomment,
    b.pk, 
    encode(b.pk, 'hex')::uuid AS pk_uuid,
    gl.recordpk, 
    encode(gl.pk, 'hex')::uuid AS gl_pk_uuid,
    g.pk, 
    encode(g.pk, 'hex')::uuid AS g_pk_uuid,
    b.system, 
    b.activity_id, 
    b.trade_id, 
    b.ispendingmatch, 
    b.transactionstatus,
    g.matchname, 
    g.confidence, 
    g.recordcount
FROM base b
JOIN statradeaffirmation.grouprecordlink gl ON gl.recordpk = b.pk
JOIN statradeaffirmation.groups g ON g.pk = gl.grouppk
WHERE nullif(encode(gl.recordpk, 'hex'), '') IS NOT NULL
  AND nullif(encode(g.pk, 'hex'), '') IS NOT NULL
ORDER BY b.pk DESC;

-- 4. Optimized SQL Query
-- By removing the redundant functions and simplifying the filters, we get a much faster execution plan:

SQL
WITH base AS (
    SELECT 
        r.pk,
        r.latestcomment, 
        r.system, 
        r.activity_id, 
        r.trade_id, 
        r.ispendingmatch,
        r.transactionstatus
    FROM statradeaffirmation.records r
    WHERE r.activestatus = 0
    ORDER BY r.pk DESC
    LIMIT 50
)
SELECT 
    (b.latestcomment IS NOT NULL) AS has_comments, 
    b.latestcomment,
    b.pk, 
    encode(b.pk, 'hex')::uuid AS pk_uuid,
    gl.recordpk, 
    encode(gl.pk, 'hex')::uuid AS gl_pk_uuid,
    g.pk, 
    encode(g.pk, 'hex')::uuid AS g_pk_uuid,
    b.system, 
    b.activity_id, 
    b.trade_id, 
    b.ispendingmatch, 
    b.transactionstatus,
    g.matchname, 
    g.confidence, 
    g.recordcount
FROM base b
-- Inner Joins inherently drop NULL values; no extra functional WHERE clause is needed
JOIN statradeaffirmation.grouprecordlink gl ON gl.recordpk = b.pk
JOIN statradeaffirmation.groups g ON g.pk = gl.grouppk
ORDER BY b.pk DESC;

-- Recommended Architectural Changes (Indexes):
-- To make the base CTE lightning-fast, you should have a composite index targeting exactly how the CTE sorts and filters data:

-- SQL
CREATE INDEX IF NOT EXISTS ix_records_activestatus_pk_desc 
ON statradeaffirmation.records (activestatus, pk DESC);


EXPLAIN (ANALYZE, BUFFERS, COSTS, TIMING)
WITH base AS (
    SELECT r.pk, r.latestcomment 
    FROM statradeaffirmation.records r
    WHERE r.activestatus = 0
    ORDER BY r.pk DESC
    LIMIT 50
)
SELECT * FROM base;


-- Profile Server Block Storage (RAM vs. SSD)
-- To evaluate if your system is suffering from disk bottlenecking or lack of memory pool capacity, append BUFFERS to your plan trace:

-- SQL

EXPLAIN (ANALYZE, BUFFERS)
SELECT pk, latestcomment 
FROM statradeaffirmation.records 
WHERE activestatus = 0 
LIMIT 50;


-- 4. Refactored & Optimized SQL Query
-- By stripping out runtime formatting constraints and relying on declarative relationships, the optimized query layout permits the engine to deploy fast, index-driven paths:

-- SQL
WITH base AS (
    SELECT 
        r.pk,
        r.latestcomment, 
        r.system, 
        r.activity_id, 
        r.trade_id, 
        r.ispendingmatch,
        r.transactionstatus
    FROM statradeaffirmation.records r
    WHERE r.activestatus = 0
    ORDER BY r.pk DESC
    LIMIT 50
)
SELECT 
    (b.latestcomment IS NOT NULL) AS has_comments, 
    b.latestcomment,
    b.pk, 
    encode(b.pk, 'hex')::uuid AS pk_uuid,
    gl.recordpk, 
    encode(gl.pk, 'hex')::uuid AS gl_pk_uuid,
    g.pk, 
    encode(g.pk, 'hex')::uuid AS g_pk_uuid,
    b.system, 
    b.activity_id, 
    b.trade_id, 
    b.ispendingmatch, 
    b.transactionstatus,
    g.matchname, 
    g.confidence, 
    g.recordcount
FROM base b
-- Inner Joins inherently drop NULL values; no extra functional WHERE clause is needed
JOIN statradeaffirmation.grouprecordlink gl ON gl.recordpk = b.pk
JOIN statradeaffirmation.groups g ON g.pk = gl.grouppk
ORDER BY b.pk DESC;

-- Crucial Architectural Support: Composite Index Strategy
-- To eliminate memory sorting costs entirely inside the CTE, execute the following index design pattern:

-- SQL
CREATE INDEX IF NOT EXISTS ix_records_activestatus_pk_desc 
ON statradeaffirmation.records (activestatus, pk DESC);