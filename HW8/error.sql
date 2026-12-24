BEGIN;
INSERT INTO Reservation (ID, guestID, roomID, checkInDate, checkOutDate, status)
VALUES (1019, 8, 109, '2024-09-20', '2024-09-22', 'booked');
UPDATE Guest SET phone = '555-000-3333' WHERE ID = 8;
SELECT 1 / 0;
COMMIT;
SELECT COUNT(*) AS reservation_1019 FROM Reservation WHERE ID = 1019;
SELECT fullName, phone FROM Guest WHERE ID = 8;

BEGIN;
INSERT INTO Service (ID, Name, description) VALUES (8, 'Test Service', 'Test');
UPDATE RoomType SET pricePerNight = pricePerNight + 10 WHERE roomType = 'Single';
SELECT 10 / 0;
COMMIT;
SELECT COUNT(*) AS service_8 FROM Service WHERE ID = 8;
SELECT roomType, pricePerNight FROM RoomType WHERE roomType = 'Single';
