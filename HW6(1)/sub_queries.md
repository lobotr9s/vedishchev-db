# HW6 — Подзапросы

PostgreSQL, база кинотеатра по схеме HW2. Выполняй запросы по одному в pgAdmin. Всего 23 запроса.

## 1. SELECT

### 1.1. Фильмы и средний рейтинг по каталогу

```sql
SELECT title, rating, (SELECT ROUND(AVG(rating), 2)
FROM movies) AS catalog_avg
FROM movies
ORDER BY id;
```

Подзапрос возвращает одно значение для столбца результата.

![Результат 1.1](subquery_screenshots/query_01_01.png)

### 1.2. Сеансы и количество билетов в базе

```sql
SELECT id, start_time, (SELECT COUNT(*)
FROM tickets) AS total_tickets
FROM sessions
ORDER BY id;
```

Подзапрос возвращает одно значение для столбца результата.

![Результат 1.2](subquery_screenshots/query_01_02.png)

## 2. FROM

### 2.1. Среднее число сеансов на фильм среди фильмов с показами

```sql
SELECT ROUND(AVG(session_count), 2) AS avg_sessions
FROM (SELECT movie_id, COUNT(*) AS session_count
FROM sessions
GROUP BY movie_id) AS counts;
```

Подзапрос формирует промежуточную таблицу, которой даём имя.

![Результат 2.1](subquery_screenshots/query_02_01.png)

### 2.2. Самая высокая средняя цена среди форматов

```sql
SELECT MAX(avg_price) AS highest_format_avg
FROM (SELECT format, AVG(price) AS avg_price
FROM sessions
GROUP BY format) AS prices;
```

Подзапрос формирует промежуточную таблицу, которой даём имя.

![Результат 2.2](subquery_screenshots/query_02_02.png)

## 3. WHERE

### 3.1. Сеансы дороже средней цены

```sql
SELECT id, price
FROM sessions
WHERE price > (SELECT AVG(price)
FROM sessions)
ORDER BY id;
```

Результат подзапроса используется для отбора строк.

![Результат 3.1](subquery_screenshots/query_03_01.png)

### 3.2. Самые длинные фильмы

```sql
SELECT title, duration_min
FROM movies
WHERE duration_min = (SELECT MAX(duration_min)
FROM movies)
ORDER BY id;
```

Результат подзапроса используется для отбора строк.

![Результат 3.2](subquery_screenshots/query_03_02.png)

## 4. HAVING

### 4.1. Форматы со средней ценой выше средней по всем сеансам

```sql
SELECT format, ROUND(AVG(price), 2) AS avg_price
FROM sessions
GROUP BY format
HAVING AVG(price) > (SELECT AVG(price)
FROM sessions)
ORDER BY format;
```

Результат подзапроса используется для отбора групп.

![Результат 4.1](subquery_screenshots/query_04_01.png)

### 4.2. Сеансы с числом билетов выше среднего по сеансам с билетами

```sql
SELECT session_id, COUNT(*) AS ticket_count
FROM tickets
GROUP BY session_id
HAVING COUNT(*) > (SELECT AVG(n)
FROM (SELECT COUNT(*) AS n
FROM tickets
GROUP BY session_id) AS counts)
ORDER BY session_id;
```

Результат подзапроса используется для отбора групп.

![Результат 4.2](subquery_screenshots/query_04_02.png)

## 5. ALL

### 5.1. Сеансы дороже всех сеансов IMAX

```sql
SELECT id, price
FROM sessions
WHERE price > ALL (SELECT price
FROM sessions
WHERE format = 'IMAX' AND price IS NOT NULL)
ORDER BY id;
```

Сравнение должно выполняться для каждого значения из подзапроса.

![Результат 5.1](subquery_screenshots/query_05_01.png)

### 5.2. Фильмы с рейтингом не ниже всех фильмов из США

```sql
SELECT title, rating
FROM movies
WHERE rating >= ALL (SELECT rating
FROM movies
WHERE country = 'США' AND rating IS NOT NULL)
ORDER BY id;
```

Сравнение должно выполняться для каждого значения из подзапроса.

![Результат 5.2](subquery_screenshots/query_05_02.png)

## 6. IN

### 6.1. Фильмы, которые показывают в IMAX

```sql
SELECT title
FROM movies
WHERE id IN (SELECT movie_id
FROM sessions
WHERE format = 'IMAX')
ORDER BY id;
```

Значение должно входить в список из подзапроса.

![Результат 6.1](subquery_screenshots/query_06_01.png)

### 6.2. Клиенты с забронированными билетами

```sql
SELECT name
FROM customers
WHERE id IN (SELECT customer_id
FROM tickets
WHERE status = 'booked')
ORDER BY id;
```

