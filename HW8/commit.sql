BEGIN;
INSERT INTO Reservation (ID, guestID, roomID, checkInDate, checkOutDate, status)
VALUES (1017, 6, 109, '2024-09-10', '2024-09-12', 'booked');
UPDATE Guest SET phone = '555-000-1111' WHERE ID = 6;
COMMIT;
SELECT ID, guestID, roomID, status FROM Reservation WHERE ID = 1017;
SELECT fullName, phone FROM Guest WHERE ID = 6;

BEGIN;
INSERT INTO Invoice (ID, reservationID, amount, issueDate)
VALUES (5016, 1010, 220.00, '2024-07-20');
UPDATE Reservation SET status = 'booked' WHERE ID = 1010;
COMMIT;
SELECT ID, reservationID, amount FROM Invoice WHERE ID = 5016;
SELECT ID, status FROM Reservation WHERE ID = 1010;
