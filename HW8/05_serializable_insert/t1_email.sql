BEGIN ISOLATION LEVEL SERIALIZABLE;
INSERT INTO Guest (ID, fullName, email, phone)
VALUES (12, 'Test Guest', 'test@example.com', '000');
SELECT pg_sleep(5);
COMMIT;
