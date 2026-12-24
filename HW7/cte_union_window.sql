WITH guest_stats AS (
    SELECT g.ID, g.fullName, COUNT(r.ID) AS cnt
    FROM Guest g
    LEFT JOIN Reservation r ON r.guestID = g.ID
    GROUP BY g.ID, g.fullName
)
SELECT ID, fullName, cnt
FROM guest_stats
WHERE cnt > 1;

WITH rc AS (
    SELECT guestID, COUNT(*) AS reservation_count
    FROM Reservation
    GROUP BY guestID
),
it AS (
    SELECT r.guestID, SUM(i.amount) AS total_amount
    FROM Invoice i
    JOIN Reservation r ON r.ID = i.reservationID
    GROUP BY r.guestID
)
SELECT g.fullName, rc.reservation_count, it.total_amount
FROM Guest g
JOIN rc ON rc.guestID = g.ID
JOIN it ON it.guestID = g.ID
ORDER BY it.total_amount DESC
LIMIT 5;

WITH summer AS (
    SELECT *
    FROM Reservation
    WHERE checkInDate BETWEEN '2024-06-01' AND '2024-08-31'
)
SELECT status, COUNT(*)
FROM summer
GROUP BY status;

SELECT fullName AS title, 'Guest' AS source
FROM Guest
UNION
SELECT Name, 'Service'
FROM Service
ORDER BY source, title;

SELECT roomType
FROM RoomType
INTERSECT
SELECT roomType
FROM Room
ORDER BY roomType;

SELECT DISTINCT roomType
FROM Room
EXCEPT
SELECT rm.roomType
FROM Room rm
JOIN Reservation r ON r.roomID = rm.ID
WHERE r.status = 'cancelled';

SELECT r.ID, r.guestID,
       COUNT(*) OVER (PARTITION BY r.guestID) AS guest_reservations
FROM Reservation r;

SELECT rm.roomType, r.ID AS reservation_id,
       ROUND(AVG(i.amount) OVER (PARTITION BY rm.roomType), 2) AS avg_amount
FROM Reservation r
JOIN Room rm ON rm.ID = r.roomID
JOIN Invoice i ON i.reservationID = r.ID;

SELECT r.guestID, r.ID AS reservation_id, r.checkInDate, i.amount,
       SUM(i.amount) OVER (
           PARTITION BY r.guestID
           ORDER BY r.checkInDate
       ) AS running_total
FROM Reservation r
JOIN Invoice i ON i.reservationID = r.ID;

SELECT rm.roomType, r.ID AS reservation_id, i.amount,
       RANK() OVER (PARTITION BY rm.roomType ORDER BY i.amount DESC) AS rank_in_type
FROM Invoice i
JOIN Reservation r ON r.ID = i.reservationID
JOIN Room rm ON rm.ID = r.roomID;

SELECT r.guestID, r.ID AS reservation_id, r.checkInDate, i.amount,
       ROUND(AVG(i.amount) OVER (
           PARTITION BY r.guestID
           ORDER BY r.checkInDate
           ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
       ), 2) AS moving_avg
FROM Reservation r
JOIN Invoice i ON i.reservationID = r.ID;

SELECT ID, amount,
       SUM(amount) OVER (
           ORDER BY amount
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total
FROM Invoice;

SELECT ID, amount,
       SUM(amount) OVER (
           ORDER BY amount
           RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total
FROM Invoice;

SELECT ID, amount,
       ROUND(AVG(amount) OVER (
           ORDER BY amount
           RANGE BETWEEN 50 PRECEDING AND 50 FOLLOWING
       ), 2) AS avg_near
FROM Invoice;

SELECT ID,
       ROW_NUMBER() OVER (ORDER BY amount DESC) AS rn
FROM Invoice;

SELECT ID,
       RANK() OVER (ORDER BY amount DESC) AS rank
FROM Invoice;

SELECT ID,
       DENSE_RANK() OVER (ORDER BY amount DESC) AS dense_rank
FROM Invoice;

SELECT r.guestID, r.ID AS reservation_id,
       LAG(i.amount, 1, 0) OVER (
           PARTITION BY r.guestID
           ORDER BY r.checkInDate
       ) AS prev_amount
FROM Reservation r
JOIN Invoice i ON i.reservationID = r.ID;

SELECT guestID, ID AS reservation_id, checkInDate,
       LEAD(checkInDate) OVER (
           PARTITION BY guestID
           ORDER BY checkInDate
       ) AS next_check_in
FROM Reservation;

SELECT rm.roomType, r.ID AS reservation_id, r.checkInDate, i.amount,
       FIRST_VALUE(i.amount) OVER (
           PARTITION BY rm.roomType
           ORDER BY r.checkInDate
       ) AS first_amount
FROM Invoice i
JOIN Reservation r ON r.ID = i.reservationID
JOIN Room rm ON rm.ID = r.roomID;

SELECT rm.roomType, r.ID AS reservation_id, i.amount,
       LAST_VALUE(i.amount) OVER (
           PARTITION BY rm.roomType
           ORDER BY i.amount
           ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING
       ) AS last_amount
FROM Invoice i
JOIN Reservation r ON r.ID = i.reservationID
JOIN Room rm ON rm.ID = r.roomID;
