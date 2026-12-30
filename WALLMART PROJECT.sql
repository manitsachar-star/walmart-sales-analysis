use WALLMART
if object_id('sales','u') is not null
DROP TABLE sales

CREATE TABLE SALES( 
INVOICE_ID VARCHAR(20),
BRANCH VARCHAR(20),
CITY VARCHAR(20),
CUSTOMER_TYPE VARCHAR(20),
GENDER VARCHAR(10),
PRODUCT_LINE VARCHAR(40),
UNIT_PRICE DECIMAL(10,4),
QUANTITY INT,
Tax_5 DECIMAL(10,4),
TOTAL DECIMAL(10,2),
DATE DATE,
TIME TIME,
PAYMENT VARCHAR(20),
cogs DECIMAL(10,2),
gross_margin_percentage DECIMAL(10,4),
gross_income DECIMAL(10,2),
Rating DECIMAL(10,2)
);

BULK INSERT SALES
FROM 'C:\Users\DELL\Downloads\WalmartSalesData.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a'
);

SELECT * FROM SALES


-- QUERIES

-- 1. Which unique cities does the data have?
       SELECT DISTINCT(CITY) AS TOTAL_CITY
          FROM SALES

-- 2. In which city is each branch located
        SELECT DISTINCT(BRANCH),CITY
        FROM SALES 
        order by BRANCH
-- 3. How many unique product lines does the data have?
        SELECT COUNT(DISTINCT(PRODUCT_LINE)) AS UNIQUE_PRODUCTLINE
        FROM SALES
        SELECT DISTINCT(PRODUCT_LINE) FROM SALES
-- 4. What is the most common payment method?
          SELECT TOP 1 PAYMENT,COUNT(PAYMENT) AS NO_OF_PAYMENT
          FROM SALES
          GROUP BY PAYMENT 
          ORDER BY NO_OF_PAYMENT DESC ;
-- 5. What is the most selling product line?
          SELECT TOP 1 PRODUCT_LINE,SUM(QUANTITY) AS TOTAL_QUANTITY
          FROM SALES
          GROUP BY PRODUCT_LINE
          ORDER BY TOTAL_QUANTITY desc
        
-- 6. What is the total revenue by month
     SELECT
    MONTH([DATE]) AS MONTH_NUMBER,
    DATENAME(MONTH, [DATE]) AS MONTH_NAME,
    SUM(TOTAL) AS TOTAL_REVENUE
    FROM SALES
    GROUP BY
    MONTH([DATE]),
    DATENAME(MONTH, [DATE])
    ORDER BY MONTH_NUMBER;

-- 7. Which month had the largest COGS?
   SELECT TOP 1
    DATENAME(MONTH, [DATE]) AS MONTH_NAME,
    SUM(COGS) AS TOTAL_COGS
    FROM SALES
    GROUP BY
    MONTH([DATE]),
    DATENAME(MONTH, [DATE])
    ORDER BY TOTAL_COGS DESC;
-- 8. What product line had the largest revenue?
  SELECT top 1 PRODUCT_LINE,SUM(total) AS TOTAL_revenue
          FROM SALES
          GROUP BY PRODUCT_LINE
          ORDER BY TOTAL_revenue desc
        

-- 9. Which city had the largest revenue?
    SELECT TOP 1 CITY,SUM(TOTAL) AS TOTAL_REVENUE 
     FROM SALES 
     GROUP BY CITY
     ORDER BY TOTAL_REVENUE DESC
-- 10. What product line had the largest VAT (tax)?
     SELECT TOP 1 PRODUCT_LINE,SUM(TAX_5) AS VAT
      FROM SALES
      GROUP BY PRODUCT_LINE
      ORDER BY VAT DESC;
-- 11. Classify each product line as "Good" or "Bad" based on average quantity Good if quantity greater than average or else bad
SELECT
    PRODUCT_LINE,
    AVG(QUANTITY) AS AVG_QUANTITY,
    CASE
        WHEN AVG(QUANTITY) > (SELECT AVG(QUANTITY) FROM SALES)
        THEN 'Good'
        ELSE 'Bad'
    END AS PERFORMANCE
FROM SALES
GROUP BY PRODUCT_LINE;
-- 12. Which branch sold more products than average?
SELECT
    BRANCH,
    SUM(QUANTITY) AS TOTAL_QUANTITY
FROM SALES
GROUP BY BRANCH
HAVING SUM(QUANTITY) >
(
    SELECT AVG(TOTAL_QUANTITY)
    FROM
    (
        SELECT SUM(QUANTITY) AS TOTAL_QUANTITY
        FROM SALES
        GROUP BY BRANCH
    ) AS BRANCH_SALES
);
    
