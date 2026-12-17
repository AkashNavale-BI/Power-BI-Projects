CREATE DATABASE EcommerceCustomerAnalytics;
USE EcommerceCustomerAnalytics;

-- Check row count of both the tables
SELECT COUNT(*) AS rows_2009_2010 FROM [dbo].[Year 2009-2010];
SELECT COUNT(*) AS rows_2010_2011 FROM [dbo].[Year 2010-2011];

SELECT * FROM [dbo].[Year 2009-2010];
SELECT * FROM [dbo].[Year 2010-2011];

-- Combine both tables and convert the type safely
SELECT
	Invoice, StockCode, Description, Quantity,
	COALESCE(
		TRY_CONVERT(datetime2, InvoiceDate, 120),
		TRY_CONVERT(datetime2, InvoiceDate, 105)
	) AS InvoiceDate,

	TRY_CONVERT(decimal(10,2), Price) AS Price,
	Customer_ID, Country, '2009-2010' AS SourceSheet
INTO [dbo].RetailCombined
FROM [dbo].[Year 2009-2010]

UNION ALL

SELECT
	Invoice, Stockcode, Description, Quantity,
	COALESCE(
		TRY_CONVERT(datetime2, InvoiceDate, 120),
		TRY_CONVERT(datetime2, InvoiceDate, 105)
	) AS InvoiceDate,

	TRY_CONVERT(decimal(10,2), Price) AS Price,
	Customer_ID, Country, '2010-11' AS SourceSheet

FROM [dbo].[Year 2010-2011];


-- CONFIRM THE TYPE CONVERSION WORKED WELL
SELECT COUNT(*) AS TotalCount FROM RetailCombined;
SELECT COUNT(*) AS Failed_Date FROM RetailCombined WHERE InvoiceDate IS NULL;
SELECT COUNT(*) AS Failed_Price FROM RetailCombined WHERE Price IS NULL;


-- DATA EXPLORATION - CHECK THE FOLLOWING
-- CHECK 1 - MISSING CUSTOMER IDs
SELECT COUNT(*) AS Missing_IDs FROM RetailCombined WHERE Customer_ID IS NULL;

-- CHECK 2 - NEGATIVE OR ZERO QUANTITY
SELECT COUNT(*) AS Negative_Qty FROM RetailCombined WHERE Quantity <= 0;

-- CHECK 3 - MISSING DESCRIPTION
SELECT COUNT(*) AS Missing_Desc FROM RetailCombined WHERE Description IS NULL;

-- CHECK 4 - TOTAL DUPLICATE ROWS
SELECT 
Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country,
COUNT(*) [Duplicated Count]
FROM RetailCombined
GROUP BY Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
HAVING COUNT(*) > 1;

-- DEDUPLICATE THE DATA INTO A NEW TABLE

WITH Deduped AS(
	SELECT *,
		ROW_NUMBER() OVER( 
		PARTITION BY Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
			ORDER BY (SELECT NULL)
		) AS RowNum
	FROM RetailCombined
)

SELECT Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country, SourceSheet
INTO RetailCleaned
FROM Deduped
WHERE RowNum = 1;


-- CREATE AN OUTPUT FROM THE CLEANED TABLE
SELECT * FROM RetailCleaned;
