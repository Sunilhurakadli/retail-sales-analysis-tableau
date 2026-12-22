CREATE DATABASE retail_sales_project;

USE retail_sales_project;

SELECT
    COUNT(*) AS Total_Records,
    ROUND(SUM(Revenue), 2) AS Total_Revenue,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    COUNT(DISTINCT StockCode) AS Total_Products,
    SUM(Quantity) AS Total_Quantity_Sold
FROM retail_sales;

SELECT
    COUNT(DISTINCT StockCode) AS MySQL_Default_Count,

    COUNT(
        DISTINCT CAST(StockCode AS BINARY)
    ) AS Exact_StockCode_Count,

    COUNT(*) - COUNT(StockCode) AS Missing_StockCodes

FROM retail_sales;

SELECT
    COUNT(
        DISTINCT CAST(StockCode AS BINARY)
    ) AS Total_Products
FROM retail_sales;

## Monthly Revenue
SELECT 
DATE_FORMAT(InvoiceDate,'%Y-%m') AS Sales_Month,
ROUND(SUM(Revenue),2) AS Total_Revenue,
COUNT(DISTINCT InvoiceNO)AS Total_Orders,
SUM(Quantity) AS Total_Quantity
FROM retail_sales
GROUP BY DATE_FORMAT(InvoiceDate,'%Y-%m')
ORDER BY Sales_Month;

SELECT
MIN(InvoiceDate) AS First_Transaction,
MAX(InvoiceDate) AS Last_Transaction
FROM retail_sales;

##Top 10 Products by Revenue
SELECT 
StockCode,Description,
SUM(Quantity) AS Total_Quantity,
COUNT(DISTINCT InvoiceNo) AS Total_Orders,
ROUND(SUM(Revenue), 2) AS Total_Revenue_GBP
FROM retail_sales
WHERE StockCode NOT IN ('DOT', 'POST', 'M')
GROUP BY BINARY StockCode,StockCode,Description
ORDER BY Total_Revenue_GBP DESC
LIMIT 10;

## Top 10 Customers by Revenue
SELECT
CustomerID,
COUNT(DISTINCT InvoiceNo) AS Total_Orders,
SUM(Quantity) AS Total_Quantity,
ROUND(SUM(Revenue), 2) AS Total_Revenue_GBP,
ROUND(SUM(Revenue) / COUNT(DISTINCT InvoiceNo),2) AS Average_Order_Value_GBP
FROM retail_sales
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY Total_Revenue_GBP DESC
LIMIT 10;

## Country-wise Sales
WITH country_summary AS (
    SELECT Country,
	ROUND(SUM(Revenue), 2) AS Total_Revenue,
	COUNT(DISTINCT InvoiceNo) AS Total_Orders,
	COUNT(DISTINCT CustomerID) AS Total_Customers,
	SUM(Quantity) AS Total_Quantity
    FROM retail_sales
    GROUP BY Country
)
SELECT Country,Total_Revenue,Total_Orders,Total_Customers,Total_Quantity,
ROUND(Total_Revenue / Total_Orders, 2) AS Average_Order_Value,
ROUND(Total_Revenue /SUM(Total_Revenue) OVER () * 100, 2) AS Revenue_Share
FROM country_summary
ORDER BY Total_Revenue DESC;

## Customer Analysis
WITH customer_orders AS (
    SELECT CustomerID,
	COUNT(DISTINCT InvoiceNo) AS Total_Orders
    FROM retail_sales
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID
)
SELECT
COUNT(*) AS Total_Customers,
SUM(CASE WHEN Total_Orders > 1
        THEN 1 ELSE 0 END
    ) AS Repeat_Customers,
SUM(CASE WHEN Total_Orders = 1
        THEN 1 ELSE 0 END
    ) AS One_Time_Customers,
ROUND(SUM(CASE WHEN Total_Orders > 1
            THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    ) AS Repeat_Customer_Percentage
FROM customer_orders;

## Rank customers by revenue
USE retail_sales_project;

WITH customer_revenue AS (
    SELECT CustomerID,ROUND(SUM(Revenue), 2) AS Total_Revenue
    FROM retail_sales
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID
)
SELECT CustomerID,Total_Revenue,
RANK() OVER (
        ORDER BY Total_Revenue DESC
    ) AS Revenue_Rank,
DENSE_RANK() OVER (
        ORDER BY Total_Revenue DESC
    ) AS Dense_Revenue_Rank

FROM customer_revenue
ORDER BY Total_Revenue DESC
LIMIT 10;

## Top 3 revenue-generating customers in each country
WITH customer_country AS (
    SELECT Country,CustomerID,
        SUM(Revenue) AS Total_Revenue,
        COUNT(DISTINCT InvoiceNo) AS Total_Orders
FROM retail_sales
WHERE CustomerID IS NOT NULL
GROUP BY Country, CustomerID
),
ranked_customers AS (
    SELECT Country,CustomerID,
	ROUND(Total_Revenue, 2) AS Total_Revenue,
	Total_Orders,
	RANK() OVER ( 
    PARTITION BY Country
	ORDER BY Total_Revenue DESC
	) AS Country_Rank
FROM customer_country
)
SELECT *
FROM ranked_customers
WHERE Country_Rank <= 3
ORDER BY Country, Country_Rank;

## Top 3 customers by revenue in each country
WITH customer_revenue AS (
    SELECT Country,CustomerID,
	SUM(Revenue) AS Total_Revenue,
	COUNT(DISTINCT InvoiceNo) AS Total_Orders
FROM retail_sales
WHERE CustomerID IS NOT NULL
GROUP BY Country, CustomerID
),
ranked_customers AS (
    SELECT Country,CustomerID,
	ROUND(Total_Revenue, 2) AS Total_Revenue,
    Total_Orders,
ROW_NUMBER() OVER (
      PARTITION BY Country
      ORDER BY Total_Revenue DESC, CustomerID
      ) AS `Row_Number`
   FROM customer_revenue
)
SELECT *
FROM ranked_customers
WHERE `Row_Number` <= 3
ORDER BY Country, `Row_Number`;