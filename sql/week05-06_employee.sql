-- =====================================================================
-- DBMS Lab (MySQL) : Employee Database
-- Weeks 5-6   Database: emp2
-- Student : H R Arya Ayyappa Halambi (1BF25CS095)
-- Run     : mysql -u root -p < week05-06_employee.sql
-- Re-runnable: the database is dropped and recreated at the top.
-- =====================================================================

DROP DATABASE IF EXISTS emp2;

-- ---------------------------------------------------------------
-- Week 5
-- ---------------------------------------------------------------

-- Create database
CREATE DATABASE emp2;
USE emp2;

-- Create table
CREATE TABLE dept (
dept_no VARCHAR(10) PRIMARY KEY,
dept_name VARCHAR(20),
dept_loc VARCHAR(20)
);
CREATE TABLE employee (
emp_no VARCHAR(10) PRIMARY KEY,
emp_name VARCHAR(20),
mgr_no VARCHAR(10),
hiredate DATE,
sal DECIMAL(10,2),
dept_no VARCHAR(10),
FOREIGN KEY (dept_no) REFERENCES dept(dept_no),
FOREIGN KEY (mgr_no) REFERENCES employee(emp_no)
);
CREATE TABLE project (
pno VARCHAR(10) PRIMARY KEY,
ploc VARCHAR(20),
pname VARCHAR(30)
);
CREATE TABLE assigned_to (
emp_no VARCHAR(10),
pno VARCHAR(10),
job_role VARCHAR(30),
PRIMARY KEY (emp_no, pno),
FOREIGN KEY (emp_no) REFERENCES employee(emp_no),
FOREIGN KEY (pno) REFERENCES project(pno)
);
CREATE TABLE incentives (
emp_no VARCHAR(10),
incentive_date DATE,
incentive_amount DECIMAL(10,2),
PRIMARY KEY (emp_no, incentive_date),
FOREIGN KEY (emp_no) REFERENCES employee(emp_no)
);

-- Structure of the table
desc dept;
desc employee;
desc project;
desc assigned_to;
desc incentives;

-- Inserting Values to the table
INSERT INTO dept VALUES
('10', 'ACCOUNTING', 'MUMBAI'),
('20', 'RESEARCH', 'BENGALURU'),
('30', 'SALES', 'DELHI'),
('40', 'OPERATIONS', 'CHENNAI'),
('50', 'MARKETING', 'HYDERABAD'),
('60', 'IT', 'MYSURU');
select * from dept;
INSERT INTO employee VALUES
('101', 'RAHUL', NULL, '2020-01-10', 70000, '10'),
('102', 'AMIT', NULL, '2021-03-15', 65000, '20'),
('103', 'PRIYA', NULL, '2022-05-20', 60000, '30'),
('104', 'ROHAN', NULL, '2023-06-12', 55000, '40'),
('105', 'NEHA', NULL, '2024-02-18', 50000, '50'),
('106', 'KIRAN', NULL, '2020-04-10', 75000, '60');
INSERT INTO employee VALUES
('107', 'ARJUN', '101', '2021-07-10', 35000, '10'),
('108', 'DIVYA', '102', '2022-08-15', 40000, '20'),
('109', 'VIKAS', '103', '2022-09-20', 30000, '30'),
('110', 'ANU', '104', '2023-10-12', 32000, '40'),
('111', 'KARTHIK', '101', '2024-01-18', 25000, '20'),
('112', 'MEENA', '102', '2024-03-10', 28000, '20');
select * from employee;
INSERT INTO project VALUES
('101', 'MUMBAI', 'AI'),
('102', 'DELHI', 'IOT'),
('103', 'BENGALURU', 'BLOCKCHAIN'),
('104', 'CHENNAI', 'DATA SCIENCE'),
('105', 'PUNE', 'AUTONOMOUS SYSTEM'),
('106', 'HYDERABAD', 'CLOUD');
select * from project;
INSERT INTO assigned_to VALUES
('101', '101', 'MANAGER'),
('102', '102', 'MANAGER'),
('103', '103', 'MANAGER'),
('104', '104', 'MANAGER'),
('105', '105', 'MANAGER'),
('106', '106', 'MANAGER'),
('107', '103', 'DEVELOPER'),
('108', '106', 'ANALYST'),
('109', '102', 'TESTER'),
('110', '104', 'DEVELOPER'),
('111', '103', 'PROGRAMMER'),
('112', '106', 'ANALYST');
select * from assigned_to;
INSERT INTO incentives VALUES
('101', '2019-01-10', 5000),
('102', '2019-01-15', 3000),
('103', '2019-01-20', 4000),
('104', '2019-01-12', 2000),
('105', '2019-01-18', 6000),
('107', '2019-01-25', 4500),
('108', '2019-02-15', 3500),
('109', '2019-03-20', 2500);
select * from incentives;

