"""
DataDeck - PySpark practice for Data Engineering interviews.
Needs: Java 17 (set JAVA_HOME) + `pip install pyspark`   -> python pyspark_practice.py
Or paste the sections into a Databricks notebook (spark already exists there).
Every exercise ends with an assert, so "ALL PYSPARK CHECKS PASSED" means everything works.
"""
import os
import shutil
import tempfile

from pyspark.sql import SparkSession, Window
from pyspark.sql import functions as F
from pyspark.sql.types import (ArrayType, DateType, DoubleType, IntegerType,
                               StringType, StructField, StructType)

spark = (SparkSession.builder
         .appName("DataDeck-PySpark")
         .master("local[2]")                                # 2 cores: on Windows each Python worker start is slow
         .config("spark.default.parallelism", "2")
         .config("spark.sql.shuffle.partitions", "2")      # small data -> few shuffle partitions
         .config("spark.sql.adaptive.enabled", "true")     # AQE (default on in 3.2+)
         .getOrCreate())
spark.sparkContext.setLogLevel("ERROR")

# ---------------------------------------------------------------------
# 1. DataFrame with an explicit schema (faster + safer than inferSchema)
# ---------------------------------------------------------------------
order_schema = StructType([
    StructField("order_id", IntegerType(), False),
    StructField("customer_id", IntegerType(), True),
    StructField("amount", DoubleType(), True),
    StructField("order_date", StringType(), True),
    StructField("status", StringType(), True),
])
orders = spark.createDataFrame([
    (1, 1, 120.0, "2026-01-05", "delivered"),
    (2, 2, 80.0,  "2026-01-15", "delivered"),
    (3, 1, 40.0,  "2026-02-02", "delivered"),
    (4, 3, None,  "2026-02-20", "cancelled"),
    (5, 2, 200.0, "2026-03-01", "shipped"),
    (6, 4, 150.0, "2026-03-03", "delivered"),
    (7, 1, 90.0,  "2026-03-18", "placed"),
], order_schema)

customers = spark.createDataFrame(
    [(1, "Asha", "Pune"), (2, "Bilal", "Mumbai"), (3, "Chitra", "Pune"), (4, "Dev", "Delhi"), (5, "Esha", "Goa")],
    ["customer_id", "name", "city"])

assert orders.count() == 7

# ---------------------------------------------------------------------
# 2. Select / cast / derive / when-otherwise
# ---------------------------------------------------------------------
orders = (orders
          .withColumn("order_date", F.to_date("order_date"))
          .withColumn("month", F.date_format("order_date", "yyyy-MM"))
          .withColumn("size", F.when(F.col("amount") >= 100, "large")
                               .when(F.col("amount").isNotNull(), "small")
                               .otherwise("unknown")))
assert dict(orders.groupBy("size").count().collect()) == {"large": 3, "small": 3, "unknown": 1}

# ---------------------------------------------------------------------
# 3. Null handling
# ---------------------------------------------------------------------
assert orders.filter(F.col("amount").isNull()).count() == 1
clean = orders.fillna({"amount": 0.0})
assert clean.filter(F.col("amount").isNull()).count() == 0

# ---------------------------------------------------------------------
# 4. Aggregations
# ---------------------------------------------------------------------
agg = (clean.filter(F.col("status") != "cancelled")
       .groupBy("customer_id")
       .agg(F.count("*").alias("orders"),
            F.sum("amount").alias("revenue"),
            F.round(F.avg("amount"), 2).alias("aov"),
            F.countDistinct("month").alias("active_months")))
assert agg.filter("customer_id = 1").first()["revenue"] == 250.0

# ---------------------------------------------------------------------
# 5. Joins: inner, left, anti, semi, broadcast
# ---------------------------------------------------------------------
inner = clean.join(customers, "customer_id", "inner")
never_ordered = customers.join(orders, "customer_id", "left_anti")      # NOT EXISTS
ordered = customers.join(orders, "customer_id", "left_semi")            # EXISTS
bcast = clean.join(F.broadcast(customers), "customer_id")              # small dim -> broadcast
assert [r.name for r in never_ordered.collect()] == ["Esha"]
assert ordered.count() == 4 and inner.count() == bcast.count() == 7
# bcast.explain()  -> look for BroadcastHashJoin in the physical plan

# ---------------------------------------------------------------------
# 6. Top-N per group (row_number)
# ---------------------------------------------------------------------
w_rank = Window.partitionBy("customer_id").orderBy(F.col("amount").desc())
top1 = clean.withColumn("rn", F.row_number().over(w_rank)).filter("rn = 1")
assert {r.order_id for r in top1.collect()} == {1, 4, 5, 6}

# ---------------------------------------------------------------------
# 7. Running total + LAG growth
# ---------------------------------------------------------------------
w_run = (Window.partitionBy("customer_id").orderBy("order_date")
         .rowsBetween(Window.unboundedPreceding, Window.currentRow))
