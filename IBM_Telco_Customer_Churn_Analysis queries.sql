/*
PROJECT: IBM Telco Customer Churn Analysis
FILE: IBM_Telco_Customer_Churn_Analysis.sql

This file organises the SQL statements supplied from the completed project
into numbered sections. The original table and column names are preserved.

Note:
- Repeated queries supplied more than once are retained where they appeared
  as separate executions.
- The standalone CASE expression and Tableau calculated field supplied at
  the end are documented as comments because they are not standalone SQL
  statements.
*/

-- ============================================================
-- 1. BASIC DATA EXPLORATION
-- ============================================================

-- 1.1 Count all records in the cleaned import table.
SELECT COUNT(*)
FROM ibm_telco_cleaned_sql_import_csv;

-- 1.2 Preview selected customer, contract, charge and churn fields.
SELECT
    customerID,
    Contract,
    MonthlyCharges,
    TotalCharges,
    Churn
FROM ibm_telco_cleaned_sql_import_csv;

-- 1.3 Retrieve customers who churned.
SELECT *
FROM ibm_telco_cleaned_sql_import_csv
WHERE Churn = 'Yes';

-- 1.4 Repeat execution of the churned-customer query as supplied.
SELECT *
FROM ibm_telco_cleaned_sql_import_csv
WHERE Churn = 'Yes';

-- 1.5 Retrieve customers on one-year or two-year contracts.
SELECT *
FROM ibm_telco_cleaned_sql_import_csv
WHERE Contract = 'One year'
   OR Contract = 'Two year';

-- 1.6 Display customers ordered by monthly charges, highest first.
SELECT
    customerID,
    Contract,
    MonthlyCharges,
    Churn
FROM ibm_telco_cleaned_sql_import_csv
ORDER BY MonthlyCharges DESC;


-- ============================================================
-- 2. CONTRACT ANALYSIS AND AGGREGATIONS
-- ============================================================

-- 2.1 Count customers by contract type.
SELECT
    Contract,
    COUNT(*) AS TotalCustomers
FROM ibm_telco_cleaned_sql_import_csv
GROUP BY Contract;

-- 2.2 Count churned customers by contract type.
SELECT
    Contract,
    COUNT(*) AS ChurnedCustomers
FROM ibm_telco_cleaned_sql_import_csv
WHERE Churn = 'Yes'
GROUP BY Contract;

-- 2.3 Contract-level customer totals, churn totals and churn rate.
SELECT
    Contract,
    COUNT(*) AS TotalCustomers,
    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS ChurnedCustomers,
    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS ChurnRate
FROM ibm_telco_cleaned_sql_import_csv
GROUP BY Contract;

-- 2.4 Average monthly charges by contract type.
SELECT
    Contract,
    AVG(MonthlyCharges) AS AverageMonthlyCharges
FROM ibm_telco_cleaned_sql_import_csv
GROUP BY Contract;

-- 2.5 Lowest and highest monthly charges by contract type.
SELECT
    Contract,
    MIN(MonthlyCharges) AS LowestCharge,
    MAX(MonthlyCharges) AS HighestCharge
FROM ibm_telco_cleaned_sql_import_csv
GROUP BY Contract;

-- 2.6 Contract charge ranges for contract groups with more than 1,500 customers.
SELECT
    Contract,
    MAX(MonthlyCharges) AS HighestCharge,
    MIN(MonthlyCharges) AS LowestCharge,
    COUNT(*) AS TotalCustomers
FROM ibm_telco_cleaned_sql_import_csv
GROUP BY Contract
HAVING COUNT(*) > 1500;


-- ============================================================
-- 3. DUPLICATE CHECKS
-- ============================================================

-- 3.1 Identify CustomerIDs appearing more than once.
SELECT
    CustomerID,
    COUNT(*) AS TotalRecords
FROM ibm_telco_cleaned_sql_import_csv
GROUP BY CustomerID
HAVING COUNT(*) > 1;


-- ============================================================
-- 4. CREATING CUSTOMER AND SERVICES TABLES
-- ============================================================

-- 4.1 Create the customer table from the cleaned import table.
CREATE TABLE telco_customers AS
SELECT
    CustomerID,
    gender,
    SeniorCitizen,
    Partner,
    Dependents,
    tenure,
    Contract,
    MonthlyCharges,
    TotalCharges
FROM ibm_telco_cleaned_sql_import_csv;

-- 4.2 Create the services table from the cleaned import table.
CREATE TABLE telco_services AS
SELECT
    CustomerID,
    InternetService,
    OnlineSecurity,
    OnlineBackup,
    DeviceProtection,
    TechSupport,
    StreamingTV,
    StreamingMovies,
    Churn
FROM ibm_telco_cleaned_sql_import_csv;

-- 4.3 Count records in the customer table.
SELECT COUNT(*) AS TotalCustomers
FROM telco_customers;

-- 4.4 Count records in the services table.
SELECT COUNT(*) AS TotalCustomers
FROM telco_services;


-- ============================================================
-- 5. INNER JOIN AND LEFT JOIN
-- ============================================================

-- 5.1 Combine customer and service details using INNER JOIN.
SELECT
    c.CustomerID,
    c.Contract,
    c.MonthlyCharges,
    s.InternetService,
    s.Churn
FROM telco_customers AS c
INNER JOIN telco_services AS s
    ON c.CustomerID = s.CustomerID;

-- 5.2 Combine customer and service details using LEFT JOIN.
SELECT
    c.CustomerID,
    c.Contract,
    s.InternetService,
    s.Churn
FROM telco_customers AS c
LEFT JOIN telco_services AS s
    ON c.CustomerID = s.CustomerID;

-- 5.3 Check for customer records without a matching services record.
SELECT
    c.CustomerID,
    s.CustomerID