-- 13. What is the most common product line by gender?
   WITH PRODUCT_GENDER AS
(
    SELECT
        GENDER,
        PRODUCT_LINE,
        COUNT(*) AS PURCHASES,
        RANK() OVER
        (
            PARTITION BY GENDER
            ORDER BY COUNT(*) DESC
        ) AS RANKING
    FROM SALES
    GROUP BY GENDER, PRODUCT_LINE
)
SELECT
    GENDER,
    PRODUCT_LINE,
    PURCHASES
FROM PRODUCT_GENDER
WHERE RANKING = 1;
-- 14. What is the average rating of each product line?
SELECT
    PRODUCT_LINE,
    ROUND(AVG(RATING), 2) AS AVERAGE_RATING
FROM SALES
GROUP BY PRODUCT_LINE
ORDER BY AVERAGE_RATING DESC;
-- 15. Which customer type brings the most revenue?
SELECT TOP 1
    CUSTOMER_TYPE,
    SUM(TOTAL) AS TOTAL_REVENUE
FROM SALES
GROUP BY CUSTOMER_TYPE
ORDER BY TOTAL_REVENUE DESC;
-- 16. Which city has the largest average tax/VAT percentage?
SELECT TOP 1
    CITY,
    ROUND(AVG((TAX_5 / TOTAL) * 100), 2) AS AVG_VAT_PERCENTAGE
FROM SALES
GROUP BY CITY
ORDER BY AVG_VAT_PERCENTAGE DESC;
-- 17. Which customer type pays the most in VAT?
SELECT TOP 1
    CUSTOMER_TYPE,
    SUM(TAX_5) AS TOTAL_VAT
FROM SALES
GROUP BY CUSTOMER_TYPE
ORDER BY TOTAL_VAT DESC;
-- 18. How many unique customer types are there?
SELECT COUNT(DISTINCT CUSTOMER_TYPE) AS UNIQUE_CUSTOMER_TYPES
FROM SALES;
-- 19. How many unique payment methods are there?
SELECT COUNT(DISTINCT PAYMENT) AS UNIQUE_PAYMENT_METHODS
FROM SALES;
-- 20. What is the most common customer type?
SELECT TOP 1
    CUSTOMER_TYPE,
    COUNT(*) AS NUMBER_OF_CUSTOMERS
FROM SALES
GROUP BY CUSTOMER_TYPE
ORDER BY NUMBER_OF_CUSTOMERS DESC;
-- 21. Which customer type buys the most?
SELECT TOP 1
    CUSTOMER_TYPE,
    SUM(QUANTITY) AS TOTAL_QUANTITY_BOUGHT
FROM SALES
GROUP BY CUSTOMER_TYPE
ORDER BY TOTAL_QUANTITY_BOUGHT DESC;
-- 22. What is the gender of most customers
SELECT TOP 1
    GENDER,
    COUNT(*) AS NUMBER_OF_CUSTOMERS
FROM SALES
GROUP BY GENDER
ORDER BY NUMBER_OF_CUSTOMERS DESC;
      


-- 23. What is the gender distribution per branch
 SELECT BRANCH,GENDER ,
    COUNT(*) AS NUMBER_OF_CUSTOMERS
      FROM SALES
  GROUP BY BRANCH,GENDER
  ORDER BY BRANCH,GENDER
--24. Which day of the week has the best average rating
SELECT TOP 1
    DATENAME(WEEKDAY, [DATE]) AS DAY_OF_WEEK,
    ROUND(AVG(RATING), 2) AS AVG_RATING
FROM SALES
GROUP BY
    DATEPART(WEEKDAY, [DATE]),
    DATENAME(WEEKDAY, [DATE])
ORDER BY AVG_RATING DESC;
-- 25. Which day of the week has the best average rating per branch (example: C)?
WITH BRANCH_DAY AS
(
    SELECT
        BRANCH,
        DATENAME(WEEKDAY, [DATE]) AS DAY_OF_WEEK,
        ROUND(AVG(RATING), 2) AS AVG_RATING,
        RANK() OVER
        (
            PARTITION BY BRANCH
            ORDER BY AVG(RATING) DESC
        ) AS RANKING
    FROM SALES
    GROUP BY
        BRANCH,
        DATENAME(WEEKDAY, [DATE])
)
SELECT
    BRANCH,
    DAY_OF_WEEK,
    AVG_RATING
FROM BRANCH_DAY
WHERE RANKING = 1
ORDER BY BRANCH;