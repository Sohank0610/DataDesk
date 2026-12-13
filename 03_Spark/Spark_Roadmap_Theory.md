# Apache Spark (PySpark) for the Data Domain — A to Z Roadmap, Theory & Interview Prep

> Spark is the core big-data engine for Data Engineers (Databricks, AWS EMR/Glue, Azure Synapse/Fabric, GCP Dataproc).
> Practice file: [pyspark_practice.py](pyspark_practice.py) — run with `pip install pyspark` + Java 17, then `python pyspark_practice.py`
> (or paste the cells into a free Databricks workspace, where Spark is ready to use).

---

## 1. The Roadmap (A → Z)

| Stage | Topic | What to learn | Weeks |
|---|---|---|---|
| A | Why Spark | Big data 3Vs, Hadoop MapReduce limits, in-memory computing, Spark vs pandas | 0.25 |
| B | Setup | Java 17 + `pip install pyspark`, Databricks Free Edition, Spark UI (localhost:4040) | 0.25 |
| C | Architecture | Driver, executors, cluster manager (Standalone/YARN/Kubernetes), SparkSession, SparkContext | 0.5 |
| D | RDD basics | RDD, partitions, `map`, `filter`, `flatMap`, `reduceByKey`, lineage, why DataFrames replaced RDDs | 0.5 |
| E | Lazy evaluation | transformations vs actions, DAG, jobs → stages → tasks | 0.5 |
| F | DataFrame API | `select`, `withColumn`, `filter`, `groupBy/agg`, `orderBy`, `drop`, `alias`, `col`, `lit` | 1 |
| G | Schemas & types | `StructType`, `inferSchema` vs explicit schema, nulls, `cast` | 0.25 |
| H | Reading/writing | CSV, JSON, Parquet, ORC, Avro, Delta; `mode` (append/overwrite/errorifexists/ignore); JDBC (MySQL) | 0.5 |
| I | Functions | `pyspark.sql.functions`: string, date, `when/otherwise`, `coalesce`, `explode`, `split`, `regexp_replace`, `concat_ws` | 0.5 |
| J | Joins | inner/left/right/full/semi/anti/cross; broadcast join; join skew | 0.5 |
| K | Window functions | `Window.partitionBy().orderBy()`, `row_number`, `rank`, `lag`, `lead`, running sums | 0.5 |
| L | Spark SQL | `createOrReplaceTempView`, `spark.sql(...)`, catalog, managed vs external tables | 0.25 |
| M | Complex data | arrays, structs, maps, nested JSON flatten, `explode`, `from_json` | 0.5 |
| N | UDFs | Python UDF vs pandas UDF (vectorized) vs built-ins (prefer built-ins) | 0.25 |
| O | Partitioning | `repartition` vs `coalesce`, `partitionBy` on write, bucketing, small-files problem | 0.5 |
| P | Shuffle & internals | narrow vs wide transformations, shuffle, Catalyst optimizer, Tungsten, physical plan (`explain`) | 0.5 |
| Q | Performance tuning | caching/persist levels, broadcast, AQE, skew (salting), `spark.sql.shuffle.partitions`, predicate pushdown, column pruning | 1 |
| R | Memory & config | executor memory/cores, memory overhead, OOM debugging, dynamic allocation | 0.5 |
| S | Delta Lake / Lakehouse | ACID on the lake, `MERGE INTO`, time travel, `OPTIMIZE`, Z-order, schema evolution; Iceberg/Hudi | 1 |
| T | Medallion architecture | Bronze (raw) → Silver (clean) → Gold (business aggregates) | 0.5 |
| U | Structured Streaming | micro-batch, sources (Kafka, files), sinks, triggers, checkpointing, watermarks, output modes | 1 |
| V | Data quality | expectations, null/dup checks, quarantine bad records | 0.25 |
| W | Orchestration | Airflow / Databricks Workflows / ADF calling Spark jobs, `spark-submit` | 0.5 |
| X | Cloud | Databricks, AWS Glue/EMR, Azure Synapse/Fabric, GCP Dataproc; S3/ADLS/GCS | 0.5 |
| Y | Testing | pytest with a local SparkSession, `chispa`/`assertDataFrameEqual` | 0.25 |
| Z | Capstone | Batch + streaming lakehouse pipeline with SCD2 dimension and Gold KPIs | 1.5 |

**Analyst focus:** F, I, K, L (Spark SQL), plus reading Gold tables in Databricks SQL.
**Engineer focus:** everything; **C, E, O, P, Q, S, U are where interviews are won.**

---

## 2. Core Theory — Interview Answers

