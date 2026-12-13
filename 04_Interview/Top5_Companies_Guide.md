# Top 5 Data-Domain Companies — What They Expect & How to Prepare

The five companies most associated with data platforms and data hiring:

| # | Company | Data platform they build or run | Typical data roles |
|---|---|---|---|
| 1 | **Google** | BigQuery, Dataflow (Apache Beam), Dataproc (Spark), Looker | Data Engineer, Data Analyst, Analytics Engineer, BI Engineer |
| 2 | **Amazon / AWS** | Redshift, Glue, EMR (Spark), Athena, S3, Kinesis | Data Engineer, BI Engineer, Business/Data Analyst |
| 3 | **Microsoft** | Azure Fabric, Synapse, Data Factory, Azure Databricks, Power BI | Data Engineer, Data & Applied Scientist, BI/Analytics roles |
| 4 | **Databricks** | Spark (its creators), Delta Lake, Unity Catalog, Lakehouse | Solutions Architect, Data Engineer, Specialist/Resident Solutions Architect |
| 5 | **Snowflake** | Snowflake Data Cloud, Snowpark (Python), Iceberg tables | Data Engineer, Solutions/Sales Engineer, Analytics Engineer |

> **Note:** Interview formats change and differ by team, level and country. Treat the round patterns below as what candidates **commonly report** publicly, not official process. Check the recruiter's prep email for the exact format.

---

## 1. Skill Priority Matrix (★★★ = must be strong, ★★ = solid, ★ = basics)

| Skill | Google | Amazon | Microsoft | Databricks | Snowflake |
|---|---|---|---|---|---|
| **SQL – joins, aggregation, CTEs** | ★★★ | ★★★ | ★★★ | ★★★ | ★★★ |
| **SQL – window functions** | ★★★ | ★★★ | ★★★ | ★★★ | ★★★ |
| SQL – query tuning, indexes, EXPLAIN | ★★ | ★★ | ★★ | ★★ | ★★★ |
| **Data modeling (star schema, SCD, grain)** | ★★★ | ★★★ | ★★ | ★★ | ★★★ |
| **Python – DSA coding (LeetCode easy/medium)** | ★★★ | ★★★ | ★★★ | ★★ | ★★ |
| Python – pandas / data wrangling | ★★ | ★★ | ★★ | ★★ | ★★ |
| **Spark internals & tuning** | ★★ | ★★ | ★★ | ★★★ | ★ |
| Spark DataFrame coding | ★★ | ★★ | ★★★ | ★★★ | ★ (Snowpark instead) |
| Streaming (Kafka, Structured Streaming, Kinesis, Pub/Sub) | ★★ | ★★ | ★★ | ★★★ | ★ |
| Lakehouse / Delta / Iceberg | ★ | ★★ | ★★ | ★★★ | ★★ (Iceberg) |
| Cloud warehouse concepts | ★★★ (BigQuery) | ★★★ (Redshift) | ★★ (Synapse/Fabric) | ★★ | ★★★ (Snowflake internals) |
| **Pipeline / system design** | ★★★ | ★★★ | ★★★ | ★★★ | ★★ |
| Analytics: metrics, A/B tests, product sense | ★★★ (DA) | ★★★ (BIE/DA) | ★★ | ★ | ★ |
| **Behavioral** | ★★ (Googleyness) | ★★★ (Leadership Principles) | ★★ (growth mindset) | ★★ | ★★ |

**Takeaway:** SQL + window functions + data modeling are ★★★ everywhere. Python coding matters most at Google/Amazon/Microsoft. Spark internals decide Databricks. Warehouse internals + SQL tuning decide Snowflake.

---

## 2. Company-by-Company Playbook

### 2.1 Google
- **Commonly reported loop:** recruiter screen → technical phone screen (SQL and/or Python coding in a shared doc) → onsite/virtual loop of ~4 rounds: coding (data structures), SQL/data manipulation, data modeling + pipeline design, Googleyness & leadership.
- **What they look for:** clean code without IDE help, explaining complexity (Big-O), structured thinking out loud, handling edge cases, scale (billions of rows).
- **Study in DataDesk:** Python Q1–Q14 (DSA), SQL Sections 6–8 (CTE, windows, KPIs), Spark §2.3–2.7 (concepts carry over to Dataflow/Beam).
- **Extra topics:** BigQuery (columnar, serverless, slots, partitioned + clustered tables, nested/repeated fields with `UNNEST`), Apache Beam model (PCollection, ParDo, windowing, triggers), Pub/Sub.
- **Practice questions (Google style):**
  1. Write SQL for 7-day rolling active users from an events table.
  2. Given a stream of search queries, return the top-K most frequent in the last hour (Python, heap + sliding window).
  3. Design the data model for YouTube watch-time analytics: fact grain, dimensions, partitioning and clustering.
  4. How would you dedup events that arrive late and out of order in a streaming pipeline?

