// =====================================================================
// DBMS Lab 9 (MongoDB) : NoSQL Restaurant Database
// Student : H R Arya Ayyappa Halambi (1BF25CS095)
// Run     : mongosh < lab09_restaurant.js      (statements run exactly as typed in the shell)
// =====================================================================


// Create database
use restaurantdb
db.dropDatabase()   // start clean so the script can be re-run

// Create collection
db.createCollection("restaurants")

// Inserting Values to the collection
db.restaurants.insertMany([
  {restaurant_id:"50001001", name:"Spice Route", borough:"Bronx", cuisine:"Indian",
    address:{building:"1007", coord:[-73.856077,40.848447],
      street:"Morris Park Ave", zipcode:"10462"},
    grades:[{date:new Date("2014-03-03"), grade:"A", score:2},
      {date:new Date("2013-09-11"), grade:"A", score:6}]},
  {restaurant_id:"50001002", name:"Bella Napoli", borough:"Manhattan", cuisine:"Italian",
    address:{building:"212", coord:[-73.9857,40.7484],
      street:"W 34th St", zipcode:"10001"},
    grades:[{date:new Date("2014-05-20"), grade:"A", score:8},
      {date:new Date("2013-10-02"), grade:"A", score:7}]},
  {restaurant_id:"50001003", name:"Dragon Wok", borough:"Queens", cuisine:"Chinese",
    address:{building:"88-15", coord:[-73.8603,40.7425],
      street:"Queens Blvd", zipcode:"11373"},
    grades:[{date:new Date("2014-02-11"), grade:"B", score:17},
      {date:new Date("2013-07-30"), grade:"A", score:9}]},
  {restaurant_id:"50001004", name:"Taco Fiesta", borough:"Brooklyn", cuisine:"Mexican",
    address:{building:"455", coord:[-73.9442,40.6782],
      street:"Atlantic Ave", zipcode:"11217"},
    grades:[{date:new Date("2014-01-15"), grade:"A", score:5},
      {date:new Date("2013-06-18"), grade:"A", score:10}]},
  {restaurant_id:"50001005", name:"Urban Bagel", borough:"Manhattan", cuisine:"Bakery",
    address:{building:"47", coord:[-73.9965,40.7306],
      street:"Bleecker St", zipcode:"10012"},
    grades:[{date:new Date("2014-04-08"), grade:"A", score:4},
      {date:new Date("2013-11-25"), grade:"A", score:3}]},
  {restaurant_id:"50001006", name:"Seoul Kitchen", borough:"Queens", cuisine:"Korean",
    address:{building:"150-04", coord:[-73.8281,40.758],
      street:"Northern Blvd", zipcode:"11354"},
    grades:[{date:new Date("2014-03-19"), grade:"A", score:11},
      {date:new Date("2013-08-14"), grade:"A", score:6}]},
  {restaurant_id:"50001007", name:"Harbor Grill", borough:"Brooklyn", cuisine:"Seafood",
    address:{building:"310", coord:[-74.0003,40.6892],
      street:"Court St", zipcode:"11231"},
    grades:[{date:new Date("2014-06-02"), grade:"C", score:28},
      {date:new Date("2013-12-09"), grade:"B", score:14}]},
  {restaurant_id:"50001008", name:"Pizza Corner", borough:"Bronx", cuisine:"Pizza",
    address:{building:"2350", coord:[-73.8883,40.8607],
      street:"Arthur Ave", zipcode:"10458"},
    grades:[{date:new Date("2014-02-27"), grade:"A", score:9},
      {date:new Date("2013-09-04"), grade:"A", score:12}]},
  {restaurant_id:"50001009", name:"Green Leaf Cafe", borough:"Manhattan", cuisine:"Vegetarian",
    address:{building:"19", coord:[-73.9442,40.8002],
      street:"Lenox Ave", zipcode:"10027"},
    grades:[{date:new Date("2014-05-13"), grade:"A", score:2},
      {date:new Date("2013-10-21"), grade:"A", score:6}]},
  {restaurant_id:"50001010", name:"Sushi Zen", borough:"Staten Island", cuisine:"Japanese",
    address:{building:"1100", coord:[-74.1502,40.5795],
      street:"Richmond Ave", zipcode:"10314"},
    grades:[{date:new Date("2014-04-22"), grade:"A", score:7},
      {date:new Date("2013-08-27"), grade:"A", score:5}]}
])
db.restaurants.countDocuments()

// Queries

// Write a MongoDB query to display all the documents in the collection restaurants.
db.restaurants.find()

// Write a MongoDB query to arrange the name of the restaurants in descending along with all the columns.
db.restaurants.find().sort({name:-1})

// Write a MongoDB query to find the restaurant Id, name, town and cuisine for those restaurants which achieved a score which is not more than 10.
db.restaurants.find(
  {"grades.score":{$not:{$gt:10}}},
  {_id:0, restaurant_id:1, name:1, borough:1, cuisine:1})

// Write a MongoDB query to find the average score for each restaurant.
db.restaurants.aggregate([
  {$unwind:"$grades"},
  {$group:{_id:{restaurant_id:"$restaurant_id", name:"$name"},
      avg_score:{$avg:"$grades.score"}}},
  {$sort:{"_id.restaurant_id":1}}])

// Write a MongoDB query to find the name and address of the restaurants that have a zipcode that starts with '10'.
db.restaurants.find(
  {"address.zipcode":/^10/},
  {_id:0, name:1, address:1})
