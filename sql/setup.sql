-- Database to DataFrame: PostgreSQL Setup Script
-- Run this script in pgAdmin to set up the database

-- Create database (run in default postgres database)
-- CREATE DATABASE data_pipeline;

-- Connect to data_pipeline database before running the rest

-- =============================================================================
-- SCHEMA
-- =============================================================================

-- Using public schema by default, but can create custom schema
-- CREATE SCHEMA IF NOT EXISTS analytics;

-- =============================================================================
-- TABLES
-- =============================================================================

-- Customers table
CREATE TABLE IF NOT EXISTS customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    city VARCHAR(50),
    country VARCHAR(50) DEFAULT 'USA',
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Products table
CREATE TABLE IF NOT EXISTS products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    sub_category VARCHAR(50),
    brand VARCHAR(50),
    unit_price DECIMAL(10, 2) NOT NULL,
    units_in_stock INTEGER DEFAULT 0,
    is_discontinued BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Orders table
CREATE TABLE IF NOT EXISTS orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    order_status VARCHAR(20) DEFAULT 'pending',
    shipping_address TEXT,
    city VARCHAR(50),
    country VARCHAR(50) DEFAULT 'USA',
    total_amount DECIMAL(12, 2) DEFAULT 0.00,
    discount_applied DECIMAL(10, 2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Order items table (junction table for orders and products)
CREATE TABLE IF NOT EXISTS order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    quantity INTEGER NOT NULL DEFAULT 1,
    unit_price DECIMAL(10, 2) NOT NULL,
    discount DECIMAL(10, 2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Reviews table
CREATE TABLE IF NOT EXISTS reviews (
    review_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    review_text TEXT,
    review_date DATE DEFAULT CURRENT_DATE,
    is_verified_purchase BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================================================
-- SAMPLE DATA
-- =============================================================================

-- Insert sample customers
INSERT INTO customers (first_name, last_name, email, phone, city, country, registration_date, is_active) VALUES
('John', 'Smith', 'john.smith@email.com', '555-0101', 'New York', 'USA', '2023-01-15', TRUE),
('Sarah', 'Johnson', 'sarah.johnson@email.com', '555-0102', 'Los Angeles', 'USA', '2023-02-20', TRUE),
('Michael', 'Brown', 'michael.brown@email.com', '555-0103', 'Chicago', 'USA', '2023-03-10', TRUE),
('Emily', 'Davis', 'emily.davis@email.com', '555-0104', 'Houston', 'USA', '2023-04-05', TRUE),
('David', 'Wilson', 'david.wilson@email.com', '555-0105', 'Phoenix', 'USA', '2023-05-12', TRUE),
('Lisa', 'Anderson', 'lisa.anderson@email.com', '555-0106', 'San Antonio', 'USA', '2023-06-18', TRUE),
('James', 'Taylor', 'james.taylor@email.com', '555-0107', 'San Diego', 'USA', '2023-07-22', TRUE),
('Jennifer', 'Thomas', 'jennifer.thomas@email.com', '555-0108', 'Dallas', 'USA', '2023-08-30', TRUE),
('Robert', 'Jackson', 'robert.jackson@email.com', '555-0109', 'San Jose', 'USA', '2023-09-14', TRUE),
('Maria', 'White', 'maria.white@email.com', '555-0110', 'Austin', 'USA', '2023-10-25', TRUE),
('William', 'Harris', 'william.harris@email.com', '555-0111', 'Jacksonville', 'USA', '2023-11-08', FALSE),
('Patricia', 'Martin', 'patricia.martin@email.com', '555-0112', 'Fort Worth', 'USA', '2023-12-15', TRUE);

-- Insert sample products
INSERT INTO products (product_name, category, sub_category, brand, unit_price, units_in_stock, is_discontinued) VALUES
('Laptop Pro 15', 'Electronics', 'Computers', 'TechBrand', 1299.99, 50, FALSE),
('Wireless Mouse', 'Electronics', 'Accessories', 'TechBrand', 29.99, 200, FALSE),
('USB-C Hub', 'Electronics', 'Accessories', 'ConnectPro', 49.99, 150, FALSE),
('4K Monitor', 'Electronics', 'Displays', 'VisionTech', 499.99, 30, FALSE),
('Mechanical Keyboard', 'Electronics', 'Input Devices', 'KeyMaster', 129.99, 75, FALSE),
('Office Chair', 'Furniture', 'Seating', 'ComfortPlus', 299.99, 25, FALSE),
('Standing Desk', 'Furniture', 'Desks', 'WorkPro', 599.99, 15, FALSE),
('Desk Lamp', 'Furniture', 'Lighting', 'BrightLight', 45.99, 100, FALSE),
('Notebook Set', 'Office Supplies', 'Paper', 'NotePro', 12.99, 500, FALSE),
('Pen Pack', 'Office Supplies', 'Writing', 'WriteFine', 8.99, 300, FALSE),
('Desk Organizer', 'Office Supplies', 'Storage', 'OrganizeIt', 24.99, 120, FALSE),
('Wireless Headphones', 'Electronics', 'Audio', 'SoundMax', 199.99, 80, FALSE),
('Webcam HD', 'Electronics', 'Accessories', 'VisionTech', 79.99, 60, FALSE),
('USB Flash Drive 64GB', 'Electronics', 'Storage', 'DataFast', 19.99, 250, FALSE),
('External SSD 1TB', 'Electronics', 'Storage', 'DataFast', 109.99, 40, FALSE);

-- Insert sample orders
INSERT INTO orders (customer_id, order_date, order_status, shipping_address, city, country, total_amount, discount_applied) VALUES
(1, '2024-01-15', 'completed', '123 Main St, Apt 4A', 'New York', 'USA', 1329.98, 50.00),
(2, '2024-01-16', 'completed', '456 Oak Avenue', 'Los Angeles', 'USA', 529.98, 25.00),
(3, '2024-01-17', 'shipped', '789 Pine Road', 'Chicago', 'USA', 299.99, 0.00),
(4, '2024-01-18', 'pending', '321 Elm Street', 'Houston', 'USA', 179.98, 10.00),
(5, '2024-01-19', 'completed', '654 Maple Drive', 'Phoenix', 'USA', 899.98, 75.00),
(1, '2024-01-20', 'completed', '123 Main St, Apt 4A', 'New York', 'USA', 79.99, 0.00),
(6, '2024-01-21', 'shipped', '987 Cedar Lane', 'San Antonio', 'USA', 299.99, 20.00),
(7, '2024-01-22', 'processing', '147 Birch Boulevard', 'San Diego', 'USA', 159.98, 5.00),
(2, '2024-01-23', 'completed', '456 Oak Avenue', 'Los Angeles', 'USA', 109.99, 0.00),
(8, '2024-01-24', 'pending', '258 Walnut Way', 'Dallas', 'USA', 449.99, 30.00),
(9, '2024-01-25', 'completed', '369 Cherry Court', 'San Jose', 'USA', 629.98, 40.00),
(10, '2024-01-26', 'shipped', '741 Spruce Street', 'Austin', 'USA', 199.99, 0.00),
(3, '2024-01-27', 'completed', '789 Pine Road', 'Chicago', 'USA', 24.99, 0.00),
(11, '2024-01-28', 'cancelled', '159 Ash Avenue', 'Jacksonville', 'USA', 299.99, 0.00),
(4, '2024-01-29', 'completed', '321 Elm Street', 'Houston', 'USA', 149.99, 10.00);

-- Insert sample order items
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount) VALUES
(1, 1, 1, 1299.99, 50.00),      -- Laptop Pro 15
(1, 2, 1, 29.99, 0.00),         -- Wireless Mouse
(2, 4, 1, 499.99, 25.00),       -- 4K Monitor
(2, 3, 1, 49.99, 0.00),         -- USB-C Hub
(3, 6, 1, 299.99, 0.00),        -- Office Chair
(4, 2, 2, 29.99, 0.00),         -- Wireless Mouse x2
(4, 9, 1, 12.99, 0.00),         -- Notebook Set
(4, 10, 1, 8.99, 0.00),         -- Pen Pack
(5, 7, 1, 599.99, 75.00),       -- Standing Desk
(5, 8, 1, 45.99, 0.00),         -- Desk Lamp
(5, 11, 1, 24.99, 0.00),        -- Desk Organizer
(6, 13, 1, 79.99, 0.00),        -- Webcam HD
(7, 6, 1, 299.99, 20.00),       -- Office Chair
(8, 5, 1, 129.99, 5.00),        -- Mechanical Keyboard
(8, 2, 1, 29.99, 0.00),         -- Wireless Mouse
(9, 15, 1, 109.99, 0.00),       -- External SSD 1TB
(10, 12, 1, 199.99, 0.00),      -- Wireless Headphones
(10, 4, 1, 499.99, 30.00),      -- 4K Monitor (second 4K)
(11, 7, 1, 599.99, 40.00),      -- Standing Desk
(11, 3, 2, 49.99, 0.00),        -- USB-C Hub x2
(12, 12, 1, 199.99, 0.00),      -- Wireless Headphones
(13, 11, 1, 24.99, 0.00),       -- Desk Organizer
(14, 6, 1, 299.99, 0.00),       -- Office Chair (cancelled)
(15, 5, 1, 129.99, 10.00),      -- Mechanical Keyboard
(15, 9, 1, 12.99, 0.00),        -- Notebook Set
(15, 10, 1, 8.99, 0.00);        -- Pen Pack

-- Insert sample reviews
INSERT INTO reviews (customer_id, product_id, rating, review_text, review_date, is_verified_purchase) VALUES
(1, 1, 5, 'Excellent laptop! Very fast and reliable for my work.', '2024-01-16', TRUE),
(1, 2, 4, 'Good mouse, comfortable to use for long hours.', '2024-01-16', TRUE),
(2, 4, 5, 'Amazing display quality. Great for video editing.', '2024-01-17', TRUE),
(2, 3, 4, 'Works well, but would prefer more ports.', '2024-01-17', TRUE),
(3, 6, 5, 'Very comfortable chair. Worth the price!', '2024-01-18', TRUE),
(4, 2, 3, 'Decent mouse but battery life could be better.', '2024-01-19', TRUE),
(4, 9, 4, 'Good quality notebooks, paper is thick and smooth.', '2024-01-19', TRUE),
(5, 7, 5, 'Perfect standing desk. Easy to assemble and very stable.', '2024-01-20', TRUE),
(5, 8, 4, 'Bright lamp, three color modes are useful.', '2024-01-20', TRUE),
(6, 6, 5, 'Game changer for my home office setup!', '2024-01-22', TRUE),
(7, 5, 5, 'Love the mechanical switches. Typing feel is fantastic.', '2024-01-23', TRUE),
(7, 13, 4, 'Good quality webcam for video calls.', '2024-01-23', TRUE),
(8, 12, 5, 'Great sound quality and comfortable fit.', '2024-01-25', TRUE),
(8, 4, 5, 'Beautiful display, colors are accurate.', '2024-01-25', TRUE),
(9, 15, 4, 'Fast external storage, very reliable.', '2024-01-26', TRUE),
(9, 1, 5, 'Best laptop I have ever owned!', '2024-01-26', TRUE),
(10, 12, 4, 'Good headphones butANC could be stronger.', '2024-01-27', TRUE),
(10, 2, 3, 'Mouse is okay, but scrolling is sometimes jittery.', '2024-01-27', FALSE),
(11, 1, 2, 'Had issues with the laptop, returned it.', '2024-01-29', TRUE),
(12, 7, 5, 'Excellent desk, height adjustment works smoothly.', '2024-01-30', TRUE);

-- =============================================================================
-- VERIFY DATA
-- =============================================================================

-- Check record counts
SELECT 'customers' AS table_name, COUNT(*) AS record_count FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews;

-- Sample queries to verify data
-- SELECT * FROM customers LIMIT 5;
-- SELECT * FROM products LIMIT 5;
-- SELECT * FROM orders LIMIT 5;