### 2.2 Amazon / AWS
- **Commonly reported loop:** online assessment or phone screen (SQL + Python) → loop of ~4–5 rounds, each mixing technical work with **Leadership Principles (LP)** behavioral questions. One interviewer is the "Bar Raiser".
- **What they look for:** STAR stories mapped to LPs (Customer Obsession, Ownership, Dive Deep, Bias for Action, Deliver Results, Insist on the Highest Standards...). Prepare **2 stories per LP**, with numbers.
- **Technical focus:** SQL is heavy (multi-step CTEs, windows, edge cases with NULLs and ties), data modeling (star schema for retail/orders), ETL design on AWS.
- **Extra topics:** Redshift (columnar MPP, DISTKEY/SORTKEY, distribution styles ALL/EVEN/KEY/AUTO, `COPY` from S3, `VACUUM`/`ANALYZE`), Glue (crawlers, Data Catalog, Glue jobs = Spark), Athena (Presto/Trino on S3, partition projection), Kinesis vs Kafka (MSK), S3 data-lake layout, Lambda triggers.
- **Practice questions (Amazon style):**
  1. For each seller, find months where revenue dropped more than 20% vs the previous month (LAG).
  2. Model an order-fulfillment star schema: what is the grain of `fact_shipment`? Which dimensions are SCD2?
  3. Design a pipeline that loads 5 TB/day of clickstream from S3 to Redshift with late data and reprocessing.
  4. LP: *"Tell me about a time you found a data-quality issue nobody asked you to fix."* (Ownership, Dive Deep)

