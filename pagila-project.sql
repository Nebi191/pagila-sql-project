--Question 1: 165 / 5.000 "Find the total number of rentals for each movie and rank them from most to least. The result will show the movie's id, title, and rental count."
SELECT
f.film_id,
f.title,
COUNT(r.rental_id) AS rental_count
FROM film AS f
LEFT JOIN inventory AS i ON f.film_id = i.film_id
LEFT JOIN rental AS r ON i.inventory_id = r.inventory_id
GROUP BY f.film_id, f.title
ORDER BY
	rental_count DESC;

--Question 2: How many films are there in each category?
SELECT
c.name AS category_name,
COUNT(f.film_id) AS film_count
FROM category AS c
LEFT JOIN film_category AS fc ON c.category_id = fc.category_id
LEFT JOIN film AS f ON fc.film_id = f.film_id
GROUP BY c.name
ORDER BY film_count DESC;

--Question 3: Which actor has acted in the most movies?
SELECT
a.actor_id,
a.first_name || ' ' || a.last_name AS full_name,
COUNT(f.film_id) AS total_movies
FROM actor AS a
LEFT JOIN film_actor AS f ON f.actor_id = a.actor_id
GROUP BY a.actor_id, full_name
ORDER BY total_movies DESC;

--Question 4: Which customer paid the most in total?
SELECT 
c.customer_id,
c.first_name || ' ' || c.last_name AS full_name,
SUM(p.amount) AS total_amount
FROM customer AS c
LEFT JOIN payment AS p ON c.customer_id = p.customer_id 
GROUP BY c.customer_id, 
ORDER BY total_amount DESC;

--Question 5: Which category generates the highest revenue?
SELECT
c.name AS category_name,
SUM(p.amount) AS total_revenue
FROM category c
JOIN film_category AS fc ON c.category_id = fc.category_id
JOIN film AS f ON fc.film_id = f.film_id
JOIN inventory AS i ON f.film_id = i.film_id
JOIN rental AS r ON i.inventory_id = r.inventory_id
JOIN payment AS p ON r.rental_id = p.rental_id
GROUP BY c.name
ORDER BY total_revenue DESC
LIMIT 1;

--Question 6: Which customers have rented more than 40 times?
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name AS full_name,
    COUNT(r.rental_id) AS total_rentals
FROM customer c
JOIN rental r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, full_name
HAVING COUNT(r.rental_id) > 40
ORDER BY total_rentals DESC;


--Question 7: Find the cashier (staff) who gets paid the most.
SELECT
s.staff_id,
first_name || ' ' || last_name AS full_name,
SUM(p.amount) AS total_payment
FROM staff AS s
JOIN payment AS p ON s.staff_id = p.staff_id
GROUP BY s.staff_id, full_name
ORDER BY total_payment DESC
LIMIT 1;


--Question 8: In which city do the most customers live?
SELECT 
    ci.city,
    COUNT(c.customer_id) AS total_customers
FROM customer c
JOIN address a ON c.address_id = a.address_id
JOIN city ci ON a.city_id = ci.city_id
GROUP BY ci.city
ORDER BY total_customers DESC
LIMIT 1;

--Question 9: Find the top 5 customers who rented the most movies.

WITH customer_rentals AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS full_name,
        COUNT(r.rental_id) AS total_rentals
    FROM customer c
    JOIN rental r ON c.customer_id = r.customer_id
    GROUP BY c.customer_id, full_name
),
ranked_customers AS (
    SELECT
        *,
        ROW_NUMBER() OVER (ORDER BY total_rentals DESC) AS rn
    FROM customer_rentals
)
SELECT *
FROM ranked_customers
WHERE rn <= 5   
ORDER BY total_rentals DESC;

--Question 10: In which categories of films is the average length of the film above the general average?
WITH avg_length_category AS (
SELECT
	c.category_id,
	c.name,
	ROUND(AVG(f.length)) AS avg_length
FROM category AS c
JOIN film_category AS fc ON c.category_id = fc.category_id
JOIN film AS f ON fc.film_id = f.film_id
GROUP BY c.category_id
ORDER BY avg_length
)
SELECT *
FROM avg_length_category
WHERE avg_length > (SELECT AVG(length) FROM film)
ORDER BY avg_length

--Question 11: Return the title of the longest movie for each category.
WITH longest_movie AS (
    SELECT
        f.film_id,
        f.title,
        c.name AS category_name,
        ROW_NUMBER() OVER (
            PARTITION BY c.category_id
            ORDER BY f.length DESC
        ) AS rn
    FROM film f
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category c ON fc.category_id = c.category_id
)
SELECT *
FROM longest_movie
WHERE rn = 1
ORDER BY category_name;

