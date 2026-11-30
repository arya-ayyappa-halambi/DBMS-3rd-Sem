# DBMS Lab Record (2026-2027, Semester 3)

**Student:** H R Arya Ayyappa Halambi  **USN:** 1BF25CS095
**Course:** Database Management Systems (23CS3PCDBM)
**Faculty in-charge:** Antara Roy Choudhury, Assistant Professor, Department of Computer Science and Engineering, B. M. S. College of Engineering

## What is in this repository

| Folder | Contents |
|---|---|
| `record/` | The complete lab record (Weeks 1-12) as `.docx` and `.pdf` |
| `sql/` | MySQL scripts for Weeks 1-8 (Insurance, Bank, Employee, Supplier) |
| `mongodb/` | MongoDB scripts for Labs 9-12 (Restaurant, Customers, Student, Employee) and the CSV files they export |
| `diagrams/` | ER and schema diagrams for the four SQL databases |

## Weeks and files

| Week | Topic | File |
|---|---|---|
| 1-2 | Insurance database (design, queries) | `sql/week01-02_insurance.sql` |
| 3-4 | Banking enterprise database | `sql/week03-04_bank.sql` |
| 5-6 | Employee database | `sql/week05-06_employee.sql` |
| 7-8 | Supplier database (view, triggers) | `sql/week07-08_supplier.sql` |
| 9 | NoSQL Restaurant database | `mongodb/lab09_restaurant.js` |
| 10 | NoSQL Customer database | `mongodb/lab10_customers.js`, `mongodb/lab10_customers_export_import.sh` |
| 11 | NoSQL Student database | `mongodb/lab11_student.js`, `mongodb/lab11_student_export_import.sh` |
| 12 | NoSQL Employee database | `mongodb/lab12_employee.js`, `mongodb/lab12_employee_export_import.sh` |

## How to run

**MySQL** (each script drops and recreates its database, so it can be re-run):

```
mysql -u root -p < sql/week01-02_insurance.sql
```

or open the file in MySQL Workbench and run it.

**MongoDB** (needs `mongosh`; the export/import scripts also need the MongoDB Database Tools):

```
mongosh < mongodb/lab12_employee.js
bash mongodb/lab12_employee_export_import.sh
```

The `.js` file creates the database, inserts the documents and runs the queries. The `.sh` file then exports the
collection to CSV (`mongodb/data/`), drops it and imports the CSV back.

## Notes

- The Banking database includes a `Borrower` table (customer, loan) because the specification has no link between customers and loans, which two of the Week 4 queries need.
- The screenshots in the record were produced by running these same scripts (MariaDB for SQL, MongoDB 7.0 with `mongosh` for NoSQL).
