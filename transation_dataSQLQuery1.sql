USE BANKING_TRANSACTION_INSIGHTS;

CREATE TABLE dbo.bank_transactions
(
    id              VARCHAR(100)    NOT NULL,
    [date]          DATETIME2(6)    NULL,
    client_id       VARCHAR(100)    NULL,
    card_id         VARCHAR(100)    NULL,
    amount          DECIMAL(19, 4)  NULL,
    use_chip        VARCHAR(50)     NULL,
    merchant_id     VARCHAR(100)    NULL,
    merchant_city   VARCHAR(150)    NULL,
    merchant_state  VARCHAR(100)    NULL,
    zip             VARCHAR(20)     NULL,
    mcc             VARCHAR(10)     NULL,
    errors          VARCHAR(255)    NULL,

    CONSTRAINT PK_bank_transactions
        PRIMARY KEY (id)
);

BULK INSERT dbo.bank_transactions FROM 'C:\Users\user\OneDrive\Desktop\dsandai\data anaytics\sql\PROJECTS\BANKING TRANSACATION\transactions_data_cleaned.csv' WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);

EXEC sys.sp_rename
    @objname = N'dbo.bank_transactions.date',
    @newname = N'date&time',
    @objtype = N'COLUMN';

select * from bank_transactions;


--Total transactions
SELECT COUNT(*) AS total_transactions
FROM bank_transactions;

-- Unique transaction IDs
SELECT COUNT(DISTINCT id) AS unique_transaction_ids
FROM bank_transactions;

--Missing values in key fields
SELECT
  SUM(CASE WHEN [date&time] IS NULL THEN 1 ELSE 0 END) AS null_datetime,
  SUM(CASE WHEN client_id IS NULL THEN 1 ELSE 0 END) AS null_client_id,
  SUM(CASE WHEN card_id IS NULL THEN 1 ELSE 0 END) AS null_card_id,
  SUM(CASE WHEN amount IS NULL THEN 1 ELSE 0 END) AS null_amount,
  SUM(CASE WHEN merchant_id IS NULL THEN 1 ELSE 0 END) AS null_merchant_id
FROM bank_transactions;

-- Amount summary
SELECT MIN(amount) AS min_amount,
       MAX(amount) AS max_amount,
       AVG(CAST(amount AS decimal(18,2))) AS avg_amount,
       SUM(amount) AS total_amount
FROM transaction_data;

--Transactions by payment method/channel
SELECT use_chip, COUNT(*) AS transaction_count,
       SUM(amount) AS total_amount
FROM bank_transactions
GROUP BY use_chip
ORDER BY transaction_count DESC;

--Transactions by merchant state
SELECT merchant_state, COUNT(*) AS transaction_count,
       SUM(amount) AS total_amount
FROM bank_transactions
GROUP BY merchant_state
ORDER BY total_amount DESC;

-- Top 10 merchant IDs by transaction value
SELECT TOP 10 merchant_id, COUNT(*) AS transaction_count,
       SUM(amount) AS total_amount
FROM bank_transactions
GROUP BY merchant_id
ORDER BY total_amount DESC;

 --Amount bands
 SELECT CASE WHEN amount < 0 THEN 'Negative / reversal-like'
            WHEN amount = 0 THEN 'Zero'
            WHEN amount < 50 THEN 'Under 50'
            WHEN amount < 200 THEN '50-199.99'
            WHEN amount < 1000 THEN '200-999.99'
            ELSE '1,000+' END AS amount_band,
       COUNT(*) AS transaction_count
FROM bank_transactions
WHERE amount IS NOT NULL
GROUP BY CASE WHEN amount < 0 THEN 'Negative / reversal-like'
            WHEN amount = 0 THEN 'Zero'
            WHEN amount < 50 THEN 'Under 50'
            WHEN amount < 200 THEN '50-199.99'
            WHEN amount < 1000 THEN '200-999.99'
            ELSE '1,000+' END
ORDER BY transaction_count DESC;

--Monthly transaction trend
WITH tx AS (
  SELECT TRY_CONVERT(datetime2, [date&time]) AS txn_datetime, amount
  FROM bank_transactions
)
SELECT YEAR(txn_datetime) AS txn_year,
       MONTH(txn_datetime) AS txn_month,
       COUNT(*) AS transaction_count,
       SUM(amount) AS total_amount
FROM tx
WHERE txn_datetime IS NOT NULL
GROUP BY YEAR(txn_datetime), MONTH(txn_datetime)
ORDER BY txn_year, txn_month

--Cumulative transaction value
WITH daily AS (
  SELECT CAST(TRY_CONVERT(datetime2, [date&time]) AS date) AS txn_date,
         SUM(amount) AS daily_amount
  FROM bank_transactions
  WHERE TRY_CONVERT(datetime2, [date&time]) IS NOT NULL
  GROUP BY CAST(TRY_CONVERT(datetime2, [date&time]) AS date)
)
SELECT txn_date, daily_amount,
       SUM(daily_amount) OVER (ORDER BY txn_date
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_amount
FROM daily
ORDER BY txn_date;


-- High-value transaction candidates
SELECT TOP 100 id, [date&time], client_id, card_id, amount,
       merchant_id, merchant_city, merchant_state, errors
FROM bank_transactions
WHERE amount >= 1000
ORDER BY amount DESC

--Transactions with recorded errors
SELECT errors, COUNT(*) AS transaction_count,
       SUM(amount) AS total_amount
FROM bank_transactions
WHERE errors IS NOT NULL
GROUP BY errors
ORDER BY transaction_count DESC;

-- Repeated transactions by same card and merchant on same date
WITH tx AS (
  SELECT id, card_id, merchant_id,
         CAST(TRY_CONVERT(datetime2, [date&time]) AS date) AS txn_date,
         amount
  FROM bank_transactions
)
SELECT card_id, merchant_id, txn_date,
       COUNT(*) AS txn_count, SUM(amount) AS total_amount
FROM tx
WHERE txn_date IS NOT NULL
GROUP BY card_id, merchant_id, txn_date
HAVING COUNT(*) > 1
ORDER BY txn_count DESC, total_amount DESC;