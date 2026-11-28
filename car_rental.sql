-- =====================================================================
-- Car Rental Management System - DBMS Capstone
-- Ayush Kumar, 2501420008, B.Tech CSE (Data Science)
-- MySQL 8.0 or newer (window functions need 8.0)
-- Run the whole file top to bottom in MySQL Workbench.
-- =====================================================================

DROP DATABASE IF EXISTS car_rental;
CREATE DATABASE car_rental;
USE car_rental;

-- =====================================================================
-- PART 1: SCHEMA
-- branches -> cars, customers -> rentals -> payments, maintenance
-- =====================================================================

CREATE TABLE branches (
    branch_id   INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(50)  NOT NULL,
    city        VARCHAR(50)  NOT NULL,
    phone       VARCHAR(15)
);

CREATE TABLE categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(30)    NOT NULL UNIQUE,   -- Hatchback, Sedan, SUV
    daily_rate    DECIMAL(8, 2)  NOT NULL CHECK (daily_rate > 0),
    late_fee_per_day DECIMAL(8, 2) NOT NULL DEFAULT 500
);

CREATE TABLE cars (
    car_id          INT AUTO_INCREMENT PRIMARY KEY,
    registration_no VARCHAR(15) NOT NULL,
    model           VARCHAR(50) NOT NULL,
    make_year       YEAR        NOT NULL,
    category_id     INT         NOT NULL,
    branch_id       INT         NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    FOREIGN KEY (branch_id)   REFERENCES branches(branch_id)
);

CREATE TABLE customers (
    customer_id   INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(60)  NOT NULL,
    email         VARCHAR(80)  NOT NULL,
    phone         VARCHAR(15)  NOT NULL,
    licence_no    VARCHAR(20)  NOT NULL UNIQUE,
    joined_on     DATE         NOT NULL DEFAULT (CURRENT_DATE)
);

