/*
Project: Telecom Customer Churn Analysis
Author: Dhruvi Solanki
Purpose: Analyze customer churn using SQL
*/


CREATE DATABASE Customer_churn;
use Customer_churn;


select * from Telco_customer;


-- Display all columns in the table
 
 describe Telco_customer
 
 
 -- Groups customer based on their churned status(Yes/No)

SELECT Churn, COUNT(*) AS customers
FROM Telco_customer
GROUP BY Churn;


 -- Check for missing (NULL) values in the TotalCharges column
 
SELECT COUNT(*) as Missing_TotalCharges
FROM Telco_customer
WHERE TotalCharges IS NULL;


-- Check for blank (empty string) values im the TotalCharges column

Select count(*) as Blank_TotalCharges
FROM Telco_customer
Where TotalCharges = '';


-- Identify duplicate customer IDs in the dataset 

Select customerID, COUNT(*) AS Duplicate_Count
from Telco_customer
Group by CustomerId
Having count(*) > 1;


-- Calculate the overall customer churn rate

SELECT
    COUNT(*) AS TotalCustomers,
    COUNT(case when Churn ='Yes' Then 1 end) as ChurnedCustomers,
    ROUND(
        COUNT(case when Churn ='Yes' Then 1 End) * 100.0/count(*),
        2
    ) AS ChurnRate
FROM Telco_customer


-- Display the number of customers by gender

Select 
gender,
COUNT(*) AS Customers
From Telco_customer
Group by gender;


-- Analyze churn rate based on customer gender

SELECT 
gender,
 COUNT(*) AS Customers,
 SUM(Churn='Yes') AS Churned,
 Round(100*SUM(Churn='Yes')/COUNT(*),2) AS ChurnRate
 From Telco_customer
 GROUP BY gender
 
 
 -- Analyze churn based on partner status

SELECT
Partner,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned,
ROUND(100*SUM(Churn='Yes')/COUNT(*),2) AS ChurnRate
FROM Telco_customer
GROUP BY Partner;


-- Analyze churn based on dependent status

SELECT
Dependents,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned,
ROUND(100*SUM(Churn='Yes')/COUNT(*),2) AS ChurnRate
FROM Telco_customer
GROUP BY Dependents;


-- Analyze churn rate among senior citizens

SELECT
SeniorCitizen,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned,
ROUND(100*SUM(Churn='Yes')/COUNT(*),2) AS ChurnRate
FROM Telco_customer
GROUP BY SeniorCitizen; 
 
 
 -- Compare churn rates across different contract types

SELECT
Contract,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned,
ROUND(100*SUM(Churn='Yes')/COUNT(*),2) AS ChurnRate
FROM Telco_customer
GROUP BY Contract;


-- Compare churn based on paperless billing

SELECT
PaperlessBilling,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned,
ROUND(100*SUM(Churn='Yes')/COUNT(*),2) AS ChurnRate
FROM Telco_customer
GROUP BY PaperlessBilling;


-- Analyze churn based on customer's payment methods

SELECT 
PaymentMethod,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned,
ROUND(100*SUM(Churn='Yes')/COUNT(*),2) AS ChurnRate
FROM Telco_customer
GROUP BY PaymentMethod;


-- Compare churn rates for different internet service types

SELECT
InternetService,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned,
ROUND(100*SUM(Churn='Yes')/COUNT(*),2) AS ChurnRate
FROM Telco_customer
GROUP BY InternetService


-- Calculate monthly revenue by internet service type

SELECT
InternetService,
ROUND(SUM(MonthlyCharges),2) AS MonthlyRevenue
FROM Telco_customer
GROUP BY InternetService;


-- Calculate average monthly charges for churned and retained customers

SELECT
Churn,
ROUND(AVG(MonthlyCharges),2) AS AvgMonthlyCharges
FROM Telco_customer
GROUP BY Churn;


-- Compare average customer tenure by churn status

SELECT
Churn,
ROUND(AVG(Tenure),2) AS AvgTenure
FROM Telco_customer
GROUP BY Churn;


-- Categorize customer into tenure groups and calculate churn rate 

SELECT 
CASE
WHEN tenure<=12 THEN '0-12 Months'
WHEN tenure<=24 THEN '13-24 Months'
WHEN tenure<=48 THEN '25-48 Months'
ELSE '49= months'
END AS TenureGroup,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned,
ROUND(100*SUM(Churn='Yes')/COUNT(*),2) AS ChurnRate
FROM Telco_customer
GROUP BY TenureGroup;


-- Identify customers with the longest tenure

SELECT
CustomerID,
Tenure,
MonthlyCharges
FROM Telco_customer
ORDER BY Tenure DESC
LIMIT 5;


-- Calculate estimated monthly revenue lost due to customer churn

SELECT 
ROUND(SUM(MonthlyCharges),2) AS MonthlyRevenueLost
FROM Telco_customer
WHERE Churn='Yes';


-- Calculate estimated monthly revenue by contract type

SELECT
Contract,
ROUND(SUM(MonthlyCharges),2) AS MonthlyRevenue
FROM Telco_customer
GROUP BY Contract;


-- Identify the top 10 customers with the highest monthly charges

SELECT
CustomerId,
MonthlyCharges
FROM Telco_customer
ORDER BY MonthlyCharges DESC
LIMIT 10;


-- Rank customers according to their monthly charges using a window function

SELECT 
CustomerID,
MonthlyCharges,
RANK() OVER(ORDER BY MonthlyCharges DESC) AS RankNo
FROM Telco_customer


-- Segment customers into Low, Medium, High spending categories

SELECT 
CustomerId,
MonthlyCharges,
CASE
WHEN MonthlyCharges<35 THEN 'Low'
WHEN MonthlyCharges<70 THEN 'Medium'
ELSE 'High'
END AS SpendingSegment
FROM Telco_customer;


-- Use a Common Table Expression  (CTE) to summarize churn by contract type

WITH ChurnSummary AS
(
SELECT
Contract,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned
FROM Telco_customer
GROUP BY Contract
)

SELECT *,
ROUND(100*Churned/Customers,2) AS ChurnRate
FROM ChurnSummary


-- Create a reusable SQL view contract-wise churn summary

CREATE VIEW ChurnSummary AS

SELECT
Contract,
COUNT(*) AS Customers,
SUM(Churn='Yes') AS Churned
FROM Telco_customer
GROUP BY Contract;

select * from ChurnSummary