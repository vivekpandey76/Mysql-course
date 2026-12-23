# 🧠 100 SQL Interview Problems: SQL Server Solutions

> **The same 100 problems and dataset as the [MySQL version](MySQL_Solutions.md), with one clean solution per question written for SQL Server.**

All queries target **SQL Server 2019+** (T-SQL). The solutions were translated from the MySQL file, which was tested on MySQL 9.6, and reviewed line by line, with the same logic as the PostgreSQL versions that pass on this dataset. **They have not been executed on SQL Server yet.** If a query errors or a result differs, please open an issue.

For the full walkthrough (my first attempts, the review of each one and why the optimised version is better), read the [MySQL file](MySQL_Solutions.md). This file keeps the question, the expected output, the approach and the final answer.

## 🚀 How to use this set

1. Create a database and load the data: `CREATE DATABASE sql100; GO USE sql100; GO` then run [`SQL_Server.sql`](SQL_Server.sql) in SSMS, Azure Data Studio or `sqlcmd`.
2. Read a question and its Expected Output, and try it yourself first.
3. Compare with the solution. The **Change from MySQL** line under each answer shows what is different in this database.

### 📏 Ground rules (apply to every question)

- **Today = 2024-12-31.** Use this date for every "last N days/months" question, never `GETDATE()`.
- **Revenue / sales / spending** = `SUM(orders.amount)` over all orders, whatever the status, unless the question names a status. **Product revenue** = `SUM(order_items.quantity * order_items.unit_price)`. Both totals match (886,600).
- **"Each department"** = the 8 rows in `departments`. The 2 employees with `dept_id = NULL` are excluded unless the question asks about them.
- Number formatting depends on the database (60000 vs 60000.00). Compare values, not formatting. Averages and percentages: 2 decimals.
- Row order is shown for easy comparison; any `ORDER BY` giving the same rows is fine.

### 🗃️ Dataset at a glance

| Table | Rows | Traps built in |
|---|---|---|
| `departments` | 8 | 2 departments with no employees |
| `employees` | 30 | 2 employees with no department, salary ties, shared hire dates |
| `customers` | 20 | 3 customers who never ordered |
| `products` | 14 | 2 products never ordered |
| `orders` | 80 | Jan 2023 to Dec 2024, gaps in `order_id`, two orders by one customer on the same day |
| `order_items` | 87 | Same product bought twice in a month |
| `users` | 10 | Duplicate emails |
| `product_stock` | 38 | Daily in-stock flags for Dec 2024 |

### 🔄 MySQL to SQL Server cheat sheet

| MySQL | SQL Server |
|---|---|
| `LIMIT 5` | `SELECT TOP (5) ...` or `OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY` |
| `LIMIT 1 OFFSET 1` | `ORDER BY ... OFFSET 1 ROWS FETCH NEXT 1 ROWS ONLY` |
| `DATE_FORMAT(d, '%Y-%m')` | `FORMAT(d, 'yyyy-MM')` or `CONVERT(CHAR(7), d, 23)` |
| `DATEDIFF(a, b)` | `DATEDIFF(DAY, b, a)` (argument order flips) |
| `DATE_SUB(d, INTERVAL 30 DAY)` | `DATEADD(DAY, -30, d)` |
| `IFNULL(x, 0)` | `ISNULL(x, 0)` or `COALESCE(x, 0)` |
| `GROUP_CONCAT(x)` | `STRING_AGG(x, ',')` |
| `5 / 2` = 2.5000 | `5 / 2` = 2 (integer division): use `100.0 *` or `CAST(... AS DECIMAL)` |
| `WITH RECURSIVE` | `WITH` (no keyword); add `OPTION (MAXRECURSION n)` past 100 levels |
| `SUM(a > b)` | `SUM(CASE WHEN a > b THEN 1 ELSE 0 END)` |
| `GROUP BY alias` | Repeat the expression; aliases are not allowed in `GROUP BY` |

---

## 📋 Contents

