-- =====================================================================
-- DBMS Lab Exercise 4 (Week 8) : Suppliers - Parts - Catalog
-- Topics  : aggregate queries, view, triggers
-- Database : stu
-- Run     : mysql -u root -p < ex4_week8_suppliers_view_triggers.sql
-- Standalone: includes schema and data; drops and recreates the database.
-- =====================================================================

DROP DATABASE IF EXISTS stu;
CREATE DATABASE stu;
USE stu;

-- ---------- Schema ----------
CREATE TABLE SUPPLIERS (
    SID   INT PRIMARY KEY,
    SNAME VARCHAR(30),
    CITY  VARCHAR(30)
);

CREATE TABLE PARTS (
    PID   INT PRIMARY KEY,
    PNAME VARCHAR(30),
    COLOR VARCHAR(20)
);

CREATE TABLE CATALOG (
    SID  INT,
    PID  INT,
    COST INT,
    PRIMARY KEY (SID, PID),
    FOREIGN KEY (SID) REFERENCES SUPPLIERS(SID),
    FOREIGN KEY (PID) REFERENCES PARTS(PID)
);

-- ---------- Data ----------
INSERT INTO SUPPLIERS VALUES (10001, 'Acme Widget', 'Bangalore');
INSERT INTO SUPPLIERS VALUES (10002, 'Johns',       'Kolkata');
INSERT INTO SUPPLIERS VALUES (10003, 'Vimal',       'Mumbai');
INSERT INTO SUPPLIERS VALUES (10004, 'Reliance',    'Delhi');

INSERT INTO PARTS VALUES (20001, 'Book',    'Red');
INSERT INTO PARTS VALUES (20002, 'Pen',     'Red');
INSERT INTO PARTS VALUES (20003, 'Pencil',  'Green');
INSERT INTO PARTS VALUES (20004, 'Mobile',  'Green');
INSERT INTO PARTS VALUES (20005, 'Charger', 'Black');

INSERT INTO CATALOG VALUES (10001, 20001, 10);
INSERT INTO CATALOG VALUES (10001, 20002, 10);
INSERT INTO CATALOG VALUES (10001, 20003, 30);
INSERT INTO CATALOG VALUES (10001, 20004, 10);
INSERT INTO CATALOG VALUES (10001, 20005, 10);
INSERT INTO CATALOG VALUES (10002, 20001, 10);
INSERT INTO CATALOG VALUES (10002, 20002, 20);
INSERT INTO CATALOG VALUES (10003, 20003, 30);
INSERT INTO CATALOG VALUES (10004, 20003, 40);

-- ---------- Queries ----------

-- Q1. Most expensive part(s) overall, with supplier
SELECT P.PID, P.PNAME, S.SNAME, C.COST
FROM PARTS P
JOIN CATALOG C   ON P.PID = C.PID
JOIN SUPPLIERS S ON C.SID = S.SID
WHERE C.COST = (SELECT MAX(COST) FROM CATALOG);

-- Q2. Suppliers who do not supply any red part
SELECT S.SID, S.SNAME
FROM SUPPLIERS S
WHERE NOT EXISTS (
    SELECT *
    FROM CATALOG C
    JOIN PARTS P ON C.PID = P.PID
    WHERE C.SID = S.SID AND P.COLOR = 'Red'
);

-- Q3. Total value of parts supplied by each supplier
SELECT S.SID, S.SNAME, IFNULL(SUM(C.COST), 0) AS TOTAL_VALUE
FROM SUPPLIERS S
LEFT JOIN CATALOG C ON S.SID = C.SID
GROUP BY S.SID, S.SNAME
ORDER BY S.SID;

-- Q4. Suppliers who supply at least 2 different parts costing less than 20
SELECT S.SID, S.SNAME
FROM SUPPLIERS S
JOIN CATALOG C ON S.SID = C.SID
WHERE C.COST < 20
GROUP BY S.SID, S.SNAME
HAVING COUNT(DISTINCT C.PID) >= 2;

-- Q5. For each part, the supplier(s) who charge the least
SELECT P.PID, P.PNAME, S.SNAME, C.COST
FROM PARTS P
JOIN CATALOG C   ON P.PID = C.PID
JOIN SUPPLIERS S ON C.SID = S.SID
WHERE C.COST = (
    SELECT MIN(C2.COST)
    FROM CATALOG C2
    WHERE C2.PID = P.PID
)
ORDER BY P.PID, S.SNAME;

-- ---------- View ----------

-- Q6. View: most expensive supplier for each part
CREATE OR REPLACE VIEW EXPENSIVE_SUPPLIER AS
SELECT P.PID, P.PNAME, S.SNAME, C.COST
FROM PARTS P
JOIN CATALOG C   ON P.PID = C.PID
JOIN SUPPLIERS S ON C.SID = S.SID
WHERE C.COST = (
    SELECT MAX(C2.COST)
    FROM CATALOG C2
    WHERE C2.PID = P.PID
);

SELECT * FROM EXPENSIVE_SUPPLIER;

-- ---------- Triggers ----------

-- Trigger 1: cost cannot be below 1
DROP TRIGGER IF EXISTS CHECK_COST;
DELIMITER //
CREATE TRIGGER CHECK_COST
BEFORE INSERT ON CATALOG
FOR EACH ROW
BEGIN
    IF NEW.COST < 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cost cannot be below 1';
    END IF;
END //
DELIMITER ;

-- Trigger 2: default cost = 1 when no cost is given
DROP TRIGGER IF EXISTS DEFAULT_COST;
DELIMITER //
CREATE TRIGGER DEFAULT_COST
BEFORE INSERT ON CATALOG
FOR EACH ROW
BEGIN
    IF NEW.COST IS NULL THEN
        SET NEW.COST = 1;
    END IF;
END //
DELIMITER ;

-- Trigger tests (commented out so the script runs cleanly).
-- Un-comment one at a time. SID must be a valid supplier because it is
-- part of the primary key and a foreign key.

-- Should fail with 'Cost cannot be below 1':
-- INSERT INTO CATALOG (SID, PID, COST) VALUES (10003, 20001, 0);

-- Should insert with COST = 1:
-- INSERT INTO CATALOG (SID, PID) VALUES (10003, 20002);
-- SELECT * FROM CATALOG;
-- DELETE FROM CATALOG WHERE SID = 10003 AND PID = 20002;   -- clean up
