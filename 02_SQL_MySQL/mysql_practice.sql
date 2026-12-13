-- =====================================================================
-- DataDeck - MySQL 8 practice: sample schema + interview queries
-- Run whole file:  mysql -u root -p < mysql_practice.sql
-- Or run section by section in MySQL Workbench / DBeaver.
-- Everything lives in its own database `datadeck_practice`.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS datadeck_practice;
USE datadeck_practice;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_items, orders, products, customers, employees, departments,
                     events, logins, dim_customer, stg_customer, daily_sales;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------------
-- SECTION 0 - SCHEMA (DDL + constraints)
-- ---------------------------------------------------------------------
CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE employees (
    emp_id     INT PRIMARY KEY,
    emp_name   VARCHAR(50) NOT NULL,
    dept_id    INT,
    manager_id INT NULL,
    salary     DECIMAL(10,2) NOT NULL CHECK (salary > 0),
    hire_date  DATE NOT NULL,
    email      VARCHAR(100),
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    INDEX idx_emp_dept_salary (dept_id, salary)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(50) NOT NULL,
    city        VARCHAR(50),
    signup_date DATE NOT NULL
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    name       VARCHAR(50) NOT NULL,
    category   VARCHAR(30) NOT NULL,
    price      DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date  DATE NOT NULL,
    status      ENUM('placed','shipped','delivered','cancelled') NOT NULL DEFAULT 'placed',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    INDEX idx_orders_cust_date (customer_id, order_date)
);

CREATE TABLE order_items (
    order_id   INT,
    product_id INT,
    qty        INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),                 -- composite key
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE events (                                    -- product funnel
    user_id    INT,
    event_name VARCHAR(20),
    event_time DATETIME
);

CREATE TABLE logins (user_id INT, login_date DATE);     -- gaps & islands

CREATE TABLE daily_sales (sale_date DATE PRIMARY KEY, revenue DECIMAL(10,2));

-- ---------------------------------------------------------------------
-- SECTION 1 - SAMPLE DATA (DML)
-- ---------------------------------------------------------------------
INSERT INTO departments VALUES (1,'Data Engineering'),(2,'Analytics'),(3,'Sales'),(4,'HR');

INSERT INTO employees VALUES
 (1,'Ravi',   1, NULL, 250000,'2018-04-01','ravi@corp.com'),
 (2,'Sneha',  1, 1,    180000,'2020-06-15','sneha@corp.com'),
 (3,'Arjun',  1, 1,    180000,'2021-01-10','arjun@corp.com'),
 (4,'Meera',  1, 2,    120000,'2023-03-01', NULL),
 (5,'Kabir',  2, 1,    150000,'2019-09-09','kabir@corp.com'),
 (6,'Pooja',  2, 5,    160000,'2022-11-20','pooja@corp.com'),
 (7,'Vikram', 3, 1,     90000,'2017-02-14','vikram@corp.com'),
 (8,'Anita',  3, 7,     95000,'2024-07-01','anita@corp.com'),
 (9,'Sohan',  2, 5,    140000,'2024-01-05','sohan@corp.com'),
 (10,'Ravi',  3, 7,     70000,'2025-05-05','ravi2@corp.com');

INSERT INTO customers (name, city, signup_date) VALUES
 ('Asha','Pune','2025-12-01'),('Bilal','Mumbai','2026-01-03'),('Chitra','Pune','2026-01-20'),
 ('Dev','Delhi','2026-02-11'),('Esha','Mumbai','2026-03-05'),('Farhan','Nagpur','2026-03-25');

INSERT INTO products VALUES
 (101,'Laptop','Electronics',60000),(102,'Mouse','Electronics',800),
 (103,'Desk','Furniture',9000),(104,'Chair','Furniture',5000),(105,'Notebook','Stationery',100);

INSERT INTO orders VALUES
 (1001,1,'2026-01-05','delivered'),(1002,2,'2026-01-15','delivered'),
 (1003,1,'2026-02-02','delivered'),(1004,3,'2026-02-20','cancelled'),
 (1005,2,'2026-03-01','shipped'),  (1006,4,'2026-03-03','delivered'),
 (1007,1,'2026-03-18','placed'),   (1008,5,'2026-03-28','delivered'),
 (1009,3,'2026-04-02','delivered'),(1010,2,'2026-04-10','delivered');