-- One row per rental agreement. actual_return is NULL while the car is out.
CREATE TABLE rentals (
    rental_id     INT AUTO_INCREMENT PRIMARY KEY,
    car_id        INT  NOT NULL,
    customer_id   INT  NOT NULL,
    branch_id     INT  NOT NULL,
    pickup_date   DATE NOT NULL,
    return_date   DATE NOT NULL,            -- agreed return date
    actual_return DATE NULL,                -- real return date
    status        ENUM('BOOKED', 'ACTIVE', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'BOOKED',
    FOREIGN KEY (car_id)      REFERENCES cars(car_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id)   REFERENCES branches(branch_id),
    CHECK (return_date >= pickup_date)
);

CREATE TABLE payments (
    payment_id   INT AUTO_INCREMENT PRIMARY KEY,
    rental_id    INT           NOT NULL,
    amount       DECIMAL(10, 2) NOT NULL CHECK (amount >= 0),
    paid_on      DATE          NOT NULL,
    method       ENUM('CASH', 'CARD', 'UPI') NOT NULL,
    FOREIGN KEY (rental_id) REFERENCES rentals(rental_id)
);

-- A car is under maintenance while end_date is NULL.
CREATE TABLE maintenance (
    maintenance_id INT AUTO_INCREMENT PRIMARY KEY,
    car_id         INT          NOT NULL,
    start_date     DATE         NOT NULL,
    end_date       DATE         NULL,
    description    VARCHAR(100),
    FOREIGN KEY (car_id) REFERENCES cars(car_id)
);

-- =====================================================================
-- PART 2: SAMPLE DATA
-- =====================================================================

INSERT INTO branches (branch_name, city, phone) VALUES
('Gurugram Central', 'Gurugram', '0124-4000001'),
('Delhi Airport',    'New Delhi', '011-4000002'),
('Noida Sector 18',  'Noida',    '0120-4000003');

INSERT INTO categories (category_name, daily_rate, late_fee_per_day) VALUES
('Hatchback', 1500, 500),
('Sedan',     2500, 700),
('SUV',       4000, 1000);

INSERT INTO cars (registration_no, model, make_year, category_id, branch_id) VALUES
('HR26AB1001', 'Maruti Swift',     2022, 1, 1),
('HR26AB1002', 'Hyundai i20',      2023, 1, 1),
('HR26AB1003', 'Honda City',       2022, 2, 1),
('HR26AB1004', 'Mahindra XUV700',  2024, 3, 1),
('DL01CD2001', 'Tata Altroz',      2023, 1, 2),
('DL01CD2002', 'Hyundai Verna',    2023, 2, 2),
('DL01CD2003', 'Toyota Innova',    2022, 3, 2),
('DL01CD2004', 'Kia Seltos',       2024, 3, 2),
('UP16EF3001', 'Maruti Baleno',    2022, 1, 3),
('UP16EF3002', 'Skoda Slavia',     2023, 2, 3),
('UP16EF3003', 'Tata Harrier',     2024, 3, 3),
('UP16EF3004', 'Honda Amaze',      2021, 2, 3);

INSERT INTO customers (full_name, email, phone, licence_no, joined_on) VALUES
('Rohan Mehta',   'rohan.mehta@mail.com',   '9810000001', 'DL0120190001', '2025-01-10'),
('Priya Sharma',  'priya.sharma@mail.com',  '9810000002', 'HR2620200002', '2025-02-14'),
('Aman Verma',    'aman.verma@mail.com',    '9810000003', 'UP1620180003', '2025-03-03'),
('Sneha Gupta',   'sneha.gupta@mail.com',   '9810000004', 'DL0420210004', '2025-03-20'),
('Karan Singh',   'karan.singh@mail.com',   '9810000005', 'HR2920170005', '2025-04-01'),
('Neha Kapoor',   'neha.kapoor@mail.com',   '9810000006', 'DL0820220006', '2025-05-05'),
('Vikram Rao',    'vikram.rao@mail.com',    '9810000007', 'UP1420190007', '2025-05-18'),
('Ananya Jain',   'ananya.jain@mail.com',   '9810000008', 'HR2620230008', '2025-06-25');

-- Dates are fixed so the results are the same every time the file runs.
INSERT INTO rentals (car_id, customer_id, branch_id, pickup_date, return_date, actual_return, status) VALUES
( 1, 1, 1, '2026-01-05', '2026-01-08', '2026-01-08', 'COMPLETED'),
( 3, 2, 1, '2026-01-10', '2026-01-14', '2026-01-16', 'COMPLETED'),  -- 2 days late
( 4, 5, 1, '2026-02-01', '2026-02-05', '2026-02-05', 'COMPLETED'),
( 6, 4, 2, '2026-02-03', '2026-02-06', '2026-02-06', 'COMPLETED'),
( 7, 6, 2, '2026-02-10', '2026-02-15', '2026-02-17', 'COMPLETED'),  -- 2 days late
( 9, 3, 3, '2026-02-12', '2026-02-14', '2026-02-14', 'COMPLETED'),
( 1, 1, 1, '2026-03-01', '2026-03-04', '2026-03-04', 'COMPLETED'),
(10, 7, 3, '2026-03-05', '2026-03-09', '2026-03-10', 'COMPLETED'),  -- 1 day late
( 8, 6, 2, '2026-03-15', '2026-03-20', '2026-03-20', 'COMPLETED'),
( 2, 8, 1, '2026-04-02', '2026-04-05', '2026-04-05', 'COMPLETED'),
(11, 3, 3, '2026-04-10', '2026-04-15', '2026-04-15', 'COMPLETED'),
( 4, 2, 1, '2026-05-01', '2026-05-06', '2026-05-06', 'COMPLETED'),
( 7, 4, 2, '2026-05-10', '2026-05-12', '2026-05-12', 'COMPLETED'),
( 1, 1, 1, '2026-06-01', '2026-06-03', '2026-06-05', 'COMPLETED'),  -- 2 days late
( 3, 5, 1, '2026-06-15', '2026-06-18', '2026-06-18', 'COMPLETED'),
( 4, 1, 1, '2026-11-25', '2026-12-02', NULL,         'ACTIVE'),     -- car out now
( 7, 6, 2, '2026-11-26', '2026-12-01', NULL,         'ACTIVE'),     -- car out now
(10, 7, 3, '2026-12-05', '2026-12-08', NULL,         'BOOKED');     -- future booking

INSERT INTO payments (rental_id, amount, paid_on, method)
SELECT r.rental_id,
       (DATEDIFF(r.return_date, r.pickup_date) + 1) * c.daily_rate
         + GREATEST(DATEDIFF(r.actual_return, r.return_date), 0) * c.late_fee_per_day,
       r.actual_return,
       ELT(1 + r.rental_id % 3, 'CASH', 'CARD', 'UPI')
FROM rentals r
JOIN cars ca      ON ca.car_id = r.car_id
JOIN categories c ON c.category_id = ca.category_id
WHERE r.status = 'COMPLETED';

INSERT INTO maintenance (car_id, start_date, end_date, description) VALUES
( 5, '2026-03-01', '2026-03-05', 'Brake pads replaced'),
(12, '2026-11-20', NULL,         'Engine service'),      -- still in garage
( 9, '2026-11-27', NULL,         'Tyre replacement');    -- still in garage

-- =====================================================================
-- PART 3: CRUD OPERATIONS
-- =====================================================================

-- CREATE: add a new customer and a new car
INSERT INTO customers (full_name, email, phone, licence_no, joined_on)
VALUES ('Ayush Test', 'ayush.test@mail.com', '9810000009', 'HR2620240009', '2026-11-28');

INSERT INTO cars (registration_no, model, make_year, category_id, branch_id)
VALUES ('HR26AB1005', 'Tata Nexon', 2025, 3, 1);

-- READ: list cars with their category, rate and branch
SELECT ca.car_id, ca.registration_no, ca.model, cg.category_name, cg.daily_rate, b.branch_name
FROM cars ca
JOIN categories cg ON cg.category_id = ca.category_id
JOIN branches b    ON b.branch_id = ca.branch_id
ORDER BY ca.car_id;

-- UPDATE: customer changes phone number; SUV daily rate goes up
UPDATE customers SET phone = '9899999999' WHERE licence_no = 'HR2620240009';
UPDATE categories SET daily_rate = 4200 WHERE category_name = 'SUV';

-- DELETE: remove the test customer (has no rentals, so no foreign key problem)
DELETE FROM customers WHERE licence_no = 'HR2620240009';

-- Put the SUV rate back so later results match the report
UPDATE categories SET daily_rate = 4000 WHERE category_name = 'SUV';

-- =====================================================================
-- PART 4: QUERIES - CHARGES, HISTORY, AVAILABILITY
-- =====================================================================

-- 4.1 Rental charge for every completed rental
--     charge = days * daily rate + late days * late fee
SELECT r.rental_id,
       cu.full_name,
       ca.model,
       DATEDIFF(r.return_date, r.pickup_date) + 1                  AS rented_days,
       GREATEST(DATEDIFF(r.actual_return, r.return_date), 0)       AS late_days,
       (DATEDIFF(r.return_date, r.pickup_date) + 1) * cg.daily_rate AS base_charge,
       GREATEST(DATEDIFF(r.actual_return, r.return_date), 0) * cg.late_fee_per_day AS late_fee,
       (DATEDIFF(r.return_date, r.pickup_date) + 1) * cg.daily_rate
         + GREATEST(DATEDIFF(r.actual_return, r.return_date), 0) * cg.late_fee_per_day AS total_charge
FROM rentals r
JOIN customers cu  ON cu.customer_id = r.customer_id
JOIN cars ca       ON ca.car_id = r.car_id
JOIN categories cg ON cg.category_id = ca.category_id
WHERE r.status = 'COMPLETED'
ORDER BY r.rental_id;

-- 4.2 Rental history of one customer (Rohan Mehta)
SELECT r.rental_id, ca.model, ca.registration_no, r.pickup_date, r.return_date,
       r.actual_return, r.status, p.amount
FROM rentals r
JOIN cars ca          ON ca.car_id = r.car_id
LEFT JOIN payments p  ON p.rental_id = r.rental_id
WHERE r.customer_id = (SELECT customer_id FROM customers WHERE email = 'rohan.mehta@mail.com')
ORDER BY r.pickup_date;

-- 4.3 Rental history of one car (car 1)
SELECT r.rental_id, cu.full_name, r.pickup_date, r.actual_return, r.status
FROM rentals r
JOIN customers cu ON cu.customer_id = r.customer_id
WHERE r.car_id = 1
ORDER BY r.pickup_date;

-- 4.4 Cars free for a requested period (2026-12-01 to 2026-12-06):
--     no overlapping rental and not in maintenance.
--     Two periods overlap when  pickup <= wanted_end  AND  return >= wanted_start.
SET @want_start = '2026-12-01', @want_end = '2026-12-06';

SELECT ca.car_id, ca.registration_no, ca.model, b.branch_name
FROM cars ca
JOIN branches b ON b.branch_id = ca.branch_id
WHERE NOT EXISTS (
        SELECT 1 FROM rentals r
        WHERE r.car_id = ca.car_id
          AND r.status IN ('BOOKED', 'ACTIVE')
          AND r.pickup_date <= @want_end
          AND r.return_date >= @want_start)
  AND NOT EXISTS (
        SELECT 1 FROM maintenance m
        WHERE m.car_id = ca.car_id AND m.end_date IS NULL)
ORDER BY ca.car_id;

-- 4.5 Revenue per branch
SELECT b.branch_name, COUNT(p.payment_id) AS paid_rentals, SUM(p.amount) AS revenue
FROM branches b
JOIN rentals r  ON r.branch_id = b.branch_id
JOIN payments p ON p.rental_id = r.rental_id
GROUP BY b.branch_id, b.branch_name
ORDER BY revenue DESC;

-- =====================================================================
-- PART 5: INDEXING
-- =====================================================================

-- Before indexes: EXPLAIN the overlapping-booking check for car 4.
-- MySQL already made a plain index on car_id for the foreign key, so it
-- finds car 4's rows with it but must then read each row to check the dates.
EXPLAIN
SELECT rental_id FROM rentals
WHERE car_id = 4 AND pickup_date <= '2026-12-06' AND return_date >= '2026-12-01';

-- 5.1 Composite index for overlapping-booking checks
CREATE INDEX idx_rentals_car_dates ON rentals (car_id, pickup_date, return_date);

-- 5.2 UNIQUE index on vehicle registration number (blocks duplicate cars)
CREATE UNIQUE INDEX uq_cars_registration ON cars (registration_no);

-- 5.3 Indexes for looking customers up by phone or email
CREATE INDEX idx_customers_phone ON customers (phone);
CREATE INDEX idx_customers_email ON customers (email);

-- After indexes: same query now does a covering range scan on
-- idx_rentals_car_dates. The dates are inside the index, so MySQL never
-- reads the table rows. (MySQL also drops the old car_id foreign key index,
-- because the new index starts with car_id and can do its job.)
EXPLAIN
SELECT rental_id FROM rentals
WHERE car_id = 4 AND pickup_date <= '2026-12-06' AND return_date >= '2026-12-01';

-- Customer lookup by email uses idx_customers_email
EXPLAIN SELECT * FROM customers WHERE email = 'priya.sharma@mail.com';

-- Index NOT used (1): the filter skips car_id, the first column of the
-- composite index, so MySQL cannot search it (leftmost-prefix rule).
-- Result: "Table scan on rentals".
EXPLAIN SELECT * FROM rentals WHERE pickup_date >= '2026-06-01';

-- Index NOT used (2): a function wrapped around the column hides it
-- from the index, so this is a full scan.
EXPLAIN SELECT * FROM customers WHERE UPPER(email) = 'PRIYA.SHARMA@MAIL.COM';

-- UNIQUE index in action: this insert fails with "Duplicate entry".
-- It is commented out so the script keeps running. Run it alone to see the error.
-- INSERT INTO cars (registration_no, model, make_year, category_id, branch_id)
-- VALUES ('HR26AB1001', 'Duplicate Swift', 2024, 1, 1);

-- =====================================================================
-- PART 6: VIEWS
-- =====================================================================

-- 6.1 Cars available right now: not rented and not under maintenance.
--     Simple view on one table with a subquery filter.
CREATE VIEW available_cars AS
SELECT car_id, registration_no, model, category_id, branch_id
FROM cars
WHERE car_id NOT IN (SELECT car_id FROM rentals WHERE status = 'ACTIVE')
  AND car_id NOT IN (SELECT car_id FROM maintenance WHERE end_date IS NULL);

SELECT * FROM available_cars;

-- 6.2 Customer rental summary: total rentals, total spend, late returns
CREATE VIEW customer_rental_summary AS
SELECT cu.customer_id,
       cu.full_name,
       COUNT(r.rental_id)                                      AS total_rentals,
       COALESCE(SUM(p.amount), 0)                              AS total_spend,
       SUM(CASE WHEN r.actual_return > r.return_date THEN 1 ELSE 0 END) AS late_returns
FROM customers cu
LEFT JOIN rentals r  ON r.customer_id = cu.customer_id
LEFT JOIN payments p ON p.rental_id = r.rental_id
GROUP BY cu.customer_id, cu.full_name;

SELECT * FROM customer_rental_summary ORDER BY total_spend DESC;

-- 6.3 UPDATE through the simple view: WORKS.
--     Each view row maps to exactly one row in cars, so MySQL can change it.
UPDATE available_cars SET model = 'Hyundai i20 Asta' WHERE car_id = 2;
SELECT car_id, model FROM cars WHERE car_id = 2;      -- base table changed
UPDATE available_cars SET model = 'Hyundai i20' WHERE car_id = 2;   -- put it back

-- 6.4 UPDATE through the aggregated view: FAILS with
--     ERROR 1288: The target table customer_rental_summary of the UPDATE is not updatable
--     Why: total_spend is SUM() over many payment rows. There is no single
--     base row to change, so MySQL refuses. Views with GROUP BY, aggregate
--     functions, DISTINCT or UNION are never updatable.
--     Commented out so the script keeps running. Run it alone to see the error.
-- UPDATE customer_rental_summary SET total_spend = 0 WHERE customer_id = 1;

-- Proof from the data dictionary: YES for the simple view, NO for the aggregated one
SELECT table_name, is_updatable
FROM information_schema.views
WHERE table_schema = 'car_rental';

-- =====================================================================
-- PART 7: WINDOW FUNCTIONS
-- =====================================================================

-- 7.1 RANK(): customers ranked by total spend within each branch
SELECT b.branch_name,
       cu.full_name,
       SUM(p.amount) AS spend,
       RANK() OVER (PARTITION BY b.branch_id ORDER BY SUM(p.amount) DESC) AS spend_rank
FROM payments p
JOIN rentals r    ON r.rental_id = p.rental_id
JOIN customers cu ON cu.customer_id = r.customer_id
JOIN branches b   ON b.branch_id = r.branch_id
GROUP BY b.branch_id, b.branch_name, cu.customer_id, cu.full_name
ORDER BY b.branch_name, spend_rank;

-- 7.2 Running monthly revenue per branch
WITH monthly AS (
    SELECT r.branch_id,
           DATE_FORMAT(p.paid_on, '%Y-%m') AS month,
           SUM(p.amount)                   AS revenue
    FROM payments p
    JOIN rentals r ON r.rental_id = p.rental_id
    GROUP BY r.branch_id, DATE_FORMAT(p.paid_on, '%Y-%m')
)
SELECT b.branch_name, m.month, m.revenue,
       SUM(m.revenue) OVER (PARTITION BY m.branch_id ORDER BY m.month) AS running_revenue
FROM monthly m
JOIN branches b ON b.branch_id = m.branch_id
ORDER BY b.branch_name, m.month;

-- 7.3 LAG(): gap in days between a customer's consecutive rentals
SELECT cu.full_name,
       r.rental_id,
       r.pickup_date,
       LAG(r.return_date) OVER (PARTITION BY r.customer_id ORDER BY r.pickup_date) AS previous_return,
       DATEDIFF(r.pickup_date,
                LAG(r.return_date) OVER (PARTITION BY r.customer_id ORDER BY r.pickup_date)) AS gap_days
FROM rentals r
JOIN customers cu ON cu.customer_id = r.customer_id
WHERE r.status <> 'CANCELLED'
ORDER BY cu.full_name, r.pickup_date;

-- 7.4 ROW_NUMBER(): most frequently rented car in each category
WITH car_counts AS (
    SELECT cg.category_name, ca.model, ca.registration_no, COUNT(r.rental_id) AS times_rented,
           ROW_NUMBER() OVER (PARTITION BY cg.category_id
                              ORDER BY COUNT(r.rental_id) DESC, ca.car_id) AS rn
    FROM cars ca
    JOIN categories cg  ON cg.category_id = ca.category_id
    LEFT JOIN rentals r ON r.car_id = ca.car_id
    GROUP BY cg.category_id, cg.category_name, ca.car_id, ca.model, ca.registration_no
)
SELECT category_name, model, registration_no, times_rented
FROM car_counts
WHERE rn = 1
ORDER BY category_name;