w_lag = Window.partitionBy("customer_id").orderBy("order_date")
running = (clean.withColumn("running_total", F.sum("amount").over(w_run))
                .withColumn("prev_amount", F.lag("amount").over(w_lag))
                .withColumn("diff", F.col("amount") - F.col("prev_amount")))
assert running.filter("order_id = 7").first()["running_total"] == 250.0

# ---------------------------------------------------------------------
# 8. Dedup keeping the latest record per key
# ---------------------------------------------------------------------
cdc = spark.createDataFrame([
    (1, "new", "2026-01-01 10:00"), (1, "paid", "2026-01-03 09:00"), (2, "new", "2026-01-02 08:00"),
    (2, "new", "2026-01-02 08:00"),                       # exact duplicate
], ["id", "status", "updated_at"])
w_latest = Window.partitionBy("id").orderBy(F.col("updated_at").desc())
latest = cdc.withColumn("rn", F.row_number().over(w_latest)).filter("rn = 1").drop("rn")
assert {r.id: r.status for r in latest.collect()} == {1: "paid", 2: "new"}
assert cdc.dropDuplicates().count() == 3                  # exact-duplicate removal

# ---------------------------------------------------------------------
# 9. Nested JSON: structs + arrays -> explode & flatten
# ---------------------------------------------------------------------
json_rows = ['{"id":1,"user":{"name":"Asha","city":"Pune"},"items":[{"sku":"A1","qty":2},{"sku":"B2","qty":1}]}',
             '{"id":2,"user":{"name":"Dev","city":"Delhi"},"items":[]}']
raw = spark.read.json(spark.sparkContext.parallelize(json_rows))
flat = (raw.select("id", F.col("user.name").alias("user_name"), F.col("user.city").alias("city"),
                   F.explode_outer("items").alias("item"))          # explode_outer keeps id=2
           .select("id", "user_name", "city", "item.sku", "item.qty"))
assert flat.count() == 3

# ---------------------------------------------------------------------
# 10. Word count - RDD and DataFrame versions
# ---------------------------------------------------------------------
lines = ["spark is fast", "spark sql is great", "python and spark"]
rdd_wc = (spark.sparkContext.parallelize(lines)
          .flatMap(lambda l: l.split())
          .map(lambda w: (w, 1))
          .reduceByKey(lambda a, b: a + b))
assert dict(rdd_wc.collect())["spark"] == 3
df_wc = (spark.createDataFrame([(l,) for l in lines], ["line"])
         .select(F.explode(F.split("line", " ")).alias("word"))
         .groupBy("word").count())
assert df_wc.filter("word = 'spark'").first()["count"] == 3

# ---------------------------------------------------------------------
# 11. Pivot and unpivot
# ---------------------------------------------------------------------
pivot = clean.groupBy("customer_id").pivot("month", ["2026-01", "2026-02", "2026-03"]).sum("amount").fillna(0)
assert pivot.filter("customer_id = 1").first()["2026-03"] == 90.0
unpivot = pivot.selectExpr("customer_id",
                           "stack(3, '2026-01', `2026-01`, '2026-02', `2026-02`, '2026-03', `2026-03`) as (month, amount)")
assert unpivot.count() == pivot.count() * 3

# ---------------------------------------------------------------------
# 12. Spark SQL on a temp view (same as DataFrame API - same Catalyst plan)
# ---------------------------------------------------------------------
clean.createOrReplaceTempView("orders")
customers.createOrReplaceTempView("customers")
sql_top = spark.sql("""
    SELECT c.city, SUM(o.amount) AS revenue,
           DENSE_RANK() OVER (ORDER BY SUM(o.amount) DESC) AS rnk
    FROM orders o JOIN customers c USING (customer_id)
    WHERE o.status <> 'cancelled'
    GROUP BY c.city
""")
assert sql_top.filter("rnk = 1").first()["city"] == "Mumbai"   # 280 vs Pune 250

# ---------------------------------------------------------------------
# 13. Partitioned Parquet write + partition pruning on read
# ---------------------------------------------------------------------
out_dir = os.path.join(tempfile.mkdtemp(prefix="datadeck_"), "orders_parquet")
if os.name == "nt" and not os.environ.get("HADOOP_HOME"):
    # Spark on Windows needs Hadoop's winutils.exe (HADOOP_HOME\bin) to write local files.
    # Databricks / Linux / Mac don't need it. Skipping instead of crashing.
    print("SKIPPED exercise 13 (Parquet write): set HADOOP_HOME with winutils.exe to run it on Windows")
else:
    (clean.coalesce(1)                                   # fewer files per partition
          .write.mode("overwrite").partitionBy("month").parquet(out_dir))
    march = spark.read.parquet(out_dir).filter("month = '2026-03'")   # reads only month=2026-03 folder
    assert march.count() == 3
    # march.explain() -> PartitionFilters: [isnotnull(month), (month = 2026-03)]

