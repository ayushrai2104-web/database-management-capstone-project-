# Car Rental Management System

DBMS Capstone Project

| | |
|---|---|
| **Student** | Ayush Kumar |
| **Roll No.** | 2501420008 |
| **Course** | B.Tech CSE (Data Science) |
| **Subject** | Database Management System |
| **Faculty** | Swati Gupta |
| **University** | K.R. Mangalam University |

## About

A MySQL database for a car rental business with three branches. It stores cars, customers, rentals, payments and maintenance records, and answers common business questions such as rental charges, car availability and revenue per branch.

## Files

| File | Description |
|---|---|
| `DBMS_Capstone_Report_Ayush_Kumar.pdf` | Full report with every query and its output screenshot |
| `car_rental.sql` | Complete script: schema, sample data and all queries |
| `car_rental_errors.sql` | Two queries that fail on purpose (duplicate registration number, update on an aggregated view) |

## Database design

Tables: `branches`, `categories`, `cars`, `customers`, `rentals`, `payments`, `maintenance`

```
branches -> cars, customers -> rentals -> payments, maintenance
```

## What is covered

1. Schema with primary keys, foreign keys, CHECK and UNIQUE constraints
2. Sample data for all tables
3. CRUD operations
4. Rental charge (including late fee), customer and car history, availability for a date range, revenue per branch
5. Indexing with `EXPLAIN` before and after, plus cases where an index is not used
6. Views, including why an aggregated view cannot be updated
7. Window functions: `RANK`, running total, `LAG`, `ROW_NUMBER`

## How to run

Requires MySQL 8.0 or newer (window functions need 8.0).

1. Open MySQL Workbench and connect to your local server.
2. Open `car_rental.sql`, select all, and run it. It drops and recreates the `car_rental` database each time, so it is safe to re-run.
3. To see the errors, run `car_rental_errors.sql`.
