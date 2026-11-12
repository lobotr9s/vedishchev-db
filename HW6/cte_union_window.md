# HW6 — CTE, операции над результатами и оконные функции

База кинотеатра PostgreSQL, схема после HW2. В отчёте 21 запрос. К каждому запросу приложен скриншот из pgAdmin. Файл `seed.sql` добавляет тестовый возвращённый билет; на скриншотах использованы исходные данные, на которых все запросы уже возвращают строки.

## 1. CTE

### 1.1. Фильмы с рейтингом не ниже 8

```sql
WITH high_rated_movies AS (
    SELECT title, rating FROM movies WHERE rating >= 8
)
SELECT title, rating FROM high_rated_movies
ORDER BY rating DESC, title;
```

**Пояснение:** WITH даёт имя промежуточной выборке.

![Результат 1.1](screenshots/query_01_01.png)

### 1.2. Сеансы с двумя или более продажами

```sql
WITH sold_by_session AS (
    SELECT session_id, COUNT(*) AS sold_count
    FROM tickets WHERE status = 'sold'
    GROUP BY session_id
)
SELECT session_id, sold_count FROM sold_by_session
WHERE sold_count >= 2
ORDER BY sold_count DESC, session_id;
```

**Пояснение:** Сначала считаем продажи, потом фильтруем результат.

![Результат 1.2](screenshots/query_01_02.png)

### 1.3. Календарь из трёх дней, начиная с первого сеанса

```sql
WITH RECURSIVE days AS (
    SELECT MIN(start_time)::date AS day, 1 AS n FROM sessions
    UNION ALL
    SELECT day + 1, n + 1 FROM days WHERE n < 3
)
SELECT day, n FROM days ORDER BY n;
```

**Пояснение:** Начальная строка берёт дату первого сеанса; рекурсия добавляет два дня.

![Результат 1.3](screenshots/query_01_03.png)

## 2. Операции над результатами

### 2.1. UNION: клиенты с продажей или бронью

```sql
SELECT customer_id FROM tickets WHERE status = 'sold'
UNION
SELECT customer_id FROM tickets WHERE status = 'booked'
ORDER BY customer_id;
```

**Пояснение:** Объединяем списки без повторов.

![Результат 2.1](screenshots/query_02_01.png)

### 2.2. INTERSECT: клиенты с продажей и бронью

```sql
SELECT customer_id FROM tickets WHERE status = 'sold'
INTERSECT
SELECT customer_id FROM tickets WHERE status = 'booked'
ORDER BY customer_id;
```

**Пояснение:** Остаются клиенты, присутствующие в обоих списках.

![Результат 2.2](screenshots/query_02_02.png)

### 2.3. EXCEPT: клиенты с продажей, но без брони

```sql
SELECT customer_id FROM tickets WHERE status = 'sold'
EXCEPT
SELECT customer_id FROM tickets WHERE status = 'booked'
ORDER BY customer_id;
```

**Пояснение:** Из первого списка вычитаем второй.

![Результат 2.3](screenshots/query_02_03.png)

## 3. PARTITION BY

### 3.1. Число билетов на сеанс рядом с каждым билетом

```sql
SELECT id, session_id, COUNT(*) OVER (PARTITION BY session_id) AS ticket_count
FROM tickets ORDER BY session_id, id;
```

**Пояснение:** Каждая строка остаётся, подсчёт идёт по сеансу.

![Результат 3.1](screenshots/query_03_01.png)

### 3.2. Средняя цена сеанса по формату

```sql
SELECT id, format, price,
       ROUND(AVG(price) OVER (PARTITION BY format), 2) AS format_avg
FROM sessions ORDER BY format, id;
```

**Пояснение:** Средняя цена формата повторяется у всех сеансов этого формата.

![Результат 3.2](screenshots/query_03_02.png)

## 4. PARTITION BY и ORDER BY

### 4.1. Накопительное число сеансов в зале

```sql
SELECT id, hall_id, start_time,
       COUNT(*) OVER (PARTITION BY hall_id ORDER BY start_time, id) AS running_count
FROM sessions ORDER BY hall_id, start_time, id;
```

**Пояснение:** Счётчик растёт по времени отдельно в каждом зале.

![Результат 4.1](screenshots/query_04_01.png)

### 4.2. Накопительная сумма цен сеансов по формату

