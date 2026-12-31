-- Check 1 - MISSING CUSTOMER ID 
SELECT COUNT(*) AS Missing_Customer_ID 
FROM dbo.RetailCombined WHERE Customer_ID IS NULL;

-- Check 2 - Negative or Zero Quantity 
SELECT COUNT(*) AS Negative_Qty 
FROM dbo.RetailCombined WHERE Quantity <= 0;

-- Check 3 - Missing Discription 
SELECT COUNT(*) AS Missing_Description 
FROM dbo.RetailCombined 
WHERE Description IS NULL;

-- Check 4 - Exact Duplicate Rows
SELECT 
	Invoice , StockCode , Description , Quantity , InvoiceDate , Price, Customer_ID, Country, 
	COUNT(*) AS ExactDupeCount 
FROM dbo.RetailCombined 
GROUP BY Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
HAVING COUNT(*) > 1;




-- NOW ; DEDUPLICATE AND PRODUCE THE FINAL CLEANED TABLE 
WITH Deduped AS(
SELECT * ,
ROW_NUMBER() OVER(
PARTITION BY Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
ORDER BY (SELECT NULL)) AS Row_Num
FROM dbo.RetailCombined
)
SELECT Invoice, StockCode, Description, Quantity, InvoiceDate, Price,Customer_ID, Country, SourceSheet
INTO dbo.RetailCleaned
FROM Deduped 
WHERE Row_Num = 1;

-- NOW THE DATA CLEANING PART IS DONE (SQL PART)
SELECT * FROM dbo.RetailCleaned;