FROM telco_customers AS c
LEFT JOIN telco_services AS s
    ON c.CustomerID = s.CustomerID
WHERE s.CustomerID IS NULL;


-- ============================================================
-- 6. SHORT-TERM AND LONG-TERM CUSTOMER SEGMENTATION
-- ============================================================

-- 6.1 Classify each customer using the 24-month tenure threshold.
SELECT
    CustomerID,
    tenure,
    CASE
        WHEN tenure >= 24 THEN 'Long-Term Customer'
        ELSE 'Short-Term Customer'
    END AS CustomerCategory
FROM telco_customers;

-- 6.2 Count customers in each tenure category.
SELECT
    CASE
        WHEN tenure >= 24 THEN 'Long-Term Customer'
        ELSE 'Short-Term Customer'
    END AS CustomerCategory,
    COUNT(*) AS TotalCustomers
FROM telco_customers
GROUP BY CustomerCategory;

-- 6.3 Compare customer totals, churned customers and churn rate by category.
SELECT
    CASE
        WHEN c.tenure >= 24 THEN 'Long-Term Customer'
        ELSE 'Short-Term Customer'
    END AS CustomerCategory,

    COUNT(*) AS TotalCustomers,

    SUM(CASE
        WHEN s.Churn = 'Yes' THEN 1
        ELSE 0
    END) AS ChurnedCustomers,

    ROUND(
        SUM(CASE
            WHEN s.Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS ChurnRate

FROM telco_customers AS c
INNER JOIN telco_services AS s
    ON c.CustomerID = s.CustomerID
GROUP BY CustomerCategory;

-- 6.4 Repeat execution of the customer-category churn comparison as supplied.
SELECT
    CASE
        WHEN c.tenure >= 24 THEN 'Long-Term Customer'
        ELSE 'Short-Term Customer'
    END AS CustomerCategory,

    COUNT(*) AS TotalCustomers,

    SUM(CASE
        WHEN s.Churn = 'Yes' THEN 1
        ELSE 0
    END) AS ChurnedCustomers,

    ROUND(
        SUM(CASE
            WHEN s.Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS ChurnRate

FROM telco_customers AS c
INNER JOIN telco_services AS s
    ON c.CustomerID = s.CustomerID
GROUP BY CustomerCategory;


-- ============================================================
-- 7. SHORT-TERM CHURN BY CONTRACT
-- ============================================================

-- 7.1 Count churned short-term customers by contract type.
SELECT
    c.Contract,
    COUNT(*) AS ChurnedCustomers
FROM telco_customers AS c
INNER JOIN telco_services AS s
    ON c.CustomerID = s.CustomerID
WHERE c.tenure < 24
    AND s.Churn = 'Yes'
GROUP BY c.Contract
ORDER BY ChurnedCustomers DESC;

-- 7.2 Compare short-term customer totals, churn totals and churn rate by contract.
SELECT
    c.Contract,
    COUNT(*) AS TotalCustomers,

    SUM(CASE
        WHEN s.Churn = 'Yes' THEN 1
        ELSE 0
    END) AS ChurnedCustomers,

    ROUND(
        SUM(CASE
            WHEN s.Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS ChurnRate

FROM telco_customers AS c
INNER JOIN telco_services AS s
    ON c.CustomerID = s.CustomerID
WHERE c.tenure < 24
GROUP BY c.Contract
ORDER BY ChurnRate DESC;


-- ============================================================
-- 8. SHORT-TERM CHURN BY INTERNET SERVICE
-- ============================================================

-- 8.1 Count churned short-term customers by internet service.
SELECT
    s.InternetService,
    COUNT(*) AS ChurnedCustomers
FROM telco_customers AS c
INNER JOIN telco_services AS s
    ON c.CustomerID = s.CustomerID
WHERE c.tenure < 24
    AND s.Churn = 'Yes'
GROUP BY s.InternetService
ORDER BY ChurnedCustomers DESC;

-- 8.2 Compare short-term customer totals, churn totals and churn rate by internet service.
SELECT
    s.InternetService,
    COUNT(*) AS TotalCustomers,

    SUM(CASE
        WHEN s.Churn = 'Yes' THEN 1
        ELSE 0
    END) AS ChurnedCustomers,

    ROUND(
        SUM(CASE
            WHEN s.Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS ChurnRate

FROM telco_customers AS c
INNER JOIN telco_services AS s
    ON c.CustomerID = s.CustomerID
WHERE c.tenure < 24
GROUP BY s.InternetService
ORDER BY ChurnRate DESC;


-- ============================================================
-- 9. FINAL DATA VALIDATION
-- ============================================================

-- 9.1 Validate total records, unique customers, churned and retained customers,
--     and the overall churn rate in the cleaned import table.
SELECT
    COUNT(*) AS TotalCustomers,
    COUNT(DISTINCT CustomerID) AS UniqueCustomers,

    SUM(CASE
        WHEN Churn = 'Yes' THEN 1
        ELSE 0
    END) AS ChurnedCustomers,

    SUM(CASE
        WHEN Churn = 'No' THEN 1
        ELSE 0
    END) AS RetainedCustomers,

    ROUND(
        SUM(CASE
            WHEN Churn = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS OverallChurnRate

FROM ibm_telco_cleaned_sql_import_csv;


-- ============================================================
-- SUPPLIED EXPRESSIONS THAT ARE NOT STANDALONE SQL QUERIES
-- ============================================================

-- CASE expression fragment supplied during the analysis:
-- CASE
--     WHEN Churn = 'Yes' THEN 1
--     ELSE 0
-- END

-- Tableau calculated field supplied with the SQL:
-- SUM(
--     IF [Churn] = "Yes" THEN 1
--     ELSE 0
--     END
-- )
-- /
-- COUNTD([Customer ID])
