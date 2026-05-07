SELECT * FROM accounts;
SELECT * FROM customers;
SELECT * FROM transactions;



-- DATA CLEANING
-- CHECKING NULLS
SELECT *
FROM transactions
WHERE amount IS NULL OR transaction_date IS NULL;

-- CHECKING INVALID VALUES
SELECT *
FROM transactions
WHERE amount <= 0;


-- TOTAL TRANSACTION VALUE
SELECT SUM(amount) As Total_value from transactions;

-- MONTHLY TREND
SELECT 
    DATE_FORMAT(transaction_date, '%Y-%m') AS month,
    SUM(amount) AS total_amount
FROM transactions
GROUP BY month
ORDER BY month; # Insight :Transactions increased over time showing higher activity


-- RUNNING BALANCE
SELECT account_id,transaction_date,amount,
    SUM(
        CASE 
            WHEN transaction_type = 'credit' THEN amount
            ELSE -amount
        END
    ) OVER (PARTITION BY account_id ORDER BY transaction_date) AS running_balance
FROM transactions;

-- CUSTOMER RANKING 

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
JOIN accounts a ON c.customer_id = a.customer_id
JOIN transactions t ON a.account_id = t.account_id
GROUP BY c.customer_id, c.name;

-- MONTH OVER MONTH GROWTH

SELECT month,total_amount,
    LAG(total_amount) OVER (ORDER BY month) AS prev_month,
    (total_amount - LAG(total_amount) OVER (ORDER BY month)) AS growth
FROM (
    SELECT 
        DATE_FORMAT(transaction_date, '%Y-%m') AS month,
        SUM(amount) AS total_amount
    FROM transactions
    GROUP BY month
) t;

-- TOP 3 CUSTOMERS PER CITY

SELECT * FROM (
    SELECT 
        c.city,
        c.customer_id,
        c.name,
        SUM(t.amount) AS total_spent,
        RANK() OVER (
            PARTITION BY c.city 
            ORDER BY SUM(t.amount) DESC
        ) AS rank_in_city
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    JOIN transactions t ON a.account_id = t.account_id
    WHERE t.transaction_type = 'debit'
    GROUP BY c.city, c.customer_id, c.name
) ranked
WHERE rank_in_city <= 3;

-- DETECT INACTIVE CUSTOMERS

SELECT c.customer_id,c.name FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN transactions t 
    ON a.account_id = t.account_id
    AND t.transaction_date >= '2024-03-01'
WHERE t.transaction_id IS NULL;

-- AVERAGE TRANSACTION GAP

SELECT 
    account_id,
    AVG(DATEDIFF(transaction_date, prev_date)) AS avg_gap_days
FROM (
    SELECT 
        account_id,
        transaction_date,
        LAG(transaction_date) OVER (
            PARTITION BY account_id 
            ORDER BY transaction_date
        ) AS prev_date
    FROM transactions
) t
WHERE prev_date IS NOT NULL
GROUP BY account_id;
