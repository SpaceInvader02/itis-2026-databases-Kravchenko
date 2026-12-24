BEGIN;
INSERT INTO Reservation (ID, guestID, roomID, checkInDate, checkOutDate, status)
VALUES (1017, 6, 109, '2024-09-10', '2024-09-12', 'booked');
COMMIT;
