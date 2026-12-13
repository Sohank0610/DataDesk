---
name: data-interview-deck
description: Build or extend a data-domain interview study pack (Python, SQL/MySQL, Spark/PySpark, or another tech such as Airflow, dbt, Kafka, Snowflake, Azure) with an A-Z roadmap, interview theory, runnable practice code/queries with self-checks, a top-companies guide and a Q&A bank. Use when the user asks for a roadmap, interview prep, theory + practicals, or "add <tech> to DataDesk" for Data Engineer / Data Analyst / Analytics Engineer roles.
---

# Data Interview Deck

Builds a study pack like `%USERPROFILE%\Desktop\DataDesk` (the reference copy; read it before extending).

## Rules
- Save to the user's **local** Desktop: `%USERPROFILE%\Desktop\DataDesk` (not `OneDrive\Desktop`), and keep `.py`/`.sql` files there too.
- Default "top 5 data-domain companies" = Google, Amazon/AWS, Microsoft, Databricks, Snowflake. Describe interview rounds as "commonly reported", never as official.
- Every practice file must be **runnable and self-checking** (asserts / final "ALL ... PASSED" line).

## Layout (one folder per technology)
```
DataDesk/
  README.md                      index + run commands + suggested order
  NN_<Tech>/<Tech>_Roadmap_Theory.md   A-Z roadmap table (stage, topic, use, weeks), analyst vs engineer focus,
                                       interview theory, must-solve list, rapid-fire Q&A, resources
  NN_<Tech>/<tech>_practice.<ext>      runnable exercises with asserts
  04_Interview/Top5_Companies_Guide.md skill matrix (stars) per company, playbook, 12-week plan
  04_Interview/Interview_QA.md         concepts, scenarios, SQL/Python/Spark lists, STAR bank, [G][A][M][D][S] tags
```

## Steps
1. Read the existing README and the matching theory file. Number the new folder after the last one.
2. Write the roadmap/theory file in the same section structure.
3. Write the practice file; tie every exercise to the "must-solve" list.
4. Verify:
   - Python: `python <file>`.
   - MySQL: start a throwaway server in the scratchpad, run the script, then shut it down:
     - `mysqld --no-defaults --initialize-insecure --datadir=<scratch>\data`
     - start it with `--port=3399 --bind-address=127.0.0.1 --mysqlx=OFF`
     - run `mysql -h 127.0.0.1 -P 3399 -u root < file.sql`, then `mysqladmin ... shutdown`
     - MySQL pitfall: a TEMPORARY table can't be referenced twice in one query.
   - PySpark: needs Java 17 (`winget install Microsoft.OpenJDK.17`) + `pip install pyspark==3.5.*`.
     - On Windows use `local[2]` with shuffle partitions and default parallelism set to 2; `local[*]` crawls because Python workers start slowly.
     - Local file writes need `HADOOP_HOME\bin\winutils.exe`; guard them with a skip message.
     - Progress bars use `\r`, so search logs with `tr '\r' '\n'`.
5. Update README, the Top-5 skill matrix and the Interview_QA cross-references.


