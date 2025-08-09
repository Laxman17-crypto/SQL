/*
1. Create a table called employees with the following structure:
emp_id (integer, should not be NULL and should be a primary key)
emp_name (text, should not be NULL)
age (integer, should have a check constraint to ensure the age is at least 18)
email (text, should be unique for each employee)
salary (decimal, with a default value of 30,000)
*/
-- Solution
CREATE TABLE employees (
    emp_id INT NOT NULL PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    age INT CHECK (age >= 18),
    email VARCHAR(100) UNIQUE,
    salary DECIMAL(10,2) DEFAULT 30000.00
);
  select * from employees;
  
  /*2. Explain the purpose of constraints and how they help maintain data integrity in a database. Provide
examples of common types of constraints.

Constraints are rules applied to columns in a database table to control the type of data
that can be inserted, updated, or deleted. Their main purpose is to ensure data accuracy,
consistency, and integrity.

Why Constraints Are Important:
1. Prevent invalid data entry (e.g., negative age or empty names).
2. Ensure relationships between tables remain valid (e.g., foreign key references).
3. Avoid duplicate records (e.g., duplicate email addresses).
4. Maintain business logic at the database level.

Common Types of Constraints:

1. PRIMARY KEY: Uniquely identifies each row in a table.
   Example: emp_id INT PRIMARY KEY
2. NOT NULL: Ensures a column cannot have NULL values.
   Example: emp_name VARCHAR(100) NOT NULL
3. UNIQUE: Ensures all values in a column are different.
   Example: email VARCHAR(100) UNIQUE
4. CHECK: Ensures values meet a specific condition.
   Example: age INT CHECK (age >= 18)
5. DEFAULT: Sets a default value if none is provided.
   Example: salary DECIMAL(10,2) DEFAULT 30000.00
6. FOREIGN KEY: Ensures value exists in another table (used for relationships).
   Example: FOREIGN KEY (dept_id) REFERENCES departments(dept_id)

Example Table with Constraints:

CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    age INT CHECK (age >= 18),
    email VARCHAR(100) UNIQUE,
    salary DECIMAL(10,2) DEFAULT 30000.00);
*/

/*
3. Why would you apply the NOT NULL constraint to a column?
Can a primary key contain NULL values? Justify your answer.

The NOT NULL constraint is applied to a column to ensure that it must always contain a value.
It prevents the insertion of NULL (i.e., missing or unknown) data into that column.
This is useful when a column is critical to the record, such as an employee name, email, or ID,
and must always have a valid value.

For example:
emp_name VARCHAR(100) NOT NULL

Can a primary key contain NULL values?
No, a primary key cannot contain NULL values.

Justification:
A primary key is used to uniquely identify each row in a table.
NULL represents an unknown or undefined value, which cannot be used for unique identification.
If NULLs were allowed in a primary key, it would violate the rule that each record must be uniquely identifiable.

In MySQL, when you declare a column as PRIMARY KEY, it automatically becomes NOT NULL and UNIQUE.

Example:
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,         -- Cannot be NULL
    emp_name VARCHAR(100) NOT NULL  -- Must always have a name
);
*/
-------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
/*
4. Explain the steps and SQL commands used to add or remove constraints on an existing table.
Provide an example for both adding and removing a constraint.

In MySQL, to modify constraints on an existing table, you use the ALTER TABLE command.

To ADD a constraint:
Syntax:
ALTER TABLE table_name
ADD CONSTRAINT constraint_name constraint_type (column_name);

Example 1: Add a UNIQUE constraint on the 'email' column in the 'employees' table:
*/

ALTER TABLE employees
ADD CONSTRAINT unique_email UNIQUE (email);

/*
Example 2: Add a CHECK constraint to ensure 'age' is at least 18:
*/

ALTER TABLE employees
ADD CONSTRAINT chk_age CHECK (age >= 18);

-- Note: CHECK constraints are supported in MySQL 8.0 and above.

/*

To DROP (remove) a constraint:
MySQL does not store constraint names for CHECK constraints by default unless explicitly named.
But for UNIQUE and FOREIGN KEY constraints, you must know the constraint name.
Syntax for dropping a constraint:
ALTER TABLE table_name DROP CONSTRAINT constraint_name; 
ALTER TABLE table_name DROP INDEX constraint_name;       
ALTER TABLE table_name DROP FOREIGN KEY constraint_name;  

Example 3: Drop the UNIQUE constraint on 'email':
*/

ALTER TABLE employees
DROP INDEX unique_email;

/*
Example 4: Drop the CHECK constraint on 'age' (if named 'chk_age'):
*/

ALTER TABLE employees
DROP CONSTRAINT chk_age;

/*
Note: You can find constraint names using:
SHOW CREATE TABLE employees;

This helps identify existing constraints before modifying or dropping them.
*/
----------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------

/*
5. Explain the consequences of attempting to insert, update, or delete data 
in a way that violates constraints.

Constraints are rules enforced on columns to maintain data integrity. 
When you try to insert, update, or delete data in a way that violates a constraint, 
MySQL will throw an error and **prevent the operation**.

✅ Common consequences include:
- INSERT fails if you provide NULL for a NOT NULL column.
- INSERT or UPDATE fails if a UNIQUE constraint is violated.
- DELETE fails if the row is referenced by a FOREIGN KEY in another table.
- UPDATE fails if the new value breaks a CHECK constraint.


Example 1: Violating a NOT NULL constraint
Assume the table:
*/
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    age INT CHECK (age >= 18),
    email VARCHAR(100) UNIQUE,
    salary DECIMAL(10,2) DEFAULT 30000.00
);
/*
Now try inserting a row without a value for 'emp_name' which is NOT NULL:
*/
-- This will fail!
INSERT INTO employees (emp_id, age, email, salary)
VALUES (1, 25, 'test@example.com', 40000.00);
/*Error Message (example):
ERROR 1048 (23000): Column 'emp_name' cannot be null
*/


