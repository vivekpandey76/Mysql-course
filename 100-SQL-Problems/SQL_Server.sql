-- =====================================================================
-- 100 SQL Interview Problems : DATASET (SQL Server)
-- Run this whole file once, then solve the questions in
-- SQL_Server_Solutions.md
--
-- For SQL Server 2019+ (DROP TABLE IF EXISTS needs 2016+).
-- Setup (SSMS / Azure Data Studio / sqlcmd):
--         CREATE DATABASE sql100;
--         GO
--         USE sql100;
--         GO
--   then run this file:  sqlcmd -d sql100 -i SQL_Server.sql
-- All tables are shared across the 100 questions.
--
--   departments   8 rows   (2 departments with no employees)
--   employees    30 rows   (2 employees with no department, salary ties, same hire dates)
--   customers    20 rows   (3 customers who never ordered)
--   products     14 rows   (2 products never ordered)
--   orders       80 rows   (Jan 2023 - Dec 2024, order_id has gaps)
--   order_items  87 rows
--   users        10 rows   (duplicate emails)
--   product_stock 38 rows  (daily stock flags, Dec 2024)
--
-- Reference "today" for every relative-date question: 2024-12-31
-- =====================================================================

SET NOCOUNT ON;

DROP TABLE IF EXISTS product_stock;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;
DROP TABLE IF EXISTS users;

CREATE TABLE departments (
    dept_id     INT PRIMARY KEY,
    dept_name   VARCHAR(50) NOT NULL,
    location    VARCHAR(50)
);

CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,
    emp_name    VARCHAR(100) NOT NULL,
    dept_id     INT NULL,              -- NULL = not assigned to any department
    manager_id  INT NULL,              -- NULL = top of the hierarchy (CEO)
    salary      DECIMAL(12,2) NOT NULL,
    hire_date   DATE NOT NULL,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id)
);

CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    region        VARCHAR(20) NOT NULL,
    signup_date   DATE NOT NULL
);

CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    product_name  VARCHAR(100) NOT NULL,
    category      VARCHAR(50) NOT NULL,
    price         DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id               INT PRIMARY KEY,   -- has intentional gaps (Q82)
    customer_id            INT NOT NULL,
    order_date             DATE NOT NULL,
    status                 VARCHAR(20) NOT NULL,  -- Completed / Pending / Cancelled
    amount                 DECIMAL(12,2) NOT NULL,  -- = SUM(quantity * unit_price) of its items
    coupon_code            VARCHAR(20) NULL,
    expected_delivery_date DATE NOT NULL,
    delivered_date         DATE NULL,            -- filled only for Completed orders
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id      INT NOT NULL,
    product_id    INT NOT NULL,
    quantity      INT NOT NULL,
    unit_price    DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE users (
    user_id     INT PRIMARY KEY,
    user_name   VARCHAR(50) NOT NULL,
    email       VARCHAR(100) NOT NULL,   -- contains duplicates (Q4, Q31)
    created_at  DATE NOT NULL
);