INSERT INTO order_items VALUES
 (1001,101,1,60000),(1001,102,2,800),(1002,103,1,9000),(1003,105,10,100),
 (1004,104,2,5000),(1005,101,1,58000),(1005,104,1,5000),(1006,102,3,800),
 (1007,103,1,9000),(1008,105,20,100),(1009,101,1,59000),(1010,104,4,5000);

INSERT INTO events VALUES
 (1,'visit','2026-03-01 10:00'),(1,'add_to_cart','2026-03-01 10:05'),(1,'purchase','2026-03-01 10:09'),
 (2,'visit','2026-03-01 11:00'),(2,'add_to_cart','2026-03-01 11:02'),
 (3,'visit','2026-03-02 09:00'),
 (4,'visit','2026-03-02 12:00'),(4,'add_to_cart','2026-03-02 12:10'),(4,'purchase','2026-03-02 12:20');

INSERT INTO logins VALUES
 (1,'2026-03-01'),(1,'2026-03-02'),(1,'2026-03-03'),(1,'2026-03-05'),
 (2,'2026-03-01'),(2,'2026-03-03'),(2,'2026-03-04'),(2,'2026-03-05'),(2,'2026-03-06');

INSERT INTO daily_sales VALUES
 ('2026-03-01',100),('2026-03-02',150),('2026-03-03',90),('2026-03-05',200),
 ('2026-03-06',120),('2026-03-07',180),('2026-03-08',160),('2026-03-09',210);

-- =====================================================================
-- SECTION 2 - BASICS, FILTERING, FUNCTIONS
-- =====================================================================
-- Q1 Employees hired after 2021, highest paid first
SELECT emp_name, salary, hire_date FROM employees
WHERE hire_date >= '2021-01-01' ORDER BY salary DESC;

-- Q2 Names starting with 'A' or ending with 'a'
SELECT emp_name FROM employees WHERE emp_name LIKE 'A%' OR emp_name LIKE '%a';

-- Q3 Employees with missing email (NULL handling)
SELECT emp_name, COALESCE(email, 'not provided') AS email FROM employees WHERE email IS NULL;

-- Q4 Email domain extraction + name formatting
SELECT emp_name, UPPER(emp_name) AS upper_name,
       SUBSTRING_INDEX(email, '@', -1) AS domain,
       CONCAT(LEFT(emp_name,1), '.', dept_id) AS code
FROM employees WHERE email IS NOT NULL;

-- Q5 Date functions: tenure in years/days, hire month
SELECT emp_name,
       TIMESTAMPDIFF(YEAR, hire_date, '2026-12-13') AS tenure_years,
       DATEDIFF('2026-12-13', hire_date)            AS tenure_days,
       DATE_FORMAT(hire_date, '%Y-%m')              AS hire_month,
       LAST_DAY(hire_date)                          AS month_end
FROM employees;

-- Q6 CASE: salary band
SELECT emp_name, salary,
       CASE WHEN salary >= 200000 THEN 'L3'
            WHEN salary >= 140000 THEN 'L2'
            ELSE 'L1' END AS band
FROM employees;

-- =====================================================================
-- SECTION 3 - AGGREGATION
-- =====================================================================
-- Q7 Headcount, avg & total salary per department (only depts with > 1 employee)
SELECT d.dept_name, COUNT(*) AS headcount, ROUND(AVG(e.salary),0) AS avg_salary, SUM(e.salary) AS total
FROM employees e JOIN departments d ON d.dept_id = e.dept_id
GROUP BY d.dept_name
HAVING COUNT(*) > 1
ORDER BY total DESC;

-- Q8 Subtotals + grand total
SELECT dept_id, SUM(salary) AS total FROM employees GROUP BY dept_id WITH ROLLUP;

-- Q9 Comma-separated employee list per department
SELECT dept_id, GROUP_CONCAT(emp_name ORDER BY emp_name SEPARATOR ', ') AS team
FROM employees GROUP BY dept_id;

-- Q10 Find duplicate names
SELECT emp_name, COUNT(*) AS cnt FROM employees GROUP BY emp_name HAVING COUNT(*) > 1;

-- Q11 Revenue per order (order_items aggregation)
SELECT order_id, SUM(qty * unit_price) AS order_value
FROM order_items GROUP BY order_id ORDER BY order_value DESC;

