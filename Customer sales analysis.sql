USE [Retail sales analysis];

SELECT * FROM dbo.fact_sales; -- 60398 Records 
SELECT * FROM dbo.dim_customers; -- 18484 Records 
SELECT * FROM dbo.dim_products; -- 295 Records 

SELECT 
	YEAR(order_date) AS sales_year,
	SUM(sales_amount) AS total_sales
FROM 
	dbo.fact_sales
WHERE order_date IS NOT NULL
GROUP BY 
	YEAR(order_date);

SELECT 
	MONTH(order_date) AS month_num,
	FORMAT(order_date,'MMM') AS month_name,
	SUM(sales_amount) AS total_sales 
FROM 
	dbo.fact_sales
WHERE 
	order_date IS NOT NULL
GROUP BY 
	MONTH(order_date),FORMAT(order_date,'MMM')
ORDER BY 
	MONTH(order_date);

SELECT * FROM dbo.fact_sales;

SELECT 
	YEAR(order_date) AS Sales_year,
	SUM(sales_amount) AS Total_sales,
	COUNT(DISTINCT customer_key) AS Total_customers,
	SUM(quantity) AS total_units_sold 
FROM 
	dbo.fact_sales
WHERE 
	order_date IS NOT NULL 
GROUP BY 
	YEAR(order_date) 
ORDER BY 
	YEAR(order_date);

-- Year and month wise trend by total sales 
WITH year_monthly_sales AS (
SELECT
	YEAR(order_date) AS sales_year,
	MONTH(order_date) AS sales_month,
	FORMAT(order_date,'MMM') AS month_name,
	SUM(sales_amount) AS total_sales 
FROM 
	dbo.fact_sales
WHERE order_date IS NOT NULL 
GROUP BY 
	YEAR(order_date),
	MONTH(order_date),
	FORMAT(order_date,'MMM'))
	SELECT 
		sales_year,
		sales_month,
		month_name,
		total_sales 
	FROM year_monthly_sales
	ORDER BY 
		sales_year,sales_month;

-- Cumulative analysis 
-- Calculate total sales and total running sales for each month 

SELECT 
	Sales_month,
	Total_sales,
	SUM(Total_sales) OVER(ORDER BY month_num) 
FROM 
(SELECT 
	MONTH(order_date) AS month_num,
	FORMAT(order_date,'MMM') AS Sales_month,
	SUM(sales_amount) AS Total_sales 
FROM 
	dbo.fact_sales
WHERE 
	order_date IS NOT NULL
GROUP BY 
	MONTH(order_date),
	FORMAT(order_date,'MMM'))t;

-- Product Performance analysis 
-- Analyze the yearly performance of products by comparing each product sales to average sales performance
-- and previous year sales 
SELECT * FROM dbo.fact_sales;
SELECT * FROM dbo.dim_products;

WITH yearly_product_sales AS (
SELECT 
	YEAR(a.order_date) AS sales_year,
	b.product_name,
	SUM(a.sales_amount) AS total_sales
FROM 
	dbo.fact_sales a 
LEFT JOIN 
	dbo.dim_products b ON a.product_key=b.product_id 
WHERE 
	a.order_date IS NOT NULL AND 
	b.product_name IS NOT NULL
GROUP BY 
	YEAR(a.order_date),b.product_name)
	SELECT 
		sales_year,
		product_name,
		total_sales,
		LAG(total_sales) OVER(PARTITION BY product_name ORDER BY sales_year) AS previous_sales,
		(total_sales-LAG(total_sales) OVER(PARTITION BY product_name ORDER BY sales_year)) AS py_difference
		FROM yearly_product_sales;

-- Part to whole analysis 
-- Which categories contribute to the most of the overall sales 

SELECT * FROM dbo.fact_sales;
SELECT * FROM dbo.dim_products;

WITH category_sales AS (
SELECT 
	p.category,
	SUM(f.sales_amount) AS category_sales 
FROM 
	dbo.fact_sales f 
LEFT JOIN 
	dbo.dim_products p ON f.product_key=p.product_key 
GROUP BY 
	p.category)
SELECT 
	category,
	category_sales,
	SUM(category_sales) OVER() AS total_sales,
	CONCAT(ROUND((CAST(category_sales AS FLOAT)/SUM(category_sales) OVER())*100,2),'%') AS category_share
FROM 
	category_sales
ORDER BY 
	category_sales DESC;

-- Segmentation 
-- Segment product into cost segments and count how many products fall into each segment 
SELECT * FROM dbo.dim_products;

WITH product_cost_analysis AS (
SELECT 
	product_id,
	cost,
	CASE WHEN cost < 100 THEN 'Below 100'
		 WHEN cost BETWEEN 100 AND 500 THEN '100-500'
		 WHEN cost BETWEEN 500 AND 1000 THEN '500-1000'
		 ELSE 'Above 1000'
		 END AS cost_segmentation 
FROM 
	dbo.dim_products)
	SELECT 
		cost_segmentation,
		COUNT(product_id) AS total_products 
	FROM 
		product_cost_analysis 
	GROUP BY 
		cost_segmentation
	ORDER BY 
		total_products DESC;

-- Group customers into 3 segments 
-- VIP - 12 months of history and spending above 5000 
-- Regular - At least 12 months of history but spending below 5000 
-- New - Lifespan less than 12 months 
SELECT * FROM dbo.fact_sales;
SELECT * FROM dbo.dim_customers;