-- ✅ Example 2: Violating a UNIQUE constraint
-- Insert first record
INSERT INTO employees (emp_id, emp_name, age, email)
VALUES (2, 'Alice', 30, 'alice@example.com');

-- Try inserting a second record with same email
-- This will fail due to UNIQUE constraint on 'email'
INSERT INTO employees (emp_id, emp_name, age, email)
VALUES (3, 'Bob', 28, 'alice@example.com');
/* Error Message:
ERROR 1062 (23000): Duplicate entry 'alice@example.com' for key 'employees.email'
*/


-- ✅ Example 3: Violating a CHECK constraint
-- Try inserting a row with age less than 18
INSERT INTO employees (emp_id, emp_name, age, email)
VALUES (4, 'Charlie', 16, 'charlie@example.com');
/*Error Message (MySQL 8.0+):
ERROR 3819 (HY000): Check constraint 'employees_chk_1' is violated.*/
--------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------

/*6. You created a products table without constraints as follows:

CREATE TABLE products (

    product_id INT,

    product_name VARCHAR(50),

    price DECIMAL(10, 2));  
Now, you realise that?
: The product_id should be a primary keyQ
: The price should have a default value of 50.00*/
-- solution 
CREATE TABLE products (

    product_id INT,

    product_name VARCHAR(50),

    price DECIMAL(10, 2))
    
    -- 1. Add PRIMARY KEY constraint to product_id
ALTER TABLE products
ADD CONSTRAINT pk_product_id PRIMARY KEY (product_id);

-- 2. Set default value for price column
ALTER TABLE products
ALTER COLUMN price SET DEFAULT 50.00;
-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------

/*7. You have two tables:*/
-- 1
CREATE TABLE students (
  student_id INT PRIMARY KEY,
  student_name VARCHAR(50),
  class_id INT
);

INSERT INTO students (student_id, student_name, class_id) VALUES
  (1, 'alice', 101),
  (2, 'bob', 102),
  (3, 'charlie', 103);

-- 2

CREATE TABLE classes (
  class_id INT PRIMARY KEY,
  class_name VARCHAR(50)
);

INSERT INTO classes (class_id, class_name) VALUES
  (101, 'Maths'),
  (102, 'Science'),
  (103, 'Chemistry');
/*Write a query to fetch the student_name and class_name for each student using an INNER JOIN.*/

-- solution

SELECT students.student_name, classes.class_name
FROM students
INNER JOIN classes ON students.class_id = classes.class_id;
-------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
/*8. Consider the following three tables:*/
CREATE TABLE Orders (
  order_id INT PRIMARY KEY,
  order_date DATE,
  custemer_id INT
);

INSERT INTO Orders (order_id, order_date,custemer_id) VALUES
  (1, 2024-01-01, 101),
  (2, 2024-01-03, 102);
  
  CREATE TABLE classes (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(50)
);

INSERT INTO classes (customer_id, customer_name) VALUES
  (101, 'Alice'),
  (102, 'Bob');
  
  CREATE TABLE Products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(50),
  order_id INT 
);

INSERT INTO Products ( product_id, product_name,order_id) VALUES
  (1, 'Laptop', 101),
  (2, 'Phone', NULL );
/*Write a query that shows all order_id, customer_name, and product_name, ensuring that all products are
listed even if they are not associated with an order 

Hint: (use INNER JOIN and LEFT JOIN)*/

-- solution
SELECT 
  o.order_id,
  c.customer_name,
  p.product_name
FROM products p
LEFT JOIN orders o
  ON p.product_id = o.product_id
INNER JOIN customers c
  ON o.customer_id = c.customer_id;
--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
/*9.Given the following tables:*/
CREATE TABLE Sales (
  sale_id INT PRIMARY KEY,
  product_id INT,
  amount INT
);

INSERT INTO Sales (sale_id,  product_id, amount) VALUES
  (1, 101, 500),
  (2, 102, 300),
  (3, 103, 700);

  CREATE TABLE Products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(50)
);

INSERT INTO Products (product_id, product_name) VALUES
  (101, 'Laptop'),
  (102, 'Phone');
/*Write a query to find the total sales amount for each product using an INNER JOIN and the SUM() function.*/

SELECT 
    p.product_name,
    SUM(s.amount) AS total_sales
FROM 
    Sales s
INNER JOIN 
    Products p ON s.product_id = p.product_id
GROUP BY 
    p.product_name;
    
    
/*10. You are given three tables:*/
CREATE TABLE Orders (
  order_id INT PRIMARY KEY,
  order_date DATE,
  custemer_id INT
);

INSERT INTO Orders (order_id, order_date,custemer_id) VALUES
  (1,'2024-01-02', 1),
  (2, '2024-01-05', 2);
  
CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(50)
);

INSERT INTO customers (customer_id, customer_name) VALUES
  (1, 'Alice'),
  (2, 'Bob');
  
  CREATE TABLE Order_Details(
  order_id int,
  product_id int,
  quantity int
  );
  
  INSERT INTO Order_Details (order_id,product_id,quantity) VALUES
  (1,101,2),
  (1,102,1),
  (2,101,3);
  /*Write a query to display the order_id, customer_name, and the quantity of products ordered by each
customer using an INNER JOIN between all three tables.*/
-- solution
SELECT 
    o.order_id, 
    c.customer_name, 
    od.quantity
FROM 
    Orders o
INNER JOIN 
    customers c ON o.custemer_id = c.customer_id
INNER JOIN 
    Order_Details od ON o.order_id = od.order_id;