--Question 12: Find the total number of films each actor has made and list the actors who are above average.
WITH total_film_actor AS (
SELECT
	a.actor_id,
	a.first_name || ' ' || a.last_name AS full_name,
	COUNT(fa.film_id) AS total_film
FROM actor a
JOIN film_actor AS fa ON fa.actor_id = a.actor_id
JOIN film AS f ON f.film_id = fa.film_id
GROUP BY a.actor_id, full_name 
)
SELECT * FROM total_film_actor
WHERE total_film > (SELECT AVG(total_film) FROM total_film_actor)
ORDER BY total_film DESC;

--Question 13: Find the 3 cities with the highest total income.
SELECT
	p.customer_id,
	ci.city,
	SUM(p.amount) AS total_amount
FROM payment AS p
JOIN customer AS c ON p.customer_id = c.customer_id
JOIN address AS a ON c.address_id = a.address_id
JOIN city AS ci ON a.city_id = ci.city_id
GROUP BY p.customer_id, ci.city
ORDER BY total_amount


--Question 14: For each customer, find the first movie they rented.
WITH first_rental AS (
SELECT
	c.customer_id,
	c.first_name || ' ' || c.last_name AS full_name,
	r.rental_date,
	r.rental_id,
	ROW_NUMBER() OVER (PARTITION BY c.customer_id ORDER BY r.rental_date ASC) AS rn
FROM customer AS c
JOIN rental AS r ON c.customer_id = r.customer_id
)
SELECT customer_id, full_name, rental_id FROM first_rental
WHERE rn = 1
ORDER BY full_name;

--Question 15: Find the customers who rent the most movies in each store.
WITH customer_rentals AS (
SELECT
	s.store_id,
	c.customer_id,
	c.first_name || ' ' || c.last_name AS full_name,
    COUNT(r.rental_id) AS total_rentals
FROM customer AS c
JOIN rental AS r ON c.customer_id = r.customer_id
JOIN inventory AS i ON r.inventory_id = i.inventory_id
JOIN store AS s ON i.store_id = s.store_id
GROUP BY s.store_id, c.customer_id, full_name
	
),
ranked_customers AS (
SELECT
	*,
	ROW_NUMBER() OVER(PARTITION BY store_id ORDER BY total_rentals DESC) AS rn
FROM customer_rentals
)
SELECT store_id, customer_id, full_name, total_rentals
FROM ranked_customers
WHERE rn = 1
ORDER BY store_id

--Question 16: Compare (over/under) each customer's total payout to the overall average payout.
WITH total_payout AS (
SELECT
	c.customer_id,
	first_name || ' ' || last_name AS full_name,
	SUM(p.amount) AS total_amount
FROM customer AS c
JOIN rental AS r ON c.customer_id = r.customer_id
JOIN payment AS p ON r.rental_id = p.rental_id
GROUP BY c.customer_id
ORDER BY full_name, last_name
),
avg_payment AS (
SELECT
	ROUND(AVG(total_amount), 2) AS avg_amount
FROM total_payout
)
SELECT t.customer_id, t.full_name, t.total_amount, a.avg_amount,
CASE
	WHEN t.total_amount > a.avg_amount THEN 'Over'
	WHEN t.total_amount < t.total_amount THEN 'Under'
	ELSE 'Equal'
END AS comparison
from total_payout AS t
CROSS JOIN avg_payment AS a
ORDER BY t.total_amount DESC;

--Question 16: Find the 5 most rented movies in the last 3 months.
SELECT
	f.film_id,
	f.title,
	COUNT(r.rental_id) AS total_rentals
FROM rental AS r
JOIN inventory AS i ON r.inventory_id = i.inventory_id
JOIN film AS f ON i.film_id = f.film_id
WHERE r.rental_date >= CURRENT_DATE - INTERVAL '3 months'
GROUP BY f.film_id, f.title
ORDER BY total_rentals DESC
LIMIT 5;

--Question 17: List the top 3 categories with the longest movies and the average length in those categories.
WITH category_list AS (
SELECT
	c.category_id,
	c.name,
	ROUND(AVG(f.length), 2) AS avg_length
FROM category AS c
JOIN film_category AS fc ON c.category_id = fc.category_id
JOIN film AS f ON fc.film_id = f.film_id
GROUP BY c.category_id, c.name
)
SELECT *
FROM category_list
ORDER BY avg_length DESC
LIMIT 3;
--Question 18: Total payment and average payment by store

SELECT
	s.store_id,
	SUM(p.amount) AS total_payment,
	ROUND(AVG(p.amount), 2) AS avg_amount
FROM store AS s
JOIN inventory AS i ON s.store_id = i.store_id
JOIN rental AS r ON i.inventory_id = r.inventory_id
JOIN payment AS p ON r.rental_id = p.rental_id
GROUP BY s.store_id
ORDER BY total_payment DESC;

