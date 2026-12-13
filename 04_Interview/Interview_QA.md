# Interview Q&A Bank — Data Engineering, Data Analysis & Data Domain

Grouped by role. Each answer is the short version to say out loud; go deeper using the theory files.
Tags show where a question comes up most: **[G]** Google · **[A]** Amazon · **[M]** Microsoft · **[D]** Databricks · **[S]** Snowflake.

---

## A. Data Engineering — Concepts

1. **ETL vs ELT?** ETL transforms before loading (legacy, on-prem). ELT loads raw data first and transforms inside the warehouse/lakehouse (modern cloud: cheap storage, elastic compute). [All]
2. **Batch vs streaming?** Batch = bounded data on a schedule (hourly/daily). Streaming = unbounded, continuous, low latency. Micro-batch sits in between. [All]
3. **Data lake vs warehouse vs lakehouse?** Lake = cheap object storage, any format, schema-on-read. Warehouse = structured, schema-on-write, fast SQL. Lakehouse = lake storage + table format (Delta/Iceberg/Hudi) adding ACID, schema and performance. [D][S][M]
4. **Medallion architecture?** Bronze (raw, append-only) → Silver (cleaned, deduped, conformed) → Gold (business aggregates/marts). [D][M]
5. **Idempotent pipeline?** Re-running gives the same result: MERGE/upsert on keys, overwrite partitions, deterministic transforms. [All]
6. **Incremental load?** Process only new/changed rows using a watermark (`updated_at`), CDC logs, or file arrival tracking; persist the high-water mark. [All]
7. **CDC?** Change Data Capture: read inserts/updates/deletes from the DB transaction log (MySQL binlog via Debezium, DMS, Snowflake Streams, Delta CDF). [A][S][D]
8. **Backfill?** Re-processing historical periods; parameterize jobs by date and keep them idempotent. [G][A]
9. **Late-arriving data?** Watermarks in streaming; in batch, reprocess a lookback window (e.g., the last 3 days) with MERGE. [G][D]
10. **Schema evolution?** Handle new/changed columns: Delta `mergeSchema`, Avro compatibility rules, contracts, alerts on breaking changes. [D][S]
11. **Data quality dimensions?** Completeness, uniqueness, validity, accuracy, consistency, timeliness (freshness). [All]
12. **Partitioning vs bucketing/clustering?** Partitioning splits data into folders/segments by a column for pruning. Bucketing/clustering co-locates rows by hash or sort to speed joins and filters. [All]
13. **Row vs columnar storage?** Row = fast single-record writes (OLTP). Columnar = reads only needed columns and compresses well (OLAP). [All]
14. **Orchestration?** Airflow DAGs/ADF/Databricks Workflows: dependencies, schedules, retries, SLAs, alerting, backfills. [All]
15. **Kafka basics?** Topics → partitions (ordering within a partition), offsets, consumer groups (parallelism), retention, replication factor. [G][A][M][D]
16. **Exactly-once?** Idempotent producer + transactions, or at-least-once delivery + idempotent sink (MERGE by key). Structured Streaming uses checkpoints + transactional sinks. [D]
17. **Slowly changing dimensions?** Type 1 overwrite, Type 2 history rows with effective dates + current flag, Type 3 previous-value column. [All]
18. **Fact vs dimension?** Facts = measurable events at a defined grain (FKs + measures). Dimensions = descriptive context (who, what, where, when). [All]
19. **Surrogate keys — why?** Stable, compact, independent of source systems; required for SCD2 versions. [A][S]
20. **How do you secure PII?** Least-privilege RBAC, column masking, row-level security, encryption at rest/in transit, tokenization, audit logs. [All]

## B. Data Engineering — Scenarios
1. **Daily job suddenly 5× slower?** Compare data volume, check the plan/Spark UI for skew, spill, small files, a broadcast that stopped, cluster changes; fix the root cause, add monitoring.
2. **Duplicates found in the gold table?** Trace lineage, find the non-idempotent step (append on retry), dedup with ROW_NUMBER, switch to MERGE, add a uniqueness test.
3. **Source changed a column type overnight?** Schema enforcement catches it → quarantine, alert, coordinate a data contract, evolve the schema safely.
4. **Design real-time fraud alerts?** Kafka/Kinesis → stream processor (Spark/Flink) with stateful windows → rules/model scoring → alert sink + Delta history; mention latency SLA and exactly-once.
5. **Migrate on-prem MySQL reporting to the cloud?** Initial bulk load + CDC for sync, land in the lake, model in the warehouse, validate row counts/checksums, run in parallel, cut over.

