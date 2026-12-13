# SQL (MySQL 8) for the Data Domain — A to Z Roadmap, Theory & Interview Prep

> SQL is the **#1 tested skill** in Data Analyst, Data Engineer, BI and Analytics Engineer interviews.
> Practice file: [mysql_practice.sql](mysql_practice.sql) — creates a sample schema + 64 interview queries (tested on MySQL 8.0.42).
> Run: `mysql -u root -p < mysql_practice.sql` (or open it in MySQL Workbench and run section by section).

---

## 1. The Roadmap (A → Z)

| Stage | Topic | What to learn | Weeks |
|---|---|---|---|
| A | Setup | MySQL 8 Server + Workbench / DBeaver; `SHOW DATABASES`, `USE`, `DESCRIBE` | 0.5 |
| B | Basics | `SELECT`, `FROM`, `WHERE`, `ORDER BY`, `LIMIT/OFFSET`, `DISTINCT`, aliases | 0.5 |
| C | Filtering | `AND/OR/NOT`, `IN`, `BETWEEN`, `LIKE`/`%`/`_`, `IS NULL`, `REGEXP` | 0.5 |
| D | DDL | `CREATE/ALTER/DROP/TRUNCATE`, data types (`INT`, `BIGINT`, `DECIMAL`, `VARCHAR`, `TEXT`, `DATE`, `DATETIME`, `TIMESTAMP`, `JSON`, `ENUM`) | 0.5 |
| E | Constraints | `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `DEFAULT`, `CHECK`, `AUTO_INCREMENT` | 0.5 |
| F | DML | `INSERT`, `INSERT ... SELECT`, `UPDATE`, `DELETE`, `INSERT ... ON DUPLICATE KEY UPDATE`, `REPLACE` | 0.5 |
| G | Functions | String (`CONCAT`, `SUBSTRING`, `TRIM`, `UPPER`), numeric (`ROUND`, `FLOOR`), date (`NOW`, `DATE_FORMAT`, `DATEDIFF`, `DATE_ADD`, `LAST_DAY`), `CAST`, `COALESCE`, `IFNULL`, `NULLIF` | 0.5 |
| H | Aggregation | `COUNT/SUM/AVG/MIN/MAX`, `GROUP BY`, `HAVING`, `WITH ROLLUP`, `GROUP_CONCAT` | 1 |
| I | Conditional logic | `CASE WHEN`, `IF()`, conditional aggregation (`SUM(CASE ...)`) = pivot | 0.5 |
| J | Joins | `INNER`, `LEFT`, `RIGHT`, `CROSS`, self join, anti/semi join; FULL OUTER via `UNION` (MySQL lacks it) | 1 |
| K | Set operators | `UNION`, `UNION ALL`, `INTERSECT`, `EXCEPT` (MySQL 8.0.31+) | 0.5 |
| L | Subqueries | scalar, `IN`, `EXISTS`, correlated, derived tables | 0.5 |
| M | CTEs | `WITH`, multiple CTEs, `WITH RECURSIVE` (hierarchies, date series) | 0.5 |
| N | Window functions | `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `LAG`, `LEAD`, `FIRST_VALUE`, `SUM() OVER`, frames (`ROWS BETWEEN`) | 1.5 |
| O | Views | `CREATE VIEW`, updatable views | 0.25 |
| P | Indexes & performance | B-Tree, composite (leftmost prefix), covering index, `EXPLAIN` / `EXPLAIN ANALYZE`, sargable predicates | 1 |
| Q | Transactions | `START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT`, ACID, isolation levels, locking, deadlocks | 0.5 |
| R | Stored programs | procedures, functions, triggers, events, cursors | 0.5 |
| S | Normalization | 1NF, 2NF, 3NF, BCNF, denormalization trade-offs | 0.5 |
| T | Data modeling | ER diagrams, star vs snowflake schema, fact vs dimension, grain, surrogate keys, SCD types | 1 |
| U | JSON | `JSON_EXTRACT`, `->`, `->>`, `JSON_TABLE` | 0.25 |
| V | Security | users, `GRANT/REVOKE`, roles, least privilege | 0.25 |
| W | Admin | backup (`mysqldump`), `LOAD DATA INFILE`, binlog, replication basics, partitioning | 0.5 |
| X | ETL patterns | staging tables, upsert, incremental by watermark, dedup, CDC from binlog | 0.5 |
| Y | Integration | Python (`mysql-connector`, SQLAlchemy), Spark JDBC read/write | 0.25 |
| Z | Capstone | Design a sales DWH (star schema) + 20 business KPI queries | 1 |

