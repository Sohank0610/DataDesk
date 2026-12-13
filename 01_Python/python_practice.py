"""
DataDeck - Python practice for Data Engineering / Data Analysis interviews.
Run:  python python_practice.py
Every solution has an assert, so if the script prints "ALL PYTHON CHECKS PASSED" they all work.
Section 3 (pandas) is skipped automatically if pandas is not installed (pip install pandas).
"""
from __future__ import annotations

import csv
import functools
import heapq
import io
import json
import time
from collections import Counter, defaultdict
from datetime import date

# =====================================================================
# SECTION 1 - CORE / DSA QUESTIONS
# =====================================================================

# Q1 Reverse a string & palindrome check
def is_palindrome(s: str) -> bool:
    clean = "".join(ch.lower() for ch in s if ch.isalnum())
    return clean == clean[::-1]

assert "data"[::-1] == "atad"
assert is_palindrome("A man, a plan, a canal: Panama")

# Q2 Word frequency
def word_freq(text: str) -> dict[str, int]:
    return dict(Counter(text.lower().split()))

assert word_freq("spark sql spark")["spark"] == 2

# Q3 Duplicates & order-preserving dedup
def find_duplicates(xs):
    return sorted(k for k, v in Counter(xs).items() if v > 1)

def dedup_keep_order(xs):
    seen, out = set(), []
    for x in xs:
        if x not in seen:
            seen.add(x)
            out.append(x)
    return out        # one-liner alternative: list(dict.fromkeys(xs))

assert find_duplicates([1, 2, 2, 3, 3, 3]) == [2, 3]
assert dedup_keep_order([3, 1, 3, 2, 1]) == [3, 1, 2]

# Q4 Two-sum (hash map, O(n))
def two_sum(nums, target):
    pos = {}
    for i, n in enumerate(nums):
        if target - n in pos:
            return [pos[target - n], i]
        pos[n] = i
    return []

assert two_sum([2, 7, 11, 15], 9) == [0, 1]

# Q5 Second largest without sorting
def second_largest(nums):
    first = second = float("-inf")
    for n in nums:
        if n > first:
            first, second = n, first
        elif first > n > second:
            second = n
    return None if second == float("-inf") else second

assert second_largest([10, 5, 20, 20, 8]) == 10

# Q6 Flatten nested list (recursion)
def flatten(xs):
    for x in xs:
        if isinstance(x, list):
            yield from flatten(x)
        else:
            yield x

assert list(flatten([1, [2, [3, 4]], 5])) == [1, 2, 3, 4, 5]

# Q7 Group anagrams
def group_anagrams(words):
    groups = defaultdict(list)
    for w in words:
        groups["".join(sorted(w))].append(w)
    return list(groups.values())

assert ["eat", "tea", "ate"] in group_anagrams(["eat", "tea", "tan", "ate", "nat"])

# Q8 Merge two sorted lists
def merge_sorted(a, b):
    i = j = 0
    out = []
    while i < len(a) and j < len(b):
        if a[i] <= b[j]:
            out.append(a[i]); i += 1
        else:
            out.append(b[j]); j += 1
    return out + a[i:] + b[j:]

assert merge_sorted([1, 4, 7], [2, 3, 9]) == [1, 2, 3, 4, 7, 9]

# Q9 Missing number in 1..n
def missing_number(nums, n):
    return n * (n + 1) // 2 - sum(nums)

assert missing_number([1, 2, 4, 5], 5) == 3

# Q10 Top-K frequent
def top_k(nums, k):
    return [x for x, _ in heapq.nlargest(k, Counter(nums).items(), key=lambda kv: kv[1])]

assert top_k([1, 1, 1, 2, 2, 3], 2) == [1, 2]

# Q11 Longest substring without repeating chars (sliding window)
def longest_unique(s):
    last, start, best = {}, 0, 0
    for i, ch in enumerate(s):
        if ch in last and last[ch] >= start:
            start = last[ch] + 1
        last[ch] = i
        best = max(best, i - start + 1)
    return best

assert longest_unique("abcabcbb") == 3

# Q12 Balanced brackets (stack)
def balanced(s):
    pairs, stack = {")": "(", "]": "[", "}": "{"}, []
    for ch in s:
        if ch in "([{":
            stack.append(ch)
        elif ch in pairs:
            if not stack or stack.pop() != pairs[ch]:
                return False
    return not stack

assert balanced("{[()]}") and not balanced("(]")

# Q13 Fibonacci with memoization
@functools.lru_cache(maxsize=None)
def fib(n):
    return n if n < 2 else fib(n - 1) + fib(n - 2)

assert fib(50) == 12586269025

# Q14 Batch / chunk generator (used for bulk inserts)
def chunks(xs, size):
    for i in range(0, len(xs), size):
        yield xs[i:i + size]

assert list(chunks([1, 2, 3, 4, 5], 2)) == [[1, 2], [3, 4], [5]]

