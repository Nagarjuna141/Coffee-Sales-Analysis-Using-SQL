-- How many people in each city are estimated to cosume coffee,give that 25% of the population dies ?


SELECT city_name,ROUND((population*0.25)/1000000,2) as coffee_consumer_in_millions,city_rank FROM city
ORDER BY 2 DESC

--Total Revenue from Coffee Sales
--What is the total revenue generated from coffee sales across all cities in the last quarter of 2023?
SELECT city_name,SUM(total) as city_total_sales FROM
(
SELECT c.city_id,c.city_name, cu.customer_id,s.customer_id,s.sale_date,total FROM sales as s
JOIN customers as cu
ON s.customer_id =cu.customer_id
JOIN city as c
ON c.city_id =cu.city_id
)
WHERE EXTRACT(year from sale_date)=2023
AND
EXTRACT(quarter from sale_date)=4
GROUP BY 1 
ORDER BY city_total_sales DESC;

--Sales Count for Each Product
--How many units of each coffee product have been sold?

SELECT p.product_name,COUNT(s.total) as Count_of_Product
FROM sales as s
JOIN products as p
ON p.product_id = s.product_id
GROUP BY p.product_name 
ORDER BY Count_of_Product DESC

--Average Sales Amount per City
---What is the average sales amount per customer in each city?


SELECT c.city_name, SUM(total) as total_sales,COUNT(DISTINCT s.customer_id) AS total_count,
ROUND(SUM(total)::numeric/COUNT(DISTINCT s.customer_id),2) as avg_sales
FROM sales as s
JOIN customers as cu
ON s.customer_id =cu.customer_id
JOIN city as c
ON c.city_id =cu.city_id
GROUP BY 1

--City Population and Coffee Consumers
--Provide a list of cities along with their populations and estimated coffee consumers.
WITH pop AS
(
SELECT city_name,ROUND((population*0.25)/1000000,2) as coffee_consumer_in_millions FROM city
), 
customer_table
as
(
SELECT c.city_name,COUNT(DISTINCT cu.customer_id) as estimated_customer_count FROM customers AS cu
JOIN city as c
ON c.city_id =cu.city_id
GROUP BY 1
)
SELECT pop.city_name,pop.coffee_consumer_in_millions,customer_table.count_of_c
FROM pop 
JOIN customer_table 
ON pop.city_name= customer_table.city_name

--Top Selling Products by City
--What are the top 3 selling products in each city based on sales volume?

SELECT* FROM(
SELECT c.city_name,p.product_name,COUNT(s.sale_id) as total_sales,
DENSE_RANK()OVER(PARTITION BY c.city_name ORDER BY COUNT(s.sale_id) DESC ) as ranks
FROM sales AS s
JOIN products as p
ON p.product_id = s.product_id
JOIN customers as cu
ON cu.customer_id =s.customer_id
JOIN city as c
ON c.city_id =cu.city_id
GROUP BY 1,2
)
WHERE ranks <=3

 
--Customer Segmentation by City
--How many unique customers are there in each city who have purchased coffee products?

SELECT c.city_name,COUNT(DISTINCT cu.customer_name) as unique_count
FROM city as c
JOIN customers as cu
ON c.city_id = cu.city_id
GROUP BY 1

--Average Sale vs Rent
--Find each city and their average sale per customer and avg rent per customer
SELECT ct.city_name,ct.estimated_rent, ROUND(SUM(s.total)::numeric/COUNT(DISTINCT cu.customer_name),2) as avg_sales,
ROUND(ct.estimated_rent::numeric/COUNT(DISTINCT cu.customer_name),2) AS avg_coustmer_rent
FROM sales AS s
JOIN customers AS cu
ON cu.customer_id = s.customer_id
JOIN city as ct
ON ct.city_id = cu.city_id
GROUP BY 1,2


--Monthly Sales Growth
--Sales growth rate: Calculate the percentage growth (or decline) in sales over different time periods (monthly).

WITH
my
AS
(
SELECT c.city_name, EXTRACT(year FROM sale_date) AS month,EXTRACT(month FROM sale_date) AS YEAR,SUM(total) as cr_total_sales,
LAG(SUM(total),1) OVER(PARTITION BY c.city_name ORDER BY EXTRACT(year FROM sale_date),EXTRACT(month FROM sale_date)) AS last_month_sales 
FROM sales AS s
JOIN customers AS cu
ON s.customer_id = cu.customer_id
JOIN city AS c
ON c.city_id=cu.city_id
GROUP BY 1,2,3
ORDER BY 1,2,3
)
SELECT city_name, month,year,cr_total_sales,last_month_sales,
ROUND((cr_total_sales-last_month_sales)::numeric/last_month_sales::numeric *100,2) as growth FROM my
WHERE last_month_sales IS NOT NULL


--Market Potential Analysis
--Identify top 3 city based on highest sales, return city name, total sale, total rent, total customers, estimated coffee consumer

SELECT * FROM
(
SELECT c.city_name,c.estimated_rent,ROUND((c.population*0.25)/1000000,2) as coffee_consumer_in_millions,SUM(total) as total_sales,COUNT(DISTINCT cu.customer_name) as count_cu,
RANK() OVER(ORDER BY SUM(total) DESC ) as ranks
FROM sales AS s
JOIN customers AS cu
ON s.customer_id = cu.customer_id
JOIN city AS c
ON c.city_id=cu.city_id
GROUP BY 1,2,3
)
WHERE ranks <=3

/*After analyzing the data, the recommended top three cities for new store openings are:

City 1: Pune

Average rent per customer is very low.
Highest total revenue.
Average sales per customer is also high.
City 2: Delhi

Highest estimated coffee consumers at 7.7 million.
Highest total number of customers, which is 68.
Average rent per customer is 330 (still under 500).
City 3: Jaipur

Highest number of customers, which is 69.
Average rent per customer is very low at 156.
Average sales per customer is better at 11.6k.

*/