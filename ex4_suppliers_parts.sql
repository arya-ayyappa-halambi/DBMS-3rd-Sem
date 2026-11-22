-- =====================================================================
-- DBMS Lab Exercise 4 : Suppliers - Parts - Catalog
-- Database : stu
-- Run     : mysql -u root -p < ex4_suppliers_parts.sql
-- Re-runnable: drops and recreates the database.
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

-- Q1. Names of parts for which there is some supplier
SELECT DISTINCT P.PNAME
FROM PARTS P
JOIN CATALOG C ON P.PID = C.PID
ORDER BY P.PNAME;

-- Q2. Names of suppliers who supply every part
SELECT S.SNAME
FROM SUPPLIERS S
WHERE NOT EXISTS (
    SELECT * FROM PARTS P
    WHERE NOT EXISTS (
        SELECT * FROM CATALOG C
        WHERE C.SID = S.SID AND C.PID = P.PID
    )
);

-- Q3. Names of suppliers who supply every red part
SELECT S.SNAME
FROM SUPPLIERS S
WHERE NOT EXISTS (
    SELECT * FROM PARTS P
    WHERE P.COLOR = 'Red'
      AND NOT EXISTS (
        SELECT * FROM CATALOG C
        WHERE C.SID = S.SID AND C.PID = P.PID
    )
);

-- Q4. Names of parts supplied by 'Acme Widget' and by no one else
SELECT P.PNAME
FROM PARTS P
JOIN CATALOG C   ON P.PID = C.PID
JOIN SUPPLIERS S ON C.SID = S.SID
WHERE S.SNAME = 'Acme Widget'
  AND NOT EXISTS (
        SELECT * FROM CATALOG C2
        WHERE C2.PID = P.PID AND C2.SID <> S.SID
  );

-- Q5. SIDs of suppliers who charge more for some part than the average cost of that part
SELECT DISTINCT C1.SID
FROM CATALOG C1
WHERE C1.COST > (
    SELECT AVG(C2.COST)
    FROM CATALOG C2
    WHERE C2.PID = C1.PID
)
ORDER BY C1.SID;

-- Q6. For each part, the supplier(s) who charge the most for it
SELECT C.PID, S.SNAME
FROM CATALOG C
JOIN SUPPLIERS S ON C.SID = S.SID
WHERE C.COST = (
    SELECT MAX(C2.COST)
    FROM CATALOG C2
    WHERE C2.PID = C.PID
)
ORDER BY C.PID, S.SNAME;
