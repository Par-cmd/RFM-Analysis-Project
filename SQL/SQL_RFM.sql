use parth;
#Table check
SELECT *
FROM retail_transactions
LIMIT 10;

#Total records
SELECT COUNT(*) AS total_records
FROM retail_transactions;

#Total customers
SELECT COUNT(DISTINCT CustomerID) AS total_customers
FROM retail_transactions;

#Total orders
SELECT COUNT(DISTINCT InvoiceNo) AS total_orders
FROM retail_transactions;

#Total revenue
SELECT ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions;

# RFM Analysis – Main Queries

# Customer-wise Recency, Frequency, Monetary
SELECT
    CustomerID,

    DATEDIFF(
        (SELECT DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY)
         FROM retail_transactions),
        MAX(InvoiceDate)
    ) AS Recency,

    COUNT(DISTINCT InvoiceNo) AS Frequency,

    ROUND(SUM(Revenue), 2) AS Monetary

FROM retail_transactions

GROUP BY CustomerID;

#RFM table create karna
CREATE TABLE customer_rfm AS

SELECT
    CustomerID,

    DATEDIFF(
        (SELECT DATE_ADD(MAX(InvoiceDate), INTERVAL 1 DAY)
         FROM retail_transactions),
        MAX(InvoiceDate)
    ) AS Recency,

    COUNT(DISTINCT InvoiceNo) AS Frequency,

    ROUND(SUM(Revenue), 2) AS Monetary

FROM retail_transactions

GROUP BY CustomerID;

#RFM TABLE CHECK:
SELECT *
FROM customer_rfm
LIMIT 10;

#RFM Scoring
CREATE TABLE rfm_scores AS

SELECT
    CustomerID,
    Recency,
    Frequency,
    Monetary,

    6 - NTILE(5) OVER (ORDER BY Recency ASC) AS R_Score,

    6 - NTILE(5) OVER (ORDER BY Frequency DESC) AS F_Score,

    6 - NTILE(5) OVER (ORDER BY Monetary DESC) AS M_Score

FROM customer_rfm;

# Create Customer Segmentation
CREATE TABLE customer_segments AS

SELECT
    CustomerID,
    Recency,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,

    CASE

        WHEN R_Score >= 4
         AND F_Score >= 4
         AND M_Score >= 4
        THEN 'Champions'

        WHEN R_Score >= 3
         AND F_Score >= 3
        THEN 'Loyal Customers'

        WHEN R_Score >= 4
         AND F_Score <= 2
        THEN 'New Customers'

        WHEN R_Score <= 2
         AND F_Score >= 3
        THEN 'At Risk'

        WHEN R_Score <= 2
         AND F_Score <= 2
        THEN 'Hibernating'

        ELSE 'Others'

    END AS Customer_Segment

FROM rfm_scores;

#Total customers in each segment
SELECT
    Customer_Segment,
    COUNT(*) AS Total_Customers

FROM customer_segments

GROUP BY Customer_Segment

ORDER BY Total_Customers DESC;

#Segment-wise revenue
SELECT
    Customer_Segment,

    COUNT(*) AS Total_Customers,

    ROUND(SUM(Monetary), 2) AS Total_Revenue,

    ROUND(AVG(Monetary), 2) AS Average_Spending

FROM customer_segments

GROUP BY Customer_Segment

ORDER BY Total_Revenue DESC;

#Top 10 customers
SELECT *
FROM customer_segments
ORDER BY Monetary DESC
LIMIT 10;

#Business questions – RFM Analysis
SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders

FROM retail_transactions

GROUP BY CustomerID

HAVING COUNT(DISTINCT InvoiceNo) > 1

ORDER BY Total_Orders DESC;
