-- =====================================================================
-- ShopEase DBMS Project - Complete Setup (Phase 2 + 3 + 4)
-- Run this whole file in MySQL Workbench (MySQL 8.0.16+ recommended)
-- =====================================================================

DROP DATABASE IF EXISTS shopease_phase3;
CREATE DATABASE shopease_phase3;
USE shopease_phase3;

-- ---------------------------------------------------------------------
-- PART 1: TABLES (22 normalized tables + 1 audit table)
-- ---------------------------------------------------------------------

CREATE TABLE Customer (
    Customer_ID INT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE,
    Date_of_Registration DATE NOT NULL,
    Password_Hash VARCHAR(255) NOT NULL
);

CREATE TABLE Customer_Phone (
    Customer_ID INT NOT NULL,
    Phone_Number VARCHAR(20) NOT NULL,
    PRIMARY KEY (Customer_ID, Phone_Number),
    CONSTRAINT fk_cphone_customer FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
);

CREATE TABLE Address (
    Customer_ID INT NOT NULL,
    Address_ID INT NOT NULL,
    Address_Line1 VARCHAR(200) NOT NULL,
    Address_Line2 VARCHAR(200),
    City VARCHAR(80) NOT NULL,
    State VARCHAR(80) NOT NULL,
    Pincode VARCHAR(10) NOT NULL,
    Address_Type VARCHAR(10) NOT NULL DEFAULT 'Home',
    Is_Default BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (Customer_ID, Address_ID),
    CONSTRAINT chk_address_type CHECK (Address_Type IN ('Home', 'Office')),
    CONSTRAINT fk_address_customer FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
);

CREATE TABLE Seller (
    Seller_ID INT PRIMARY KEY,
    Business_Name VARCHAR(150) NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    GSTIN VARCHAR(20) UNIQUE,
    Account_No VARCHAR(34),
    IFSC_Code VARCHAR(11),
    Registration_Date DATE NOT NULL,
    Is_Verified BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE Category (
    Category_ID INT PRIMARY KEY,
    Category_Name VARCHAR(100) NOT NULL,
    Description TEXT,
    Parent_Category_ID INT,
    CONSTRAINT fk_category_parent FOREIGN KEY (Parent_Category_ID) REFERENCES Category(Category_ID),
    CONSTRAINT uq_category UNIQUE (Parent_Category_ID, Category_Name)
);

CREATE TABLE Product (
    Product_ID VARCHAR(40) PRIMARY KEY,
    Seller_ID INT NOT NULL,
    Category_ID INT NOT NULL,
    Product_Name VARCHAR(180) NOT NULL,
    Description TEXT,
    Price DECIMAL(10,2) NOT NULL,
    Stock_Quantity INT NOT NULL DEFAULT 0,
    Brand VARCHAR(100),
    Weight DECIMAL(8,2),
    Dimensions VARCHAR(100),
    Colour VARCHAR(40),
    Material VARCHAR(80),
    CONSTRAINT chk_price CHECK (Price > 0),
    CONSTRAINT chk_stock CHECK (Stock_Quantity >= 0),
    CONSTRAINT fk_product_seller FOREIGN KEY (Seller_ID) REFERENCES Seller(Seller_ID),
    CONSTRAINT fk_product_category FOREIGN KEY (Category_ID) REFERENCES Category(Category_ID)
);

CREATE TABLE Product_Image (
    Product_ID VARCHAR(40) NOT NULL,
    Image_URL VARCHAR(500) NOT NULL,
    PRIMARY KEY (Product_ID, Image_URL),
    CONSTRAINT fk_pimage_product FOREIGN KEY (Product_ID) REFERENCES Product(Product_ID)
);

CREATE TABLE Cart (
    Cart_ID INT PRIMARY KEY,
    Customer_ID INT NOT NULL UNIQUE,
    Created_Date DATE NOT NULL,
    Last_Updated_Date DATE,
    CONSTRAINT fk_cart_customer FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
);

CREATE TABLE CartItem (
    Cart_ID INT NOT NULL,
    Product_ID VARCHAR(40) NOT NULL,
    Quantity INT NOT NULL,
    Added_Date DATE NOT NULL,
    PRIMARY KEY (Cart_ID, Product_ID),
    CONSTRAINT chk_cartitem_qty CHECK (Quantity > 0),
    CONSTRAINT fk_cartitem_cart FOREIGN KEY (Cart_ID) REFERENCES Cart(Cart_ID) ON DELETE CASCADE,
    CONSTRAINT fk_cartitem_product FOREIGN KEY (Product_ID) REFERENCES Product(Product_ID)
);

CREATE TABLE Wishlist (
    Wishlist_ID INT PRIMARY KEY,
    Customer_ID INT NOT NULL UNIQUE,
    Created_Date DATE NOT NULL,
    CONSTRAINT fk_wishlist_customer FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID)
);

