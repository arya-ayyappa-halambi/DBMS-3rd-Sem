-- =====================================================================
-- DBMS Lab (MySQL) : Supplier Database
-- Weeks 7-8   Database: stu
-- Student : H R Arya Ayyappa Halambi (1BF25CS095)
-- Run     : mysql -u root -p < week07-08_supplier.sql
-- Re-runnable: the database is dropped and recreated at the top.
-- =====================================================================

DROP DATABASE IF EXISTS stu;

-- ---------------------------------------------------------------
-- Week 7
-- ---------------------------------------------------------------

-- Create database
create database stu;
use stu;

-- Create table
CREATE TABLE SUPPLIERS (
SID INT PRIMARY KEY,
SNAME VARCHAR(30),
CITY VARCHAR(30)
);
CREATE TABLE PARTS (
PID INT PRIMARY KEY,
PNAME VARCHAR(30),
COLOR VARCHAR(20)
);
CREATE TABLE CATALOG (
SID INT,
PID INT,
COST INT,
PRIMARY KEY (SID, PID),
FOREIGN KEY (SID) REFERENCES SUPPLIERS(SID),
FOREIGN KEY (PID) REFERENCES PARTS(PID)
);

-- Structure of the table
desc SUPPLIERS;
desc PARTS;
desc CATALOG;

-- Inserting Values to the table
INSERT INTO SUPPLIERS VALUES (10001, 'Acme Widget', 'Bangalore');
INSERT INTO SUPPLIERS VALUES (10002, 'Johns', 'Kolkata');
INSERT INTO SUPPLIERS VALUES (10003, 'Vimal', 'Mumbai');
INSERT INTO SUPPLIERS VALUES (10004, 'Reliance', 'Delhi');
select * from SUPPLIERS;
INSERT INTO PARTS VALUES (20001, 'Book', 'Red');
INSERT INTO PARTS VALUES (20002, 'Pen', 'Red');
INSERT INTO PARTS VALUES (20003, 'Pencil', 'Green');
INSERT INTO PARTS VALUES (20004, 'Mobile', 'Green');
INSERT INTO PARTS VALUES (20005, 'Charger', 'Black');
select * from PARTS;
INSERT INTO CATALOG VALUES (10001, 20001, 10);
INSERT INTO CATALOG VALUES (10001, 20002, 10);
INSERT INTO CATALOG VALUES (10001, 20003, 30);
INSERT INTO CATALOG VALUES (10001, 20004, 10);
INSERT INTO CATALOG VALUES (10001, 20005, 10);
INSERT INTO CATALOG VALUES (10002, 20001, 10);
INSERT INTO CATALOG VALUES (10002, 20002, 20);
INSERT INTO CATALOG VALUES (10003, 20003, 30);
INSERT INTO CATALOG VALUES (10004, 20003, 40);
select * from CATALOG;

-- Queries

-- Find the pnames of parts for which there is some supplier.
SELECT DISTINCT P.PNAME
FROM PARTS P JOIN CATALOG C ON P.PID = C.PID
ORDER BY P.PNAME;

-- Find the snames of suppliers who supply every part.
SELECT S.SNAME
FROM SUPPLIERS S
WHERE NOT EXISTS (SELECT * FROM PARTS P
WHERE NOT EXISTS (SELECT * FROM CATALOG C
WHERE C.SID = S.SID AND C.PID = P.PID));

-- Find the snames of suppliers who supply every red part.
SELECT S.SNAME
FROM SUPPLIERS S
WHERE NOT EXISTS (SELECT * FROM PARTS P
WHERE P.COLOR = 'Red' AND NOT EXISTS (SELECT * FROM CATALOG C
WHERE C.SID = S.SID AND C.PID = P.PID));

-- Find the pnames of parts supplied by Acme Widget and by no one else.
SELECT P.PNAME
FROM PARTS P JOIN CATALOG C ON P.PID = C.PID
JOIN SUPPLIERS S ON C.SID = S.SID
WHERE S.SNAME = 'Acme Widget'
AND NOT EXISTS (SELECT * FROM CATALOG C2
WHERE C2.PID = P.PID AND C2.SID <> S.SID);

