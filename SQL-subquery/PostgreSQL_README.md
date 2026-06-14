# PostgreSQL Master Notes & Performance Guide

## Table of Contents

1. PostgreSQL Schema Analysis
2. Query Optimization
3. Indexing Strategy
4. EXPLAIN ANALYZE
5. Window Functions
6. GROUP BY vs Window Functions
7. Running Total / Cumulative Sum
8. ROW_NUMBER vs RANK vs DENSE_RANK
9. PostgreSQL Interview Questions
10. Performance Troubleshooting Checklist
11. Best Practices

---

# PostgreSQL Schema Analysis

## records Table
Visible columns:
- pk
- latestcomment
- system
- activity_id
- trade_id
- ispendingmatch
- transactionstatus
- activestatus

Indexes:
- ispendingmatch_idx
- ix_assignedto
- ix_businesskey1
- ix_lastupdated
- ix_publication_system
- ix_ractivestatusdtecreated
- ix_ractivestatuslastupdated
- ix_recordactivestatuslastupdtd
- ix_recordsactivestatus

## grouprecordlink Table
Columns:
- pk
- recordpk
- grouppk

Indexes:
- ix_grouprecordlinkgrouppk
- ix_grouprecordlinkrecordpk

## groups Table
Columns:
- recordcount
- pk
- activestatus
- assignedto
- donotpurgebefore
- confidence
- groupname
- matchstatus
- matchname
- datetimestamp
- timestampzoneid
- comments

Indexes:
- ix_groupsstatus
- ix_groupsstatusdate

---

# Optimized Query Example

```sql
SELECT
    r.pk AS record_pk,
    (r.latestcomment IS NOT NULL) AS has_comments,
    r.latestcomment,
    r.system,
    r.activity_id,
    r.trade_id,
    r.ispendingmatch,
    r.transactionstatus,
    gl.pk AS grouprecordlink_pk,
    g.pk AS group_pk,
    g.groupname,
    g.matchname,
    g.confidence,
    g.recordcount
FROM statradeaffirmation.records r
INNER JOIN statradeaffirmation.grouprecordlink gl
    ON gl.recordpk = r.pk
INNER JOIN statradeaffirmation.groups g
    ON g.pk = gl.grouppk
WHERE r.activestatus = 0
ORDER BY r.pk DESC;
```

# Index Recommendation

```sql
CREATE INDEX ix_records_activestatus_pk_desc
ON statradeaffirmation.records
(
    activestatus,
    pk DESC
);
```
# Performance Analysis Query

```sql
EXPLAIN (ANALYZE, BUFFERS, VERBOSE)
WITH latest_records AS (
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
    lr.pk,
    lr.latestcomment,
    gl.pk,
    g.pk
FROM latest_records lr
INNER JOIN statradeaffirmation.grouprecordlink gl
    ON gl.recordpk = lr.pk
INNER JOIN statradeaffirmation.groups g
    ON g.pk = gl.grouppk;
```

# GROUP BY vs WINDOW FUNCTION

```sql
SELECT e.subject,
       SUM(e.score) AS subject_total
FROM exam_scores e
GROUP BY e.subject;
```

```sql
SELECT e.*,
       SUM(e.score) OVER(PARTITION BY e.subject) AS subject_total
FROM exam_scores e;
```
## This image demonstrates the difference between GROUP BY Aggregation and a Window Function.

# Query 1: GROUP BY

```sql
SELECT
    e.subject,
    SUM(e.score) AS subject_total
FROM exam_scores e
GROUP BY e.subject;
```

# Query 2: Window Function

```sql
SELECT
    e.*,
    SUM(e.score) OVER (
        PARTITION BY e.subject
    ) AS subject_total
FROM exam_scores e;
```
# PostgreSQL Example Using Your Tables
## Suppose you want total records in each group.
# GROUP BY Version

``` sql
SELECT
    g.pk,
    g.groupname,
    COUNT(gl.recordpk) AS total_records
FROM statradeaffirmation.groups g
JOIN statradeaffirmation.grouprecordlink gl
    ON gl.grouppk = g.pk
GROUP BY
    g.pk,
    g.groupname;
```
## Window Function Version
```sql
SELECT
    g.pk,
    g.groupname,
    gl.recordpk,
    COUNT(*) OVER (
        PARTITION BY g.pk
    ) AS total_records
FROM statradeaffirmation.groups g
JOIN statradeaffirmation.grouprecordlink gl
    ON gl.grouppk = g.pk;
```

# Most Common Window Functions in PostgreSQL

## Row Number
```sql
SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY subject
        ORDER BY score DESC
    ) AS rn
FROM exam_scores;
```

## Rank
```sql
SELECT
    *,
    RANK() OVER (
        PARTITION BY subject
        ORDER BY score DESC
    ) AS rank_no
FROM exam_scores;
```

## Running Total
```sql
SELECT
    *,
    SUM(score) OVER (
        ORDER BY exam_date
    ) AS running_total
FROM exam_scores;
```

## Previous Row Value
```sql
SELECT
    *,
    LAG(score) OVER (
        ORDER BY exam_date
    ) AS previous_score
FROM exam_scores;
```

## Next Row Value
```sql
SELECT
    *,
    LEAD(score) OVER (
        ORDER BY exam_date
    ) AS next_score
FROM exam_scores;
```

# GROUP BY collapses rows. Window functions preserve rows.
## Table creation script for demonstrating a Rolling Total / Cumulative Sum using Window Functions.

# Running Total Example

```sql
CREATE TABLE bank_transactions (
    transaction_id INT PRIMARY KEY,
    account_holder VARCHAR(100),
    transaction_date DATE,
    transaction_type VARCHAR(20),
    amount DECIMAL(10,2)
);
```


# Sample Data

