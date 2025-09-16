#  Coffee-Sales-Analysis-Using-SQL
 

##  Project Level  
Intermediate SQL Project  

##  Project Overview  
This project analyzes coffee consumption, sales, revenue, rent, and customer behavior across multiple cities. Using SQL queries, insights were derived on market potential, top products, sales growth, and store expansion opportunities.  

##  Objective of the Project  
To evaluate coffee sales performance and market opportunities by analyzing city-level data on population, revenue, rent, and customer segmentation. The goal is to recommend the top cities for new store openings.  

## Entity Relationship Diagram (ERD)

This ER diagram represents the database structure for the Coffee Sales project.

![Coffee Sales ER Diagram](https://github.com/Nagarjuna141/Coffee-Sales-Analysis-Using-SQL/blob/main/Schema%20.png) 

---

##  Report  

```sql
-- How many people in each city are estimated to consume coffee?
SELECT city_name, ROUND((population*0.25)/1000000,2) as coffee_consumer_in_millions, city_rank
FROM city
ORDER BY 2 DESC;

-- Total Revenue from Coffee Sales (last quarter of 2023)
SELECT city_name, SUM(total) as city_total_sales
FROM (
    SELECT c.city_id, c.city_name, cu.customer_id, s.customer_id, s.sale_date, total
    FROM sales as s
    JOIN customers as cu ON s.customer_id = cu.customer_id
    JOIN city as c ON c.city_id = cu.city_id
)
WHERE EXTRACT(year from sale_date)=2023 AND EXTRACT(quarter from sale_date)=4
GROUP BY 1
ORDER BY city_total_sales DESC;

-- Sales Count for Each Product
SELECT p.product_name, COUNT(s.total) as Count_of_Product
FROM sales as s
JOIN products as p ON p.product_id = s.product_id
GROUP BY p.product_name
ORDER BY Count_of_Product DESC;

-- Average Sales Amount per City
SELECT c.city_name, SUM(total) as total_sales, COUNT(DISTINCT s.customer_id) AS total_count,
       ROUND(SUM(total)::numeric/COUNT(DISTINCT s.customer_id),2) as avg_sales
FROM sales as s
JOIN customers as cu ON s.customer_id = cu.customer_id
JOIN city as c ON c.city_id = cu.city_id
GROUP BY 1;

-- City Population and Coffee Consumers
WITH pop AS (
    SELECT city_name, ROUND((population*0.25)/1000000,2) as coffee_consumer_in_millions
    FROM city
),
customer_table AS (
    SELECT c.city_name, COUNT(DISTINCT cu.customer_id) as estimated_customer_count
    FROM customers AS cu
    JOIN city as c ON c.city_id = cu.city_id
    GROUP BY 1
)
SELECT pop.city_name, pop.coffee_consumer_in_millions, customer_table.estimated_customer_count
FROM pop
JOIN customer_table ON pop.city_name= customer_table.city_name;

-- Top Selling Products by City
SELECT *
FROM (
    SELECT c.city_name, p.product_name, COUNT(s.sale_id) as total_sales,
           DENSE_RANK() OVER(PARTITION BY c.city_name ORDER BY COUNT(s.sale_id) DESC) as ranks
    FROM sales AS s
    JOIN products as p ON p.product_id = s.product_id
    JOIN customers as cu ON cu.customer_id = s.customer_id
    JOIN city as c ON c.city_id = cu.city_id
    GROUP BY 1,2
) WHERE ranks <= 3;

-- Customer Segmentation by City
SELECT c.city_name, COUNT(DISTINCT cu.customer_name) as unique_count
FROM city as c
JOIN customers as cu ON c.city_id = cu.city_id
GROUP BY 1;

-- Average Sale vs Rent
SELECT ct.city_name, ct.estimated_rent,
       ROUND(SUM(s.total)::numeric/COUNT(DISTINCT cu.customer_name),2) as avg_sales,
       ROUND(ct.estimated_rent::numeric/COUNT(DISTINCT cu.customer_name),2) AS avg_customer_rent
FROM sales AS s
JOIN customers AS cu ON cu.customer_id = s.customer_id
JOIN city AS ct ON ct.city_id = cu.city_id
GROUP BY 1,2;

-- Monthly Sales Growth
WITH my AS (
    SELECT c.city_name, EXTRACT(year FROM sale_date) AS year, EXTRACT(month FROM sale_date) AS month,
           SUM(total) as cr_total_sales,
           LAG(SUM(total),1) OVER(PARTITION BY c.city_name ORDER BY EXTRACT(year FROM sale_date), EXTRACT(month FROM sale_date)) AS last_month_sales
    FROM sales AS s
    JOIN customers AS cu ON s.customer_id = cu.customer_id
    JOIN city AS c ON c.city_id = cu.city_id
    GROUP BY 1,2,3
    ORDER BY 1,2,3
)
SELECT city_name, year, month, cr_total_sales, last_month_sales,
       ROUND((cr_total_sales-last_month_sales)::numeric/last_month_sales::numeric *100,2) as growth
FROM my
WHERE last_month_sales IS NOT NULL;

-- Market Potential Analysis
SELECT *
FROM (
    SELECT c.city_name, c.estimated_rent,
           ROUND((c.population*0.25)/1000000,2) as coffee_consumer_in_millions,
           SUM(total) as total_sales,
           COUNT(DISTINCT cu.customer_name) as count_cu,
           RANK() OVER(ORDER BY SUM(total) DESC) as ranks
    FROM sales AS s
    JOIN customers AS cu ON s.customer_id = cu.customer_id
    JOIN city AS c ON c.city_id = cu.city_id
    GROUP BY 1,2,3
) WHERE ranks <= 3;
```  

---

##  Conclusion  

After analyzing the data, the recommended **top three cities for new store openings** are:  

- **Pune** → Highest total revenue, low rent per customer, and strong average sales.  
- **Delhi** → Largest estimated coffee consumers (7.7M) and highest number of customers.  
- **Jaipur** → High customer base with low average rent per customer and healthy sales figures.  

This project shows how SQL can be leveraged for **market research, sales analysis, and business expansion strategies**.  