CREATE TABLE product_stock (
    product_id  INT NOT NULL,
    stock_date  DATE NOT NULL,
    in_stock    INT NOT NULL,            -- 1 = in stock, 0 = out of stock
    PRIMARY KEY (product_id, stock_date),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ---------------------------------------------------------------- DATA

INSERT INTO departments (dept_id, dept_name, location) VALUES
    (1, 'Engineering', 'Bengaluru'),
    (2, 'Sales', 'Mumbai'),
    (3, 'Marketing', 'Mumbai'),
    (4, 'HR', 'Pune'),
    (5, 'Finance', 'Delhi'),
    (6, 'Operations', 'Delhi'),
    (7, 'Legal', 'Delhi'),
    (8, 'Research', 'Hyderabad');

INSERT INTO employees (emp_id, emp_name, dept_id, manager_id, salary, hire_date) VALUES
    (1, 'Vikram Mehta', 6, NULL, 250000.00, '2015-01-10'),
    (2, 'Priya Sharma', 1, 1, 180000.00, '2016-03-15'),
    (3, 'Arjun Nair', 2, 1, 120000.00, '2017-06-01'),
    (4, 'Neha Gupta', 3, 1, 110000.00, '2018-02-20'),
    (5, 'Sanjay Rao', 4, 1, 95000.00, '2016-08-11'),
    (6, 'Meera Iyer', 5, 1, 130000.00, '2017-11-05'),
    (7, 'Rohan Das', 1, 2, 150000.00, '2018-04-12'),
    (8, 'Aman Verma', 1, 2, 150000.00, '2019-07-01'),
    (9, 'Kavya Reddy', 1, 2, 120000.00, '2020-01-15'),
    (10, 'Karan Singh', 1, 2, 95000.00, '2021-09-01'),
    (11, 'Sneha Joshi', 1, 2, 120000.00, '2022-03-10'),
    (12, 'Ishaan Malhotra', 1, 2, 185000.00, '2015-05-20'),
    (13, 'Tanya Kapoor', 1, 2, 70000.00, '2024-12-10'),
    (14, 'Rahul Bose', 2, 3, 85000.00, '2019-02-14'),
    (15, 'Anjali Sen', 2, 3, 125000.00, '2020-06-01'),
    (16, 'Deepak Yadav', 2, 3, 85000.00, '2021-05-17'),
    (17, 'Pooja Pillai', 2, 3, 72000.00, '2022-08-08'),
    (18, 'Nikhil Jain', 2, 3, 60000.00, '2024-12-16'),
    (19, 'Farhan Ali', 2, 3, 72000.00, '2022-08-08'),
    (20, 'Aditya Narayan', 3, 4, 90000.00, '2019-10-03'),
    (21, 'Simran Kaur', 3, 4, 90000.00, '2020-11-23'),
    (22, 'Varun Bhatia', 3, 4, 65000.00, '2023-01-09'),
    (23, 'Lakshmi Menon', 4, 5, 60000.00, '2021-01-04'),
    (24, 'Suresh Pandey', 5, 6, 130000.00, '2016-02-01'),
    (25, 'Divya Rao', 5, 6, 98000.00, '2019-12-12'),
    (26, 'Harish Kulkarni', 5, 6, 98000.00, '2020-05-25'),
    (27, 'Manoj Tiwari', 6, 1, 75000.00, '2018-09-09'),
    (28, 'Rekha Saxena', 6, 27, 68000.00, '2024-12-20'),
    (29, 'Kunal Shah', NULL, 1, 50000.00, '2024-03-01'),
    (30, 'Ayaan Khan', NULL, 1, 45000.00, '2024-06-15');

INSERT INTO customers (customer_id, customer_name, region, signup_date) VALUES
    (1, 'Amit Sharma', 'North', '2023-01-05'),
    (2, 'Bhavna Patel', 'West', '2023-01-20'),
    (3, 'Chetan Reddy', 'South', '2023-02-10'),
    (4, 'Divya Nair', 'South', '2023-03-01'),
    (5, 'Esha Kapoor', 'North', '2023-01-10'),
    (6, 'Farah Khan', 'West', '2023-05-02'),
    (7, 'Gopal Iyer', 'South', '2023-04-02'),
    (8, 'Harsh Vardhan', 'East', '2023-08-09'),
    (9, 'Isha Malik', 'North', '2023-09-14'),
    (10, 'Jatin Arora', 'East', '2023-11-01'),
    (11, 'Kiran Desai', 'West', '2024-01-03'),
    (12, 'Lata Joshi', 'East', '2024-01-25'),
    (13, 'Mohit Gupta', 'North', '2024-02-14'),
    (14, 'Nisha Verma', 'South', '2024-01-15'),
    (15, 'Om Prakash', 'East', '2024-04-18'),
    (16, 'Pallavi Singh', 'West', '2024-05-22'),
    (17, 'Qasim Ali', 'North', '2024-07-08'),
    (18, 'Ritu Chawla', 'South', '2024-09-10'),
    (19, 'Sameer Kohli', 'East', '2024-08-01'),
    (20, 'Tara Bose', 'West', '2024-11-20');

INSERT INTO products (product_id, product_name, category, price) VALUES
    (1, 'Laptop', 'Electronics', 60000.00),
    (2, 'Smartphone', 'Electronics', 30000.00),
    (3, 'Headphones', 'Electronics', 3000.00),
    (4, 'Mouse', 'Electronics', 800.00),
    (5, 'Office Chair', 'Furniture', 8000.00),
    (6, 'Study Table', 'Furniture', 12000.00),
    (7, 'Bookshelf', 'Furniture', 6000.00),
    (8, 'T-Shirt', 'Clothing', 600.00),
    (9, 'Jeans', 'Clothing', 1800.00),
    (10, 'Jacket', 'Clothing', 3500.00),
    (11, 'SQL Handbook', 'Books', 900.00),
    (12, 'Python Guide', 'Books', 1100.00),
    (13, 'Smartwatch', 'Electronics', 15000.00),
    (14, 'Sofa', 'Furniture', 45000.00);

INSERT INTO orders (order_id, customer_id, order_date, status, amount, coupon_code, expected_delivery_date, delivered_date) VALUES
    (1001, 1, '2023-01-15', 'Completed', 60000.00, 'NEW10', '2023-01-20', '2023-01-19'),
    (1002, 2, '2023-01-28', 'Completed', 3600.00, NULL, '2023-02-01', '2023-02-02'),
    (1003, 3, '2023-02-12', 'Completed', 30000.00, NULL, '2023-02-17', '2023-02-17'),
    (1004, 1, '2023-02-20', 'Completed', 6000.00, NULL, '2023-02-24', '2023-02-23'),
    (1005, 4, '2023-03-05', 'Completed', 900.00, NULL, '2023-03-08', '2023-03-08'),
    (1006, 4, '2023-03-09', 'Completed', 1100.00, 'BOOK5', '2023-03-12', '2023-03-13'),
    (1007, 5, '2023-03-20', 'Cancelled', 8000.00, NULL, '2023-03-26', NULL),
    (1008, 2, '2023-04-02', 'Completed', 12000.00, NULL, '2023-04-09', '2023-04-08'),
    (1009, 1, '2023-04-18', 'Completed', 1600.00, NULL, '2023-04-21', '2023-04-20'),
    (1010, 6, '2023-05-10', 'Completed', 2000.00, NULL, '2023-05-14', '2023-05-14'),
    (1011, 3, '2023-05-25', 'Pending', 3500.00, NULL, '2023-05-30', NULL),
    (1012, 7, '2023-06-20', 'Completed', 6000.00, NULL, '2023-06-26', '2023-06-28'),
    (1014, 1, '2023-07-04', 'Completed', 30000.00, 'SUMMER', '2023-07-09', '2023-07-08'),
    (1015, 8, '2023-08-15', 'Completed', 3800.00, NULL, '2023-08-19', '2023-08-19'),
    (1016, 5, '2023-08-30', 'Completed', 1200.00, NULL, '2023-09-02', '2023-09-02'),
    (1017, 2, '2023-09-12', 'Cancelled', 60000.00, NULL, '2023-09-17', NULL),
    (1018, 9, '2023-09-20', 'Completed', 3600.00, 'FEST20', '2023-09-24', '2023-09-23'),
    (1019, 1, '2023-10-08', 'Completed', 8000.00, 'FEST20', '2023-10-14', '2023-10-14'),
    (1020, 7, '2023-10-21', 'Completed', 18000.00, NULL, '2023-10-28', '2023-10-30'),
    (1021, 3, '2023-11-11', 'Completed', 60000.00, 'SALE11', '2023-11-16', '2023-11-15'),
    (1022, 10, '2023-11-25', 'Completed', 7000.00, NULL, '2023-11-30', '2023-11-30'),
    (1023, 8, '2023-12-05', 'Completed', 30000.00, NULL, '2023-12-10', '2023-12-11'),
    (1024, 10, '2023-12-12', 'Completed', 900.00, NULL, '2023-12-15', '2023-12-15'),
    (1025, 1, '2023-12-20', 'Completed', 3000.00, NULL, '2023-12-24', '2023-12-23'),
    (1026, 4, '2023-12-28', 'Completed', 3000.00, NULL, '2024-01-01', '2024-01-01'),
    (1029, 1, '2024-01-05', 'Completed', 600.00, 'NEW24', '2024-01-09', '2024-01-09'),
    (1030, 11, '2024-01-10', 'Completed', 30000.00, NULL, '2024-01-15', '2024-01-15'),
    (1031, 12, '2024-01-30', 'Completed', 1800.00, NULL, '2024-02-02', '2024-02-02'),
    (1032, 1, '2024-02-03', 'Completed', 3000.00, NULL, '2024-02-07', '2024-02-08'),
    (1033, 13, '2024-02-16', 'Completed', 60000.00, NULL, '2024-02-21', '2024-02-23'),
    (1034, 11, '2024-02-20', 'Completed', 1200.00, NULL, '2024-02-24', '2024-02-24'),
    (1035, 2, '2024-02-22', 'Completed', 1800.00, NULL, '2024-02-26', '2024-02-26'),
    (1036, 12, '2024-03-08', 'Completed', 1100.00, NULL, '2024-03-11', '2024-03-11'),
    (1037, 1, '2024-03-10', 'Completed', 800.00, NULL, '2024-03-13', '2024-03-13'),
    (1038, 1, '2024-03-11', 'Completed', 1100.00, NULL, '2024-03-14', '2024-03-14'),
    (1039, 3, '2024-03-15', 'Completed', 8000.00, NULL, '2024-03-21', '2024-03-21'),
    (1040, 14, '2024-03-20', 'Completed', 6000.00, NULL, '2024-03-26', '2024-03-25'),
    (1041, 13, '2024-03-25', 'Completed', 1800.00, NULL, '2024-03-29', '2024-03-30'),
    (1042, 1, '2024-04-07', 'Completed', 3500.00, NULL, '2024-04-12', '2024-04-13'),
    (1043, 3, '2024-04-12', 'Completed', 1200.00, NULL, '2024-04-16', '2024-04-16'),
    (1044, 5, '2024-04-25', 'Completed', 900.00, NULL, '2024-04-28', '2024-04-28'),
    (1045, 11, '2024-05-02', 'Cancelled', 12000.00, NULL, '2024-05-09', NULL),
    (1046, 14, '2024-05-12', 'Completed', 600.00, NULL, '2024-05-16', '2024-05-16'),
    (1047, 1, '2024-05-14', 'Completed', 1800.00, NULL, '2024-05-18', '2024-05-18'),
    (1048, 3, '2024-05-20', 'Completed', 3000.00, NULL, '2024-05-24', '2024-05-25'),
    (1049, 16, '2024-05-28', 'Completed', 30000.00, NULL, '2024-06-02', '2024-06-01'),
    (1051, 2, '2024-06-01', 'Completed', 600.00, NULL, '2024-06-04', '2024-06-04'),
    (1052, 2, '2024-06-02', 'Completed', 800.00, NULL, '2024-06-05', '2024-06-05'),
    (1053, 2, '2024-06-03', 'Completed', 1100.00, NULL, '2024-06-06', '2024-06-07'),
    (1054, 2, '2024-06-04', 'Completed', 3000.00, NULL, '2024-06-07', '2024-06-07'),
    (1055, 16, '2024-06-15', 'Completed', 800.00, NULL, '2024-06-18', '2024-06-18'),
    (1056, 1, '2024-06-18', 'Completed', 900.00, 'MID50', '2024-06-21', '2024-06-21'),
    (1057, 5, '2024-06-25', 'Completed', 1800.00, NULL, '2024-06-29', '2024-06-29'),
    (1058, 12, '2024-07-03', 'Completed', 8000.00, NULL, '2024-07-09', '2024-07-10'),
    (1059, 1, '2024-07-09', 'Completed', 30000.00, NULL, '2024-07-14', '2024-07-14'),
    (1060, 13, '2024-07-15', 'Pending', 3000.00, NULL, '2024-07-19', NULL),
    (1061, 17, '2024-07-20', 'Completed', 2400.00, NULL, '2024-07-24', '2024-07-24'),
    (1062, 17, '2024-07-25', 'Completed', 800.00, NULL, '2024-07-28', '2024-07-28'),
    (1063, 16, '2024-08-10', 'Completed', 600.00, NULL, '2024-08-14', '2024-08-14'),
    (1064, 1, '2024-08-12', 'Completed', 1800.00, NULL, '2024-08-16', '2024-08-16'),
    (1065, 17, '2024-08-18', 'Completed', 900.00, NULL, '2024-08-21', '2024-08-21'),
    (1066, 5, '2024-08-22', 'Completed', 3500.00, NULL, '2024-08-27', '2024-08-28'),
    (1067, 14, '2024-08-28', 'Completed', 60000.00, 'BIGSALE', '2024-09-02', '2024-09-02'),
    (1068, 1, '2024-09-06', 'Completed', 3000.00, NULL, '2024-09-10', '2024-09-10'),
    (1069, 9, '2024-09-15', 'Cancelled', 30000.00, NULL, '2024-09-20', NULL),
    (1070, 4, '2024-09-21', 'Completed', 900.00, NULL, '2024-09-24', '2024-09-24'),
    (1071, 4, '2024-09-21', 'Completed', 900.00, NULL, '2024-09-24', '2024-09-24'),
    (1072, 1, '2024-10-03', 'Completed', 2200.00, NULL, '2024-10-06', '2024-10-06'),
    (1073, 16, '2024-10-10', 'Completed', 1800.00, NULL, '2024-10-14', '2024-10-15'),
    (1074, 19, '2024-10-20', 'Completed', 60800.00, NULL, '2024-10-25', '2024-10-24'),
    (1075, 19, '2024-10-21', 'Completed', 3000.00, NULL, '2024-10-25', '2024-10-25'),
    (1076, 1, '2024-11-02', 'Completed', 3500.00, 'DIWALI', '2024-11-07', '2024-11-07'),
    (1077, 6, '2024-11-05', 'Completed', 3000.00, NULL, '2024-11-09', '2024-11-09'),
    (1078, 11, '2024-11-15', 'Completed', 30000.00, NULL, '2024-11-20', '2024-11-21'),
    (1079, 12, '2024-11-28', 'Cancelled', 12000.00, NULL, '2024-12-05', NULL),
    (1080, 1, '2024-12-01', 'Completed', 60000.00, NULL, '2024-12-06', '2024-12-05'),
    (1081, 19, '2024-12-05', 'Pending', 8000.00, NULL, '2024-12-11', NULL),
    (1082, 2, '2024-12-10', 'Completed', 900.00, NULL, '2024-12-13', '2024-12-13'),
    (1083, 16, '2024-12-12', 'Pending', 1200.00, NULL, '2024-12-16', NULL),
    (1084, 13, '2024-12-20', 'Completed', 12000.00, NULL, '2024-12-27', '2024-12-26');

INSERT INTO order_items (order_item_id, order_id, product_id, quantity, unit_price) VALUES
    (1, 1001, 1, 1, 60000.00),
    (2, 1002, 8, 3, 600.00),
    (3, 1002, 9, 1, 1800.00),
    (4, 1003, 2, 1, 30000.00),
    (5, 1004, 3, 2, 3000.00),
    (6, 1005, 11, 1, 900.00),
    (7, 1006, 12, 1, 1100.00),
    (8, 1007, 5, 1, 8000.00),
    (9, 1008, 6, 1, 12000.00),
    (10, 1009, 4, 2, 800.00),
    (11, 1010, 11, 1, 900.00),
    (12, 1010, 12, 1, 1100.00),
    (13, 1011, 10, 1, 3500.00),
    (14, 1012, 7, 1, 6000.00),
    (15, 1014, 2, 1, 30000.00),
    (16, 1015, 3, 1, 3000.00),
    (17, 1015, 4, 1, 800.00),
    (18, 1016, 8, 2, 600.00),
    (19, 1017, 1, 1, 60000.00),
    (20, 1018, 9, 2, 1800.00),
    (21, 1019, 5, 1, 8000.00),
    (22, 1020, 6, 1, 12000.00),
    (23, 1020, 7, 1, 6000.00),
    (24, 1021, 1, 1, 60000.00),
    (25, 1022, 10, 2, 3500.00),
    (26, 1023, 2, 1, 30000.00),
    (27, 1024, 11, 1, 900.00),
    (28, 1025, 9, 1, 1800.00),
    (29, 1025, 8, 2, 600.00),
    (30, 1026, 3, 1, 3000.00),
    (31, 1029, 8, 1, 600.00),
    (32, 1030, 2, 1, 30000.00),
    (33, 1031, 11, 2, 900.00),
    (34, 1032, 3, 1, 3000.00),
    (35, 1033, 1, 1, 60000.00),
    (36, 1034, 8, 2, 600.00),
    (37, 1035, 9, 1, 1800.00),
    (38, 1036, 12, 1, 1100.00),
    (39, 1037, 4, 1, 800.00),
    (40, 1038, 12, 1, 1100.00),
    (41, 1039, 5, 1, 8000.00),
    (42, 1040, 7, 1, 6000.00),
    (43, 1041, 9, 1, 1800.00),
    (44, 1042, 10, 1, 3500.00),
    (45, 1043, 8, 2, 600.00),
    (46, 1044, 11, 1, 900.00),
    (47, 1045, 6, 1, 12000.00),
    (48, 1046, 8, 1, 600.00),
    (49, 1047, 9, 1, 1800.00),
    (50, 1048, 3, 1, 3000.00),
    (51, 1049, 2, 1, 30000.00),
    (52, 1051, 8, 1, 600.00),
    (53, 1052, 4, 1, 800.00),
    (54, 1053, 12, 1, 1100.00),
    (55, 1054, 3, 1, 3000.00),
    (56, 1055, 4, 1, 800.00),
    (57, 1056, 11, 1, 900.00),
    (58, 1057, 9, 1, 1800.00),
    (59, 1058, 5, 1, 8000.00),
    (60, 1059, 2, 1, 30000.00),
    (61, 1060, 3, 1, 3000.00),
    (62, 1061, 9, 1, 1800.00),
    (63, 1061, 8, 1, 600.00),
    (64, 1062, 4, 1, 800.00),
    (65, 1063, 8, 1, 600.00),
    (66, 1064, 8, 3, 600.00),
    (67, 1065, 11, 1, 900.00),
    (68, 1066, 10, 1, 3500.00),
    (69, 1067, 1, 1, 60000.00),
    (70, 1068, 3, 1, 3000.00),
    (71, 1069, 2, 1, 30000.00),
    (72, 1070, 11, 1, 900.00),
    (73, 1071, 11, 1, 900.00),
    (74, 1072, 12, 2, 1100.00),
    (75, 1073, 9, 1, 1800.00),
    (76, 1074, 1, 1, 60000.00),
    (77, 1074, 4, 1, 800.00),
    (78, 1075, 3, 1, 3000.00),
    (79, 1076, 10, 1, 3500.00),
    (80, 1077, 3, 1, 3000.00),
    (81, 1078, 2, 1, 30000.00),
    (82, 1079, 6, 1, 12000.00),
    (83, 1080, 1, 1, 60000.00),
    (84, 1081, 5, 1, 8000.00),
    (85, 1082, 11, 1, 900.00),
    (86, 1083, 8, 2, 600.00),
    (87, 1084, 6, 1, 12000.00);

INSERT INTO users (user_id, user_name, email, created_at) VALUES
    (1, 'amit', 'amit@example.com', '2024-01-01'),
    (2, 'bhavna', 'bhavna@example.com', '2024-01-02'),
    (3, 'amit_2', 'amit@example.com', '2024-02-10'),
    (4, 'chetan', 'chetan@example.com', '2024-02-11'),
    (5, 'divya', 'divya@example.com', '2024-03-01'),
    (6, 'bhavna_new', 'bhavna@example.com', '2024-03-15'),
    (7, 'esha', 'esha@example.com', '2024-04-01'),
    (8, 'amit_latest', 'amit@example.com', '2024-05-20'),
    (9, 'farah', 'farah@example.com', '2024-05-21'),
    (10, 'gopal', 'gopal@example.com', '2024-06-01');

INSERT INTO product_stock (product_id, stock_date, in_stock) VALUES
    (1, '2024-12-01', 1),
    (1, '2024-12-02', 1),
    (1, '2024-12-03', 1),
    (1, '2024-12-04', 1),
    (1, '2024-12-05', 0),
    (1, '2024-12-06', 0),
    (1, '2024-12-07', 1),
    (1, '2024-12-08', 1),
    (1, '2024-12-09', 1),
    (1, '2024-12-10', 1),
    (1, '2024-12-11', 1),
    (1, '2024-12-12', 1),
    (1, '2024-12-13', 1),
    (1, '2024-12-14', 1),
    (1, '2024-12-15', 1),
    (1, '2024-12-16', 0),
    (1, '2024-12-17', 1),
    (1, '2024-12-18', 1),
    (1, '2024-12-19', 1),
    (3, '2024-12-01', 1),
    (3, '2024-12-02', 1),
    (3, '2024-12-03', 1),
    (3, '2024-12-04', 1),
    (3, '2024-12-05', 1),
    (3, '2024-12-06', 1),
    (3, '2024-12-07', 1),
    (3, '2024-12-08', 1),
    (3, '2024-12-09', 1),
    (3, '2024-12-10', 1),
    (3, '2024-12-11', 0),
    (3, '2024-12-12', 0),
    (3, '2024-12-13', 0),
    (3, '2024-12-14', 1),
    (3, '2024-12-15', 1),
    (3, '2024-12-16', 1),
    (3, '2024-12-17', 1),
    (3, '2024-12-18', 1),
    (3, '2024-12-19', 1);