-- Queries

-- Retrieve the employee numbers of all employees who work on projects located in Bengaluru, Hyderabad or Mysuru.
SELECT DISTINCT A.emp_no
FROM assigned_to A JOIN project P ON A.pno = P.pno
WHERE P.ploc IN ('BENGALURU', 'HYDERABAD', 'MYSURU');

-- Get the employee IDs of those employees who did not receive any incentives.
SELECT E.emp_no
FROM employee E LEFT JOIN incentives I ON E.emp_no = I.emp_no
WHERE I.emp_no IS NULL;

-- Find the employee name, number, department, job role, department location and project location of the employees whose project location is the same as their department location.
SELECT E.emp_name, E.emp_no, E.dept_no, A.job_role, D.dept_loc, P.ploc
FROM employee E JOIN dept D ON E.dept_no = D.dept_no
JOIN assigned_to A ON E.emp_no = A.emp_no
JOIN project P ON A.pno = P.pno
WHERE D.dept_loc = P.ploc;

-- ---------------------------------------------------------------
-- Week 6
-- ---------------------------------------------------------------

-- Queries

-- List the names of the managers with the maximum number of employees.
SELECT M.emp_name, COUNT(E.emp_no) AS total_employees
FROM employee E JOIN employee M ON E.mgr_no = M.emp_no
GROUP BY M.emp_no, M.emp_name
HAVING COUNT(E.emp_no) = (SELECT MAX(emp_count)
FROM (SELECT COUNT(*) AS emp_count FROM employee
WHERE mgr_no IS NOT NULL GROUP BY mgr_no) AS T);

-- Display the names of the managers whose salary is more than the average salary of their employees.
SELECT M.emp_name, M.sal
FROM employee M JOIN employee E ON M.emp_no = E.mgr_no
GROUP BY M.emp_no, M.emp_name, M.sal
HAVING M.sal > AVG(E.sal);

-- Find the names of the second top level managers of each department.
SELECT DISTINCT M.emp_name, M.dept_no
FROM employee M JOIN employee E ON M.emp_no = E.mgr_no
WHERE M.mgr_no IS NOT NULL AND M.mgr_no IN (
SELECT emp_no FROM employee WHERE mgr_no IS NULL);

-- Find the details of the employee who got the second maximum incentive in January 2019.
SELECT E.*
FROM employee E JOIN incentives I ON E.emp_no = I.emp_no
WHERE I.incentive_date >= '2019-01-01' AND I.incentive_date < '2019-02-01'
AND I.incentive_amount = (SELECT MAX(incentive_amount)
FROM incentives
WHERE incentive_date >= '2019-01-01' AND incentive_date < '2019-02-01'
AND incentive_amount < (SELECT MAX(incentive_amount)
FROM incentives
WHERE incentive_date >= '2019-01-01' AND incentive_date < '2019-02-01'));

-- Display the employees who are working in the same department as their manager.
SELECT E.emp_name, E.emp_no, E.dept_no, M.emp_name AS manager_name
FROM employee E JOIN employee M ON E.mgr_no = M.emp_no
WHERE E.dept_no = M.dept_no;
