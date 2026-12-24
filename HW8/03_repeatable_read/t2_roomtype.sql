BEGIN;
UPDATE RoomType SET pricePerNight = 90 WHERE roomType = 'Double';
COMMIT;