```sql
INSERT INTO bank_transactions
(transaction_id, account_holder, transaction_date, transaction_type, amount)
VALUES
(1, 'Shubham', '2026-01-01', 'DEPOSIT', 1000),
(2, 'Shubham', '2026-01-03', 'WITHDRAW', -200),
(3, 'Shubham', '2026-01-05', 'DEPOSIT', 500),
(4, 'Shubham', '2026-01-07', 'WITHDRAW', -100),
(5, 'Rahul', '2026-01-01', 'DEPOSIT', 2000),
(6, 'Rahul', '2026-01-04', 'WITHDRAW', -300),
(7, 'Rahul', '2026-01-06', 'DEPOSIT', 400);
(8, 'Santosh', '2025-01-01', 'DEPOSIT', 1000),
(9, 'Santosh', '2025-01-05', 'WITHDRAWAL', 200),
(10, 'Santosh', '2025-01-10', 'DEPOSIT', 500),
(11, 'Santosh', '2025-01-15', 'WITHDRAWAL', 100),
(12, 'Santosh', '2025-01-20', 'DEPOSIT', 700);
```

# Running Total / Cumulative Sum Query

## Since withdrawals are already stored as negative values, the query becomes very simple:

```sql
SELECT
    transaction_id,
    account_holder,
    transaction_date,
    transaction_type,
    amount,
    SUM(amount) OVER (
        PARTITION BY account_holder
        ORDER BY transaction_date, transaction_id
    ) AS running_balance
FROM bank_transactions
ORDER BY account_holder, transaction_date;
```

# Advanced Version (Explicit Window Frame)
## In production and interviews, it's good to write:

```sql
SELECT
    transaction_id,
    account_holder,
    transaction_date,
    amount,
    SUM(amount) OVER (
        PARTITION BY account_holder
        ORDER BY transaction_date, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING
                 AND CURRENT ROW
    ) AS running_balance
FROM bank_transactions;
```
## This query demonstrates the difference between:

- ROW_NUMBER()
- RANK()
- DENSE_RANK()

## Easy Memory Trick

ROW_NUMBER()
= Unique number for every row

RANK()
= Same rank for ties + gaps

DENSE_RANK()
= Same rank for ties + no gaps

## Ranking Formula Visualization

Scores: 95, 90, 90, 80

ROW_NUMBER  : 1, 2, 3, 4
RANK        : 1, 2, 2, 4
DENSE_RANK  : 1, 2, 2, 3

### Used with Window Functions.

```sql
SELECT
    e.student_id,
    s.name,
    s.branch,

    SUM(e.score) AS total_score,

    ROW_NUMBER() OVER (
        PARTITION BY s.branch
        ORDER BY SUM(e.score) DESC
    ) AS row_num,

    RANK() OVER (
        PARTITION BY s.branch
        ORDER BY SUM(e.score) DESC
    ) AS rank_num,

    DENSE_RANK() OVER (
        PARTITION BY s.branch
        ORDER BY SUM(e.score) DESC
    ) AS dense_rank_num

FROM exam_scores e

INNER JOIN students s
    ON s.student_id = e.student_id

GROUP BY
    e.student_id,
    s.name,
    s.branch;
```

## Rolling Total / Running Balance

```sql
SELECT
    transaction_id,
    account_holder,
    transaction_date,
    transaction_type,
    amount,

    SUM(
        CASE
            WHEN transaction_type = 'DEPOSIT'
            THEN amount
            ELSE -amount
        END
    ) OVER (
        PARTITION BY account_holder
        ORDER BY transaction_date
    ) AS running_balance

FROM bank_transactions
ORDER BY transaction_date;
```

### The cumulative sum is:
### For each row:

- PARTITION BY → restarts calculation for each account holder.
- ORDER BY → processes transactions chronologically.
- SUM OVER() → keeps all rows while calculating a running total.

## Running Total per Customer

```sql
SELECT
    account_holder,
    transaction_date,
    amount,

    SUM(amount) OVER (
        PARTITION BY account_holder
        ORDER BY transaction_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_amount

FROM bank_transactions;
```

# Banking Balance Example (Best Practice)

```sql
SELECT
    account_holder,
    transaction_date,
    transaction_type,
    amount,

    SUM(
        CASE
            WHEN transaction_type = 'DEPOSIT'
                THEN amount
            WHEN transaction_type = 'WITHDRAWAL'
                THEN -amount
        END
    ) OVER (
        PARTITION BY account_holder
        ORDER BY transaction_date, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS account_balance

FROM bank_transactions;
```

### Using ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW is the preferred PostgreSQL interview and production pattern because it explicitly defines the running window.



```sql
SELECT
    transaction_id,
    account_holder,
    transaction_date,
    amount,
    SUM(amount) OVER (
        PARTITION BY account_holder
        ORDER BY transaction_date, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_balance
FROM bank_transactions;
```

# ROW_NUMBER vs RANK vs DENSE_RANK

ROW_NUMBER:
95->1, 90->2, 90->3, 80->4

RANK:
95->1, 90->2, 90->2, 80->4

DENSE_RANK:
95->1, 90->2, 90->2, 80->3

# EXPLAIN ANALYZE

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM records;
```

Good signs:
- Index Scan
- Bitmap Index Scan
- Index Only Scan

Bad signs:
- Seq Scan
- External Sort
- Hash Join on huge tables

# Best Practices

1. Use explicit JOINs.
2. Avoid SELECT *.
3. Index JOIN columns.
4. Index WHERE columns.
5. Use EXPLAIN ANALYZE.
6. Fetch only required columns.
7. Avoid functions in WHERE clauses.
8. Use window functions for ranking.
9. Use ROW_NUMBER for deduplication.
10. Monitor pg_stat_statements.
