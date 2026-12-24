CREATE TABLE RoomType (
    roomType VARCHAR(100) PRIMARY KEY,
    pricePerNight DECIMAL(10, 2) NOT NULL CHECK (pricePerNight > 0)
);

INSERT INTO RoomType (roomType, pricePerNight)
SELECT roomType, MIN(pricePerNight)
FROM Room
GROUP BY roomType;

ALTER TABLE Room DROP COLUMN pricePerNight;

ALTER TABLE Room ADD CONSTRAINT fk_room_type FOREIGN KEY (roomType) REFERENCES RoomType (roomType);

ALTER TABLE Invoice ADD CONSTRAINT invoice_reservation_unique UNIQUE (reservationID);
