BEGIN ISOLATION LEVEL SERIALIZABLE;
INSERT INTO Service (ID, Name, description) VALUES (8, 'Test Service', 'Test');
SELECT pg_sleep(5);
COMMIT;
