// =====================================================================
// DBMS Lab 11 (MongoDB) : NoSQL Student Database
// Student : H R Arya Ayyappa Halambi (1BF25CS095)
// Run     : mongosh < lab11_student.js      (statements run exactly as typed in the shell)
// =====================================================================


// Create database
use Student
db.dropDatabase()   // start clean so the script can be re-run

// Create collection
db.createCollection("students")

// Inserting Values to the collection
db.students.insertMany([
  {Rollno:10, Name:"Ananya", Age:19,
    ContactNo:"+91-9845012345", "Email-Id":"ananya@bmsce.ac.in"},
  {Rollno:11, Name:"ABC", Age:20,
    ContactNo:"+91-9845012346", "Email-Id":"abc@bmsce.ac.in"},
  {Rollno:12, Name:"Rohit", Age:19,
    ContactNo:"+91-9845012347", "Email-Id":"rohit@bmsce.ac.in"},
  {Rollno:13, Name:"Sneha", Age:21,
    ContactNo:"+91-9845012348", "Email-Id":"sneha@bmsce.ac.in"},
  {Rollno:14, Name:"Vikram", Age:20,
    ContactNo:"+91-9845012349", "Email-Id":"vikram@bmsce.ac.in"},
  {Rollno:15, Name:"Kavya", Age:19,
    ContactNo:"+91-9845012350", "Email-Id":"kavya@bmsce.ac.in"}])
db.students.find()

// Queries

// Write query to update Email-Id of a student with rollno 10.
db.students.updateOne(
  {Rollno:10},
  {$set:{"Email-Id":"ananya.k@bmsce.ac.in"}})
db.students.find({Rollno:10})

// Replace the student name from "ABC" to "FEM" of rollno 11.
db.students.updateOne(
  {Rollno:11, Name:"ABC"},
  {$set:{Name:"FEM"}})
db.students.find({Rollno:11})

// Export the created table into local file system.