-- Q12 Pivot: monthly revenue by category (conditional aggregation)
SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS month,
       SUM(CASE WHEN p.category='Electronics' THEN oi.qty*oi.unit_price ELSE 0 END) AS electronics,
       SUM(CASE WHEN p.category='Furniture'   THEN oi.qty*oi.unit_price ELSE 0 END) AS furniture,
       SUM(CASE WHEN p.category='Stationery'  THEN oi.qty*oi.unit_price ELSE 0 END) AS stationery
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.status <> 'cancelled'
GROUP BY month ORDER BY month;

-- Q13 Count by status in one row
SELECT SUM(status='delivered') AS delivered, SUM(status='cancelled') AS cancelled,
       COUNT(*) AS total, ROUND(100*SUM(status='cancelled')/COUNT(*),1) AS cancel_pct
FROM orders;

-- =====================================================================
-- SECTION 4 - JOINS
-- =====================================================================
-- Q14 Employee with department name (INNER)
SELECT e.emp_name, d.dept_name FROM employees e INNER JOIN departments d ON e.dept_id = d.dept_id;

-- Q15 Departments with no employees (LEFT anti-join)
SELECT d.dept_name FROM departments d
LEFT JOIN employees e ON e.dept_id = d.dept_id
WHERE e.emp_id IS NULL;

-- Q16 Employee and manager names (self join)
SELECT e.emp_name AS employee, m.emp_name AS manager
FROM employees e LEFT JOIN employees m ON e.manager_id = m.emp_id;

-- Q17 Employees earning more than their manager
SELECT e.emp_name, e.salary, m.emp_name AS manager, m.salary AS manager_salary
FROM employees e JOIN employees m ON e.manager_id = m.emp_id
WHERE e.salary > m.salary;

-- Q18 Customers who never ordered (NOT EXISTS - NULL-safe)
SELECT c.name FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id);

-- Q19 FULL OUTER JOIN emulation (MySQL has none)
SELECT d.dept_name, e.emp_name FROM departments d LEFT JOIN employees e ON e.dept_id = d.dept_id
UNION
SELECT d.dept_name, e.emp_name FROM departments d RIGHT JOIN employees e ON e.dept_id = d.dept_id;

-- Q20 Products never sold
SELECT p.name FROM products p LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_id IS NULL;

-- Q21 CROSS JOIN: every customer x every category (for "zero-fill" reports)
SELECT c.name, cat.category
FROM customers c CROSS JOIN (SELECT DISTINCT category FROM products) cat;

-- Q22 Customers who bought BOTH Electronics and Furniture
SELECT o.customer_id
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id JOIN products p ON p.product_id=oi.product_id
WHERE p.category IN ('Electronics','Furniture')
GROUP BY o.customer_id
HAVING COUNT(DISTINCT p.category) = 2;

-- =====================================================================
-- SECTION 5 - SUBQUERIES & SET OPERATORS
-- =====================================================================
-- Q23 Employees earning above company average (scalar subquery)
SELECT emp_name, salary FROM employees WHERE salary > (SELECT AVG(salary) FROM employees);

-- Q24 Employees earning above THEIR department average (correlated subquery)
SELECT e.emp_name, e.dept_id, e.salary FROM employees e
WHERE e.salary > (SELECT AVG(salary) FROM employees x WHERE x.dept_id = e.dept_id);

-- Q25 Highest-paid employee per department (derived table join)
SELECT e.dept_id, e.emp_name, e.salary
FROM employees e
JOIN (SELECT dept_id, MAX(salary) AS mx FROM employees GROUP BY dept_id) t
  ON t.dept_id = e.dept_id AND t.mx = e.salary;

-- Q26 2nd highest salary - classic three ways
SELECT MAX(salary) AS second_highest FROM employees WHERE salary < (SELECT MAX(salary) FROM employees);
SELECT DISTINCT salary FROM employees ORDER BY salary DESC LIMIT 1 OFFSET 1;
SELECT salary FROM (SELECT salary, DENSE_RANK() OVER (ORDER BY salary DESC) dr FROM employees) t
WHERE dr = 2 LIMIT 1;

-- Q27 Cities with customers in both Jan and Mar signups (INTERSECT, MySQL 8.0.31+)
-- Portable version with IN:
SELECT DISTINCT city FROM customers WHERE MONTH(signup_date) = 1
  AND city IN (SELECT city FROM customers WHERE MONTH(signup_date) = 3);

