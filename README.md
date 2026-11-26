# SQL--Sales-and-customer-analytics-Practice-Project
Advanced SQL practice project using Microsoft SQL server covering time based trends based on sales ,orders and quantity, customer segmentation, product performances and product segmentation product segmentation 
# SQL Sales and Customer Analytics

## Project Overview

This project focuses on analyzing retail sales performance, customer purchasing behavior and product performance using Microsoft SQL Server.

The primary objective is to transform transactional data into meaningful business insights by applying advanced SQL techniques, business-oriented analytical frameworks and reusable reporting views that support data-driven decision-making.

## Tools and Technologies

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)

## Dataset Overview

The project utilizes three relational datasets organized into a fact-and-dimension structure.

| Dataset | Records | Columns |
|---|---:|---:|
| fact_sales | 60,398 | 9 |
| dim_customers | 18,484 | 10 |
| dim_products | 295 | 11 |

**Sales Data Period:** December 2010 – January 2014

The sales fact table is connected to the customer and product dimension tables through customer_key and product_key.

## Business Objectives

- Evaluate sales performance across different time periods.
- Analyze cumulative sales trends.
- Compare product sales with previous recorded yearly performance.
- Identify category-wise contribution to overall revenue.
- Segment products based on cost and revenue generation.
- Classify customers based on purchasing lifespan and spending behavior.
- Develop reusable customer and product reporting views.

## Analytical Framework

### 1. Change Over Time Analysis

- Yearly sales trends
- Monthly sales trends
- Year and month-wise sales performance
- Yearly customer volume
- Yearly units sold

### 2. Cumulative Analysis

- Monthly sales aggregation
- Running total of calendar-month sales

### 3. Product Performance Analysis

- Yearly product sales performance
- Comparison with previous recorded yearly sales
- Difference in product sales performance using the LAG window function

### 4. Part-to-Whole Analysis

- Category-wise revenue contribution
- Percentage share of individual product categories
- Identification of revenue concentration

### 5. Data Segmentation

**Customer Segmentation**

Customers are classified into VIP, Regular and New segments based on purchasing lifespan and total spending.

**Product Cost Segmentation**

Products are grouped into four cost categories:

- Below 100
- 100–500
- 500–1000
- Above 1000

**Product Revenue Segmentation**

- High Revenue
- Mid Revenue
- Low Revenue

### 6. Customer Business Report

A reusable SQL view, `dbo.customer_business_report`, consolidates customer-level metrics, including:

- Customer demographics
- Age group classification
- Total customer spending
- Total orders
- Total quantity ordered
- Distinct products purchased
- Customer lifespan
- Customer segmentation
- Purchase recency
- Average order value

### 7. Product Business Report

A reusable SQL view, `product_business_report`, consolidates product-level metrics, including:

- Product category and subcategory
- Total revenue
- Revenue segmentation
- Total quantity sold
- Total orders
- Total customers
- Product lifespan
- Product recency
- Average order revenue
- Average monthly revenue

## Key Business Insights

- Total recorded sales amounted to approximately 29.36 million.
- Bikes contributed approximately 96.46% of overall sales, indicating substantial revenue concentration within a single product category.
- December recorded the highest aggregated calendar-month sales of approximately 3.21 million.
- The year 2013 recorded the highest sales of approximately 16.34 million.
- The documented customer segmentation analysis identified 14,629 New customers, 2,198 Regular customers and 1,655 VIP customers.
- The largest product cost segment was Below 100, comprising 110 products.

The first and last calendar years represent partial-year coverage and should not be directly compared with complete years without adjustment.

## SQL Concepts Demonstrated

- Common Table Expressions (CTEs)
- Window Functions
- LAG Function
- Running Totals
- Aggregate Functions
- Conditional Logic using CASE WHEN
- Joins and Subqueries
- Date and String Functions
- Data Type Conversion
- SQL Views
- Business KPI Calculations
- Multi-level Aggregations



## Conclusion

This project demonstrates the practical application of SQL in solving business problems related to sales performance, customer behavior and product analytics.

It highlights the ability to understand business requirements, develop structured analytical queries, calculate meaningful business KPIs and transform raw transactional data into actionable business insights.
