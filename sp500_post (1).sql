-- Create the tables for the S&P 500 database
-- by importing the data from the csv files provided. 
-- They contain information about the companies 
-- in the S&P 500 stock market index
-- during some interval of time in 2014-2015.
-- https://en.wikipedia.org/wiki/S%26P_500 

-- Familiarize yourself with the tables.
select * from history;
select * from sp500;

-- Change the type of the day column to DATE. 
ALTER TABLE history ALTER COLUMN day TYPE DATE
USING to_date(day, 'YYYY-MM-DD');


-- Exercise 1 (3 pts)

-- 1. (1 pts) Find the number of companies for each state, sort descending by the number.

-- Write your query here. 
SELECT sp500.c6, COUNT(*)
FROM sp500
GROUP BY c6
ORDER BY COUNT(*) DESC;



-- 2. (1 pts) Find the number of companies for each sector, sort descending by the number.

-- Write your query here. 
SELECT sp500.c3, COUNT(*)
FROM sp500
GROUP BY c3
ORDER BY COUNT(*) DESC;

-- 3. (1 pts) Order the days of the week by their average volatility.
-- Sort descending by the average volatility. 
-- Use 100*abs(high-low)/low to measure daily volatility.

-- Write your query here. 
SELECT EXTRACT(dow from day) AS dayofweek, AVG(100*abs(high-low)/low) AS volatility
FROM history
GROUP BY dayofweek
ORDER BY volatility DESC;



-- Exercise 2 (4 pts)

-- 1. (2 pts) Find for each symbol and day the pct change from the previous business day.
-- Order descending by pct change. Use adjclose.

-- Write your query here. 

SELECT
    symbol, day, 100 * (adjclose - prev_adjclose) / prev_adjclose AS pct
FROM (
    SELECT symbol, day, adjclose, LAG(adjclose) OVER (PARTITION BY symbol ORDER BY day) AS prev_adjclose
    FROM history
) t
WHERE prev_adjclose IS NOT NULL
ORDER BY pct DESC;


-- 2. (2 pts)
-- Many traders believe in buying stocks in uptrend
-- in order to maximize their chance of profit. 
-- Let us check this strategy.
-- Find for each symbol on Oct 1, 2015 
-- the pct change 20 trading days earlier and 20 trading days later.
-- Order descending by pct change with respect to 20 trading days earlier.
-- Use adjclose.

-- Expected result
--symbol,pct_change,pct_change2
--TE,26.0661102331371252,3.0406725557250169
--TAP,24.6107784431137725,5.1057184046131667
--CVC,24.4688922610015175,-0.67052727826882048156
--...

-- Write your query here. 

SELECT
    symbol, 100 * (adjclose - prev_adjclose) / prev_adjclose AS pct_change, 100 * (next_adjclose - adjclose) / adjclose       AS pct_change2
FROM (
    SELECT
        symbol, day, adjclose, LAG(adjclose, 20)  OVER (PARTITION BY symbol ORDER BY day) AS prev_adjclose, LEAD(adjclose, 20) OVER (PARTITION BY symbol ORDER BY day) AS next_adjclose
    FROM history
) t
WHERE day = '2015-10-01' AND prev_adjclose IS NOT NULL AND next_adjclose IS NOT NULL
ORDER BY pct_change DESC;


-- Exercise 3 (3 pts)
-- Find the top 10 symbols with respect to their average money volume AVG(volume*adjclose).
-- Use round(..., -8) on the average money volume.
-- Give three versions of your query, using ROW_NUMBER(), RANK(), and DENSE_RANK().

-- Write your query here.
WITH volume AS (
    SELECT
        symbol,
        ROUND(CAST(AVG(volume * adjclose) AS NUMERIC), -8) AS avg_money_vol, RANK() OVER (ORDER BY ROUND(CAST(AVG(volume * adjclose) AS NUMERIC), -8) DESC) AS rank
    FROM history
    GROUP BY symbol
)
SELECT symbol, avg_money_vol
FROM volume
WHERE rank <= 10;

WITH volume AS (
    SELECT
        symbol,
        ROUND(CAST(AVG(volume * adjclose) AS NUMERIC), -8) AS avg_money_vol, ROW_NUMBER() OVER (ORDER BY ROUND(CAST(AVG(volume * adjclose) AS NUMERIC), -8) DESC) AS rank
    FROM history
    GROUP BY symbol
)
SELECT symbol, avg_money_vol
FROM volume
WHERE rank <= 10;

WITH volume AS (
    SELECT
        symbol,
        ROUND(CAST(AVG(volume * adjclose) AS NUMERIC), -8) AS avg_money_vol, DENSE_RANK() OVER (ORDER BY ROUND(CAST(AVG(volume * adjclose) AS NUMERIC), -8) DESC) AS rank
    FROM history
    GROUP BY symbol
)
SELECT symbol, avg_money_vol
FROM volume
WHERE rank <= 10;