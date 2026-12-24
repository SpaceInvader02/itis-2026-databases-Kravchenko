SELECT g.ID, g.fullName,
       (SELECT COUNT(*) FROM Reservation r WHERE r.guestID = g.ID) AS reservation_count
FROM Guest g;

SELECT r.ID,
       (SELECT rt.pricePerNight
        FROM Room rm
        JOIN RoomType rt ON rt.roomType = rm.roomType
        WHERE rm.ID = r.roomID) AS price
FROM Reservation r;

SELECT status, COUNT(*)
FROM (SELECT status FROM Reservation WHERE checkInDate >= '2024-07-01') t
GROUP BY status;

SELECT guestID, reservation_count
FROM (SELECT guestID, COUNT(*) AS reservation_count
      FROM Reservation
      GROUP BY guestID) t
WHERE reservation_count > 1;

SELECT ID, amount
FROM Invoice
WHERE amount > (SELECT AVG(amount) FROM Invoice);

SELECT ID, fullName
FROM Guest
WHERE ID NOT IN (SELECT guestID FROM Reservation);

SELECT rm.roomType, SUM(i.amount) AS total_amount
FROM Invoice i
JOIN Reservation r ON r.ID = i.reservationID
JOIN Room rm ON rm.ID = r.roomID
GROUP BY rm.roomType
HAVING SUM(i.amount) > (SELECT AVG(amount) * 2 FROM Invoice);

SELECT guestID, COUNT(*)
FROM Reservation
GROUP BY guestID
HAVING COUNT(*) > (SELECT COUNT(*) FROM Reservation WHERE status = 'cancelled');

SELECT ID, fullName
FROM Guest
WHERE ID <> ALL (SELECT guestID FROM Reservation);

SELECT ID, amount
FROM Invoice
WHERE amount > ALL (
    SELECT i.amount
    FROM Invoice i
    JOIN Reservation r ON r.ID = i.reservationID
    WHERE r.guestID = 2
);

SELECT ID, fullName
FROM Guest
WHERE ID IN (SELECT guestID FROM Reservation WHERE status = 'booked');

SELECT ID, Name
FROM Service
WHERE ID IN (SELECT serviceID FROM ReservationService WHERE reservationID = 1005);

SELECT ID, fullName
FROM Guest
WHERE ID = ANY (SELECT guestID FROM Reservation WHERE status = 'checked_in');

SELECT ID, amount
FROM Invoice
WHERE amount > ANY (
    SELECT i.amount
    FROM Invoice i
    JOIN Reservation r ON r.ID = i.reservationID
    WHERE r.guestID IN (1, 8)
);

SELECT g.ID, g.fullName
FROM Guest g
WHERE EXISTS (
    SELECT 1
    FROM Reservation r
    WHERE r.guestID = g.ID AND r.status = 'cancelled'
);

SELECT s.ID, s.Name
FROM Service s
WHERE NOT EXISTS (
    SELECT 1
    FROM ReservationService rs
    WHERE rs.serviceID = s.ID
);

SELECT ID, roomID, status
FROM Reservation
WHERE (roomID, status) IN (
    SELECT roomID, status
    FROM Reservation
    WHERE guestID = 1
);

SELECT ID, guestID, roomID
FROM Reservation
WHERE (guestID, roomID) IN (
    SELECT guestID, roomID
    FROM Reservation
    WHERE status = 'booked'
);

SELECT g.ID, g.fullName
FROM Guest g
WHERE (SELECT COUNT(*) FROM Reservation r WHERE r.guestID = g.ID) > 1;

SELECT g.ID, g.fullName
FROM Guest g
WHERE EXISTS (
    SELECT 1
    FROM Reservation r
    JOIN Invoice i ON i.reservationID = r.ID
    WHERE r.guestID = g.ID AND i.amount > 500
);

SELECT rt.roomType
FROM RoomType rt
WHERE (
    SELECT COUNT(*)
    FROM Reservation r
    JOIN Room rm ON rm.ID = r.roomID
    WHERE rm.roomType = rt.roomType
) > 5;

SELECT r.ID,
       (SELECT COUNT(*) FROM ReservationService rs WHERE rs.reservationID = r.ID) AS service_count
FROM Reservation r;

SELECT g.ID, g.fullName
FROM Guest g
WHERE NOT EXISTS (
    SELECT 1
    FROM Reservation r
    WHERE r.guestID = g.ID AND r.status = 'cancelled'
);
