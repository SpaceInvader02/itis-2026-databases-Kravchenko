BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT pricePerNight FROM RoomType WHERE roomType = 'Double';
SELECT pg_sleep(5);
SELECT pricePerNight FROM RoomType WHERE roomType = 'Double';
COMMIT;
