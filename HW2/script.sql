CREATE TABLE Guest (
    ID INT PRIMARY KEY,
    fullName VARCHAR(255) NOT NULL
);

CREATE TABLE Room (
    ID INT PRIMARY KEY,
    roomType VARCHAR(100) NOT NULL
);

CREATE TABLE Service (
    ID INT PRIMARY KEY,
    Name VARCHAR(255) NOT NULL
);

CREATE TABLE Reservation (
    ID INT PRIMARY KEY,
    guestID INT NOT NULL,
    roomID INT NOT NULL,
    checkInDate DATE NOT NULL,
    FOREIGN KEY (guestID) REFERENCES Guest (ID),
    FOREIGN KEY (roomID) REFERENCES Room (ID)
);

CREATE TABLE Invoice (
    ID INT PRIMARY KEY,
    reservationID INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (reservationID) REFERENCES Reservation (ID)
);

CREATE TABLE ReservationService (
    reservationID INT NOT NULL,
    serviceID INT NOT NULL,
    PRIMARY KEY (reservationID, serviceID),
    FOREIGN KEY (reservationID) REFERENCES Reservation (ID),
    FOREIGN KEY (serviceID) REFERENCES Service (ID)
);

ALTER TABLE Guest ADD COLUMN email VARCHAR(255);

ALTER TABLE Guest ADD COLUMN phone VARCHAR(20);

ALTER TABLE Room ADD COLUMN pricePerNight DECIMAL(10, 2);

ALTER TABLE Invoice ADD COLUMN issueDate DATE;

ALTER TABLE Service ADD COLUMN description TEXT;

INSERT INTO
    Guest (ID, fullName, email, phone)
VALUES (
        1,
        'John Doe',
        'john@example.com',
        '123-456-7890'
    ),
    (
        2,
        'Jane Smith',
        'jane@example.com',
        '098-765-4321'
    ),
    (
        3,
        'Alice Johnson',
        'alice@example.com',
        '555-123-4567'
    ),
    (
        4,
        'Bob Brown',
        'bob@example.com',
        '555-987-6543'
    ),
    (
        5,
        'Charlie White',
        'charlie@example.com',
        '555-555-5555'
    );

INSERT INTO
    Room (ID, roomType, pricePerNight)
VALUES (101, 'Single', 50.00),
    (102, 'Double', 80.00),
    (103, 'Suite', 150.00),
    (104, 'Single', 55.00),
    (105, 'Double', 85.00);

INSERT INTO
    Service (ID, Name, description)
VALUES (
        1,
        'Breakfast',
        'Continental breakfast'
    ),
    (2, 'Spa', 'Full body massage'),
    (
        3,
        'Airport Pickup',
        'Transportation from airport'
    ),
    (
        4,
        'Laundry',
        'Same-day laundry service'
    ),
    (
        5,
        'Room Service',
        '24/7 in-room dining'
    );

INSERT INTO
    Reservation (
        ID,
        guestID,
        roomID,
        checkInDate
    )
VALUES (1001, 1, 101, '2024-06-01'),
    (1002, 2, 102, '2024-06-02'),
    (1003, 3, 103, '2024-06-03'),
    (1004, 4, 104, '2024-06-04'),
    (1005, 5, 105, '2024-06-05');

INSERT INTO
    Invoice (
        ID,
        reservationID,
        amount,
        issueDate
    )
VALUES (
        5001,
        1001,
        50.00,
        '2024-06-01'
    ),
    (
        5002,
        1002,
        80.00,
        '2024-06-02'
    ),
    (
        5003,
        1003,
        150.00,
        '2024-06-03'
    ),
    (
        5004,
        1004,
        55.00,
        '2024-06-04'
    ),
    (
        5005,
        1005,
        85.00,
        '2024-06-05'
    );

INSERT INTO
    ReservationService (reservationID, serviceID)
VALUES (1001, 1),
    (1002, 2),
    (1003, 3),
    (1004, 4),
    (1005, 5);

UPDATE Guest SET fullName = 'Johnathan Doe' WHERE ID = 1;

UPDATE Room SET pricePerNight = 90.00 WHERE ID = 102;

UPDATE Invoice SET amount = 160.00 WHERE ID = 5003;

UPDATE Service SET Name = 'Premium Spa' WHERE ID = 2;

UPDATE Reservation SET checkInDate = '2024-06-10' WHERE ID = 1005;