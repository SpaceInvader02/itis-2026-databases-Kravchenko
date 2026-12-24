CREATE EXTENSION IF NOT EXISTS pg_cron;

SELECT cron.schedule(
    'cleanup-old-cancelled-reservations',
    '0 3 * * 0',
    $$DELETE FROM Reservation WHERE status = 'cancelled' AND checkInDate < CURRENT_DATE - INTERVAL '1 year'$$
);

SELECT cron.schedule(
    'close-finished-reservations',
    '0 1 * * *',
    $$UPDATE Reservation SET status = 'checked_out' WHERE status = 'checked_in' AND checkOutDate < CURRENT_DATE$$
);

SELECT cron.schedule(
    'cleanup-old-price-log',
    '0 4 1 * *',
    $$DELETE FROM price_log WHERE changed_at < CURRENT_DATE - INTERVAL '1 year'$$
);

SELECT jobid, jobname, schedule, command, active
FROM cron.job
ORDER BY jobid;

SELECT jobid, runid, status, start_time, end_time, return_message
FROM cron.job_run_details
ORDER BY start_time DESC
LIMIT 20;