WITH customer_spending AS (
SELECT 
	b.customer_id,
	SUM(a.sales_amount) AS total_spends,
	DATEDIFF(month,MIN(order_date),MAX(order_date)) AS customer_lifespan	
FROM 
	dbo.fact_sales a 
LEFT JOIN 
	dbo.dim_customers b ON a.customer_key=b.customer_key
GROUP BY 
	b.customer_id)
	SELECT 
		customer_segment,
		COUNT(customer_id) AS total_customers 
	FROM 
	(SELECT 
		customer_id,
		CASE WHEN customer_lifespan>=12 AND total_spends > 5000 THEN 'VIP'
			 WHEN customer_lifespan>=12 AND total_spends <5000 THEN 'Regular'
			 WHEN customer_lifespan<12 THEN 'New'
			 ELSE null 
			 END AS customer_segment 
		FROM customer_spending)t
	WHERE customer_segment IS NOT NULL 
	GROUP BY 
		customer_segment
	ORDER BY 
		total_customers DESC;

-- Customer overall report 
GO 
CREATE VIEW dbo.customer_business_report AS 
WITH base_query AS (
SELECT 
	a.order_number,
	a.product_key,
	a.order_date,
	a.sales_amount,
	a.quantity,
	b.customer_key,
	b.customer_number,
	CONCAT(b.first_name,' ',b.last_name) AS customer_name,
	DATEDIFF(year,b.birthdate,GETDATE()) AS customer_age
FROM 
	dbo.fact_sales a 
LEFT JOIN 
	dbo.dim_customers b ON a.customer_key=b.customer_key),
	customer_aggregation AS (
	SELECT 
		customer_key,
		customer_number,
		customer_name,
		customer_age,
		SUM(sales_amount) AS customer_total_spends,
		COUNT(DISTINCT order_number) AS total_orders,
		SUM(quantity) AS total_qty_ordered,
		COUNT(DISTINCT product_key) AS total_products_ordered,
		MAX(order_date) AS last_order_date,
		DATEDIFF(month,MIN(order_date),MAX(order_date)) AS customer_lifespan 
	FROM 
		base_query 
	GROUP BY 
		customer_key,
		customer_number,
		customer_name,
		customer_age)
	SELECT 
		customer_key,
		customer_number,
		customer_name,
		customer_age,
		CASE WHEN customer_age BETWEEN 10 AND 19 THEN '10-19'
			 WHEN customer_age BETWEEN 20 AND 29 THEN '20-29'
			 WHEN customer_age BETWEEN 30 AND 39 THEN '30-39'
			 WHEN customer_age BETWEEN 40 AND 49 THEN '40-49'
			 ELSE '50 and Above'
			END AS age_group,
		customer_total_spends,
		total_orders,
		total_qty_ordered,
		total_products_ordered,
		last_order_date,
		customer_lifespan,
		CASE WHEN customer_lifespan>=12 AND customer_total_spends>5000 THEN 'VIP'
			 WHEN customer_lifespan>=12 AND customer_total_spends<=5000 THEN 'Regular'
			 WHEN customer_lifespan<=12 THEN 'New' 
			 ELSE NULL END AS customer_segmentation,
		DATEDIFF(day,last_order_date,GETDATE()) AS recency_days,
		(customer_total_spends/total_orders) AS avg_order_value
	FROM 
		customer_aggregation
	GO;

-- Product business analysis 
GO
CREATE VIEW product_business_report AS 
WITH product_base_query AS (
SELECT 
	a.order_number,
	a.order_date,
	a.sales_amount,
	a.quantity,
	a.customer_key,
	b.product_key,
	b.product_id,
	b.product_name,
	b.category,
	b.subcategory,
	b.cost 
FROM 
	dbo.fact_sales a 
LEFT JOIN 
	dbo.dim_products b ON a.product_key=b.product_key 
WHERE a.order_date IS NOT NULL),product_aggregation AS (
	SELECT 
		product_key,
		product_id,
		product_name,
		category,
		subcategory,
		SUM(sales_amount) AS total_revenue,
		SUM(quantity) AS total_qty_sold,
		MAX(order_date) AS last_ordered_date,
		COUNT(DISTINCT order_number) AS total_orders,
		COUNT(DISTINCT customer_key) AS total_customers,
		DATEDIFF(month,MIN(order_date),MAX(order_date)) AS product_lifespan 
	FROM 
		product_base_query
	GROUP BY 
		product_key,
		product_id,
		product_name,
		category,
		subcategory)
		SELECT 
			product_key,
			product_id,
			product_name,
			category,
			subcategory,
			total_revenue,
			CASE 
				WHEN total_revenue>100000 THEN 'High Revenue'
				WHEN total_revenue BETWEEN 50000 AND 100000 THEN 'Mid Revenue'
				ELSE 'Low Revenue'
				END AS Revenue_segmentation,
			total_qty_sold,
			last_ordered_date,
			total_orders,
			total_customers,
			product_lifespan,
			DATEDIFF(month,last_ordered_date,GETDATE()) AS recency,
			(total_revenue/total_orders) AS average_order_revenue,
			(total_revenue/product_lifespan) AS average_monthly_revenue 
		FROM 
			product_aggregation
		GO;

SELECT * FROM dbo.product_business_report;

