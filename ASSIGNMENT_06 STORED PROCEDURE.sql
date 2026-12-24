

-- Q1.
-- Write a query to create a non-clustered index on the
-- last_name column of sales.customers.
-- Then write a SELECT statement that would benefit from it.
-- Hint: Think about which queries filter by last name.

-- Your answer here:

create nonclustered index indx_last_name
on [sales].[customers] (last_name)

select *
from [sales].[customers]
where last_name = 'Smith'

exec sp_helpindex '[sales].[customers]'

-- Q2.
-- Create a composite index on sales.orders using
-- customer_id and order_date.
-- Write a query that filters on both columns and benefits
-- from this index.
-- Hint: Composite indexes work best when you filter on both columns.

-- Your answer here:


CREATE NONCLUSTERED INDEX IX_orders_customer_id_order_date
ON sales.orders (customer_id, order_date);



SELECT *
FROM sales.orders
WHERE customer_id = 10
AND order_date = '2024-01-15'
exec sp_helpindex '[sales].[orders]'

-- Q3.
-- A teammate suggests adding a unique index on
-- sales.customers(phone_number).
-- What could go wrong with this?
-- What assumption must be true for this to be safe?
-- Hint: Think about duplicate or missing (NULL) values.

-- Your answer here (write as a comment):

-- phone_number par UNIQUE INDEX create karne mein problem aa sakti hai
-- agar table mein pehle se duplicate phone numbers mojood hon.
-- Agar multiple customers ke phone_number ki value NULL ho,
-- toh bhi problem ho sakti hai, kyun ke SQL Server ke unique index mein
-- ek hi NULL value allowed hoti hai.

-- Har customer ka phone number unique aur NULL nahi hona chahiye.
-- UNIQUE INDEX create karne se pehle humein duplicate aur NULL values
-- check kar leni chahiye.


-- Q4.
-- Look at the columns below from a sales.orders table.
-- Decide which columns SHOULD have an index and which should NOT.
-- Explain your reasoning for each as a comment.
--
--   order_id     (Primary Key)
--   status       (only 3 values: Pending, Shipped, Delivered)
--   customer_id  (Foreign Key)
--   notes        (free text, rarely searched)

-- Your answer here (write as a comment):

-- 1. order_id (Primary Key)
-- SHOULD HAVE AN INDEX.
-- Primary Key par SQL Server automatically Clustered Index create karta hai
-- by default (agar pehle se koi clustered index na ho).
-- Is se records ko uniquely search karna fast hota hai.


-- 2. status (Only 3 values: Pending, Shipped, Delivered)
-- SHOULD NOT HAVE AN INDEX (usually).
-- Is column mein sirf 3 different values hain.
-- Is liye iski selectivity low hai aur index ka faida kam ho sakta hai.


-- 3. customer_id (Foreign Key)
-- SHOULD HAVE AN INDEX (usually).
-- Is column par index searching aur JOIN operations ko fast kar sakta hai.
-- SQL Server Foreign Key par automatically index create nahi karta.


-- 4. notes (Free text, rarely searched)
-- SHOULD NOT HAVE AN INDEX.
-- Is column mein free text data hai aur isay rarely search kiya jata hai.
-- Is liye index banana unnecessary storage lega aur performance overhead barhayega.


-- Q5.
-- Write the command to check existing indexes on production.products.
-- Then describe (as a comment) what the output columns tell you.
-- Hint: Use sp_helpindex.

-- Your answer here:

-- Check existing indexes
EXEC sp_helpindex 'production.products';


-- Explanation:
-- index_name: Index ka naam batata hai.
-- index_description: Index ki type batata hai, jaise Clustered ya Nonclustered.
-- index_keys: Batata hai ke index kin columns par create kiya gaya hai.


-- Q7.
-- Modify sp_GetCustomerOrders from Q6 so that if no orders
-- are found for the given customer, it returns the message:
-- 'No orders found for this customer'
-- Hint: Use IF EXISTS or check @@ROWCOUNT.

-- Your answer here:

CREATE OR ALTER PROCEDURE sp_GetCustomerOrders
    @customer_id INT
AS
BEGIN

    IF EXISTS (
        SELECT 1
        FROM sales.orders
        WHERE customer_id = @customer_id
    )
    BEGIN
        SELECT *
        FROM sales.orders
        WHERE customer_id = @customer_id;
    END

    ELSE
    BEGIN
        PRINT 'No orders found for this customer';
    END

END;

-- Q8.
-- Create a stored procedure sp_ProductsByCategory that accepts:
--   @CategoryID  INT
--   @MaxPrice    DECIMAL(10,2)  with a default value of 9999
-- It should return all matching products ordered by price (low to high).
-- Hint: Use a default parameter value like you saw with @threshold.

-- Your answer here:

CREATE PROCEDURE sp_ProductsByCategory
    @CategoryID INT,
    @MaxPrice DECIMAL(10,2) = 9999
AS
BEGIN

    SELECT *
    FROM production.products
    WHERE category_id = @CategoryID
      AND list_price <= @MaxPrice
    ORDER BY list_price ASC;

END;

-- Q9.
-- You have a sales.orders table with 2 million rows.
-- A stored procedure filters by store_id and order_date.
-- It runs very slowly.
-- What TWO things would you do to fix it, and why?
-- Hint: Think about both indexes and procedure logic.

-- Your answer here (write as a comment):

-- 1. Create a Composite Index:
-- store_id aur order_date columns par Composite Non-Clustered Index
-- create karna chahiye.
-- Is se SQL Server ko 2 million records mein se required data
-- search karne mein help milegi aur query fast ho sakti hai.


-- 2. Optimize Stored Procedure:
-- Stored Procedure ki query ko optimize karna chahiye.
-- Sirf required columns SELECT karne chahiye, SELECT * avoid karna chahiye.
-- WHERE condition mein store_id aur order_date ka proper use karna chahiye.
-- Is se unnecessary data retrieve nahi hoga aur performance improve hogi.


-- Q10.
-- A junior developer creates indexes on EVERY column of a table
-- to "make everything faster".
-- Write a short explanation (3-5 sentences) of why this is
-- actually a bad idea.
-- Hint: Think about how INSERT, UPDATE, and DELETE are affected.

-- Your answer here (write as a comment):


-- Har column par index create karna achi practice nahi hai.
-- Zyada indexes ki wajah se INSERT, UPDATE aur DELETE operations slow ho jate hain,
-- kyun ke har change ke baad SQL Server ko indexes bhi update karne parte hain.
-- Zyada indexes additional storage space bhi use karte hain.
-- Is liye sirf un columns par indexes banane chahiye jin par frequently
-- searching, filtering aur JOIN operations hoti hain.