--Question 19: Which 3 actors have acted in the most films total and what is the total number of films each has?
WITH actor_totals AS (
SELECT
	a.actor_id,
	a.first_name || ' ' || a.last_name AS full_name,
	COUNT(f.film_id) AS total_film
FROM actor AS a
JOIN film_actor AS fc ON a.actor_id = fc.actor_id
JOIN film AS f ON f.film_id = fc.film_id
GROUP BY a.actor_id, full_name
)
SELECT 
* FROM(

	SELECT
		*,
		ROW_NUMBER() OVER(ORDER BY total_film DESC) AS rn

FROM actor_totals	
) ranked
WHERE rn <= 3;

--Question 20: Find the total rental revenue and total number of movies for each category.
SELECT
	c.category_id,
	c.name,
	SUM(p.amount) AS total_rental,
	COUNT(f.film_id) AS total_film
FROM category AS c
JOIN film_category AS fc  ON c.category_id = fc.category_id
JOIN film AS f ON fc.film_id = f.film_id
JOIN inventory AS i ON f.film_id = i.film_id
JOIN rental AS r ON i.inventory_id = r.inventory_id
JOIN payment AS p ON p.rental_id = r.rental_id
GROUP BY c.category_id, c.name
ORDER BY total_rental DESC;


--Question 21: Find customers who have not rented in the last 6 months.
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS full_name
FROM customer c
LEFT JOIN rental r 
    ON c.customer_id = r.customer_id
   AND r.rental_date >= CURRENT_DATE - INTERVAL '6 month'
WHERE r.rental_id IS NULL;

--Question 22: List the total number of rentals and average payment amount for each movie.
SELECT
	f.film_id,
	f.title,
	COUNT(r.rental_id) AS total_rental,
	ROUND(AVG(p.amount), 2) AS avg_amount
FROM film AS f
JOIN inventory AS i ON f.film_id = i.film_id
JOIN rental AS r ON r.inventory_id = i.inventory_id
JOIN payment AS p ON r.rental_id = p.rental_id
GROUP BY f.film_id,f.title
ORDER BY total_rental, avg_amount DESC;

--Question 23: List customers whose total payments are above average.
WITH customer_total AS (
    SELECT
        c.customer_id,
        c.first_name || ' ' || c.last_name AS full_name,
        SUM(p.amount) AS total_payment
    FROM customer c
    JOIN payment p ON c.customer_id = p.customer_id
    GROUP BY c.customer_id
),
with_avg AS (
    SELECT
        customer_id,
        full_name,
        total_payment,
        ROUND(AVG(total_payment) OVER(), 2) AS avg_payment
    FROM customer_total
)
SELECT *
FROM with_avg
WHERE total_payment > avg_payment;

--Question 24: Which category has the most expensive and longest films?
SELECT 
    c.category_id,
    c.name AS category_name,
    MAX(f.rental_rate) AS most_expensive,
    MAX(f.length) AS longest_film
FROM category c
JOIN film_category fc ON c.category_id = fc.category_id
JOIN film f ON f.film_id = fc.film_id
GROUP BY c.category_id, c.name
ORDER BY most_expensive DESC, longest_film DESC;

--Question 25: Find the total payments received by each cashier and the customer who paid the most.
WITH staff_payments AS (
    SELECT
        s.staff_id,
        s.first_name || ' ' || s.last_name AS staff_name,
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        p.amount
    FROM payment p
    JOIN staff s ON p.staff_id = s.staff_id
    JOIN customer c ON p.customer_id = c.customer_id
),
total_per_staff AS (
    SELECT
        staff_id,
        staff_name,
        SUM(amount) AS total_received
    FROM staff_payments
    GROUP BY staff_id, staff_name
),
max_payment_per_staff AS (
    SELECT
        staff_id,
        staff_name,
        customer_name,
        amount AS max_payment,
        ROW_NUMBER() OVER (PARTITION BY staff_id ORDER BY amount DESC) AS rn
    FROM staff_payments
)
SELECT 
    t.staff_id,
    t.staff_name,
    t.total_received,
    m.customer_name,
    m.max_payment
FROM total_per_staff t
JOIN max_payment_per_staff m ON t.staff_id = m.staff_id
WHERE m.rn = 1;





--

SELECT * FROM address
SELECT * FROM city
SELECT * FROM staff
SELECT * FROM film
SELECT * FROM inventory
SELECT * FROM film_category
SELECT * FROM category
SELECT * FROM actor
SELECT * FROM film_actor
SELECT * FROM store
SELECT * FROM payment
SELECT * FROM customer
SELECT * FROM rental