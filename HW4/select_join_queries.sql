SELECT * FROM Room;

SELECT fullName AS guest_name, phone
FROM Guest;

SELECT ID, checkOutDate - checkInDate AS nights
FROM Reservation;

SELECT roomType, ROUND(pricePerNight * 0.9, 2) AS discounted
FROM RoomType;

SELECT ID,
       ROUND(amount * 0.9, 2) AS discounted,
       CEIL(amount / 3) AS per_night
FROM Invoice;

SELECT roomType,
       ABS(pricePerNight - 100) AS diff,
       POWER(pricePerNight, 2) AS squared
FROM RoomType;

SELECT roomType, pricePerNight
FROM RoomType
WHERE pricePerNight > 100;

SELECT ID, status, checkInDate
FROM Reservation
WHERE status = 'booked' AND checkInDate >= '2024-08-01';

SELECT ID, fullName
FROM Guest
WHERE (ID <= 2 OR ID >= 10) AND email IS NOT NULL;

SELECT ID, roomID, status
FROM Reservation
WHERE NOT status = 'checked_out'
  AND (checkInDate BETWEEN '2024-08-01' AND '2024-08-31' OR roomID = 103);

SELECT ID, guestID, checkInDate
FROM Reservation
WHERE checkInDate BETWEEN '2024-07-01' AND '2024-07-31';

SELECT roomType, pricePerNight
FROM RoomType
WHERE roomType IN ('Single', 'Suite');

SELECT fullName, email
FROM Guest
ORDER BY fullName;

SELECT roomType, pricePerNight
FROM RoomType
ORDER BY pricePerNight DESC, roomType;

SELECT ID, fullName
FROM Guest
WHERE fullName LIKE '%Smith%';

SELECT ID, Name
FROM Service
WHERE Name LIKE 'Airport%';

SELECT DISTINCT status
FROM Reservation;

SELECT DISTINCT roomType
FROM Room;

SELECT ID, fullName
FROM Guest
ORDER BY ID
LIMIT 3;

SELECT ID, fullName
FROM Guest
ORDER BY ID
LIMIT 3 OFFSET 3;

SELECT ID, amount,
       CASE
           WHEN amount >= 500 THEN 'high'
           WHEN amount >= 250 THEN 'medium'
           ELSE 'low'
       END AS amount_level
FROM Invoice;

SELECT ID, checkInDate, checkOutDate,
       CASE
           WHEN checkOutDate - checkInDate >= 5 THEN 'long stay'
           WHEN checkOutDate - checkInDate >= 3 THEN 'medium stay'
           ELSE 'short stay'
       END AS stay_type
FROM Reservation;

SELECT r.ID, g.fullName, r.checkInDate
FROM Reservation r
INNER JOIN Guest g ON g.ID = r.guestID;

SELECT r.ID, rm.ID AS room_id, rt.roomType
FROM Reservation r
INNER JOIN Room rm ON rm.ID = r.roomID
INNER JOIN RoomType rt ON rt.roomType = rm.roomType;

SELECT g.ID, g.fullName, r.ID AS reservation_id
FROM Guest g
LEFT JOIN Reservation r ON r.guestID = g.ID;

SELECT s.ID, s.Name, rs.reservationID
FROM Service s
LEFT JOIN ReservationService rs ON rs.serviceID = s.ID;

SELECT g.ID, g.fullName, r.ID AS reservation_id
FROM Reservation r
RIGHT JOIN Guest g ON g.ID = r.guestID;

SELECT rs.reservationID, s.ID, s.Name
FROM ReservationService rs
RIGHT JOIN Service s ON s.ID = rs.serviceID;

SELECT g.ID AS guest_id, g.fullName, r.ID AS reservation_id
FROM Guest g
FULL OUTER JOIN Reservation r ON r.guestID = g.ID;

SELECT rm.ID AS room_id, r.ID AS reservation_id
FROM Room rm
FULL OUTER JOIN Reservation r ON r.roomID = rm.ID;

SELECT g.ID AS guest_id, rt.roomType
FROM Guest g
CROSS JOIN RoomType rt
WHERE g.ID <= 3;

SELECT r.ID AS reservation_id, s.ID AS service_id
FROM Reservation r
CROSS JOIN Service s
WHERE r.ID IN (1001, 1002) AND s.ID IN (1, 2);

SELECT g.fullName, rm.ID AS room_id, rt.roomType, i.amount
FROM Guest g
JOIN Reservation r ON r.guestID = g.ID
JOIN Room rm ON rm.ID = r.roomID
JOIN RoomType rt ON rt.roomType = rm.roomType
JOIN Invoice i ON i.reservationID = r.ID;

SELECT r.ID, g.fullName, s.Name
FROM Reservation r
JOIN Guest g ON g.ID = r.guestID
JOIN ReservationService rs ON rs.reservationID = r.ID
JOIN Service s ON s.ID = rs.serviceID;
