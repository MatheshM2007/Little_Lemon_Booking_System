-- ============================================================
-- Little Lemon Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS little_lemon_db;
USE little_lemon_db;

-- ------------------------------------------------------------
-- Table: Customers
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Customers (
    CustomerID    INT AUTO_INCREMENT PRIMARY KEY,
    FirstName     VARCHAR(100) NOT NULL,
    LastName      VARCHAR(100) NOT NULL,
    Email         VARCHAR(200),
    Phone         VARCHAR(20),
    ContactNumber VARCHAR(20)
);

-- ------------------------------------------------------------
-- Table: MenuItems
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS MenuItems (
    ItemID   INT AUTO_INCREMENT PRIMARY KEY,
    Name     VARCHAR(200) NOT NULL,
    Type     VARCHAR(100),
    Price    DECIMAL(10,2) NOT NULL
);

-- ------------------------------------------------------------
-- Table: Menu
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Menu (
    MenuID  INT AUTO_INCREMENT PRIMARY KEY,
    ItemID  INT NOT NULL,
    Cuisine VARCHAR(100),
    FOREIGN KEY (ItemID) REFERENCES MenuItems(ItemID)
);

-- ------------------------------------------------------------
-- Table: Staff
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Staff (
    StaffID  INT AUTO_INCREMENT PRIMARY KEY,
    Name     VARCHAR(200) NOT NULL,
    Role     VARCHAR(100),
    Salary   DECIMAL(10,2)
);

-- ------------------------------------------------------------
-- Table: Bookings
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Bookings (
    BookingID      INT AUTO_INCREMENT PRIMARY KEY,
    TableNo        INT NOT NULL,
    GuestFirstName VARCHAR(100) NOT NULL,
    GuestLastName  VARCHAR(100) NOT NULL,
    SeatNumber     INT,
    Date           DATE NOT NULL,
    CustomerID     INT,
    StaffID        INT,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (StaffID)    REFERENCES Staff(StaffID)
);

-- ------------------------------------------------------------
-- Table: Orders
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS Orders (
    OrderID    INT AUTO_INCREMENT PRIMARY KEY,
    TableNo    INT NOT NULL,
    MenuID     INT NOT NULL,
    BookingID  INT NOT NULL,
    BillAmount DECIMAL(10,2),
    Quantity   INT,
    FOREIGN KEY (MenuID)    REFERENCES Menu(MenuID),
    FOREIGN KEY (BookingID) REFERENCES Bookings(BookingID)
);