### 2.1 Architecture
- **Driver:** runs your `main` program, creates SparkSession, builds the DAG, schedules tasks, collects results.
- **Executors:** JVM processes on worker nodes that run tasks and cache data.
- **Cluster manager:** allocates resources (Standalone, YARN, Kubernetes; Mesos is deprecated).
- **SparkSession** = unified entry point (since 2.0), wrapping SparkContext, SQLContext and HiveContext.
- **Job** = triggered by one action. **Stage** = set of tasks with no shuffle between them (split at shuffle boundaries). **Task** = one unit of work on one partition.
- **Deploy modes:** *client* (driver on the submitting machine) vs *cluster* (driver inside the cluster — production).

### 2.2 RDD vs DataFrame vs Dataset
| | RDD | DataFrame | Dataset |
|---|---|---|---|
| Schema | none | yes (named columns) | yes + compile-time types |
| Optimization | none (you optimize) | Catalyst + Tungsten | Catalyst + Tungsten |
| Languages | all | all | Scala/Java only |
| Use when | low-level control, unstructured | 99% of work | type-safe Scala |

**RDD properties:** resilient (rebuilt from lineage), distributed, immutable, lazily evaluated, partitioned.

### 2.3 Transformations vs actions; lazy evaluation
- **Transformations** (lazy, return a new DataFrame): `select`, `filter`, `withColumn`, `join`, `groupBy`, `repartition`.
- **Actions** (trigger execution): `show`, `count`, `collect`, `take`, `write`, `foreach`.
- **Lazy evaluation** lets Spark optimize the whole plan (combine filters, push predicates down, prune columns) before running.
- **Narrow transformation:** each output partition depends on one input partition (`map`, `filter`, `union`) → no shuffle.
- **Wide transformation:** needs data from many partitions (`groupBy`, `join`, `distinct`, `orderBy`, `repartition`) → **shuffle** → new stage.

### 2.4 Catalyst optimizer & Tungsten
- Catalyst: **unresolved logical plan → analyzed logical plan (catalog lookup) → optimized logical plan (rule-based: predicate pushdown, constant folding, column pruning) → physical plans → cost model picks one → code generation.**
- Tungsten: off-heap memory management, cache-friendly binary format, whole-stage code generation.
- See it with `df.explain(True)` / `df.explain("formatted")`.

### 2.5 Shuffle
- Data redistributed across partitions/executors by key → disk + network I/O → the most expensive operation.
- `spark.sql.shuffle.partitions` (default 200) controls output partitions of shuffles; AQE can coalesce them automatically.
- Reduce shuffles: filter early, select fewer columns, broadcast small tables, pre-partition/bucket on join keys.

### 2.6 repartition vs coalesce
- `repartition(n)` / `repartition(col)`: full shuffle, can increase or decrease, evenly distributed.
- `coalesce(n)`: only decreases, merges partitions without full shuffle → cheaper, can be uneven. Use before writing to cut small files.
- `partitionBy("date")` on write = folder layout on disk (partition pruning on read). Avoid high-cardinality partition columns.

### 2.7 Joins & strategies
- **Broadcast hash join:** small table copied to every executor → no shuffle of the big table. Auto when below `spark.sql.autoBroadcastJoinThreshold` (10 MB default), or force with `broadcast(df)`.
- **Sort-merge join:** default for two large tables; both sides shuffled and sorted on key.
- **Shuffle hash join:** builds a hash table per partition; used when one side is moderately small.
- Join types also include **left_semi** (rows with a match, only left columns) and **left_anti** (rows without a match).

### 2.8 Data skew
- Symptom: one or a few tasks run far longer than the rest (Spark UI → stage → task duration / shuffle read size).
- Fixes: **AQE skew join** (`spark.sql.adaptive.skewJoin.enabled`), **salting** (add random suffix to hot keys and replicate the other side), broadcast the small side, filter null/hot keys separately, aggregate in two phases.

### 2.9 Adaptive Query Execution (AQE) — on by default since Spark 3.2
Re-optimizes at runtime using shuffle statistics: coalesces small shuffle partitions, switches sort-merge to broadcast join, splits skewed partitions.

### 2.10 Caching & persistence
- `cache()` = `persist(MEMORY_AND_DISK)` for DataFrames. Other levels: `MEMORY_ONLY`, `DISK_ONLY`, `_SER`, `_2` (replicated).
- Cache only when a DataFrame is **reused** by multiple actions; `unpersist()` after. Caching is lazy (materialized on first action).

