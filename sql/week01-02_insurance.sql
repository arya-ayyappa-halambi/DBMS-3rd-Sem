-- =====================================================================
-- DBMS Lab (MySQL) : Insurance Database
-- Weeks 1-2   Database: insurance_arya
-- Student : H R Arya Ayyappa Halambi (1BF25CS095)
-- Run     : mysql -u root -p < week01-02_insurance.sql
-- Re-runnable: the database is dropped and recreated at the top.
-- =====================================================================

DROP DATABASE IF EXISTS insurance_arya;

-- ---------------------------------------------------------------
-- Week 1
-- ---------------------------------------------------------------

-- Create database
create database insurance_arya;
use insurance_arya;

-- Create table
create table insurance_arya.person(
driver_id varchar(20),
name varchar(30),
address varchar(50),
PRIMARY KEY(driver_id)
);
create table insurance_arya.car(
reg_num varchar(15),
model varchar(20),
year int,
PRIMARY KEY(reg_num),
CHECK (year BETWEEN 1900 AND 2100)
);
create table insurance_arya.owns(
driver_id varchar(20),
reg_num varchar(15),
PRIMARY KEY(driver_id, reg_num),
FOREIGN KEY(driver_id) REFERENCES person(driver_id),
FOREIGN KEY(reg_num) REFERENCES car(reg_num)
);
create table insurance_arya.accident(
report_num int,
accident_date date,
location varchar(50),
PRIMARY KEY(report_num)
);
create table insurance_arya.participated(
driver_id varchar(20),
reg_num varchar(15),
report_num int,
damage_amount int,
PRIMARY KEY(driver_id,reg_num,report_num),
FOREIGN KEY(driver_id) REFERENCES person(driver_id),
FOREIGN KEY(reg_num) REFERENCES car(reg_num),
FOREIGN KEY(report_num) REFERENCES accident(report_num),
CHECK (damage_amount >= 0)
);

-- Structure of the table
desc person;
desc accident;
desc participated;
desc car;
desc owns;

-- Inserting Values to the table
insert into person values("D01","Arjun Rao","Jayanagar");
insert into person values("D02","Meera Nair","Indiranagar");
insert into person values("D03","Sanjay Kumar","Malleshwaram");
insert into person values("D04","Kavya Shetty","Basavanagudi");
insert into person values("D05","Rohit Verma","Whitefield");
select * from person;
insert into car values("KA01AB1234","Indica",2004);
insert into car values("KA02CD5678","Lancer",2003);
insert into car values("KA03EF9012","Honda",2005);
insert into car values("KA04GH3456","Santro",2006);
insert into car values("KA05JK7890","Esteem",2001);
select * from car;
insert into owns values("D01","KA01AB1234");
insert into owns values("D02","KA02CD5678");
insert into owns values("D03","KA03EF9012");
insert into owns values("D04","KA04GH3456");
insert into owns values("D05","KA05JK7890");
select * from owns;
insert into accident values(11,'2006-03-12',"Mysore Road");
insert into accident values(12,'2008-02-02',"Silk Board Junction");
insert into accident values(13,'2007-07-21',"Bull Temple Road");
insert into accident values(14,'2008-09-17',"Hosur Road");
insert into accident values(15,'2009-01-05',"Kanakapura Road");
select * from accident;
insert into participated values("D01","KA01AB1234",11,12000);
insert into participated values("D02","KA02CD5678",12,50000);
insert into participated values("D03","KA03EF9012",13,32000);
insert into participated values("D04","KA04GH3456",14,4500);
insert into participated values("D05","KA05JK7890",15,7500);
select * from participated;

-- ---------------------------------------------------------------
-- Week 2
-- ---------------------------------------------------------------

-- Queries

-- Display Accident date and location.
select accident_date, location
from accident;

-- Update the damage amount to 25000 for the car with a specific reg_num (example 'KA02CD5678') for which the accident report number was 12.
update participated
set damage_amount=25000
where reg_num='KA02CD5678' and report_num=12;
select * from participated;

-- Display driver id who did accident with damage amount greater than or equal to Rs.25000.
select driver_id
from participated
where damage_amount>=25000;

-- Find the total number of people who owned cars that were involved in accidents in 2008.
select count(distinct o.driver_id) CNT
from owns o, participated p, accident a
where o.reg_num=p.reg_num and p.report_num=a.report_num
and a.accident_date like '2008%';

-- Add a new accident to the database.
insert into accident values(16,'2008-11-03',"Domlur");
select * from accident;