-- Q28 UNION vs UNION ALL
SELECT city FROM customers WHERE city='Pune' UNION     SELECT 'Pune';  -- 1 row
SELECT city FROM customers WHERE city='Pune' UNION ALL SELECT 'Pune';  -- 3 rows

-- =====================================================================
-- SECTION 6 - CTEs (incl. RECURSIVE)
-- =====================================================================
-- Q29 Multi-step CTE: customer lifetime value & segment
WITH order_value AS (
    SELECT o.customer_id, o.order_id, SUM(oi.qty*oi.unit_price) AS val
    FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status <> 'cancelled'
    GROUP BY o.customer_id, o.order_id
), clv AS (
    SELECT customer_id, COUNT(*) AS orders, SUM(val) AS lifetime_value FROM order_value GROUP BY customer_id
)
SELECT c.name, clv.orders, clv.lifetime_value,
       CASE WHEN lifetime_value >= 60000 THEN 'Gold' WHEN lifetime_value >= 10000 THEN 'Silver' ELSE 'Bronze' END AS segment
FROM clv JOIN customers c ON c.customer_id = clv.customer_id
ORDER BY lifetime_value DESC;

-- Q30 Org chart / hierarchy with level and path (recursive CTE)
WITH RECURSIVE org AS (
    SELECT emp_id, emp_name, manager_id, 1 AS lvl, CAST(emp_name AS CHAR(200)) AS path
    FROM employees WHERE manager_id IS NULL                       -- anchor
    UNION ALL
    SELECT e.emp_id, e.emp_name, e.manager_id, o.lvl + 1, CONCAT(o.path, ' > ', e.emp_name)
    FROM employees e JOIN org o ON e.manager_id = o.emp_id         -- recursive member
)
SELECT * FROM org ORDER BY path;

-- Q31 Generate a date series and fill missing dates with 0 (recursive calendar)
WITH RECURSIVE cal AS (
    SELECT DATE('2026-03-01') AS d
    UNION ALL
    SELECT d + INTERVAL 1 DAY FROM cal WHERE d < '2026-03-09'
)
SELECT cal.d, COALESCE(s.revenue, 0) AS revenue
FROM cal LEFT JOIN daily_sales s ON s.sale_date = cal.d ORDER BY cal.d;

-- Q32 Numbers 1..10 (recursive)
WITH RECURSIVE n AS (SELECT 1 AS x UNION ALL SELECT x+1 FROM n WHERE x < 10) SELECT * FROM n;

-- =====================================================================
-- SECTION 7 - WINDOW FUNCTIONS (most asked!)
-- =====================================================================
-- Q33 ROW_NUMBER vs RANK vs DENSE_RANK side by side
SELECT emp_name, salary,
       ROW_NUMBER() OVER (ORDER BY salary DESC) AS rn,
       RANK()       OVER (ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS drnk
FROM employees;

-- Q34 Top 2 earners per department
WITH r AS (
    SELECT emp_name, dept_id, salary,
           DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS dr
    FROM employees
)
SELECT * FROM r WHERE dr <= 2;

-- Q35 Nth highest salary per department (N = 2) as a reusable pattern
SELECT dept_id, salary FROM (
  SELECT dept_id, salary, DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) dr FROM employees
) t WHERE dr = 2;

-- Q36 Running total of daily revenue (ROWS frame = strict running sum)
SELECT sale_date, revenue,
       SUM(revenue) OVER (ORDER BY sale_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM daily_sales;

-- Q37 3-day moving average
SELECT sale_date, revenue,
       ROUND(AVG(revenue) OVER (ORDER BY sale_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS ma_3
FROM daily_sales;

-- Q38 Day-over-day change & % growth (LAG)
SELECT sale_date, revenue,
       LAG(revenue) OVER (ORDER BY sale_date) AS prev_rev,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY sale_date))
             / LAG(revenue) OVER (ORDER BY sale_date), 1) AS pct_change
FROM daily_sales;

-- Q39 Month-over-month revenue growth
WITH m AS (
    SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS month, SUM(oi.qty*oi.unit_price) AS rev
    FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
    WHERE o.status <> 'cancelled' GROUP BY month
)
SELECT month, rev, LAG(rev) OVER (ORDER BY month) AS prev,
       ROUND(100*(rev - LAG(rev) OVER (ORDER BY month))/LAG(rev) OVER (ORDER BY month),1) AS mom_pct
