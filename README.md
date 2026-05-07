# Banking Transaction Analysis using SQL

## Project Overview
This project analyzes banking transaction data using SQL to identify customer behavior, transaction trends, and potential fraud patterns.

The analysis was performed on a dataset containing:
- 500+ customers
- 500+ accounts
- 5000+ transactions

The project focuses on:
- Data cleaning
- Transaction analysis
- Customer ranking
- Window functions
- Trend analysis
- Fraud detection logic

---

## Database Schema

### Tables Used

### 1. customers
| Column Name | Description |
|------------|-------------|
| customer_id | Unique customer ID |
| name | Customer name |
| city | Customer city |
| account_type | Savings/Current |

### 2. accounts
| Column Name | Description |
|------------|-------------|
| account_id | Unique account ID |
| customer_id | Customer reference |
| balance | Account balance |
| account_status | Active/Inactive |

### 3. transactions
| Column Name | Description |
|------------|-------------|
| transaction_id | Unique transaction ID |
| account_id | Account reference |
| transaction_date | Transaction date |
| amount | Transaction amount |
| transaction_type | Credit/Debit |

---

# SQL Concepts Used

- JOINS
- GROUP BY
- AGGREGATE FUNCTIONS
- WINDOW FUNCTIONS
- CASE STATEMENTS
- CTE/Subqueries
- RANKING FUNCTIONS
- DATE FUNCTIONS

---

# Business Problems Solved

## 1. Data Cleaning
- Checked for NULL values
- Identified invalid transaction amounts

## 2. Transaction Analysis
- Calculated total transaction value
- Analyzed monthly transaction trends

## 3. Running Balance Analysis
Used window functions to calculate account-wise running balances.

## 4. Customer Ranking
Ranked customers based on total debit spending using DENSE_RANK().

## 5. Month-over-Month Growth
Analyzed transaction growth trends using LAG() window function.

## 6. Top Customers by City
Identified top 3 spending customers in each city.

## 7. Inactive Customer Detection
Detected customers with no recent transactions.

## 8. Transaction Frequency Analysis
Calculated average gap between customer transactions.

---

# Key Insights

- Transaction activity increased over time.
- High-value customers contributed significantly to transaction volume.
- Some accounts showed unusually high transaction frequencies.
- Window functions helped analyze customer-level transaction behavior efficiently.

---

# Sample SQL Queries

## Running Balance
```sql
SELECT account_id, transaction_date, amount,
    SUM(
        CASE 
            WHEN transaction_type = 'credit' THEN amount
            ELSE -amount
        END
    ) OVER (
        PARTITION BY account_id 
        ORDER BY transaction_date
    ) AS running_balance
FROM transactions;
```

## Customer Ranking
```sql
SELECT c.customer_id,c.name,
    SUM(CASE 
            WHEN t.transaction_type = 'debit' THEN t.amount 
            ELSE 0 
        END) AS total_spent,
    DENSE_RANK() OVER (
        ORDER BY SUM(CASE 
                        WHEN t.transaction_type = 'debit' THEN t.amount 
                        ELSE 0 
                    END) DESC
    ) AS ranks
FROM customers c
JOIN accounts a 
ON c.customer_id = a.customer_id
JOIN transactions t 
ON a.account_id = t.account_id
GROUP BY c.customer_id, c.name;
```

---

# Tools Used

- MySQL
- SQL Window Functions
- GitHub

---

# Author

Zameer Sha
