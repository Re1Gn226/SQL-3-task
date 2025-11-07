--первое задание
SELECT c.name AS category_name, COUNT(f.film_id) AS film_count
FROM category c
INNER JOIN film_category fc
ON c.category_id = fc.category_id
INNER JOIN film f
ON fc.film_id = f.film_id
GROUP BY c.name
ORDER BY film_count DESC;

--второе задание
SELECT a.first_name, a.last_name, count(r.rental_id) AS rental_count
FROM actor a
INNER JOIN film_actor fa
ON a.actor_id = fa.actor_id
INNER JOIN film f
ON fa.film_id = f.film_id
INNER JOIN inventory i 
ON f.film_id = i.film_id
INNER JOIN rental r
ON i.inventory_id = r.inventory_id
GROUP BY a.first_name, a.last_name
ORDER BY rental_count DESC
LIMIT 10;

--третье задание
SELECT name, p.amount
FROM category c
INNER JOIN film_category fc 
ON c.category_id = fc.category_id
INNER JOIN film f 
ON fc.film_id = f.film_id
INNER JOIN inventory i
ON f.film_id = i.film_id
INNER JOIN rental r
ON i.inventory_id = r.inventory_id
INNER JOIN payment p
ON r.rental_id = p.rental_id 
ORDER BY p.amount DESC
LIMIT 1;

--четвертое задание
SELECT title
FROM film f
LEFT JOIN inventory i
ON f.film_id = i.film_id
WHERE inventory_id IS NULL;

--пятое задание
WITH actor_film_counts AS (
SELECT a.actor_id, a.first_name || ' ' || a.last_name AS full_name, count(f.film_id) AS count_title
FROM actor a
INNER JOIN film_actor fa
ON a.actor_id = fa.actor_id
INNER JOIN film f 
ON fa.film_id = f.film_id
LEFT JOIN film_category fc
ON fa.film_id = fc.film_id
LEFT JOIN category c
ON fc.category_id = c.category_id
WHERE c.name = 'Children'
GROUP BY full_name, a.actor_id), ranked AS (
SELECT *, DENSE_RANK () OVER (ORDER BY count_title DESC) AS rnk
FROM actor_film_counts)
SELECT actor_id, full_name, count_title, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY rnk ASC;


-- шестое задание
SELECT c.city AS CityName, SUM(cu.active) AS ActiveCustomers, COUNT(cu.customer_id) - SUM(cu.active) AS InactiveCustomers
FROM city c
INNER JOIN address a
ON c.city_id = a.city_id
INNER JOIN customer cu
ON a.address_id = cu.address_id
GROUP BY c.city
ORDER BY InactiveCustomers DESC;

-- седьмое задание
WITH all_city_rentals AS (
  SELECT
    c.city,
    cat.name AS category,
    SUM(EXTRACT(EPOCH FROM (r.return_date - r.rental_date)))/3600.0 AS hours_total
  FROM category AS cat
  JOIN film_category AS fc ON cat.category_id = fc.category_id
  JOIN inventory     AS i  ON fc.film_id = i.film_id
  JOIN rental        AS r  ON i.inventory_id = r.inventory_id
  JOIN customer      AS cu ON r.customer_id = cu.customer_id
  JOIN address       AS a  ON cu.address_id = a.address_id
  JOIN city          AS c  ON a.city_id = c.city_id
  GROUP BY c.city, cat.name
),
starts_with_a_ranked AS (
  SELECT
    city, category, hours_total,
    RANK() OVER (PARTITION BY city ORDER BY hours_total DESC) AS rnk
  FROM all_city_rentals
  WHERE city ILIKE 'a%'
),
dash_ranked AS (
  SELECT
    city, category, hours_total,
    RANK() OVER (PARTITION BY city ORDER BY hours_total DESC) AS rnk
  FROM all_city_rentals
  WHERE city LIKE '%-%'
)
SELECT
  'starts_with_a' AS bucket,
  city,
  category,
  hours_total
FROM starts_with_a_ranked
WHERE rnk = 1

UNION all

SELECT
  'has_dash' AS bucket,
  city,
  category,
  hours_total
FROM dash_ranked
WHERE rnk = 1
ORDER BY bucket, city, category;
    