FROM m;

-- Q40 Percent of total & percent of department
SELECT emp_name, dept_id, salary,
       ROUND(100*salary/SUM(salary) OVER (), 2)                     AS pct_company,
       ROUND(100*salary/SUM(salary) OVER (PARTITION BY dept_id), 2) AS pct_dept
FROM employees;

-- Q41 Each customer's first and latest order (FIRST_VALUE / LAST_VALUE with full frame)
SELECT DISTINCT customer_id,
       FIRST_VALUE(order_date) OVER w AS first_order,
       LAST_VALUE(order_date)  OVER w AS last_order
FROM orders
WINDOW w AS (PARTITION BY customer_id ORDER BY order_date
             ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING);

-- Q42 Days between consecutive orders per customer (LEAD)
SELECT customer_id, order_date,
       LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS next_order,
       DATEDIFF(LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date), order_date) AS gap_days
FROM orders;

-- Q43 Quartiles of salary (NTILE)
SELECT emp_name, salary, NTILE(4) OVER (ORDER BY salary) AS quartile FROM employees;

-- Q44 Median salary (works in MySQL - no MEDIAN function)
WITH s AS (
    SELECT salary, ROW_NUMBER() OVER (ORDER BY salary) AS rn, COUNT(*) OVER () AS cnt FROM employees
)
SELECT AVG(salary) AS median_salary FROM s
WHERE rn IN (FLOOR((cnt + 1) / 2), CEIL((cnt + 1) / 2));

-- Q45 Gaps & islands: longest streak of consecutive login days per user
WITH g AS (
    SELECT user_id, login_date,
           DATE_SUB(login_date, INTERVAL ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) DAY) AS grp
    FROM logins
), streaks AS (
    SELECT user_id, grp, COUNT(*) AS streak_len, MIN(login_date) AS start_d, MAX(login_date) AS end_d
    FROM g GROUP BY user_id, grp
)
SELECT user_id, MAX(streak_len) AS longest_streak FROM streaks GROUP BY user_id;

-- Q46 Users who logged in 3+ consecutive days
SELECT DISTINCT user_id FROM (
    SELECT user_id, login_date,
           LEAD(login_date, 2) OVER (PARTITION BY user_id ORDER BY login_date) AS d2
    FROM logins
) t WHERE DATEDIFF(d2, login_date) = 2;

-- Q47 Best-selling product per category (by revenue)
WITH pr AS (
    SELECT p.category, p.name, SUM(oi.qty*oi.unit_price) AS rev,
           ROW_NUMBER() OVER (PARTITION BY p.category ORDER BY SUM(oi.qty*oi.unit_price) DESC) AS rn
    FROM order_items oi JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.name
)
SELECT category, name, rev FROM pr WHERE rn = 1;

-- =====================================================================
-- SECTION 8 - ANALYTICS KPIs (Data Analyst favourites)
-- =====================================================================
-- Q48 Funnel conversion: visit -> add_to_cart -> purchase
SELECT COUNT(DISTINCT CASE WHEN event_name='visit'       THEN user_id END) AS visits,
       COUNT(DISTINCT CASE WHEN event_name='add_to_cart' THEN user_id END) AS carts,
       COUNT(DISTINCT CASE WHEN event_name='purchase'    THEN user_id END) AS purchases,
       ROUND(100*COUNT(DISTINCT CASE WHEN event_name='purchase' THEN user_id END)
                /COUNT(DISTINCT CASE WHEN event_name='visit' THEN user_id END),1) AS conversion_pct
FROM events;

-- Q49 Monthly cohort retention (cohort = month of first order)
WITH first_order AS (
    SELECT customer_id, MIN(order_date) AS first_dt FROM orders GROUP BY customer_id
), activity AS (
    SELECT o.customer_id,
           DATE_FORMAT(f.first_dt,'%Y-%m') AS cohort,
           TIMESTAMPDIFF(MONTH, DATE_FORMAT(f.first_dt,'%Y-%m-01'), DATE_FORMAT(o.order_date,'%Y-%m-01')) AS month_no
    FROM orders o JOIN first_order f ON f.customer_id = o.customer_id
)
SELECT cohort, month_no, COUNT(DISTINCT customer_id) AS active_customers
FROM activity GROUP BY cohort, month_no ORDER BY cohort, month_no;

