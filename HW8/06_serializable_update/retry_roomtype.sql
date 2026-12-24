BEGIN ISOLATION LEVEL SERIALIZABLE;
UPDATE RoomType SET pricePerNight = 100 WHERE roomType = 'Double';
COMMIT;
SELECT pricePerNight FROM RoomType WHERE roomType = 'Double';
