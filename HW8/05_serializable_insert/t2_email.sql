BEGIN ISOLATION LEVEL SERIALIZABLE;
INSERT INTO Guest (ID, fullName, email, phone)
VALUES (13, 'Test Guest 2', 'test@example.com', '000');
COMMIT;
