use EcommerceDB

select * from Customers
select * from Order_Items
select * from Orders
select * from Products


--1. List all customers from Delhi.

Select * 
from Customers
where city = 'Delhi';

--2. Find total orders by status.

select 
      orders.status,
      COUNT(order_id) as Number_of_orders 
      from orders
      group by orders.status;

--3. Top 10 customers by number of orders.

select 
      top 10 C.customer_name,
      count(order_id) as total_orders
      from Customers c
      join Orders o
      on C.customer_id = O.customer_id
      group by customer_name
      order by total_orders Desc;

--4. Find revenue by category.


       Select p.category,
              SUM(oi.qty*oi.unit_price)AS revenue 
             From Products p
             Join order_items oi
             On oi.product_id=p.product_id
              Group by p.category;

--5. Show products never ordered.

 select * 
 from products p
 left join Order_Items oi
 on p.product_id = oi.product_id
 where oi.product_id is null;


 --6. Find customers with no orders.

 select * 
     from Customers
    left join Orders
    on customers.customer_id = Orders.customer_id
    where orders.customer_id is Null;

--7. Top 5 products by quantity sold.

select top 5 products.product_name, 
             sum(Order_Items.qty) as total_qty
        from Products
        join Order_Items
        on Products.product_id = Order_Items.product_id
        group by product_name
        order by total_qty Desc;

--8. Monthly revenue trend.

select month(o.order_date) as order_month,
       sum(oi.qty* oi.unit_price) as Total_revenue
    from Orders o 
    join Order_Items oi 
    on o.order_id = oi.order_id
    group by month(o.order_date) 
    order by order_month;

--9. Find cancelled order percentage.

    SELECT
COUNT(*) * 100.0 /
(SELECT COUNT(*) FROM Orders) AS Cancelled_Percentage
FROM Orders
WHERE status = 'Cancelled';


select * from Customers
select * from Order_Items
select * from Orders
select * from Products

--10. Average order value per customer.

WITH OrderValue AS
(
    SELECT
        o.customer_id,
        o.order_id,
        SUM(oi.qty * oi.unit_price) AS order_value
    FROM Orders o
    JOIN Order_Items oi
        ON o.order_id = oi.order_id
    GROUP BY
        o.customer_id,
        o.order_id
)

SELECT
    customer_id,
    AVG(order_value) AS average_order_value
FROM OrderValue
GROUP BY customer_id;


--11. Rank customers by revenue.
 
 with Cust_Revenue as 
 (
    select o.customer_id, c.customer_name,
    SUM(oi.qty * oi.unit_price) AS Revenue
    from orders o 
    join Order_Items oi 
    on o.order_id = oi.order_id
    join Customers c 
    on o.customer_id = c.customer_id
    group by o.customer_id,c.customer_name
   
) 

SELECT
    customer_id,customer_name,Revenue,
    Rank()OVER(order by Revenue DESC)AS customer_rank
FROM Cust_Revenue

--12. Top category in each month.
  
  With Top_Category as 
  (
    SELECT p.category,
       Sum(oi.qty*oi.unit_price) as Revenue,
       YEAR(o.order_date) AS year,
       Month(o.order_date) as Order_Month
     FROM Order_Items oi 
     JOIN Products p 
     ON p.product_id = oi.product_id
     JOIN Orders o 
     ON o.order_id = oi.order_id
     GROUP BY p.category,
       Month(o.order_date),YEAR(o.order_date)
         
  )

  SELECT *
  FROM 
  ( SELECT *,
  RANK() OVER(PARTITION BY order_month ORDER BY Revenue DESC) as Top_rank
   FROM Top_Category ) AS Ranked_data
   where top_rank = 1;

 ------------         

   SELECT *
FROM
(
SELECT
YEAR(o.order_date) AS year,
MONTH(o.order_date) AS month,
p.category,
SUM(oi.qty*oi.unit_price) revenue,
RANK() OVER(
PARTITION BY YEAR(o.order_date),MONTH(o.order_date)
ORDER BY SUM(oi.qty*oi.unit_price) DESC
) r_a_n_k
FROM Orders o
JOIN Order_Items oi
ON o.order_id=oi.order_id
JOIN Products p
ON oi.product_id=p.product_id
GROUP BY
YEAR(o.order_date),
MONTH(o.order_date),
p.category
)t
WHERE r_a_n_k=1;       
       

--13. Running total of monthly sales.

WITH MonthlySales AS
(
    SELECT
        YEAR(o.order_date) AS year,
        MONTH(o.order_date) AS Month,
        SUM(oi.qty * oi.unit_price) AS Sales
    FROM Orders o
    JOIN Order_Items oi
        ON o.order_id = oi.order_id
    GROUP BY
        Month(o.order_date),
        YEAR(o.order_date)
)

SELECT
    *,
    Sum(Sales) Over(order by MONTH,year) as Running_Total
FROM MonthlySales;

---


select * from Orders
select * from Products
Select * from Customers
select * from Order_Items

--14. Customers ordering from multiple categories.

SELECT c.customer_name,
      Count(DISTINCT p.category) AS Total_categories
  FROM orders o
  JOIN Customers c
  ON o.customer_id = c.customer_id
  JOIN Order_Items oi
  ON oi.order_id = o.order_id
  JOIN Products p
  ON P.product_id = oi.product_id
  GROUP BY customer_name
  having count(distinct p.category) >1;


--15. Products priced above category average.          
     
   Select *
          From(
               Select *,
                 AVG(price)Over(partition by category)As avg_price
                  From Products) x 
                  Where price >avg_price;
      

--16. Most popular product in each state.
         
          SELECT *
           FROM
             (
            SELECT
                p.product_name,
                c.state,
            SUM(oi.qty*oi.unit_price) as Revenue,
            RANK() OVER(
            PARTITION BY c.state
            ORDER BY SUM(oi.qty*oi.unit_price) DESC
             ) r_a_n_k
           FROM Order_Items oi
           JOIN Products p
           ON p.product_id = oi.product_id
           JOIN orders o
           ON oi.order_id = o.order_id
           JOIN customers c 
           ON c.customer_id = o.customer_id
           GROUP BY
            c.state,p.product_name
            )t
             WHERE r_a_n_k=1;     


--17. Find duplicate customer names.

 Select
      customer_name,
      count(customer_id) as Total_cust 
    FROM Customers 
    group by customer_name
    having count(*) > 1 ;


--18. Create a CTE to find repeat customers.

 
 Select
      customer_name,
      count(*) as Total_cust 
    FROM Customers 
    group by customer_name
    having count(*) = 1 ;