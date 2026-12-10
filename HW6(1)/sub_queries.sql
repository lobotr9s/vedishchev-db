-- 1.1. Фильмы и средний рейтинг по каталогу
SELECT title, rating, (SELECT ROUND(AVG(rating), 2)
FROM movies) AS catalog_avg
FROM movies
ORDER BY id;

-- 1.2. Сеансы и количество билетов в базе
SELECT id, start_time, (SELECT COUNT(*)
FROM tickets) AS total_tickets
FROM sessions
ORDER BY id;

-- 2.1. Среднее число сеансов на фильм среди фильмов с показами
SELECT ROUND(AVG(session_count), 2) AS avg_sessions
FROM (SELECT movie_id, COUNT(*) AS session_count
FROM sessions
GROUP BY movie_id) AS counts;

-- 2.2. Самая высокая средняя цена среди форматов
SELECT MAX(avg_price) AS highest_format_avg
FROM (SELECT format, AVG(price) AS avg_price
FROM sessions
GROUP BY format) AS prices;

-- 3.1. Сеансы дороже средней цены
SELECT id, price
FROM sessions
WHERE price > (SELECT AVG(price)
FROM sessions)
ORDER BY id;

-- 3.2. Самые длинные фильмы
SELECT title, duration_min
FROM movies
WHERE duration_min = (SELECT MAX(duration_min)
FROM movies)
ORDER BY id;

-- 4.1. Форматы со средней ценой выше средней по всем сеансам
SELECT format, ROUND(AVG(price), 2) AS avg_price
FROM sessions
GROUP BY format
HAVING AVG(price) > (SELECT AVG(price)
FROM sessions)
ORDER BY format;

-- 4.2. Сеансы с числом билетов выше среднего по сеансам с билетами
SELECT session_id, COUNT(*) AS ticket_count
FROM tickets
GROUP BY session_id
HAVING COUNT(*) > (SELECT AVG(n)
FROM (SELECT COUNT(*) AS n
FROM tickets
GROUP BY session_id) AS counts)
ORDER BY session_id;

-- 5.1. Сеансы дороже всех сеансов IMAX
SELECT id, price
FROM sessions
WHERE price > ALL (SELECT price
FROM sessions
WHERE format = 'IMAX' AND price IS NOT NULL)
ORDER BY id;

-- 5.2. Фильмы с рейтингом не ниже всех фильмов из США
SELECT title, rating
FROM movies
WHERE rating >= ALL (SELECT rating
FROM movies
WHERE country = 'США' AND rating IS NOT NULL)
ORDER BY id;

-- 6.1. Фильмы, которые показывают в IMAX
SELECT title
FROM movies
WHERE id IN (SELECT movie_id
FROM sessions
WHERE format = 'IMAX')
ORDER BY id;

-- 6.2. Клиенты с забронированными билетами
SELECT name
FROM customers
WHERE id IN (SELECT customer_id
FROM tickets
WHERE status = 'booked')
ORDER BY id;

-- 7.1. Сеансы дороже хотя бы одного сеанса 2D
SELECT id, price
FROM sessions
WHERE price > ANY (SELECT price
FROM sessions
WHERE format = '2D')
ORDER BY id;

-- 7.2. Фильмы короче хотя бы одного фантастического фильма
SELECT title, duration_min
FROM movies
WHERE duration_min < ANY (SELECT duration_min
FROM movies
WHERE genre_id IN (SELECT id
FROM genres
WHERE name = 'Фантастика'))
ORDER BY id;

-- 8.1. Показать залы, если в базе есть хотя бы один сеанс IMAX
SELECT id, name
FROM halls
WHERE EXISTS (SELECT 1
FROM sessions
WHERE format = 'IMAX')
ORDER BY id;

-- 8.2. Показать клиентов со скидкой, если есть хотя бы одна бронь
SELECT name, discount_percent
FROM customers
WHERE discount_percent > 0 AND EXISTS (SELECT 1
FROM tickets
WHERE status = 'booked')
ORDER BY id;

-- 9.1. Билеты из тех же пар «сеанс, клиент», где есть продажа
SELECT id, session_id, customer_id, status
FROM tickets
WHERE (session_id, customer_id) IN (SELECT session_id, customer_id
FROM tickets
WHERE status = 'sold')
ORDER BY id;

-- 9.2. Сеансы с той же парой «формат, цена», что у сеанса №1
SELECT id, format, price
FROM sessions
WHERE (format, price) = (SELECT format, price
FROM sessions
WHERE id = 1)
ORDER BY id;

-- 10.1. Количество билетов на каждый сеанс
SELECT s.id, (SELECT COUNT(*)
FROM tickets t
WHERE t.session_id = s.id) AS ticket_count
FROM sessions s
ORDER BY s.id;

-- 10.2. Клиенты с хотя бы одним проданным билетом
SELECT c.id, c.name
FROM customers c
WHERE EXISTS (SELECT 1
FROM tickets t
WHERE t.customer_id = c.id AND t.status = 'sold')
ORDER BY c.id;

-- 10.3. Жанры без фильмов
SELECT g.id, g.name
FROM genres g
WHERE NOT EXISTS (SELECT 1
FROM movies m
WHERE m.genre_id = g.id)
ORDER BY g.id;

-- 10.4. Сеансы дороже средней цены своего формата
SELECT s.id, s.format, s.price
FROM sessions s
WHERE s.price > (SELECT AVG(x.price)
FROM sessions x
WHERE x.format = s.format)
ORDER BY s.id;

-- 10.5. Фильмы с максимальным рейтингом в своём жанре
SELECT m.title, m.rating
FROM movies m
WHERE m.rating = (SELECT MAX(x.rating)
FROM movies x
WHERE x.genre_id = m.genre_id)
ORDER BY m.id;


