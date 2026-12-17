CREATE DATABASE BANKING_TRANSACTION_INSIGHTS;

USE BANKING_TRANSACTION_INSIGHTS;

#DISPLAY ALL DATA
SELECT * FROM CUSTOMER_DATA;

--TOTAL CUSTOMER RECORDS
SELECT COUNT(*) AS TOTALRECORDS FROM CUSTOMER_DATA;

-- Unique customer IDs
SELECT COUNT(DISTINCT id) as UNIQUE_CUSTOMER FROM CUSTOMER_DATA;


--Check missing values in key columns
SELECT
  SUM(CASE WHEN current_age IS NULL THEN 1 ELSE 0 END) AS null_age,
  SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END) AS null_gender,
  SUM(CASE WHEN yearly_income IS NULL THEN 1 ELSE 0 END) AS null_income,
  SUM(CASE WHEN credit_score IS NULL THEN 1 ELSE 0 END) AS null_credit_score
FROM CUSTOMER_DATA;


-- Basic age range
select min(current_age) as minimum_age,max(current_age) as maximum_age from CUSTOMER_DATA;


--Gender distribution
select gender,count(*) as customer_count from CUSTOMER_DATA GROUP BY gender order by customer_count desc;


-- Income and debt summary
SELECT
  MIN(yearly_income) AS min_income,
  MAX(yearly_income) AS max_income,
  AVG(CAST(yearly_income AS decimal(18,2))) AS avg_income,
  SUM(total_debt) AS total_debt,
  AVG(CAST(total_debt AS decimal(18,2))) AS avg_debt
FROM CUSTOMER_DATA;

--Customer count by age band
SELECT CASE WHEN current_age < 25 THEN 'Under 25'
            WHEN current_age < 35 THEN '25-34'
            WHEN current_age < 45 THEN '35-44'
            WHEN current_age < 60 THEN '45-59'
            ELSE '60+' END AS age_group,
       COUNT(*) AS customers
FROM customer_data
GROUP BY CASE WHEN current_age < 25 THEN 'Under 25'
            WHEN current_age < 35 THEN '25-34'
            WHEN current_age < 45 THEN '35-44'
            WHEN current_age < 60 THEN '45-59'
            ELSE '60+' END
ORDER BY age_group DESC;

--Top 10 customers by debt
SELECT TOP 10 id, current_age, yearly_income, total_debt, credit_score
FROM customer_data
ORDER BY total_debt DESC;

-- Debt-to-income ratio
SELECT id, yearly_income, total_debt,
       CAST(total_debt AS decimal(18,2)) / NULLIF(yearly_income, 0) AS debt_to_income_ratio
FROM customer_data
WHERE yearly_income IS NOT NULL AND total_debt IS NOT NULL
ORDER BY debt_to_income_ratio DESC;

-- Credit score bands
SELECT CASE WHEN credit_score < 580 THEN 'Below 580'
            WHEN credit_score < 670 THEN '580-669'
            WHEN credit_score < 740 THEN '670-739'
            WHEN credit_score < 800 THEN '740-799'
            ELSE '800+' END AS credit_score_band,
       COUNT(*) AS customers,
       AVG(CAST(yearly_income AS decimal(18,2))) AS avg_income
FROM customer_data
WHERE credit_score IS NOT NULL
GROUP BY CASE WHEN credit_score < 580 THEN 'Below 580'
            WHEN credit_score < 670 THEN '580-669'
            WHEN credit_score < 740 THEN '670-739'
            WHEN credit_score < 800 THEN '740-799'
            ELSE '800+' END
ORDER BY credit_score_band DESC;

-- High-debt customer flag
SELECT id, yearly_income, total_debt,
       CASE WHEN total_debt > yearly_income THEN 'Debt exceeds annual income'
            WHEN total_debt >= yearly_income * 0.5 THEN 'Debt is at least 50% of income'
            ELSE 'Below 50% of income' END AS debt_category
FROM customer_data
WHERE yearly_income > 0 AND total_debt IS NOT NULL;



