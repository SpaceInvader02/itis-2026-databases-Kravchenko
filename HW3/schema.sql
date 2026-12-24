DROP TABLE IF EXISTS ReservationService CASCADE;
DROP TABLE IF EXISTS Invoice CASCADE;
DROP TABLE IF EXISTS Reservation CASCADE;
DROP TABLE IF EXISTS Service CASCADE;
DROP TABLE IF EXISTS Room CASCADE;
DROP TABLE IF EXISTS RoomType CASCADE;
DROP TABLE IF EXISTS Guest CASCADE;

CREATE TABLE Guest (
    ID INT PRIMARY KEY,
    fullName VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(20)
);

CREATE TABLE RoomType (
    roomType VARCHAR(100) PRIMARY KEY,
    pricePerNight DECIMAL(10, 2) NOT NULL CHECK (pricePerNight > 0)
);

CREATE TABLE Room (
    ID INT PRIMARY KEY,
    roomType VARCHAR(100) NOT NULL,
    FOREIGN KEY (roomType) REFERENCES RoomType (roomType)
);

CREATE TABLE Service (
    ID INT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL,
    description TEXT
);

CREATE TABLE Reservation (
    ID INT PRIMARY KEY,
    guestID INT NOT NULL,
    roomID INT NOT NULL,
    checkInDate DATE NOT NULL,
    checkOutDate DATE NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('booked', 'checked_in', 'checked_out', 'cancelled')),
    FOREIGN KEY (guestID) REFERENCES Guest (ID),
    FOREIGN KEY (roomID) REFERENCES Room (ID),
    CHECK (checkOutDate > checkInDate)
);

CREATE TABLE Invoice (
    ID INT PRIMARY KEY,
    reservationID INT NOT NULL UNIQUE,
    amount DECIMAL(10, 2) NOT NULL CHECK (amount >= 0),
    issueDate DATE NOT NULL,
    FOREIGN KEY (reservationID) REFERENCES Reservation (ID)
);

CREATE TABLE ReservationService (
    reservationID INT NOT NULL,
    serviceID INT NOT NULL,
    PRIMARY KEY (reservationID, serviceID),
    FOREIGN KEY (reservationID) REFERENCES Reservation (ID),
    FOREIGN KEY (serviceID) REFERENCES Service (ID)
);

INSERT INTO Guest (ID, fullName, email, phone) VALUES
    (1, 'John Doe', 'john@example.com', '123-456-7890'),
    (2, 'Jane Smith', 'jane@example.com', '098-765-4321'),
    (3, 'Alice Johnson', 'alice@example.com', '555-123-4567'),
    (4, 'Bob Brown', 'bob@example.com', '555-987-6543'),
    (5, 'Charlie White', 'charlie@example.com', '555-555-5555'),
    (6, 'Ivan Ivanov', 'ivan@example.com', '555-111-2233'),
    (7, 'Anna Petrova', 'anna@example.com', '555-222-3344'),
    (8, 'Dmitry Smirnov', 'dmitry@example.com', '555-333-4455'),
    (9, 'Olga Kuznetsova', 'olga@example.com', '555-444-5566'),
    (10, 'Sergey Popov', 'sergey@example.com', '555-666-7788'),
    (11, 'Elena Orlova', 'elena@example.com', '555-777-8899');

INSERT INTO RoomType (roomType, pricePerNight) VALUES
    ('Single', 50.00),
    ('Double', 80.00),
    ('Suite', 150.00),
    ('Family', 110.00);

INSERT INTO Room (ID, roomType) VALUES
    (101, 'Single'),
    (102, 'Double'),
    (103, 'Suite'),
    (104, 'Single'),
    (105, 'Double'),
    (106, 'Family'),
    (107, 'Suite'),
    (108, 'Double'),
    (109, 'Family');

INSERT INTO Service (ID, Name, description) VALUES
    (1, 'Breakfast', 'Continental breakfast'),
    (2, 'Spa', 'Full body massage'),
    (3, 'Airport Pickup', 'Transportation from airport'),
    (4, 'Laundry', 'Same-day laundry service'),
    (5, 'Room Service', '24/7 in-room dining'),
    (6, 'Parking', 'Underground parking'),
    (7, 'Mini Bar', 'Snacks and drinks');

INSERT INTO Reservation (ID, guestID, roomID, checkInDate, checkOutDate, status) VALUES
    (1001, 1, 101, '2024-06-01', '2024-06-04', 'checked_out'),
    (1002, 2, 102, '2024-06-02', '2024-06-06', 'checked_out'),
    (1003, 3, 103, '2024-06-03', '2024-06-05', 'checked_out'),
    (1004, 4, 104, '2024-06-04', '2024-06-07', 'checked_out'),
    (1005, 5, 105, '2024-06-10', '2024-06-15', 'checked_out'),
    (1006, 1, 102, '2024-06-20', '2024-06-23', 'checked_out'),
    (1007, 6, 101, '2024-07-01', '2024-07-03', 'checked_out'),
    (1008, 7, 103, '2024-07-05', '2024-07-10', 'checked_out'),
    (1009, 8, 106, '2024-07-12', '2024-07-18', 'checked_out'),
    (1010, 2, 105, '2024-07-20', '2024-07-22', 'cancelled'),
    (1011, 9, 107, '2024-08-01', '2024-08-05', 'checked_in'),
    (1012, 10, 102, '2024-08-03', '2024-08-07', 'booked'),
    (1013, 3, 108, '2024-08-10', '2024-08-12', 'booked'),
    (1014, 5, 101, '2024-08-14', '2024-08-16', 'checked_out'),
    (1015, 6, 106, '2024-08-20', '2024-08-25', 'checked_out'),
    (1016, 10, 103, '2024-09-01', '2024-09-04', 'booked');

INSERT INTO Invoice (ID, reservationID, amount, issueDate) VALUES
    (5001, 1001, 150.00, '2024-06-01'),
    (5002, 1002, 320.00, '2024-06-02'),
    (5003, 1003, 300.00, '2024-06-03'),
    (5004, 1004, 150.00, '2024-06-04'),
    (5005, 1005, 400.00, '2024-06-10'),
    (5006, 1006, 240.00, '2024-06-20'),
    (5007, 1007, 100.00, '2024-07-01'),
    (5008, 1008, 750.00, '2024-07-05'),
    (5009, 1009, 660.00, '2024-07-12'),
    (5010, 1011, 600.00, '2024-08-01'),
    (5011, 1012, 320.00, '2024-08-03'),
    (5012, 1013, 160.00, '2024-08-10'),
    (5013, 1014, 100.00, '2024-08-14'),
    (5014, 1015, 550.00, '2024-08-20'),
    (5015, 1016, 450.00, '2024-09-01');

INSERT INTO ReservationService (reservationID, serviceID) VALUES
    (1001, 1), (1001, 3),
    (1002, 2),
    (1003, 1),
    (1004, 4),
    (1005, 1), (1005, 2), (1005, 5),
    (1006, 5),
    (1007, 1),
    (1008, 2), (1008, 6),
    (1009, 1), (1009, 5),
    (1011, 2), (1011, 3),
    (1012, 6),
    (1013, 1),
    (1014, 3),
    (1015, 1), (1015, 4), (1015, 5),
    (1016, 2);
