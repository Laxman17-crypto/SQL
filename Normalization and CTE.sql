##Normalisation & CTE

/*:
1.First Normal Form(1NF)
 a. Identify a table in the Sakila database that violates 1NF. Explain how you would normalize it to achieve 1NF.*/
 -- solution
/*| address_id | address           | phone_numbers         |
   |------------|------------------|------------------------|
   | 1          | 123 Main St       | 555-1234, 555-5678     |
   | 2          | 456 Maple Ave     | 555-9999               |
   Here, the phone_numbers field contains multiple values in a single column → violates 1NF.
   
How to Normalize It to Achieve 1NF
Step 1: Remove multi-valued column from address table
Create a new table called address_phone to store one phone number per row, linked by address_id.*/
create table address (
  address_id INT PRIMARY KEY,
  address TEXT
);

create table address_phone (
  phone_id INT PRIMARY KEY,
  address_id INT,
  phone_number VARCHAR(15),
  FOREIGN KEY (address_id) REFERENCES address(address_id)
);

/*
#Example data in normalized table
address
| address\_id | address       |
| ----------- | ------------- |
| 1           | 123 Main St   |
| 2           | 456 Maple Ave |
address_phone:
| phone\_id | address\_id | phone\_number |
| --------- | ----------- | ------------- |
| 1         | 1           | 555-1234      |
| 2         | 1           | 555-5678      |
| 3         | 2           | 555-9999      |
*/

/*
2.Second normal Form (2NF):
a. Choose a table in Sakila and describe how you would determine whether it is in 2NF. 
If it violates 2NF, explain the steps to normalize it.*/
-- solution
/*A table is in 2NF if:
1.It is already in 1NF.
2.All non-prime attributes are fully functionally dependent on the entire primary key (i.e., no partial dependency on a part of a composite key).*/
create table film_actor (
  actor_id INT,
  film_id INT,
  last_update DATETIME,
  PRIMARY KEY (actor_id, film_id)
);

/*
3.Third normal form
a. Identify a table in Sakila that violates 3NF. Describe the transitive dependencies 
present and outline the steps to normalize the table to 3NF.*/
#Example table 
#staff
CREATE TABLE staff (
    staff_id INT PRIMARY KEY,
    first_name VARCHAR(45),
    last_name VARCHAR(45),
    address_id INT,
    picture BLOB,
    email VARCHAR(50),
    store_id INT,
    active BOOLEAN,
    username VARCHAR(16),
    password VARCHAR(40),
    last_update TIMESTAMP
);
/*Now look at the address_id. If we join the address table, we get:

address_id → address, district, city_id

Then, from city_id → city, country_id

And from country_id → country*/
/*Steps to Normalize the staff Table to 3NF
1. Decompose transitive relationships into separate tables:
  The address, city, and country data should already exist in separate normalized tables (address, city, country).
   The staff table should only store the address_id, and not the city, district, or country.

2.Access related data via joins:
  Whenever city or country details are needed, retrieve them using JOINs instead of embedding them in the staff table.

3.Keep only direct dependencies:
  Ensure that all columns in the staff table depend only on the primary key (staff_id) and not on each other.*/
  
  /*4.normalization Process:
 a. Take a specific table in Sakila and guide through the process of normalizing it from the initial 
    unnormalized form up to at least 2NF.*/
/*Step 1: Unnormalized Form (UNF)
Suppose we have a table like this (UNF is where data contains repeating groups):
| Rental\_ID | Rental\_Date | Customer\_ID | Customer\_Name | Film\_IDs | Film\_Titles          |
| ---------- | ------------ | ------------ | -------------- | --------- | --------------------- |
| 1          | 2025-08-01   | 101          | John Smith     | 12, 15    | "Matrix", "Inception" |
| 2          | 2025-08-02   | 102          | Alice Johnson  | 17        | "Interstellar"        |

Step 2: First Normal Form (1NF)
Rule: Eliminate repeating groups. Each field must contain only atomic (indivisible) values.

Convert the multivalued fields into individual rows:
| Rental\_ID | Rental\_Date | Customer\_ID | Customer\_Name | Film\_ID | Film\_Title  |
| ---------- | ------------ | ------------ | -------------- | -------- | ------------ |
| 1          | 2025-08-01   | 101          | John Smith     | 12       | Matrix       |
| 1          | 2025-08-01   | 101          | John Smith     | 15       | Inception    |
| 2          | 2025-08-02   | 102          | Alice Johnson  | 17       | Interstellar |
Step 3: Second Normal Form (2NF)
Rule: Table must be in 1NF and all non-key attributes must depend on the whole primary key (no partial dependencies).
1. Rental Table (Rental-level info):
| Rental\_ID | Rental\_Date | Customer\_ID |
| ---------- | ------------ | ------------ |
| 1          | 2025-08-01   | 101          |
| 2          | 2025-08-02   | 102          |
2. Customer Table (Customer info):
| Customer\_ID | Customer\_Name |
| ------------ | -------------- |
| 101          | John Smith     |
| 102          | Alice Johnson  |
3. Rental_Film Table (Bridging rentals and films):
| Rental\_ID | Film\_ID |
| ---------- | -------- |
| 1          | 12       |
| 1          | 15       |
| 2          | 17       |
*/
 #Step-by-step SQL to Create Normalized Tables
 CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100)
);
CREATE TABLE Film (
    film_id INT PRIMARY KEY,
    film_title VARCHAR(100)
);
CREATE TABLE Rental (
    rental_id INT PRIMARY KEY,
    rental_date DATE,
    customer_id INT,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);