### 2.11 Memory & OOM
- Executor memory = execution (shuffles, joins, sorts) + storage (cache) — unified, they borrow from each other — plus user memory and reserved memory; `memoryOverhead` is off-heap (Python workers!).
- **Driver OOM:** `collect()` on big data, huge broadcast → use `take`, write to storage instead.
- **Executor OOM:** skew, too few partitions, big explode → more partitions, fix skew, more memory per core.
- Typical sizing rule of thumb: ~5 cores per executor, leave 1 core + 1 GB per node for OS/daemons.

### 2.12 Fault tolerance
- RDD lineage lets lost partitions be recomputed. Checkpointing truncates long lineage (essential in streaming).
- Failed tasks are retried (default 4 times); speculative execution re-launches slow tasks.

### 2.13 File formats
- **Parquet** (columnar, compressed, predicate pushdown, column pruning) — default choice for analytics.
- **ORC** — columnar, Hive ecosystem. **Avro** — row-based, schema evolution, good for Kafka/ingestion. CSV/JSON — raw landing only.
- **Delta Lake** = Parquet + transaction log (`_delta_log`) → ACID, `MERGE`, time travel, schema enforcement, `OPTIMIZE`/`ZORDER`, `VACUUM`.

### 2.14 Structured Streaming
- Treats a stream as an unbounded table; micro-batches (default) or continuous mode.
- **Output modes:** append, update, complete. **Triggers:** default micro-batch, `processingTime`, `availableNow` (incremental batch).
- **Checkpointing** stores offsets + state → exactly-once with idempotent/transactional sinks (Delta).
- **Watermark** (`withWatermark("ts", "10 minutes")`) bounds state for late data in windowed aggregations.

### 2.15 Small files problem
Many tiny files → slow listing and reads. Fix: `coalesce` before write, Delta `OPTIMIZE`/auto-compaction, sensible `partitionBy`, `maxRecordsPerFile`.

### 2.16 UDFs
Python UDFs serialize rows between JVM and Python → slow and opaque to Catalyst. Prefer built-in functions → pandas UDFs (Arrow-vectorized) → plain UDFs last.

---

## 3. Practical Coding — Must-Solve List (all in `pyspark_practice.py`)
1. Create a DataFrame with an explicit schema.
2. Select, rename, cast, derive columns; `when/otherwise`.
3. Null handling: `fillna`, `dropna`, `coalesce`.
4. Group by with multiple aggregations; `countDistinct`.
5. Inner / left / anti / semi joins + broadcast join.
6. Top-N per group with `row_number`.
7. Running total and LAG-based growth.
8. Deduplicate keeping the latest record per key.
9. Explode arrays and flatten nested JSON structs.
10. Word count (RDD and DataFrame versions).
11. Pivot and unpivot (`stack`).
12. Same query in Spark SQL via a temp view.
13. Write partitioned Parquet; read back with partition pruning.
14. Salting a skewed join.
15. SCD Type 2 with DataFrames (and the Delta `MERGE` version in comments).
16. Read from / write to MySQL via JDBC (template).
17. Structured Streaming skeleton with watermark + checkpoint (template).

---

## 4. Scenario Questions (senior-style)
1. **A job that ran in 10 min now takes 2 hours. How do you debug?** Spark UI: find the slow stage, check skew (max vs median task time), spill to disk, shuffle size, data volume growth, number of partitions, small files, changed plan (`explain`).
2. **Join a 2 TB table with a 50 MB table?** Broadcast the 50 MB table.
3. **Join two huge tables on a skewed key?** AQE skew join, salting, or split hot keys.
4. **Output has 10,000 tiny files?** `coalesce`/`repartition` before write, tune partition columns, Delta OPTIMIZE.
5. **Process only new data daily?** Incremental watermark, Auto Loader / `availableNow`, Delta CDF, MERGE upserts.
6. **Guarantee no duplicates on rerun?** Idempotent writes: `MERGE` on keys or dynamic partition overwrite (`spark.sql.sources.partitionOverwriteMode=dynamic`).
7. **`collect()` crashed the driver?** Never collect big data; aggregate first, `take(n)`, or write out.
8. **How many partitions should I have?** ~2–4× total cores; target 100–200 MB per partition.
9. **cache vs persist vs checkpoint?** cache = persist default level; checkpoint writes to reliable storage and cuts lineage.
10. **Late-arriving events in streaming?** Watermarks + windowed aggregation; update/append modes.

---

## 5. Resources
- spark.apache.org/docs/latest (SQL, DataFrames & Structured Streaming guides)
- *Spark: The Definitive Guide* — Chambers & Zaharia; *Learning Spark, 2nd ed.* — Damji et al.
- Databricks Free Edition + Databricks Academy (free courses), Delta Lake docs (docs.delta.io)