# ---------------------------------------------------------------------
# 14. Salting a skewed join
# ---------------------------------------------------------------------
SALT = 4
facts = spark.createDataFrame([(1, i) for i in range(100)] + [(2, 0)], ["key", "val"])   # key 1 is hot
dim = spark.createDataFrame([(1, "hot"), (2, "cold")], ["key", "label"])
facts_salted = facts.withColumn("salt", (F.rand(seed=42) * SALT).cast("int"))
dim_salted = dim.crossJoin(spark.range(SALT).withColumnRenamed("id", "salt"))       # replicate dim per salt
salted_join = facts_salted.join(dim_salted, ["key", "salt"]).drop("salt")
assert salted_join.count() == 101

# ---------------------------------------------------------------------
# 15. SCD Type 2 with DataFrames
# ---------------------------------------------------------------------
dim_cust = spark.createDataFrame([
    (1, "Asha", "Pune", "2025-12-01", None, True),
    (2, "Bilal", "Mumbai", "2026-01-03", None, True),
], "customer_id int, name string, city string, start_date string, end_date string, is_current boolean")
incoming = spark.createDataFrame([(1, "Asha", "Mumbai"), (3, "Gauri", "Pune")], ["customer_id", "name", "city"])
LOAD = "2026-12-13"

cur = dim_cust.filter("is_current")
hist = dim_cust.filter("NOT is_current")
joined = cur.alias("d").join(incoming.alias("s"), "customer_id", "full_outer")
changed_keys = joined.filter("d.name IS NOT NULL AND s.name IS NOT NULL AND (d.city <> s.city OR d.name <> s.name)") \
                     .select("customer_id")
expired = (cur.join(changed_keys, "customer_id", "left_semi")
              .withColumn("end_date", F.lit(LOAD)).withColumn("is_current", F.lit(False)))
unchanged = cur.join(changed_keys, "customer_id", "left_anti")
new_versions = (incoming.join(unchanged, "customer_id", "left_anti")          # changed + brand-new
                .withColumn("start_date", F.lit(LOAD)).withColumn("end_date", F.lit(None).cast("string"))
                .withColumn("is_current", F.lit(True)))
scd2 = hist.unionByName(unchanged).unionByName(expired).unionByName(new_versions)
assert scd2.count() == 4 and scd2.filter("is_current").count() == 3
# Delta Lake version (Databricks):
#   MERGE INTO dim_customer d USING updates s ON d.customer_id = s.merge_key AND d.is_current
#   WHEN MATCHED AND d.city <> s.city THEN UPDATE SET is_current = false, end_date = current_date()
#   WHEN NOT MATCHED THEN INSERT (...) VALUES (...)

# ---------------------------------------------------------------------
# 16. JDBC template - MySQL (needs mysql-connector-j jar on the classpath)
# ---------------------------------------------------------------------
# df = (spark.read.format("jdbc")
#       .option("url", "jdbc:mysql://localhost:3306/datadeck_practice")
#       .option("dbtable", "(SELECT * FROM orders WHERE order_date >= '2026-03-01') t")  # push filter to DB
#       .option("user", os.environ["MYSQL_USER"]).option("password", os.environ["MYSQL_PWD"])
#       .option("partitionColumn", "order_id").option("lowerBound", 1).option("upperBound", 100000)
#       .option("numPartitions", 8)                                # parallel reads
#       .load())
# df.write.format("jdbc").option(...).option("dbtable", "orders_gold").mode("append").save()

# ---------------------------------------------------------------------
# 17. Structured Streaming template (watermark + checkpoint)
# ---------------------------------------------------------------------
# events = (spark.readStream.format("kafka")
#           .option("kafka.bootstrap.servers", "broker:9092").option("subscribe", "clicks").load()
#           .select(F.from_json(F.col("value").cast("string"), "user_id INT, ts TIMESTAMP, page STRING").alias("e"))
#           .select("e.*"))
# per_window = (events.withWatermark("ts", "10 minutes")
#               .groupBy(F.window("ts", "5 minutes"), "page").count())
# (per_window.writeStream.outputMode("append").format("delta")
#            .option("checkpointLocation", "/chk/clicks").trigger(processingTime="1 minute")
#            .start("/gold/clicks_5min"))

# ---------------------------------------------------------------------
# 18. Caching & plan inspection
# ---------------------------------------------------------------------
reused = clean.filter("status <> 'cancelled'").cache()   # reused by 2 actions below
assert reused.count() == 6 and reused.agg(F.sum("amount")).first()[0] == 680.0
reused.unpersist()

shutil.rmtree(os.path.dirname(out_dir), ignore_errors=True)
print("ALL PYSPARK CHECKS PASSED")
spark.stop()
