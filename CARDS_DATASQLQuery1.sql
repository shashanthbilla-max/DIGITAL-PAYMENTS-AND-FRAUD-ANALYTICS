use BANKING_TRANSACTION_INSIGHTS;

SELECT * FROM CARDS_DATA;

--Total card records
select count(*) as total_cards from CARDS_DATA;


-- Check duplicate card IDs
SELECT id, COUNT(*) AS duplicate_count
FROM CARDS_DATA
GROUP BY id
HAVING COUNT(*) > 1;

--Unique card IDs
select count(distinct id) as unique_values from CARDS_DATA;

--Inspect safe card fields
SELECT TOP 20 id, client_id, card_brand, card_type, has_chip,
       num_cards_issued, credit_limit, acct_open_date,
       year_pin_last_changed, card_on_dark_web
FROM CARDS_DATA;

--Missing values in key fields
SELECT
  SUM(CASE WHEN client_id IS NULL THEN 1 ELSE 0 END) AS null_client_id,
  SUM(CASE WHEN card_brand IS NULL THEN 1 ELSE 0 END) AS null_brand,
  SUM(CASE WHEN card_type IS NULL THEN 1 ELSE 0 END) AS null_type,
  SUM(CASE WHEN credit_limit IS NULL THEN 1 ELSE 0 END) AS null_credit_limit
FROM CARDS_DATA;

--cards by brand
SELECT card_brand, COUNT(*) AS card_count
FROM CARDS_DATA
GROUP BY card_brand
ORDER BY card_count DESC;

--Cards by type
SELECT card_type, COUNT(*) AS card_count
FROM CARDS_DATA
GROUP BY card_type
ORDER BY card_count DESC;

--Chip vs non-chip cards
SELECT has_chip, COUNT(*) AS card_count
FROM CARDS_DATA
GROUP BY has_chip
ORDER BY card_count DESC;

--Credit-limit summary
SELECT SUM(credit_limit) AS total_credit_limit,
       AVG(CAST(credit_limit AS decimal(18,2))) AS avg_credit_limit,
       MIN(credit_limit) AS min_credit_limit,
       MAX(credit_limit) as max_credit_limit
       from CARDS_DATA;


--Dark-web indicator distribution
SELECT card_on_dark_web, COUNT(*) AS card_count
FROM cards_data
GROUP BY card_on_dark_web;

--Cards per client
SELECT client_id, COUNT(*) AS cards_per_client
FROM CARDS_DATA
GROUP BY client_id
ORDER BY cards_per_client DESC

-- PIN last changed distribution
SELECT year_pin_last_changed, COUNT(*) AS card_count
FROM CARDS_DATA
GROUP BY year_pin_last_changed
ORDER BY year_pin_last_changed;

--Credit-limit bands
SELECT CASE WHEN credit_limit < 1000 THEN 'Below 1,000'
            WHEN credit_limit < 5000 THEN '1,000-4,999'
            WHEN credit_limit < 10000 THEN '5,000-9,999'
            ELSE '10,000+' END AS limit_band,
       COUNT(*) AS cards
FROM cards_data
WHERE credit_limit IS NOT NULL
GROUP BY CASE WHEN credit_limit < 1000 THEN 'Below 1,000'
            WHEN credit_limit < 5000 THEN '1,000-4,999'
            WHEN credit_limit < 10000 THEN '5,000-9,999'
            ELSE '10,000+' END
ORDER BY cards DESC;




