-- ------------------------------------------------------------
-- Table: OrderDeliveryStatuses
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS OrderDeliveryStatuses (
    DeliveryID   INT AUTO_INCREMENT PRIMARY KEY,
    OrderID      INT NOT NULL,
    DeliveryDate DATE,
    Status       VARCHAR(100),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

-- ============================================================
-- Sample Data
-- ============================================================

INSERT INTO Customers (FirstName, LastName, Email, Phone, ContactNumber) VALUES
('Anna',    'Iversen',  'anna@email.com',    '111-2222', '111-2222'),
('Joakim',  'Iversen',  'joakim@email.com',  '111-3333', '111-3333'),
('Vanessa', 'McCarthy', 'vanessa@email.com', '222-4444', '222-4444'),
('Marcos',  'Romero',   'marcos@email.com',  '333-5555', '333-5555'),
('Hiroki',  'Yamane',   'hiroki@email.com',  '444-6666', '444-6666'),
('Diana',   'Pinto',    'diana@email.com',   '555-7777', '555-7777');

INSERT INTO MenuItems (Name, Type, Price) VALUES
('Olives',            'Starters',     5.00),
('Flatbread',         'Starters',     5.00),
('Minestrone',        'Starters',     8.50),
('Tomato bread',      'Starters',     8.00),
('Falafel',           'Starters',     7.50),
('Hummus',            'Starters',     5.00),
('Greek salad',       'Main Courses', 15.50),
('Bean soup',         'Main Courses', 12.25),
('Pizza',             'Main Courses', 15.00),
('Greek yogurt',      'Desserts',     7.99),
('Ice cream',         'Desserts',     6.00),
('Cheesecake',        'Desserts',     4.00),
('Athens White wine', 'Drinks',       25.00),
('Moroccan Lemonade', 'Drinks',       5.00),
('Turkish Coffee',    'Drinks',       10.00),
('Fresh Juice',       'Drinks',       8.00);

INSERT INTO Menu (ItemID, Cuisine) VALUES
(1,'Greek'),(2,'Italian'),(3,'Italian'),(4,'Turkish'),
(5,'Turkish'),(6,'Greek'),(7,'Greek'),(8,'Italian'),
(9,'Italian'),(10,'Greek'),(11,'Italian'),(12,'Greek'),
(13,'Greek'),(14,'Turkish'),(15,'Turkish'),(16,'Turkish');

INSERT INTO Staff (Name, Role, Salary) VALUES
('Mario Gollini',   'Manager',    70000.00),
('Adrian Gollini',  'Assistant Manager', 65000.00),
('Giorgos Dioudis', 'Head Chef',  50000.00),
('Fatma Kaya',      'Assistant Chef', 45000.00),
('Elena Salvai',    'Head Waiter', 40000.00),
('John Millar',     'Receptionist', 35000.00);

INSERT INTO Bookings (TableNo, GuestFirstName, GuestLastName, SeatNumber, Date, CustomerID, StaffID) VALUES
(12, 'Anna',    'Iversen',  2, '2022-10-11', 1, 1),
(12, 'Joakim',  'Iversen',  2, '2022-10-11', 2, 1),
(19, 'Vanessa', 'McCarthy', 5, '2021-11-12', 3, 2),
(15, 'Marcos',  'Romero',   3, '2022-10-13', 4, 3),
(5,  'Hiroki',  'Yamane',   8, '2023-01-11', 5, 4),
(8,  'Diana',   'Pinto',    4, '2022-09-14', 6, 5);

INSERT INTO Orders (TableNo, MenuID, BookingID, BillAmount, Quantity) VALUES
(12, 1, 1, 86.50,  2),
(19, 2, 2, 37.50,  1),
(15, 3, 3, 224.50, 4),
(5,  4, 4, 48.50,  1),
(8,  5, 5, 43.00,  1);

INSERT INTO OrderDeliveryStatuses (OrderID, DeliveryDate, Status) VALUES
(1, '2022-11-12', 'Delivered'),
(2, '2022-11-10', 'Delivered'),
(3, '2022-11-13', 'Delivered'),
(4, '2022-11-14', 'In Progress'),
(5, '2022-11-15', 'Delivered');

-- ============================================================
-- Stored Procedures
-- ============================================================

DROP PROCEDURE IF EXISTS GetMaxQuantity;
DROP PROCEDURE IF EXISTS ManageBooking;
DROP PROCEDURE IF EXISTS UpdateBooking;
DROP PROCEDURE IF EXISTS AddBooking;
DROP PROCEDURE IF EXISTS CancelBooking;

DELIMITER $$

-- 1. GetMaxQuantity
CREATE PROCEDURE GetMaxQuantity()
BEGIN
    SELECT MAX(Quantity) AS MaxQuantity FROM Orders;
END$$

-- 2. ManageBooking — checks if a table is available on a given date
CREATE PROCEDURE ManageBooking(IN booking_date DATE, IN table_no INT)
BEGIN
    DECLARE booking_count INT;
    SELECT COUNT(*) INTO booking_count
    FROM Bookings
    WHERE TableNo = table_no AND Date = booking_date;

    IF booking_count > 0 THEN
        SELECT CONCAT('Table ', table_no, ' is already booked on ', booking_date) AS BookingStatus;
    ELSE
        SELECT CONCAT('Table ', table_no, ' is available on ', booking_date) AS BookingStatus;
    END IF;
END$$

-- 3. UpdateBooking — updates the date of an existing booking
CREATE PROCEDURE UpdateBooking(IN booking_id INT, IN new_date DATE)
BEGIN
    UPDATE Bookings SET Date = new_date WHERE BookingID = booking_id;
    SELECT CONCAT('Booking ', booking_id, ' updated to ', new_date) AS Confirmation;
END$$

-- 4. AddBooking — inserts a new booking record
CREATE PROCEDURE AddBooking(
    IN table_no   INT,
    IN first_name VARCHAR(100),
    IN last_name  VARCHAR(100),
    IN seat_no    INT,
    IN book_date  DATE,
    IN cust_id    INT,
    IN staff_id   INT
)
BEGIN
    INSERT INTO Bookings (TableNo, GuestFirstName, GuestLastName, SeatNumber, Date, CustomerID, StaffID)
    VALUES (table_no, first_name, last_name, seat_no, book_date, cust_id, staff_id);
    SELECT CONCAT('New booking added for ', first_name, ' ', last_name, ' at Table ', table_no) AS Confirmation;
END$$

-- 5. CancelBooking — deletes a booking and related orders
CREATE PROCEDURE CancelBooking(IN booking_id INT)
BEGIN
    DECLARE b_count INT;
    SELECT COUNT(*) INTO b_count FROM Bookings WHERE BookingID = booking_id;
    IF b_count > 0 THEN
        DELETE FROM OrderDeliveryStatuses WHERE OrderID IN (SELECT OrderID FROM Orders WHERE BookingID = booking_id);
        DELETE FROM Orders    WHERE BookingID = booking_id;
        DELETE FROM Bookings  WHERE BookingID = booking_id;
        SELECT CONCAT('Booking ', booking_id, ' successfully cancelled.') AS Confirmation;
    ELSE
        SELECT CONCAT('Booking ', booking_id, ' not found.') AS Confirmation;
    END IF;
END$$

DELIMITER ;
