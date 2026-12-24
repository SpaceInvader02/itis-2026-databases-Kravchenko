BEGIN;
INSERT INTO Reservation (ID, guestID, roomID, checkInDate, checkOutDate, status)
VALUES (1018, 7, 109, '2024-09-15', '2024-09-17', 'booked');
UPDATE Guest SET phone = '555-000-2222' WHERE ID = 7;
ROLLBACK;
SELECT COUNT(*) AS reservation_1018 FROM Reservation WHERE ID = 1018;
SELECT fullName, phone FROM Guest WHERE ID = 7;

BEGIN;
INSERT INTO Invoice (ID, reservationID, amount, issueDate)
VALUES (5017, 1010, 220.00, '2024-07-20');
UPDATE Reservation SET status = 'booked' WHERE ID = 1010;
ROLLBACK;
SELECT COUNT(*) AS invoice_5017 FROM Invoice WHERE ID = 5017;
SELECT ID, status FROM Reservation WHERE ID = 1010;