### 2.3 Microsoft
- **Commonly reported loop:** screen → ~4 rounds: coding (Python/C#-agnostic DSA), SQL, data/system design, and a hiring-manager ("as appropriate") round on collaboration and growth mindset.
- **Technical focus:** SQL + Python coding, end-to-end Azure pipeline design, Spark on Databricks/Synapse/Fabric, Power BI modeling for analytics roles.
- **Extra topics:** Azure Data Factory (pipelines, linked services, integration runtime, copy activity, triggers, parameterization), Microsoft Fabric (OneLake, Lakehouse, Warehouse, Data Pipelines, notebooks), Synapse (dedicated vs serverless SQL pools, distribution HASH/ROUND_ROBIN/REPLICATE), ADLS Gen2, Event Hubs, Power BI (star schema, DAX basics, Import vs DirectQuery).
- **Practice questions (Microsoft style):**
  1. Medallion design on Azure: ADF → ADLS Bronze → Databricks Silver → Gold → Power BI. Where do data-quality checks live?
  2. PySpark: flatten a nested JSON telemetry feed and compute per-device hourly averages.
  3. SQL: find users whose session count increased three months in a row.
  4. Behavioral: *"Describe a time you learned a new technology quickly to deliver a project."*

### 2.4 Databricks
- **Commonly reported loop:** recruiter → technical screen (Spark/SQL/Python, sometimes a take-home or live coding) → panel: Spark deep dive, architecture/design, customer-scenario or presentation (for Solutions Architect roles), behavioral.
- **What they look for:** **deep Spark internals** — they built it. Explain *why*, not just *what*: shuffles, partitions, AQE, skew, joins, memory, Catalyst, plus Delta Lake.
- **Study in DataDesk:** the whole Spark folder, especially Spark §2.3–2.16 and §4 scenario questions; PySpark exercises 5, 13–15.
- **Extra topics:** Delta Lake (transaction log, optimistic concurrency, `MERGE`, time travel, `OPTIMIZE`, Z-order, liquid clustering, deletion vectors, `VACUUM`), Unity Catalog (governance, lineage), Auto Loader, Delta Live Tables / Lakeflow pipelines with expectations, Photon engine, Databricks SQL warehouses, MLflow basics.
- **Practice questions (Databricks style):**
  1. A join stage has 199 tasks finishing in 10 s and 1 task taking 40 min. Diagnose and fix it, three ways.
  2. Walk through what happens from `df.groupBy("k").count().show()` to results: jobs, stages, tasks, shuffle files.
  3. Implement SCD2 with Delta `MERGE` and explain how concurrent writers are handled.
  4. A customer has 2 million small Parquet files in S3. Plan the migration to Delta and the compaction strategy.

### 2.5 Snowflake
- **Commonly reported loop:** recruiter → technical screen (SQL heavy, plus Python or system questions) → panel: advanced SQL, Snowflake/warehouse architecture, design scenario, behavioral. Solutions-engineer roles add a customer demo/presentation.
- **What they look for:** expert SQL, warehouse internals, performance and cost thinking.
- **Extra topics:** architecture (storage, compute and cloud-services layers fully separated), **micro-partitions** (immutable, 50–500 MB uncompressed, automatic min/max metadata → pruning), clustering keys, virtual warehouses (size, multi-cluster, auto-suspend/resume, credits), result / local-disk / remote caches, **Time Travel** and Fail-safe, **zero-copy cloning**, Streams + Tasks (CDC), Snowpipe (continuous ingestion), Dynamic Tables, `VARIANT` + `FLATTEN` for JSON, secure data sharing, RBAC, Snowpark (DataFrame API in Python), `QUALIFY` clause.
- **Practice questions (Snowflake style):**
  1. Rewrite a top-N-per-group query using `QUALIFY ROW_NUMBER() OVER (...) = 1`. (MySQL lacks QUALIFY; use the CTE pattern from Q34.)
  2. A dashboard query scans 95% of micro-partitions. How do you diagnose (query profile, pruning stats) and fix it (clustering key, filter rewrite)?
  3. Build CDC: raw table → Stream → Task that MERGEs into a dimension every 5 minutes.
  4. Compare Snowflake, BigQuery and Redshift on storage/compute separation, scaling and pricing model.

---

## 3. Common Ground — What All 5 Test

1. **SQL live coding:** 2–4 problems in 45 min, increasing difficulty: join + aggregate → window → multi-step CTE. Talk through edge cases (NULLs, ties, duplicates, empty groups).
2. **Data modeling:** draw a star schema from a business prompt; state the **grain first**; choose SCD types; explain partitioning/clustering.
3. **Pipeline / system design:** sources → ingestion (batch/stream) → storage (lake/warehouse) → transform (Spark/dbt/SQL) → serving (BI/ML) → orchestration → data quality → monitoring → cost. Always cover **idempotency, backfills, late data, schema evolution, SLAs**.
4. **Python coding:** hash maps, two pointers, sliding window, heaps, sorting, string parsing. Easy–medium LeetCode level is the usual bar for DE roles.
5. **Behavioral:** STAR format, quantified impact ("cut pipeline runtime from 3 h to 25 min; saved $X/month").

### Pipeline-design answer template (use it in every design round)
```
1. Clarify   : data volume/day, latency (batch vs real-time), consumers, SLA, retention
2. Ingest    : APIs/DB (CDC via binlog/Debezium) / files / events (Kafka, Kinesis, Pub/Sub, Event Hubs)
3. Store     : Bronze raw (immutable) → Silver cleaned/conformed → Gold business marts
4. Transform : Spark / SQL / dbt; incremental by watermark; MERGE for upserts; SCD2 dims
5. Serve     : warehouse (BigQuery/Redshift/Synapse/Snowflake/Databricks SQL) → BI / ML / APIs
6. Orchestrate: Airflow / ADF / Databricks Workflows; retries, alerts, backfill parameters
7. Quality   : schema checks, null/dup/range/freshness tests, quarantine bad rows
8. Operate   : monitoring, lineage, access control/PII masking, cost (partitioning, auto-suspend)
```

---

## 4. 12-Week Plan Targeting These 5 Companies

| Week | Focus | Output |
|---|---|---|
| 1–2 | SQL fundamentals → joins → aggregation (DataDesk SQL §2–5) | LeetCode SQL 50 (first 25) |
| 3 | Window functions + CTEs (SQL §6–7) | Every query in Q29–Q47 rewritten from memory |
| 4 | Analytics SQL: funnels, cohorts, retention (SQL §8) | DataLemur / StrataScratch medium set |
| 5 | Python DSA (Python Q1–Q14) | 30 LeetCode easy/medium: arrays, strings, hash maps |
| 6 | Python for data: generators, decorators, pandas (Python Q15–Q23, P1–P10) | Mini ETL: API → pandas → MySQL |
| 7 | Data modeling + MySQL internals (indexes, transactions, SCD) | Star schema for an e-commerce DWH |
| 8 | Spark architecture, lazy eval, DataFrame API (Spark §2.1–2.7) | pyspark_practice.py 1–12 |
| 9 | Spark tuning: shuffle, skew, AQE, partitions, caching (Spark §2.8–2.16) | Explain 10 scenario questions out loud |
| 10 | Lakehouse + streaming: Delta, Structured Streaming, medallion | Capstone pipeline on Databricks Free Edition |
| 11 | **Company-specific:** cloud stack of your top target (BigQuery / Redshift+Glue / Fabric+ADF / Delta+Unity / Snowflake) | One design doc per company in §2 |
| 12 | Mock interviews: 3 SQL, 2 Python, 2 design, 2 behavioral; Amazon LP story bank | Final revision of Interview_QA.md |

---

## 5. Resume Keywords These Companies Screen For
SQL · Python · PySpark · Spark SQL · Delta Lake · Databricks · Snowflake · BigQuery · Redshift · Azure Data Factory · Microsoft Fabric · AWS Glue · Airflow · dbt · Kafka · data modeling · star schema · SCD Type 2 · ETL/ELT · CDC · data quality · medallion architecture · CI/CD · performance tuning · cost optimization.
Write bullets as **action + tech + measurable result**: *"Built incremental PySpark + Delta MERGE pipeline processing 40 M rows/day; cut runtime 70% using broadcast joins and AQE."*
