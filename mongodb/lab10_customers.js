// =====================================================================
// DBMS Lab 10 (MongoDB) : NoSQL Customer Database
// Student : H R Arya Ayyappa Halambi (1BF25CS095)
// Run     : mongosh < lab10_customers.js      (statements run exactly as typed in the shell)
// =====================================================================


// Create database
use bankdb
db.dropDatabase()   // start clean so the script can be re-run

// Create collection
db.createCollection("Customers")

// Inserting Values to the collection
db.Customers.insertMany([
  {Cust_id:"C101", Acc_Bal:800, Acc_Type:"Z"},
  {Cust_id:"C101", Acc_Bal:650, Acc_Type:"Z"},
  {Cust_id:"C101", Acc_Bal:3000, Acc_Type:"S"},
  {Cust_id:"C102", Acc_Bal:500, Acc_Type:"Z"},
  {Cust_id:"C102", Acc_Bal:400, Acc_Type:"Z"},
  {Cust_id:"C103", Acc_Bal:1500, Acc_Type:"Z"},
  {Cust_id:"C104", Acc_Bal:2200, Acc_Type:"S"},
  {Cust_id:"C105", Acc_Bal:700, Acc_Type:"Z"},
  {Cust_id:"C105", Acc_Bal:600, Acc_Type:"Z"}])
db.Customers.find()

// Queries

// Write a query to display those records whose total account balance is greater than 1200 of account type 'Z' for each customer_id.
db.Customers.aggregate([
  {$match:{Acc_Type:"Z"}},
  {$group:{_id:"$Cust_id", Total_Bal:{$sum:"$Acc_Bal"}}},
  {$match:{Total_Bal:{$gt:1200}}},
  {$sort:{_id:1}}])

// Determine Minimum and Maximum account balance for each customer_id.
db.Customers.aggregate([
  {$group:{_id:"$Cust_id", Min_Bal:{$min:"$Acc_Bal"}, Max_Bal:{$max:"$Acc_Bal"}}},
  {$sort:{_id:1}}])

// Export the created collection into local file system.
