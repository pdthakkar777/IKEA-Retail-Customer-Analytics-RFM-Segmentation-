SELECT 
	@@VERSION AS SQL_server_version,
	@@SERVERNAME AS Server_name,
	DB_NAME() AS Current_database;

CREATE DATABASE Ecommerce_analytics;

USE Ecommerce_analytics;

SELECT DB_NAME() AS Current_database;

SELECT COUNT(*) AS total_rows FROM dbo.[Year 2009-2010];-- 541910 Records 
SELECT COUNT(*) AS total_rows FROM dbo.[Year 2010-2011]; -- 525461 Records 

SELECT * FROM dbo.[Year 2009-2010];
SELECT * FROM dbo.[Year 2010-2011];

-- Combining both the tables with data types conversion
SELECT 
	Invoice,StockCode,Description,Quantity,
	COALESCE(
		TRY_CONVERT(datetime2,InvoiceDate,120),
		TRY_CONVERT(datetime2,InvoiceDate,105)
		) AS InvoiceDate,
	TRY_CONVERT(DECIMAL(10,2),Price) AS Price,
	Customer_ID,Country, '2009-2010' AS SourceSheet
INTO dbo.RetailCombined 
FROM dbo.[Year 2009-2010]

UNION ALL 
SELECT 
	Invoice,StockCode,Description,Quantity,
	COALESCE(
		TRY_CONVERT(datetime2,InvoiceDate,120),
		TRY_CONVERT(datetime2,InvoiceDate,105)
		) AS InvoiceDate,
	TRY_CONVERT(DECIMAL(10,2),Price) AS Price,
	Customer_ID, Country, '2010-2011' AS SourceSheet 
FROM 
	dbo.[Year 2010-2011];

-- CHECKING THE COMBINED TABLE 
SELECT * FROM dbo.RetailCombined;-- 1067371 Records

-- CHECKING MISSING CUSTOMER_ID's 
SELECT COUNT(*) AS missing_customer_ids
FROM 
	dbo.RetailCombined 
WHERE 
	Customer_ID IS NULL; -- 243007 

-- CHECKING ZERO OR NEGATIVE QUANTITIES 
SELECT 
	COUNT(*) AS zero_negative_quantity 
FROM 
	dbo.RetailCombined 
WHERE 
	Quantity <= 0; -- 22950 Records 

-- CHECKING MISSING DESCRIPTION 
SELECT 
	COUNT(*) AS missing_description_records 
FROM 
	dbo.RetailCombined 
WHERE 
	Description IS NULL; -- 4382 Records 

-- EXACT DUPLICATE RECORDS 
SELECT * FROM dbo.RetailCombined;
SELECT 
	Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country,
	COUNT(*) AS num_of_records 
FROM 
	dbo.RetailCombined 
GROUP BY 
	Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country
HAVING 
	COUNT(*) > 1; -- 32907 Duplicate records 

-- DEDUPLICATING ANF PRODUCING FINAL CLEANED TABLE 
WITH deduped AS (
SELECT 
	*,
	ROW_NUMBER() OVER(PARTITION BY Invoice,StockCode,Description,Quantity,InvoiceDate,Price,
	Customer_ID,Country ORDER BY (SELECT NULL)) AS row_num 
FROM 
	dbo.RetailCombined) 
SELECT 
	Invoice,StockCode,Description,Quantity,InvoiceDate,Price,Customer_ID,Country 
INTO dbo.RetailCleaned 
FROM 
	deduped 
WHERE 
	row_num=1;

-- CHECKING THE UPDATED NEW CLEANED TABLE 
SELECT * FROM dbo.RetailCleaned;