CREATE TABLE WishlistItem (
    Wishlist_ID INT NOT NULL,
    Product_ID VARCHAR(40) NOT NULL,
    Added_Date DATE NOT NULL,
    PRIMARY KEY (Wishlist_ID, Product_ID),
    CONSTRAINT fk_witem_wishlist FOREIGN KEY (Wishlist_ID) REFERENCES Wishlist(Wishlist_ID) ON DELETE CASCADE,
    CONSTRAINT fk_witem_product FOREIGN KEY (Product_ID) REFERENCES Product(Product_ID)
);

CREATE TABLE Coupon (
    Coupon_Code VARCHAR(40) PRIMARY KEY,
    Discount_Type VARCHAR(15) NOT NULL,
    Discount_Value DECIMAL(10,2) NOT NULL,
    Valid_From DATE NOT NULL,
    Valid_To DATE NOT NULL,
    Min_Order_Value DECIMAL(12,2) NOT NULL DEFAULT 0,
    Usage_Limit INT NOT NULL,
    CONSTRAINT chk_disc_type CHECK (Discount_Type IN ('Flat', 'Percentage')),
    CONSTRAINT chk_disc_val CHECK (Discount_Value > 0),
    CONSTRAINT chk_usage CHECK (Usage_Limit > 0),
    CONSTRAINT chk_coupon_dates CHECK (Valid_To > Valid_From)
);

CREATE TABLE Orders (
    Order_ID INT PRIMARY KEY,
    Customer_ID INT NOT NULL,
    Coupon_Code VARCHAR(40) NULL,
    Order_Date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Order_Status VARCHAR(20) NOT NULL,
    CONSTRAINT chk_order_status CHECK
        (Order_Status IN ('Placed','Paid','Shipped','Delivered','Returned','Cancelled')),
    CONSTRAINT fk_orders_customer FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
    CONSTRAINT fk_orders_coupon FOREIGN KEY (Coupon_Code) REFERENCES Coupon(Coupon_Code)
);

CREATE TABLE OrderItem (
    Order_ID INT NOT NULL,
    Product_ID VARCHAR(40) NOT NULL,
    Quantity INT NOT NULL,
    Unit_Price_At_Purchase DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (Order_ID, Product_ID),
    CONSTRAINT chk_oi_qty CHECK (Quantity > 0),
    CONSTRAINT chk_oi_price CHECK (Unit_Price_At_Purchase >= 0),
    CONSTRAINT fk_oi_order FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID) ON DELETE CASCADE,
    CONSTRAINT fk_oi_product FOREIGN KEY (Product_ID) REFERENCES Product(Product_ID)
);

CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY,
    Order_ID INT NOT NULL UNIQUE,
    Payment_Date TIMESTAMP NULL,
    Amount DECIMAL(12,2) NOT NULL,
    Payment_Method VARCHAR(20) NOT NULL,
    Transaction_Reference VARCHAR(100),
    Payment_Status VARCHAR(20) NOT NULL,
    CONSTRAINT chk_pay_amount CHECK (Amount >= 0),
    CONSTRAINT chk_pay_method CHECK (Payment_Method IN ('Card','UPI','NetBanking','COD')),
    CONSTRAINT chk_pay_status CHECK (Payment_Status IN ('Pending','Success','Failed','Refunded')),
    CONSTRAINT fk_payment_order FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID)
);