Значение должно входить в список из подзапроса.

![Результат 6.2](subquery_screenshots/query_06_02.png)

## 7. ANY

### 7.1. Сеансы дороже хотя бы одного сеанса 2D

```sql
SELECT id, price
FROM sessions
WHERE price > ANY (SELECT price
FROM sessions
WHERE format = '2D')
ORDER BY id;
```

Достаточно одного значения, для которого сравнение истинно.

![Результат 7.1](subquery_screenshots/query_07_01.png)

### 7.2. Фильмы короче хотя бы одного фантастического фильма

```sql
SELECT title, duration_min
FROM movies
WHERE duration_min < ANY (SELECT duration_min
FROM movies
WHERE genre_id IN (SELECT id
FROM genres
WHERE name = 'Фантастика'))
ORDER BY id;
```

Достаточно одного значения, для которого сравнение истинно.

![Результат 7.2](subquery_screenshots/query_07_02.png)

## 8. EXISTS

### 8.1. Показать залы, если в базе есть хотя бы один сеанс IMAX

```sql
SELECT id, name
FROM halls
WHERE EXISTS (SELECT 1
FROM sessions
WHERE format = 'IMAX')
ORDER BY id;
```

Достаточно, чтобы подзапрос вернул хотя бы одну строку.

![Результат 8.1](subquery_screenshots/query_08_01.png)

### 8.2. Показать клиентов со скидкой, если есть хотя бы одна бронь

```sql
SELECT name, discount_percent
FROM customers
WHERE discount_percent > 0 AND EXISTS (SELECT 1
FROM tickets
WHERE status = 'booked')
ORDER BY id;
```

Достаточно, чтобы подзапрос вернул хотя бы одну строку.

![Результат 8.2](subquery_screenshots/query_08_02.png)

## 9. Сравнение по нескольким столбцам

### 9.1. Билеты из тех же пар «сеанс, клиент», где есть продажа

```sql
SELECT id, session_id, customer_id, status
FROM tickets
WHERE (session_id, customer_id) IN (SELECT session_id, customer_id
FROM tickets
WHERE status = 'sold')
ORDER BY id;
```

Сравниваются пары значений целиком.

![Результат 9.1](subquery_screenshots/query_09_01.png)

### 9.2. Сеансы с той же парой «формат, цена», что у сеанса №1

```sql
SELECT id, format, price
FROM sessions
WHERE (format, price) = (SELECT format, price
FROM sessions
WHERE id = 1)
ORDER BY id;
```

Сравниваются пары значений целиком.

![Результат 9.2](subquery_screenshots/query_09_02.png)

## 10. Коррелированные подзапросы

### 10.1. Количество билетов на каждый сеанс

```sql
SELECT s.id, (SELECT COUNT(*)
FROM tickets t
WHERE t.session_id = s.id) AS ticket_count
FROM sessions s
ORDER BY s.id;
```

Подзапрос ссылается на текущую строку внешнего запроса.

![Результат 10.1](subquery_screenshots/query_10_01.png)

### 10.2. Клиенты с хотя бы одним проданным билетом

```sql
SELECT c.id, c.name
FROM customers c
WHERE EXISTS (SELECT 1
FROM tickets t
WHERE t.customer_id = c.id AND t.status = 'sold')
ORDER BY c.id;
```

Подзапрос ссылается на текущую строку внешнего запроса.

![Результат 10.2](subquery_screenshots/query_10_02.png)

### 10.3. Жанры без фильмов

```sql
SELECT g.id, g.name
FROM genres g
WHERE NOT EXISTS (SELECT 1
FROM movies m
WHERE m.genre_id = g.id)
ORDER BY g.id;
```

Подзапрос ссылается на текущую строку внешнего запроса.

![Результат 10.3](subquery_screenshots/query_10_03.png)

### 10.4. Сеансы дороже средней цены своего формата

```sql
SELECT s.id, s.format, s.price
FROM sessions s
WHERE s.price > (SELECT AVG(x.price)
FROM sessions x
WHERE x.format = s.format)
ORDER BY s.id;
```

Подзапрос ссылается на текущую строку внешнего запроса.

![Результат 10.4](subquery_screenshots/query_10_04.png)

### 10.5. Фильмы с максимальным рейтингом в своём жанре

```sql
SELECT m.title, m.rating
FROM movies m
WHERE m.rating = (SELECT MAX(x.rating)
FROM movies x
WHERE x.genre_id = m.genre_id)
ORDER BY m.id;
```

Подзапрос ссылается на текущую строку внешнего запроса.

![Результат 10.5](subquery_screenshots/query_10_05.png)



















