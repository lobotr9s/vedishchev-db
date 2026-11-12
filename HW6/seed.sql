INSERT INTO tickets (session_id, customer_id, seat_number, status)
SELECT 1, 1, 18, 'returned'
WHERE NOT EXISTS (
    SELECT 1 FROM tickets WHERE session_id = 1 AND seat_number = 18
);
--это надо поставить после всех скриптов тк там происходит удаление