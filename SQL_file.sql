CREATE TABLE customers (
    customerID VARCHAR(20) PRIMARY KEY,
    gender VARCHAR(10),
    SeniorCitizen INTEGER,
    Partner VARCHAR(5),
    Dependents VARCHAR(5),
    tenure INTEGER,
    PhoneService VARCHAR(5),
    MultipleLines VARCHAR(25),
    InternetService VARCHAR(20),
    OnlineSecurity VARCHAR(25),
    OnlineBackup VARCHAR(25),
    DeviceProtection VARCHAR(25),
    TechSupport VARCHAR(25),
    StreamingTV VARCHAR(25),
    StreamingMovies VARCHAR(25),
    Contract VARCHAR(30),
    PaperlessBilling VARCHAR(5),
    PaymentMethod VARCHAR(40),
    MonthlyCharges NUMERIC(10,2),
    TotalCharges NUMERIC(10,2),
    Churn VARCHAR(5)
);



SELECT * FROM customers;



-- Basic SQL analysis --

-- 1. Find the total number of customers.
SELECT COUNT(*) AS total_customers
FROM customers;
   
-- 2. Find the total number of churned customers.
SELECT COUNT(*) AS churned_customers
FROM customers
WHERE churn='Yes';

-- 3. Calculate the overall churn rate.
SELECT
    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0 / COUNT(*),2
    ) AS churn_rate_percentage
FROM customers;

-- 4. Find the average monthly charges.
SELECT ROUND(AVG(monthlycharges),2) AS Avg_mothly_charges
FROM customers;

-- 5. Find the average customer tenure.
SELECT ROUND(AVG(tenure),2) AS Avg_mothly_charges
FROM customers;

-- Intermediate SQL analysis --

-- 1. Find the churn rate by contract type.
SELECT 
    contract,
    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0 / COUNT(*),2
    ) AS churn_rate
FROM customers
GROUP BY contract;

-- 2. Find the churn rate by internet service.
SELECT
    internetservice,
    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0 / COUNT(*),2
    ) AS churn_rate
FROM customers
GROUP BY internetservice;

-- 3. Find the average monthly charges for churned and retained customers.
SELECT 
    churn,
    ROUND(AVG(monthlycharges),2) AS Avg_monthly_charge
FROM customers
GROUP BY churn;

-- 4. Find the average tenure by churn status
SELECT 
    churn,
    ROUND(AVG(tenure),2) AS Avg_tenure
FROM customers
GROUP BY churn;

-- 5. Identify the most common payment method.
SELECT
    paymentmethod,
    COUNT(*)AS total_customers
FROM customers
GROUP BY paymentmethod
ORDER BY total_customers DESC
LIMIT 1;

-- 6. Find the percentage of senior citizens who churned.
SELECT 
	ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0 / COUNT(*),2
    ) AS churn_rate
FROM customers
WHERE seniorcitizen=1


-- 7. Compare churn rates between customers with and without dependents.
SELECT
    dependents,
	ROUND(
		COUNT(*) FILTER(WHERE churn='Yes')*100/COUNT(*),2
	) AS churn_rate
FROM customers
GROUP BY dependents;


-- Advanced SQL analysis --

-- 1. Identify the top 5 customer segments with the highest churn rate.
SELECT
    contract,
    internetservice,
    paymentmethod,
    seniorcitizen,
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY
    contract,
    internetservice,
    paymentmethod,
    seniorcitizen
HAVING COUNT(*) >= 20
ORDER BY churn_rate DESC
LIMIT 5;

-- 2. Find customers whose monthly charges are above the overall average.
SELECT 
	customerid,
	monthlycharges
FROM customers
WHERE monthlycharges >(
SELECT 
	ROUND(AVG(monthlycharges),2)
FROM customers
);

-- 3. Categorize customers into tenure groups.
ALTER TABLE customers
ADD COLUMN tenure_group VARCHAR(30)
UPDATE customers
SET tenure_group =
    CASE
        WHEN tenure BETWEEN 0 AND 12 THEN 'New Customers'
        WHEN tenure BETWEEN 13 AND 24 THEN 'Short-term'
        WHEN tenure BETWEEN 25 AND 48 THEN 'Medium-term'
        WHEN tenure BETWEEN 49 AND 72 THEN 'Long-term'
    END;
SELECT tenure , tenure_group 
FROM customers 
LIMIT 10;


-- 4. Find churn rates across tenure groups.
SELECT
    tenure_group,
    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0 / COUNT(*),
        2
    ) AS churn_rate
FROM customers
GROUP BY tenure_group
ORDER BY churn_rate DESC;


-- 5. Rank contract types based on churn rate.
SELECT
	contract,
	ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0 / COUNT(*),
        2
    ) AS churn_rate,

    RANK() OVER (
        ORDER BY
            COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0 / COUNT(*) DESC
    ) AS churn_rank
FROM customers
GROUP BY contract;

-- 6. Identify high-value customers who churned.
WITH high_value AS (
    SELECT
        customerid,
        tenure,
        monthlycharges,
        totalcharges,
        churn,
        PERCENT_RANK() OVER (
            ORDER BY monthlycharges DESC
        ) AS value_rank
    FROM customers
)
SELECT
    customerid,
    tenure,
    monthlycharges,
    totalcharges,
	churn
FROM high_value
WHERE churn = 'Yes'
  AND value_rank <= 0.10
ORDER BY monthlycharges DESC;





-- Create a business summary using SQL aggregations and conditional logic.--

SELECT
    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE churn = 'Yes'
    ) AS churned_customers,

    COUNT(*) FILTER (
        WHERE churn = 'No'
    ) AS retained_customers,

    ROUND(
        COUNT(*) FILTER (WHERE churn = 'Yes') * 100.0 / COUNT(*),
        2
    ) AS churn_rate,

    ROUND(
        COUNT(*) FILTER (WHERE churn = 'No') * 100.0 / COUNT(*),
        2
    ) AS retention_rate,

    ROUND(AVG(monthlycharges), 2) AS avg_monthly_charges,

    ROUND(SUM(monthlycharges), 2) AS total_monthly_revenue,

    ROUND(AVG(totalcharges), 2) AS avg_total_charges

FROM customers;