| # | Question | Pattern |
|---|---|---|
| 1 | [Find the second-highest salary from the Employees table.](#q1) | Nth highest, `LIMIT/OFFSET`, `DENSE_RANK` |
| 2 | [Find customers who have never placed an order.](#q2) | Anti-join: `LEFT JOIN ... IS NULL`, `NOT EXISTS` |
| 3 | [Find the top 3 highest-paid employees in each department.](#q3) | Top-N per group, `DENSE_RANK()` |
| 4 | [Find duplicate email addresses in the Users table.](#q4) | `GROUP BY` + `HAVING COUNT(*) > 1` |
| 5 | [Calculate monthly sales and the running total of sales across months.](#q5) | Aggregate then window: running total |
| 6 | [Find employees who earn more than their managers.](#q6) | Self-join (employee to manager) |
| 7 | [Find the average salary of each department.](#q7) | `JOIN` + `GROUP BY` + `AVG` |
| 8 | [Find customers who made purchases on consecutive days.](#q8) | `LEAD()` + `DATEDIFF` |
| 9 | [Retrieve the third-highest distinct salary without using LIMIT.](#q9) | Nth highest without `LIMIT` |
| 10 | [Find products that have never been ordered.](#q10) | Anti-join |
| 11 | [Find the highest-paid employee in each department (show all in case of a tie).](#q11) | Top-1 per group with ties |
| 12 | [Calculate the percentage contribution of each product to total revenue (revenue = quantity * unit_price from order_items).](#q12) | Share of total: `SUM() OVER ()` |
| 13 | [Find employees whose salary is greater than the company's average salary.](#q13) | Scalar subquery vs aggregate |
| 14 | [Find the number of orders placed by each customer, including customers with zero orders.](#q14) | `LEFT JOIN` + `COUNT(col)` |
| 15 | [Find the first purchase made by every customer (earliest order_date, ties broken by lowest order_id).](#q15) | First row per group: `ROW_NUMBER()` |
| 16 | [Find the difference in days between consecutive purchases for every customer.](#q16) | `LAG()` with a deterministic order |
| 17 | [Find departments having more than 5 employees.](#q17) | `GROUP BY` + `HAVING` |
| 18 | [Find the highest-selling product in each category based on quantity sold (show ties).](#q18) | Top-1 per group after aggregation |
| 19 | [Find employees who joined in the last 30 days (today = 2024-12-31, so hire_date from 2024-12-01).](#q19) | Date filtering with a fixed "today" |
| 20 | [Find customers who purchased 'Laptop' (Product A) but never purchased 'Mouse' (Product B).](#q20) | Conditional aggregation in `HAVING` |
| 21 | [Assign a unique row number to employees based on salary (highest first) within each department; break ties by emp_id.](#q21) | `ROW_NUMBER()` with a tie-breaker |
| 22 | [Find the median salary of employees in each department.](#q22) | Median with `ROW_NUMBER()` + `COUNT() OVER` |
| 23 | [Find customers who placed more than 3 orders.](#q23) | `GROUP BY` + `HAVING` |
| 24 | [Find the month with the highest revenue in each year.](#q24) | Top-1 per group (year) |
| 25 | [Find pairs of employees who have the same salary. Display both employee names (each pair once).](#q25) | Self-join pairs, `a.id < b.id` |
| 26 | [Find the second-highest salary in each department (DENSE_RANK; show every employee who has it).](#q26) | Nth per group, `DENSE_RANK()` |
| 27 | [Find employees whose names start with 'A' and end with 'n'.](#q27) | `LIKE` patterns |
| 28 | [Find customers who placed orders in every month of 2024.](#q28) | Relational division by month count |
| 29 | [Calculate the month-over-month revenue growth percentage.](#q29) | `LAG()` growth % |
| 30 | [Find the top 2 highest-revenue products in each category.](#q30) | Top-N per group after aggregation |
| 31 | [Delete duplicate records from Users while keeping the latest record (max created_at) for each email address. Expected output = the Users table after the delete.](#q31) | Delete duplicates, keep latest |
| 32 | [Find employees who do not belong to any department.](#q32) | Anti-join / `IS NULL` |
| 33 | [Calculate the cumulative sales of each product over time (by order_date).](#q33) | Running total per group |
| 34 | [Find customers whose latest order amount is greater than their previous order amount.](#q34) | `LAG()` + latest row per group |
| 35 | [Find the total salary expenditure of each department.](#q35) | `JOIN` + `SUM` |
| 36 | [Find the percentage of successful (status = 'Completed') orders out of all orders.](#q36) | Conditional aggregation ratio |
| 37 | [Find the Nth-highest distinct salary in the company (use N = 5).](#q37) | Nth highest distinct |
| 38 | [Find customers who registered but never made a purchase.](#q38) | Anti-join |
| 39 | [Find the longest streak of consecutive purchase days for each customer who has ordered.](#q39) | Gaps and islands |
| 40 | [Find the first and last order date for each customer.](#q40) | `MIN` / `MAX` per group |
| 41 | [Find employees whose salary is higher than their department's average salary.](#q41) | Compare to group average: `AVG() OVER` |
| 42 | [Find the top 5 customers based on their total purchase amount.](#q42) | Top-N with `ORDER BY` + `LIMIT` |
| 43 | [Find the difference between each employee's salary and the highest salary in their department.](#q43) | `MAX() OVER` per group |
| 44 | [Find customers who made their second purchase within 7 days of their first purchase.](#q44) | Pivot first and second row |
| 45 | [Find departments that do not have any employees.](#q45) | Anti-join |
| 46 | [Calculate a 3-month moving average of monthly sales (current month + 2 previous months).](#q46) | Moving average: `ROWS BETWEEN 2 PRECEDING` |
| 47 | [Find the percentage of employees belonging to each department (employees with no department shown as 'Unassigned').](#q47) | `LEFT JOIN` + `COALESCE` + share of total |
| 48 | [Find products whose price is higher than the average price of their category.](#q48) | Compare to group average |
| 49 | [Find the number of employees hired in each year.](#q49) | `GROUP BY YEAR()` |
| 50 | [Find customers who purchased all products from the 'Books' category.](#q50) | Relational division |
| 51 | [Find the top 2 salaries in each department, including ties (use RANK).](#q51) | `RANK()` vs `DENSE_RANK()` |
| 52 | [Find the total number of unique customers who placed orders each month.](#q52) | `COUNT(DISTINCT)` per month |
| 53 | [Find employees who have the same hire date.](#q53) | Duplicates by a column |
| 54 | [Find customers who have not made a purchase in the last 90 days (no order on or after 2024-10-02). Include customers who never ordered.](#q54) | Anti-join with a date condition |
| 55 | [Calculate daily sales and a running total that resets at the start of every month.](#q55) | Running total that resets: `PARTITION BY month` |
| 56 | [Find the difference between the current month's sales and the previous month's sales.](#q56) | `LAG()` difference |
| 57 | [Find the employee who has the longest tenure in each department (tenure as of 2024-12-31).](#q57) | Top-1 per group by a computed value |
| 58 | [Find orders where the order amount is greater than the average order amount of that customer.](#q58) | Compare to per-customer average |
| 59 | [Find the number of customers who made a repeat purchase within 30 days of their first purchase (another order 1 to 30 days after the first order date).](#q59) | `MIN() OVER` + date window |
| 60 | [Find the second order placed by every customer (by order_date, then order_id).](#q60) | Nth row per group |
| 61 | [Find employees who earn the same salary as the highest-paid employee in their department.](#q61) | `MAX() OVER` per group |
| 62 | [Find the total revenue generated by each customer in each year.](#q62) | `GROUP BY` two levels |
| 63 | [Find the top 3 products by revenue in each month of 2024 (DENSE_RANK).](#q63) | Aggregate, then top-N per group |
| 64 | [Find customers who placed orders in at least 3 consecutive calendar months.](#q64) | Gaps and islands on months |
| 65 | [Find the number of orders by status (Pending, Completed, Cancelled) for each month.](#q65) | Pivot with conditional aggregation |
| 66 | [Find the first non-NULL coupon_code in each customer's purchase history (customers who have ordered; NULL if they never used a coupon).](#q66) | First non-NULL per group |
| 67 | [Find the last order amount for each customer.](#q67) | Latest row per group |
| 68 | [Find employees whose salary falls within the top 10% of company salaries (NTILE(10) by salary DESC, bucket 1).](#q68) | `NTILE()` buckets |
| 69 | [Find "lost" customers: customers who placed orders in 2023 but did not place any order in 2024. Show how many orders they placed in 2023, how much they spent, and their last order date. Sort by amount spent (highest first).](#q69) | Anti-join across years + aggregation |
| 70 | [Find the highest revenue-generating 7-day period (window starts on a date that has orders and covers start_date to start_date + 6).](#q70) | Rolling window via self-join on a date range |
| 71 | [For each employee, find the difference between their salary and the salary of the next employee below them in their department's salary ranking (LEAD; ties broken by emp_id).](#q71) | `LEAD()` with tie-breaker |
| 72 | [Find duplicate orders based on customer_id and order_date.](#q72) | `GROUP BY` multiple columns |
| 73 | [Find the cancellation rate of orders for each month.](#q73) | Conditional aggregation rate |
| 74 | [Find employees who joined before their managers.](#q74) | Self-join comparing dates |
| 75 | [Find the maximum number of orders placed by a customer in a single day (show the customer and date).](#q75) | Aggregate, then max |
| 76 | [Find the products responsible for 80% of total revenue (Pareto): sort products by revenue DESC and keep products until the cumulative share reaches 80% (include the product that crosses 80%).](#q76) | Pareto with a running share |
| 77 | [Find customers whose purchase amount has strictly increased across their last 3 purchases.](#q77) | Pivot last 3 rows |
| 78 | [Find the department with the second-highest average salary.](#q78) | Nth highest group value |
| 79 | [Find employees who earn more than every employee in the Sales department (use > ALL).](#q79) | `> ALL` subquery |
| 80 | [Find customers (with at least 2 orders) whose first and most recent purchases were made within 30 days of each other.](#q80) | `MIN`/`MAX` per group + `HAVING` |
| 81 | [For each month of 2024 (Jan to Nov), find the percentage of that month's customers who purchased again in the following month.](#q81) | Month-over-month retention (self-join on month + 1) |
| 82 | [Find missing numbers in the sequence of order IDs.](#q82) | Recursive CTE number series |
| 83 | [Find the number of working days (Mon to Fri, both dates inclusive) between each employee's joining date and 2024-12-31. Show employees who joined in 2024.](#q83) | Working days: calendar table |
| 84 | [Find the top 3 customers by revenue in every region (DENSE_RANK).](#q84) | Top-N per group after aggregation |
| 85 | [Calculate the average time (days from order_date to delivered_date) taken to complete orders for each month (Completed orders only, by order month).](#q85) | `AVG(DATEDIFF())` per month |
| 86 | [Find customers who made purchases in at least 3 different product categories.](#q86) | `COUNT(DISTINCT)` + `HAVING` |
| 87 | [Find the highest and second-highest distinct order amount for each customer (NULL if there is no second).](#q87) | Pivot ranks 1 and 2 |
| 88 | [Find employees who earn more than the average salary of their manager's department.](#q88) | Self-join + department average |
| 89 | [Calculate the percentage of revenue generated by each month compared to that year's annual revenue.](#q89) | Share of a group total |
| 90 | [Find products that were not sold in the last 6 months (no sale on or after 2024-07-01) but were sold before that.](#q90) | `HAVING MAX(date) <` |
| 91 | [Find the longest period during which each product remained continuously in stock.](#q91) | Gaps and islands on stock flags |
| 92 | [Find customers whose total spending is greater than the average total spending of all customers (who have ordered).](#q92) | Compare to average of aggregates |
| 93 | [Find the first purchase date, second purchase date, and days between them for every customer who has ordered.](#q93) | Pivot first and second row |
| 94 | [Find the percentage of Completed orders delivered on or before the expected delivery date.](#q94) | Conditional aggregation ratio |
| 95 | [Generate a monthly sales report showing revenue, previous month's revenue, revenue growth %, and cumulative revenue.](#q95) | Monthly report: `LAG()` + running `SUM()` |
| 96 | [Find customers who purchased the same product more than once (in different orders).](#q96) | `COUNT(DISTINCT order_id)` per pair |
| 97 | [Find the highest-paid employee without using MAX(), ORDER BY, or LIMIT.](#q97) | Max without `MAX`/`ORDER BY`/`LIMIT`: `NOT EXISTS` |
| 98 | [Find the number of customers acquired (signup_date) in each month and how many of them made their first purchase within 30 days of signing up.](#q98) | Acquisition + conversion within N days |
| 99 | [Perform cohort retention analysis: cohort = month of first purchase (2024-01 to 2024-09 cohorts). Show cohort size and the % of the cohort that purchased in month 0, 1, 2 and 3 after the first purchase.](#q99) | Cohort retention |
| 100 | [For each customer, calculate their first purchase amount, latest purchase amount, total spending, and percentage change between first and latest purchase.](#q100) | First and last row per group + totals |

---

<a id="q1"></a>

## Q1. Find the second-highest salary from the Employees table.

**Pattern:** Nth highest, `LIMIT/OFFSET`, `DENSE_RANK`

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+-----------------------+
| second_highest_salary |
+-----------------------+
| 185000                |
+-----------------------+
```

### 💡 Approach

Sort salaries from high to low and pick the second *distinct* value. The word that matters is distinct: if two people share the top salary, the second-highest salary is still the next lower number.

### ✅ Solution (SQL Server)

```sql
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);
```

[⬆ Back to contents](#-contents)

---

<a id="q2"></a>

## Q2. Find customers who have never placed an order.

**Pattern:** Anti-join: `LEFT JOIN ... IS NULL`, `NOT EXISTS`

**Tables**

```text
Tables: customers (customer_id, customer_name, region, signup_date)
        orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+-------------+---------------+
| customer_id | customer_name |
+-------------+---------------+
| 15          | Om Prakash    |
| 18          | Ritu Chawla   |
| 20          | Tara Bose     |
+-------------+---------------+
```

### 💡 Approach

Keep every customer and look for a matching order. Customers with no match are the answer. `LEFT JOIN` + `IS NULL` and `NOT EXISTS` are the two standard anti-join forms.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_id, c.customer_name
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q3"></a>

## Q3. Find the top 3 highest-paid employees in each department.

**Pattern:** Top-N per group, `DENSE_RANK()`

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+--------+-------------+
| dept_name   | emp_name        | salary | salary_rank |
+-------------+-----------------+--------+-------------+
| Engineering | Ishaan Malhotra | 185000 | 1           |
| Engineering | Priya Sharma    | 180000 | 2           |
| Engineering | Aman Verma      | 150000 | 3           |
| Engineering | Rohan Das       | 150000 | 3           |
| Finance     | Meera Iyer      | 130000 | 1           |
| Finance     | Suresh Pandey   | 130000 | 1           |
| Finance     | Divya Rao       | 98000  | 2           |
| Finance     | Harish Kulkarni | 98000  | 2           |
| HR          | Sanjay Rao      | 95000  | 1           |
| HR          | Lakshmi Menon   | 60000  | 2           |
| Marketing   | Neha Gupta      | 110000 | 1           |
| Marketing   | Aditya Narayan  | 90000  | 2           |
| Marketing   | Simran Kaur     | 90000  | 2           |
| Marketing   | Varun Bhatia    | 65000  | 3           |
| Operations  | Vikram Mehta    | 250000 | 1           |
| Operations  | Manoj Tiwari    | 75000  | 2           |
| Operations  | Rekha Saxena    | 68000  | 3           |
| Sales       | Anjali Sen      | 125000 | 1           |
| Sales       | Arjun Nair      | 120000 | 2           |
| Sales       | Deepak Yadav    | 85000  | 3           |
| Sales       | Rahul Bose      | 85000  | 3           |
+-------------+-----------------+--------+-------------+
```

### 💡 Approach

Rank salaries inside each department with `DENSE_RANK()` (ties share a rank, no gaps) and keep ranks 1 to 3. Filter in an outer query because a window function cannot be used in `WHERE`.

### ✅ Solution (SQL Server)

```sql
WITH employees_department AS (
    SELECT d.dept_name, d.dept_id, e.emp_name, e.salary
    FROM employees e
    JOIN departments d
        ON e.dept_id = d.dept_id
),
salary_ranking AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS salary_rank
    FROM employees_department
)
SELECT dept_name, emp_name, salary, salary_rank
FROM salary_ranking
WHERE salary_rank <= 3
ORDER BY dept_name, salary_rank, emp_name;
```

[⬆ Back to contents](#-contents)

---

<a id="q4"></a>

## Q4. Find duplicate email addresses in the Users table.

**Pattern:** `GROUP BY` + `HAVING COUNT(*) > 1`

**Tables**

```text
Table: users (user_id, user_name, email, created_at)
```

**Expected Output**

```text
+--------------------+-------------+
| email              | occurrences |
+--------------------+-------------+
| amit@example.com   | 3           |
| bhavna@example.com | 2           |
+--------------------+-------------+
```

### 💡 Approach

Group by email and keep groups with more than one row. `HAVING` filters after grouping, `WHERE` filters before.

### ✅ Solution (SQL Server)

```sql
SELECT email, COUNT(*) AS occurrences
FROM users
GROUP BY email
HAVING COUNT(*) > 1
ORDER BY email;
```

**Change from MySQL:** Alias typo occurences is corrected to occurrences to match the Expected Output.

[⬆ Back to contents](#-contents)

---

<a id="q5"></a>

## Q5. Calculate monthly sales and the running total of sales across months.

**Pattern:** Aggregate then window: running total

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+-------+---------------+
| month   | sales | running_total |
+---------+-------+---------------+
| 2023-01 | 63600 | 63600         |
| 2023-02 | 36000 | 99600         |
| 2023-03 | 10000 | 109600        |
| 2023-04 | 13600 | 123200        |
| 2023-05 | 5500  | 128700        |
| 2023-06 | 6000  | 134700        |
| 2023-07 | 30000 | 164700        |
| 2023-08 | 5000  | 169700        |
| 2023-09 | 63600 | 233300        |
| 2023-10 | 26000 | 259300        |
| 2023-11 | 67000 | 326300        |
| 2023-12 | 36900 | 363200        |
| 2024-01 | 32400 | 395600        |
| 2024-02 | 66000 | 461600        |
| 2024-03 | 18800 | 480400        |
| 2024-04 | 5600  | 486000        |
| 2024-05 | 47400 | 533400        |
| 2024-06 | 9000  | 542400        |
| 2024-07 | 44200 | 586600        |
| 2024-08 | 66800 | 653400        |
| 2024-09 | 34800 | 688200        |
| 2024-10 | 67800 | 756000        |
| 2024-11 | 48500 | 804500        |
| 2024-12 | 82100 | 886600        |
+---------+-------+---------------+
```

### 💡 Approach

First collapse orders to one row per month, then run `SUM() OVER (ORDER BY month)` on that result. Sorting on `'%Y-%m'` strings works because that format sorts in date order.

### ✅ Solution (SQL Server)

```sql
WITH monthly_sales AS (
    SELECT CONVERT(char(7), order_date, 23) AS month, SUM(amount) AS sales
    FROM orders
    GROUP BY CONVERT(char(7), order_date, 23)
)
SELECT month, sales,
       SUM(sales) OVER (ORDER BY month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM monthly_sales
ORDER BY month;
```

**Change from MySQL:** DATE_FORMAT(order_date, '%Y-%m') becomes CONVERT(char(7), order_date, 23).

[⬆ Back to contents](#-contents)

---

<a id="q6"></a>

## Q6. Find employees who earn more than their managers.

**Pattern:** Self-join (employee to manager)

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+-----------------+--------+--------------+----------------+
| employee        | salary | manager      | manager_salary |
+-----------------+--------+--------------+----------------+
| Ishaan Malhotra | 185000 | Priya Sharma | 180000         |
| Anjali Sen      | 125000 | Arjun Nair   | 120000         |
+-----------------+--------+--------------+----------------+
```

### 💡 Approach

Join `employees` to itself: one copy is the employee, the other is the manager (`e.manager_id = m.emp_id`), then compare salaries.

### ✅ Solution (SQL Server)

```sql
SELECT e.emp_name AS employee, e.salary AS salary, m.emp_name AS manager, m.salary AS manager_salary
FROM employees e
JOIN employees m
    ON e.manager_id = m.emp_id
WHERE e.salary > m.salary
ORDER BY e.salary DESC;
```

**Change from MySQL:** Alias emp_salary is renamed to salary to match the Expected Output.

[⬆ Back to contents](#-contents)

---

<a id="q7"></a>

## Q7. Find the average salary of each department.

**Pattern:** `JOIN` + `GROUP BY` + `AVG`

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+------------+
| dept_name   | avg_salary |
+-------------+------------+
| Engineering | 133750.00  |
| Finance     | 114000.00  |
| HR          | 77500.00   |
| Marketing   | 88750.00   |
| Operations  | 131000.00  |
| Sales       | 88428.57   |
+-------------+------------+
```

### 💡 Approach

Join employees to departments, group by department, `ROUND(AVG(salary), 2)`. The inner join drops the 2 employees with no department, as the ground rules ask.

### ✅ Solution (SQL Server)

```sql
WITH employee_department AS (
    SELECT d.dept_name, d.dept_id, e.salary
    FROM employees e
    JOIN departments d
        ON e.dept_id = d.dept_id
)
SELECT dept_name, CAST(ROUND(AVG(salary), 2) AS DECIMAL(12,2)) AS avg_salary
FROM employee_department
GROUP BY dept_id, dept_name
ORDER BY dept_name;
```

**Change from MySQL:** ROUND(AVG(salary), 2) is wrapped in CAST(... AS DECIMAL(12,2)) to show 2 decimals.

[⬆ Back to contents](#-contents)

---

<a id="q8"></a>

## Q8. Find customers who made purchases on consecutive days.

**Pattern:** `LEAD()` + `DATEDIFF`

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+-------------+---------------+
| customer_id | customer_name |
+-------------+---------------+
| 1           | Amit Sharma   |
| 2           | Bhavna Patel  |
| 19          | Sameer Kohli  |
+-------------+---------------+
```

### 💡 Approach

For every order, look at the same customer's next order date with `LEAD()`. If the gap is exactly 1 day, the customer bought on consecutive days. Group at the end so each customer appears once.

### ✅ Solution (SQL Server)

```sql
WITH customer_orders AS (
    SELECT c.customer_id, c.customer_name, o.order_date
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
)
SELECT customer_id, customer_name
FROM (
    SELECT *,
           LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS next_order_date
    FROM customer_orders
) t
WHERE DATEDIFF(day, order_date, next_order_date) = 1
GROUP BY customer_id, customer_name
ORDER BY customer_id;
```

**Change from MySQL:** DATEDIFF(next_order_date, order_date) becomes DATEDIFF(day, order_date, next_order_date).

[⬆ Back to contents](#-contents)

---

<a id="q9"></a>

## Q9. Retrieve the third-highest distinct salary without using LIMIT.

**Pattern:** Nth highest without `LIMIT`

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+----------------------+
| third_highest_salary |
+----------------------+
| 180000               |
+----------------------+
```

### 💡 Approach

`DENSE_RANK()` gives the Nth distinct salary without `LIMIT`. Filter on rank 3 in an outer query.

### ✅ Solution (SQL Server)

```sql
SELECT DISTINCT salary AS third_highest_salary
FROM (
    SELECT salary,
           DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk
    FROM employees
) t
WHERE rnk = 3;
```

[⬆ Back to contents](#-contents)

---

<a id="q10"></a>

## Q10. Find products that have never been ordered.

**Pattern:** Anti-join

**Tables**

```text
Tables: products (product_id, product_name, category, price)
        order_items (order_item_id, order_id, product_id, quantity, unit_price)
```

**Expected Output**

```text
+------------+--------------+
| product_id | product_name |
+------------+--------------+
| 13         | Smartwatch   |
| 14         | Sofa         |
+------------+--------------+
```

### 💡 Approach

Products with no matching row in `order_items`. Same pattern as Q2.

### ✅ Solution (SQL Server)

```sql
SELECT p.product_id, p.product_name
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL
ORDER BY p.product_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q11"></a>

## Q11. Find the highest-paid employee in each department (show all in case of a tie).

**Pattern:** Top-1 per group with ties

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+--------+
| dept_name   | emp_name        | salary |
+-------------+-----------------+--------+
| Engineering | Ishaan Malhotra | 185000 |
| Finance     | Meera Iyer      | 130000 |
| Finance     | Suresh Pandey   | 130000 |
| HR          | Sanjay Rao      | 95000  |
| Marketing   | Neha Gupta      | 110000 |
| Operations  | Vikram Mehta    | 250000 |
| Sales       | Anjali Sen      | 125000 |
+-------------+-----------------+--------+
```

### 💡 Approach

Use `DENSE_RANK()` (or `RANK()`) per department and keep rank 1. Both keep ties at the top; `ROW_NUMBER()` would not.

### ✅ Solution (SQL Server)

```sql
WITH employees_department AS (
    SELECT d.dept_name, d.dept_id, e.emp_name, e.salary
    FROM employees e
    JOIN departments d
        ON e.dept_id = d.dept_id
)
SELECT dept_name, emp_name, salary
FROM (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS ranking
    FROM employees_department
) t
WHERE ranking = 1
ORDER BY dept_name, emp_name;
```

[⬆ Back to contents](#-contents)

---

<a id="q12"></a>

## Q12. Calculate the percentage contribution of each product to total revenue (revenue = quantity * unit_price from order_items).

**Pattern:** Share of total: `SUM() OVER ()`

**Tables**

```text
Tables: order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
Revenue Percentage = (Product Revenue / Total Revenue) * 100
```

**Expected Output**

```text
+--------------+---------+--------------+
| product_name | revenue | pct_of_total |
+--------------+---------+--------------+
| Laptop       | 420000  | 47.37        |
| Smartphone   | 240000  | 27.07        |
| Study Table  | 60000   | 6.77         |
| Office Chair | 40000   | 4.51         |
| Headphones   | 33000   | 3.72         |
| Jacket       | 21000   | 2.37         |
| Bookshelf    | 18000   | 2.03         |
| Jeans        | 18000   | 2.03         |
| T-Shirt      | 12600   | 1.42         |
| SQL Handbook | 9900    | 1.12         |
| Python Guide | 7700    | 0.87         |
| Mouse        | 6400    | 0.72         |
+--------------+---------+--------------+
```

### 💡 Approach

Aggregate revenue per product, then divide by `SUM(revenue) OVER ()`, the grand total repeated on every row. This avoids a second scan or a cross join.

### ✅ Solution (SQL Server)

```sql
WITH product_revenue AS (
    SELECT p.product_id, p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi
        ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.product_name
)
SELECT product_name, revenue,
       CAST(ROUND(revenue * 100.0 / SUM(revenue) OVER (), 2) AS DECIMAL(5,2)) AS pct_of_total
FROM product_revenue
ORDER BY revenue DESC, product_name;
```

**Change from MySQL:** The percentage is computed as revenue * 100.0 / total and cast to DECIMAL(5,2) so it shows 2 decimals.

[⬆ Back to contents](#-contents)

---

<a id="q13"></a>

## Q13. Find employees whose salary is greater than the company's average salary.

**Pattern:** Scalar subquery vs aggregate

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+-----------------+--------+
| emp_name        | salary |
+-----------------+--------+
| Vikram Mehta    | 250000 |
| Ishaan Malhotra | 185000 |
| Priya Sharma    | 180000 |
| Aman Verma      | 150000 |
| Rohan Das       | 150000 |
| Meera Iyer      | 130000 |
| Suresh Pandey   | 130000 |
| Anjali Sen      | 125000 |
| Arjun Nair      | 120000 |
| Kavya Reddy     | 120000 |
| Sneha Joshi     | 120000 |
| Neha Gupta      | 110000 |
+-----------------+--------+
```

### 💡 Approach

Compute the company average once in a subquery and compare each salary to it. You cannot write `WHERE salary > AVG(salary)` directly because aggregates are not allowed in `WHERE`.

### ✅ Solution (SQL Server)

```sql
SELECT emp_name, salary
FROM employees
WHERE salary > (
    SELECT AVG(salary) AS company_average_salary
    FROM employees
)
ORDER BY salary DESC, emp_name;
```

[⬆ Back to contents](#-contents)

---

<a id="q14"></a>

## Q14. Find the number of orders placed by each customer, including customers with zero orders.

**Pattern:** `LEFT JOIN` + `COUNT(col)`

**Tables**

```text
Tables: customers (customer_id, customer_name, region, signup_date)
        orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+-------------+---------------+-------------+
| customer_id | customer_name | order_count |
+-------------+---------------+-------------+
| 1           | Amit Sharma   | 19          |
| 2           | Bhavna Patel  | 9           |
| 3           | Chetan Reddy  | 6           |
| 4           | Divya Nair    | 5           |
| 5           | Esha Kapoor   | 5           |
| 6           | Farah Khan    | 2           |
| 7           | Gopal Iyer    | 2           |
| 8           | Harsh Vardhan | 2           |
| 9           | Isha Malik    | 2           |
| 10          | Jatin Arora   | 2           |
| 11          | Kiran Desai   | 4           |
| 12          | Lata Joshi    | 4           |
| 13          | Mohit Gupta   | 4           |
| 14          | Nisha Verma   | 3           |
| 15          | Om Prakash    | 0           |
| 16          | Pallavi Singh | 5           |
| 17          | Qasim Ali     | 3           |
| 18          | Ritu Chawla   | 0           |
| 19          | Sameer Kohli  | 3           |
| 20          | Tara Bose     | 0           |
+-------------+---------------+-------------+
```

### 💡 Approach

Keep all customers with `LEFT JOIN` and count `o.order_id`, not `*`. `COUNT(*)` would count the NULL row and give 1 instead of 0 for customers with no orders.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY c.customer_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q15"></a>

## Q15. Find the first purchase made by every customer (earliest order_date, ties broken by lowest order_id).

**Pattern:** First row per group: `ROW_NUMBER()`

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+-------------+---------------+----------+------------+--------+
| customer_id | customer_name | order_id | order_date | amount |
+-------------+---------------+----------+------------+--------+
| 1           | Amit Sharma   | 1001     | 2023-01-15 | 60000  |
| 2           | Bhavna Patel  | 1002     | 2023-01-28 | 3600   |
| 3           | Chetan Reddy  | 1003     | 2023-02-12 | 30000  |
| 4           | Divya Nair    | 1005     | 2023-03-05 | 900    |
| 5           | Esha Kapoor   | 1007     | 2023-03-20 | 8000   |
| 6           | Farah Khan    | 1010     | 2023-05-10 | 2000   |
| 7           | Gopal Iyer    | 1012     | 2023-06-20 | 6000   |
| 8           | Harsh Vardhan | 1015     | 2023-08-15 | 3800   |
| 9           | Isha Malik    | 1018     | 2023-09-20 | 3600   |
| 10          | Jatin Arora   | 1022     | 2023-11-25 | 7000   |
| 11          | Kiran Desai   | 1030     | 2024-01-10 | 30000  |
| 12          | Lata Joshi    | 1031     | 2024-01-30 | 1800   |
| 13          | Mohit Gupta   | 1033     | 2024-02-16 | 60000  |
| 14          | Nisha Verma   | 1040     | 2024-03-20 | 6000   |
| 16          | Pallavi Singh | 1049     | 2024-05-28 | 30000  |
| 17          | Qasim Ali     | 1061     | 2024-07-20 | 2400   |
| 19          | Sameer Kohli  | 1074     | 2024-10-20 | 60800  |
+-------------+---------------+----------+------------+--------+
```

### 💡 Approach

Number each customer's orders by `order_date, order_id` and keep row 1. The `order_id` tie-breaker makes the result deterministic.

### ✅ Solution (SQL Server)

```sql
WITH employees_orders AS (
    SELECT c.customer_id, c.customer_name, o.order_id, o.order_date, o.amount
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
)
SELECT customer_id, customer_name, order_id, order_date, amount
FROM (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS ranking
    FROM employees_orders
) t
WHERE ranking = 1
ORDER BY customer_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q16"></a>

## Q16. Find the difference in days between consecutive purchases for every customer.

**Pattern:** `LAG()` with a deterministic order

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+-------------+----------+------------+-----------------+-----------------+
| customer_id | order_id | order_date | prev_order_date | days_since_prev |
+-------------+----------+------------+-----------------+-----------------+
| 1           | 1001     | 2023-01-15 | NULL            | NULL            |
| 1           | 1004     | 2023-02-20 | 2023-01-15      | 36              |
| 1           | 1009     | 2023-04-18 | 2023-02-20      | 57              |
| 1           | 1014     | 2023-07-04 | 2023-04-18      | 77              |
| 1           | 1019     | 2023-10-08 | 2023-07-04      | 96              |
| 1           | 1025     | 2023-12-20 | 2023-10-08      | 73              |
| 1           | 1029     | 2024-01-05 | 2023-12-20      | 16              |
| 1           | 1032     | 2024-02-03 | 2024-01-05      | 29              |
| 1           | 1037     | 2024-03-10 | 2024-02-03      | 36              |
| 1           | 1038     | 2024-03-11 | 2024-03-10      | 1               |
| 1           | 1042     | 2024-04-07 | 2024-03-11      | 27              |
| 1           | 1047     | 2024-05-14 | 2024-04-07      | 37              |
| 1           | 1056     | 2024-06-18 | 2024-05-14      | 35              |
| 1           | 1059     | 2024-07-09 | 2024-06-18      | 21              |
| 1           | 1064     | 2024-08-12 | 2024-07-09      | 34              |
| 1           | 1068     | 2024-09-06 | 2024-08-12      | 25              |
| 1           | 1072     | 2024-10-03 | 2024-09-06      | 27              |
| 1           | 1076     | 2024-11-02 | 2024-10-03      | 30              |
| 1           | 1080     | 2024-12-01 | 2024-11-02      | 29              |
| 2           | 1002     | 2023-01-28 | NULL            | NULL            |
| 2           | 1008     | 2023-04-02 | 2023-01-28      | 64              |
| 2           | 1017     | 2023-09-12 | 2023-04-02      | 163             |
| 2           | 1035     | 2024-02-22 | 2023-09-12      | 163             |
| 2           | 1051     | 2024-06-01 | 2024-02-22      | 100             |
| 2           | 1052     | 2024-06-02 | 2024-06-01      | 1               |
| 2           | 1053     | 2024-06-03 | 2024-06-02      | 1               |
| 2           | 1054     | 2024-06-04 | 2024-06-03      | 1               |
| 2           | 1082     | 2024-12-10 | 2024-06-04      | 189             |
| 3           | 1003     | 2023-02-12 | NULL            | NULL            |
| 3           | 1011     | 2023-05-25 | 2023-02-12      | 102             |
| 3           | 1021     | 2023-11-11 | 2023-05-25      | 170             |
| 3           | 1039     | 2024-03-15 | 2023-11-11      | 125             |
| 3           | 1043     | 2024-04-12 | 2024-03-15      | 28              |
| 3           | 1048     | 2024-05-20 | 2024-04-12      | 38              |
| 4           | 1005     | 2023-03-05 | NULL            | NULL            |
| 4           | 1006     | 2023-03-09 | 2023-03-05      | 4               |
| 4           | 1026     | 2023-12-28 | 2023-03-09      | 294             |
| 4           | 1070     | 2024-09-21 | 2023-12-28      | 268             |
| 4           | 1071     | 2024-09-21 | 2024-09-21      | 0               |
| 5           | 1007     | 2023-03-20 | NULL            | NULL            |
| 5           | 1016     | 2023-08-30 | 2023-03-20      | 163             |
| 5           | 1044     | 2024-04-25 | 2023-08-30      | 239             |
| 5           | 1057     | 2024-06-25 | 2024-04-25      | 61              |
| 5           | 1066     | 2024-08-22 | 2024-06-25      | 58              |
| 6           | 1010     | 2023-05-10 | NULL            | NULL            |
| 6           | 1077     | 2024-11-05 | 2023-05-10      | 545             |
| 7           | 1012     | 2023-06-20 | NULL            | NULL            |
| 7           | 1020     | 2023-10-21 | 2023-06-20      | 123             |
| 8           | 1015     | 2023-08-15 | NULL            | NULL            |
| 8           | 1023     | 2023-12-05 | 2023-08-15      | 112             |
| 9           | 1018     | 2023-09-20 | NULL            | NULL            |
| 9           | 1069     | 2024-09-15 | 2023-09-20      | 361             |
| 10          | 1022     | 2023-11-25 | NULL            | NULL            |
| 10          | 1024     | 2023-12-12 | 2023-11-25      | 17              |
| 11          | 1030     | 2024-01-10 | NULL            | NULL            |
| 11          | 1034     | 2024-02-20 | 2024-01-10      | 41              |
| 11          | 1045     | 2024-05-02 | 2024-02-20      | 72              |
| 11          | 1078     | 2024-11-15 | 2024-05-02      | 197             |
| 12          | 1031     | 2024-01-30 | NULL            | NULL            |
| 12          | 1036     | 2024-03-08 | 2024-01-30      | 38              |
| 12          | 1058     | 2024-07-03 | 2024-03-08      | 117             |
| 12          | 1079     | 2024-11-28 | 2024-07-03      | 148             |
| 13          | 1033     | 2024-02-16 | NULL            | NULL            |
| 13          | 1041     | 2024-03-25 | 2024-02-16      | 38              |
| 13          | 1060     | 2024-07-15 | 2024-03-25      | 112             |
| 13          | 1084     | 2024-12-20 | 2024-07-15      | 158             |
| 14          | 1040     | 2024-03-20 | NULL            | NULL            |
| 14          | 1046     | 2024-05-12 | 2024-03-20      | 53              |
| 14          | 1067     | 2024-08-28 | 2024-05-12      | 108             |
| 16          | 1049     | 2024-05-28 | NULL            | NULL            |
| 16          | 1055     | 2024-06-15 | 2024-05-28      | 18              |
| 16          | 1063     | 2024-08-10 | 2024-06-15      | 56              |
| 16          | 1073     | 2024-10-10 | 2024-08-10      | 61              |
| 16          | 1083     | 2024-12-12 | 2024-10-10      | 63              |
| 17          | 1061     | 2024-07-20 | NULL            | NULL            |
| 17          | 1062     | 2024-07-25 | 2024-07-20      | 5               |
| 17          | 1065     | 2024-08-18 | 2024-07-25      | 24              |
| 19          | 1074     | 2024-10-20 | NULL            | NULL            |
| 19          | 1075     | 2024-10-21 | 2024-10-20      | 1               |
| 19          | 1081     | 2024-12-05 | 2024-10-21      | 45              |
+-------------+----------+------------+-----------------+-----------------+
```

### 💡 Approach

Use `LAG(order_date)` per customer to get the previous order date, then `DATEDIFF` the two. The first order per customer has no previous order, so both columns are `NULL`.

### ✅ Solution (SQL Server)

```sql
SELECT customer_id, order_id, order_date,
       LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS prev_order_date,
       DATEDIFF(day, LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id), order_date) AS days_since_prev
FROM orders
ORDER BY customer_id, order_date, order_id;
```

**Change from MySQL:** The named WINDOW clause (SQL Server 2022+) is written out in each OVER (), and DATEDIFF(order_date, prev) becomes DATEDIFF(day, prev, order_date).

[⬆ Back to contents](#-contents)

---

<a id="q17"></a>

## Q17. Find departments having more than 5 employees.

**Pattern:** `GROUP BY` + `HAVING`

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+----------------+
| dept_name   | employee_count |
+-------------+----------------+
| Engineering | 8              |
| Sales       | 7              |
+-------------+----------------+
```

### 💡 Approach

Count employees per department and keep counts above 5.

### ✅ Solution (SQL Server)

```sql
SELECT d.dept_name, COUNT(*) AS employee_count
FROM employees e
JOIN departments d
    ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name
HAVING COUNT(*) > 5
ORDER BY employee_count DESC;
```

**Change from MySQL:** Extra dept_id column dropped and alias occurences renamed to employee_count to match the Expected Output.

[⬆ Back to contents](#-contents)

---

<a id="q18"></a>

## Q18. Find the highest-selling product in each category based on quantity sold (show ties).

**Pattern:** Top-1 per group after aggregation

**Tables**

```text
Tables: order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
```

**Expected Output**

```text
+-------------+--------------+----------------+
| category    | product_name | total_quantity |
+-------------+--------------+----------------+
| Books       | SQL Handbook | 11             |
| Clothing    | T-Shirt      | 21             |
| Electronics | Headphones   | 11             |
| Furniture   | Office Chair | 5              |
| Furniture   | Study Table  | 5              |
+-------------+--------------+----------------+
```

### 💡 Approach

Sum quantity per product first, then `DENSE_RANK()` inside each category and keep rank 1. `DENSE_RANK` keeps the Furniture tie (Office Chair and Study Table both 5).

### ✅ Solution (SQL Server)

```sql
WITH product_quantity AS (
    SELECT p.product_id, p.product_name, p.category, SUM(o.quantity) AS total_quantity
    FROM products p
    JOIN order_items o
        ON p.product_id = o.product_id
    GROUP BY p.product_id, p.product_name, p.category
)
SELECT category, product_name, total_quantity
FROM (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY category ORDER BY total_quantity DESC) AS ranking
    FROM product_quantity
) t
WHERE ranking = 1
ORDER BY category, product_name;
```

[⬆ Back to contents](#-contents)

---

<a id="q19"></a>

## Q19. Find employees who joined in the last 30 days (today = 2024-12-31, so hire_date from 2024-12-01).

**Pattern:** Date filtering with a fixed "today"

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+--------------+------------+
| emp_name     | hire_date  |
+--------------+------------+
| Tanya Kapoor | 2024-12-10 |
| Nikhil Jain  | 2024-12-16 |
| Rekha Saxena | 2024-12-20 |
+--------------+------------+
```

### 💡 Approach

"Last 30 days" from 2024-12-31 means hire dates after 2024-12-01 minus 0 days, i.e. 2024-12-01 to 2024-12-31. Use the fixed reference date, not the clock.

### ✅ Solution (SQL Server)

```sql
SELECT emp_name, hire_date
FROM employees
WHERE hire_date >= DATEADD(day, -30, CAST('2024-12-31' AS DATE))   -- = 2024-12-01
  AND hire_date <= '2024-12-31'
ORDER BY hire_date;
```

**Change from MySQL:** DATE_SUB('2024-12-31', INTERVAL 30 DAY) becomes DATEADD(day, -30, CAST('2024-12-31' AS DATE)).

[⬆ Back to contents](#-contents)

---

<a id="q20"></a>

## Q20. Find customers who purchased 'Laptop' (Product A) but never purchased 'Mouse' (Product B).

**Pattern:** Conditional aggregation in `HAVING`

**Tables**

```text
Tables: customers (customer_id, customer_name, region, signup_date)
        orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
```

**Expected Output**

```text
+-------------+---------------+
| customer_id | customer_name |
+-------------+---------------+
| 3           | Chetan Reddy  |
| 13          | Mohit Gupta   |
| 14          | Nisha Verma   |
+-------------+---------------+
```

### 💡 Approach

Group all purchases per customer, then demand at least one Laptop and zero Mouse: `SUM(p.product_name = 'Laptop') > 0 AND SUM(p.product_name = 'Mouse') = 0`. In MySQL a boolean is 1 or 0, so `SUM(condition)` counts matching rows.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_id, c.customer_name
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(CASE WHEN p.product_name = 'Laptop' THEN 1 ELSE 0 END) > 0
   AND SUM(CASE WHEN p.product_name = 'Mouse' THEN 1 ELSE 0 END) = 0
ORDER BY c.customer_id;
```

**Change from MySQL:** SUM(p.product_name = 'Laptop') becomes SUM(CASE WHEN p.product_name = 'Laptop' THEN 1 ELSE 0 END), same for Mouse.

[⬆ Back to contents](#-contents)

---

<a id="q21"></a>

## Q21. Assign a unique row number to employees based on salary (highest first) within each department; break ties by emp_id.

**Pattern:** `ROW_NUMBER()` with a tie-breaker

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+--------+---------+
| dept_name   | emp_name        | salary | row_num |
+-------------+-----------------+--------+---------+
| Engineering | Ishaan Malhotra | 185000 | 1       |
| Engineering | Priya Sharma    | 180000 | 2       |
| Engineering | Rohan Das       | 150000 | 3       |
| Engineering | Aman Verma      | 150000 | 4       |
| Engineering | Kavya Reddy     | 120000 | 5       |
| Engineering | Sneha Joshi     | 120000 | 6       |
| Engineering | Karan Singh     | 95000  | 7       |
| Engineering | Tanya Kapoor    | 70000  | 8       |
| Finance     | Meera Iyer      | 130000 | 1       |
| Finance     | Suresh Pandey   | 130000 | 2       |
| Finance     | Divya Rao       | 98000  | 3       |
| Finance     | Harish Kulkarni | 98000  | 4       |
| HR          | Sanjay Rao      | 95000  | 1       |
| HR          | Lakshmi Menon   | 60000  | 2       |
| Marketing   | Neha Gupta      | 110000 | 1       |
| Marketing   | Aditya Narayan  | 90000  | 2       |
| Marketing   | Simran Kaur     | 90000  | 3       |
| Marketing   | Varun Bhatia    | 65000  | 4       |
| Operations  | Vikram Mehta    | 250000 | 1       |
| Operations  | Manoj Tiwari    | 75000  | 2       |
| Operations  | Rekha Saxena    | 68000  | 3       |
| Sales       | Anjali Sen      | 125000 | 1       |
| Sales       | Arjun Nair      | 120000 | 2       |
| Sales       | Rahul Bose      | 85000  | 3       |
| Sales       | Deepak Yadav    | 85000  | 4       |
| Sales       | Pooja Pillai    | 72000  | 5       |
| Sales       | Farhan Ali      | 72000  | 6       |
| Sales       | Nikhil Jain     | 60000  | 7       |
+-------------+-----------------+--------+---------+
```

### 💡 Approach

`ROW_NUMBER()` per department ordered by `salary DESC, emp_id`. The question asks for ties to be broken by `emp_id`, so that column must be in the window `ORDER BY`.

### ✅ Solution (SQL Server)

```sql
SELECT d.dept_name, e.emp_name, e.salary,
       ROW_NUMBER() OVER (PARTITION BY e.dept_id
                          ORDER BY e.salary DESC, e.emp_id) AS row_num
FROM employees e
JOIN departments d ON d.dept_id = e.dept_id
ORDER BY d.dept_name, row_num;
```

[⬆ Back to contents](#-contents)

---

<a id="q22"></a>

## Q22. Find the median salary of employees in each department.

**Pattern:** Median with `ROW_NUMBER()` + `COUNT() OVER`

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+---------------+
| dept_name   | median_salary |
+-------------+---------------+
| Engineering | 135000.00     |
| Finance     | 114000.00     |
| HR          | 77500.00      |
| Marketing   | 90000.00      |
| Operations  | 75000.00      |
| Sales       | 85000.00      |
+-------------+---------------+
```

### 💡 Approach

Number rows by salary inside each department and count the rows. The median is the middle row (odd count) or the average of the two middle rows (even count). `FLOOR((n+1)/2)` and `FLOOR((n+2)/2)` give both middle positions, and they are the same position when `n` is odd.

### ✅ Solution (SQL Server)

```sql
WITH employee_department AS (
    SELECT d.dept_id, d.dept_name, e.salary
    FROM employees e
    JOIN departments d
        ON e.dept_id = d.dept_id
),
ranked_employees AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY salary) AS ranking,
           COUNT(*) OVER (PARTITION BY dept_id) AS total
    FROM employee_department
)
SELECT dept_name, CAST(ROUND(AVG(salary), 2) AS DECIMAL(12,2)) AS median_salary
FROM ranked_employees
WHERE ranking IN (
    (total + 1) / 2,
    (total + 2) / 2
)
GROUP BY dept_id, dept_name
ORDER BY dept_name;
```

**Change from MySQL:** FLOOR((total + 1) / 2) becomes (total + 1) / 2 (integer division already floors), and the median is cast to DECIMAL(12,2).

[⬆ Back to contents](#-contents)

---

<a id="q23"></a>

## Q23. Find customers who placed more than 3 orders.

**Pattern:** `GROUP BY` + `HAVING`

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+-------------+---------------+-------------+
| customer_id | customer_name | order_count |
+-------------+---------------+-------------+
| 1           | Amit Sharma   | 19          |
| 2           | Bhavna Patel  | 9           |
| 3           | Chetan Reddy  | 6           |
| 4           | Divya Nair    | 5           |
| 5           | Esha Kapoor   | 5           |
| 16          | Pallavi Singh | 5           |
| 11          | Kiran Desai   | 4           |
| 12          | Lata Joshi    | 4           |
| 13          | Mohit Gupta   | 4           |
+-------------+---------------+-------------+
```

### 💡 Approach

Count orders per customer and keep counts above 3.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_id, c.customer_name, COUNT(*) AS order_count
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(*) > 3
ORDER BY order_count DESC, c.customer_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q24"></a>

## Q24. Find the month with the highest revenue in each year.

**Pattern:** Top-1 per group (year)

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+------+---------+---------+
| year | month   | revenue |
+------+---------+---------+
| 2023 | 2023-11 | 67000   |
| 2024 | 2024-12 | 82100   |
+------+---------+---------+
```

### 💡 Approach

Aggregate revenue per month, then rank months within each year and keep rank 1.

### ✅ Solution (SQL Server)

```sql
WITH monthly_revenue AS (
    SELECT YEAR(order_date) AS year, CONVERT(char(7), order_date, 23) AS month, SUM(amount) AS revenue
    FROM orders
    GROUP BY YEAR(order_date), CONVERT(char(7), order_date, 23)
)
SELECT year, month, revenue
FROM (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY year ORDER BY revenue DESC) AS ranking
    FROM monthly_revenue
) t
WHERE ranking = 1
ORDER BY year;
```

**Change from MySQL:** DATE_FORMAT(order_date, "%Y-%m") becomes CONVERT(char(7), order_date, 23).

[⬆ Back to contents](#-contents)

---

<a id="q25"></a>

## Q25. Find pairs of employees who have the same salary. Display both employee names (each pair once).

**Pattern:** Self-join pairs, `a.id < b.id`

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+----------------+-----------------+--------+
| employee_1     | employee_2      | salary |
+----------------+-----------------+--------+
| Rohan Das      | Aman Verma      | 150000 |
| Meera Iyer     | Suresh Pandey   | 130000 |
| Arjun Nair     | Kavya Reddy     | 120000 |
| Arjun Nair     | Sneha Joshi     | 120000 |
| Kavya Reddy    | Sneha Joshi     | 120000 |
| Divya Rao      | Harish Kulkarni | 98000  |
| Sanjay Rao     | Karan Singh     | 95000  |
| Aditya Narayan | Simran Kaur     | 90000  |
| Rahul Bose     | Deepak Yadav    | 85000  |
| Pooja Pillai   | Farhan Ali      | 72000  |
| Nikhil Jain    | Lakshmi Menon   | 60000  |
+----------------+-----------------+--------+
```

### 💡 Approach

Join employees to themselves on equal salary. `e1.emp_id < e2.emp_id` removes self-pairs and keeps each pair once (A-B but not B-A).

### ✅ Solution (SQL Server)

```sql
SELECT e1.emp_name AS employee_1, e2.emp_name AS employee_2, e1.salary
FROM employees e1
JOIN employees e2
    ON e1.salary = e2.salary AND e1.emp_id < e2.emp_id
ORDER BY e1.salary DESC, e1.emp_id, e2.emp_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q26"></a>

## Q26. Find the second-highest salary in each department (DENSE_RANK; show every employee who has it).

**Pattern:** Nth per group, `DENSE_RANK()`

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+--------+
| dept_name   | emp_name        | salary |
+-------------+-----------------+--------+
| Engineering | Priya Sharma    | 180000 |
| Finance     | Divya Rao       | 98000  |
| Finance     | Harish Kulkarni | 98000  |
| HR          | Lakshmi Menon   | 60000  |
| Marketing   | Aditya Narayan  | 90000  |
| Marketing   | Simran Kaur     | 90000  |
| Operations  | Manoj Tiwari    | 75000  |
| Sales       | Arjun Nair      | 120000 |
+-------------+-----------------+--------+
```

### 💡 Approach

`DENSE_RANK()` per department, keep rank 2. Departments with one distinct salary simply drop out.

### ✅ Solution (SQL Server)

```sql
WITH employee_department AS (
    SELECT d.dept_id, d.dept_name, e.emp_name, e.salary
    FROM employees e
    JOIN departments d
        ON e.dept_id = d.dept_id
)
SELECT dept_name, emp_name, salary
FROM (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY dept_id ORDER BY salary DESC) AS ranking
    FROM employee_department
) t
WHERE ranking = 2
ORDER BY dept_name, emp_name;
```

**Change from MySQL:** Same as PostgreSQL; no dialect change needed.

[⬆ Back to contents](#-contents)

---

<a id="q27"></a>

## Q27. Find employees whose names start with 'A' and end with 'n'.

**Pattern:** `LIKE` patterns

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+--------+----------------+
| emp_id | emp_name       |
+--------+----------------+
| 15     | Anjali Sen     |
| 20     | Aditya Narayan |
| 30     | Ayaan Khan     |
+--------+----------------+
```

### 💡 Approach

`'A%n'` = starts with A, ends with n. With MySQL's default case-insensitive collation this also matches lowercase `a...N`. Use `LIKE BINARY 'A%n'` if case must match.

### ✅ Solution (SQL Server)

```sql
SELECT emp_id, emp_name
FROM employees
WHERE emp_name LIKE 'A%n'
ORDER BY emp_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q28"></a>

## Q28. Find customers who placed orders in every month of 2024.

**Pattern:** Relational division by month count

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+-------------+---------------+
| customer_id | customer_name |
+-------------+---------------+
| 1           | Amit Sharma   |
+-------------+---------------+
```

### 💡 Approach

Filter to 2024, group by customer and keep those with `COUNT(DISTINCT MONTH(order_date)) = 12`.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_id, c.customer_name
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE YEAR(o.order_date) = 2024
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT MONTH(o.order_date)) = 12;
```

**Change from MySQL:** The helper count column is dropped from the output; YEAR() and MONTH() work as is.

[⬆ Back to contents](#-contents)

---

<a id="q29"></a>

## Q29. Calculate the month-over-month revenue growth percentage.

**Pattern:** `LAG()` growth %

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+---------+--------------+------------+
| month   | revenue | prev_revenue | growth_pct |
+---------+---------+--------------+------------+
| 2023-01 | 63600   | NULL         | NULL       |
| 2023-02 | 36000   | 63600        | -43.40     |
| 2023-03 | 10000   | 36000        | -72.22     |
| 2023-04 | 13600   | 10000        | 36.00      |
| 2023-05 | 5500    | 13600        | -59.56     |
| 2023-06 | 6000    | 5500         | 9.09       |
| 2023-07 | 30000   | 6000         | 400.00     |
| 2023-08 | 5000    | 30000        | -83.33     |
| 2023-09 | 63600   | 5000         | 1172.00    |
| 2023-10 | 26000   | 63600        | -59.12     |
| 2023-11 | 67000   | 26000        | 157.69     |
| 2023-12 | 36900   | 67000        | -44.93     |
| 2024-01 | 32400   | 36900        | -12.20     |
| 2024-02 | 66000   | 32400        | 103.70     |
| 2024-03 | 18800   | 66000        | -71.52     |
| 2024-04 | 5600    | 18800        | -70.21     |
| 2024-05 | 47400   | 5600         | 746.43     |
| 2024-06 | 9000    | 47400        | -81.01     |
| 2024-07 | 44200   | 9000         | 391.11     |
| 2024-08 | 66800   | 44200        | 51.13      |
| 2024-09 | 34800   | 66800        | -47.90     |
| 2024-10 | 67800   | 34800        | 94.83      |
| 2024-11 | 48500   | 67800        | -28.47     |
| 2024-12 | 82100   | 48500        | 69.28      |
+---------+---------+--------------+------------+
```

### 💡 Approach

Monthly revenue, then `LAG(revenue)` for the previous month and `(cur - prev) / prev * 100`. The first month has no previous value, so the growth is `NULL`.

### ✅ Solution (SQL Server)

```sql
WITH monthly_revenue AS (
    SELECT FORMAT(order_date, 'yyyy-MM') AS month, SUM(amount) AS revenue
    FROM orders
    GROUP BY FORMAT(order_date, 'yyyy-MM')
),
previous_month_sales AS (
    SELECT *,
           LAG(revenue) OVER (ORDER BY month) AS prev_revenue
    FROM monthly_revenue
)
SELECT month, revenue, prev_revenue,
       CAST(ROUND((revenue - prev_revenue) * 100.0 / prev_revenue, 2) AS DECIMAL(12, 2)) AS growth_pct
FROM previous_month_sales
ORDER BY month;
```

**Change from MySQL:** DATE_FORMAT(d,'%Y-%m') becomes FORMAT(d,'yyyy-MM') and the result is cast to DECIMAL(12,2).

[⬆ Back to contents](#-contents)

---

<a id="q30"></a>

## Q30. Find the top 2 highest-revenue products in each category.

**Pattern:** Top-N per group after aggregation

**Tables**

```text
Tables: order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
```

**Expected Output**

```text
+-------------+--------------+---------+--------------+
| category    | product_name | revenue | revenue_rank |
+-------------+--------------+---------+--------------+
| Books       | SQL Handbook | 9900    | 1            |
| Books       | Python Guide | 7700    | 2            |
| Clothing    | Jacket       | 21000   | 1            |
| Clothing    | Jeans        | 18000   | 2            |
| Electronics | Laptop       | 420000  | 1            |
| Electronics | Smartphone   | 240000  | 2            |
| Furniture   | Study Table  | 60000   | 1            |
| Furniture   | Office Chair | 40000   | 2            |
+-------------+--------------+---------+--------------+
```

### 💡 Approach

Revenue per product, `DENSE_RANK()` inside each category, keep ranks 1 and 2.

### ✅ Solution (SQL Server)

```sql
WITH products_revenue AS (
    SELECT p.product_id, p.product_name, p.category,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi
        ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.product_name, p.category
),
ranked_product AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS revenue_rank
    FROM products_revenue
)
SELECT category, product_name, revenue, revenue_rank
FROM ranked_product
WHERE revenue_rank <= 2
ORDER BY category, revenue_rank;
```

**Change from MySQL:** Same as PostgreSQL; no dialect change needed.

[⬆ Back to contents](#-contents)

---

<a id="q31"></a>

## Q31. Delete duplicate records from Users while keeping the latest record (max created_at) for each email address. Expected output = the Users table after the delete.

**Pattern:** Delete duplicates, keep latest

**Tables**

```text
Table: users (user_id, user_name, email, created_at)
```

**Expected Output**

```text
+---------+-------------+--------------------+------------+
| user_id | user_name   | email              | created_at |
+---------+-------------+--------------------+------------+
| 4       | chetan      | chetan@example.com | 2024-02-11 |
| 5       | divya       | divya@example.com  | 2024-03-01 |
| 6       | bhavna_new  | bhavna@example.com | 2024-03-15 |
| 7       | esha        | esha@example.com   | 2024-04-01 |
| 8       | amit_latest | amit@example.com   | 2024-05-20 |
| 9       | farah       | farah@example.com  | 2024-05-21 |
| 10      | gopal       | gopal@example.com  | 2024-06-01 |
+---------+-------------+--------------------+------------+
```

### 💡 Approach

Rank rows per email by `created_at DESC` and delete everything ranked after 1. In MySQL you can also delete with a self-join: remove any row for which a newer row with the same email exists.

### ✅ Solution (SQL Server)

```sql
DELETE u
FROM users u
JOIN users newer
    ON newer.email = u.email
   AND (newer.created_at > u.created_at
        OR (newer.created_at = u.created_at AND newer.user_id > u.user_id));

SELECT * FROM users ORDER BY user_id;
```

**Change from MySQL:** Same DELETE ... FROM ... JOIN syntax as MySQL; no change needed.

[⬆ Back to contents](#-contents)

---

<a id="q32"></a>

## Q32. Find employees who do not belong to any department.

**Pattern:** Anti-join / `IS NULL`

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+--------+------------+
| emp_id | emp_name   |
+--------+------------+
| 29     | Kunal Shah |
| 30     | Ayaan Khan |
+--------+------------+
```

### 💡 Approach

Employees whose `dept_id` is NULL or points to no department.

### ✅ Solution (SQL Server)

```sql
SELECT e.emp_id, e.emp_name
FROM employees e
LEFT JOIN departments d
    ON e.dept_id = d.dept_id
WHERE d.dept_id IS NULL
ORDER BY e.emp_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q33"></a>

## Q33. Calculate the cumulative sales of each product over time (by order_date).

**Pattern:** Running total per group

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
```

**Expected Output**

```text
+--------------+------------+-------+------------------+
| product_name | order_date | sales | cumulative_sales |
+--------------+------------+-------+------------------+
| Bookshelf    | 2023-06-20 | 6000  | 6000             |
| Bookshelf    | 2023-10-21 | 6000  | 12000            |
| Bookshelf    | 2024-03-20 | 6000  | 18000            |
| Headphones   | 2023-02-20 | 6000  | 6000             |
| Headphones   | 2023-08-15 | 3000  | 9000             |
| Headphones   | 2023-12-28 | 3000  | 12000            |
| Headphones   | 2024-02-03 | 3000  | 15000            |
| Headphones   | 2024-05-20 | 3000  | 18000            |
| Headphones   | 2024-06-04 | 3000  | 21000            |
| Headphones   | 2024-07-15 | 3000  | 24000            |
| Headphones   | 2024-09-06 | 3000  | 27000            |
| Headphones   | 2024-10-21 | 3000  | 30000            |
| Headphones   | 2024-11-05 | 3000  | 33000            |
| Jacket       | 2023-05-25 | 3500  | 3500             |
| Jacket       | 2023-11-25 | 7000  | 10500            |
| Jacket       | 2024-04-07 | 3500  | 14000            |
| Jacket       | 2024-08-22 | 3500  | 17500            |
| Jacket       | 2024-11-02 | 3500  | 21000            |
| Jeans        | 2023-01-28 | 1800  | 1800             |
| Jeans        | 2023-09-20 | 3600  | 5400             |
| Jeans        | 2023-12-20 | 1800  | 7200             |
| Jeans        | 2024-02-22 | 1800  | 9000             |
| Jeans        | 2024-03-25 | 1800  | 10800            |
| Jeans        | 2024-05-14 | 1800  | 12600            |
| Jeans        | 2024-06-25 | 1800  | 14400            |
| Jeans        | 2024-07-20 | 1800  | 16200            |
| Jeans        | 2024-10-10 | 1800  | 18000            |
| Laptop       | 2023-01-15 | 60000 | 60000            |
| Laptop       | 2023-09-12 | 60000 | 120000           |
| Laptop       | 2023-11-11 | 60000 | 180000           |
| Laptop       | 2024-02-16 | 60000 | 240000           |
| Laptop       | 2024-08-28 | 60000 | 300000           |
| Laptop       | 2024-10-20 | 60000 | 360000           |
| Laptop       | 2024-12-01 | 60000 | 420000           |
| Mouse        | 2023-04-18 | 1600  | 1600             |
| Mouse        | 2023-08-15 | 800   | 2400             |
| Mouse        | 2024-03-10 | 800   | 3200             |
| Mouse        | 2024-06-02 | 800   | 4000             |
| Mouse        | 2024-06-15 | 800   | 4800             |
| Mouse        | 2024-07-25 | 800   | 5600             |
| Mouse        | 2024-10-20 | 800   | 6400             |
| Office Chair | 2023-03-20 | 8000  | 8000             |
| Office Chair | 2023-10-08 | 8000  | 16000            |
| Office Chair | 2024-03-15 | 8000  | 24000            |
| Office Chair | 2024-07-03 | 8000  | 32000            |
| Office Chair | 2024-12-05 | 8000  | 40000            |
| Python Guide | 2023-03-09 | 1100  | 1100             |
| Python Guide | 2023-05-10 | 1100  | 2200             |
| Python Guide | 2024-03-08 | 1100  | 3300             |
| Python Guide | 2024-03-11 | 1100  | 4400             |
| Python Guide | 2024-06-03 | 1100  | 5500             |
| Python Guide | 2024-10-03 | 2200  | 7700             |
| SQL Handbook | 2023-03-05 | 900   | 900              |
| SQL Handbook | 2023-05-10 | 900   | 1800             |
| SQL Handbook | 2023-12-12 | 900   | 2700             |
| SQL Handbook | 2024-01-30 | 1800  | 4500             |
| SQL Handbook | 2024-04-25 | 900   | 5400             |
| SQL Handbook | 2024-06-18 | 900   | 6300             |
| SQL Handbook | 2024-08-18 | 900   | 7200             |
| SQL Handbook | 2024-09-21 | 1800  | 9000             |
| SQL Handbook | 2024-12-10 | 900   | 9900             |
| Smartphone   | 2023-02-12 | 30000 | 30000            |
| Smartphone   | 2023-07-04 | 30000 | 60000            |
| Smartphone   | 2023-12-05 | 30000 | 90000            |
| Smartphone   | 2024-01-10 | 30000 | 120000           |
| Smartphone   | 2024-05-28 | 30000 | 150000           |
| Smartphone   | 2024-07-09 | 30000 | 180000           |
| Smartphone   | 2024-09-15 | 30000 | 210000           |
| Smartphone   | 2024-11-15 | 30000 | 240000           |
| Study Table  | 2023-04-02 | 12000 | 12000            |
| Study Table  | 2023-10-21 | 12000 | 24000            |
| Study Table  | 2024-05-02 | 12000 | 36000            |
| Study Table  | 2024-11-28 | 12000 | 48000            |
| Study Table  | 2024-12-20 | 12000 | 60000            |
| T-Shirt      | 2023-01-28 | 1800  | 1800             |
| T-Shirt      | 2023-08-30 | 1200  | 3000             |
| T-Shirt      | 2023-12-20 | 1200  | 4200             |
| T-Shirt      | 2024-01-05 | 600   | 4800             |
| T-Shirt      | 2024-02-20 | 1200  | 6000             |
| T-Shirt      | 2024-04-12 | 1200  | 7200             |
| T-Shirt      | 2024-05-12 | 600   | 7800             |
| T-Shirt      | 2024-06-01 | 600   | 8400             |
| T-Shirt      | 2024-07-20 | 600   | 9000             |
| T-Shirt      | 2024-08-10 | 600   | 9600             |
| T-Shirt      | 2024-08-12 | 1800  | 11400            |
| T-Shirt      | 2024-12-12 | 1200  | 12600            |
+--------------+------------+-------+------------------+
```

### 💡 Approach

Aggregate sales per product per day, then `SUM() OVER (PARTITION BY product ORDER BY date)`.

### ✅ Solution (SQL Server)

```sql
WITH daily AS (
    SELECT p.product_name, o.order_date,
           SUM(oi.quantity * oi.unit_price) AS sales
    FROM order_items oi
    JOIN orders   o ON o.order_id   = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.product_name, o.order_date
)
SELECT product_name, order_date, sales,
       SUM(sales) OVER (PARTITION BY product_name ORDER BY order_date) AS cumulative_sales
FROM daily
ORDER BY product_name, order_date;
```

[⬆ Back to contents](#-contents)

---

<a id="q34"></a>

## Q34. Find customers whose latest order amount is greater than their previous order amount.

**Pattern:** `LAG()` + latest row per group

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+-------------------+---------------+-----------------+
| customer_name | latest_order_date | latest_amount | previous_amount |
+---------------+-------------------+---------------+-----------------+
| Amit Sharma   | 2024-12-01        | 60000         | 3500            |
| Chetan Reddy  | 2024-05-20        | 3000          | 1200            |
| Esha Kapoor   | 2024-08-22        | 3500          | 1800            |
| Farah Khan    | 2024-11-05        | 3000          | 2000            |
| Gopal Iyer    | 2023-10-21        | 18000         | 6000            |
| Harsh Vardhan | 2023-12-05        | 30000         | 3800            |
| Isha Malik    | 2024-09-15        | 30000         | 3600            |
| Kiran Desai   | 2024-11-15        | 30000         | 12000           |
| Lata Joshi    | 2024-11-28        | 12000         | 8000            |
| Mohit Gupta   | 2024-12-20        | 12000         | 3000            |
| Nisha Verma   | 2024-08-28        | 60000         | 600             |
| Qasim Ali     | 2024-08-18        | 900           | 800             |
| Sameer Kohli  | 2024-12-05        | 8000          | 3000            |
+---------------+-------------------+---------------+-----------------+
```

### 💡 Approach

In one pass, compute the previous amount with `LAG()` and mark the latest order with `ROW_NUMBER() ... DESC`. Keep the latest row where `amount > previous_amount`.

### ✅ Solution (SQL Server)

```sql
WITH ordered AS (
    SELECT customer_id, order_date, amount,
           LAG(amount) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS previous_amount,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC, order_id DESC) AS rn
    FROM orders
)
SELECT c.customer_name, o.order_date AS latest_order_date,
       o.amount AS latest_amount, o.previous_amount
FROM ordered o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.rn = 1
  AND o.amount > o.previous_amount
ORDER BY c.customer_name;
```

[⬆ Back to contents](#-contents)

---

<a id="q35"></a>

## Q35. Find the total salary expenditure of each department.

**Pattern:** `JOIN` + `SUM`

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+--------------+
| dept_name   | total_salary |
+-------------+--------------+
| Engineering | 1070000      |
| Sales       | 619000       |
| Finance     | 456000       |
| Operations  | 393000       |
| Marketing   | 355000       |
| HR          | 155000       |
+-------------+--------------+
```

### 💡 Approach

Sum salaries per department.

### ✅ Solution (SQL Server)

```sql
SELECT d.dept_name, SUM(e.salary) AS total_salary
FROM employees e
JOIN departments d
    ON e.dept_id = d.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY total_salary DESC;
```

**Change from MySQL:** Same as PostgreSQL; no dialect change needed.

[⬆ Back to contents](#-contents)

---

<a id="q36"></a>

## Q36. Find the percentage of successful (status = 'Completed') orders out of all orders.

**Pattern:** Conditional aggregation ratio

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+--------------+------------------+-------------+
| total_orders | completed_orders | success_pct |
+--------------+------------------+-------------+
| 80           | 71               | 88.75       |
+--------------+------------------+-------------+
```

### 💡 Approach

Count all orders and count completed ones with `COUNT(CASE WHEN ... THEN 1 END)`. Divide and round.

### ✅ Solution (SQL Server)

```sql
SELECT
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN status = 'Completed' THEN 1 END) AS completed_orders,
    CAST(ROUND(COUNT(CASE WHEN status = 'Completed' THEN 1 END) * 100.0 / COUNT(*), 2) AS DECIMAL(5, 2)) AS success_pct
FROM orders;
```

**Change from MySQL:** Multiplies by 100.0 before dividing to avoid integer division and casts to DECIMAL(5,2).

[⬆ Back to contents](#-contents)

---

<a id="q37"></a>

## Q37. Find the Nth-highest distinct salary in the company (use N = 5).

**Pattern:** Nth highest distinct

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+----------------------+
| fifth_highest_salary |
+----------------------+
| 130000               |
+----------------------+
```

### 💡 Approach

Same idea as Q1 and Q9 with N = 5.

### ✅ Solution (SQL Server)

```sql
SELECT DISTINCT salary AS fifth_highest_salary
FROM (
    SELECT *,
           DENSE_RANK() OVER (ORDER BY salary DESC) AS ranking
    FROM employees
) t
WHERE ranking = 5;
```

[⬆ Back to contents](#-contents)

---

<a id="q38"></a>

## Q38. Find customers who registered but never made a purchase.

**Pattern:** Anti-join

**Tables**

```text
Tables: customers (customer_id, customer_name, region, signup_date)
        orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+-------------+---------------+-------------+
| customer_id | customer_name | signup_date |
+-------------+---------------+-------------+
| 15          | Om Prakash    | 2024-04-18  |
| 18          | Ritu Chawla   | 2024-09-10  |
| 20          | Tara Bose     | 2024-11-20  |
+-------------+---------------+-------------+
```

### 💡 Approach

Same as Q2, plus `signup_date`.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_id, c.customer_name, c.signup_date
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q39"></a>

## Q39. Find the longest streak of consecutive purchase days for each customer who has ordered.

**Pattern:** Gaps and islands

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+---------------------+
| customer_name | longest_streak_days |
+---------------+---------------------+
| Bhavna Patel  | 4                   |
| Amit Sharma   | 2                   |
| Sameer Kohli  | 2                   |
| Chetan Reddy  | 1                   |
| Divya Nair    | 1                   |
| Esha Kapoor   | 1                   |
| Farah Khan    | 1                   |
| Gopal Iyer    | 1                   |
| Harsh Vardhan | 1                   |
| Isha Malik    | 1                   |
| Jatin Arora   | 1                   |
| Kiran Desai   | 1                   |
| Lata Joshi    | 1                   |
| Mohit Gupta   | 1                   |
| Nisha Verma   | 1                   |
| Pallavi Singh | 1                   |
| Qasim Ali     | 1                   |
+---------------+---------------------+
```

### 💡 Approach

Take distinct order dates per customer, number them with `ROW_NUMBER()`, and subtract that number (in days) from the date. Dates in an unbroken run all get the same anchor date. Count rows per anchor and take the longest run per customer.

### ✅ Solution (SQL Server)

```sql
WITH customer_orders AS (
    SELECT c.customer_id, c.customer_name, o.order_date
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
),
customer_unique AS (
    SELECT DISTINCT customer_id, customer_name, order_date
    FROM customer_orders
),
customer_ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS ranking
    FROM customer_unique
),
streak_groups AS (
    SELECT *,
           DATEADD(day, -CAST(ranking AS INT), order_date) AS date_group
    FROM customer_ranked
),
customer_streaks AS (
    SELECT customer_id, customer_name, COUNT(*) AS longest_streak
    FROM streak_groups
    GROUP BY customer_id, customer_name, date_group
),
customer_longest_streak AS (
    SELECT customer_id, customer_name, MAX(longest_streak) AS longest_streak_days
    FROM customer_streaks
    GROUP BY customer_id, customer_name
)
SELECT customer_name, longest_streak_days
FROM customer_longest_streak
ORDER BY longest_streak_days DESC, customer_name;
```

**Change from MySQL:** DATE_SUB(order_date, INTERVAL ranking DAY) becomes DATEADD(day, -ranking, order_date).

[⬆ Back to contents](#-contents)

---

<a id="q40"></a>

## Q40. Find the first and last order date for each customer.

**Pattern:** `MIN` / `MAX` per group

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+------------------+-----------------+
| customer_name | first_order_date | last_order_date |
+---------------+------------------+-----------------+
| Amit Sharma   | 2023-01-15       | 2024-12-01      |
| Bhavna Patel  | 2023-01-28       | 2024-12-10      |
| Chetan Reddy  | 2023-02-12       | 2024-05-20      |
| Divya Nair    | 2023-03-05       | 2024-09-21      |
| Esha Kapoor   | 2023-03-20       | 2024-08-22      |
| Farah Khan    | 2023-05-10       | 2024-11-05      |
| Gopal Iyer    | 2023-06-20       | 2023-10-21      |
| Harsh Vardhan | 2023-08-15       | 2023-12-05      |
| Isha Malik    | 2023-09-20       | 2024-09-15      |
| Jatin Arora   | 2023-11-25       | 2023-12-12      |
| Kiran Desai   | 2024-01-10       | 2024-11-15      |
| Lata Joshi    | 2024-01-30       | 2024-11-28      |
| Mohit Gupta   | 2024-02-16       | 2024-12-20      |
| Nisha Verma   | 2024-03-20       | 2024-08-28      |
| Pallavi Singh | 2024-05-28       | 2024-12-12      |
| Qasim Ali     | 2024-07-20       | 2024-08-18      |
| Sameer Kohli  | 2024-10-20       | 2024-12-05      |
+---------------+------------------+-----------------+
```

### 💡 Approach

Group orders by customer and take `MIN` and `MAX` of `order_date`.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_name, MIN(o.order_date) AS first_order_date, MAX(o.order_date) AS last_order_date
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY c.customer_name;
```

**Change from MySQL:** Same as PostgreSQL; no dialect change needed.

[⬆ Back to contents](#-contents)

---

<a id="q41"></a>

## Q41. Find employees whose salary is higher than their department's average salary.

**Pattern:** Compare to group average: `AVG() OVER`

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+--------+-----------------+
| dept_name   | emp_name        | salary | dept_avg_salary |
+-------------+-----------------+--------+-----------------+
| Engineering | Ishaan Malhotra | 185000 | 133750.00       |
| Engineering | Priya Sharma    | 180000 | 133750.00       |
| Engineering | Aman Verma      | 150000 | 133750.00       |
| Engineering | Rohan Das       | 150000 | 133750.00       |
| Finance     | Meera Iyer      | 130000 | 114000.00       |
| Finance     | Suresh Pandey   | 130000 | 114000.00       |
| HR          | Sanjay Rao      | 95000  | 77500.00        |
| Marketing   | Neha Gupta      | 110000 | 88750.00        |
| Marketing   | Aditya Narayan  | 90000  | 88750.00        |
| Marketing   | Simran Kaur     | 90000  | 88750.00        |
| Operations  | Vikram Mehta    | 250000 | 131000.00       |
| Sales       | Anjali Sen      | 125000 | 88428.57        |
| Sales       | Arjun Nair      | 120000 | 88428.57        |
+-------------+-----------------+--------+-----------------+
```

### 💡 Approach

`AVG(salary) OVER (PARTITION BY dept_id)` puts the department average on every row, so you can compare without a self-join or correlated subquery.

### ✅ Solution (SQL Server)

```sql
WITH employees_department AS (
    SELECT d.dept_name, d.dept_id, e.emp_name, e.salary
    FROM employees e
    JOIN departments d
        ON e.dept_id = d.dept_id
),
average_department_salary AS (
    SELECT *,
           CAST(ROUND(AVG(CAST(salary AS DECIMAL(12, 2))) OVER (PARTITION BY dept_id), 2) AS DECIMAL(12, 2)) AS dept_avg_salary
    FROM employees_department
)
SELECT dept_name, emp_name, salary, dept_avg_salary
FROM average_department_salary
WHERE salary > dept_avg_salary
ORDER BY dept_name, salary DESC, emp_name;
```

**Change from MySQL:** Salary is cast to DECIMAL before AVG (integer AVG truncates) and the result is cast to DECIMAL(12,2).

[⬆ Back to contents](#-contents)

---

<a id="q42"></a>

## Q42. Find the top 5 customers based on their total purchase amount.

**Pattern:** Top-N with `ORDER BY` + `LIMIT`

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+--------------+
| customer_name | total_amount |
+---------------+--------------+
| Amit Sharma   | 220800       |
| Chetan Reddy  | 105700       |
| Bhavna Patel  | 83800        |
| Mohit Gupta   | 76800        |
| Kiran Desai   | 73200        |
+---------------+--------------+
```

### 💡 Approach

Sum spending per customer, sort descending, take 5.

### ✅ Solution (SQL Server)

```sql
SELECT TOP (5) c.customer_name, SUM(o.amount) AS total_amount
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_amount DESC;
```

**Change from MySQL:** LIMIT 5 becomes SELECT TOP (5).

[⬆ Back to contents](#-contents)

---

<a id="q43"></a>

## Q43. Find the difference between each employee's salary and the highest salary in their department.

**Pattern:** `MAX() OVER` per group

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+--------+-----------------+---------------+
| dept_name   | emp_name        | salary | dept_max_salary | diff_from_max |
+-------------+-----------------+--------+-----------------+---------------+
| Engineering | Ishaan Malhotra | 185000 | 185000          | 0             |
| Engineering | Priya Sharma    | 180000 | 185000          | 5000          |
| Engineering | Aman Verma      | 150000 | 185000          | 35000         |
| Engineering | Rohan Das       | 150000 | 185000          | 35000         |
| Engineering | Kavya Reddy     | 120000 | 185000          | 65000         |
| Engineering | Sneha Joshi     | 120000 | 185000          | 65000         |
| Engineering | Karan Singh     | 95000  | 185000          | 90000         |
| Engineering | Tanya Kapoor    | 70000  | 185000          | 115000        |
| Finance     | Meera Iyer      | 130000 | 130000          | 0             |
| Finance     | Suresh Pandey   | 130000 | 130000          | 0             |
| Finance     | Divya Rao       | 98000  | 130000          | 32000         |
| Finance     | Harish Kulkarni | 98000  | 130000          | 32000         |
| HR          | Sanjay Rao      | 95000  | 95000           | 0             |
| HR          | Lakshmi Menon   | 60000  | 95000           | 35000         |
| Marketing   | Neha Gupta      | 110000 | 110000          | 0             |
| Marketing   | Aditya Narayan  | 90000  | 110000          | 20000         |
| Marketing   | Simran Kaur     | 90000  | 110000          | 20000         |
| Marketing   | Varun Bhatia    | 65000  | 110000          | 45000         |
| Operations  | Vikram Mehta    | 250000 | 250000          | 0             |
| Operations  | Manoj Tiwari    | 75000  | 250000          | 175000        |
| Operations  | Rekha Saxena    | 68000  | 250000          | 182000        |
| Sales       | Anjali Sen      | 125000 | 125000          | 0             |
| Sales       | Arjun Nair      | 120000 | 125000          | 5000          |
| Sales       | Deepak Yadav    | 85000  | 125000          | 40000         |
| Sales       | Rahul Bose      | 85000  | 125000          | 40000         |
| Sales       | Farhan Ali      | 72000  | 125000          | 53000         |
| Sales       | Pooja Pillai    | 72000  | 125000          | 53000         |
| Sales       | Nikhil Jain     | 60000  | 125000          | 65000         |
+-------------+-----------------+--------+-----------------+---------------+
```

### 💡 Approach

`MAX(salary) OVER (PARTITION BY dept_id)` gives the top salary on every row. Subtract.

### ✅ Solution (SQL Server)

```sql
WITH employee_department AS (
    SELECT d.dept_id, d.dept_name, e.emp_name, e.salary
    FROM employees e
    JOIN departments d
        ON e.dept_id = d.dept_id
),
department_highest_salary AS (
    SELECT *,
           MAX(salary) OVER (PARTITION BY dept_id) AS dept_max_salary
    FROM employee_department
)
SELECT dept_name, emp_name, salary, dept_max_salary,
       (dept_max_salary - salary) AS diff_from_max
FROM department_highest_salary
ORDER BY dept_name, diff_from_max, emp_name;
```

**Change from MySQL:** Same as PostgreSQL; no dialect change needed.

[⬆ Back to contents](#-contents)

---

<a id="q44"></a>

## Q44. Find customers who made their second purchase within 7 days of their first purchase.

**Pattern:** Pivot first and second row

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+----------------+-----------------+--------------+
| customer_name | first_purchase | second_purchase | days_between |
+---------------+----------------+-----------------+--------------+
| Divya Nair    | 2023-03-05     | 2023-03-09      | 4            |
| Qasim Ali     | 2024-07-20     | 2024-07-25      | 5            |
| Sameer Kohli  | 2024-10-20     | 2024-10-21      | 1            |
+---------------+----------------+-----------------+--------------+
```

### 💡 Approach

Number orders per customer, pivot rows 1 and 2 into columns with `MAX(CASE ...)`, and keep gaps of 7 days or less.

### ✅ Solution (SQL Server)

```sql
WITH customers_orders AS (
    SELECT c.customer_id, c.customer_name, o.order_date
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
),
customer_ranking AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date) AS ranking
    FROM customers_orders
),
customer_purchase AS (
    SELECT customer_id, customer_name,
           MAX(CASE WHEN ranking = 1 THEN order_date END) AS first_purchase,
           MAX(CASE WHEN ranking = 2 THEN order_date END) AS second_purchase
    FROM customer_ranking
    GROUP BY customer_id, customer_name
)
SELECT customer_name, first_purchase, second_purchase,
       DATEDIFF(day, first_purchase, second_purchase) AS days_between
FROM customer_purchase
WHERE DATEDIFF(day, first_purchase, second_purchase) <= 7
ORDER BY customer_name;
```

**Change from MySQL:** DATEDIFF(b, a) becomes DATEDIFF(day, a, b) and the column is named days_between.

[⬆ Back to contents](#-contents)

---

<a id="q45"></a>

## Q45. Find departments that do not have any employees.

**Pattern:** Anti-join

**Tables**

```text
Tables: departments (dept_id, dept_name, location)
        employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+---------+-----------+
| dept_id | dept_name |
+---------+-----------+
| 7       | Legal     |
| 8       | Research  |
+---------+-----------+
```

### 💡 Approach

Departments with no matching employee.

### ✅ Solution (SQL Server)

```sql
SELECT d.dept_id, d.dept_name
FROM departments d
LEFT JOIN employees e
    ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL
ORDER BY d.dept_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q46"></a>

## Q46. Calculate a 3-month moving average of monthly sales (current month + 2 previous months).

**Pattern:** Moving average: `ROWS BETWEEN 2 PRECEDING`

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+-------+---------------+
| month   | sales | moving_avg_3m |
+---------+-------+---------------+
| 2023-01 | 63600 | 63600.00      |
| 2023-02 | 36000 | 49800.00      |
| 2023-03 | 10000 | 36533.33      |
| 2023-04 | 13600 | 19866.67      |
| 2023-05 | 5500  | 9700.00       |
| 2023-06 | 6000  | 8366.67       |
| 2023-07 | 30000 | 13833.33      |
| 2023-08 | 5000  | 13666.67      |
| 2023-09 | 63600 | 32866.67      |
| 2023-10 | 26000 | 31533.33      |
| 2023-11 | 67000 | 52200.00      |
| 2023-12 | 36900 | 43300.00      |
| 2024-01 | 32400 | 45433.33      |
| 2024-02 | 66000 | 45100.00      |
| 2024-03 | 18800 | 39066.67      |
| 2024-04 | 5600  | 30133.33      |
| 2024-05 | 47400 | 23933.33      |
| 2024-06 | 9000  | 20666.67      |
| 2024-07 | 44200 | 33533.33      |
| 2024-08 | 66800 | 40000.00      |
| 2024-09 | 34800 | 48600.00      |
| 2024-10 | 67800 | 56466.67      |
| 2024-11 | 48500 | 50366.67      |
| 2024-12 | 82100 | 66133.33      |
+---------+-------+---------------+
```

### 💡 Approach

Monthly sales, then `AVG() OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)`. The first two months average over fewer rows, which is what the expected output shows.

### ✅ Solution (SQL Server)

```sql
WITH monthly_sales AS (
    SELECT FORMAT(order_date, 'yyyy-MM') AS month, SUM(amount) AS sales
    FROM orders
    GROUP BY FORMAT(order_date, 'yyyy-MM')
)
SELECT month, sales,
       CAST(ROUND(AVG(CAST(sales AS DECIMAL(14, 2))) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS DECIMAL(14, 2)) AS moving_avg_3m
FROM monthly_sales
ORDER BY month;
```

**Change from MySQL:** DATE_FORMAT becomes FORMAT(d,'yyyy-MM'); sales is cast to DECIMAL before AVG and the result cast to DECIMAL(14,2).

[⬆ Back to contents](#-contents)

---

<a id="q47"></a>

## Q47. Find the percentage of employees belonging to each department (employees with no department shown as 'Unassigned').

**Pattern:** `LEFT JOIN` + `COALESCE` + share of total

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------+------------------+
| department  | employees | pct_of_employees |
+-------------+-----------+------------------+
| Engineering | 8         | 26.67            |
| Sales       | 7         | 23.33            |
| Finance     | 4         | 13.33            |
| Marketing   | 4         | 13.33            |
| Operations  | 3         | 10.00            |
| HR          | 2         | 6.67             |
| Unassigned  | 2         | 6.67             |
+-------------+-----------+------------------+
```

### 💡 Approach

Start from employees and `LEFT JOIN` departments so employees with no department stay. Label them with `COALESCE(dept_name, 'Unassigned')`, count, and divide by `SUM() OVER ()`.

### ✅ Solution (SQL Server)

```sql
WITH employees_department_count AS (
    SELECT COALESCE(d.dept_name, 'Unassigned') AS department, COUNT(*) AS employees
    FROM employees e
    LEFT JOIN departments d
        ON e.dept_id = d.dept_id
    GROUP BY COALESCE(d.dept_name, 'Unassigned')
)
SELECT department, employees,
       CAST(ROUND(employees * 100.0 / SUM(employees) OVER (), 2) AS DECIMAL(5, 2)) AS pct_of_employees
FROM employees_department_count
ORDER BY employees DESC, department;
```

**Change from MySQL:** Multiplies by 100.0 before dividing to avoid integer division and casts to DECIMAL(5,2).

[⬆ Back to contents](#-contents)

---

<a id="q48"></a>

## Q48. Find products whose price is higher than the average price of their category.

**Pattern:** Compare to group average

**Tables**

```text
Table: products (product_id, product_name, category, price)
```

**Expected Output**

```text
+--------------+-------------+-------+--------------------+
| product_name | category    | price | category_avg_price |
+--------------+-------------+-------+--------------------+
| Python Guide | Books       | 1100  | 1000.00            |
| Jacket       | Clothing    | 3500  | 1966.67            |
| Laptop       | Electronics | 60000 | 21760.00           |
| Smartphone   | Electronics | 30000 | 21760.00           |
| Sofa         | Furniture   | 45000 | 17750.00           |
+--------------+-------------+-------+--------------------+
```

### 💡 Approach

`AVG(price) OVER (PARTITION BY category)` then keep products above it.

### ✅ Solution (SQL Server)

```sql
SELECT product_name, category, price, category_avg_price
FROM (
    SELECT *,
           CAST(ROUND(AVG(CAST(price AS DECIMAL(12, 2))) OVER (PARTITION BY category), 2) AS DECIMAL(12, 2)) AS category_avg_price
    FROM products
) t
WHERE price > category_avg_price
ORDER BY category, price DESC;
```

**Change from MySQL:** Price is cast to DECIMAL before AVG (integer AVG truncates) and the result is cast to DECIMAL(12,2).

[⬆ Back to contents](#-contents)

---

<a id="q49"></a>

## Q49. Find the number of employees hired in each year.

**Pattern:** `GROUP BY YEAR()`

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+-----------+-----------------+
| hire_year | employees_hired |
+-----------+-----------------+
| 2015      | 2               |
| 2016      | 3               |
| 2017      | 2               |
| 2018      | 3               |
| 2019      | 4               |
| 2020      | 4               |
| 2021      | 3               |
| 2022      | 3               |
| 2023      | 1               |
| 2024      | 5               |
+-----------+-----------------+
```

### 💡 Approach

Group employees by `YEAR(hire_date)` and count.

### ✅ Solution (SQL Server)

```sql
SELECT YEAR(hire_date) AS hire_year, COUNT(*) AS employees_hired
FROM employees
GROUP BY YEAR(hire_date)
ORDER BY hire_year;
```

[⬆ Back to contents](#-contents)

---

<a id="q50"></a>

## Q50. Find customers who purchased all products from the 'Books' category.

**Pattern:** Relational division

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+-------------+---------------+
| customer_id | customer_name |
+-------------+---------------+
| 1           | Amit Sharma   |
| 2           | Bhavna Patel  |
| 4           | Divya Nair    |
| 6           | Farah Khan    |
| 12          | Lata Joshi    |
+-------------+---------------+
```

### 💡 Approach

Count the distinct Books products each customer bought and compare to the total number of Books products.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_id, c.customer_name
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE p.category = 'Books'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT p.product_id) = (
    SELECT COUNT(*)
    FROM products
    WHERE category = 'Books'
)
ORDER BY c.customer_id;
```

**Change from MySQL:** Same as PostgreSQL; no dialect change needed.

[⬆ Back to contents](#-contents)

---

<a id="q51"></a>

## Q51. Find the top 2 salaries in each department, including ties (use RANK).

**Pattern:** `RANK()` vs `DENSE_RANK()`

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+--------+-------------+
| dept_name   | emp_name        | salary | salary_rank |
+-------------+-----------------+--------+-------------+
| Engineering | Ishaan Malhotra | 185000 | 1           |
| Engineering | Priya Sharma    | 180000 | 2           |
| Finance     | Meera Iyer      | 130000 | 1           |
| Finance     | Suresh Pandey   | 130000 | 1           |
| HR          | Sanjay Rao      | 95000  | 1           |
| HR          | Lakshmi Menon   | 60000  | 2           |
| Marketing   | Neha Gupta      | 110000 | 1           |
| Marketing   | Aditya Narayan  | 90000  | 2           |
| Marketing   | Simran Kaur     | 90000  | 2           |
| Operations  | Vikram Mehta    | 250000 | 1           |
| Operations  | Manoj Tiwari    | 75000  | 2           |
| Sales       | Anjali Sen      | 125000 | 1           |
| Sales       | Arjun Nair      | 120000 | 2           |
+-------------+-----------------+--------+-------------+
```

### 💡 Approach

The question says to use `RANK()`. With `RANK()`, ties share a rank and the next rank is skipped: Finance has two people at 130000 (rank 1, 1), so the next salary gets rank 3 and is excluded.

### ✅ Solution (SQL Server)

```sql
SELECT dept_name, emp_name, salary, salary_rank
FROM (
    SELECT d.dept_name, e.emp_name, e.salary,
           RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS salary_rank
    FROM employees e
    JOIN departments d ON d.dept_id = e.dept_id
) t
WHERE salary_rank <= 2
ORDER BY dept_name, salary_rank, emp_name;
```

[⬆ Back to contents](#-contents)

---

<a id="q52"></a>

## Q52. Find the total number of unique customers who placed orders each month.

**Pattern:** `COUNT(DISTINCT)` per month

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+------------------+
| month   | unique_customers |
+---------+------------------+
| 2023-01 | 2                |
| 2023-02 | 2                |
| 2023-03 | 2                |
| 2023-04 | 2                |
| 2023-05 | 2                |
| 2023-06 | 1                |
| 2023-07 | 1                |
| 2023-08 | 2                |
| 2023-09 | 2                |
| 2023-10 | 2                |
| 2023-11 | 2                |
| 2023-12 | 4                |
| 2024-01 | 3                |
| 2024-02 | 4                |
| 2024-03 | 5                |
| 2024-04 | 3                |
| 2024-05 | 5                |
| 2024-06 | 4                |
| 2024-07 | 4                |
| 2024-08 | 5                |
| 2024-09 | 3                |
| 2024-10 | 3                |
| 2024-11 | 4                |
| 2024-12 | 5                |
+---------+------------------+
```

### 💡 Approach

Group by month and count distinct customers.

### ✅ Solution (SQL Server)

```sql
SELECT CONVERT(char(7), order_date, 23) AS month, COUNT(DISTINCT customer_id) AS unique_customers
FROM orders
GROUP BY CONVERT(char(7), order_date, 23)
ORDER BY CONVERT(char(7), order_date, 23);
```

**Change from MySQL:** DATE_FORMAT(order_date, '%Y-%m') becomes CONVERT(char(7), order_date, 23).

[⬆ Back to contents](#-contents)

---

<a id="q53"></a>

## Q53. Find employees who have the same hire date.

**Pattern:** Duplicates by a column

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+--------------+------------+
| emp_name     | hire_date  |
+--------------+------------+
| Farhan Ali   | 2022-08-08 |
| Pooja Pillai | 2022-08-08 |
+--------------+------------+
```

### 💡 Approach

Find hire dates shared by more than one employee and list those employees. `COUNT(*) OVER (PARTITION BY hire_date)` does it in one pass.

### ✅ Solution (SQL Server)

```sql
SELECT emp_name, hire_date
FROM (
    SELECT emp_name, hire_date,
           COUNT(*) OVER (PARTITION BY hire_date) AS same_day_hires
    FROM employees
) t
WHERE same_day_hires > 1
ORDER BY hire_date, emp_name;
```

[⬆ Back to contents](#-contents)

---

<a id="q54"></a>

## Q54. Find customers who have not made a purchase in the last 90 days (no order on or after 2024-10-02). Include customers who never ordered.

**Pattern:** Anti-join with a date condition

**Tables**

```text
Tables: customers (customer_id, customer_name, region, signup_date)
        orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+-------------+---------------+-----------------+
| customer_id | customer_name | last_order_date |
+-------------+---------------+-----------------+
| 3           | Chetan Reddy  | 2024-05-20      |
| 4           | Divya Nair    | 2024-09-21      |
| 5           | Esha Kapoor   | 2024-08-22      |
| 7           | Gopal Iyer    | 2023-10-21      |
| 8           | Harsh Vardhan | 2023-12-05      |
| 9           | Isha Malik    | 2024-09-15      |
| 10          | Jatin Arora   | 2023-12-12      |
| 14          | Nisha Verma   | 2024-08-28      |
| 15          | Om Prakash    | NULL            |
| 17          | Qasim Ali     | 2024-08-18      |
| 18          | Ritu Chawla   | NULL            |
| 20          | Tara Bose     | NULL            |
+-------------+---------------+-----------------+
```

### 💡 Approach

Group every customer's orders (with `LEFT JOIN`) and keep those whose last order is before 2024-10-02 or who never ordered.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_id, c.customer_name, MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING MAX(o.order_date) IS NULL
    OR MAX(o.order_date) < '2024-10-02'
ORDER BY c.customer_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q55"></a>

## Q55. Calculate daily sales and a running total that resets at the start of every month.

**Pattern:** Running total that resets: `PARTITION BY month`

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+------------+-------------+---------------------+
| order_date | daily_sales | month_to_date_sales |
+------------+-------------+---------------------+
| 2023-01-15 | 60000       | 60000               |
| 2023-01-28 | 3600        | 63600               |
| 2023-02-12 | 30000       | 30000               |
| 2023-02-20 | 6000        | 36000               |
| 2023-03-05 | 900         | 900                 |
| 2023-03-09 | 1100        | 2000                |
| 2023-03-20 | 8000        | 10000               |
| 2023-04-02 | 12000       | 12000               |
| 2023-04-18 | 1600        | 13600               |
| 2023-05-10 | 2000        | 2000                |
| 2023-05-25 | 3500        | 5500                |
| 2023-06-20 | 6000        | 6000                |
| 2023-07-04 | 30000       | 30000               |
| 2023-08-15 | 3800        | 3800                |
| 2023-08-30 | 1200        | 5000                |
| 2023-09-12 | 60000       | 60000               |
| 2023-09-20 | 3600        | 63600               |
| 2023-10-08 | 8000        | 8000                |
| 2023-10-21 | 18000       | 26000               |
| 2023-11-11 | 60000       | 60000               |
| 2023-11-25 | 7000        | 67000               |
| 2023-12-05 | 30000       | 30000               |
| 2023-12-12 | 900         | 30900               |
| 2023-12-20 | 3000        | 33900               |
| 2023-12-28 | 3000        | 36900               |
| 2024-01-05 | 600         | 600                 |
| 2024-01-10 | 30000       | 30600               |
| 2024-01-30 | 1800        | 32400               |
| 2024-02-03 | 3000        | 3000                |
| 2024-02-16 | 60000       | 63000               |
| 2024-02-20 | 1200        | 64200               |
| 2024-02-22 | 1800        | 66000               |
| 2024-03-08 | 1100        | 1100                |
| 2024-03-10 | 800         | 1900                |
| 2024-03-11 | 1100        | 3000                |
| 2024-03-15 | 8000        | 11000               |
| 2024-03-20 | 6000        | 17000               |
| 2024-03-25 | 1800        | 18800               |
| 2024-04-07 | 3500        | 3500                |
| 2024-04-12 | 1200        | 4700                |
| 2024-04-25 | 900         | 5600                |
| 2024-05-02 | 12000       | 12000               |
| 2024-05-12 | 600         | 12600               |
| 2024-05-14 | 1800        | 14400               |
| 2024-05-20 | 3000        | 17400               |
| 2024-05-28 | 30000       | 47400               |
| 2024-06-01 | 600         | 600                 |
| 2024-06-02 | 800         | 1400                |
| 2024-06-03 | 1100        | 2500                |
| 2024-06-04 | 3000        | 5500                |
| 2024-06-15 | 800         | 6300                |
| 2024-06-18 | 900         | 7200                |
| 2024-06-25 | 1800        | 9000                |
| 2024-07-03 | 8000        | 8000                |
| 2024-07-09 | 30000       | 38000               |
| 2024-07-15 | 3000        | 41000               |
| 2024-07-20 | 2400        | 43400               |
| 2024-07-25 | 800         | 44200               |
| 2024-08-10 | 600         | 600                 |
| 2024-08-12 | 1800        | 2400                |
| 2024-08-18 | 900         | 3300                |
| 2024-08-22 | 3500        | 6800                |
| 2024-08-28 | 60000       | 66800               |
| 2024-09-06 | 3000        | 3000                |
| 2024-09-15 | 30000       | 33000               |
| 2024-09-21 | 1800        | 34800               |
| 2024-10-03 | 2200        | 2200                |
| 2024-10-10 | 1800        | 4000                |
| 2024-10-20 | 60800       | 64800               |
| 2024-10-21 | 3000        | 67800               |
| 2024-11-02 | 3500        | 3500                |
| 2024-11-05 | 3000        | 6500                |
| 2024-11-15 | 30000       | 36500               |
| 2024-11-28 | 12000       | 48500               |
| 2024-12-01 | 60000       | 60000               |
| 2024-12-05 | 8000        | 68000               |
| 2024-12-10 | 900         | 68900               |
| 2024-12-12 | 1200        | 70100               |
| 2024-12-20 | 12000       | 82100               |
+------------+-------------+---------------------+
```

### 💡 Approach

Daily sales first, then `SUM() OVER (PARTITION BY month ORDER BY order_date)`. The partition is what makes the total reset each month.

### ✅ Solution (SQL Server)

```sql
WITH daily_sales AS (
    SELECT CAST(order_date AS DATE) AS order_date, SUM(amount) AS daily_sales
    FROM orders
    GROUP BY CAST(order_date AS DATE)
)
SELECT order_date, daily_sales,
       SUM(daily_sales) OVER (PARTITION BY CONVERT(char(7), order_date, 23) ORDER BY order_date
                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS month_to_date_sales
FROM daily_sales
ORDER BY order_date;
```

**Change from MySQL:** DATE(order_date) becomes CAST(order_date AS DATE), DATE_FORMAT becomes CONVERT(char(7), order_date, 23), and an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q56"></a>

## Q56. Find the difference between the current month's sales and the previous month's sales.

**Pattern:** `LAG()` difference

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+-------+------------------+------------+
| month   | sales | prev_month_sales | difference |
+---------+-------+------------------+------------+
| 2023-01 | 63600 | NULL             | NULL       |
| 2023-02 | 36000 | 63600            | -27600     |
| 2023-03 | 10000 | 36000            | -26000     |
| 2023-04 | 13600 | 10000            | 3600       |
| 2023-05 | 5500  | 13600            | -8100      |
| 2023-06 | 6000  | 5500             | 500        |
| 2023-07 | 30000 | 6000             | 24000      |
| 2023-08 | 5000  | 30000            | -25000     |
| 2023-09 | 63600 | 5000             | 58600      |
| 2023-10 | 26000 | 63600            | -37600     |
| 2023-11 | 67000 | 26000            | 41000      |
| 2023-12 | 36900 | 67000            | -30100     |
| 2024-01 | 32400 | 36900            | -4500      |
| 2024-02 | 66000 | 32400            | 33600      |
| 2024-03 | 18800 | 66000            | -47200     |
| 2024-04 | 5600  | 18800            | -13200     |
| 2024-05 | 47400 | 5600             | 41800      |
| 2024-06 | 9000  | 47400            | -38400     |
| 2024-07 | 44200 | 9000             | 35200      |
| 2024-08 | 66800 | 44200            | 22600      |
| 2024-09 | 34800 | 66800            | -32000     |
| 2024-10 | 67800 | 34800            | 33000      |
| 2024-11 | 48500 | 67800            | -19300     |
| 2024-12 | 82100 | 48500            | 33600      |
+---------+-------+------------------+------------+
```

### 💡 Approach

Monthly sales, `LAG()` for the previous month, subtract.

### ✅ Solution (SQL Server)

```sql
WITH monthly_sales AS (
    SELECT CONVERT(char(7), order_date, 23) AS month, SUM(amount) AS total_sales_month
    FROM orders
    GROUP BY CONVERT(char(7), order_date, 23)
)
SELECT month, total_sales_month AS sales, prev_month_sales,
       (total_sales_month - prev_month_sales) AS difference
FROM (
    SELECT *,
           LAG(total_sales_month) OVER (ORDER BY month) AS prev_month_sales
    FROM monthly_sales
) t
ORDER BY month;
```

**Change from MySQL:** DATE_FORMAT becomes CONVERT(char(7), order_date, 23); the LAG column is named prev_month_sales to match the expected output and an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q57"></a>

## Q57. Find the employee who has the longest tenure in each department (tenure as of 2024-12-31).

**Pattern:** Top-1 per group by a computed value

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+------------+-------------+
| dept_name   | emp_name        | hire_date  | tenure_days |
+-------------+-----------------+------------+-------------+
| Engineering | Ishaan Malhotra | 2015-05-20 | 3513        |
| Finance     | Suresh Pandey   | 2016-02-01 | 3256        |
| HR          | Sanjay Rao      | 2016-08-11 | 3064        |
| Marketing   | Neha Gupta      | 2018-02-20 | 2506        |
| Operations  | Vikram Mehta    | 2015-01-10 | 3643        |
| Sales       | Arjun Nair      | 2017-06-01 | 2770        |
+-------------+-----------------+------------+-------------+
```

### 💡 Approach

Tenure = `DATEDIFF('2024-12-31', hire_date)`. The longest tenure is simply the earliest hire date in each department.

### ✅ Solution (SQL Server)

```sql
WITH employee_tenure_days AS (
    SELECT d.dept_name, e.emp_name, e.hire_date, DATEDIFF(day, e.hire_date, '2024-12-31') AS tenure_days
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
),
employee_tenure_ranking AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY dept_name ORDER BY tenure_days DESC) AS ranking
    FROM employee_tenure_days
)
SELECT dept_name, emp_name, hire_date, tenure_days
FROM employee_tenure_ranking
WHERE ranking = 1
ORDER BY dept_name;
```

**Change from MySQL:** DATEDIFF('2024-12-31', hire_date) becomes DATEDIFF(day, hire_date, '2024-12-31'), and an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q58"></a>

## Q58. Find orders where the order amount is greater than the average order amount of that customer.

**Pattern:** Compare to per-customer average

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+-------------+----------+------------+--------+--------------+
| customer_id | order_id | order_date | amount | customer_avg |
+-------------+----------+------------+--------+--------------+
| 1           | 1001     | 2023-01-15 | 60000  | 11621.05     |
| 1           | 1014     | 2023-07-04 | 30000  | 11621.05     |
| 1           | 1059     | 2024-07-09 | 30000  | 11621.05     |
| 1           | 1080     | 2024-12-01 | 60000  | 11621.05     |
| 2           | 1008     | 2023-04-02 | 12000  | 9311.11      |
| 2           | 1017     | 2023-09-12 | 60000  | 9311.11      |
| 3           | 1003     | 2023-02-12 | 30000  | 17616.67     |
| 3           | 1021     | 2023-11-11 | 60000  | 17616.67     |
| 4           | 1026     | 2023-12-28 | 3000   | 1360.00      |
| 5           | 1007     | 2023-03-20 | 8000   | 3080.00      |
| 5           | 1066     | 2024-08-22 | 3500   | 3080.00      |
| 6           | 1077     | 2024-11-05 | 3000   | 2500.00      |
| 7           | 1020     | 2023-10-21 | 18000  | 12000.00     |
| 8           | 1023     | 2023-12-05 | 30000  | 16900.00     |
| 9           | 1069     | 2024-09-15 | 30000  | 16800.00     |
| 10          | 1022     | 2023-11-25 | 7000   | 3950.00      |
| 11          | 1030     | 2024-01-10 | 30000  | 18300.00     |
| 11          | 1078     | 2024-11-15 | 30000  | 18300.00     |
| 12          | 1058     | 2024-07-03 | 8000   | 5725.00      |
| 12          | 1079     | 2024-11-28 | 12000  | 5725.00      |
| 13          | 1033     | 2024-02-16 | 60000  | 19200.00     |
| 14          | 1067     | 2024-08-28 | 60000  | 22200.00     |
| 16          | 1049     | 2024-05-28 | 30000  | 6880.00      |
| 17          | 1061     | 2024-07-20 | 2400   | 1366.67      |
| 19          | 1074     | 2024-10-20 | 60800  | 23933.33     |
+-------------+----------+------------+--------+--------------+
```

### 💡 Approach

`AVG(amount) OVER (PARTITION BY customer_id)`, then keep orders above it.

### ✅ Solution (SQL Server)

```sql
SELECT customer_id, order_id, order_date, amount, CAST(ROUND(customer_avg, 2) AS DECIMAL(12,2)) AS customer_avg
FROM (
    SELECT customer_id, order_id, order_date, amount,
           AVG(amount) OVER (PARTITION BY customer_id) AS customer_avg
    FROM orders
) t
WHERE amount > customer_avg
ORDER BY customer_id, order_date, order_id;
```

**Change from MySQL:** The average is rounded and cast to DECIMAL(12,2) to match the expected output, and an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q59"></a>

## Q59. Find the number of customers who made a repeat purchase within 30 days of their first purchase (another order 1 to 30 days after the first order date).

**Pattern:** `MIN() OVER` + date window

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+------------------+
| repeat_customers |
+------------------+
| 5                |
+------------------+
```

### 💡 Approach

Put each customer's first order date on every row with `MIN() OVER`, then count distinct customers who have another order 1 to 30 days later.

### ✅ Solution (SQL Server)

```sql
WITH customer_first_purchase AS (
    SELECT customer_id, order_date,
           MIN(order_date) OVER (PARTITION BY customer_id) AS first_purchase
    FROM orders
)
SELECT COUNT(DISTINCT customer_id) AS repeat_customers
FROM customer_first_purchase
WHERE DATEDIFF(day, first_purchase, order_date) BETWEEN 1 AND 30;
```

**Change from MySQL:** DATEDIFF(order_date, first_purchase) becomes DATEDIFF(day, first_purchase, order_date).

[⬆ Back to contents](#-contents)

---

<a id="q60"></a>

## Q60. Find the second order placed by every customer (by order_date, then order_id).

**Pattern:** Nth row per group

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+----------+------------+--------+
| customer_name | order_id | order_date | amount |
+---------------+----------+------------+--------+
| Amit Sharma   | 1004     | 2023-02-20 | 6000   |
| Bhavna Patel  | 1008     | 2023-04-02 | 12000  |
| Chetan Reddy  | 1011     | 2023-05-25 | 3500   |
| Divya Nair    | 1006     | 2023-03-09 | 1100   |
| Esha Kapoor   | 1016     | 2023-08-30 | 1200   |
| Farah Khan    | 1077     | 2024-11-05 | 3000   |
| Gopal Iyer    | 1020     | 2023-10-21 | 18000  |
| Harsh Vardhan | 1023     | 2023-12-05 | 30000  |
| Isha Malik    | 1069     | 2024-09-15 | 30000  |
| Jatin Arora   | 1024     | 2023-12-12 | 900    |
| Kiran Desai   | 1034     | 2024-02-20 | 1200   |
| Lata Joshi    | 1036     | 2024-03-08 | 1100   |
| Mohit Gupta   | 1041     | 2024-03-25 | 1800   |
| Nisha Verma   | 1046     | 2024-05-12 | 600    |
| Pallavi Singh | 1055     | 2024-06-15 | 800    |
| Qasim Ali     | 1062     | 2024-07-25 | 800    |
| Sameer Kohli  | 1075     | 2024-10-21 | 3000   |
+---------------+----------+------------+--------+
```

### 💡 Approach

`ROW_NUMBER()` by `order_date, order_id`, keep row 2.

### ✅ Solution (SQL Server)

```sql
WITH customer_orders AS (
    SELECT c.customer_name, c.customer_id, o.order_id, o.order_date, o.amount
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
)
SELECT customer_name, order_id, order_date, amount
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS ranking
    FROM customer_orders
) t
WHERE ranking = 2
ORDER BY customer_id;
```

**Change from MySQL:** Only an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q61"></a>

## Q61. Find employees who earn the same salary as the highest-paid employee in their department.

**Pattern:** `MAX() OVER` per group

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+--------+
| dept_name   | emp_name        | salary |
+-------------+-----------------+--------+
| Engineering | Ishaan Malhotra | 185000 |
| Finance     | Meera Iyer      | 130000 |
| Finance     | Suresh Pandey   | 130000 |
| HR          | Sanjay Rao      | 95000  |
| Marketing   | Neha Gupta      | 110000 |
| Operations  | Vikram Mehta    | 250000 |
| Sales       | Anjali Sen      | 125000 |
+-------------+-----------------+--------+
```

### 💡 Approach

Same result as Q11 with a different method: compare each salary to the department maximum.

### ✅ Solution (SQL Server)

```sql
WITH employees_department AS (
    SELECT d.dept_name, e.emp_name, e.salary
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
)
SELECT dept_name, emp_name, salary
FROM (
    SELECT *,
           MAX(salary) OVER (PARTITION BY dept_name) AS highest_paid_salary
    FROM employees_department
) t
WHERE salary = highest_paid_salary
ORDER BY dept_name, emp_name;
```

**Change from MySQL:** The outer SELECT * lists dept_name, emp_name, salary so the helper MAX column is not shown, and an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q62"></a>

## Q62. Find the total revenue generated by each customer in each year.

**Pattern:** `GROUP BY` two levels

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+------+---------+
| customer_name | year | revenue |
+---------------+------+---------+
| Amit Sharma   | 2023 | 108600  |
| Amit Sharma   | 2024 | 112200  |
| Bhavna Patel  | 2023 | 75600   |
| Bhavna Patel  | 2024 | 8200    |
| Chetan Reddy  | 2023 | 93500   |
| Chetan Reddy  | 2024 | 12200   |
| Divya Nair    | 2023 | 5000    |
| Divya Nair    | 2024 | 1800    |
| Esha Kapoor   | 2023 | 9200    |
| Esha Kapoor   | 2024 | 6200    |
| Farah Khan    | 2023 | 2000    |
| Farah Khan    | 2024 | 3000    |
| Gopal Iyer    | 2023 | 24000   |
| Harsh Vardhan | 2023 | 33800   |
| Isha Malik    | 2023 | 3600    |
| Isha Malik    | 2024 | 30000   |
| Jatin Arora   | 2023 | 7900    |
| Kiran Desai   | 2024 | 73200   |
| Lata Joshi    | 2024 | 22900   |
| Mohit Gupta   | 2024 | 76800   |
| Nisha Verma   | 2024 | 66600   |
| Pallavi Singh | 2024 | 34400   |
| Qasim Ali     | 2024 | 4100    |
| Sameer Kohli  | 2024 | 71800   |
+---------------+------+---------+
```

### 💡 Approach

Group by customer and year.

### ✅ Solution (SQL Server)

```sql
WITH customer_orders AS (
    SELECT c.customer_name, c.customer_id, o.order_id, o.order_date, o.amount
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
)
SELECT customer_name, YEAR(order_date) AS year, SUM(amount) AS revenue
FROM customer_orders
GROUP BY customer_id, customer_name, YEAR(order_date)
ORDER BY customer_id, year;
```

**Change from MySQL:** customer_id is dropped from the output to match the expected columns and an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q63"></a>

## Q63. Find the top 3 products by revenue in each month of 2024 (DENSE_RANK).

**Pattern:** Aggregate, then top-N per group

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
```

**Expected Output**

```text
+---------+--------------+---------+--------------+
| month   | product_name | revenue | revenue_rank |
+---------+--------------+---------+--------------+
| 2024-01 | Smartphone   | 30000   | 1            |
| 2024-01 | SQL Handbook | 1800    | 2            |
| 2024-01 | T-Shirt      | 600     | 3            |
| 2024-02 | Laptop       | 60000   | 1            |
| 2024-02 | Headphones   | 3000    | 2            |
| 2024-02 | Jeans        | 1800    | 3            |
| 2024-03 | Office Chair | 8000    | 1            |
| 2024-03 | Bookshelf    | 6000    | 2            |
| 2024-03 | Python Guide | 2200    | 3            |
| 2024-04 | Jacket       | 3500    | 1            |
| 2024-04 | T-Shirt      | 1200    | 2            |
| 2024-04 | SQL Handbook | 900     | 3            |
| 2024-05 | Smartphone   | 30000   | 1            |
| 2024-05 | Study Table  | 12000   | 2            |
| 2024-05 | Headphones   | 3000    | 3            |
| 2024-06 | Headphones   | 3000    | 1            |
| 2024-06 | Jeans        | 1800    | 2            |
| 2024-06 | Mouse        | 1600    | 3            |
| 2024-07 | Smartphone   | 30000   | 1            |
| 2024-07 | Office Chair | 8000    | 2            |
| 2024-07 | Headphones   | 3000    | 3            |
| 2024-08 | Laptop       | 60000   | 1            |
| 2024-08 | Jacket       | 3500    | 2            |
| 2024-08 | T-Shirt      | 2400    | 3            |
| 2024-09 | Smartphone   | 30000   | 1            |
| 2024-09 | Headphones   | 3000    | 2            |
| 2024-09 | SQL Handbook | 1800    | 3            |
| 2024-10 | Laptop       | 60000   | 1            |
| 2024-10 | Headphones   | 3000    | 2            |
| 2024-10 | Python Guide | 2200    | 3            |
| 2024-11 | Smartphone   | 30000   | 1            |
| 2024-11 | Study Table  | 12000   | 2            |
| 2024-11 | Jacket       | 3500    | 3            |
| 2024-12 | Laptop       | 60000   | 1            |
| 2024-12 | Study Table  | 12000   | 2            |
| 2024-12 | Office Chair | 8000    | 3            |
+---------+--------------+---------+--------------+
```

### 💡 Approach

Sum revenue per product per month first, then `DENSE_RANK()` per month and keep ranks 1 to 3.

### ✅ Solution (SQL Server)

```sql
WITH monthly AS (
    SELECT CONVERT(char(7), o.order_date, 23) AS month,
           p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN orders   o ON o.order_id   = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.order_date >= '2024-01-01' AND o.order_date < '2025-01-01'
    GROUP BY CONVERT(char(7), o.order_date, 23), p.product_name
),
ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY month ORDER BY revenue DESC) AS revenue_rank
    FROM monthly
)
SELECT month, product_name, revenue, revenue_rank
FROM ranked
WHERE revenue_rank <= 3
ORDER BY month, revenue_rank, product_name;
```

**Change from MySQL:** DATE_FORMAT(order_date, '%Y-%m') becomes CONVERT(char(7), order_date, 23).

[⬆ Back to contents](#-contents)

---

<a id="q64"></a>

## Q64. Find customers who placed orders in at least 3 consecutive calendar months.

**Pattern:** Gaps and islands on months

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+-------------+---------------+----------------------+
| customer_id | customer_name | longest_month_streak |
+-------------+---------------+----------------------+
| 1           | Amit Sharma   | 13                   |
| 3           | Chetan Reddy  | 3                    |
+-------------+---------------+----------------------+
```

### 💡 Approach

Reduce orders to distinct months per customer, number them, and subtract that number in months from the month start. Consecutive months share the same anchor. The longest run per customer must be 3 or more.

### ✅ Solution (SQL Server)

```sql
WITH order_monthly AS (
    SELECT DISTINCT customer_id,
           YEAR(order_date) * 12 + MONTH(order_date) AS month_no
    FROM orders
),
grouped AS (
    SELECT customer_id, month_no,
           month_no - ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY month_no) AS grp
    FROM order_monthly
),
streaks AS (
    SELECT customer_id, grp, COUNT(*) AS streak_len
    FROM grouped
    GROUP BY customer_id, grp
)
SELECT s.customer_id, c.customer_name, MAX(s.streak_len) AS longest_month_streak
FROM streaks s
JOIN customers c ON c.customer_id = s.customer_id
GROUP BY s.customer_id, c.customer_name
HAVING MAX(s.streak_len) >= 3
ORDER BY s.customer_id;
```

**Change from MySQL:** Logic fix: the MySQL query only listed LAG months and never found streaks, so this numbers each month (YEAR * 12 + MONTH), uses month_no minus ROW_NUMBER to group consecutive months, and keeps customers whose longest run is 3 or more.

[⬆ Back to contents](#-contents)

---

<a id="q65"></a>

## Q65. Find the number of orders by status (Pending, Completed, Cancelled) for each month.

**Pattern:** Pivot with conditional aggregation

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+---------+-----------+-----------+
| month   | pending | completed | cancelled |
+---------+---------+-----------+-----------+
| 2023-01 | 0       | 2         | 0         |
| 2023-02 | 0       | 2         | 0         |
| 2023-03 | 0       | 2         | 1         |
| 2023-04 | 0       | 2         | 0         |
| 2023-05 | 1       | 1         | 0         |
| 2023-06 | 0       | 1         | 0         |
| 2023-07 | 0       | 1         | 0         |
| 2023-08 | 0       | 2         | 0         |
| 2023-09 | 0       | 1         | 1         |
| 2023-10 | 0       | 2         | 0         |
| 2023-11 | 0       | 2         | 0         |
| 2023-12 | 0       | 4         | 0         |
| 2024-01 | 0       | 3         | 0         |
| 2024-02 | 0       | 4         | 0         |
| 2024-03 | 0       | 6         | 0         |
| 2024-04 | 0       | 3         | 0         |
| 2024-05 | 0       | 4         | 1         |
| 2024-06 | 0       | 7         | 0         |
| 2024-07 | 1       | 4         | 0         |
| 2024-08 | 0       | 5         | 0         |
| 2024-09 | 0       | 3         | 1         |
| 2024-10 | 0       | 4         | 0         |
| 2024-11 | 0       | 3         | 1         |
| 2024-12 | 2       | 3         | 0         |
+---------+---------+-----------+-----------+
```

### 💡 Approach

One row per month, one column per status, each built with `SUM(CASE WHEN status = ... THEN 1 ELSE 0 END)`.

### ✅ Solution (SQL Server)

```sql
SELECT CONVERT(char(7), order_date, 23) AS month,
       SUM(CASE WHEN status = 'Pending'   THEN 1 ELSE 0 END) AS pending,
       SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed,
       SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled
FROM orders
GROUP BY CONVERT(char(7), order_date, 23)
ORDER BY month;
```

**Change from MySQL:** DATE_FORMAT(order_date, '%Y-%m') becomes CONVERT(char(7), order_date, 23).

[⬆ Back to contents](#-contents)

---

<a id="q66"></a>

## Q66. Find the first non-NULL coupon_code in each customer's purchase history (customers who have ordered; NULL if they never used a coupon).

**Pattern:** First non-NULL per group

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+-------------+---------------+--------------+
| customer_id | customer_name | first_coupon |
+-------------+---------------+--------------+
| 1           | Amit Sharma   | NEW10        |
| 2           | Bhavna Patel  | NULL         |
| 3           | Chetan Reddy  | SALE11       |
| 4           | Divya Nair    | BOOK5        |
| 5           | Esha Kapoor   | NULL         |
| 6           | Farah Khan    | NULL         |
| 7           | Gopal Iyer    | NULL         |
| 8           | Harsh Vardhan | NULL         |
| 9           | Isha Malik    | FEST20       |
| 10          | Jatin Arora   | NULL         |
| 11          | Kiran Desai   | NULL         |
| 12          | Lata Joshi    | NULL         |
| 13          | Mohit Gupta   | NULL         |
| 14          | Nisha Verma   | BIGSALE      |
| 16          | Pallavi Singh | NULL         |
| 17          | Qasim Ali     | NULL         |
| 19          | Sameer Kohli  | NULL         |
+-------------+---------------+--------------+
```

### 💡 Approach

Rank only the orders that have a coupon, take rank 1, and `LEFT JOIN` it back to every customer who ordered so non-users show `NULL`.

### ✅ Solution (SQL Server)

```sql
WITH ranked_orders AS (
    SELECT customer_id, order_date, coupon_code, order_id,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS ranking
    FROM orders
    WHERE coupon_code IS NOT NULL
)
SELECT c.customer_id, c.customer_name, r.coupon_code AS first_coupon
FROM customers c
JOIN (
    SELECT DISTINCT customer_id
    FROM orders
) o ON c.customer_id = o.customer_id
LEFT JOIN ranked_orders r
    ON c.customer_id = r.customer_id AND r.ranking = 1
ORDER BY c.customer_id;
```

**Change from MySQL:** Only an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q67"></a>

## Q67. Find the last order amount for each customer.

**Pattern:** Latest row per group

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+-----------------+-------------------+
| customer_name | last_order_date | last_order_amount |
+---------------+-----------------+-------------------+
| Amit Sharma   | 2024-12-01      | 60000             |
| Bhavna Patel  | 2024-12-10      | 900               |
| Chetan Reddy  | 2024-05-20      | 3000              |
| Divya Nair    | 2024-09-21      | 900               |
| Esha Kapoor   | 2024-08-22      | 3500              |
| Farah Khan    | 2024-11-05      | 3000              |
| Gopal Iyer    | 2023-10-21      | 18000             |
| Harsh Vardhan | 2023-12-05      | 30000             |
| Isha Malik    | 2024-09-15      | 30000             |
| Jatin Arora   | 2023-12-12      | 900               |
| Kiran Desai   | 2024-11-15      | 30000             |
| Lata Joshi    | 2024-11-28      | 12000             |
| Mohit Gupta   | 2024-12-20      | 12000             |
| Nisha Verma   | 2024-08-28      | 60000             |
| Pallavi Singh | 2024-12-12      | 1200              |
| Qasim Ali     | 2024-08-18      | 900               |
| Sameer Kohli  | 2024-12-05      | 8000              |
+---------------+-----------------+-------------------+
```

### 💡 Approach

`ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC, ...)`, keep row 1.

### ✅ Solution (SQL Server)

```sql
WITH last_order_amount AS (
    SELECT customer_id, order_date, amount,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC, order_id ASC) AS ranking
    FROM orders
)
SELECT c.customer_name, l.order_date AS last_order_date, l.amount AS last_order_amount
FROM last_order_amount l
JOIN customers c ON c.customer_id = l.customer_id
WHERE ranking = 1
ORDER BY c.customer_id;
```

**Change from MySQL:** Only an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q68"></a>

## Q68. Find employees whose salary falls within the top 10% of company salaries (NTILE(10) by salary DESC, bucket 1).

**Pattern:** `NTILE()` buckets

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+-----------------+--------+
| emp_name        | salary |
+-----------------+--------+
| Vikram Mehta    | 250000 |
| Ishaan Malhotra | 185000 |
| Priya Sharma    | 180000 |
+-----------------+--------+
```

### 💡 Approach

`NTILE(10)` splits 30 rows into 10 buckets of 3. Bucket 1 is the top 10%.

### ✅ Solution (SQL Server)

```sql
SELECT emp_name, salary
FROM (
    SELECT *,
           NTILE(10) OVER (ORDER BY salary DESC) AS bucket
    FROM employees
) t
WHERE bucket = 1
ORDER BY salary DESC;
```

**Change from MySQL:** Only an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q69"></a>

## Q69. Find "lost" customers: customers who placed orders in 2023 but did not place any order in 2024. Show how many orders they placed in 2023, how much they spent, and their last order date. Sort by amount spent (highest first).

**Pattern:** Anti-join across years + aggregation

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+--------+----------------+---------------+-----------------+
| customer_name | region | orders_in_2023 | spent_in_2023 | last_order_date |
+---------------+--------+----------------+---------------+-----------------+
| Harsh Vardhan | East   | 2              | 33800         | 2023-12-05      |
| Gopal Iyer    | South  | 2              | 24000         | 2023-10-21      |
| Jatin Arora   | East   | 2              | 7900          | 2023-12-12      |
+---------------+--------+----------------+---------------+-----------------+
```

### 💡 Approach

Filter to 2023 orders, exclude customers with any 2024 order (`NOT EXISTS`), then group to get count, sum and last date.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_name, c.region, COUNT(*) AS orders_in_2023,
       SUM(o.amount) AS spent_in_2023, MAX(o.order_date) AS last_order_date
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= '2023-01-01' AND o.order_date < '2024-01-01'
  AND NOT EXISTS (
      SELECT 1
      FROM orders o2
      WHERE o2.customer_id = c.customer_id
        AND o2.order_date >= '2024-01-01' AND o2.order_date < '2025-01-01'
  )
GROUP BY c.customer_id, c.customer_name, c.region
ORDER BY spent_in_2023 DESC;
```

**Change from MySQL:** customer_id is dropped from the output to match the expected columns and the subquery alias is renamed to o2 for clarity.

[⬆ Back to contents](#-contents)

---

<a id="q70"></a>

## Q70. Find the highest revenue-generating 7-day period (window starts on a date that has orders and covers start_date to start_date + 6).

**Pattern:** Rolling window via self-join on a date range

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+------------+------------+---------+
| start_date | end_date   | revenue |
+------------+------------+---------+
| 2024-11-28 | 2024-12-04 | 72000   |
+------------+------------+---------+
```

### 💡 Approach

Collapse to daily sales, then for each order date sum all days from that date to date + 6 with a range self-join. Take the largest.

### ✅ Solution (SQL Server)

```sql
WITH daily_sales AS (
    SELECT order_date, SUM(amount) AS sales
    FROM orders
    GROUP BY order_date
),
order_revenue_weekly AS (
    SELECT d1.order_date AS start_date, DATEADD(day, 6, d1.order_date) AS end_date, SUM(d2.sales) AS revenue
    FROM daily_sales d1
    JOIN daily_sales d2
        ON d2.order_date BETWEEN d1.order_date AND DATEADD(day, 6, d1.order_date)
    GROUP BY d1.order_date
)
SELECT TOP (1) start_date, end_date, revenue
FROM order_revenue_weekly
ORDER BY revenue DESC;
```

**Change from MySQL:** DATE_ADD(d, INTERVAL 6 DAY) becomes DATEADD(day, 6, d) and LIMIT 1 becomes TOP (1); the extra order_date column is dropped to match the expected columns.

[⬆ Back to contents](#-contents)

---

<a id="q71"></a>

## Q71. For each employee, find the difference between their salary and the salary of the next employee below them in their department's salary ranking (LEAD; ties broken by emp_id).

**Pattern:** `LEAD()` with tie-breaker

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-------------+-----------------+--------+-------------------+------------+
| dept_name   | emp_name        | salary | next_lower_salary | difference |
+-------------+-----------------+--------+-------------------+------------+
| Engineering | Ishaan Malhotra | 185000 | 180000            | 5000       |
| Engineering | Priya Sharma    | 180000 | 150000            | 30000      |
| Engineering | Rohan Das       | 150000 | 150000            | 0          |
| Engineering | Aman Verma      | 150000 | 120000            | 30000      |
| Engineering | Kavya Reddy     | 120000 | 120000            | 0          |
| Engineering | Sneha Joshi     | 120000 | 95000             | 25000      |
| Engineering | Karan Singh     | 95000  | 70000             | 25000      |
| Engineering | Tanya Kapoor    | 70000  | NULL              | NULL       |
| Finance     | Meera Iyer      | 130000 | 130000            | 0          |
| Finance     | Suresh Pandey   | 130000 | 98000             | 32000      |
| Finance     | Divya Rao       | 98000  | 98000             | 0          |
| Finance     | Harish Kulkarni | 98000  | NULL              | NULL       |
| HR          | Sanjay Rao      | 95000  | 60000             | 35000      |
| HR          | Lakshmi Menon   | 60000  | NULL              | NULL       |
| Marketing   | Neha Gupta      | 110000 | 90000             | 20000      |
| Marketing   | Aditya Narayan  | 90000  | 90000             | 0          |
| Marketing   | Simran Kaur     | 90000  | 65000             | 25000      |
| Marketing   | Varun Bhatia    | 65000  | NULL              | NULL       |
| Operations  | Vikram Mehta    | 250000 | 75000             | 175000     |
| Operations  | Manoj Tiwari    | 75000  | 68000             | 7000       |
| Operations  | Rekha Saxena    | 68000  | NULL              | NULL       |
| Sales       | Anjali Sen      | 125000 | 120000            | 5000       |
| Sales       | Arjun Nair      | 120000 | 85000             | 35000      |
| Sales       | Rahul Bose      | 85000  | 85000             | 0          |
| Sales       | Deepak Yadav    | 85000  | 72000             | 13000      |
| Sales       | Pooja Pillai    | 72000  | 72000             | 0          |
| Sales       | Farhan Ali      | 72000  | 60000             | 12000      |
| Sales       | Nikhil Jain     | 60000  | NULL              | NULL       |
+-------------+-----------------+--------+-------------------+------------+
```

### 💡 Approach

`LEAD(salary)` per department, ordered by `salary DESC, emp_id`, then subtract.

### ✅ Solution (SQL Server)

```sql
SELECT d.dept_name, e.emp_name, e.salary,
       LEAD(e.salary) OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC, e.emp_id) AS next_lower_salary,
       e.salary - LEAD(e.salary) OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC, e.emp_id) AS difference
FROM employees e
JOIN departments d ON d.dept_id = e.dept_id
ORDER BY d.dept_name, e.salary DESC, e.emp_id;
```

**Change from MySQL:** The named WINDOW clause (SQL Server 2022+ only) is written out inline in each OVER().

[⬆ Back to contents](#-contents)

---

<a id="q72"></a>

## Q72. Find duplicate orders based on customer_id and order_date.

**Pattern:** `GROUP BY` multiple columns

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+-------------+------------+-------------+
| customer_id | order_date | order_count |
+-------------+------------+-------------+
| 4           | 2024-09-21 | 2           |
+-------------+------------+-------------+
```

### 💡 Approach

Group by `customer_id, order_date`, keep groups with more than one order.

### ✅ Solution (SQL Server)

```sql
SELECT customer_id, order_date, COUNT(*) AS order_count
FROM orders
GROUP BY customer_id, order_date
HAVING COUNT(*) > 1
ORDER BY customer_id, order_date;
```

**Change from MySQL:** Only an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q73"></a>

## Q73. Find the cancellation rate of orders for each month.

**Pattern:** Conditional aggregation rate

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+--------------+-----------+-----------------------+
| month   | total_orders | cancelled | cancellation_rate_pct |
+---------+--------------+-----------+-----------------------+
| 2023-01 | 2            | 0         | 0.00                  |
| 2023-02 | 2            | 0         | 0.00                  |
| 2023-03 | 3            | 1         | 33.33                 |
| 2023-04 | 2            | 0         | 0.00                  |
| 2023-05 | 2            | 0         | 0.00                  |
| 2023-06 | 1            | 0         | 0.00                  |
| 2023-07 | 1            | 0         | 0.00                  |
| 2023-08 | 2            | 0         | 0.00                  |
| 2023-09 | 2            | 1         | 50.00                 |
| 2023-10 | 2            | 0         | 0.00                  |
| 2023-11 | 2            | 0         | 0.00                  |
| 2023-12 | 4            | 0         | 0.00                  |
| 2024-01 | 3            | 0         | 0.00                  |
| 2024-02 | 4            | 0         | 0.00                  |
| 2024-03 | 6            | 0         | 0.00                  |
| 2024-04 | 3            | 0         | 0.00                  |
| 2024-05 | 5            | 1         | 20.00                 |
| 2024-06 | 7            | 0         | 0.00                  |
| 2024-07 | 5            | 0         | 0.00                  |
| 2024-08 | 5            | 0         | 0.00                  |
| 2024-09 | 4            | 1         | 25.00                 |
| 2024-10 | 4            | 0         | 0.00                  |
| 2024-11 | 4            | 1         | 25.00                 |
| 2024-12 | 5            | 0         | 0.00                  |
+---------+--------------+-----------+-----------------------+
```

### 💡 Approach

Per month: count all orders, count cancelled ones, divide.

### ✅ Solution (SQL Server)

```sql
WITH order_cancelled_rate AS (
    SELECT CONVERT(char(7), order_date, 23) AS month,
           COUNT(*) AS total_orders,
           SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled
    FROM orders
    GROUP BY CONVERT(char(7), order_date, 23)
)
SELECT month, total_orders, cancelled,
       CAST(ROUND(cancelled * 100.0 / total_orders, 2) AS DECIMAL(5,2)) AS cancellation_rate_pct
FROM order_cancelled_rate
ORDER BY month;
```

**Change from MySQL:** DATE_FORMAT becomes CONVERT(char(7), order_date, 23); the rate uses cancelled * 100.0 / total_orders to avoid integer division and is cast to DECIMAL(5,2), and columns are renamed and reordered to match the expected output.

[⬆ Back to contents](#-contents)

---

<a id="q74"></a>

## Q74. Find employees who joined before their managers.

**Pattern:** Self-join comparing dates

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+-----------------+------------+--------------+-------------------+
| employee        | hire_date  | manager      | manager_hire_date |
+-----------------+------------+--------------+-------------------+
| Ishaan Malhotra | 2015-05-20 | Priya Sharma | 2016-03-15        |
| Suresh Pandey   | 2016-02-01 | Meera Iyer   | 2017-11-05        |
+-----------------+------------+--------------+-------------------+
```

### 💡 Approach

Same self-join as Q6, comparing `hire_date` instead of salary.

### ✅ Solution (SQL Server)

```sql
SELECT e.emp_name AS employee, e.hire_date, m.emp_name AS manager, m.hire_date AS manager_hire_date
FROM employees e
JOIN employees m ON e.manager_id = m.emp_id
WHERE e.hire_date < m.hire_date
ORDER BY e.hire_date;
```

**Change from MySQL:** e.emp_name is aliased as employee to match the expected output, and an ORDER BY is added.

[⬆ Back to contents](#-contents)

---

<a id="q75"></a>

## Q75. Find the maximum number of orders placed by a customer in a single day (show the customer and date).

**Pattern:** Aggregate, then max

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+------------+---------------+
| customer_name | order_date | orders_in_day |
+---------------+------------+---------------+
| Divya Nair    | 2024-09-21 | 2             |
+---------------+------------+---------------+
```

### 💡 Approach

Count orders per customer per day and take the highest count.

### ✅ Solution (SQL Server)

```sql
WITH order_counts AS (
    SELECT order_date, customer_id, COUNT(*) AS order_count
    FROM orders
    GROUP BY order_date, customer_id
)
SELECT TOP (1) c.customer_name, o.order_date, o.order_count AS orders_in_day
FROM order_counts o
JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_count DESC;
```

**Change from MySQL:** LIMIT 1 becomes TOP (1), and order_count is aliased as orders_in_day to match the expected output.

[⬆ Back to contents](#-contents)

---

<a id="q76"></a>

## Q76. Find the products responsible for 80% of total revenue (Pareto): sort products by revenue DESC and keep products until the cumulative share reaches 80% (include the product that crosses 80%).

**Pattern:** Pareto with a running share

**Tables**

```text
Tables: order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
```

**Expected Output**

```text
+--------------+---------+----------------+
| product_name | revenue | cumulative_pct |
+--------------+---------+----------------+
| Laptop       | 420000  | 47.37          |
| Smartphone   | 240000  | 74.44          |
| Study Table  | 60000   | 81.21          |
+--------------+---------+----------------+
```

### 💡 Approach

Sort products by revenue, compute the running revenue and the total. Keep a product if the running total *before* it is still under 80%. That includes the product that crosses 80%.

### ✅ Solution (SQL Server)

```sql
WITH product_revenue AS (
    SELECT p.product_name, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.product_id, p.product_name
),
running AS (
    SELECT product_name, revenue,
           SUM(revenue) OVER (ORDER BY revenue DESC, product_name
                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_rev,
           SUM(revenue) OVER () AS total_rev
    FROM product_revenue
)
SELECT product_name, revenue,
       CAST(ROUND(running_rev * 100.0 / total_rev, 2) AS DECIMAL(10,2)) AS cumulative_pct
FROM running
WHERE running_rev - revenue < 0.80 * total_rev
ORDER BY revenue DESC;
```

**Change from MySQL:** ROUND(x/total*100,2) becomes CAST(ROUND(x*100.0/total,2) AS DECIMAL(10,2)) to keep two decimals.

[⬆ Back to contents](#-contents)

---

<a id="q77"></a>

## Q77. Find customers whose purchase amount has strictly increased across their last 3 purchases.

**Pattern:** Pivot last 3 rows

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+------------+-------------+-------+
| customer_name | third_last | second_last | last  |
+---------------+------------+-------------+-------+
| Amit Sharma   | 2200       | 3500        | 60000 |
| Esha Kapoor   | 900        | 1800        | 3500  |
| Kiran Desai   | 1200       | 12000       | 30000 |
| Lata Joshi    | 1100       | 8000        | 12000 |
| Mohit Gupta   | 1800       | 3000        | 12000 |
+---------------+------------+-------------+-------+
```

### 💡 Approach

Number orders from latest to oldest, pivot rows 1, 2 and 3 into columns, then require `third < second < last`.

### ✅ Solution (SQL Server)

```sql
WITH customer_last_purchase AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC, order_id) AS ranking
    FROM orders
),
customer_orders AS (
    SELECT customer_id,
           MAX(CASE WHEN ranking = 1 THEN amount END) AS last,
           MAX(CASE WHEN ranking = 2 THEN amount END) AS second_last,
           MAX(CASE WHEN ranking = 3 THEN amount END) AS third_last
    FROM customer_last_purchase
    WHERE ranking <= 3
    GROUP BY customer_id
)
SELECT c.customer_name, co.third_last, co.second_last, co.last
FROM customer_orders co
JOIN customers c ON c.customer_id = co.customer_id
WHERE co.third_last < co.second_last AND co.second_last < co.last
ORDER BY c.customer_name;
```

**Change from MySQL:** Only formatting and an ORDER BY customer_name were added.

[⬆ Back to contents](#-contents)

---

<a id="q78"></a>

## Q78. Find the department with the second-highest average salary.

**Pattern:** Nth highest group value

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+------------+------------+
| dept_name  | avg_salary |
+------------+------------+
| Operations | 131000.00  |
+------------+------------+
```

### 💡 Approach

Average salary per department, sort descending, take the second.

### ✅ Solution (SQL Server)

```sql
WITH customer_department AS (
    SELECT e.emp_name, e.salary, d.dept_name
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
)
SELECT dept_name, CAST(ROUND(AVG(salary), 2) AS DECIMAL(12,2)) AS avg_salary
FROM customer_department
GROUP BY dept_name
ORDER BY avg_salary DESC
OFFSET 1 ROWS FETCH NEXT 1 ROWS ONLY;
```

**Change from MySQL:** LIMIT 1 OFFSET 1 becomes OFFSET 1 ROWS FETCH NEXT 1 ROWS ONLY, and the average is cast to DECIMAL(12,2).

[⬆ Back to contents](#-contents)

---

<a id="q79"></a>

## Q79. Find employees who earn more than every employee in the Sales department (use > ALL).

**Pattern:** `> ALL` subquery

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-----------------+--------+
| emp_name        | salary |
+-----------------+--------+
| Vikram Mehta    | 250000 |
| Ishaan Malhotra | 185000 |
| Priya Sharma    | 180000 |
| Aman Verma      | 150000 |
| Rohan Das       | 150000 |
| Meera Iyer      | 130000 |
| Suresh Pandey   | 130000 |
+-----------------+--------+
```

### 💡 Approach

`salary > ALL (SELECT salary ... WHERE dept = 'Sales')` means greater than the highest Sales salary.

### ✅ Solution (SQL Server)

```sql
WITH employee_departments AS (
    SELECT d.dept_name, d.dept_id, e.salary, e.emp_name
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
)
SELECT *
FROM (
    SELECT emp_name, salary
    FROM employee_departments
    WHERE salary > ALL (
        SELECT salary
        FROM employee_departments
        WHERE dept_name = 'Sales'
    )
) t
ORDER BY salary DESC, emp_name ASC;
```

[⬆ Back to contents](#-contents)

---

<a id="q80"></a>

## Q80. Find customers (with at least 2 orders) whose first and most recent purchases were made within 30 days of each other.

**Pattern:** `MIN`/`MAX` per group + `HAVING`

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+----------------+-----------------+--------------+
| customer_name | first_purchase | latest_purchase | days_between |
+---------------+----------------+-----------------+--------------+
| Jatin Arora   | 2023-11-25     | 2023-12-12      | 17           |
| Qasim Ali     | 2024-07-20     | 2024-08-18      | 29           |
+---------------+----------------+-----------------+--------------+
```

### 💡 Approach

Group orders by customer, take first and last date, keep customers with at least 2 orders and a gap of 30 days or less.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_name,
       MIN(o.order_date) AS first_purchase,
       MAX(o.order_date) AS latest_purchase,
       DATEDIFF(day, MIN(o.order_date), MAX(o.order_date)) AS days_between
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(*) >= 2
   AND DATEDIFF(day, MIN(o.order_date), MAX(o.order_date)) <= 30
ORDER BY c.customer_name;
```

**Change from MySQL:** DATEDIFF(a, b) becomes DATEDIFF(day, b, a).

[⬆ Back to contents](#-contents)

---

<a id="q81"></a>

## Q81. For each month of 2024 (Jan to Nov), find the percentage of that month's customers who purchased again in the following month.

**Pattern:** Month-over-month retention (self-join on month + 1)

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+------------------+---------------------+---------------+
| month   | active_customers | returned_next_month | retention_pct |
+---------+------------------+---------------------+---------------+
| 2024-01 | 3                | 2                   | 66.67         |
| 2024-02 | 4                | 2                   | 50.00         |
| 2024-03 | 5                | 2                   | 40.00         |
| 2024-04 | 3                | 2                   | 66.67         |
| 2024-05 | 5                | 2                   | 40.00         |
| 2024-06 | 4                | 1                   | 25.00         |
| 2024-07 | 4                | 2                   | 50.00         |
| 2024-08 | 5                | 1                   | 20.00         |
| 2024-09 | 3                | 1                   | 33.33         |
| 2024-10 | 3                | 1                   | 33.33         |
| 2024-11 | 4                | 1                   | 25.00         |
+---------+------------------+---------------------+---------------+
```

### 💡 Approach

Build a list of distinct (customer, month). Self-join each month to the same customer's next month. Active = customers in the month, returned = those found in month + 1.

### ✅ Solution (SQL Server)

```sql
WITH active AS (
    SELECT DISTINCT customer_id,
           DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS month_start
    FROM orders
    WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01'   -- keep December: it is the "next month" for November
)
SELECT FORMAT(a.month_start, 'yyyy-MM') AS month,
       COUNT(*)              AS active_customers,
       COUNT(n.customer_id)  AS returned_next_month,
       CAST(ROUND(COUNT(n.customer_id) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS retention_pct
FROM active a
LEFT JOIN active n
       ON n.customer_id = a.customer_id
      AND n.month_start = DATEADD(month, 1, a.month_start)
WHERE a.month_start < '2024-12-01'
GROUP BY a.month_start
ORDER BY a.month_start;
```

**Change from MySQL:** Month start uses DATEFROMPARTS, next month uses DATEADD(month, 1, ..), labels use FORMAT(d,'yyyy-MM') and the ratio uses * 100.0 to avoid integer division.

[⬆ Back to contents](#-contents)

---

<a id="q82"></a>

## Q82. Find missing numbers in the sequence of order IDs.

**Pattern:** Recursive CTE number series

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+------------------+
| missing_order_id |
+------------------+
| 1013             |
| 1027             |
| 1028             |
| 1050             |
+------------------+
```

### 💡 Approach

Generate every number from `MIN(order_id)` to `MAX(order_id)` with a recursive CTE, then anti-join to `orders`.

### ✅ Solution (SQL Server)

```sql
WITH missing_orders_ids AS (
    SELECT MIN(order_id) AS order_id, MAX(order_id) AS max_id
    FROM orders

    UNION ALL

    SELECT order_id + 1, max_id
    FROM missing_orders_ids
    WHERE order_id < max_id
)
SELECT m.order_id AS missing_order_id
FROM missing_orders_ids m
LEFT JOIN orders o ON m.order_id = o.order_id
WHERE o.order_id IS NULL
ORDER BY m.order_id
OPTION (MAXRECURSION 0);
```

**Change from MySQL:** WITH RECURSIVE becomes WITH, MAX(order_id) moves into the anchor row as max_id, and OPTION (MAXRECURSION 0) is added.

[⬆ Back to contents](#-contents)

---

<a id="q83"></a>

## Q83. Find the number of working days (Mon to Fri, both dates inclusive) between each employee's joining date and 2024-12-31. Show employees who joined in 2024.

**Pattern:** Working days: calendar table

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+--------------+------------+--------------+
| emp_name     | hire_date  | working_days |
+--------------+------------+--------------+
| Kunal Shah   | 2024-03-01 | 218          |
| Ayaan Khan   | 2024-06-15 | 142          |
| Tanya Kapoor | 2024-12-10 | 16           |
| Nikhil Jain  | 2024-12-16 | 12           |
| Rekha Saxena | 2024-12-20 | 8            |
+--------------+------------+--------------+
```

### 💡 Approach

Generate every date in 2024 with a recursive CTE, join it to each employee's range, and count the Monday-to-Friday dates (`WEEKDAY() < 5`).

### ✅ Solution (SQL Server)

```sql
WITH calendar AS (
    SELECT CAST('2024-01-01' AS DATE) AS d
    UNION ALL
    SELECT DATEADD(day, 1, d) FROM calendar WHERE d < '2024-12-31'
)
SELECT e.emp_name, e.hire_date,
       COUNT(c.d) AS working_days
FROM employees e
JOIN calendar c
  ON c.d BETWEEN e.hire_date AND '2024-12-31'
 AND DATEDIFF(day, '19000101', c.d) % 7 < 5   -- 1900-01-01 was a Monday: 0 = Monday ... 4 = Friday
WHERE e.hire_date >= '2024-01-01' AND e.hire_date < '2025-01-01'
GROUP BY e.emp_id, e.emp_name, e.hire_date
ORDER BY e.hire_date
OPTION (MAXRECURSION 400);
```

**Change from MySQL:** WITH RECURSIVE becomes WITH, DATEADD(day, 1, d) builds the calendar, weekdays use DATEDIFF(day, '19000101', d) % 7 < 5 so the result does not depend on DATEFIRST, and OPTION (MAXRECURSION 400) is added.

[⬆ Back to contents](#-contents)

---

<a id="q84"></a>

## Q84. Find the top 3 customers by revenue in every region (DENSE_RANK).

**Pattern:** Top-N per group after aggregation

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+--------+---------------+---------+-------------+
| region | customer_name | revenue | region_rank |
+--------+---------------+---------+-------------+
| East   | Sameer Kohli  | 71800   | 1           |
| East   | Harsh Vardhan | 33800   | 2           |
| East   | Lata Joshi    | 22900   | 3           |
| North  | Amit Sharma   | 220800  | 1           |
| North  | Mohit Gupta   | 76800   | 2           |
| North  | Isha Malik    | 33600   | 3           |
| South  | Chetan Reddy  | 105700  | 1           |
| South  | Nisha Verma   | 66600   | 2           |
| South  | Gopal Iyer    | 24000   | 3           |
| West   | Bhavna Patel  | 83800   | 1           |
| West   | Kiran Desai   | 73200   | 2           |
| West   | Pallavi Singh | 34400   | 3           |
+--------+---------------+---------+-------------+
```

### 💡 Approach

Revenue per customer, `DENSE_RANK()` per region, keep ranks 1 to 3.

### ✅ Solution (SQL Server)

```sql
WITH customer_orders AS (
    SELECT c.customer_id, c.customer_name, c.region, SUM(o.amount) AS revenue
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name, c.region
),
customer_region_ranking AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY region ORDER BY revenue DESC) AS region_rank
    FROM customer_orders
)
SELECT region, customer_name, revenue, region_rank
FROM customer_region_ranking
WHERE region_rank <= 3
ORDER BY region, region_rank;
```

**Change from MySQL:** Logic fix: same column list and rank name as PostgreSQL; no dialect changes needed.

[⬆ Back to contents](#-contents)

---

<a id="q85"></a>

## Q85. Calculate the average time (days from order_date to delivered_date) taken to complete orders for each month (Completed orders only, by order month).

**Pattern:** `AVG(DATEDIFF())` per month

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+------------------+----------------------+
| month   | completed_orders | avg_days_to_complete |
+---------+------------------+----------------------+
| 2023-01 | 2                | 4.50                 |
| 2023-02 | 2                | 4.00                 |
| 2023-03 | 2                | 3.50                 |
| 2023-04 | 2                | 4.00                 |
| 2023-05 | 1                | 4.00                 |
| 2023-06 | 1                | 8.00                 |
| 2023-07 | 1                | 4.00                 |
| 2023-08 | 2                | 3.50                 |
| 2023-09 | 1                | 3.00                 |
| 2023-10 | 2                | 7.50                 |
| 2023-11 | 2                | 4.50                 |
| 2023-12 | 4                | 4.00                 |
| 2024-01 | 3                | 4.00                 |
| 2024-02 | 4                | 5.00                 |
| 2024-03 | 6                | 4.17                 |
| 2024-04 | 3                | 4.33                 |
| 2024-05 | 4                | 4.25                 |
| 2024-06 | 7                | 3.29                 |
| 2024-07 | 4                | 4.75                 |
| 2024-08 | 5                | 4.40                 |
| 2024-09 | 3                | 3.33                 |
| 2024-10 | 4                | 4.00                 |
| 2024-11 | 3                | 5.00                 |
| 2024-12 | 3                | 4.33                 |
+---------+------------------+----------------------+
```

### 💡 Approach

Filter to completed orders, group by order month, average `DATEDIFF(delivered_date, order_date)`.

### ✅ Solution (SQL Server)

```sql
SELECT FORMAT(order_date, 'yyyy-MM') AS month,
       COUNT(*) AS completed_orders,
       CAST(ROUND(AVG(DATEDIFF(day, order_date, delivered_date) * 1.0), 2) AS DECIMAL(10,2)) AS avg_days_to_complete
FROM orders
WHERE status = 'Completed' AND delivered_date IS NOT NULL
GROUP BY FORMAT(order_date, 'yyyy-MM')
ORDER BY month;
```

**Change from MySQL:** DATE_FORMAT becomes FORMAT(d,'yyyy-MM'), and AVG(DATEDIFF(day, ..) * 1.0) avoids an integer average; ORDER BY month added.

[⬆ Back to contents](#-contents)

---

<a id="q86"></a>

## Q86. Find customers who made purchases in at least 3 different product categories.

**Pattern:** `COUNT(DISTINCT)` + `HAVING`

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+-------------------+
| customer_name | categories_bought |
+---------------+-------------------+
| Amit Sharma   | 4                 |
| Bhavna Patel  | 4                 |
| Chetan Reddy  | 3                 |
| Esha Kapoor   | 3                 |
| Kiran Desai   | 3                 |
| Mohit Gupta   | 3                 |
| Nisha Verma   | 3                 |
| Qasim Ali     | 3                 |
+---------------+-------------------+
```

### 💡 Approach

Count distinct categories per customer across all their order lines.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_name, COUNT(DISTINCT p.category) AS categories_bought
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
GROUP BY c.customer_name
HAVING COUNT(DISTINCT p.category) >= 3
ORDER BY categories_bought DESC, c.customer_name;
```

**Change from MySQL:** Only an ORDER BY was added.

[⬆ Back to contents](#-contents)

---

<a id="q87"></a>

## Q87. Find the highest and second-highest distinct order amount for each customer (NULL if there is no second).

**Pattern:** Pivot ranks 1 and 2

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+----------------+-----------------------+
| customer_name | highest_amount | second_highest_amount |
+---------------+----------------+-----------------------+
| Amit Sharma   | 60000          | 30000                 |
| Bhavna Patel  | 60000          | 12000                 |
| Chetan Reddy  | 60000          | 30000                 |
| Divya Nair    | 3000           | 1100                  |
| Esha Kapoor   | 8000           | 3500                  |
| Farah Khan    | 3000           | 2000                  |
| Gopal Iyer    | 18000          | 6000                  |
| Harsh Vardhan | 30000          | 3800                  |
| Isha Malik    | 30000          | 3600                  |
| Jatin Arora   | 7000           | 900                   |
| Kiran Desai   | 30000          | 12000                 |
| Lata Joshi    | 12000          | 8000                  |
| Mohit Gupta   | 60000          | 12000                 |
| Nisha Verma   | 60000          | 6000                  |
| Pallavi Singh | 30000          | 1800                  |
| Qasim Ali     | 2400           | 900                   |
| Sameer Kohli  | 60800          | 8000                  |
+---------------+----------------+-----------------------+
```

### 💡 Approach

`DENSE_RANK()` amounts per customer (so repeated amounts share a rank), then pivot ranks 1 and 2 with `MAX(CASE ...)`.

### ✅ Solution (SQL Server)

```sql
WITH customer_orders AS (
    SELECT c.customer_id, c.customer_name, o.order_date, o.amount, o.order_id
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
),
customer_order_ranking AS (
    SELECT *,
           DENSE_RANK() OVER (PARTITION BY customer_id ORDER BY amount DESC) AS highest
    FROM customer_orders
)
SELECT customer_name,
       MAX(CASE WHEN highest = 1 THEN amount END) AS highest_amount,
       MAX(CASE WHEN highest = 2 THEN amount END) AS second_highest_amount
FROM customer_order_ranking
GROUP BY customer_name
ORDER BY customer_name;
```

**Change from MySQL:** Only an ORDER BY customer_name was added.

[⬆ Back to contents](#-contents)

---

<a id="q88"></a>

## Q88. Find employees who earn more than the average salary of their manager's department.

**Pattern:** Self-join + department average

**Tables**

```text
Tables: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
        departments (dept_id, dept_name, location)
```

**Expected Output**

```text
+-----------------+--------+--------------+--------------+------------------+
| emp_name        | salary | manager      | manager_dept | manager_dept_avg |
+-----------------+--------+--------------+--------------+------------------+
| Priya Sharma    | 180000 | Vikram Mehta | Operations   | 131000.00        |
| Rohan Das       | 150000 | Priya Sharma | Engineering  | 133750.00        |
| Aman Verma      | 150000 | Priya Sharma | Engineering  | 133750.00        |
| Ishaan Malhotra | 185000 | Priya Sharma | Engineering  | 133750.00        |
| Anjali Sen      | 125000 | Arjun Nair   | Sales        | 88428.57         |
| Aditya Narayan  | 90000  | Neha Gupta   | Marketing    | 88750.00         |
| Simran Kaur     | 90000  | Neha Gupta   | Marketing    | 88750.00         |
| Suresh Pandey   | 130000 | Meera Iyer   | Finance      | 114000.00        |
+-----------------+--------+--------------+--------------+------------------+
```

### 💡 Approach

Join each employee to their manager, then compare the employee's salary to the average salary of the *manager's* department.

### ✅ Solution (SQL Server)

```sql
WITH dept_avg AS (
    SELECT dept_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY dept_id
)
SELECT e.emp_name, e.salary,
       m.emp_name  AS manager,
       d.dept_name AS manager_dept,
       CAST(ROUND(da.avg_salary, 2) AS DECIMAL(12,2)) AS manager_dept_avg
FROM employees e
JOIN employees   m  ON m.emp_id   = e.manager_id
JOIN departments d  ON d.dept_id  = m.dept_id
JOIN dept_avg    da ON da.dept_id = m.dept_id
WHERE e.salary > da.avg_salary
ORDER BY e.emp_id;
```

**Change from MySQL:** ROUND(avg, 2) is cast to DECIMAL(12,2) so it shows two decimals.

[⬆ Back to contents](#-contents)

---

<a id="q89"></a>

## Q89. Calculate the percentage of revenue generated by each month compared to that year's annual revenue.

**Pattern:** Share of a group total

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+---------+----------------+-------------+
| month   | revenue | annual_revenue | pct_of_year |
+---------+---------+----------------+-------------+
| 2023-01 | 63600   | 363200         | 17.51       |
| 2023-02 | 36000   | 363200         | 9.91        |
| 2023-03 | 10000   | 363200         | 2.75        |
| 2023-04 | 13600   | 363200         | 3.74        |
| 2023-05 | 5500    | 363200         | 1.51        |
| 2023-06 | 6000    | 363200         | 1.65        |
| 2023-07 | 30000   | 363200         | 8.26        |
| 2023-08 | 5000    | 363200         | 1.38        |
| 2023-09 | 63600   | 363200         | 17.51       |
| 2023-10 | 26000   | 363200         | 7.16        |
| 2023-11 | 67000   | 363200         | 18.45       |
| 2023-12 | 36900   | 363200         | 10.16       |
| 2024-01 | 32400   | 523400         | 6.19        |
| 2024-02 | 66000   | 523400         | 12.61       |
| 2024-03 | 18800   | 523400         | 3.59        |
| 2024-04 | 5600    | 523400         | 1.07        |
| 2024-05 | 47400   | 523400         | 9.06        |
| 2024-06 | 9000    | 523400         | 1.72        |
| 2024-07 | 44200   | 523400         | 8.44        |
| 2024-08 | 66800   | 523400         | 12.76       |
| 2024-09 | 34800   | 523400         | 6.65        |
| 2024-10 | 67800   | 523400         | 12.95       |
| 2024-11 | 48500   | 523400         | 9.27        |
| 2024-12 | 82100   | 523400         | 15.69       |
+---------+---------+----------------+-------------+
```

### 💡 Approach

Monthly revenue, then divide by `SUM(revenue) OVER (PARTITION BY year)`.

### ✅ Solution (SQL Server)

```sql
WITH monthly_revenue AS (
    SELECT FORMAT(order_date, 'yyyy-MM') AS month, SUM(amount) AS revenue
    FROM orders
    GROUP BY FORMAT(order_date, 'yyyy-MM')
)
SELECT month, revenue,
       SUM(revenue) OVER (PARTITION BY LEFT(month, 4)) AS annual_revenue,
       CAST(ROUND(revenue * 100.0 / SUM(revenue) OVER (PARTITION BY LEFT(month, 4)), 2) AS DECIMAL(5,2)) AS pct_of_year
FROM monthly_revenue
ORDER BY month;
```

**Change from MySQL:** DATE_FORMAT becomes FORMAT(d,'yyyy-MM'), SELECT * is listed out, and the percentage is cast to DECIMAL(5,2).

[⬆ Back to contents](#-contents)

---

<a id="q90"></a>

## Q90. Find products that were not sold in the last 6 months (no sale on or after 2024-07-01) but were sold before that.

**Pattern:** `HAVING MAX(date) <`

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
```

**Expected Output**

```text
+------------+--------------+----------------+
| product_id | product_name | last_sold_date |
+------------+--------------+----------------+
| 7          | Bookshelf    | 2024-03-20     |
+------------+--------------+----------------+
```

### 💡 Approach

For products that have sold, keep those whose last sale is before 2024-07-01. The inner joins already exclude products that never sold.

### ✅ Solution (SQL Server)

```sql
SELECT p.product_id, p.product_name, MAX(o.order_date) AS last_sold_date
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
GROUP BY p.product_id, p.product_name
HAVING MAX(o.order_date) < '2024-07-01';
```

**Change from MySQL:** The double-quoted date literal becomes single-quoted.

[⬆ Back to contents](#-contents)

---

<a id="q91"></a>

## Q91. Find the longest period during which each product remained continuously in stock.

**Pattern:** Gaps and islands on stock flags

**Tables**

```text
Tables: product_stock (product_id, stock_date, in_stock)
        products (product_id, product_name, category, price)
```

**Expected Output**

```text
+--------------+------------+------------+---------------+
| product_name | start_date | end_date   | days_in_stock |
+--------------+------------+------------+---------------+
| Laptop       | 2024-12-07 | 2024-12-15 | 9             |
| Headphones   | 2024-12-01 | 2024-12-10 | 10            |
+--------------+------------+------------+---------------+
```

### 💡 Approach

Keep only in-stock days, number them per product, subtract the number from the date to group consecutive days, then keep the longest run per product.

### ✅ Solution (SQL Server)

```sql
WITH product_ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY stock_date) AS ranking
    FROM product_stock
    WHERE in_stock <> 0
),
product_streak_group AS (
    SELECT *,
           DATEADD(day, -CAST(ranking AS INT), stock_date) AS streak_group
    FROM product_ranked
),
streak_groups AS (
    SELECT product_id, COUNT(*) AS days_in_stock, MIN(stock_date) AS start_date,
           MAX(stock_date) AS end_date
    FROM product_streak_group
    GROUP BY product_id, streak_group
),
longest_streak_groups AS (
    SELECT p.product_name, s.start_date, s.end_date, s.days_in_stock,
           DENSE_RANK() OVER (PARTITION BY p.product_name ORDER BY s.days_in_stock DESC) AS ranking
    FROM streak_groups s
    JOIN products p ON p.product_id = s.product_id
)
SELECT product_name, start_date, end_date, days_in_stock
FROM longest_streak_groups
WHERE ranking = 1
ORDER BY days_in_stock;
```

**Change from MySQL:** DATE_SUB becomes DATEADD(day, -CAST(ranking AS INT), stock_date), since DATEADD rejects BIGINT, and the helper ranking column is dropped from the final SELECT.

[⬆ Back to contents](#-contents)

---

<a id="q92"></a>

## Q92. Find customers whose total spending is greater than the average total spending of all customers (who have ordered).

**Pattern:** Compare to average of aggregates

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+----------------+-----------------------+
| customer_name | total_spending | avg_customer_spending |
+---------------+----------------+-----------------------+
| Amit Sharma   | 220800         | 52152.94              |
| Chetan Reddy  | 105700         | 52152.94              |
| Bhavna Patel  | 83800          | 52152.94              |
| Mohit Gupta   | 76800          | 52152.94              |
| Kiran Desai   | 73200          | 52152.94              |
| Sameer Kohli  | 71800          | 52152.94              |
| Nisha Verma   | 66600          | 52152.94              |
+---------------+----------------+-----------------------+
```

### 💡 Approach

Total per customer first, then `AVG(total) OVER ()` across customers. The average is over customers who ordered, as the question says.

### ✅ Solution (SQL Server)

```sql
WITH customer_spending AS (
    SELECT customer_id, SUM(amount) AS total_spending
    FROM orders
    GROUP BY customer_id
),
average_customer_spending AS (
    SELECT c.customer_name, cs.total_spending,
           CAST(ROUND(AVG(cs.total_spending) OVER (), 2) AS DECIMAL(12,2)) AS avg_customer_spending
    FROM customer_spending cs
    JOIN customers c ON cs.customer_id = c.customer_id
)
SELECT customer_name, total_spending, avg_customer_spending
FROM average_customer_spending
WHERE total_spending > avg_customer_spending
ORDER BY total_spending DESC;
```

**Change from MySQL:** Logic fix: same renaming and rounding as PostgreSQL, with the average cast to DECIMAL(12,2).

[⬆ Back to contents](#-contents)

---

<a id="q93"></a>

## Q93. Find the first purchase date, second purchase date, and days between them for every customer who has ordered.

**Pattern:** Pivot first and second row

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+----------------+-----------------+--------------+
| customer_name | first_purchase | second_purchase | days_between |
+---------------+----------------+-----------------+--------------+
| Amit Sharma   | 2023-01-15     | 2023-02-20      | 36           |
| Bhavna Patel  | 2023-01-28     | 2023-04-02      | 64           |
| Chetan Reddy  | 2023-02-12     | 2023-05-25      | 102          |
| Divya Nair    | 2023-03-05     | 2023-03-09      | 4            |
| Esha Kapoor   | 2023-03-20     | 2023-08-30      | 163          |
| Farah Khan    | 2023-05-10     | 2024-11-05      | 545          |
| Gopal Iyer    | 2023-06-20     | 2023-10-21      | 123          |
| Harsh Vardhan | 2023-08-15     | 2023-12-05      | 112          |
| Isha Malik    | 2023-09-20     | 2024-09-15      | 361          |
| Jatin Arora   | 2023-11-25     | 2023-12-12      | 17           |
| Kiran Desai   | 2024-01-10     | 2024-02-20      | 41           |
| Lata Joshi    | 2024-01-30     | 2024-03-08      | 38           |
| Mohit Gupta   | 2024-02-16     | 2024-03-25      | 38           |
| Nisha Verma   | 2024-03-20     | 2024-05-12      | 53           |
| Pallavi Singh | 2024-05-28     | 2024-06-15      | 18           |
| Qasim Ali     | 2024-07-20     | 2024-07-25      | 5            |
| Sameer Kohli  | 2024-10-20     | 2024-10-21      | 1            |
+---------------+----------------+-----------------+--------------+
```

### 💡 Approach

Same as Q44 without the 7-day filter.

### ✅ Solution (SQL Server)

```sql
WITH orders_ranking AS (
    SELECT order_date, customer_id, order_id, amount,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS ranking
    FROM orders
),
order_purchase_date AS (
    SELECT customer_id,
           MAX(CASE WHEN ranking = 1 THEN order_date END) AS first_purchase,
           MAX(CASE WHEN ranking = 2 THEN order_date END) AS second_purchase
    FROM orders_ranking
    GROUP BY customer_id
)
SELECT c.customer_name, o.first_purchase, o.second_purchase,
       DATEDIFF(day, o.first_purchase, o.second_purchase) AS days_between
FROM order_purchase_date o
JOIN customers c ON c.customer_id = o.customer_id
ORDER BY c.customer_name;
```

**Change from MySQL:** DATEDIFF(b, a) becomes DATEDIFF(day, a, b); ORDER BY added.

[⬆ Back to contents](#-contents)

---

<a id="q94"></a>

## Q94. Find the percentage of Completed orders delivered on or before the expected delivery date.

**Pattern:** Conditional aggregation ratio

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+------------------+---------+-------------+
| completed_orders | on_time | on_time_pct |
+------------------+---------+-------------+
| 71               | 56      | 78.87       |
+------------------+---------+-------------+
```

### 💡 Approach

Among completed orders, count those with `delivered_date <= expected_delivery_date`.

### ✅ Solution (SQL Server)

```sql
SELECT COUNT(*) AS completed_orders,
       SUM(CASE WHEN delivered_date <= expected_delivery_date THEN 1 ELSE 0 END) AS on_time,
       CAST(ROUND(SUM(CASE WHEN delivered_date <= expected_delivery_date THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS DECIMAL(5,2)) AS on_time_pct
FROM orders
WHERE status = 'Completed';
```

**Change from MySQL:** Logic fix: same column change as PostgreSQL; the percentage is cast to DECIMAL(5,2).

[⬆ Back to contents](#-contents)

---

<a id="q95"></a>

## Q95. Generate a monthly sales report showing revenue, previous month's revenue, revenue growth %, and cumulative revenue.

**Pattern:** Monthly report: `LAG()` + running `SUM()`

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+---------+---------+--------------+------------+--------------------+
| month   | revenue | prev_revenue | growth_pct | cumulative_revenue |
+---------+---------+--------------+------------+--------------------+
| 2023-01 | 63600   | NULL         | NULL       | 63600              |
| 2023-02 | 36000   | 63600        | -43.40     | 99600              |
| 2023-03 | 10000   | 36000        | -72.22     | 109600             |
| 2023-04 | 13600   | 10000        | 36.00      | 123200             |
| 2023-05 | 5500    | 13600        | -59.56     | 128700             |
| 2023-06 | 6000    | 5500         | 9.09       | 134700             |
| 2023-07 | 30000   | 6000         | 400.00     | 164700             |
| 2023-08 | 5000    | 30000        | -83.33     | 169700             |
| 2023-09 | 63600   | 5000         | 1172.00    | 233300             |
| 2023-10 | 26000   | 63600        | -59.12     | 259300             |
| 2023-11 | 67000   | 26000        | 157.69     | 326300             |
| 2023-12 | 36900   | 67000        | -44.93     | 363200             |
| 2024-01 | 32400   | 36900        | -12.20     | 395600             |
| 2024-02 | 66000   | 32400        | 103.70     | 461600             |
| 2024-03 | 18800   | 66000        | -71.52     | 480400             |
| 2024-04 | 5600    | 18800        | -70.21     | 486000             |
| 2024-05 | 47400   | 5600         | 746.43     | 533400             |
| 2024-06 | 9000    | 47400        | -81.01     | 542400             |
| 2024-07 | 44200   | 9000         | 391.11     | 586600             |
| 2024-08 | 66800   | 44200        | 51.13      | 653400             |
| 2024-09 | 34800   | 66800        | -47.90     | 688200             |
| 2024-10 | 67800   | 34800        | 94.83      | 756000             |
| 2024-11 | 48500   | 67800        | -28.47     | 804500             |
| 2024-12 | 82100   | 48500        | 69.28      | 886600             |
+---------+---------+--------------+------------+--------------------+
```

### 💡 Approach

Aggregate to one row per month, then add three window columns on the same ordering: `LAG(revenue)` for the previous month, `(revenue - prev) / prev * 100` for growth, and a running `SUM()` for cumulative revenue. This combines Q5 and Q29.

### ✅ Solution (SQL Server)

```sql
WITH monthly AS (
    SELECT FORMAT(order_date, 'yyyy-MM') AS month,
           SUM(amount) AS revenue
    FROM orders
    GROUP BY FORMAT(order_date, 'yyyy-MM')
)
SELECT month,
       revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_revenue,
       CAST(ROUND((revenue - LAG(revenue) OVER (ORDER BY month)) * 100.0
             / LAG(revenue) OVER (ORDER BY month), 2) AS DECIMAL(10,2)) AS growth_pct,
       SUM(revenue) OVER (ORDER BY month
                          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_revenue
FROM monthly
ORDER BY month;
```

**Change from MySQL:** DATE_FORMAT becomes FORMAT(d,'yyyy-MM'), and growth_pct uses * 100.0 and a cast to DECIMAL(10,2).

[⬆ Back to contents](#-contents)

---

<a id="q96"></a>

## Q96. Find customers who purchased the same product more than once (in different orders).

**Pattern:** `COUNT(DISTINCT order_id)` per pair

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        order_items (order_item_id, order_id, product_id, quantity, unit_price)
        products (product_id, product_name, category, price)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+--------------+-----------------+
| customer_name | product_name | times_purchased |
+---------------+--------------+-----------------+
| Amit Sharma   | Laptop       | 2               |
| Amit Sharma   | Smartphone   | 2               |
| Amit Sharma   | Headphones   | 3               |
| Amit Sharma   | Mouse        | 2               |
| Amit Sharma   | T-Shirt      | 3               |
| Amit Sharma   | Jeans        | 2               |
| Amit Sharma   | Jacket       | 2               |
| Amit Sharma   | Python Guide | 2               |
| Bhavna Patel  | T-Shirt      | 2               |
| Bhavna Patel  | Jeans        | 2               |
| Divya Nair    | SQL Handbook | 3               |
| Gopal Iyer    | Bookshelf    | 2               |
| Kiran Desai   | Smartphone   | 2               |
| Pallavi Singh | T-Shirt      | 2               |
+---------------+--------------+-----------------+
```

### 💡 Approach

Group by customer and product and count *distinct orders*, not rows or quantity. "More than once in different orders" means `COUNT(DISTINCT o.order_id) > 1`.

### ✅ Solution (SQL Server)

```sql
SELECT c.customer_name, p.product_name,
       COUNT(DISTINCT o.order_id) AS times_purchased
FROM orders o
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products    p  ON p.product_id  = oi.product_id
JOIN customers   c  ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, p.product_id, p.product_name
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY c.customer_id, p.product_id;
```

[⬆ Back to contents](#-contents)

---

<a id="q97"></a>

## Q97. Find the highest-paid employee without using MAX(), ORDER BY, or LIMIT.

**Pattern:** Max without `MAX`/`ORDER BY`/`LIMIT`: `NOT EXISTS`

**Tables**

```text
Table: employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date)
```

**Expected Output**

```text
+--------------+--------+
| emp_name     | salary |
+--------------+--------+
| Vikram Mehta | 250000 |
+--------------+--------+
```

### 💡 Approach

The highest-paid employee is the one for whom no other employee earns more. `NOT EXISTS (SELECT 1 FROM employees x WHERE x.salary > e.salary)` says exactly that and returns every person if there is a tie. An alternative is `salary >= ALL (SELECT salary FROM employees)`.

### ✅ Solution (SQL Server)

```sql
SELECT e.emp_name, e.salary
FROM employees e
WHERE NOT EXISTS (
    SELECT 1
    FROM employees x
    WHERE x.salary > e.salary
);
```

[⬆ Back to contents](#-contents)

---

<a id="q98"></a>

## Q98. Find the number of customers acquired (signup_date) in each month and how many of them made their first purchase within 30 days of signing up.

**Pattern:** Acquisition + conversion within N days

**Tables**

```text
Tables: customers (customer_id, customer_name, region, signup_date)
        orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+--------------+--------------------+---------------------------+
| signup_month | customers_acquired | first_purchase_within_30d |
+--------------+--------------------+---------------------------+
| 2023-01      | 3                  | 2                         |
| 2023-02      | 1                  | 1                         |
| 2023-03      | 1                  | 1                         |
| 2023-04      | 1                  | 0                         |
| 2023-05      | 1                  | 1                         |
| 2023-08      | 1                  | 1                         |
| 2023-09      | 1                  | 1                         |
| 2023-11      | 1                  | 1                         |
| 2024-01      | 3                  | 2                         |
| 2024-02      | 1                  | 1                         |
| 2024-04      | 1                  | 0                         |
| 2024-05      | 1                  | 1                         |
| 2024-07      | 1                  | 1                         |
| 2024-08      | 1                  | 0                         |
| 2024-09      | 1                  | 0                         |
| 2024-11      | 1                  | 0                         |
+--------------+--------------------+---------------------------+
```

### 💡 Approach

Find each customer's first order date, `LEFT JOIN` it to customers so non-buyers stay, group by signup month and count. Converted within 30 days = `DATEDIFF(first_order, signup)` between 0 and 30. Non-buyers have `NULL` and count as 0.

### ✅ Solution (SQL Server)

```sql
WITH first_order AS (
    SELECT customer_id, MIN(order_date) AS first_order_date
    FROM orders
    GROUP BY customer_id
)
SELECT FORMAT(c.signup_date, 'yyyy-MM') AS signup_month,
       COUNT(*) AS customers_acquired,
       SUM(CASE WHEN DATEDIFF(day, c.signup_date, f.first_order_date) BETWEEN 0 AND 30
                THEN 1 ELSE 0 END) AS first_purchase_within_30d
FROM customers c
LEFT JOIN first_order f ON f.customer_id = c.customer_id
GROUP BY FORMAT(c.signup_date, 'yyyy-MM')
ORDER BY signup_month;
```

**Change from MySQL:** DATE_FORMAT becomes FORMAT(d,'yyyy-MM') and DATEDIFF(a, b) becomes DATEDIFF(day, b, a).

[⬆ Back to contents](#-contents)

---

<a id="q99"></a>

## Q99. Perform cohort retention analysis: cohort = month of first purchase (2024-01 to 2024-09 cohorts). Show cohort size and the % of the cohort that purchased in month 0, 1, 2 and 3 after the first purchase.

**Pattern:** Cohort retention

**Tables**

```text
Table: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
```

**Expected Output**

```text
+--------------+-------------+-------------+-------------+-------------+-------------+
| cohort_month | cohort_size | month_0_pct | month_1_pct | month_2_pct | month_3_pct |
+--------------+-------------+-------------+-------------+-------------+-------------+
| 2024-01      | 2           | 100.00      | 50.00       | 50.00       | 0.00        |
| 2024-02      | 1           | 100.00      | 100.00      | 0.00        | 0.00        |
| 2024-03      | 1           | 100.00      | 0.00        | 100.00      | 0.00        |
| 2024-05      | 1           | 100.00      | 100.00      | 0.00        | 100.00      |
| 2024-07      | 1           | 100.00      | 100.00      | 0.00        | 0.00        |
+--------------+-------------+-------------+-------------+-------------+-------------+
```

### 💡 Approach

1) Reduce orders to distinct (customer, month). 2) The cohort is each customer's first month. 3) `TIMESTAMPDIFF(MONTH, cohort, order_month)` gives the month number (0 = first month). 4) For each cohort, count distinct customers active at months 0 to 3 and divide by the cohort size. Month 0 is always 100% by definition.

### ✅ Solution (SQL Server)

```sql
WITH customer_months AS (
    SELECT DISTINCT customer_id,
           DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS order_month
    FROM orders
),
cohorts AS (
    SELECT customer_id, MIN(order_month) AS cohort_month
    FROM customer_months
    GROUP BY customer_id
),
activity AS (
    SELECT co.cohort_month, co.customer_id,
           DATEDIFF(month, co.cohort_month, cm.order_month) AS month_number
    FROM cohorts co
    JOIN customer_months cm ON cm.customer_id = co.customer_id
)
SELECT FORMAT(activity.cohort_month, 'yyyy-MM') AS cohort_month,
       COUNT(DISTINCT customer_id) AS cohort_size,
       CAST(ROUND(COUNT(DISTINCT CASE WHEN month_number = 0 THEN customer_id END) * 100.0 / COUNT(DISTINCT customer_id), 2) AS DECIMAL(5,2)) AS month_0_pct,
       CAST(ROUND(COUNT(DISTINCT CASE WHEN month_number = 1 THEN customer_id END) * 100.0 / COUNT(DISTINCT customer_id), 2) AS DECIMAL(5,2)) AS month_1_pct,
       CAST(ROUND(COUNT(DISTINCT CASE WHEN month_number = 2 THEN customer_id END) * 100.0 / COUNT(DISTINCT customer_id), 2) AS DECIMAL(5,2)) AS month_2_pct,
       CAST(ROUND(COUNT(DISTINCT CASE WHEN month_number = 3 THEN customer_id END) * 100.0 / COUNT(DISTINCT customer_id), 2) AS DECIMAL(5,2)) AS month_3_pct
FROM activity
WHERE activity.cohort_month BETWEEN '2024-01-01' AND '2024-09-01'
GROUP BY activity.cohort_month
ORDER BY activity.cohort_month;
```

**Change from MySQL:** Month start uses DATEFROMPARTS, TIMESTAMPDIFF(MONTH, a, b) becomes DATEDIFF(month, a, b), * 100 becomes * 100.0, and percentages are cast to DECIMAL(5,2).

[⬆ Back to contents](#-contents)

---

<a id="q100"></a>

## Q100. For each customer, calculate their first purchase amount, latest purchase amount, total spending, and percentage change between first and latest purchase.

**Pattern:** First and last row per group + totals

**Tables**

```text
Tables: orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date)
        customers (customer_id, customer_name, region, signup_date)
```

**Expected Output**

```text
+---------------+--------------+---------------+----------------+------------+
| customer_name | first_amount | latest_amount | total_spending | pct_change |
+---------------+--------------+---------------+----------------+------------+
| Amit Sharma   | 60000        | 60000         | 220800         | 0.00       |
| Bhavna Patel  | 3600         | 900           | 83800          | -75.00     |
| Chetan Reddy  | 30000        | 3000          | 105700         | -90.00     |
| Divya Nair    | 900          | 900           | 6800           | 0.00       |
| Esha Kapoor   | 8000         | 3500          | 15400          | -56.25     |
| Farah Khan    | 2000         | 3000          | 5000           | 50.00      |
| Gopal Iyer    | 6000         | 18000         | 24000          | 200.00     |
| Harsh Vardhan | 3800         | 30000         | 33800          | 689.47     |
| Isha Malik    | 3600         | 30000         | 33600          | 733.33     |
| Jatin Arora   | 7000         | 900           | 7900           | -87.14     |
| Kiran Desai   | 30000        | 30000         | 73200          | 0.00       |
| Lata Joshi    | 1800         | 12000         | 22900          | 566.67     |
| Mohit Gupta   | 60000        | 12000         | 76800          | -80.00     |
| Nisha Verma   | 6000         | 60000         | 66600          | 900.00     |
| Pallavi Singh | 30000        | 1200          | 34400          | -96.00     |
| Qasim Ali     | 2400         | 900           | 4100           | -62.50     |
| Sameer Kohli  | 60800        | 8000          | 71800          | -86.84     |
+---------------+--------------+---------------+----------------+------------+
```

### 💡 Approach

Number each customer's orders both ways (oldest first and newest first). Row 1 of each gives the first and latest amounts. Pivot them with `MAX(CASE ...)` alongside `SUM(amount)`, then compute `(latest - first) / first * 100`.

### ✅ Solution (SQL Server)

```sql
WITH ranked AS (
    SELECT customer_id, amount,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id)           AS first_rn,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC, order_id DESC) AS last_rn
    FROM orders
),
summary AS (
    SELECT customer_id,
           MAX(CASE WHEN first_rn = 1 THEN amount END) AS first_amount,
           MAX(CASE WHEN last_rn  = 1 THEN amount END) AS latest_amount,
           SUM(amount)                                 AS total_spending
    FROM ranked
    GROUP BY customer_id
)
SELECT c.customer_name, s.first_amount, s.latest_amount, s.total_spending,
       CAST(ROUND((s.latest_amount - s.first_amount) * 100.0 / s.first_amount, 2) AS DECIMAL(10,2)) AS pct_change
FROM summary s
JOIN customers c ON c.customer_id = s.customer_id
ORDER BY c.customer_name;
```

**Change from MySQL:** pct_change uses * 100.0 and a cast to DECIMAL(10,2) to keep two decimals.

[⬆ Back to contents](#-contents)

---