-- Find the sids of suppliers who charge more for some part than the average cost of that part (averaged over all the suppliers who supply that part).
SELECT DISTINCT C1.SID
FROM CATALOG C1
WHERE C1.COST > (SELECT AVG(C2.COST) FROM CATALOG C2 WHERE C2.PID = C1.PID)
ORDER BY C1.SID;

-- For each part, find the sname of the supplier who charges the most for that part.
SELECT C.PID, S.SNAME
FROM CATALOG C JOIN SUPPLIERS S ON C.SID = S.SID
WHERE C.COST = (SELECT MAX(C2.COST) FROM CATALOG C2 WHERE C2.PID = C.PID)
ORDER BY C.PID, S.SNAME;

-- ---------------------------------------------------------------
-- Week 8
-- ---------------------------------------------------------------

-- Queries

-- Find the most expensive part(s) overall, with the supplier who supplies it.
SELECT P.PID, P.PNAME, S.SNAME, C.COST
FROM PARTS P JOIN CATALOG C ON P.PID = C.PID
JOIN SUPPLIERS S ON C.SID = S.SID
WHERE C.COST = (SELECT MAX(COST) FROM CATALOG);

-- Find the suppliers who do not supply any red part.
SELECT S.SID, S.SNAME
FROM SUPPLIERS S
WHERE NOT EXISTS (SELECT * FROM CATALOG C JOIN PARTS P ON C.PID = P.PID
WHERE C.SID = S.SID AND P.COLOR = 'Red');

-- Find the total value of the parts supplied by each supplier.
SELECT S.SID, S.SNAME, IFNULL(SUM(C.COST), 0) AS TOTAL_VALUE
FROM SUPPLIERS S LEFT JOIN CATALOG C ON S.SID = C.SID
GROUP BY S.SID, S.SNAME
ORDER BY S.SID;

-- Find the suppliers who supply at least two different parts costing less than 20.
SELECT S.SID, S.SNAME
FROM SUPPLIERS S JOIN CATALOG C ON S.SID = C.SID
WHERE C.COST < 20
GROUP BY S.SID, S.SNAME
HAVING COUNT(DISTINCT C.PID) >= 2;

-- For each part, list the supplier(s) who charge the least for it.
SELECT P.PID, P.PNAME, S.SNAME, C.COST
FROM PARTS P JOIN CATALOG C ON P.PID = C.PID
JOIN SUPPLIERS S ON C.SID = S.SID
WHERE C.COST = (SELECT MIN(C2.COST) FROM CATALOG C2 WHERE C2.PID = P.PID)
ORDER BY P.PID, S.SNAME;

-- Create a view that shows the most expensive supplier for each part.
CREATE OR REPLACE VIEW EXPENSIVE_SUPPLIER AS
SELECT P.PID, P.PNAME, S.SNAME, C.COST
FROM PARTS P JOIN CATALOG C ON P.PID = C.PID
JOIN SUPPLIERS S ON C.SID = S.SID
WHERE C.COST = (SELECT MAX(C2.COST) FROM CATALOG C2 WHERE C2.PID = P.PID);
SELECT * FROM EXPENSIVE_SUPPLIER;

-- Create a trigger that prevents a catalog entry from having a cost below 1.
DELIMITER //
CREATE TRIGGER CHECK_COST
BEFORE INSERT ON CATALOG
FOR EACH ROW
BEGIN
IF NEW.COST < 1 THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cost cannot be below 1';
END IF;
END //
DELIMITER ;
-- This insert is rejected by the CHECK_COST trigger:  ERROR 1644: Cost cannot be below 1
-- INSERT INTO CATALOG VALUES (10003, 20001, 0);

-- Create a trigger that sets the cost to 1 when no cost is given for a catalog entry.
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
INSERT INTO CATALOG (SID, PID) VALUES (10003, 20002);
SELECT * FROM CATALOG;