```sql
SELECT id, format, price,
       SUM(price) OVER (PARTITION BY format ORDER BY start_time, id) AS running_sum
FROM sessions ORDER BY format, start_time, id;
```

**Пояснение:** Сумма цен растёт по времени и начинается заново для каждого формата.

![Результат 4.2](screenshots/query_04_02.png)

## 5. ROWS

### 5.1. Накопительная сумма цен в порядке возрастания

```sql
SELECT id, price, SUM(price) OVER (
    ORDER BY price, id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS running_sum
FROM sessions ORDER BY price, id;
```

**Пояснение:** Каждый сеанс прибавляется отдельно; id задаёт порядок при равных ценах.

![Результат 5.1](screenshots/query_05_01.png)

### 5.2. Средняя цена текущего и предыдущего сеанса

```sql
SELECT id, start_time, price, ROUND(AVG(price) OVER (
    ORDER BY start_time, id ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
), 2) AS moving_avg
FROM sessions ORDER BY start_time, id;
```

**Пояснение:** Окно берёт текущую строку и одну предыдущую, если она есть.

![Результат 5.2](screenshots/query_05_02.png)

## 6. RANGE

### 6.1. Сумма цен всех сеансов не дороже текущего

```sql
SELECT id, price, SUM(price) OVER (
    ORDER BY price RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS running_sum
FROM sessions ORDER BY price, id;
```

**Пояснение:** Сеансы с одинаковой ценой попадают в окно вместе.

![Результат 6.1](screenshots/query_06_01.png)

### 6.2. Количество сеансов в диапазоне от текущей цены минус 300 до текущей цены

```sql
SELECT id, price, COUNT(*) OVER (
    ORDER BY price RANGE BETWEEN 300 PRECEDING AND CURRENT ROW
) AS nearby_count
FROM sessions ORDER BY price, id;
```

**Пояснение:** 300 означает разницу в цене, а не число строк.

![Результат 6.2](screenshots/query_06_02.png)

## 7. Ранжирование

### 7.1. ROW_NUMBER: место сеанса по цене

```sql
SELECT id, price, ROW_NUMBER() OVER (ORDER BY price, id) AS position
FROM sessions ORDER BY price, id;
```

**Пояснение:** Нумеруем строки подряд.

![Результат 7.1](screenshots/query_07_01.png)

### 7.2. RANK: место сеанса по цене

```sql
SELECT id, price, RANK() OVER (ORDER BY price) AS position
FROM sessions ORDER BY price, id;
```

**Пояснение:** Равные цены получают одно место, после ничьей есть пропуск.

![Результат 7.2](screenshots/query_07_02.png)

### 7.3. DENSE_RANK: место сеанса по цене

```sql
SELECT id, price, DENSE_RANK() OVER (ORDER BY price) AS position
FROM sessions ORDER BY price, id;
```

**Пояснение:** Равные цены получают одно место, пропусков нет.

![Результат 7.3](screenshots/query_07_03.png)

## 8. Функции смещения

### 8.1. Цена предыдущего сеанса

```sql
SELECT id, start_time, price, LAG(price) OVER (
    ORDER BY start_time, id
) AS other_price
FROM sessions ORDER BY start_time, id;
```

**Пояснение:** У первой строки нет предыдущей, поэтому там NULL.

![Результат 8.1](screenshots/query_08_01.png)

### 8.2. Цена следующего сеанса

```sql
SELECT id, start_time, price, LEAD(price) OVER (
    ORDER BY start_time, id
) AS other_price
FROM sessions ORDER BY start_time, id;
```

**Пояснение:** У последней строки нет следующей, поэтому там NULL.

![Результат 8.2](screenshots/query_08_02.png)

### 8.3. Цена первого сеанса

```sql
SELECT id, start_time, price, FIRST_VALUE(price) OVER (
    ORDER BY start_time, id
) AS other_price
FROM sessions ORDER BY start_time, id;
```

**Пояснение:** В каждой строке показываем цену первого сеанса в порядке времени.

![Результат 8.3](screenshots/query_08_03.png)

### 8.4. Цена последнего сеанса

```sql
SELECT id, start_time, price, LAST_VALUE(price) OVER (
    ORDER BY start_time, id
    ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
) AS other_price
FROM sessions ORDER BY start_time, id;
```

**Пояснение:** Явно включаем все строки, чтобы получить цену последнего сеанса.

![Результат 8.4](screenshots/query_08_04.png)












