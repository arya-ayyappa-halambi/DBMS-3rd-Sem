-- =====================================================================
-- DBMS Lab (MySQL) : Banking Enterprise Database
-- Weeks 3-4   Database: bank_arya
-- Student : H R Arya Ayyappa Halambi (1BF25CS095)
-- Run     : mysql -u root -p < week03-04_bank.sql
-- Re-runnable: the database is dropped and recreated at the top.
-- =====================================================================

DROP DATABASE IF EXISTS bank_arya;

-- ---------------------------------------------------------------
-- Week 3
-- ---------------------------------------------------------------

-- Create database
create database bank_arya;
use bank_arya;

-- Create table
create table bank_arya.Branch(
branch_name varchar(30),
branch_city varchar(30),
assets decimal(12,2),
PRIMARY KEY(branch_name),
CHECK (assets >= 0)
);
create table bank_arya.BankAccount(
accno int,
branch_name varchar(30),
balance decimal(12,2),
PRIMARY KEY(accno),
FOREIGN KEY(branch_name) REFERENCES Branch(branch_name),
CHECK (balance >= 0)
);
create table bank_arya.BankCustomer(
customer_name varchar(30),
customer_street varchar(30),
customer_city varchar(30),
PRIMARY KEY(customer_name)
);
create table bank_arya.Depositer(
customer_name varchar(30),
accno int,
PRIMARY KEY(customer_name, accno),
FOREIGN KEY(customer_name) REFERENCES BankCustomer(customer_name),
FOREIGN KEY(accno) REFERENCES BankAccount(accno)
);
create table bank_arya.LOAN(
loan_number int,
branch_name varchar(30),
amount decimal(12,2),
PRIMARY KEY(loan_number),
FOREIGN KEY(branch_name) REFERENCES Branch(branch_name),
CHECK (amount >= 0)
);
create table bank_arya.Borrower(
customer_name varchar(30),
loan_number int,
PRIMARY KEY(customer_name, loan_number),
FOREIGN KEY(customer_name) REFERENCES BankCustomer(customer_name),
FOREIGN KEY(loan_number) REFERENCES LOAN(loan_number)
);

-- Structure of the table
desc Branch;
desc BankAccount;
desc BankCustomer;
desc Depositer;
desc LOAN;
desc Borrower;

-- Inserting Values to the table
insert into Branch values("Chamrajpet","Bangalore",5000000);
insert into Branch values("Residency Road","Bangalore",1000000);
insert into Branch values("Shivaji Road","Bombay",2000000);
insert into Branch values("Parliament Road","Delhi",6000000);
insert into Branch values("Jantar Mantar","Delhi",2000000);
select * from Branch;
insert into BankAccount values(1001,"Chamrajpet",20000);
insert into BankAccount values(1002,"Residency Road",15000);
insert into BankAccount values(1003,"Shivaji Road",30000);
insert into BankAccount values(1004,"Parliament Road",45000);
insert into BankAccount values(1005,"Jantar Mantar",25000);
insert into BankAccount values(1006,"Chamrajpet",12000);
insert into BankAccount values(1007,"Shivaji Road",8000);
select * from BankAccount;
insert into BankCustomer values("Ravi","MG Road","Bangalore");
insert into BankCustomer values("Anita","Brigade Road","Bangalore");
insert into BankCustomer values("Suresh","Colaba Causeway","Bombay");
insert into BankCustomer values("Neha","Connaught Place","Delhi");
insert into BankCustomer values("Vikram","Karol Bagh","Delhi");
insert into BankCustomer values("Pooja","Indiranagar","Bangalore");
select * from BankCustomer;
insert into Depositer values("Ravi",1001);
insert into Depositer values("Anita",1002);
insert into Depositer values("Suresh",1003);
insert into Depositer values("Neha",1004);
insert into Depositer values("Neha",1005);
insert into Depositer values("Vikram",1005);
insert into Depositer values("Ravi",1006);
insert into Depositer values("Suresh",1007);
select * from Depositer;
insert into LOAN values(2001,"Chamrajpet",500000);
insert into LOAN values(2002,"Parliament Road",300000);
insert into LOAN values(2003,"Shivaji Road",200000);
insert into LOAN values(2004,"Residency Road",150000);
insert into LOAN values(2005,"Jantar Mantar",400000);
select * from LOAN;
insert into Borrower values("Ravi",2001);
insert into Borrower values("Pooja",2004);
insert into Borrower values("Suresh",2003);
insert into Borrower values("Vikram",2005);
insert into Borrower values("Neha",2002);
select * from Borrower;

-- ---------------------------------------------------------------
-- Week 4
-- ---------------------------------------------------------------

-- Queries

-- Find all the customers who have an account at all the branches located in a specific city (Ex. Delhi).
select d.customer_name
from Depositer d, BankAccount a, Branch b
where d.accno=a.accno and a.branch_name=b.branch_name and b.branch_city='Delhi'
group by d.customer_name
having count(distinct b.branch_name)=(select count(branch_name) from Branch where branch_city='Delhi');

-- Find all customers who have a loan at the bank but do not have an account.
select distinct customer_name
from Borrower
where customer_name not in (select customer_name from Depositer);

-- Find all customers who have both an account and a loan at the Bangalore branch.
select distinct d.customer_name
from Depositer d, BankAccount a, Branch b
where d.accno=a.accno and a.branch_name=b.branch_name and b.branch_city='Bangalore'
and d.customer_name in (select br.customer_name
from Borrower br, LOAN l, Branch b2
where br.loan_number=l.loan_number and l.branch_name=b2.branch_name
and b2.branch_city='Bangalore');

-- Find the names of all branches that have greater assets than all branches located in Bangalore.
select branch_name
from Branch
where assets > all (select assets from Branch where branch_city='Bangalore');

-- Demonstrate how you delete all account tuples at every branch located in a specific city (Ex. Bombay).
set sql_safe_updates=0;
delete from Depositer
where accno in (select accno from BankAccount
where branch_name in (select branch_name from Branch where branch_city='Bombay'));
delete from BankAccount
where branch_name in (select branch_name from Branch where branch_city='Bombay');
select * from BankAccount;
select * from Depositer;

-- Update the Balance of all accounts by 5%.
update BankAccount
set balance=balance*1.05;
select * from BankAccount;
