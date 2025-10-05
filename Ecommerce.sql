CREATE DATABASE EcommerceDb;

USE EcommerceDb;

-- USERS TABLE
CREATE TABLE Users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(100) NOT NULL,
    email NVARCHAR(100) UNIQUE NOT NULL,
    phone NVARCHAR(20),
    created_at DATETIME DEFAULT GETDATE()
);
GO

-- PRODUCTS TABLE
CREATE TABLE Products (
    product_id INT IDENTITY(1,1) PRIMARY KEY,
    name NVARCHAR(100) NOT NULL,
    description NVARCHAR(255),
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0,
    created_at DATETIME DEFAULT GETDATE()
);
GO

-- ORDERS TABLE
CREATE TABLE Orders (
    order_id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    order_date DATETIME DEFAULT GETDATE(),
    status NVARCHAR(50) DEFAULT 'Pending',
    total_amount DECIMAL(10,2),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);
GO

-- ORDER ITEMS TABLE (each order can have multiple products)
CREATE TABLE OrderItems (
    order_item_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,  -- price at time of purchase
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);
GO

-- PAYMENTS TABLE
CREATE TABLE Payments (
    payment_id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATETIME DEFAULT GETDATE(),
    amount DECIMAL(10,2) NOT NULL,
    payment_method NVARCHAR(50),
    status NVARCHAR(50) DEFAULT 'Completed',
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);
GO

INSERT INTO Users (full_name, email, phone) VALUES 
('Robin Muchiri', 'robee@mail.com', '0743371172'),
('Odari Charles', 'odari@mail.com', '0712345678'),
('Njanjo Victor', 'vic@mail.com', '0789890890');

SELECT * FROM Users;

INSERT INTO Products (name, description, price, stock) VALUES
('Hp Laptop', 'Intel Core i5', 35999.50, 20),
('DELL Monitor', '1080P display', 13000.00, 5),
('Porsche Cayenne', 'GTS Coupe Turbo', 9899999.99, 2),
('Toothbrush', 'Colgate electric brush', 350.89, 12);

SELECT * FROM Products;

INSERT INTO Orders (user_id, status, total_amount) VALUES
(1, 'Completed', 92500.00),
(2, 'Pending', 25000.00);

SELECT * FROM Orders;

INSERT INTO OrderItems (order_id, product_id, quantity, price) VALUES
(1, 5, 1, 35999.50),
(1, 6, 5, 65000.00),   
(2, 8, 1, 350.89);

SELECT * FROM OrderItems;

INSERT INTO Payments (order_id, amount, payment_method, status) VALUES
(1, 100999.50, 'Mpesa', 'Completed'),
(2, 350.89, 'Card', 'Pending');

SELECT * FROM Payments;

--list all users and their total orders
SELECT u.full_name, COUNT(o.order_id) AS total_orders
FROM Users u
LEFT JOIN Orders o ON u.user_id = o.user_id
GROUP BY u.full_name;

--list all orders with their information
SELECT o.order_id, u.full_name, o.status, o.total_amount, o.order_date
FROM Orders o
JOIN Users u ON o.user_id = u.user_id;

-- Show details of each order with product names and prices
SELECT o.order_id, u.full_name, p.name AS product_name, oi.quantity, oi.price,
       (oi.quantity * oi.price) AS subtotal
FROM OrderItems oi
JOIN Orders o ON oi.order_id = o.order_id
JOIN Users u ON o.user_id = u.user_id
JOIN Products p ON oi.product_id = p.product_id
ORDER BY o.order_id;

-- Join orders and payments to show payment status
SELECT o.order_id, u.full_name, o.total_amount, p.payment_method, p.status AS payment_status
FROM Orders o
JOIN Users u ON o.user_id = u.user_id
LEFT JOIN Payments p ON o.order_id = p.order_id;

-- Find total revenue from all completed orders
SELECT SUM(p.amount) AS total_revenue
FROM Payments p
WHERE p.status = 'Completed';


-- Show low stock products
SELECT name, stock
FROM Products
WHERE stock < 10; 

-- View total spent by each user
SELECT u.full_name, SUM(p.amount) AS total_spent
FROM Users u
JOIN Orders o ON u.user_id = o.user_id
JOIN Payments p ON o.order_id = p.order_id
WHERE p.status = 'Completed'
GROUP BY u.full_name;
