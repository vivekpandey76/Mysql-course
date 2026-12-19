# 🏢 Deloitte SQL Interview Questions

> **Company-based set: Deloitte** — ten questions for Data Analyst, Data Engineer and Software Developer roles, collected from AmbitionBox, LinkedIn, Reddit, GeeksforGeeks and candidate interview experiences. Deloitte rounds test fundamentals on messy data: NULLs, case and spaces, ties in ordering, integer division, `UNION` vs `UNION ALL`, and the gaps-and-islands pattern for consecutive rows.
> Each problem follows the same flow: **Question → Dataset → Expected Output → Solution → Explanation.**

Every problem is self-contained: run the *Dataset* block, then run the solution to reproduce the expected output. All queries target **MySQL 8.0+**. Every Expected Output block was checked by running the solution against its dataset.

---

## 📋 Contents

| # | Problem | Core Concept |
|---|---------|--------------|
| 1 | [People living in Delhi, Mumbai or Hubli](#q1--people-living-in-delhi-mumbai-or-hubli) | `LOWER(TRIM())` + `IN`, NULL in `IN` |
| 2 | [5 most recent records using timestamps](#q2--5-most-recent-records-using-timestamps) | `ORDER BY … DESC LIMIT`, tie-breaker, NULL sort order |
| 3 | [Employees earning more than their location average](#q3--employees-earning-more-than-their-location-average) | `AVG() OVER (PARTITION BY)`, NULL in `AVG` |
| 4 | [UNION vs UNION ALL](#q4--union-vs-union-all) | Set operators, NULL de-duplication |
| 5 | [Riders with a trip every day for the last 10 days](#q5--riders-with-a-trip-every-day-for-the-last-10-days) | `COUNT(DISTINCT date)` + date window |
| 6 | [Percentage of successful payments per driver](#q6--percentage-of-successful-payments-per-driver) | Conditional `SUM(CASE …)`, integer division |
| 7 | [Time to next order: first order with an offer vs without](#q7--time-to-next-order-first-order-with-an-offer-vs-without) | `ROW_NUMBER()` + `LEAD()`, `DATEDIFF` |
| 8 | [Numbers that appear at least three times consecutively](#q8--numbers-that-appear-at-least-three-times-consecutively) | `LAG()` or self-join on `id + 1` |
| 9 | [Length of the longest sequence of consecutive numbers](#q9--length-of-the-longest-sequence-of-consecutive-numbers) | Gaps and islands: `num - ROW_NUMBER()` |
| 10 | [Start and end dates of consecutive runs of the same event](#q10--start-and-end-dates-of-consecutive-runs-of-the-same-event) | Gaps and islands: difference of two `ROW_NUMBER()`s |

---

## Q1 — People Living in Delhi, Mumbai or Hubli

**Question:** Return every person whose city is Delhi, Mumbai or Hubli. The `city` column is messy: mixed case (`'delhi'`, `'MUMBAI'`), leading and trailing spaces (`'  HUBLI'`, `'Mumbai  '`), `NULL`s and empty strings.

1. Match the city regardless of case and surrounding spaces.
2. Do **not** match cities that only contain the name (`'New Delhi'`, `'Navi Mumbai'`).
3. `NULL` and empty cities must not appear.
4. Return the city as stored. Order by `person_id`.

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS people;
CREATE TABLE people (
    person_id   INT PRIMARY KEY,
    person_name VARCHAR(50),
    city        VARCHAR(50)
);

INSERT INTO people (person_id, person_name, city) VALUES
(1,  'Aarav',  'Delhi'),
(2,  'Diya',   'delhi'),
(3,  'Ishaan', 'Mumbai  '),
(4,  'Kavya',  NULL),
(5,  'Rohan',  '  HUBLI'),
(6,  'Ananya', 'Pune'),
(7,  'Vivaan', 'New Delhi'),
(8,  'Meera',  'MUMBAI'),
(9,  'Kabir',  ''),
(10, 'Sara',   'Hubli'),
(11, 'Arjun',  'Navi Mumbai'),
(12, 'Tara',   ' delhi ');
```

### ✅ Expected Output

Quotes are added only to show the spaces.

| person_id | person_name | city |
|---|---|---|
| 1 | Aarav | 'Delhi' |
| 2 | Diya | 'delhi' |
| 3 | Ishaan | 'Mumbai  ' |
| 5 | Rohan | '  HUBLI' |
| 8 | Meera | 'MUMBAI' |
| 10 | Sara | 'Hubli' |
| 12 | Tara | ' delhi ' |

### 💡 Solution

```sql
SELECT person_id,
       person_name,
       city
FROM people
WHERE LOWER(TRIM(city)) IN ('delhi', 'mumbai', 'hubli')
ORDER BY person_id;
```

### 🧠 Explanation

- **`TRIM` handles the spaces, `LOWER` handles the case.** The cleaned value is used only for matching; `SELECT` still returns `city` as stored.
- **`IN` is an exact match**, so `'new delhi'` and `'navi mumbai'` are not picked up. `LIKE '%delhi%'` would wrongly return them.
- **NULLs drop out on their own.** `TRIM(NULL)` is `NULL`, and `NULL IN (…)` is `NULL`, not true, so the row is filtered out. An extra `city IS NOT NULL` is harmless but not needed. The empty string `''` matches nothing in the list either.
- **MySQL gotcha:** the default collation (`utf8mb4_0900_ai_ci`) is already case-insensitive, so `city IN ('delhi', 'mumbai', 'hubli')` without any functions returns 4 rows (verified). It misses `'Mumbai  '`, `'  HUBLI'` and `' delhi '` because that collation does not ignore spaces. Keep `LOWER` anyway: the query then works the same on a case-sensitive collation or another database.
- **Performance follow-up:** wrapping `city` in functions prevents index use. In production, clean the data once on write (or add a generated column `LOWER(TRIM(city))` with an index) instead of cleaning on every read.

---

## Q2 — 5 Most Recent Records Using Timestamps

**Question:** Return the 5 most recent records from `activity_log`.

1. Rows with a `NULL` `created_at` must never appear.
2. Several rows share the same timestamp. Break ties with `log_id DESC` so the result is the same every time you run it.

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS activity_log;
CREATE TABLE activity_log (
    log_id     INT PRIMARY KEY,
    user_id    INT,
    action     VARCHAR(20),
    created_at DATETIME
);

INSERT INTO activity_log (log_id, user_id, action, created_at) VALUES
(1,  101, 'login',    '2024-06-01 09:00:00'),
(2,  102, 'purchase', '2024-06-01 10:15:00'),
(3,  103, 'logout',   '2024-06-02 08:30:00'),
(4,  101, 'purchase', '2024-06-02 08:30:00'),
(5,  104, 'login',    NULL),
(6,  105, 'login',    '2024-06-03 12:00:00'),
(7,  102, 'logout',   '2024-06-03 12:00:00'),
(8,  103, 'login',    '2024-06-03 12:00:00'),
(9,  104, 'purchase', '2024-06-02 18:45:00'),
(10, 105, 'logout',   '2024-06-01 23:59:59'),
(11, 106, 'login',    NULL);
```

### ✅ Expected Output

| log_id | user_id | action | created_at |
|---|---|---|---|
| 8 | 103 | login | 2024-06-03 12:00:00 |
| 7 | 102 | logout | 2024-06-03 12:00:00 |
| 6 | 105 | login | 2024-06-03 12:00:00 |
| 9 | 104 | purchase | 2024-06-02 18:45:00 |
| 4 | 101 | purchase | 2024-06-02 08:30:00 |

### 💡 Solution

**Method 1: `ORDER BY … LIMIT`**

```sql
SELECT log_id, user_id, action, created_at
FROM activity_log
WHERE created_at IS NOT NULL
ORDER BY created_at DESC, log_id DESC
LIMIT 5;
```

**Method 2: `ROW_NUMBER()`**

```sql
WITH ranked_log AS (
    SELECT log_id, user_id, action, created_at,
           ROW_NUMBER() OVER (ORDER BY created_at DESC, log_id DESC) AS rn
    FROM activity_log
    WHERE created_at IS NOT NULL
)
SELECT log_id, user_id, action, created_at
FROM ranked_log
WHERE rn <= 5
ORDER BY rn;
```

### 🧠 Explanation

- **Why the tie-breaker matters:** logs 6, 7 and 8 share `2024-06-03 12:00:00`, and logs 3 and 4 share `2024-06-02 08:30:00`. Without `log_id DESC`, the database may return the tied rows in any order, and the 5th row could be log 3 on one run and log 4 on the next.
- **Why `WHERE created_at IS NOT NULL` is still needed:** MySQL sorts `NULL` as the smallest value, so in `DESC` order the NULL rows land at the bottom and happen not to appear here. That is luck, not logic: with fewer than 5 dated rows, or in PostgreSQL/Oracle where `NULL`s sort **first** in `DESC`, they would show up. The filter makes the intent explicit.
- **Method 2** is the form to use when the follow-up is "latest 5 **per user**": add `PARTITION BY user_id` to the window.
- **"Last 5 records" without a timestamp:** a table has no built-in order. "Last" only means something with a column to order by, such as an auto-increment ID or a timestamp.

---

## Q3 — Employees Earning More Than Their Location Average

**Question:** Find employees whose salary is greater than the average salary of employees in their own location.

1. Strictly greater than: an employee equal to the average is excluded.
2. A `NULL` salary is ignored when calculating the average.
3. Show the location average rounded to 2 decimals.
4. Order by `location`, `emp_id`.

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS employees;
CREATE TABLE employees (
    emp_id   INT PRIMARY KEY,
    emp_name VARCHAR(50),
    location VARCHAR(50),
    salary   INT
);

INSERT INTO employees (emp_id, emp_name, location, salary) VALUES
(1,  'Amit',   'Bangalore', 60000),
(2,  'Riya',   'Bangalore', 80000),
(3,  'Karan',  'Bangalore', 100000),
(4,  'Neha',   'Delhi',     50000),
(5,  'Rahul',  'Delhi',     70000),
(6,  'Sneha',  'Delhi',     45000),
(7,  'Vikas',  'Delhi',     55000),
(8,  'Pooja',  'Mumbai',    90000),
(9,  'Manoj',  'Pune',      40000),
(10, 'Anjali', 'Pune',      65000),
(11, 'Deepak', 'Hyderabad', 72000),
(12, 'Kavya',  'Hyderabad', NULL);
```

### ✅ Expected Output

| emp_id | emp_name | location | salary | location_avg_salary |
|---|---|---|---|---|
| 3 | Karan | Bangalore | 100000 | 80000.00 |
| 5 | Rahul | Delhi | 70000 | 55000.00 |
| 10 | Anjali | Pune | 65000 | 52500.00 |

### 💡 Solution

**Method 1: Window function**

```sql
WITH location_avg AS (
    SELECT emp_id, emp_name, location, salary,
           AVG(salary) OVER (PARTITION BY location) AS avg_salary
    FROM employees
)
SELECT emp_id, emp_name, location, salary,
       ROUND(avg_salary, 2) AS location_avg_salary
FROM location_avg
WHERE salary > avg_salary
ORDER BY location, emp_id;
```

**Method 2: Join to a grouped subquery**

```sql
SELECT e.emp_id, e.emp_name, e.location, e.salary,
       ROUND(a.avg_salary, 2) AS location_avg_salary
FROM employees e
JOIN (
    SELECT location, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY location
) a
  ON e.location = a.location
WHERE e.salary > a.avg_salary
ORDER BY e.location, e.emp_id;
```

### 🧠 Explanation

- **Why not `WHERE salary > AVG(salary)`:** aggregates are not allowed in `WHERE`. You need the average per location next to each row first, which is what the window (or the joined subquery) gives you.
- **`AVG` already ignores `NULL`.** Hyderabad's average is 72000 (Deepak only), not 36000. Filtering `salary IS NOT NULL` before averaging gives the same result; it is not needed. If the interviewer wants `NULL` counted as 0, use `AVG(COALESCE(salary, 0))`.
- **Strictly greater:** Deepak equals his location average (72000), and Pooja is alone in Mumbai, so she equals her own average. Both are excluded by `>`.
- **Compare against the unrounded average** and round only for display. Rounding first can flip the result for salaries very close to the average.

---

## Q4 — UNION vs UNION ALL

**Question:** Combine customer names from `online_customers` and `store_customers`, first with `UNION`, then with `UNION ALL`. Explain the difference in row counts, how `NULL` is treated, and which is faster on large tables. `'Riya'` appears twice in `online_customers`, so duplicates exist inside a single table too, and both tables have one `NULL` name. Order both results by `customer_name`.

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS online_customers;
CREATE TABLE online_customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50)
);

DROP TABLE IF EXISTS store_customers;
CREATE TABLE store_customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50)
);

INSERT INTO online_customers (customer_id, customer_name) VALUES
(1, 'Amit'),
(2, 'Riya'),
(3, 'Karan'),
(4, 'Riya'),
(5, NULL);

INSERT INTO store_customers (customer_id, customer_name) VALUES
(1, 'Karan'),
(2, 'Neha'),
(3, 'Amit'),
(4, NULL);
```

### ✅ Expected Output

**`UNION` (5 rows):**

| customer_name |
|---|
| NULL |
| Amit |
| Karan |
| Neha |
| Riya |

**`UNION ALL` (9 rows):**

| customer_name |
|---|
| NULL |
| NULL |
| Amit |
| Amit |
| Karan |
| Karan |
| Neha |
| Riya |
| Riya |

### 💡 Solution

```sql
-- UNION: duplicates removed
SELECT customer_name FROM online_customers
UNION
SELECT customer_name FROM store_customers
ORDER BY customer_name;

-- UNION ALL: every row kept
SELECT customer_name FROM online_customers
UNION ALL
SELECT customer_name FROM store_customers
ORDER BY customer_name;
```

### 🧠 Explanation

- **Row counts:** `UNION ALL` simply stacks 5 + 4 = 9 rows. `UNION` removes every duplicate in the combined result, including the two `'Riya'` rows that come from the **same** table, leaving 5 distinct names.
- **NULL handling:** in a `WHERE` clause `NULL = NULL` is not true, but for `UNION`, `DISTINCT` and `GROUP BY` two `NULL`s count as the same value. That is why `UNION` keeps exactly one `NULL` row.
- **Speed:** `UNION ALL` is faster. `UNION` has to de-duplicate the whole result (a temporary table or sort), which is costly on large tables. Use `UNION ALL` whenever duplicates are impossible or wanted, and `UNION` only when you need distinct rows.
- **`ORDER BY` applies to the whole result**, not to the last `SELECT`. MySQL sorts `NULL` first in ascending order.
- Both `SELECT`s must return the same number of columns with compatible types; column names come from the first `SELECT`.

---

## Q5 — Riders With a Trip Every Day for the Last 10 Days

**Question:** Identify riders who have taken at least one trip **every day** for the last 10 days.

1. Assume today is `2024-03-10`, so the window is `2024-03-01` to `2024-03-10` (both included). Use this fixed date instead of `CURRENT_DATE` so the result does not change with the day you run it.
2. Several trips on the same day count as one day.
3. Trips outside the window do not count.

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS trips;
CREATE TABLE trips (
    trip_id   INT PRIMARY KEY,
    rider_id  INT,
    trip_date DATE
);

INSERT INTO trips (trip_id, rider_id, trip_date) VALUES
-- rider 101: every day 01-10 Mar, two trips on 05 Mar
(1, 101, '2024-03-01'), (2, 101, '2024-03-02'), (3, 101, '2024-03-03'),
(4, 101, '2024-03-04'), (5, 101, '2024-03-05'), (6, 101, '2024-03-05'),
(7, 101, '2024-03-06'), (8, 101, '2024-03-07'), (9, 101, '2024-03-08'),
(10, 101, '2024-03-09'), (11, 101, '2024-03-10'),
-- rider 102: misses 07 Mar
(12, 102, '2024-03-01'), (13, 102, '2024-03-02'), (14, 102, '2024-03-03'),
(15, 102, '2024-03-04'), (16, 102, '2024-03-05'), (17, 102, '2024-03-06'),
(18, 102, '2024-03-08'), (19, 102, '2024-03-09'), (20, 102, '2024-03-10'),
-- rider 103: every day 01-10 Mar, plus an older trip
(21, 103, '2024-02-28'), (22, 103, '2024-03-01'), (23, 103, '2024-03-02'),
(24, 103, '2024-03-03'), (25, 103, '2024-03-04'), (26, 103, '2024-03-05'),
(27, 103, '2024-03-06'), (28, 103, '2024-03-07'), (29, 103, '2024-03-08'),
(30, 103, '2024-03-09'), (31, 103, '2024-03-10'),
-- rider 104: 10 trips on 10 different days, but misses 01 Mar (29 Feb is outside the window)
(32, 104, '2024-02-29'), (33, 104, '2024-03-02'), (34, 104, '2024-03-03'),
(35, 104, '2024-03-04'), (36, 104, '2024-03-05'), (37, 104, '2024-03-06'),
(38, 104, '2024-03-07'), (39, 104, '2024-03-08'), (40, 104, '2024-03-09'),
(41, 104, '2024-03-10'),
-- rider 105: 10 trips, but several on the same day
(42, 105, '2024-03-01'), (43, 105, '2024-03-01'), (44, 105, '2024-03-02'),
(45, 105, '2024-03-02'), (46, 105, '2024-03-03'), (47, 105, '2024-03-04'),
(48, 105, '2024-03-05'), (49, 105, '2024-03-06'), (50, 105, '2024-03-08'),
(51, 105, '2024-03-10');
```

### ✅ Expected Output

| rider_id |
|---|
| 101 |
| 103 |

### 💡 Solution

```sql
SELECT rider_id
FROM trips
WHERE trip_date BETWEEN DATE_SUB('2024-03-10', INTERVAL 9 DAY) AND '2024-03-10'
GROUP BY rider_id
HAVING COUNT(DISTINCT trip_date) = 10
ORDER BY rider_id;
```

### 🧠 Explanation

- **Filter the window first, then count distinct days.** Inside a 10-day window, 10 distinct dates can only mean every day is covered.
- **`INTERVAL 9 DAY`, not 10:** the window includes both ends, so 10 days back from 10 Mar is 01 Mar. `INTERVAL 10 DAY` would start on 29 Feb and give an 11-day window.
- **The traps in the data:**
  - Rider 105 has 10 trips but only 7 distinct days. `COUNT(*)` would wrongly include them; `COUNT(DISTINCT trip_date)` does not.
  - Rider 104 has 10 distinct days, but one is 29 Feb. Without the `WHERE` window they would pass.
  - Rider 103's older trip on 28 Feb is filtered out by the window, so it does not inflate the count.
- **If `trip_date` were a `DATETIME`**, count `DISTINCT DATE(trip_date)` and filter with `trip_date >= '2024-03-01' AND trip_date < '2024-03-11'`. `BETWEEN … AND '2024-03-10'` would stop at midnight and miss trips later on 10 Mar.
- In production, replace the fixed date with `CURRENT_DATE`.

---

## Q6 — Percentage of Successful Payments per Driver

**Question:** Calculate the percentage of successful payments for each driver. A payment is successful if its status is `'Completed'`.

1. Every payment counts in the total, including `'Pending'`, `'Failed'` and `NULL` status.
2. Drivers with no successful payments must show `0.00`, not be dropped.
3. Round the percentage to 2 decimals. Watch out for integer division.
4. Order by `driver_id`.

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS payments;
CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    driver_id  INT,
    amount     DECIMAL(10,2),
    status     VARCHAR(20)
);

INSERT INTO payments (payment_id, driver_id, amount, status) VALUES
(1,  1, 250.00, 'Completed'),
(2,  1, 180.00, 'Completed'),
(3,  1, 320.00, 'Failed'),
(4,  1, 150.00, 'Completed'),
(5,  2, 200.00, 'Failed'),
(6,  2, 410.00, 'Pending'),
(7,  2, 175.00, 'Failed'),
(8,  3, 300.00, 'Completed'),
(9,  3, 220.00, 'Completed'),
(10, 4, 140.00, 'Completed'),
(11, 4, 260.00, 'Failed'),
(12, 4, 190.00, 'Pending'),
(13, 4, 230.00, NULL),
(14, 4, 310.00, 'Completed'),
(15, 4, 120.00, 'Failed');
```

### ✅ Expected Output

| driver_id | total_payments | completed_payments | success_percentage |
|---|---|---|---|
| 1 | 4 | 3 | 75.00 |
| 2 | 3 | 0 | 0.00 |
| 3 | 2 | 2 | 100.00 |
| 4 | 6 | 2 | 33.33 |

### 💡 Solution

```sql
SELECT driver_id,
       COUNT(*) AS total_payments,
       SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed_payments,
       ROUND(100.0 * SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) / COUNT(*), 2)
           AS success_percentage
FROM payments
GROUP BY driver_id
ORDER BY driver_id;
```

### 🧠 Explanation

- **`COUNT(*)`, not `COUNT(status)`:** `COUNT(status)` skips the `NULL` status, so driver 4 would show 5 payments and 40.00% instead of 6 and 33.33%.
- **Don't filter in `WHERE`:** `WHERE status = 'Completed'` removes driver 2 entirely and makes every remaining driver 100%. The condition belongs inside the `CASE`, so all rows stay in the group.
- **`ELSE 0` keeps driver 2 at 0.** For the `NULL` status, `status = 'Completed'` is `NULL`, which `CASE` treats as not true, so it falls to `ELSE 0`.
- **Integer division:** MySQL's `/` always returns a decimal, so `3 / 4` is `0.7500` there. In SQL Server and PostgreSQL, `3 / 4` between integers is `0`. Multiplying by `100.0` first makes the query correct everywhere.
- **MySQL shortcut:** `SUM(status = 'Completed')` works because a comparison returns 1 or 0. It is shorter but MySQL-only.

---

## Q7 — Time to Next Order: First Order With an Offer vs Without

**Question:** Compare how long clients take to place their next order, depending on whether their **first** order used an offer (`has_offer = 1`) or not (`has_offer = 0`).

1. Only each client's **first** order decides the group (With Offer / Without Offer).
2. Time = days between the first order and the second order.
3. Clients with only one order have no next order and are excluded.
4. Show the number of clients and the average days, rounded to 2 decimals.

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    order_id   INT PRIMARY KEY,
    client_id  INT,
    order_date DATE,
    has_offer  INT          -- 1 = order used an offer, 0 = no offer
);

INSERT INTO orders (order_id, client_id, order_date, has_offer) VALUES
(1,  1, '2024-01-01', 1),
(2,  1, '2024-01-05', 0),
(3,  2, '2024-01-02', 1),
(4,  2, '2024-01-12', 1),
(5,  2, '2024-01-20', 0),
(6,  3, '2024-01-03', 0),
(7,  3, '2024-01-18', 1),
(8,  4, '2024-01-05', 0),
(9,  4, '2024-01-25', 0),
(10, 5, '2024-01-07', 1),
(11, 6, '2024-01-10', 0),
(12, 6, '2024-01-11', 1),
(13, 7, '2024-01-08', 1),
(14, 7, '2024-01-14', 0);
```

### ✅ Expected Output

| first_order_type | clients | avg_days_to_next_order |
|---|---|---|
| With Offer | 3 | 6.67 |
| Without Offer | 3 | 12.00 |

### 💡 Solution

```sql
WITH ranked_orders AS (
    SELECT client_id, order_date, has_offer,
           ROW_NUMBER() OVER (PARTITION BY client_id ORDER BY order_date, order_id) AS rn,
           LEAD(order_date) OVER (PARTITION BY client_id ORDER BY order_date, order_id) AS next_order_date
    FROM orders
)
SELECT CASE WHEN has_offer = 1 THEN 'With Offer' ELSE 'Without Offer' END AS first_order_type,
       COUNT(*) AS clients,
       ROUND(AVG(DATEDIFF(next_order_date, order_date)), 2) AS avg_days_to_next_order
FROM ranked_orders
WHERE rn = 1
  AND next_order_date IS NOT NULL
GROUP BY first_order_type
ORDER BY first_order_type;
```

### 🧠 Explanation

- **One pass, two windows:** `ROW_NUMBER()` marks each client's first order (`rn = 1`), and `LEAD()` puts the second order's date on that same row. No self-join needed.
- **Only the first order decides the group.** Client 2's second order also used an offer and client 3's second one did, but only `has_offer` on `rn = 1` is used.
- **Working it out:** With Offer = clients 1 (4 days), 2 (10) and 7 (6), average 6.67. Without Offer = clients 3 (15), 4 (20) and 6 (1), average 12.00. Client 5 has one order, so `next_order_date` is `NULL` and the row is excluded.
- **`DATEDIFF(later, earlier)`** in MySQL returns days; the argument order matters, or the result turns negative.
- **`order_id` as a tie-breaker** keeps the result stable if a client places two orders on the same day.

---

## Q8 — Numbers That Appear At Least Three Times Consecutively

**Question:** Find all numbers that appear at least three times **consecutively** in the log. `id` is sequential with no gaps.

1. Consecutive means back-to-back ids, not just three times overall. (3 appears four times in total but never three times in a row.)
2. A number with a run longer than 3 (like 2) appears only once.
3. Order by the number.

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS logs;
CREATE TABLE logs (
    id  INT PRIMARY KEY,
    num INT
);

INSERT INTO logs (id, num) VALUES
(1, 1), (2, 1), (3, 1), (4, 2), (5, 1), (6, 2), (7, 2), (8, 2), (9, 2),
(10, 3), (11, 3), (12, 1), (13, 3), (14, 3), (15, 4), (16, 4), (17, 4);
```

### ✅ Expected Output

| consecutive_nums |
|---|
| 1 |
| 2 |
| 4 |

### 💡 Solution

**Method 1: `LAG()`**

```sql
WITH log_window AS (
    SELECT id, num,
           LAG(num, 1) OVER (ORDER BY id) AS prev_1,
           LAG(num, 2) OVER (ORDER BY id) AS prev_2
    FROM logs
)
SELECT DISTINCT num AS consecutive_nums
FROM log_window
WHERE num = prev_1
  AND num = prev_2
ORDER BY num;
```

**Method 2: Self-join**

```sql
SELECT DISTINCT l1.num AS consecutive_nums
FROM logs l1
JOIN logs l2 ON l2.id = l1.id + 1 AND l2.num = l1.num
JOIN logs l3 ON l3.id = l1.id + 2 AND l3.num = l1.num
ORDER BY l1.num;
```

### 🧠 Explanation

- **`LAG(num, 2)`** looks two rows back, so each row can be compared with the two before it. A row where all three match ends a run of at least three.
- **`DISTINCT` is required:** 2 runs from id 6 to 9, so both id 8 and id 9 pass the check. Without `DISTINCT`, 2 appears twice.
- **The first two rows** have `NULL` for `prev_2`, and `NULL` comparisons are not true, so they are skipped safely.
- **Method 2** only works because `id` has no gaps. If ids can skip, use Method 1 (it orders by `id` and ignores the actual values), or first number the rows with `ROW_NUMBER()`.
- **For "at least N" times**, generalise with gaps and islands (see Q9 and Q10): group the runs and keep those with `COUNT(*) >= N`.

---

## Q9 — Length of the Longest Sequence of Consecutive Numbers

**Question:** Find the length of the longest sequence of consecutive numbers in the table.

1. The table is not sorted.
2. Duplicates exist (2 appears twice) and must not break or lengthen a sequence.

Sequences in the data: 1-4 (length 4), 100-104 (length 5), 50-51 (length 2), 10 and 200 (length 1).

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS numbers;
CREATE TABLE numbers (
    num INT
);

INSERT INTO numbers (num) VALUES
(100), (4), (200), (1), (3), (2), (2), (101),
(102), (103), (104), (10), (50), (51);
```

### ✅ Expected Output

| longest_streak |
|---|
| 5 |

### 💡 Solution

```sql
WITH distinct_nums AS (
    SELECT DISTINCT num
    FROM numbers
),
islands AS (
    SELECT num,
           num - ROW_NUMBER() OVER (ORDER BY num) AS grp
    FROM distinct_nums
),
streaks AS (
    SELECT grp, COUNT(*) AS streak_length
    FROM islands
    GROUP BY grp
)
SELECT MAX(streak_length) AS longest_streak
FROM streaks;
```

### 🧠 Explanation

- **The gaps-and-islands trick:** in a run of consecutive numbers, both `num` and its row number go up by 1 each step, so `num - ROW_NUMBER()` stays constant. Every run gets its own constant (`grp`), and a gap changes it.

  | num | row_number | grp |
  |---|---|---|
  | 1 | 1 | 0 |
  | 2 | 2 | 0 |
  | 3 | 3 | 0 |
  | 4 | 4 | 0 |
  | 10 | 5 | 5 |
  | 50 | 6 | 44 |
  | 51 | 7 | 44 |
  | 100 | 8 | 92 |
  | … | … | … |

- **`DISTINCT` first:** with the duplicate 2 kept, row numbers would advance twice for the same value, splitting 1-4 into two groups. `DENSE_RANK()` instead of `ROW_NUMBER()` also handles duplicates, but then count `DISTINCT num` per group.
- **"Not sorted" doesn't matter:** `ORDER BY num` inside the window sorts the values; the physical order of rows in the table never does.
- `ORDER BY streak_length DESC LIMIT 1` gives the same answer as `MAX()`. To return the start and end of the longest run too, select `MIN(num)` and `MAX(num)` per `grp`.

---

## Q10 — Start and End Dates of Consecutive Runs of the Same Event

**Question:** The table has one row per day, inserted out of order. Group consecutive days with the same `event_type` into one run and return its start date, end date and number of days.

1. A new run starts whenever `event_type` changes from the previous day.
2. The same `event_type` can appear in several separate runs.
3. Order by `start_date`.

### 🗄️ Dataset

```sql
DROP TABLE IF EXISTS system_events;
CREATE TABLE system_events (
    event_date DATE PRIMARY KEY,
    event_type VARCHAR(20)
);

INSERT INTO system_events (event_date, event_type) VALUES
('2024-01-04', 'fail'),
('2024-01-01', 'success'),
('2024-01-02', 'success'),
('2024-01-03', 'fail'),
('2024-01-05', 'fail'),
('2024-01-06', 'success'),
('2024-01-07', 'success'),
('2024-01-08', 'success'),
('2024-01-09', 'fail'),
('2024-01-10', 'success');
```

### ✅ Expected Output

| event_type | start_date | end_date | total_days |
|---|---|---|---|
| success | 2024-01-01 | 2024-01-02 | 2 |
| fail | 2024-01-03 | 2024-01-05 | 3 |
| success | 2024-01-06 | 2024-01-08 | 3 |
| fail | 2024-01-09 | 2024-01-09 | 1 |
| success | 2024-01-10 | 2024-01-10 | 1 |

### 💡 Solution

**Method 1: Difference of two `ROW_NUMBER()`s**

```sql
WITH numbered AS (
    SELECT event_date, event_type,
           ROW_NUMBER() OVER (ORDER BY event_date)
         - ROW_NUMBER() OVER (PARTITION BY event_type ORDER BY event_date) AS grp
    FROM system_events
)
SELECT event_type,
       MIN(event_date) AS start_date,
       MAX(event_date) AS end_date,
       COUNT(*)        AS total_days
FROM numbered
GROUP BY event_type, grp
ORDER BY start_date;
```

**Method 2: Flag each change, then running total**

```sql
WITH flagged AS (
    SELECT event_date, event_type,
           CASE WHEN event_type = LAG(event_type) OVER (ORDER BY event_date)
                THEN 0 ELSE 1 END AS is_new_run
    FROM system_events
),
runs AS (
    SELECT event_date, event_type,
           SUM(is_new_run) OVER (ORDER BY event_date) AS run_id
    FROM flagged
)
SELECT event_type,
       MIN(event_date) AS start_date,
       MAX(event_date) AS end_date,
       COUNT(*)        AS total_days
FROM runs
GROUP BY run_id, event_type
ORDER BY start_date;
```

### 🧠 Explanation

- **Method 1:** the overall row number counts every day; the per-type row number counts only days of that type. While a type keeps repeating, both rise together and the difference stays fixed. When another type interrupts, the overall number jumps ahead and the difference changes, starting a new group.
- **Always `GROUP BY event_type, grp`:** a `success` run and a `fail` run can end up with the same `grp` value. Grouping by `grp` alone would merge them.
- **Method 2** says the rule out loud: mark 1 whenever the type differs from the previous day (the first row's `LAG` is `NULL`, so it is also 1), and a running `SUM` of those flags numbers the runs. It is often the easier one to explain in an interview.
- **Date variant:** because there is exactly one row per day, `DATE_SUB(event_date, INTERVAL ROW_NUMBER() OVER (PARTITION BY event_type ORDER BY event_date) DAY)` also works as the group key. The difference shows when a day is missing: the date version ends the run at the gap, while both methods above follow row order and join across it. Ask which one the interviewer wants.
- **Inserted out of order doesn't matter:** every window orders by `event_date`, never by insert order.

---

<div align="center">

**If this helped you, please ⭐ the repo and [subscribe on YouTube](https://www.youtube.com/watch?v=DwFu-cqVm7E). It genuinely helps! 🙌**

</div>
