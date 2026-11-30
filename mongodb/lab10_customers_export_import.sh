#!/usr/bin/env bash
# DBMS Lab 10: export to CSV, drop, import back.  Run AFTER lab10_customers.js:  bash lab10_customers_export_import.sh
# Needs mongosh and the MongoDB Database Tools (mongoexport, mongoimport) on the PATH.
set -e
cd "$(dirname "$0")/data"

mongoexport --db=bankdb --collection=Customers --type=csv \
--fields=Cust_id,Acc_Bal,Acc_Type --out=customers.csv
cat customers.csv

# Drop the table.
mongosh --quiet mongodb://127.0.0.1:27017/bankdb --eval 'db.Customers.drop()'

# Import a given csv dataset from local file system into mongodb collection.
mongoimport --db=bankdb --collection=Customers --type=csv \
--headerline --file=customers.csv
mongosh --quiet mongodb://127.0.0.1:27017/bankdb --eval 'db.Customers.find()'
