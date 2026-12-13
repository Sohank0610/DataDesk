# DataDesk — Python · MySQL · Spark Study Pack for Data Roles

A to Z roadmaps, interview theory and runnable practice for **Data Engineer, Data Analyst and Analytics Engineer** interviews. Tuned to the top 5 data-domain companies: **Google, Amazon/AWS, Microsoft, Databricks and Snowflake**.

## Folder map
| Folder | File | What's inside |
|---|---|---|
| 01_Python | [Python_Roadmap_Theory.md](01_Python/Python_Roadmap_Theory.md) | A–Z roadmap (26 stages), core theory, 20 interview Q&As |
| | [python_practice.py](01_Python/python_practice.py) | 24 coding problems + 10 pandas exercises, all checked with asserts |
| 02_SQL_MySQL | [MySQL_Roadmap_Theory.md](02_SQL_MySQL/MySQL_Roadmap_Theory.md) | A–Z roadmap, execution order, keys, joins, windows, indexes, ACID, normalization, DWH/SCD |
| | [mysql_practice.sql](02_SQL_MySQL/mysql_practice.sql) | Sample schema + data + **64 interview queries** (basics → windows → KPIs → SCD2, procedures, triggers, JSON, EXPLAIN) |
| 03_Spark | [Spark_Roadmap_Theory.md](03_Spark/Spark_Roadmap_Theory.md) | A–Z roadmap, architecture, internals, tuning, Delta, streaming, 10 scenario questions |
| | [pyspark_practice.py](03_Spark/pyspark_practice.py) | 18 PySpark exercises (joins, windows, JSON, skew salting, SCD2, JDBC and streaming templates) |
| 04_Interview | [Top5_Companies_Guide.md](04_Interview/Top5_Companies_Guide.md) | Skill matrix per company, round patterns, extra stack topics, sample questions, 12-week plan |
| | [Interview_QA.md](04_Interview/Interview_QA.md) | DE concepts + scenarios, analyst stats/metrics, SQL/Python/Spark lists, STAR story bank |

## How to run the practice files
```powershell
python 01_Python\python_practice.py
```
```powershell
mysql -u root -p < 02_SQL_MySQL\mysql_practice.sql
```
```powershell
pip install pyspark; python 03_Spark\pyspark_practice.py
```
- The SQL script creates and uses its own database, `datadeck_practice`.
- PySpark needs **Java 17** installed with `JAVA_HOME` set. Tested with Microsoft OpenJDK 17 (`winget install Microsoft.OpenJDK.17`) and PySpark 3.5.10. You can also paste it into a free Databricks workspace.
- **Windows notes:**
  - The script uses `local[2]`. More cores make each step slower on Windows, because Python worker processes start slowly there.
  - Exercise 13 (Parquet write) is skipped unless `HADOOP_HOME` points to a folder with `bin\winutils.exe`. Spark on Windows needs that file to write local files.

## Suggested order
1. SQL (weeks 1–4), the most tested skill at all 5 companies
2. Python (weeks 5–6)
3. Data modeling + MySQL internals (week 7)
4. Spark (weeks 8–10)
5. Company-specific stack + mock interviews (weeks 11–12). See the 12-week plan in the Top-5 guide.