**Analyst focus:** B, C, G–N, conditional aggregation, KPIs (retention, cohort, funnel, MoM growth).
**Engineer focus:** everything, deep on D–F, M, N, P, Q, S, T, W, X.

---

## 2. SQL Logical Order of Execution (asked constantly)

```
FROM / JOIN  →  WHERE  →  GROUP BY  →  HAVING  →  SELECT (window functions here)  →  DISTINCT  →  ORDER BY  →  LIMIT
```
That's why you **cannot use a SELECT alias in WHERE**, and why a window-function result must be filtered in an outer query/CTE.

---

## 3. Core Theory — Interview Answers

### 3.1 Command categories
- **DDL** (structure): `CREATE`, `ALTER`, `DROP`, `TRUNCATE`, `RENAME`
- **DML** (data): `INSERT`, `UPDATE`, `DELETE`, `MERGE`-like upserts
- **DQL**: `SELECT`
- **DCL** (access): `GRANT`, `REVOKE`
- **TCL** (transactions): `COMMIT`, `ROLLBACK`, `SAVEPOINT`

### 3.2 DELETE vs TRUNCATE vs DROP
| | DELETE | TRUNCATE | DROP |
|---|---|---|---|
| Removes | rows (with WHERE) | all rows | whole table + structure |
| Type | DML | DDL | DDL |
| Rollback (InnoDB) | yes | no (implicit commit) | no |
| Triggers fire | yes | no | no |
| AUTO_INCREMENT reset | no | yes | n/a |
| Speed | slow (row by row, logged) | fast | fast |

### 3.3 WHERE vs HAVING
`WHERE` filters rows **before** grouping (cannot use aggregates); `HAVING` filters groups **after** aggregation.

### 3.4 Keys
- **Primary key:** unique + not null, one per table; InnoDB clusters the table by it.
- **Candidate key:** any column set that could be the PK. **Alternate key:** candidates not chosen.
- **Unique key:** unique, allows NULLs (multiple NULLs allowed in MySQL).
- **Foreign key:** references a PK/unique key in another table → referential integrity (`ON DELETE CASCADE | SET NULL | RESTRICT`).
- **Composite key:** PK made of multiple columns. **Surrogate key:** system-generated ID (warehouse dims). **Natural key:** business ID.

### 3.5 Joins
- `INNER` = matches only. `LEFT` = all left + matches (NULL otherwise). `RIGHT` = mirror. `CROSS` = Cartesian product.
- **FULL OUTER JOIN** is not supported in MySQL → `LEFT JOIN ... UNION ... RIGHT JOIN`.
- **Self join**: employee → manager.
- **Anti-join**: `LEFT JOIN ... WHERE b.id IS NULL` or `NOT EXISTS` (prefer `NOT EXISTS` over `NOT IN` — `NOT IN` returns nothing if the subquery has a NULL).
- **Row-count trick question:** Table A has values (1,1,2), B has (1,1,3). INNER JOIN on value = 4 rows (2×2). LEFT JOIN = 5 rows (4 + the 2 with NULL).

### 3.6 Window functions
- Syntax: `func() OVER (PARTITION BY ... ORDER BY ... ROWS BETWEEN ... )`.
- They compute across related rows **without collapsing them** (unlike GROUP BY).
- For salaries 100, 100, 90: `ROW_NUMBER` = 1,2,3 · `RANK` = 1,1,3 · `DENSE_RANK` = 1,1,2.
- Default frame with ORDER BY = `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW` (ties share the value!). Use `ROWS` for a strict running total.
- `LAG/LEAD` = previous/next row value → MoM growth, gaps, session detection.

### 3.7 CTE vs subquery vs temp table vs view
- **Subquery**: inline, single use.
- **CTE (`WITH`)**: named, readable, can be referenced multiple times in one statement, supports recursion.
- **Temporary table**: physically materialized for the session, can be indexed — good for multi-step heavy logic.
- **View**: saved query, no data stored (MySQL has no materialized views — emulate with tables + scheduled refresh).

