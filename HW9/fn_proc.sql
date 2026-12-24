CREATE OR REPLACE PROCEDURE add_reservation_service(p_res INT, p_service INT)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO ReservationService (reservationID, serviceID)
    VALUES (p_res, p_service)
    ON CONFLICT (reservationID, serviceID) DO NOTHING;
END;
$$;

CALL add_reservation_service(1002, 1);
SELECT * FROM ReservationService WHERE reservationID = 1002;

CREATE OR REPLACE PROCEDURE change_room_price(p_type VARCHAR, p_price DECIMAL)
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE RoomType SET pricePerNight = p_price WHERE roomType = p_type;
END;
$$;

CALL change_room_price('Family', 120.00);

CREATE OR REPLACE PROCEDURE register_invoice(p_res INT, p_amount DECIMAL)
LANGUAGE plpgsql AS $$
DECLARE
    v_id INT;
BEGIN
    SELECT COALESCE(MAX(ID), 0) + 1 INTO v_id FROM Invoice;
    INSERT INTO Invoice (ID, reservationID, amount, issueDate)
    VALUES (v_id, p_res, p_amount, CURRENT_DATE);
END;
$$;

CALL register_invoice(1010, 220.00);

SELECT routine_name, routine_type
FROM information_schema.routines
WHERE routine_schema = 'public' AND routine_type = 'PROCEDURE'
ORDER BY routine_name;

CREATE OR REPLACE FUNCTION count_nights(p_in DATE, p_out DATE)
RETURNS INT LANGUAGE sql AS $$
    SELECT p_out - p_in;
$$;

SELECT ID, count_nights(checkInDate, checkOutDate) AS nights FROM Reservation;

CREATE OR REPLACE FUNCTION get_room_price(p_room INT)
RETURNS DECIMAL LANGUAGE sql AS $$
    SELECT rt.pricePerNight
    FROM Room rm
    JOIN RoomType rt ON rt.roomType = rm.roomType
    WHERE rm.ID = p_room;
$$;

SELECT get_room_price(103) AS suite_price;

CREATE OR REPLACE FUNCTION get_guest_total(p_guest INT)
RETURNS DECIMAL LANGUAGE sql AS $$
    SELECT COALESCE(SUM(i.amount), 0)
    FROM Reservation r
    JOIN Invoice i ON i.reservationID = r.ID
    WHERE r.guestID = p_guest;
$$;

SELECT get_guest_total(3) AS alice_total;

CREATE OR REPLACE FUNCTION guest_reservation_count(p_guest INT)
RETURNS INT LANGUAGE plpgsql AS $$
DECLARE
    v_count INT;
BEGIN
    SELECT COUNT(*) INTO v_count FROM Reservation WHERE guestID = p_guest;
    RETURN v_count;
END;
$$;

SELECT ID, fullName, guest_reservation_count(ID) AS reservation_count FROM Guest;

CREATE OR REPLACE FUNCTION guest_discount(p_guest INT)
RETURNS INT LANGUAGE plpgsql AS $$
DECLARE
    v_total DECIMAL;
BEGIN
    SELECT COALESCE(SUM(i.amount), 0) INTO v_total
    FROM Reservation r
    JOIN Invoice i ON i.reservationID = r.ID
    WHERE r.guestID = p_guest;
    IF v_total > 1000 THEN
        RETURN 15;
    ELSIF v_total > 500 THEN
        RETURN 10;
    ELSE
        RETURN 5;
    END IF;
END;
$$;

SELECT ID, fullName, guest_discount(ID) AS discount FROM Guest;

CREATE OR REPLACE FUNCTION stay_category(p_nights INT)
RETURNS TEXT LANGUAGE plpgsql AS $$
BEGIN
    RETURN CASE
        WHEN p_nights >= 5 THEN 'long'
        WHEN p_nights >= 3 THEN 'medium'
        ELSE 'short'
    END;
END;
$$;

SELECT ID, checkOutDate - checkInDate AS nights, stay_category(checkOutDate - checkInDate) AS category FROM Reservation;

SELECT routine_name, routine_type, data_type
FROM information_schema.routines
WHERE routine_schema = 'public' AND routine_type = 'FUNCTION'
ORDER BY routine_name;

DO $$
DECLARE
    v_id INT;
BEGIN
    SELECT MAX(ID) INTO v_id FROM Guest;
    INSERT INTO Guest (ID, fullName, email, phone)
    VALUES (v_id + 1, 'DO Guest', 'do_guest@example.com', '000-000-0000');
    RAISE NOTICE 'Guest % added', v_id + 1;
END;
$$;

CREATE OR REPLACE PROCEDURE create_test_services(p_count INT)
LANGUAGE plpgsql AS $$
DECLARE
    v_id INT;
    i INT := 1;
BEGIN
    SELECT COALESCE(MAX(ID), 0) INTO v_id FROM Service;
    WHILE i <= p_count LOOP
        v_id := v_id + 1;
        INSERT INTO Service (ID, Name, description)
        VALUES (v_id, 'Test Service ' || i, 'Created in loop');
        i := i + 1;
    END LOOP;
END;
$$;

CALL create_test_services(2);
SELECT ID, Name FROM Service WHERE Name LIKE 'Test Service%';

CREATE OR REPLACE PROCEDURE add_guest_safe(p_id INT, p_name VARCHAR, p_email VARCHAR)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO Guest (ID, fullName, email, phone)
    VALUES (p_id, p_name, p_email, '000-000-0000');
    RAISE NOTICE 'Guest % added', p_name;
EXCEPTION
    WHEN unique_violation THEN
        RAISE NOTICE 'Guest with id % or email % already exists', p_id, p_email;
END;
$$;

CALL add_guest_safe(21, 'New Guest', 'new_guest@example.com');
CALL add_guest_safe(22, 'Duplicate Email', 'john@example.com');
CALL add_guest_safe(1, 'Duplicate ID', 'dup_id@example.com');

CREATE OR REPLACE PROCEDURE show_room_price(p_type VARCHAR)
LANGUAGE plpgsql AS $$
DECLARE
    v_price DECIMAL;
BEGIN
    SELECT pricePerNight INTO v_price FROM RoomType WHERE roomType = p_type;
    IF v_price IS NULL THEN
        RAISE EXCEPTION 'Room type % not found', p_type;
    END IF;
    RAISE NOTICE 'Price for % is %', p_type, v_price;
END;
$$;

CALL show_room_price('Suite');