-- Q50 New vs repeat customers per month
WITH f AS (SELECT customer_id, MIN(order_date) AS first_dt FROM orders GROUP BY customer_id)
SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS month,
       COUNT(DISTINCT CASE WHEN o.order_date = f.first_dt THEN o.customer_id END) AS new_customers,
       COUNT(DISTINCT CASE WHEN o.order_date > f.first_dt THEN o.customer_id END) AS repeat_customers
FROM orders o JOIN f ON f.customer_id = o.customer_id
GROUP BY month ORDER BY month;

-- Q51 Average order value (AOV) per city
SELECT c.city, ROUND(SUM(oi.qty*oi.unit_price)/COUNT(DISTINCT o.order_id),0) AS aov
FROM orders o JOIN customers c ON c.customer_id=o.customer_id JOIN order_items oi ON oi.order_id=o.order_id
WHERE o.status <> 'cancelled' GROUP BY c.city ORDER BY aov DESC;

-- Q52 Customers who ordered in March but not in April (churn candidates)
SELECT DISTINCT customer_id FROM orders WHERE order_date BETWEEN '2026-03-01' AND '2026-03-31'
AND customer_id NOT IN (SELECT customer_id FROM orders WHERE order_date BETWEEN '2026-04-01' AND '2026-04-30');

-- =====================================================================
-- SECTION 9 - DATA ENGINEERING PATTERNS (DML, upsert, dedup, SCD2)
-- =====================================================================
-- Q53 Delete duplicates keeping the lowest emp_id per (emp_name)   [demo on a copy]
DROP TABLE IF EXISTS emp_copy;
CREATE TABLE emp_copy AS SELECT * FROM employees;   -- regular table: MySQL can't reference a TEMPORARY table twice in one query
DELETE ec FROM emp_copy ec
JOIN (SELECT emp_id, ROW_NUMBER() OVER (PARTITION BY emp_name ORDER BY emp_id) AS rn FROM emp_copy) d
  ON d.emp_id = ec.emp_id
WHERE d.rn > 1;
SELECT COUNT(*) AS rows_after_dedup FROM emp_copy;    -- 9
DROP TABLE emp_copy;

-- Q54 Upsert (insert or update) - MySQL's MERGE
INSERT INTO products (product_id, name, category, price) VALUES (105,'Notebook','Stationery',120),
                                                                (106,'Pen','Stationery',20)
ON DUPLICATE KEY UPDATE price = VALUES(price), name = VALUES(name);
-- (MySQL 8.0.20+ preferred alias form:  ... VALUES (...) AS new ON DUPLICATE KEY UPDATE price = new.price)

-- Q55 Incremental load with a watermark (staging -> target)
CREATE TABLE stg_customer (customer_id INT PRIMARY KEY, name VARCHAR(50), city VARCHAR(50), updated_at DATETIME);
INSERT INTO stg_customer VALUES (1,'Asha','Mumbai','2026-04-01 09:00'),   -- Asha moved city
                                (7,'Gauri','Pune','2026-04-02 10:00');    -- new customer

-- Q56 SCD Type 2 dimension
CREATE TABLE dim_customer (
    customer_sk INT PRIMARY KEY AUTO_INCREMENT,      -- surrogate key
    customer_id INT NOT NULL,                        -- natural/business key
    name VARCHAR(50), city VARCHAR(50),
    start_date DATETIME NOT NULL, end_date DATETIME NULL, is_current TINYINT(1) NOT NULL DEFAULT 1,
    INDEX idx_dim_cust (customer_id, is_current)
);
INSERT INTO dim_customer (customer_id, name, city, start_date)
SELECT customer_id, name, city, signup_date FROM customers;

START TRANSACTION;
  -- 1) expire current rows whose tracked attributes changed
  UPDATE dim_customer d JOIN stg_customer s ON s.customer_id = d.customer_id AND d.is_current = 1
  SET d.end_date = s.updated_at, d.is_current = 0
  WHERE NOT (d.city <=> s.city AND d.name <=> s.name);
  -- 2) insert a new current row for changed + brand-new keys
  INSERT INTO dim_customer (customer_id, name, city, start_date)
  SELECT s.customer_id, s.name, s.city, s.updated_at
  FROM stg_customer s
  LEFT JOIN dim_customer d ON d.customer_id = s.customer_id AND d.is_current = 1
  WHERE d.customer_id IS NULL;
