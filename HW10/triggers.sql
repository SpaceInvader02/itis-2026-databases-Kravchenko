CREATE TABLE price_log (
    log_id SERIAL PRIMARY KEY,
    roomType VARCHAR(100),
    old_price DECIMAL(10, 2),
    new_price DECIMAL(10, 2),
    changed_at TIMESTAMP DEFAULT now()
);

CREATE TABLE reservation_status_log (
    log_id SERIAL PRIMARY KEY,
    reservationID INT,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_at TIMESTAMP DEFAULT now()
);

CREATE TABLE invoice_log (
    log_id SERIAL PRIMARY KEY,
    invoiceID INT,
    reservationID INT,
    amount DECIMAL(10, 2),
    created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE service_log (
    log_id SERIAL PRIMARY KEY,
    serviceID INT,
    service_name VARCHAR(255),
    action VARCHAR(20),
    changed_at TIMESTAMP DEFAULT now()
);

CREATE TABLE statement_log (
    log_id SERIAL PRIMARY KEY,
    table_name VARCHAR(100),
    operation VARCHAR(20),
    changed_at TIMESTAMP DEFAULT now()
);

CREATE OR REPLACE FUNCTION set_default_reservation_status() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.status IS NULL THEN
        NEW.status := 'booked';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_reservation_default_status BEFORE INSERT ON Reservation
FOR EACH ROW EXECUTE FUNCTION set_default_reservation_status();

INSERT INTO Reservation (ID, guestID, roomID, checkInDate, checkOutDate, status)
VALUES (1020, 4, 109, '2024-10-01', '2024-10-03', NULL);

SELECT ID, status FROM Reservation WHERE ID = 1020;

CREATE OR REPLACE FUNCTION trim_service_name() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    NEW.Name := TRIM(NEW.Name);
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_service_trim_name BEFORE INSERT OR UPDATE ON Service
FOR EACH ROW EXECUTE FUNCTION trim_service_name();

INSERT INTO Service (ID, Name, description)
VALUES (8, '  Late Checkout  ', 'Checkout after 14:00');

SELECT ID, Name FROM Service WHERE ID = 8;

CREATE OR REPLACE FUNCTION log_room_type_price() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.pricePerNight <> NEW.pricePerNight THEN
        INSERT INTO price_log (roomType, old_price, new_price)
        VALUES (OLD.roomType, OLD.pricePerNight, NEW.pricePerNight);
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_roomtype_price_log AFTER UPDATE ON RoomType
FOR EACH ROW EXECUTE FUNCTION log_room_type_price();

UPDATE RoomType SET pricePerNight = 55.00 WHERE roomType = 'Single';

SELECT roomType, old_price, new_price FROM price_log;

CREATE OR REPLACE FUNCTION prevent_used_service_delete() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM ReservationService WHERE serviceID = OLD.ID) THEN
        RAISE EXCEPTION 'Service % is used in reservations', OLD.Name;
    END IF;
    RETURN OLD;
END;
$$;

CREATE TRIGGER trg_prevent_service_delete BEFORE DELETE ON Service
FOR EACH ROW EXECUTE FUNCTION prevent_used_service_delete();

DELETE FROM Service WHERE ID = 1;

CREATE OR REPLACE FUNCTION check_reservation_dates() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.checkOutDate <= NEW.checkInDate THEN
        RAISE EXCEPTION 'checkOutDate must be after checkInDate';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_reservation_dates BEFORE INSERT OR UPDATE ON Reservation
FOR EACH ROW EXECUTE FUNCTION check_reservation_dates();

INSERT INTO Reservation (ID, guestID, roomID, checkInDate, checkOutDate, status)
VALUES (1021, 5, 101, '2024-10-10', '2024-10-08', 'booked');

CREATE OR REPLACE FUNCTION check_guest_email() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.email IS NOT NULL AND POSITION('@' IN NEW.email) = 0 THEN
        RAISE EXCEPTION 'Invalid email: %', NEW.email;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_check_guest_email BEFORE INSERT OR UPDATE ON Guest
FOR EACH ROW EXECUTE FUNCTION check_guest_email();

INSERT INTO Guest (ID, fullName, email, phone)
VALUES (20, 'Bad Email', 'bad-email', '000-000-0000');

CREATE OR REPLACE FUNCTION log_reservation_status() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO reservation_status_log (reservationID, old_status, new_status)
        VALUES (OLD.ID, OLD.status, NEW.status);
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_log_reservation_status AFTER UPDATE ON Reservation
FOR EACH ROW EXECUTE FUNCTION log_reservation_status();

UPDATE Reservation SET status = 'checked_out' WHERE ID = 1012;

SELECT reservationID, old_status, new_status FROM reservation_status_log;

CREATE OR REPLACE FUNCTION log_new_invoice() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO invoice_log (invoiceID, reservationID, amount)
    VALUES (NEW.ID, NEW.reservationID, NEW.amount);
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_log_new_invoice AFTER INSERT ON Invoice
FOR EACH ROW EXECUTE FUNCTION log_new_invoice();

INSERT INTO Invoice (ID, reservationID, amount, issueDate)
VALUES (5016, 1010, 220.00, '2024-07-20');

SELECT invoiceID, reservationID, amount FROM invoice_log;

CREATE OR REPLACE FUNCTION log_service_insert_row() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO service_log (serviceID, service_name, action)
    VALUES (NEW.ID, NEW.Name, 'INSERT');
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_log_service_insert AFTER INSERT ON Service
FOR EACH ROW EXECUTE FUNCTION log_service_insert_row();

INSERT INTO Service (ID, Name, description) VALUES
    (9, 'Baby Bed', 'Extra bed for child'),
    (10, 'Bike Rental', 'City bike for one day');

SELECT serviceID, service_name, action FROM service_log;

CREATE OR REPLACE FUNCTION log_service_delete_row() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO service_log (serviceID, service_name, action)
    VALUES (OLD.ID, OLD.Name, 'DELETE');
    RETURN OLD;
END;
$$;

CREATE TRIGGER trg_log_service_delete AFTER DELETE ON Service
FOR EACH ROW EXECUTE FUNCTION log_service_delete_row();

DELETE FROM Service WHERE ID = 7;

SELECT serviceID, service_name, action FROM service_log;

CREATE OR REPLACE FUNCTION log_service_statement() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO statement_log (table_name, operation) VALUES ('Service', TG_OP);
    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_stmt_service_log AFTER INSERT OR UPDATE OR DELETE ON Service
FOR EACH STATEMENT EXECUTE FUNCTION log_service_statement();

UPDATE Service SET description = description WHERE ID IN (8, 9);

SELECT table_name, operation FROM statement_log;

CREATE OR REPLACE FUNCTION log_reservation_statement() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO statement_log (table_name, operation) VALUES ('Reservation', TG_OP);
    RAISE NOTICE 'Statement % on Reservation finished', TG_OP;
    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_stmt_reservation_log AFTER UPDATE ON Reservation
FOR EACH STATEMENT EXECUTE FUNCTION log_reservation_statement();

UPDATE Reservation SET status = status WHERE ID IN (1001, 1002);

SELECT table_name, operation FROM statement_log;

SELECT trigger_name, event_manipulation, event_object_table, action_timing, action_orientation
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name, event_manipulation;
