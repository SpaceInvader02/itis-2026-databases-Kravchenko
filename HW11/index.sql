DROP TABLE IF EXISTS BigReservation;

CREATE TABLE BigReservation (
    id INT,
    fullName VARCHAR(100),
    email VARCHAR(100),
    amount DECIMAL(10, 2),
    checkInDate DATE,
    status VARCHAR(20)
);

INSERT INTO BigReservation (id, fullName, email, amount, checkInDate, status)
SELECT g,
       'Guest ' || g,
       'guest' || g || '@mail.com',
       (g % 10000) + 50,
       DATE '2024-01-01' + (g % 365),
       CASE
           WHEN g % 3 = 0 THEN 'cancelled'
           WHEN g % 3 = 1 THEN 'checked_out'
           ELSE 'booked'
       END
FROM generate_series(1, 300000) AS g;

ANALYZE BigReservation;

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE amount > 9950;

CREATE INDEX idx_big_amount_btree ON BigReservation (amount);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE amount > 9950;

DROP INDEX idx_big_amount_btree;

CREATE INDEX idx_big_amount_hash ON BigReservation USING hash (amount);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE amount > 9950;

DROP INDEX idx_big_amount_hash;

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE email = 'guest777@mail.com';

CREATE INDEX idx_big_email_btree ON BigReservation (email);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE email = 'guest777@mail.com';

DROP INDEX idx_big_email_btree;

CREATE INDEX idx_big_email_hash ON BigReservation USING hash (email);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE email = 'guest777@mail.com';

DROP INDEX idx_big_email_hash;

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE fullName LIKE '%9999%';

CREATE INDEX idx_big_fullname_btree ON BigReservation (fullName varchar_pattern_ops);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE fullName LIKE '%9999%';

DROP INDEX idx_big_fullname_btree;

CREATE INDEX idx_big_fullname_hash ON BigReservation USING hash (fullName);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE fullName LIKE '%9999%';

DROP INDEX idx_big_fullname_hash;

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE fullName LIKE 'Guest 1234%';

CREATE INDEX idx_big_fullname_btree ON BigReservation (fullName varchar_pattern_ops);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE fullName LIKE 'Guest 1234%';

DROP INDEX idx_big_fullname_btree;

CREATE INDEX idx_big_fullname_hash ON BigReservation USING hash (fullName);

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM BigReservation WHERE fullName LIKE 'Guest 1234%';

DROP INDEX idx_big_fullname_hash;
