USE retail_banking_analytics;

-- Identify top deposit customers for relationship managers.
----- top 10 customers by balance

SELECT c.customer_id, UPPER(c.full_name) as Cust_Name, SUM(a.balance) as Total_Balance
FROM customers c 
JOIN accounts a ON c.customer_id=a.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY Total_Balance DESC
LIMIT 10;

-- Build targeted campaign lists excluding other gender.
----- customers with Other gender or in Dubai/Lahore

SELECT customer_id, gender
FROM customers
WHERE (city IN('Dubai', 'Lahore') OR gender NOT LIKE '%other')
ORDER BY customer_id, gender;

-- Identify wealthy regions for branch expansion.
----- Cities with average account balance > 50,000

SELECT c.customer_id, c.city, AVG(a.balance) as Avg_Balance
FROM customers c
JOIN accounts a ON c.customer_id=a.customer_id
GROUP BY c.customer_id, c.city
HAVING AVG(balance) > 50000
lIMIT 10;

-- Clean contact info and flag VIPs.
----- Normalize email domain and tag VIPs

SELECT c.customer_id, c.full_name, a.balance,
	TRIM(LOWER(c.full_name)) as Clean_name,
    TRIM(UPPER(c.city)) as City,
    CASE
		WHEN SUM(a.balance) OVER(PARTITION BY c.customer_id) >= 100000 THEN 'VIP' ELSE 'REGULAR' END as Customer_Seg
FROM customers c
JOIN accounts a ON c.customer_id=a.customer_id;

-- Top 3 customers per city for local RM outreach.
----- Rank customers per city

SELECT city, customer_id, total_Balance, rn
FROM (
	SELECT c.city, c.customer_id, SUM(a.balance) as total_Balance,
		ROW_NUMBER() OVER (PARTITION BY c.city ORDER BY SUM(a.balance) DESC) as rn
    FROM customers c 
JOIN accounts a ON c.customer_id=a.customer_id
GROUP BY c.city, c.customer_id) t
WHERE rn <= 3;

-- Identify high-balance accounts for premium offers.
----- Accounts with balance above overall average

SELECT customer_id, account_id account_type, balance
FROM accounts 
WHERE balance > (
		SELECT AVG(balance) 
        FROM accounts);

-- Find dormant accounts for re-activation campaigns.
----- Show customers without transactions

SELECT c.customer_id, c.full_name, a.account_id, t.txn_id
FROM customers c 
LEFT JOIN accounts a ON c.customer_id=a.customer_id
LEFT JOIN transactions t ON a.account_id=t.account_id
WHERE t.txn_id IS NULL;

-- Detect very active accounts for potential cash management services.
----- Count of credit vs debit per account, only show accounts with >50 txns

SELECT a.account_id,
	SUM(CASE WHEN t.txn_type = 'Credit' THEN 1 ELSE 0 END) as Credit_Count,
	SUM(CASE WHEN t.txn_type = 'Debit' THEN 1 ELSE 0 END) as Debit_Count, 
    COUNT(*) as Total_Trxns
FROM accounts a 
JOIN transactions t ON a.account_id=t.account_id
GROUP BY a.account_id
HAVING COUNT(*) > 10
ORDER BY Total_Trxns DESC;

-- Master customer list for cross-sell.
----- Compile unique list of customer ids from accounts and loans

SELECT DISTINCT customer_id FROM accounts
UNION 
SELECT DISTINCT customer_id FROM loans
UNION
SELECT DISTINCT customer_id FROM customers;














