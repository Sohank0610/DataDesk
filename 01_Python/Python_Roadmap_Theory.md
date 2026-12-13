# Python for the Data Domain — A to Z Roadmap, Theory & Interview Prep

> Goal: Python that a **Data Engineer / Data Analyst / Analytics Engineer** actually uses — not app development.
> Practice file: [python_practice.py](python_practice.py) (run: `python python_practice.py`)

---

## 1. The Roadmap (A → Z, in order)

| Stage | Topic | What to learn | Data-domain use | Weeks |
|---|---|---|---|---|
| A | Setup | Python 3.11+, venv / uv / conda, pip, VS Code, Jupyter | Reproducible environments | 0.5 |
| B | Basics | Variables, types, operators, `if/elif/else`, `for/while`, `break/continue` | Everything | 1 |
| C | Core data structures | `list`, `tuple`, `set`, `dict`, slicing, comprehensions | Row/record handling, lookups, dedup | 1 |
| D | Strings | `split`, `join`, `strip`, f-strings, `re` (regex) | Cleaning text columns, parsing logs | 0.5 |
| E | Functions | args, `*args/**kwargs`, defaults, lambda, scope (LEGB), recursion | Reusable transforms | 0.5 |
| F | Files & formats | `open`, `with`, CSV, JSON, Parquet, YAML, `pathlib` | Ingestion & landing zones | 0.5 |
| G | Errors & logging | `try/except/else/finally`, custom exceptions, `logging` | Robust pipelines | 0.5 |
| H | Modules & packaging | imports, `__name__ == "__main__"`, `pyproject.toml` | Shipping pipeline code | 0.5 |
| I | Iterators & generators | `iter`, `next`, `yield`, generator expressions, `itertools` | Streaming huge files with low memory | 0.5 |
| J | Decorators & context managers | `@wraps`, timing/retry decorators, `contextlib` | Retry API calls, DB connections | 0.5 |
| K | OOP | class, `__init__`, inheritance, `@property`, dunder methods, dataclasses | Connectors, pipeline framework design | 1 |
| L | Collections | `Counter`, `defaultdict`, `deque`, `namedtuple`, `heapq` | Counting, top-N, sliding windows | 0.5 |
| M | NumPy | ndarray, vectorization, broadcasting, `np.where` | Fast numeric work | 0.5 |
| N | Pandas | Series/DataFrame, `loc/iloc`, `groupby`, `merge`, `pivot_table`, `melt`, nulls, dtypes, `apply` vs vectorized | Analysis + small ETL | 2 |
| O | Datetime | `datetime`, `timedelta`, `pd.to_datetime`, time zones, resample | Time-series, SCD dates | 0.5 |
| P | Databases | DB-API, `mysql-connector`/`PyMySQL`, SQLAlchemy, `pd.read_sql`, parameterized queries | Extract/Load | 0.5 |
| Q | APIs | `requests`, pagination, auth headers, rate limits, retries | API ingestion | 0.5 |
| R | Data quality | null/dup/range checks, `pydantic`, Great Expectations / pandera | Trustworthy data | 0.5 |
| S | Visualization | matplotlib, seaborn, plotly | Analyst EDA & reports | 0.5 |
| T | Testing | `pytest`, fixtures, mocking | CI for pipelines | 0.5 |
| U | Concurrency | threading (I/O), multiprocessing (CPU), `asyncio`, `concurrent.futures` | Parallel API pulls | 0.5 |
| V | Performance | Big-O, vectorize, chunking, Polars, profiling | Scale on one machine | 0.5 |
| W | Orchestration | Airflow DAGs (PythonOperator), Prefect, dbt-python | Scheduling pipelines | 1 |
| X | Cloud SDKs | `boto3` (S3), Azure SDK, GCS | Lake ingestion | 0.5 |
| Y | PySpark bridge | DataFrame API (see Spark folder) | Big data | — |
| Z | Capstone | End-to-end ETL: API → clean → MySQL → report | Portfolio project | 1 |

**Analyst track focus:** B–F, L, N, O, P, S, statistics (mean/median/std, percentiles, correlation, A/B test with `scipy.stats`).
**Engineer track focus:** everything, with extra depth on F, G, I, J, K, P, Q, R, T, U, W, X.