CREATE TABLE DeliveryAgent (
    Agent_ID INT PRIMARY KEY,
    Agent_Name VARCHAR(120) NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Vehicle_Number VARCHAR(30),
    Is_Verified BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE Shipment (
    Shipment_ID INT PRIMARY KEY,
    Order_ID INT NOT NULL UNIQUE,
    Agent_ID INT NULL,
    Courier_Name VARCHAR(100) NOT NULL,
    Tracking_Number VARCHAR(100) NOT NULL,
    Dispatch_Date DATE,
    Expected_Delivery_Date DATE,
    Actual_Delivery_Date DATE,
    Shipment_Status VARCHAR(30) NOT NULL,
    CONSTRAINT chk_ship_status CHECK
        (Shipment_Status IN ('Packed','Dispatched','Out-for-Delivery','Delivered')),
    CONSTRAINT uq_courier_tracking UNIQUE (Courier_Name, Tracking_Number),
    CONSTRAINT fk_ship_order FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID),
    CONSTRAINT fk_ship_agent FOREIGN KEY (Agent_ID) REFERENCES DeliveryAgent(Agent_ID)
);

CREATE TABLE Review (
    Customer_ID INT NOT NULL,
    Product_ID VARCHAR(40) NOT NULL,
    Review_ID INT NOT NULL,
    Rating SMALLINT NOT NULL,
    Comment TEXT,
    Review_Date DATE NOT NULL,
    PRIMARY KEY (Customer_ID, Product_ID, Review_ID),
    CONSTRAINT chk_rating CHECK (Rating BETWEEN 1 AND 5),
    CONSTRAINT fk_review_customer FOREIGN KEY (Customer_ID) REFERENCES Customer(Customer_ID),
    CONSTRAINT fk_review_product FOREIGN KEY (Product_ID) REFERENCES Product(Product_ID)
);

CREATE TABLE ReturnRequest (
    Order_ID INT NOT NULL UNIQUE,
    Return_ID INT NOT NULL,
    Reason TEXT NOT NULL,
    Request_Date DATE NOT NULL,
    Return_Status VARCHAR(20) NOT NULL,
    PRIMARY KEY (Order_ID, Return_ID),
    CONSTRAINT chk_return_status CHECK
        (Return_Status IN ('Requested','Approved','Rejected','Refunded')),
    CONSTRAINT fk_return_order FOREIGN KEY (Order_ID) REFERENCES Orders(Order_ID)
);

CREATE TABLE Warehouse (
    Warehouse_ID INT PRIMARY KEY,
    City VARCHAR(80) NOT NULL,
    State VARCHAR(80) NOT NULL,
    Pincode VARCHAR(10) NOT NULL,
    Capacity INT NOT NULL,
    Contact_Number VARCHAR(20) NOT NULL,
    CONSTRAINT chk_capacity CHECK (Capacity > 0)
);

CREATE TABLE Inventory (
    Warehouse_ID INT NOT NULL,
    Product_ID VARCHAR(40) NOT NULL,
    Stock_Held INT NOT NULL,
    Last_Restocked_Date DATE,
    PRIMARY KEY (Warehouse_ID, Product_ID),
    CONSTRAINT chk_stock_held CHECK (Stock_Held >= 0),
    CONSTRAINT fk_inv_warehouse FOREIGN KEY (Warehouse_ID) REFERENCES Warehouse(Warehouse_ID),
    CONSTRAINT fk_inv_product FOREIGN KEY (Product_ID) REFERENCES Product(Product_ID)
);

CREATE TABLE SellerPayout (
    Payout_ID INT PRIMARY KEY,
    Seller_ID INT NOT NULL,
    Payout_Date DATE NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    Payout_Status VARCHAR(20) NOT NULL,
    From_Date DATE NOT NULL,
    To_Date DATE NOT NULL,
    CONSTRAINT chk_payout_amt CHECK (Amount >= 0),
    CONSTRAINT chk_payout_status CHECK (Payout_Status IN ('Pending','Processed','Paid')),
    CONSTRAINT chk_payout_dates CHECK (To_Date >= From_Date),
    CONSTRAINT fk_payout_seller FOREIGN KEY (Seller_ID) REFERENCES Seller(Seller_ID)
);