COMMIT;
SELECT * FROM dim_customer WHERE customer_id IN (1,7) ORDER BY customer_id, start_date;

-- Q57 Transaction with SAVEPOINT / ROLLBACK
START TRANSACTION;
  UPDATE employees SET salary = salary * 1.10 WHERE dept_id = 2;
  SAVEPOINT after_raise;
  UPDATE employees SET salary = 1 WHERE dept_id = 2;           -- oops
  ROLLBACK TO SAVEPOINT after_raise;
ROLLBACK;                                                       -- undo the whole demo

-- =====================================================================
-- SECTION 10 - VIEWS, PROCEDURES, FUNCTIONS, TRIGGERS, JSON, INDEXES
-- =====================================================================
-- Q58 View for BI tools
CREATE OR REPLACE VIEW v_order_summary AS
SELECT o.order_id, o.order_date, c.name AS customer, c.city, o.status,
       SUM(oi.qty*oi.unit_price) AS order_value
FROM orders o JOIN customers c ON c.customer_id=o.customer_id JOIN order_items oi ON oi.order_id=o.order_id
GROUP BY o.order_id, o.order_date, c.name, c.city, o.status;
SELECT * FROM v_order_summary WHERE status = 'delivered';

-- Q59 Stored procedure with IN param
DROP PROCEDURE IF EXISTS get_dept_employees;
DELIMITER //
CREATE PROCEDURE get_dept_employees(IN p_dept INT)
BEGIN
    SELECT emp_name, salary FROM employees WHERE dept_id = p_dept ORDER BY salary DESC;
END //
DELIMITER ;
CALL get_dept_employees(1);

-- Q60 Stored function
DROP FUNCTION IF EXISTS annual_bonus;
DELIMITER //
CREATE FUNCTION annual_bonus(p_salary DECIMAL(10,2)) RETURNS DECIMAL(10,2) DETERMINISTIC
BEGIN
    RETURN CASE WHEN p_salary >= 200000 THEN p_salary*0.20 ELSE p_salary*0.10 END;
END //
DELIMITER ;
SELECT emp_name, salary, annual_bonus(salary) AS bonus FROM employees;

-- Q61 Audit trigger
DROP TABLE IF EXISTS salary_audit;
CREATE TABLE salary_audit (emp_id INT, old_salary DECIMAL(10,2), new_salary DECIMAL(10,2), changed_at DATETIME);
DROP TRIGGER IF EXISTS trg_salary_audit;
CREATE TRIGGER trg_salary_audit AFTER UPDATE ON employees
FOR EACH ROW
    INSERT INTO salary_audit VALUES (OLD.emp_id, OLD.salary, NEW.salary, NOW());
UPDATE employees SET salary = salary + 1000 WHERE emp_id = 4;
SELECT * FROM salary_audit;

-- Q62 JSON column querying
DROP TABLE IF EXISTS api_raw;
CREATE TABLE api_raw (id INT PRIMARY KEY, payload JSON);
INSERT INTO api_raw VALUES (1, '{"user":{"name":"Asha","city":"Pune"},"items":[{"sku":"A1","qty":2},{"sku":"B2","qty":1}]}');
SELECT payload->>'$.user.name' AS name, JSON_EXTRACT(payload,'$.user.city') AS city_json FROM api_raw;
SELECT jt.sku, jt.qty FROM api_raw,
       JSON_TABLE(payload, '$.items[*]' COLUMNS (sku VARCHAR(10) PATH '$.sku', qty INT PATH '$.qty')) AS jt;

-- Q63 Index + EXPLAIN: sargable vs non-sargable
EXPLAIN SELECT * FROM orders WHERE customer_id = 1 AND order_date >= '2026-02-01';  -- uses idx_orders_cust_date
EXPLAIN SELECT * FROM orders WHERE YEAR(order_date) = 2026;                         -- function on column -> no index on order_date
CREATE INDEX idx_orders_date ON orders(order_date);
EXPLAIN SELECT * FROM orders WHERE order_date >= '2026-01-01' AND order_date < '2027-01-01';  -- sargable rewrite

-- Q64 Keyset pagination (fast deep paging)
SELECT order_id, order_date FROM orders WHERE order_id > 1005 ORDER BY order_id LIMIT 3;

SELECT 'ALL MYSQL PRACTICE QUERIES RAN' AS status;