## C. Data Analysis — Concepts
1. **Mean vs median?** Median is robust to outliers (salaries, order values).
2. **Variance / standard deviation?** Spread around the mean; std is in the original units.
3. **Correlation vs causation?** Correlation measures linear association; causation needs experiments or causal methods.
4. **A/B test steps?** Hypothesis → metric (primary + guardrails) → sample size/power → randomize → run full cycles → test significance (p-value, confidence interval) → check novelty effects and sample-ratio mismatch. [G][A]
5. **p-value?** Probability of results at least this extreme if H0 is true; p < α (0.05) → reject H0. It is **not** the probability H0 is true.
6. **Type I / II errors?** False positive (α) / false negative (β); power = 1 − β.
7. **Key product metrics?** DAU/MAU (stickiness), retention, churn, conversion, ARPU, LTV, CAC, AOV, NPS.
8. **Metric dropped 10% — what do you do?** Check data/instrumentation first → segment (platform, region, new vs returning, funnel step) → external factors (season, outage, release) → hypothesis → validate. [G][A]
9. **Outlier handling?** IQR rule (below Q1 − 1.5·IQR or above Q3 + 1.5·IQR), z-score; decide by business context whether to cap, remove or keep.
10. **Dashboard design principles?** One question per view, KPIs on top, consistent time filters, definitions documented, avoid chart junk.

## D. SQL — Live-Coding Questions (solutions in mysql_practice.sql)
| Question | Query # |
|---|---|
| Second / Nth highest salary | Q26, Q35 |
| Top 2 earners per department | Q34 |
| Employees earning more than their manager | Q17 |
| Customers who never ordered | Q18 |
| Duplicate rows: find and delete | Q10, Q53 |
| Running total / moving average | Q36, Q37 |
| MoM growth | Q39 |
| Pivot revenue by category | Q12 |
| Consecutive login streaks | Q45, Q46 |
| Funnel conversion | Q48 |
| Cohort retention | Q49 |
| Median | Q44 |
| Org hierarchy | Q30 |
| Fill missing dates | Q31 |
| Upsert / SCD2 | Q54, Q56 |

## E. Python — Live-Coding Questions (solutions in python_practice.py)
Two-sum · second largest · anagram groups · top-K frequent · longest unique substring · balanced brackets · flatten nested JSON · dedup latest record · retry decorator · chunk generator · data-quality report · SCD2 merge · pandas top-N, running total, pivot, anti-join.

## F. Spark — Rapid Fire (details in Spark_Roadmap_Theory.md)
Driver vs executor · job/stage/task · lazy evaluation · narrow vs wide · shuffle · Catalyst · repartition vs coalesce · broadcast join · skew + salting · AQE · cache vs persist vs checkpoint · OOM causes · Parquet vs Delta · small-files problem · watermark · output modes · UDF vs built-ins.

## G. Behavioral — STAR Story Bank (prepare 8–10 stories)
| Theme | Example prompt | Amazon LP match |
|---|---|---|
| Ownership | Fixed a broken pipeline nobody owned | Ownership |
| Dive deep | Found the root cause of a data mismatch | Dive Deep |
| Customer impact | Built a report that changed a business decision | Customer Obsession |
| Speed | Delivered under a tight deadline with trade-offs | Bias for Action, Deliver Results |
| Quality | Added tests/DQ checks that prevented incidents | Insist on the Highest Standards |
| Learning | Picked up Spark/Azure quickly | Learn and Be Curious |
| Conflict | Disagreed with a design and how it resolved | Have Backbone; Disagree and Commit |
| Failure | A mistake in production and what changed after | Earn Trust |
| Simplification | Replaced a complex process with a simpler one | Invent and Simplify |
| Cost | Reduced cloud/warehouse spend | Frugality |

**STAR:** Situation (1–2 lines) → Task (your responsibility) → Action (what *you* did, technical detail) → Result (numbers + what you learned).