CREATE TABLE Rental_Film (
    rental_id INT,
    film_id INT,
    PRIMARY KEY (rental_id, film_id),
    FOREIGN KEY (rental_id) REFERENCES Rental(rental_id),
    FOREIGN KEY (film_id) REFERENCES Film(film_id)
);

/*
5.CTE Basics:
a. Write a query using a CTE to retrieve the distinct list of actor names and the number of films they 
have acted in from the actor and film_actor tables.*/
WITH ActorFilmCount AS (
    SELECT
        a.actor_id,
        CONCAT(a.first_name, ' ', a.last_name) AS actor_name,
        COUNT(fa.film_id) AS film_count
    FROM actor a
    JOIN film_actor fa ON a.actor_id = fa.actor_id
    GROUP BY a.actor_id, a.first_name, a.last_name
)

SELECT DISTINCT actor_name, film_count
FROM ActorFilmCount
ORDER BY film_count DESC;

/* 
6.CTE with Joins:
a. Create a CTE that combines information from the film and language tables to display the film title, 
language name, and rental rate.*/
WITH FilmLanguageInfo AS (
    SELECT
        f.film_id,
        f.title AS film_title,
        l.name AS language_name,
        f.rental_rate
    FROM film f
    JOIN language l ON f.language_id = l.language_id
)

SELECT film_title, language_name, rental_rate
FROM FilmLanguageInfo
ORDER BY film_title;
/*
7.CTE WITH Aggregation:
a. Write a query using a CTE to find the total revenue generated by each customer (sum of payments) 
from the customer and payment tables.*/
WITH CustomerRevenue AS (
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        SUM(p.amount) AS total_revenue
    FROM customer c
    JOIN payment p ON c.customer_id = p.customer_id
    GROUP BY c.customer_id, c.first_name, c.last_name
)

SELECT customer_id, customer_name, total_revenue
FROM CustomerRevenue
ORDER BY total_revenue DESC;
/*
8.CTE with Window Functions:
a. Utilize a CTE with a window function to rank films based on their rental duration from the film table.*/
WITH FilmRentalRank AS (
    SELECT
        film_id,
        title,
        rental_duration,
        RANK() OVER (ORDER BY rental_duration DESC) AS rental_rank
    FROM film
)

SELECT *
FROM FilmRentalRank
ORDER BY rental_rank;

/* 
9.CTE and Filtering:
a. Create a CTE to list customers who have made more than two rentals, and then join this CTE with the 
customer table to retrieve additional customer details.*/
WITH FrequentRenters AS (
    SELECT
        customer_id,
        COUNT(rental_id) AS rental_count
    FROM rental
    GROUP BY customer_id
    HAVING COUNT(rental_id) > 2
)

SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    f.rental_count
FROM FrequentRenters f
JOIN customer c ON f.customer_id = c.customer_id
ORDER BY f.rental_count DESC;
/*
10.CTE with Data calculations:
a. Write a query using a CTE to find the total number of rentals made each month, considering the 
rental_date from the rental table.*/
WITH MonthlyRentals AS (
    SELECT
        DATE_FORMAT(rental_date, '%Y-%m') AS rental_month,
        COUNT(*) AS total_rentals
    FROM rental
    GROUP BY DATE_FORMAT(rental_date, '%Y-%m')
)

SELECT rental_month, total_rentals
FROM MonthlyRentals
ORDER BY rental_month;
/*
11.CTE with self-Join:
a. Create a CTE to generate a report showing pairs of actors who have appeared in the same film 
together, using the film_actor table.*/
WITH ActorPairs AS (
    SELECT
        fa1.film_id,
        fa1.actor_id AS actor1_id,
        fa2.actor_id AS actor2_id
    FROM film_actor fa1
    JOIN film_actor fa2
        ON fa1.film_id = fa2.film_id
       AND fa1.actor_id < fa2.actor_id  -- Avoid duplicate and self-pairs
)

SELECT
    ap.film_id,
    CONCAT(a1.first_name, ' ', a1.last_name) AS actor_1,
    CONCAT(a2.first_name, ' ', a2.last_name) AS actor_2
FROM ActorPairs ap
JOIN actor a1 ON ap.actor1_id = a1.actor_id
JOIN actor a2 ON ap.actor2_id = a2.actor_id
ORDER BY ap.film_id, actor_1, actor_2;
/*
CTE with recursive Search:
a. Implement a recursive CTE to find all employees in the staff table who report to a specific manager, considering the reports_to column
*/
WITH RECURSIVE Subordinates AS (
    -- Anchor member: get direct reports of the manager
    SELECT
        staff_id,
        first_name,
        last_name,
        email,
        reports_to
    FROM staff
    WHERE reports_to = 1

    UNION ALL
-- Recursive member: get employees reporting to the people already found
    SELECT
        s.staff_id,
        s.first_name,
        s.last_name,
        s.email,
        s.reports_to
    FROM staff s
    INNER JOIN Subordinates sub ON s.reports_to = sub.staff_id
)
SELECT * FROM Subordinates;