### 3.8 Indexes
- MySQL InnoDB uses **B+Tree** indexes. The **clustered index** = primary key (rows stored in PK order). **Secondary indexes** store PK values as pointers.
- **Composite index (a, b, c)** follows the **leftmost-prefix rule**: usable for `a`, `a,b`, `a,b,c` — not for `b` alone.
- **Covering index:** all selected columns are in the index → no table lookup ("Using index" in EXPLAIN).
- **Non-sargable** predicates kill index use: `WHERE YEAR(order_date) = 2026` → rewrite as `order_date >= '2026-01-01' AND order_date < '2027-01-01'`. Also leading wildcard `LIKE '%abc'`, functions on columns, implicit type conversion.
- Trade-off: faster reads, slower writes, more storage.
- **EXPLAIN** columns to read: `type` (ALL = full scan, bad; ref/range/const good), `key`, `rows`, `Extra` (Using filesort, Using temporary = warning signs).

### 3.9 Transactions & ACID
- **Atomicity** (all or nothing), **Consistency** (constraints hold), **Isolation** (concurrent txns don't interfere), **Durability** (committed data survives crashes — redo log).
- Isolation levels: READ UNCOMMITTED (dirty reads) → READ COMMITTED (non-repeatable reads) → **REPEATABLE READ (MySQL InnoDB default; MVCC + gap locks largely prevent phantoms)** → SERIALIZABLE.
- Anomalies: dirty read, non-repeatable read, phantom read.
- **Deadlock:** two txns wait on each other's locks; InnoDB detects and rolls one back. Prevent by consistent lock order, short txns.

### 3.10 Normalization
- **1NF:** atomic values, no repeating groups. **2NF:** 1NF + no partial dependency on part of a composite key. **3NF:** 2NF + no transitive dependency (non-key → non-key). **BCNF:** every determinant is a candidate key.
- **Denormalization** (OLAP/warehouses): fewer joins, faster reads, redundancy accepted.

### 3.11 OLTP vs OLAP & data warehousing
| OLTP (MySQL app DB) | OLAP (warehouse: Snowflake, BigQuery, Redshift, Synapse) |
|---|---|
| Many small read/write txns | Few large analytical reads |
| Normalized (3NF) | Denormalized (star schema) |
| Row store | Column store |
| Current data | Historical data |

- **Star schema:** central fact table (measures + FKs, defined **grain**) surrounded by dimensions. **Snowflake schema:** dimensions normalized further.
- **Fact types:** transactional, periodic snapshot, accumulating snapshot, factless.
- **SCD:** Type 0 (fixed), Type 1 (overwrite), Type 2 (new row with start/end dates + current flag — keeps history), Type 3 (previous-value column), Type 4 (history table), Type 6 (1+2+3 hybrid).

### 3.12 NULL rules
- `NULL = NULL` is unknown (not true) → use `IS NULL` / `<=>` (MySQL null-safe equals).
- `COUNT(*)` counts all rows; `COUNT(col)` skips NULLs; `AVG` ignores NULLs.
- `NULL` sorts first in ascending order in MySQL.

### 3.13 Misc. favourites
- `CHAR` (fixed length, padded) vs `VARCHAR` (variable).
- `DATETIME` (no time-zone conversion, 1000–9999) vs `TIMESTAMP` (stored UTC, converted to session time zone, 1970–2038).
- `UNION` removes duplicates (sort cost); `UNION ALL` keeps them (faster).
- `INSERT ... ON DUPLICATE KEY UPDATE` = MySQL upsert. (MySQL has no `MERGE` statement.)
- `LIMIT 10 OFFSET 100000` is slow for deep pages → keyset pagination (`WHERE id > last_id LIMIT 10`).
- Stored procedure vs function: function returns one value and can be used in SELECT; procedure is CALLed, can return result sets/OUT params, can manage transactions.
- Trigger: auto-runs on INSERT/UPDATE/DELETE (BEFORE/AFTER) — audit logs; use sparingly.
- Partitioning: RANGE/LIST/HASH/KEY — prunes partitions for big date-based tables.

---

## 4. Query Patterns You Must Know (all in `mysql_practice.sql`)

| # | Pattern | Technique |
|---|---|---|
| 1 | Nth highest salary | `DENSE_RANK` or `LIMIT 1 OFFSET n-1` on distinct |
| 2 | Top N per group | `ROW_NUMBER() OVER (PARTITION BY ...)` + outer filter |
| 3 | Find duplicates | `GROUP BY ... HAVING COUNT(*) > 1` |
| 4 | Delete duplicates keep one | `ROW_NUMBER` in a derived table + DELETE JOIN |
| 5 | Employees earning more than manager | self join |
| 6 | Customers who never ordered | anti-join / `NOT EXISTS` |
| 7 | Running total | `SUM() OVER (ORDER BY ... ROWS UNBOUNDED PRECEDING)` |
| 8 | Moving average (7-day) | `AVG() OVER (ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)` |
| 9 | MoM / YoY growth | `LAG()` |
| 10 | Pivot (rows → columns) | `SUM(CASE WHEN ...)` |
| 11 | Unpivot | `UNION ALL` |
| 12 | Consecutive days / gaps & islands | `date - ROW_NUMBER()` trick |
| 13 | First and last purchase | `MIN/MAX` or `FIRST_VALUE` |
| 14 | Cohort retention | first month per user + months since |
| 15 | Funnel conversion | conditional aggregation per step |
| 16 | Percent of total | `x / SUM(x) OVER ()` |
| 17 | Median | `ROW_NUMBER` + `COUNT` window |
| 18 | Hierarchy / org chart | `WITH RECURSIVE` |
| 19 | Date series (fill missing dates) | `WITH RECURSIVE` calendar + LEFT JOIN |
| 20 | Upsert & SCD2 | `ON DUPLICATE KEY UPDATE`, UPDATE + INSERT in a transaction |

---

## 5. Theory Interview Questions — Rapid Fire

1. What is the difference between `RANK` and `DENSE_RANK`? → gaps vs no gaps after ties.
2. Can you use `WHERE` with aggregate functions? → No, use `HAVING`.
3. What's a correlated subquery? → A subquery that references the outer row; runs per row (conceptually).
4. `EXISTS` vs `IN`? → `EXISTS` stops at first match and is NULL-safe; `IN` compares against a list.
5. What is an index, when not to add one? → Low-cardinality columns, small tables, write-heavy tables.
6. Clustered vs non-clustered index? → Clustered defines physical row order (one per table, PK in InnoDB).
7. What is a view? Can you index it? → Saved query; no, MySQL views can't be indexed.
8. How do you optimize a slow query? → EXPLAIN, add/adjust indexes, make predicates sargable, select only needed columns, avoid `SELECT *`, rewrite correlated subqueries as joins, paginate with keyset, pre-aggregate.
9. InnoDB vs MyISAM? → InnoDB: transactions, row locks, FKs, crash recovery (default). MyISAM: table locks, no transactions.
10. What is a deadlock? → See 3.9.
11. What is a surrogate key and why in warehouses? → Stable integer key independent of source system; supports SCD2.
12. What is the grain of a fact table? → What one row represents (e.g., one order line per day).
13. How to find the second highest salary if there are ties? → `DENSE_RANK() = 2`.
14. What is `COALESCE`? → First non-null argument.
15. How do you do an incremental load? → Watermark column (`updated_at`), staging table, upsert, audit table with last run.
16. What happens with `NOT IN` and NULLs? → If the subquery returns any NULL, no rows return.
17. What is a CTE recursive anchor + recursive member? → Base query `UNION ALL` the query referencing the CTE, with a stop condition.
18. Difference between `COUNT(*)`, `COUNT(1)`, `COUNT(col)`? → First two identical (all rows); last skips NULLs.
19. What is a schema in MySQL? → Same as a database.
20. How to copy a table structure only? → `CREATE TABLE new LIKE old;` (with data: `INSERT INTO new SELECT * FROM old;`).

---

## 6. Resources
- MySQL 8.0 Reference Manual — dev.mysql.com/doc/refman/8.0/en
- *Learning SQL* — Alan Beaulieu; *SQL Performance Explained* — Markus Winand (use-the-index-luke.com)
- *The Data Warehouse Toolkit* — Ralph Kimball (dimensional modeling)
- Practice: LeetCode SQL 50, DataLemur, StrataScratch, HackerRank SQL, SQLZoo
