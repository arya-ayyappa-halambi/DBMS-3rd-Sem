#!/usr/bin/env bash
# DBMS Lab 12: export to CSV, drop, import back.  Run AFTER lab12_employee.js:  bash lab12_employee_export_import.sh
# Needs mongosh and the MongoDB Database Tools (mongoexport, mongoimport) on the PATH.
set -e
cd "$(dirname "$0")/data"

mongoexport --db=Employee --collection=employees --type=csv \
--fields=EmpId,Name,Dept,Salary,Age,Email-Id --out=employees.csv
cat employees.csv

# Drop the collection.
mongosh --quiet mongodb://127.0.0.1:27017/Employee --eval 'db.employees.drop()'

# Import the CSV file back into a MongoDB collection.
mongoimport --db=Employee --collection=employees --type=csv \
--headerline --file=employees.csv
mongosh --quiet mongodb://127.0.0.1:27017/Employee --eval 'db.employees.find()'
