// =====================================================================
// DBMS Lab 12 (MongoDB) : NoSQL Employee Database
// Student : H R Arya Ayyappa Halambi (1BF25CS095)
// Run     : mongosh < lab12_employee.js      (statements run exactly as typed in the shell)
// =====================================================================


// Create database
use Employee
db.dropDatabase()   // start clean so the script can be re-run

// Create collection
db.createCollection("employees")

// Inserting Values to the collection
db.employees.insertMany([
  {EmpId:10, Name:"Rahul", Dept:"IT", Salary:62000,
    Age:28, "Email-Id":"rahul@bmsce.ac.in"},
  {EmpId:11, Name:"ABC", Dept:"HR", Salary:45000,
    Age:31, "Email-Id":"abc@bmsce.ac.in"},
  {EmpId:12, Name:"Priya", Dept:"IT", Salary:48000,
    Age:26, "Email-Id":"priya@bmsce.ac.in"},
  {EmpId:13, Name:"Karan", Dept:"Finance", Salary:55000,
    Age:41, "Email-Id":"karan@bmsce.ac.in"},
  {EmpId:14, Name:"Divya", Dept:"HR", Salary:28000,
    Age:24, "Email-Id":"divya@bmsce.ac.in"},
  {EmpId:15, Name:"Sanjay", Dept:"IT", Salary:75000,
    Age:34, "Email-Id":"sanjay@bmsce.ac.in"},
  {EmpId:16, Name:"Meena", Dept:"Finance", Salary:26000,
    Age:29, "Email-Id":"meena@bmsce.ac.in"},
  {EmpId:17, Name:"Arjun", Dept:"Sales", Salary:38000,
    Age:37, "Email-Id":"arjun@bmsce.ac.in"},
  {EmpId:18, Name:"Nisha", Dept:"HR", Salary:58000,
    Age:33, "Email-Id":"nisha@bmsce.ac.in"}])

// Queries

// Display all the documents.
db.employees.find()

// Display only the Name and Dept of all employees, hiding the _id field.
db.employees.find({}, {_id:0, Name:1, Dept:1})

// Display the employees who work in the "IT" department and have a salary greater than 50000.
db.employees.find({Dept:"IT", Salary:{$gt:50000}})

// Display the employees aged between 25 and 35 who work in either "IT" or "HR" (use $in), sorted by Salary in descending order.
db.employees.find(
  {Age:{$gte:25, $lte:35}, Dept:{$in:["IT","HR"]}}
).sort({Salary:-1})

// Display the top 3 highest paid employees using sort() and limit().
db.employees.find().sort({Salary:-1}).limit(3)

// Update the Email-Id of the employee with EmpId 10.
db.employees.updateOne(
  {EmpId:10},
  {$set:{"Email-Id":"rahul.new@bmsce.ac.in"}})
db.employees.find({EmpId:10})

// Increase the salary of all employees in the "IT" department by 5000.
db.employees.updateMany(
  {Dept:"IT"},
  {$inc:{Salary:5000}})
db.employees.find({Dept:"IT"}, {_id:0, EmpId:1, Name:1, Dept:1, Salary:1})

// Replace the employee name from "ABC" to "FEM" for EmpId 11.
db.employees.updateOne(
  {EmpId:11, Name:"ABC"},
  {$set:{Name:"FEM"}})
db.employees.find({EmpId:11})

// Delete all employees whose salary is below 30000.
db.employees.deleteMany({Salary:{$lt:30000}})
db.employees.find()

// Write an aggregation query to find the number of employees, the average salary and the maximum salary in each department, displaying only the departments whose average salary is greater than 50000.
db.employees.aggregate([
  {$group:{_id:"$Dept", Num_Employees:{$sum:1}, Avg_Salary:{$avg:"$Salary"},
      Max_Salary:{$max:"$Salary"}}},
  {$match:{Avg_Salary:{$gt:50000}}},
  {$sort:{_id:1}}])

// Export the collection to a CSV file in the local file system.