# =====================================================================
# SECTION 2 - DATA-DOMAIN PYTHON
# =====================================================================

SAMPLE_CSV = """order_id,customer,amount,order_date
1,alice,120.5,2026-01-05
2,bob,80,2026-01-06
3,alice,40,2026-02-01
4,carol,,2026-02-03
5,bob,200,2026-02-10
"""

# Q15 Lazy CSV reading with a generator + aggregation (constant memory)
def read_rows(fileobj):
    for row in csv.DictReader(fileobj):
        yield row

def revenue_by_customer(fileobj):
    totals = defaultdict(float)
    for row in read_rows(fileobj):
        if row["amount"]:                     # skip null amounts
            totals[row["customer"]] += float(row["amount"])
    return dict(totals)

assert revenue_by_customer(io.StringIO(SAMPLE_CSV)) == {"alice": 160.5, "bob": 280.0}

# Q16 Flatten nested JSON (typical API response)
def flatten_json(obj, parent="", sep="_"):
    flat = {}
    for k, v in obj.items():
        key = f"{parent}{sep}{k}" if parent else k
        if isinstance(v, dict):
            flat.update(flatten_json(v, key, sep))
        elif isinstance(v, list):
            flat[key] = json.dumps(v)          # keep arrays as JSON strings (or explode them)
        else:
            flat[key] = v
    return flat

api = {"id": 7, "user": {"name": "Asha", "address": {"city": "Pune"}}, "tags": ["a", "b"]}
assert flatten_json(api) == {"id": 7, "user_name": "Asha", "user_address_city": "Pune", "tags": '["a", "b"]'}

# Q17 Dedup keeping latest record per key
def latest_per_key(records, key="id", ts="updated_at"):
    latest = {}
    for r in records:
        if r[key] not in latest or r[ts] > latest[r[key]][ts]:
            latest[r[key]] = r
    return list(latest.values())

recs = [
    {"id": 1, "status": "new", "updated_at": "2026-01-01"},
    {"id": 1, "status": "paid", "updated_at": "2026-01-03"},
    {"id": 2, "status": "new", "updated_at": "2026-01-02"},
]
assert {r["id"]: r["status"] for r in latest_per_key(recs)} == {1: "paid", 2: "new"}

# Q18 Retry decorator with exponential backoff
def retry(times=3, base_delay=0.01, exceptions=(Exception,)):
    def deco(fn):
        @functools.wraps(fn)
        def wrapper(*args, **kwargs):
            for attempt in range(1, times + 1):
                try:
                    return fn(*args, **kwargs)
                except exceptions:
                    if attempt == times:
                        raise
                    time.sleep(base_delay * 2 ** (attempt - 1))
        return wrapper
    return deco

_calls = {"n": 0}

@retry(times=3)
def flaky_api():
    _calls["n"] += 1
    if _calls["n"] < 3:
        raise ConnectionError("temporary")
    return "ok"

assert flaky_api() == "ok" and _calls["n"] == 3

# Q19 Timer decorator for pipeline steps
def timer(fn):
    @functools.wraps(fn)
    def wrapper(*a, **kw):
        t0 = time.perf_counter()
        result = fn(*a, **kw)
        wrapper.last_seconds = time.perf_counter() - t0
        return result
    return wrapper

@timer
def transform_step(n):
    return sum(range(n))

transform_step(10_000)
assert transform_step.__name__ == "transform_step" and transform_step.last_seconds >= 0

# Q20 Paginated API fetch pattern (fake API so it runs offline)
FAKE_PAGES = {1: {"data": [1, 2], "next": 2}, 2: {"data": [3], "next": None}}

def fetch_page(page):              # in real life: requests.get(url, params={"page": page}, timeout=30).json()
    return FAKE_PAGES[page]

def fetch_all():
    page, out = 1, []
    while page:
        resp = fetch_page(page)
        out.extend(resp["data"])
        page = resp["next"]
    return out

assert fetch_all() == [1, 2, 3]

# Q21 Data-quality checker
def dq_report(rows, key, not_null, ranges):
    keys = [r[key] for r in rows]
    report = {
        "row_count": len(rows),
        "duplicate_keys": [k for k, c in Counter(keys).items() if c > 1],
        "null_counts": {c: sum(1 for r in rows if r.get(c) in (None, "")) for c in not_null},
        "out_of_range": {c: sum(1 for r in rows if r.get(c) not in (None, "") and not lo <= float(r[c]) <= hi)
                         for c, (lo, hi) in ranges.items()},
    }
    report["passed"] = not report["duplicate_keys"] and not any(report["null_counts"].values()) \
        and not any(report["out_of_range"].values())
    return report

rows = list(csv.DictReader(io.StringIO(SAMPLE_CSV)))
rep = dq_report(rows, "order_id", ["amount"], {"amount": (0, 150)})
assert rep["null_counts"]["amount"] == 1 and rep["out_of_range"]["amount"] == 1 and not rep["passed"]

