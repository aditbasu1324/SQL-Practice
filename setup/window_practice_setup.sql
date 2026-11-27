-- Window function practice: logins and prices (PostgreSQL)

DROP TABLE IF EXISTS logins, users, prices;

CREATE TABLE users (
    user_id INT PRIMARY KEY,
    name    TEXT
);

CREATE TABLE logins (
    login_id   SERIAL PRIMARY KEY,
    user_id    INT,
    login_time TIMESTAMP
);

CREATE TABLE prices (
    ticker      TEXT,
    price_date  DATE,
    close_price DECIMAL(10, 2)
);

INSERT INTO users VALUES
(1, 'Asha'), (2, 'Ben'), (3, 'Chen'), (4, 'Dina'), (5, 'Eli');

-- Helper: one login per day over a date range, at a time that varies by day
-- Asha: 1-12 Jan, 15-17 Jan, 20 Jan
INSERT INTO logins (user_id, login_time)
SELECT 1, d + INTERVAL '9 hours' + (EXTRACT(DAY FROM d) * INTERVAL '7 minutes')
FROM generate_series(DATE '2024-01-01', DATE '2024-01-12', INTERVAL '1 day') AS d;
INSERT INTO logins (user_id, login_time)
SELECT 1, d + INTERVAL '20 hours'
FROM generate_series(DATE '2024-01-15', DATE '2024-01-17', INTERVAL '1 day') AS d;
INSERT INTO logins (user_id, login_time) VALUES
(1, '2024-01-20 08:15:00'),
(1, '2024-01-03 22:40:00'),   -- second login on 3 Jan
(1, '2024-01-09 23:55:00');   -- second login on 9 Jan

-- Ben: 1-5 Jan, 7-16 Jan, 25 Jan
INSERT INTO logins (user_id, login_time)
SELECT 2, d + INTERVAL '7 hours 30 minutes'
FROM generate_series(DATE '2024-01-01', DATE '2024-01-05', INTERVAL '1 day') AS d;
INSERT INTO logins (user_id, login_time)
SELECT 2, d + INTERVAL '13 hours'
FROM generate_series(DATE '2024-01-07', DATE '2024-01-16', INTERVAL '1 day') AS d;
INSERT INTO logins (user_id, login_time) VALUES
(2, '2024-01-25 12:00:00'),
(2, '2024-01-12 18:20:00');   -- second login on 12 Jan

-- Chen: every other day 2-10 Jan, then 20-28 Jan
INSERT INTO logins (user_id, login_time)
SELECT 3, d + INTERVAL '19 hours'
FROM generate_series(DATE '2024-01-02', DATE '2024-01-10', INTERVAL '2 days') AS d;
INSERT INTO logins (user_id, login_time)
SELECT 3, d + INTERVAL '6 hours 45 minutes'
FROM generate_series(DATE '2024-01-20', DATE '2024-01-28', INTERVAL '1 day') AS d;

-- Dina: 5 Jan, then 1-3 Feb
INSERT INTO logins (user_id, login_time) VALUES
(4, '2024-01-05 10:00:00'),
(4, '2024-02-01 09:00:00'),
(4, '2024-02-02 09:05:00'),
(4, '2024-02-03 23:59:00');

-- Eli: every day in January except 16 Jan
INSERT INTO logins (user_id, login_time)
SELECT 5, d + INTERVAL '11 hours'
FROM generate_series(DATE '2024-01-01', DATE '2024-01-31', INTERVAL '1 day') AS d
WHERE d <> DATE '2024-01-16';

-- Trading days only (no weekends)
INSERT INTO prices VALUES
('AAPL', '2024-01-02', 185.00), ('AAPL', '2024-01-03', 184.20),
('AAPL', '2024-01-04', 181.90), ('AAPL', '2024-01-05', 182.50),
('AAPL', '2024-01-08', 185.60), ('AAPL', '2024-01-09', 186.10),
('AAPL', '2024-01-10', 186.20), ('AAPL', '2024-01-11', 185.90),
('AAPL', '2024-01-12', 186.00), ('AAPL', '2024-01-16', 183.60),
('AAPL', '2024-01-17', 182.70), ('AAPL', '2024-01-18', 188.60),
('AAPL', '2024-01-19', 191.60), ('AAPL', '2024-01-22', 193.90),
('AAPL', '2024-01-23', 195.20), ('AAPL', '2024-01-24', 194.50),
('MSFT', '2024-01-02', 370.90), ('MSFT', '2024-01-03', 370.60),
('MSFT', '2024-01-04', 367.90), ('MSFT', '2024-01-05', 367.80),
('MSFT', '2024-01-08', 374.70), ('MSFT', '2024-01-09', 375.80),
('MSFT', '2024-01-10', 382.80), ('MSFT', '2024-01-11', 384.60),
('MSFT', '2024-01-12', 388.50), ('MSFT', '2024-01-16', 390.30),
('MSFT', '2024-01-17', 389.50), ('MSFT', '2024-01-18', 393.90),
('MSFT', '2024-01-19', 398.70), ('MSFT', '2024-01-22', 396.50),
('MSFT', '2024-01-23', 398.90), ('MSFT', '2024-01-24', 402.60);