-- Audit table used by cursor 1 and trigger 2 (Phase 4)
CREATE TABLE ShopEase_Audit_Log (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Entity_Name VARCHAR(50) NOT NULL,
    Entity_Key VARCHAR(60) NOT NULL,
    Action_Type VARCHAR(40) NOT NULL,
    Details VARCHAR(255) NOT NULL,
    Logged_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------
-- PART 2: SAMPLE DATA
-- (inserted BEFORE triggers are created so the audit log starts empty)
-- ---------------------------------------------------------------------

INSERT INTO Customer VALUES
(1, 'Aarav', 'Sharma', 'aarav.sharma@example.com', '2026-01-10', 'hash_aarav_01'),
(2, 'Riya',  'Verma',  'riya.verma@example.com',   '2026-02-05', 'hash_riya_02');

INSERT INTO Customer_Phone VALUES
(1, '9876543210'), (1, '9876543211'), (2, '9123456780');

INSERT INTO Address VALUES
(1, 1, '14 Sector 17', NULL, 'Chandigarh', 'Chandigarh', '160017', 'Home', TRUE),
(2, 1, '88 MG Road', 'Suite 4B', 'Bengaluru', 'Karnataka', '560001', 'Office', TRUE);

INSERT INTO Seller VALUES
(10, 'TechMart India', 'sales@techmart.in', '9811100011', '07AABCT1234F1Z5',
 '100200300400', 'HDFC0000123', '2025-11-01', TRUE);

INSERT INTO Category VALUES
(1, 'Electronics', 'Electronic devices and accessories', NULL),
(2, 'Audio', 'Headphones and speakers', 1);

INSERT INTO Product VALUES
('SKU-101', 10, 2, 'Wireless Headphones', 'Over-ear noise-isolating headphones',
 2500.00, 30, 'SoundPulse', 0.35, '20x18x8 cm', 'Black', 'ABS & Leather'),
('SKU-102', 10, 1, 'USB-C Charger 65W', 'Fast GaN wall charger',
 1500.00, 45, 'VoltEdge', 0.18, '7x5x3 cm', 'White', 'Polycarbonate');

INSERT INTO Product_Image VALUES
('SKU-101', 'https://example.com/images/sku-101-front.jpg'),
('SKU-102', 'https://example.com/images/sku-102-main.jpg');

INSERT INTO Cart VALUES (1, 1, '2026-01-10', '2026-03-01'), (2, 2, '2026-02-05', '2026-03-02');
INSERT INTO CartItem VALUES (1, 'SKU-102', 1, '2026-03-01');
INSERT INTO Wishlist VALUES (1, 1, '2026-01-10'), (2, 2, '2026-02-05');
INSERT INTO WishlistItem VALUES (2, 'SKU-101', '2026-03-02');

INSERT INTO Coupon VALUES ('SAVE10', 'Percentage', 10.00, '2026-01-01', '2026-12-31', 1000.00, 100);

INSERT INTO Warehouse VALUES (1, 'Chandigarh', 'Chandigarh', '160002', 5000, '0172-5551234');

INSERT INTO Inventory VALUES
(1, 'SKU-101', 30, '2026-02-15'),
(1, 'SKU-102', 45, '2026-02-15');

INSERT INTO DeliveryAgent VALUES
(71, 'Ravi Kumar',  '9000000071', 'PB65AB1234', TRUE),
(72, 'Unverified Agent', '9000000072', 'PB65CD9999', FALSE);

-- Order 501: delivered, SAVE10 coupon applied (2500 - 10% = 2250)
INSERT INTO Orders VALUES (501, 1, 'SAVE10', '2026-03-01 14:20:00', 'Delivered');
INSERT INTO OrderItem VALUES (501, 'SKU-101', 1, 2500.00);
INSERT INTO Payment VALUES (901, 501, '2026-03-01 14:25:00', 2250.00, 'UPI', 'TXN-501-UPI', 'Success');
INSERT INTO Shipment VALUES
(801, 501, 71, 'Delhivery', 'DLV501001', '2026-03-02', '2026-03-05', '2026-03-04', 'Delivered');

INSERT INTO Review VALUES (1, 'SKU-101', 1, 5, 'Great sound quality!', '2026-03-06');

-- ---------------------------------------------------------------------
-- PART 3: STORED PROGRAMS (Phase 4)
-- In MySQL Workbench, DELIMITER works inside a script tab.
-- ---------------------------------------------------------------------

DELIMITER $$

-- ===== CURSOR 1: reconcile Product.Stock_Quantity with Inventory =====
DROP PROCEDURE IF EXISTS sp_sync_product_stock_cursor $$
CREATE PROCEDURE sp_sync_product_stock_cursor(OUT p_adjusted_products INT)
BEGIN
    DECLARE v_product_id VARCHAR(40);
    DECLARE v_recorded_stock INT;
    DECLARE v_warehouse_sum INT;
    DECLARE v_done TINYINT DEFAULT 0;

    DECLARE cur_products CURSOR FOR
        SELECT Product_ID, Stock_Quantity FROM Product;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_adjusted_products = -1;
        RESIGNAL;
    END;

    SET p_adjusted_products = 0;
    START TRANSACTION;
    OPEN cur_products;

    sync_loop: LOOP
        FETCH cur_products INTO v_product_id, v_recorded_stock;
        IF v_done = 1 THEN
            LEAVE sync_loop;
        END IF;

        SELECT COALESCE(SUM(Stock_Held), 0) INTO v_warehouse_sum
        FROM Inventory WHERE Product_ID = v_product_id;

        IF v_recorded_stock <> v_warehouse_sum THEN
            UPDATE Product SET Stock_Quantity = v_warehouse_sum
            WHERE Product_ID = v_product_id;

            INSERT INTO ShopEase_Audit_Log (Entity_Name, Entity_Key, Action_Type, Details)
            VALUES ('Product', v_product_id, 'STOCK_RECONCILED',
                    CONCAT('Updated Stock_Quantity from ', v_recorded_stock,
                           ' to warehouse sum ', v_warehouse_sum));

            SET p_adjusted_products = p_adjusted_products + 1;
        END IF;
    END LOOP;

    CLOSE cur_products;
    COMMIT;
END $$

-- ===== CURSOR 2: weekly seller payouts =====
DROP PROCEDURE IF EXISTS sp_generate_seller_payouts_cursor $$
CREATE PROCEDURE sp_generate_seller_payouts_cursor(
    IN p_from_date DATE,
    IN p_to_date DATE,
    IN p_commission_pct DECIMAL(5,2),
    OUT p_payouts_created INT
)
BEGIN
    DECLARE v_seller_id INT;
    DECLARE v_gross_sales DECIMAL(12,2);
    DECLARE v_net_amount DECIMAL(12,2);
    DECLARE v_next_payout_id INT;
    DECLARE v_done TINYINT DEFAULT 0;

    DECLARE cur_sellers CURSOR FOR
        SELECT Seller_ID FROM Seller WHERE Is_Verified = TRUE;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_payouts_created = -1;
        RESIGNAL;
    END;

    IF p_from_date IS NULL OR p_to_date IS NULL OR p_to_date < p_from_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid payout period: To_Date must be on or after From_Date.';
    END IF;
    IF p_commission_pct < 0 OR p_commission_pct >= 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Commission percentage must be between 0 and 99.99.';
    END IF;

    SET p_payouts_created = 0;
    START TRANSACTION;

    SELECT COALESCE(MAX(Payout_ID), 300) + 1 INTO v_next_payout_id FROM SellerPayout;

    OPEN cur_sellers;
    seller_loop: LOOP
        FETCH cur_sellers INTO v_seller_id;
        IF v_done = 1 THEN
            LEAVE seller_loop;
        END IF;

        SELECT COALESCE(SUM(oi.Quantity * oi.Unit_Price_At_Purchase), 0.00)
        INTO v_gross_sales
        FROM OrderItem oi
        JOIN Orders o  ON o.Order_ID = oi.Order_ID
        JOIN Product p ON p.Product_ID = oi.Product_ID
        WHERE p.Seller_ID = v_seller_id
          AND o.Order_Status = 'Delivered'
          AND DATE(o.Order_Date) BETWEEN p_from_date AND p_to_date;

        IF v_gross_sales > 0 THEN
            SET v_net_amount = ROUND(v_gross_sales * (1 - p_commission_pct / 100), 2);

            INSERT INTO SellerPayout
                (Payout_ID, Seller_ID, Payout_Date, Amount, Payout_Status, From_Date, To_Date)
            VALUES
                (v_next_payout_id, v_seller_id, CURDATE(), v_net_amount, 'Pending',
                 p_from_date, p_to_date);

            SET v_next_payout_id = v_next_payout_id + 1;
            SET p_payouts_created = p_payouts_created + 1;
        END IF;
    END LOOP;

    CLOSE cur_sellers;
    COMMIT;
END $$

-- ===== PROCEDURE 1: add order item + deduct stock =====
DROP PROCEDURE IF EXISTS sp_checkout_order_item $$
CREATE PROCEDURE sp_checkout_order_item(
    IN p_order_id INT,
    IN p_product_id VARCHAR(40),
    IN p_warehouse_id INT,
    IN p_quantity INT,
    OUT p_line_subtotal DECIMAL(12,2)
)
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_prod_stock INT;
    DECLARE v_wh_stock INT;
    DECLARE v_order_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_line_subtotal = 0.00;
        RESIGNAL;
    END;

    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order item quantity must be greater than zero.';
    END IF;

    START TRANSACTION;

    SELECT Order_Status INTO v_order_status
    FROM Orders WHERE Order_ID = p_order_id FOR UPDATE;

    IF v_order_status IS NULL OR v_order_status <> 'Placed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Items can only be added to an existing order in Placed status.';
    END IF;

    SELECT Price, Stock_Quantity INTO v_price, v_prod_stock
    FROM Product WHERE Product_ID = p_product_id FOR UPDATE;

    SELECT Stock_Held INTO v_wh_stock
    FROM Inventory
    WHERE Warehouse_ID = p_warehouse_id AND Product_ID = p_product_id FOR UPDATE;

    IF v_price IS NULL OR v_wh_stock IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product or warehouse inventory record not found.';
    END IF;

    IF v_wh_stock < p_quantity OR v_prod_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock to fulfil the requested quantity.';
    END IF;

    INSERT INTO OrderItem (Order_ID, Product_ID, Quantity, Unit_Price_At_Purchase)
    VALUES (p_order_id, p_product_id, p_quantity, v_price);

    UPDATE Inventory SET Stock_Held = Stock_Held - p_quantity
    WHERE Warehouse_ID = p_warehouse_id AND Product_ID = p_product_id;

    UPDATE Product SET Stock_Quantity = Stock_Quantity - p_quantity
    WHERE Product_ID = p_product_id;

    SET p_line_subtotal = p_quantity * v_price;
    COMMIT;
END $$

-- ===== PROCEDURE 2: dispatch shipment =====
DROP PROCEDURE IF EXISTS sp_dispatch_shipment $$
CREATE PROCEDURE sp_dispatch_shipment(
    IN p_shipment_id INT,
    IN p_order_id INT,
    IN p_agent_id INT,
    IN p_courier_name VARCHAR(100),
    IN p_tracking_number VARCHAR(100),
    IN p_expected_days INT,
    INOUT p_status_msg VARCHAR(255)
)
BEGIN
    DECLARE v_payment_status VARCHAR(20);
    DECLARE v_order_status VARCHAR(20);
    DECLARE v_agent_verified BOOLEAN;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_msg = 'Shipment dispatch failed; transaction rolled back.';
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT Order_Status INTO v_order_status
    FROM Orders WHERE Order_ID = p_order_id FOR UPDATE;

    SELECT Payment_Status INTO v_payment_status
    FROM Payment WHERE Order_ID = p_order_id;

    IF v_order_status IS NULL OR v_payment_status IS NULL OR v_payment_status <> 'Success' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot dispatch shipment: order must have Payment_Status = Success.';
    END IF;

    IF v_order_status <> 'Paid' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order must be in Paid status before dispatching.';
    END IF;

    SELECT Is_Verified INTO v_agent_verified
    FROM DeliveryAgent WHERE Agent_ID = p_agent_id;

    IF v_agent_verified IS NULL OR v_agent_verified = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Assigned DeliveryAgent does not exist or is not verified.';
    END IF;

    INSERT INTO Shipment
        (Shipment_ID, Order_ID, Agent_ID, Courier_Name, Tracking_Number,
         Dispatch_Date, Expected_Delivery_Date, Actual_Delivery_Date, Shipment_Status)
    VALUES
        (p_shipment_id, p_order_id, p_agent_id, p_courier_name, p_tracking_number,
         CURDATE(), DATE_ADD(CURDATE(), INTERVAL p_expected_days DAY), NULL, 'Dispatched');

    UPDATE Orders SET Order_Status = 'Shipped' WHERE Order_ID = p_order_id;

    SET p_status_msg = CONCAT('Shipment ', p_shipment_id, ' dispatched via ', p_courier_name);
    COMMIT;
END $$

-- ===== FUNCTION 1: order payable amount with coupon =====
DROP FUNCTION IF EXISTS fn_calculate_order_payable $$
CREATE FUNCTION fn_calculate_order_payable(p_order_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_subtotal DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_coupon_code VARCHAR(40);
    DECLARE v_disc_type VARCHAR(15);
    DECLARE v_disc_val DECIMAL(10,2);
    DECLARE v_min_order DECIMAL(12,2);
    DECLARE v_discount DECIMAL(12,2) DEFAULT 0.00;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RETURN 0.00;
    END;

    IF p_order_id IS NULL OR p_order_id <= 0 THEN
        RETURN 0.00;
    END IF;

    SELECT COALESCE(SUM(Quantity * Unit_Price_At_Purchase), 0.00)
    INTO v_subtotal FROM OrderItem WHERE Order_ID = p_order_id;

    SELECT Coupon_Code INTO v_coupon_code FROM Orders WHERE Order_ID = p_order_id;

    IF v_coupon_code IS NOT NULL THEN
        SELECT Discount_Type, Discount_Value, Min_Order_Value
        INTO v_disc_type, v_disc_val, v_min_order
        FROM Coupon WHERE Coupon_Code = v_coupon_code;

        IF v_disc_type IS NOT NULL AND v_subtotal >= v_min_order THEN
            IF v_disc_type = 'Flat' THEN
                SET v_discount = v_disc_val;
            ELSEIF v_disc_type = 'Percentage' THEN
                SET v_discount = ROUND(v_subtotal * (v_disc_val / 100), 2);
            END IF;
        END IF;
    END IF;

    RETURN GREATEST(v_subtotal - v_discount, 0.00);
END $$

-- ===== FUNCTION 2: loyalty points =====
DROP FUNCTION IF EXISTS fn_customer_loyalty_points $$
CREATE FUNCTION fn_customer_loyalty_points(p_customer_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_delivered_spend DECIMAL(12,2) DEFAULT 0.00;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RETURN 0;
    END;

    IF p_customer_id IS NULL OR p_customer_id <= 0 THEN
        RETURN 0;
    END IF;

    SELECT COALESCE(SUM(oi.Quantity * oi.Unit_Price_At_Purchase), 0.00)
    INTO v_delivered_spend
    FROM Orders o
    INNER JOIN OrderItem oi ON o.Order_ID = oi.Order_ID
    WHERE o.Customer_ID = p_customer_id AND o.Order_Status = 'Delivered';

    RETURN FLOOR(v_delivered_spend / 100);
END $$

-- ===== TRIGGER 1: verified agent needed to dispatch =====
DROP TRIGGER IF EXISTS trg_shipment_before_update_dispatch $$
CREATE TRIGGER trg_shipment_before_update_dispatch
BEFORE UPDATE ON Shipment
FOR EACH ROW
BEGIN
    DECLARE v_is_verified BOOLEAN DEFAULT FALSE;

    IF NEW.Shipment_Status IN ('Dispatched', 'Out-for-Delivery', 'Delivered') THEN
        IF NEW.Agent_ID IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Business Rule 18 Violation: Cannot dispatch shipment without an assigned DeliveryAgent.';
        END IF;

        SELECT Is_Verified INTO v_is_verified
        FROM DeliveryAgent WHERE Agent_ID = NEW.Agent_ID;

        IF v_is_verified IS NULL OR v_is_verified = FALSE THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Business Rule 18 Violation: Assigned DeliveryAgent is not verified.';
        END IF;
    END IF;
END $$

-- ===== TRIGGER 2: audit order status changes =====
DROP TRIGGER IF EXISTS trg_orders_after_update_audit $$
CREATE TRIGGER trg_orders_after_update_audit
AFTER UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF OLD.Order_Status <> NEW.Order_Status THEN
        INSERT INTO ShopEase_Audit_Log (Entity_Name, Entity_Key, Action_Type, Details)
        VALUES ('Orders', CAST(NEW.Order_ID AS CHAR), 'ORDER_STATUS_CHANGE',
                CONCAT('Order ', NEW.Order_ID, ' transitioned from ',
                       OLD.Order_Status, ' to ', NEW.Order_Status));
    END IF;
END $$

DELIMITER ;

-- Done. Verify:
SHOW TABLES;