# Q22 SCD Type 2 merge in plain Python
def scd2_merge(dim, incoming, key, tracked, load_date):
    """dim rows: {key, ...tracked, start_date, end_date, is_current}"""
    current = {r[key]: r for r in dim if r["is_current"]}
    out = [dict(r) for r in dim]
    for new in incoming:
        old = current.get(new[key])
        if old and all(old[c] == new[c] for c in tracked):
            continue                                        # no change
        if old:                                             # expire old version
            for r in out:
                if r[key] == new[key] and r["is_current"]:
                    r["end_date"], r["is_current"] = load_date, False
        out.append({key: new[key], **{c: new[c] for c in tracked},
                    "start_date": load_date, "end_date": None, "is_current": True})
    return out

dim = [{"cust_id": 1, "city": "Pune", "start_date": date(2025, 1, 1), "end_date": None, "is_current": True}]
res = scd2_merge(dim, [{"cust_id": 1, "city": "Mumbai"}, {"cust_id": 2, "city": "Nagpur"}],
                 "cust_id", ["city"], date(2026, 12, 13))
assert len(res) == 3 and sum(r["is_current"] for r in res) == 2

# Q23 Group-by aggregation without pandas
def group_agg(rows, by, col):
    acc = defaultdict(lambda: {"count": 0, "sum": 0.0})
    for r in rows:
        if r[col]:
            acc[r[by]]["count"] += 1
            acc[r[by]]["sum"] += float(r[col])
    return {k: {**v, "avg": v["sum"] / v["count"]} for k, v in acc.items()}

assert group_agg(rows, "customer", "amount")["bob"]["avg"] == 140.0

# Q23b OOP: a tiny reusable pipeline framework (dataclass + polymorphism)
from dataclasses import dataclass, field

@dataclass
class Pipeline:
    name: str
    steps: list = field(default_factory=list)

    def add(self, fn):
        self.steps.append(fn)
        return self                       # fluent API

    def run(self, data):
        for step in self.steps:
            data = step(data)
        return data

p = Pipeline("orders").add(lambda rs: [r for r in rs if r["amount"]]) \
                      .add(lambda rs: [{**r, "amount": float(r["amount"])} for r in rs])
assert len(p.run(rows)) == 4

# =====================================================================
# SECTION 3 - PANDAS (skipped if pandas missing)
# =====================================================================
try:
    import pandas as pd
    import numpy as np
except ImportError:
    pd = None
    print("pandas not installed - skipping pandas section (pip install pandas)")

if pd is not None:
    df = pd.read_csv(io.StringIO(SAMPLE_CSV), parse_dates=["order_date"])

    # P1 null handling
    assert df["amount"].isna().sum() == 1
    df["amount"] = df["amount"].fillna(0)

    # P2 groupby + multiple aggregations
    agg = df.groupby("customer").agg(orders=("order_id", "count"), revenue=("amount", "sum")).reset_index()
    assert agg.loc[agg.customer == "bob", "revenue"].item() == 280

    # P3 top-N per group (= SQL ROW_NUMBER)
    df["rn"] = df.groupby("customer")["amount"].rank(method="first", ascending=False)
    top1 = df[df.rn == 1]
    assert set(top1.order_id) == {1, 4, 5}

    # P4 running total per customer (= SUM() OVER (PARTITION BY ... ORDER BY ...))
    df = df.sort_values(["customer", "order_date"])
    df["running_total"] = df.groupby("customer")["amount"].cumsum()
    assert df.loc[df.order_id == 3, "running_total"].item() == 160.5

    # P5 transform = window aggregate keeping row count
    df["pct_of_customer"] = df["amount"] / df.groupby("customer")["amount"].transform("sum")

    # P6 date features & monthly pivot
    df["month"] = df["order_date"].dt.to_period("M").astype(str)
    pivot = df.pivot_table(index="customer", columns="month", values="amount", aggfunc="sum", fill_value=0)
    assert pivot.loc["alice", "2026-01"] == 120.5

    # P7 merge with indicator to find unmatched rows (anti-join)
    customers = pd.DataFrame({"customer": ["alice", "bob", "dave"], "city": ["Pune", "Delhi", "Goa"]})
    m = customers.merge(df[["customer"]].drop_duplicates(), on="customer", how="left", indicator=True)
    assert m.loc[m._merge == "left_only", "customer"].tolist() == ["dave"]

    # P8 vectorized conditional column (instead of apply)
    df["bucket"] = np.where(df["amount"] >= 100, "high", "low")

    # P9 melt (wide -> long)
    long = pivot.reset_index().melt(id_vars="customer", var_name="month", value_name="amount")
    assert len(long) == len(pivot) * len(pivot.columns)

    # P10 duplicates
    dup = pd.DataFrame({"k": [1, 1, 2]})
    assert dup.duplicated().sum() == 1

print("ALL PYTHON CHECKS PASSED")