---

## 2. Core Theory (interview-ready answers)

### 2.1 Language fundamentals
- **Python is** dynamically typed, strongly typed, interpreted (compiled to bytecode, run by the CPython VM), garbage-collected (reference counting + cyclic GC).
- **Mutable vs immutable:** mutable = `list`, `dict`, `set`, `bytearray`; immutable = `int`, `float`, `str`, `tuple`, `frozenset`. Only immutable (hashable) objects can be dict keys / set members.
- **`is` vs `==`:** `is` compares identity (same object), `==` compares value.
- **Shallow vs deep copy:** `copy.copy()` copies the outer container only; `copy.deepcopy()` copies nested objects too.
- **Mutable default argument trap:** `def f(x=[])` shares one list across calls → use `x=None` then `x = x or []`.
- **LEGB scope:** Local → Enclosing → Global → Built-in. `global` / `nonlocal` to rebind.
- **`*args` / `**kwargs`:** variable positional / keyword arguments.
- **List vs tuple:** tuple is immutable, hashable, slightly faster and lighter; use for fixed records.
- **List vs set lookup:** `x in list` is O(n); `x in set` / `dict` is O(1) average (hash table).
- **Comprehensions:** `[f(x) for x in xs if cond]`, dict `{k: v for ...}`, set `{...}`, generator `(...)`.

### 2.2 Generators & iterators (very common in DE interviews)
- An **iterator** implements `__iter__` and `__next__`. A **generator** is a function using `yield`; it produces values lazily.
- **Why it matters:** reading a 50 GB file line-by-line with a generator uses constant memory.
- `return` ends a function; `yield` pauses it and keeps state.

### 2.3 Decorators & context managers
- **Decorator** = a function that takes a function and returns a wrapped function (`@retry`, `@timer`, `@lru_cache`). Use `functools.wraps` to keep the name/docstring.
- **Context manager** (`with`) guarantees setup/teardown via `__enter__`/`__exit__` — files, DB connections, locks.

### 2.4 OOP
- 4 pillars: **encapsulation, abstraction, inheritance, polymorphism**.
- `@staticmethod` (no self/cls), `@classmethod` (gets cls — alternate constructors), `@property` (computed attribute).
- **MRO** (method resolution order) — C3 linearization for multiple inheritance; `super()` follows it.
- `@dataclass` auto-generates `__init__`, `__repr__`, `__eq__` — great for records/configs.

### 2.5 GIL & concurrency
- The **GIL** (Global Interpreter Lock) allows only one thread to run Python bytecode at a time in CPython.
- **I/O-bound** (API calls, DB reads) → threads or `asyncio` work well (GIL released while waiting).
- **CPU-bound** (heavy compute) → `multiprocessing` / `ProcessPoolExecutor`, or vectorized NumPy/Polars/Spark.
- (Python 3.13+ offers an experimental free-threaded build, but interviews still expect the classic answer.)

### 2.6 Pandas theory
- **Series** = 1-D labeled array; **DataFrame** = 2-D table of Series sharing an index.
- `loc` = label based, `iloc` = integer position based.
- `merge` = SQL-style joins (`how='inner'|'left'|'right'|'outer'`), `join` = index-based, `concat` = stack.
- `groupby` = split → apply → combine. `agg` (reduce), `transform` (same shape as input — like a SQL window), `filter`.
- `apply` with Python functions is slow (row loop); prefer **vectorized** ops (`np.where`, `.str`, `.dt`).
- Missing data: `isna`, `fillna`, `dropna`; `NaN` is a float → integer columns become float unless using `Int64`.
- Memory: `category` dtype for low-cardinality strings, `downcast` numerics, read in `chunksize`.
- **Pandas vs Polars vs PySpark:** pandas = single machine, eager, in memory; Polars = single machine, multi-threaded, lazy option, Arrow based; PySpark = distributed cluster.

### 2.7 Data engineering concepts in Python
- **Idempotency:** re-running a job gives the same result (use upsert / overwrite partition, not blind append).
- **Incremental load:** use a watermark (`updated_at > last_max`).
- **Parameterized SQL:** `cursor.execute("... WHERE id=%s", (id,))` — prevents SQL injection.
- **Retries with exponential backoff** for flaky APIs.
- **Schema validation** before load (pydantic / pandera).
- **Logging over print**; structured logs; never log secrets; secrets from env/secret manager.

