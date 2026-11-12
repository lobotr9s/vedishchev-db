-- 1.1. Фильмы с рейтингом не ниже 8
WITH high_rated_movies AS (
    SELECT title, rating FROM movies WHERE rating >= 8
)
SELECT title, rating FROM high_rated_movies
ORDER BY rating DESC, title;

-- 1.2. Сеансы с двумя или более продажами
WITH sold_by_session AS (
    SELECT session_id, COUNT(*) AS sold_count
    FROM tickets WHERE status = 'sold'
    GROUP BY session_id
)
SELECT session_id, sold_count FROM sold_by_session
WHERE sold_count >= 2
ORDER BY sold_count DESC, session_id;

-- 1.3. Календарь из трёх дней, начиная с первого сеанса
WITH RECURSIVE days AS (
    SELECT MIN(start_time)::date AS day, 1 AS n FROM sessions
    UNION ALL
    SELECT day + 1, n + 1 FROM days WHERE n < 3
)
SELECT day, n FROM days ORDER BY n;

-- 2.1. UNION: клиенты с продажей или бронью
SELECT customer_id FROM tickets WHERE status = 'sold'
UNION
SELECT customer_id FROM tickets WHERE status = 'booked'
ORDER BY customer_id;

-- 2.2. INTERSECT: клиенты с продажей и бронью
SELECT customer_id FROM tickets WHERE status = 'sold'
INTERSECT
SELECT customer_id FROM tickets WHERE status = 'booked'
ORDER BY customer_id;

-- 2.3. EXCEPT: клиенты с продажей, но без брони
SELECT customer_id FROM tickets WHERE status = 'sold'
EXCEPT
SELECT customer_id FROM tickets WHERE status = 'booked'
ORDER BY customer_id;

-- 3.1. Число билетов на сеанс рядом с каждым билетом
SELECT id, session_id, COUNT(*) OVER (PARTITION BY session_id) AS ticket_count
FROM tickets ORDER BY session_id, id;

-- 3.2. Средняя цена сеанса по формату
SELECT id, format, price,
       ROUND(AVG(price) OVER (PARTITION BY format), 2) AS format_avg
FROM sessions ORDER BY format, id;

-- 4.1. Накопительное число сеансов в зале
SELECT id, hall_id, start_time,
       COUNT(*) OVER (PARTITION BY hall_id ORDER BY start_time, id) AS running_count
FROM sessions ORDER BY hall_id, start_time, id;

-- 4.2. Накопительная сумма цен сеансов по формату
SELECT id, format, price,
       SUM(price) OVER (PARTITION BY format ORDER BY start_time, id) AS running_sum
FROM sessions ORDER BY format, start_time, id;

-- 5.1. Накопительная сумма цен в порядке возрастания
SELECT id, price, SUM(price) OVER (
    ORDER BY price, id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS running_sum
FROM sessions ORDER BY price, id;

-- 5.2. Средняя цена текущего и предыдущего сеанса
SELECT id, start_time, price, ROUND(AVG(price) OVER (
    ORDER BY start_time, id ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
), 2) AS moving_avg
FROM sessions ORDER BY start_time, id;

-- 6.1. Сумма цен всех сеансов не дороже текущего
SELECT id, price, SUM(price) OVER (
    ORDER BY price RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS running_sum
FROM sessions ORDER BY price, id;

-- 6.2. Количество сеансов в диапазоне от текущей цены минус 300 до текущей цены
SELECT id, price, COUNT(*) OVER (
    ORDER BY price RANGE BETWEEN 300 PRECEDING AND CURRENT ROW
) AS nearby_count
FROM sessions ORDER BY price, id;

-- 7.1. ROW_NUMBER: место сеанса по цене
SELECT id, price, ROW_NUMBER() OVER (ORDER BY price, id) AS position
FROM sessions ORDER BY price, id;

-- 7.2. RANK: место сеанса по цене
SELECT id, price, RANK() OVER (ORDER BY price) AS position
FROM sessions ORDER BY price, id;

-- 7.3. DENSE_RANK: место сеанса по цене
SELECT id, price, DENSE_RANK() OVER (ORDER BY price) AS position
FROM sessions ORDER BY price, id;

-- 8.1. Цена предыдущего сеанса
SELECT id, start_time, price, LAG(price) OVER (
    ORDER BY start_time, id
) AS other_price
FROM sessions ORDER BY start_time, id;

-- 8.2. Цена следующего сеанса
SELECT id, start_time, price, LEAD(price) OVER (
    ORDER BY start_time, id
) AS other_price
FROM sessions ORDER BY start_time, id;

-- 8.3. Цена первого сеанса
SELECT id, start_time, price, FIRST_VALUE(price) OVER (
    ORDER BY start_time, id
) AS other_price
FROM sessions ORDER BY start_time, id;

-- 8.4. Цена последнего сеанса
SELECT id, start_time, price, LAST_VALUE(price) OVER (
    ORDER BY start_time, id
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
) AS other_price
FROM sessions ORDER BY start_time, id;

