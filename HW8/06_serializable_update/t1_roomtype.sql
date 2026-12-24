BEGIN ISOLATION LEVEL SERIALIZABLE;
SELECT pricePerNight FROM RoomType WHERE roomType = 'Double';
SELECT pg_sleep(5);
UPDATE RoomType SET pricePerNight = 100 WHERE roomType = 'Double';
COMMIT;