---

## 3. Practical Coding — Must-Solve List

Solve these by hand (all solved in `python_practice.py`):

**Core / DSA (asked in almost every DE round)**
1. Reverse a string / check palindrome.
2. Count frequency of words / characters (`Counter`).
3. Find duplicates in a list; remove duplicates while preserving order.
4. Two-sum (hash map).
5. Find the 2nd largest number without sorting.
6. Flatten a nested list (recursion).
7. Anagram grouping.
8. Merge two sorted lists.
9. Find missing number in 1..n.
10. Top-K frequent elements (`heapq`).
11. Longest substring without repeating characters (sliding window).
12. Validate balanced brackets (stack).
13. Fibonacci with memoization (`lru_cache`).
14. Chunk a list into batches of size n (generator).

**Data-domain style**
15. Read a large CSV lazily with a generator and aggregate.
16. Flatten a nested JSON (API response) into flat columns.
17. Deduplicate records keeping the latest by `updated_at`.
18. Retry decorator with exponential backoff.
19. Timer decorator for pipeline steps.
20. Paginated API fetch pattern.
21. Data-quality checker (nulls, duplicates, ranges) returning a report.
22. SCD-Type-2 merge logic in plain Python.
23. Group-by + aggregation without pandas (`defaultdict`).
24. Pandas: top-N per group, running total, pivot, merge with indicator, fill nulls, date features.

---

## 4. Interview Questions (Theory) — Quick Answers

1. **Difference between list, tuple, set, dict?** Ordered-mutable / ordered-immutable / unordered-unique / key-value hash map.
2. **What is a lambda?** Anonymous single-expression function: `lambda x: x * 2`.
3. **`map`, `filter`, `reduce`?** Apply function / keep items where true / fold to one value (`functools.reduce`).
4. **What is `__init__`?** Instance initializer (constructor runs `__new__` first).
5. **`__str__` vs `__repr__`?** User-friendly vs unambiguous developer representation.
6. **What does `if __name__ == "__main__":` do?** Runs code only when the file is executed directly, not when imported.
7. **Pickling?** Serializing Python objects to bytes (`pickle`) — never unpickle untrusted data.
8. **How is memory managed?** Private heap, reference counting, cyclic garbage collector.
9. **What is a virtual environment?** Isolated interpreter + packages per project.
10. **Exceptions you've handled in pipelines?** `KeyError`, `ValueError`, `ConnectionError`, `TimeoutError`, `json.JSONDecodeError`.
11. **How do you process a file bigger than RAM?** Generators / `chunksize` / Polars lazy / Spark.
12. **`apply` vs `map` vs `applymap` in pandas?** DataFrame row/column function / Series element-wise / DataFrame element-wise (`DataFrame.map` in pandas 2.1+).
13. **`merge` vs `join` vs `concat`?** Column-key join / index join / stacking.
14. **How to handle missing values?** Drop, fill (mean/median/mode/ffill), flag, or impute based on business meaning.
15. **How to find duplicates in pandas?** `df.duplicated(subset=[...], keep=False)`; remove with `drop_duplicates`.
16. **What is vectorization?** Operating on whole arrays in C instead of Python loops — 10–100x faster.
17. **Deep copy vs view in pandas?** Slices may be views; use `.copy()` to avoid `SettingWithCopyWarning`.
18. **How do you connect Python to MySQL?** `mysql.connector.connect(...)` or SQLAlchemy engine + `pd.read_sql` / `df.to_sql`.
19. **How do you schedule Python jobs?** cron / Windows Task Scheduler / Airflow / Prefect.
20. **How do you test data pipelines?** Unit test transforms with pytest + small fixture DataFrames; data-quality checks in the pipeline.

---

## 5. Resources
- Official tutorial: docs.python.org/3/tutorial
- *Python for Data Analysis* — Wes McKinney (pandas creator)
- *Fluent Python* — Luciano Ramalho (advanced)
- Practice: LeetCode (Easy/Medium arrays, strings, hash maps), HackerRank Python, StrataScratch (pandas)
