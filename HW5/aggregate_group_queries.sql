SELECT COUNT(*) AS total_guests
FROM Guest;

SELECT status, COUNT(*) AS reservation_count
FROM Reservation
GROUP BY status;

SELECT SUM(amount) AS total_amount
FROM Invoice;

SELECT rt.roomType, SUM(i.amount) AS total_amount
FROM Invoice i
JOIN Reservation r ON r.ID = i.reservationID
JOIN Room rm ON rm.ID = r.roomID
JOIN RoomType rt ON rt.roomType = rm.roomType
GROUP BY rt.roomType;

SELECT ROUND(AVG(amount), 2) AS average_invoice
FROM Invoice;

SELECT r.status, ROUND(AVG(i.amount), 2) AS avg_amount
FROM Reservation r
JOIN Invoice i ON i.reservationID = r.ID
GROUP BY r.status;

SELECT MIN(amount) AS min_amount
FROM Invoice;

SELECT g.fullName, MIN(r.checkInDate) AS first_check_in
FROM Guest g
JOIN Reservation r ON r.guestID = g.ID
GROUP BY g.ID, g.fullName;

SELECT MAX(amount) AS max_amount
FROM Invoice;

SELECT rm.roomType, MAX(r.checkOutDate) AS last_check_out
FROM Reservation r
JOIN Room rm ON rm.ID = r.roomID
GROUP BY rm.roomType;

SELECT STRING_AGG(Name, ', ' ORDER BY Name) AS all_services
FROM Service;

SELECT r.ID, STRING_AGG(s.Name, ', ' ORDER BY s.Name) AS services
FROM Reservation r
JOIN ReservationService rs ON rs.reservationID = r.ID
JOIN Service s ON s.ID = rs.serviceID
GROUP BY r.ID;

SELECT rm.roomType, COUNT(*) AS reservation_count
FROM Reservation r
JOIN Room rm ON rm.ID = r.roomID
GROUP BY rm.roomType;

SELECT rm.roomType, r.status, COUNT(*) AS reservation_count
FROM Reservation r
JOIN Room rm ON rm.ID = r.roomID
GROUP BY rm.roomType, r.status;

SELECT guestID, COUNT(*) AS reservation_count
FROM Reservation
GROUP BY guestID
HAVING COUNT(*) > 1;

SELECT s.Name, COUNT(*) AS times_used
FROM Service s
JOIN ReservationService rs ON rs.serviceID = s.ID
GROUP BY s.ID, s.Name
HAVING COUNT(*) > 2;

SELECT rm.roomType, r.status, COUNT(*) AS cnt
FROM Reservation r
JOIN Room rm ON rm.ID = r.roomID
GROUP BY GROUPING SETS ((rm.roomType, r.status), (rm.roomType), (r.status), ());

SELECT rm.roomType, r.status, COUNT(*) AS cnt
FROM Reservation r
JOIN Room rm ON rm.ID = r.roomID
GROUP BY GROUPING SETS ((rm.roomType), (r.status));

SELECT rm.roomType, r.status, COUNT(*) AS cnt
FROM Reservation r
JOIN Room rm ON rm.ID = r.roomID
GROUP BY ROLLUP (rm.roomType, r.status);

SELECT guestID, status, COUNT(*) AS cnt
FROM Reservation
GROUP BY ROLLUP (guestID, status);

SELECT rm.roomType, r.status, COUNT(*) AS cnt
FROM Reservation r
JOIN Room rm ON rm.ID = r.roomID
GROUP BY CUBE (rm.roomType, r.status);

SELECT EXTRACT(MONTH FROM checkInDate)::INT AS month, status, COUNT(*) AS cnt
FROM Reservation
GROUP BY CUBE (EXTRACT(MONTH FROM checkInDate), status);

SELECT rm.roomType, COUNT(*) AS reservation_count, SUM(i.amount) AS total_amount
FROM Reservation r
JOIN Room rm ON rm.ID = r.roomID
JOIN Invoice i ON i.reservationID = r.ID
WHERE r.status <> 'cancelled'
GROUP BY rm.roomType
HAVING SUM(i.amount) > 500
ORDER BY total_amount DESC;

SELECT g.fullName, COUNT(*) AS reservation_count, SUM(i.amount) AS total_amount
FROM Guest g
JOIN Reservation r ON r.guestID = g.ID
JOIN Invoice i ON i.reservationID = r.ID
WHERE r.checkInDate BETWEEN '2024-06-01' AND '2024-08-31'
GROUP BY g.ID, g.fullName
HAVING COUNT(*) >= 2
ORDER BY total_amount DESC;
