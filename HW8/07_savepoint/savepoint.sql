BEGIN;
INSERT INTO Service (ID, Name, description) VALUES (8, 'Test Service', 'Test');
SAVEPOINT sp1;
UPDATE RoomType SET pricePerNight = 999 WHERE roomType = 'Suite';
ROLLBACK TO SAVEPOINT sp1;
SELECT pricePerNight FROM RoomType WHERE roomType = 'Suite';
COMMIT;
SELECT COUNT(*) AS service_8 FROM Service WHERE ID = 8;
SELECT pricePerNight FROM RoomType WHERE roomType = 'Suite';
