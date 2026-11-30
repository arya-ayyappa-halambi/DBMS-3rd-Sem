#!/usr/bin/env bash
# DBMS Lab 11: export to CSV, drop, import back.  Run AFTER lab11_student.js:  bash lab11_student_export_import.sh
# Needs mongosh and the MongoDB Database Tools (mongoexport, mongoimport) on the PATH.
set -e
cd "$(dirname "$0")/data"

mongoexport --db=Student --collection=students --type=csv \
--fields=Rollno,Name,Age,ContactNo,Email-Id --out=students.csv
cat students.csv

# Drop the table.
mongosh --quiet mongodb://127.0.0.1:27017/Student --eval 'db.students.drop()'

# Import a given csv dataset from local file system into mongodb collection.
mongoimport --db=Student --collection=students --type=csv \
--headerline --file=students.csv
mongosh --quiet mongodb://127.0.0.1:27017/Student --eval 'db.students.find()'
