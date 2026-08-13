-- Retrieve the total number of orders placed.
select count(order_id) as total_orders from orders;
-- Calculate the total revenue generated from pizza sales.
select round(sum(od.quantity*p.price),2) as total_revenue 
from order_details as od join pizzas p on 
p.pizza_id=od.pizza_id;
-- Identify the highest-priced pizza.
select pizza_types.name,pizzas.price
from pizza_types join pizzas on
pizza_types.pizza_type_id=pizzas.pizza_type_id
order by pizzas.price desc limit 1;
-- Identify the most common pizza size ordered.
select pizzas.size,order_details.order_id,
count(order_id) as count from order_details join pizzas on
order_details.pizza_id=pizzas.pizza_id
group by order_details.order_id,pizzas.size
order by count desc limit 1;
-- List the top 5 most ordered pizza types along with their quantities.
select pizza_types.name, sum(order_details.quantity) as total_pizzas
from pizzas join order_details on pizzas.pizza_id=order_details.pizza_id
join pizza_types on pizzas.pizza_type_id=pizza_types.pizza_type_id
group by pizza_types.name order by total_pizzas desc limit 5;
-- Join the necessary tables to find the total quantity of each pizza category ordered.
select pizza_types.category,sum(order_details.quantity) as total_quantity from pizzas join 
pizza_types on pizza_types.pizza_type_id=pizzas.pizza_type_id 
join order_details on order_details.pizza_id=pizzas.pizza_id
group by pizza_types.category order by total_quantity desc;
-- Determine the distribution of orders by hour of the day.
select hour(order_time), count(order_id) from orders 
group by hour(order_time);
-- Join relevant tables to find the category-wise distribution of pizzas.
select category,count(name) as total_name from pizza_types group by category;
-- Group the orders by date and calculate the average number of pizzas ordered per day.
select avg(quantity) from
(select orders.order_date,sum(order_details.quantity) as quantity from orders join order_details
on orders.order_id=order_details.order_id
group by orders.order_date) as order_quantity;
-- Determine the top 3 most ordered pizza types based on revenue.
select pizza_types.name,
order_details.quantity*pizzas.price as revenue
from pizza_types join pizzas
on pizzas.pizza_type_id=pizza_types.pizza_type_id
join order_details on order_details.pizza_id=pizzas.pizza_id order by revenue
desc limit 3;
-- Calculate the percentage contribution of each pizza type to total revenue.
select pizzas.pizza_type_id,round(sum(order_details.quantity*pizzas.price),2) as revenue,
round(sum(order_details.quantity*pizzas.price)/(select sum(order_details.quantity*pizzas.price) 
from pizzas join order_details on pizzas.pizza_id=order_details.pizza_id)*100,2)  as percentage
from pizzas join order_details on pizzas.pizza_id=order_details.pizza_id 
group by pizzas.pizza_type_id;
-- Analyze the cumulative revenue generated over time.
SELECT
    orders.order_date,
    SUM(order_details.quantity * pizzas.price) AS daily_revenue,

    SUM(SUM(order_details.quantity * pizzas.price))
    OVER (ORDER BY orders.order_date) AS cumulative_revenue

FROM orders
JOIN order_details
ON orders.order_id = order_details.order_id

JOIN pizzas
ON pizzas.pizza_id = order_details.pizza_id

GROUP BY orders.order_date

ORDER BY orders.order_date;
-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.
select pizzas.pizza_type_id,round(sum(pizzas.price*order_details.quantity),2) as revenue from pizzas join order_details on
pizzas.pizza_id=order_details.pizza_id group by pizzas.pizza_type_id order by revenue limit 3;