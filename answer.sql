-- ======================================================================================
-- E-COMMERCE STORE DATABASE MANAGEMENT SYSTEM (DBMS) SCHEMA
-- Objective: Design a normalized relational database schema for a simple e-commerce store.
-- Database: MySQL
-- ======================================================================================

-- 1. CREATE DATABASE
-- We use IF NOT EXISTS to prevent errors if the database already exists.
CREATE DATABASE IF NOT EXISTS EcommerceDB;
USE EcommerceDB;

-- 2. CREATE TABLE: Categories (Lookup/Reference Table)
-- Relationship: One-to-Many with Products
CREATE TABLE Categories (
category_id INT AUTO_INCREMENT PRIMARY KEY,
category_name VARCHAR(100) NOT NULL UNIQUE,
description TEXT
);

-- 3. CREATE TABLE: Customers (Order Header Data)
-- Primary Key: customer_id
-- Constraints: email must be unique and not null.
CREATE TABLE Customers (
customer_id INT AUTO_INCREMENT PRIMARY KEY,
first_name VARCHAR(50) NOT NULL,
last_name VARCHAR(50) NOT NULL,
email VARCHAR(100) NOT NULL UNIQUE,
phone_number VARCHAR(20),
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. CREATE TABLE: Addresses (One-to-One/One-to-Many with Customers)
-- Using a separate table for addresses adheres to 3NF and allows for multiple addresses per customer.
CREATE TABLE Addresses (
address_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
street_address VARCHAR(255) NOT NULL,
city VARCHAR(100) NOT NULL,
state_province VARCHAR(100),
postal_code VARCHAR(20) NOT NULL,
country VARCHAR(100) NOT NULL,
is_default_shipping BOOLEAN DEFAULT FALSE,
FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- 5. CREATE TABLE: Products
-- Relationship: Many-to-One with Categories (via category_id)
CREATE TABLE Products (
product_id INT AUTO_INCREMENT PRIMARY KEY,
product_name VARCHAR(255) NOT NULL,
description TEXT,
price DECIMAL(10, 2) NOT NULL CHECK (price >= 0.00),
stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
category_id INT,
FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

-- 6. CREATE TABLE: Orders (Order Header Data)
-- Relationship: Many-to-One with Customers (via customer_id)
CREATE TABLE Orders (
order_id INT AUTO_INCREMENT PRIMARY KEY,
customer_id INT NOT NULL,
order_date DATETIME NOT NULL,
shipping_address_id INT,
status ENUM('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled') NOT NULL,
FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
FOREIGN KEY (shipping_address_id) REFERENCES Addresses(address_id)
);

-- 7. CREATE TABLE: OrderDetails (Junction/Bridge Table)
-- Relationship: Many-to-Many between Orders and Products
-- Primary Key is composite: (order_id, product_id)
CREATE TABLE OrderDetails (
order_id INT NOT NULL,
product_id INT NOT NULL,
quantity INT NOT NULL CHECK (quantity > 0),
price_at_sale DECIMAL(10, 2) NOT NULL, -- Price is stored at time of sale for historical accuracy
PRIMARY KEY (order_id, product_id),
FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
FOREIGN KEY (product_id) REFERENCES Products(product_id)
);


CREATE TABLE Payments (
payment_id INT AUTO_INCREMENT PRIMARY KEY,
order_id INT NOT NULL UNIQUE, -- One-to-One relationship (one payment per order)
payment_date DATETIME NOT NULL,
amount DECIMAL(10, 2) NOT NULL,
payment_method VARCHAR(50),
transaction_id VARCHAR(100) UNIQUE,
FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);
