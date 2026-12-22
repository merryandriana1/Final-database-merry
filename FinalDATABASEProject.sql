-- ============================================================
-- TECHMART E-COMMERCE DATABASE MANAGEMENT SYSTEM
-- ============================================================


-- PHASE 1: DATABASE CREATION
-- ============================================================

CREATE DATABASE ecommerce_db_final
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE ecommerce_db_final;

SELECT DATABASE() AS current_database;

SELECT VERSION() AS mysql_version;


-- ============================================================
-- PHASE 2: CREATE ALL EIGHT TABLES
-- ============================================================


-- ============================================================
-- TABLE 1: CUSTOMERS
-- ============================================================

CREATE TABLE customers (

    customer_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    first_name VARCHAR(50) NOT NULL,

    last_name VARCHAR(50) NOT NULL,

    email VARCHAR(150) NOT NULL UNIQUE,

    phone VARCHAR(25),

    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    customer_status ENUM(
        'active',
        'inactive',
        'suspended'
    ) NOT NULL DEFAULT 'active'

) ENGINE = InnoDB;


-- ============================================================
-- TABLE 2: ADDRESSES
-- ============================================================

CREATE TABLE addresses (

    address_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    customer_id BIGINT UNSIGNED NOT NULL,

    recipient_name VARCHAR(100) NOT NULL,

    phone VARCHAR(25) NOT NULL,

    address_line1 VARCHAR(200) NOT NULL,

    address_line2 VARCHAR(200),

    city VARCHAR(100) NOT NULL,

    state_province VARCHAR(100) NOT NULL,

    postal_code VARCHAR(15) NOT NULL,

    country VARCHAR(80) NOT NULL,

    is_default BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_addresses_customers
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT uq_address_customer
        UNIQUE (address_id, customer_id),

    CONSTRAINT chk_default_address
        CHECK (is_default IN (0, 1))

) ENGINE = InnoDB;


-- ============================================================
-- TABLE 3: CATEGORIES
-- ============================================================

CREATE TABLE categories (

    category_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    category_name VARCHAR(100) NOT NULL UNIQUE,

    description TEXT,

    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP

) ENGINE = InnoDB;


-- ============================================================
-- TABLE 4: PRODUCTS
-- ============================================================

CREATE TABLE products (

    product_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    category_id BIGINT UNSIGNED NOT NULL,

    sku VARCHAR(50) NOT NULL UNIQUE,

    product_name VARCHAR(150) NOT NULL,

    description TEXT,

    price DECIMAL(12,2) NOT NULL,

    stock_quantity INT UNSIGNED NOT NULL DEFAULT 0,

    product_status ENUM(
        'active',
        'inactive',
        'discontinued'
    ) NOT NULL DEFAULT 'active',

    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_products_categories
        FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT chk_product_price
        CHECK (price > 0)

) ENGINE = InnoDB;


-- ============================================================
-- TABLE 5: ORDERS
-- ============================================================

CREATE TABLE orders (

    order_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    order_number VARCHAR(40) NOT NULL UNIQUE,

    customer_id BIGINT UNSIGNED NOT NULL,

    shipping_address_id BIGINT UNSIGNED NOT NULL,

    order_date DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    order_status ENUM(
        'pending',
        'processing',
        'shipped',
        'delivered',
        'cancelled'
    ) NOT NULL DEFAULT 'pending',

    subtotal DECIMAL(12,2) NOT NULL,

    discount_amount DECIMAL(12,2)
        NOT NULL DEFAULT 0.00,

    shipping_fee DECIMAL(12,2)
        NOT NULL DEFAULT 0.00,

    total_amount DECIMAL(12,2) NOT NULL,

    notes TEXT,

    CONSTRAINT fk_orders_customers
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT fk_orders_customer_address
        FOREIGN KEY (
            shipping_address_id,
            customer_id
        )
        REFERENCES addresses(
            address_id,
            customer_id
        )
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT chk_order_subtotal
        CHECK (subtotal >= 0),

    CONSTRAINT chk_order_discount
        CHECK (
            discount_amount >= 0
            AND discount_amount <= subtotal
        ),

    CONSTRAINT chk_order_shipping
        CHECK (shipping_fee >= 0),

    CONSTRAINT chk_order_total
        CHECK (
            total_amount >= 0
            AND total_amount =
                subtotal - discount_amount + shipping_fee
        )

) ENGINE = InnoDB;


-- ============================================================
-- TABLE 6: ORDER ITEMS
-- ============================================================

CREATE TABLE order_items (

    order_item_id BIGINT UNSIGNED
        AUTO_INCREMENT PRIMARY KEY,

    order_id BIGINT UNSIGNED NOT NULL,

    product_id BIGINT UNSIGNED NOT NULL,

    quantity INT NOT NULL,

    unit_price DECIMAL(12,2) NOT NULL,

    line_total DECIMAL(12,2)
        GENERATED ALWAYS AS (
            quantity * unit_price
        ) STORED,

    CONSTRAINT fk_order_items_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT fk_order_items_products
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT uq_order_product
        UNIQUE (order_id, product_id),

    CONSTRAINT chk_item_quantity
        CHECK (quantity > 0),

    CONSTRAINT chk_item_price
        CHECK (unit_price > 0)

) ENGINE = InnoDB;


-- ============================================================
-- TABLE 7: PAYMENTS
-- ============================================================

CREATE TABLE payments (

    payment_id BIGINT UNSIGNED
        AUTO_INCREMENT PRIMARY KEY,

    order_id BIGINT UNSIGNED NOT NULL,

    payment_method ENUM(
        'credit_card',
        'debit_card',
        'bank_transfer',
        'e_wallet',
        'cash_on_delivery'
    ) NOT NULL,

    payment_status ENUM(
        'pending',
        'paid',
        'failed',
        'refunded'
    ) NOT NULL DEFAULT 'pending',

    amount DECIMAL(12,2) NOT NULL,

    transaction_reference VARCHAR(100) UNIQUE,

    paid_at DATETIME,

    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payments_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT chk_payment_amount
        CHECK (amount >= 0),

    CONSTRAINT chk_paid_timestamp
        CHECK (
            payment_status <> 'paid'
            OR paid_at IS NOT NULL
        )

) ENGINE = InnoDB;


-- ============================================================
-- TABLE 8: SHIPMENTS
-- ============================================================

CREATE TABLE shipments (

    shipment_id BIGINT UNSIGNED
        AUTO_INCREMENT PRIMARY KEY,

    order_id BIGINT UNSIGNED NOT NULL,

    courier VARCHAR(100) NOT NULL,

    tracking_number VARCHAR(100) NOT NULL UNIQUE,

    shipment_status ENUM(
        'pending',
        'shipped',
        'in_transit',
        'delivered',
        'returned'
    ) NOT NULL DEFAULT 'pending',

    shipped_at DATETIME,

    delivered_at DATETIME,

    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_shipments_orders
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT chk_shipment_dates
        CHECK (
            delivered_at IS NULL
            OR (
                shipped_at IS NOT NULL
                AND delivered_at >= shipped_at
            )
        ),

    CONSTRAINT chk_delivered_timestamp
        CHECK (
            shipment_status <> 'delivered'
            OR delivered_at IS NOT NULL
        )

) ENGINE = InnoDB;


-- ============================================================
-- VERIFY TABLE CREATION
-- ============================================================

SHOW TABLES;

DESCRIBE customers;
DESCRIBE addresses;
DESCRIBE categories;
DESCRIBE products;
DESCRIBE orders;
DESCRIBE order_items;
DESCRIBE payments;
DESCRIBE shipments;


-- ============================================================
-- PHASE 3: INSERT INITIAL MASTER DATA
-- ============================================================


-- ============================================================
-- 3.1 INSERT 10 CUSTOMERS
-- ============================================================

INSERT INTO customers (
    first_name,
    last_name,
    email,
    phone,
    customer_status
)
VALUES
('John','Smith','john.smith@example.com','081200000001','active'),
('Emily','Johnson','emily.j@example.com','081200000002','active'),
('Michael','Brown','michael.b@example.com','081200000003','active'),
('Sophia','Davis','sophia.d@example.com','081200000004','active'),
('Daniel','Wilson','daniel.w@example.com','081200000005','active'),
('Olivia','Taylor','olivia.t@example.com','081200000006','active'),
('David','Anderson','david.a@example.com','081200000007','active'),
('Emma','Thomas','emma.t@example.com','081200000008','active'),
('James','Martin','james.m@example.com','081200000009','active'),
('Isabella','Lee','isabella.l@example.com','081200000010','active');


-- ============================================================
-- 3.2 INSERT 10 ADDRESSES
-- ============================================================

INSERT INTO addresses (
    customer_id,
    recipient_name,
    phone,
    address_line1,
    city,
    state_province,
    postal_code,
    country,
    is_default
)
VALUES
(1,'John Smith','081200000001',
'Jl. Sudirman No. 10','Jakarta','DKI Jakarta',
'10220','Indonesia',1),

(2,'Emily Johnson','081200000002',
'Jl. Asia Afrika No. 25','Bandung','West Java',
'40111','Indonesia',1),

(3,'Michael Brown','081200000003',
'Jl. Pemuda No. 15','Surabaya','East Java',
'60271','Indonesia',1),

(4,'Sophia Davis','081200000004',
'Jl. Malioboro No. 8','Yogyakarta','Yogyakarta',
'55271','Indonesia',1),

(5,'Daniel Wilson','081200000005',
'Jl. Diponegoro No. 40','Semarang','Central Java',
'50241','Indonesia',1),

(6,'Olivia Taylor','081200000006',
'Jl. Gatot Subroto No. 12','Medan','North Sumatra',
'20112','Indonesia',1),

(7,'David Anderson','081200000007',
'Jl. Ahmad Yani No. 30','Malang','East Java',
'65125','Indonesia',1),

(8,'Emma Thomas','081200000008',
'Jl. Teuku Umar No. 20','Denpasar','Bali',
'80114','Indonesia',1),

(9,'James Martin','081200000009',
'Jl. Veteran No. 45','Makassar','South Sulawesi',
'90132','Indonesia',1),

(10,'Isabella Lee','081200000010',
'Jl. Merdeka No. 5','Bogor','West Java',
'16111','Indonesia',1);


-- ============================================================
-- 3.3 INSERT FIVE PRODUCT CATEGORIES
-- ============================================================

INSERT INTO categories (
    category_name,
    description
)
VALUES
('Smartphones',
'Mobile phones and smart communication devices'),

('Laptops',
'Portable computers for business and education'),

('Accessories',
'Computer and mobile accessories'),

('Audio Devices',
'Headphones, earphones and speakers'),

('Wearables',
'Smart watches and fitness tracking devices');


-- ============================================================
-- 3.4 INSERT 20 PRODUCTS
-- SAMPLE PRICES IN USD
-- ============================================================

INSERT INTO products (
    category_id,
    sku,
    product_name,
    description,
    price,
    stock_quantity
)
VALUES

(1,'SP001','Apple iPhone 15',
'128 GB smartphone',799.00,500),

(1,'SP002','Samsung Galaxy S24',
'Android flagship smartphone',749.00,500),

(1,'SP003','Xiaomi Redmi Note 13',
'Mid-range smartphone',249.00,500),

(1,'SP004','Google Pixel 8',
'Android smartphone',699.00,500),

(2,'LP001','MacBook Air M3',
'13-inch business laptop',1099.00,500),

(2,'LP002','ASUS Zenbook 14',
'Lightweight productivity laptop',899.00,500),

(2,'LP003','Lenovo ThinkPad E14',
'Professional laptop',849.00,500),

(2,'LP004','Acer Aspire 5',
'General-purpose laptop',599.00,500),

(3,'AC001','Logitech Wireless Mouse',
'Wireless optical mouse',29.99,500),

(3,'AC002','Mechanical Keyboard',
'USB mechanical keyboard',79.99,500),

(3,'AC003','USB-C Cable',
'Fast charging cable',12.99,500),

(3,'AC004','Laptop Stand',
'Adjustable aluminium stand',35.00,500),

(4,'AU001','Apple AirPods Pro',
'Wireless noise-cancelling earphones',249.00,500),

(4,'AU002','Sony WH-1000XM5',
'Noise-cancelling headphones',349.00,500),

(4,'AU003','JBL Flip 6',
'Portable Bluetooth speaker',129.00,500),

(4,'AU004','Samsung Galaxy Buds',
'Wireless earbuds',149.00,500),

(5,'WR001','Apple Watch Series 9',
'Smartwatch with health tracking',399.00,500),

(5,'WR002','Samsung Galaxy Watch 6',
'Android smartwatch',299.00,500),

(5,'WR003','Xiaomi Smart Band 8',
'Fitness tracking band',49.00,500),

(5,'WR004','Garmin Venu 3',
'GPS fitness smartwatch',449.00,500);


-- ============================================================
-- VERIFY INITIAL MASTER DATA
-- ============================================================

SELECT * FROM customers;
SELECT * FROM addresses;
SELECT * FROM categories;
SELECT * FROM products;


-- ============================================================
-- PHASE 4: AUTOMATIC INVENTORY AND PAYMENT TRIGGERS
-- ============================================================

DELIMITER $$


-- ============================================================
-- TRIGGER 1: BEFORE INSERT ON ORDER ITEMS
-- AUTOMATIC STOCK DEDUCTION
-- ============================================================

CREATE TRIGGER trg_order_items_before_insert
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN

    DECLARE v_status VARCHAR(20);

    IF NEW.quantity IS NULL OR NEW.quantity <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be positive';

    END IF;

    SELECT order_status
    INTO v_status
    FROM orders
    WHERE order_id = NEW.order_id
    FOR UPDATE;

    IF v_status IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Order does not exist';

    END IF;

    IF v_status <> 'pending' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only pending orders can receive items';

    END IF;

    UPDATE products
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE product_id = NEW.product_id
      AND product_status = 'active'
      AND stock_quantity >= NEW.quantity;

    IF ROW_COUNT() = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Insufficient stock or inactive product';

    END IF;

END$$


-- ============================================================
-- TRIGGER 2: BEFORE UPDATE ON ORDER ITEMS
-- ADJUST INVENTORY WHEN QUANTITY OR PRODUCT CHANGES
-- ============================================================

CREATE TRIGGER trg_order_items_before_update
BEFORE UPDATE ON order_items
FOR EACH ROW
BEGIN

    DECLARE v_status VARCHAR(20);

    IF NEW.quantity IS NULL OR NEW.quantity <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be positive';

    END IF;

    IF NEW.order_id <> OLD.order_id THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Changing the order ID is prohibited';

    END IF;

    SELECT order_status
    INTO v_status
    FROM orders
    WHERE order_id = OLD.order_id
    FOR UPDATE;

    IF v_status <> 'pending' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only pending orders can be edited';

    END IF;

    IF OLD.product_id = NEW.product_id THEN

        IF NEW.quantity > OLD.quantity THEN

            UPDATE products
            SET stock_quantity =
                stock_quantity -
                (NEW.quantity - OLD.quantity)
            WHERE product_id = NEW.product_id
              AND product_status = 'active'
              AND stock_quantity >=
                  (NEW.quantity - OLD.quantity);

            IF ROW_COUNT() = 0 THEN

                SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT =
                'Insufficient stock for quantity increase';

            END IF;

        ELSEIF NEW.quantity < OLD.quantity THEN

            UPDATE products
            SET stock_quantity =
                stock_quantity +
                (OLD.quantity - NEW.quantity)
            WHERE product_id = OLD.product_id;

        END IF;

    ELSE

        UPDATE products
        SET stock_quantity =
            stock_quantity + OLD.quantity
        WHERE product_id = OLD.product_id;

        UPDATE products
        SET stock_quantity =
            stock_quantity - NEW.quantity
        WHERE product_id = NEW.product_id
          AND product_status = 'active'
          AND stock_quantity >= NEW.quantity;

        IF ROW_COUNT() = 0 THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
            'Insufficient stock for replacement product';

        END IF;

    END IF;

END$$


-- ============================================================
-- TRIGGER 3: AFTER DELETE ON ORDER ITEMS
-- RESTORE INVENTORY
-- ============================================================

CREATE TRIGGER trg_order_items_after_delete
AFTER DELETE ON order_items
FOR EACH ROW
BEGIN

    DECLARE v_status VARCHAR(20);

    SELECT order_status
    INTO v_status
    FROM orders
    WHERE order_id = OLD.order_id
    FOR UPDATE;

    IF v_status <> 'pending' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Only pending order items can be deleted';

    END IF;

    UPDATE products
    SET stock_quantity =
        stock_quantity + OLD.quantity
    WHERE product_id = OLD.product_id;

END$$


-- ============================================================
-- TRIGGER 4: BEFORE INSERT ON PAYMENTS
-- VALIDATE PAYMENT AMOUNT
-- ============================================================

CREATE TRIGGER trg_payments_before_insert
BEFORE INSERT ON payments
FOR EACH ROW
BEGIN

    DECLARE v_order_total DECIMAL(12,2);

    SELECT total_amount
    INTO v_order_total
    FROM orders
    WHERE order_id = NEW.order_id
    FOR UPDATE;

    IF v_order_total IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Referenced order does not exist';

    END IF;

    IF NEW.amount IS NULL
       OR NEW.amount <> v_order_total THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Payment amount must equal order total';

    END IF;

END$$


-- ============================================================
-- TRIGGER 5: BEFORE UPDATE ON PAYMENTS
-- VALIDATE UPDATED PAYMENT AMOUNT
-- ============================================================

CREATE TRIGGER trg_payments_before_update
BEFORE UPDATE ON payments
FOR EACH ROW
BEGIN

    DECLARE v_order_total DECIMAL(12,2);

    IF NEW.order_id <> OLD.order_id THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Changing payment order ID is prohibited';

    END IF;

    SELECT total_amount
    INTO v_order_total
    FROM orders
    WHERE order_id = NEW.order_id
    FOR UPDATE;

    IF v_order_total IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Referenced order does not exist';

    END IF;

    IF NEW.amount IS NULL
       OR NEW.amount <> v_order_total THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Updated payment amount does not match order total';

    END IF;

END$$

DELIMITER ;


-- ============================================================
-- VERIFY ALL FIVE TRIGGERS
-- ============================================================

SHOW TRIGGERS FROM ecommerce_db_final;


-- ============================================================
-- PHASE 5: STORED PROCEDURES
-- ============================================================

DELIMITER $$


-- ============================================================
-- PROCEDURE 1: CREATE A NEW ORDER
-- ============================================================

CREATE PROCEDURE sp_create_techmart_order_v1(

    IN p_customer_id BIGINT UNSIGNED,

    IN p_address_id BIGINT UNSIGNED,

    IN p_product_id BIGINT UNSIGNED,

    IN p_quantity INT,

    IN p_discount DECIMAL(12,2),

    IN p_shipping_fee DECIMAL(12,2),

    IN p_payment_method VARCHAR(30)

)
BEGIN

    DECLARE v_price DECIMAL(12,2);

    DECLARE v_subtotal DECIMAL(12,2);

    DECLARE v_total DECIMAL(12,2);

    DECLARE v_stock INT UNSIGNED;

    DECLARE v_order_id BIGINT UNSIGNED;

    DECLARE v_order_number VARCHAR(40);

    DECLARE v_count INT DEFAULT 0;

    DECLARE v_product_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN

        ROLLBACK;

        SET @last_techmart_order_id = NULL;

        RESIGNAL;

    END;

    SET @last_techmart_order_id = NULL;

    START TRANSACTION;


    -- Validate input

    IF p_customer_id IS NULL
       OR p_address_id IS NULL
       OR p_product_id IS NULL
       OR p_quantity IS NULL
       OR p_quantity <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid order input';

    END IF;


    -- Validate discount and shipping fee

    IF p_discount IS NULL
       OR p_shipping_fee IS NULL
       OR p_discount < 0
       OR p_shipping_fee < 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Invalid discount or shipping fee';

    END IF;


    -- Validate payment method

    IF p_payment_method IS NULL
       OR p_payment_method NOT IN (

            'credit_card',
            'debit_card',
            'bank_transfer',
            'e_wallet',
            'cash_on_delivery'

       ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid payment method';

    END IF;


    -- Validate customer

    SELECT COUNT(*)
    INTO v_count
    FROM customers
    WHERE customer_id = p_customer_id
      AND customer_status = 'active';

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Customer does not exist or is inactive';

    END IF;


    -- Validate shipping address

    SELECT COUNT(*)
    INTO v_count
    FROM addresses
    WHERE address_id = p_address_id
      AND customer_id = p_customer_id;

    IF v_count = 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Invalid customer shipping address';

    END IF;


    -- Lock product during transaction

    SELECT
        price,
        stock_quantity,
        product_status
    INTO
        v_price,
        v_stock,
        v_product_status
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;


    -- Validate product existence

    IF v_product_status IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product does not exist';

    END IF;


    -- Validate product status

    IF v_product_status <> 'active' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Product is inactive';

    END IF;


    -- Validate available stock

    IF v_stock < p_quantity THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient product stock';

    END IF;


    -- Calculate financial values

    SET v_subtotal = v_price * p_quantity;

    IF p_discount > v_subtotal THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Discount exceeds subtotal';

    END IF;

    SET v_total =
        v_subtotal - p_discount + p_shipping_fee;


    -- Generate unique order number

    SET v_order_number = CONCAT(
        'TM',
        UPPER(REPLACE(UUID(), '-', ''))
    );


    -- Insert order header

    INSERT INTO orders (
        order_number,
        customer_id,
        shipping_address_id,
        order_status,
        subtotal,
        discount_amount,
        shipping_fee,
        total_amount,
        notes
    )
    VALUES (
        v_order_number,
        p_customer_id,
        p_address_id,
        'pending',
        v_subtotal,
        p_discount,
        p_shipping_fee,
        v_total,
        'Created using TechMart stored procedure'
    );

    SET v_order_id = LAST_INSERT_ID();


    -- Insert order line
    -- Inventory is deducted automatically by Trigger 1

    INSERT INTO order_items (
        order_id,
        product_id,
        quantity,
        unit_price
    )
    VALUES (
        v_order_id,
        p_product_id,
        p_quantity,
        v_price
    );


    -- Create pending payment record

    INSERT INTO payments (
        order_id,
        payment_method,
        payment_status,
        amount
    )
    VALUES (
        v_order_id,
        p_payment_method,
        'pending',
        v_total
    );


    COMMIT;

    SET @last_techmart_order_id = v_order_id;


    -- Display newly created order

    SELECT
        o.order_id,
        o.order_number,
        o.customer_id,
        o.order_status,
        o.subtotal,
        o.discount_amount,
        o.shipping_fee,
        o.total_amount,
        p.payment_method,
        p.payment_status
    FROM orders o
    JOIN payments p
        ON o.order_id = p.order_id
    WHERE o.order_id = v_order_id;

END$$


-- ============================================================
-- PROCEDURE 2: DATABASE CONSISTENCY AUDIT
-- ============================================================

CREATE PROCEDURE sp_audit_techmart_consistency()
BEGIN


    -- Audit 1: Order subtotal and total

    SELECT
        o.order_id,
        o.order_number,
        o.subtotal,
        COALESCE(SUM(oi.line_total), 0)
            AS calculated_subtotal,
        o.total_amount,
        (
            o.subtotal
            - o.discount_amount
            + o.shipping_fee
        ) AS calculated_total
    FROM orders o
    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        o.order_id,
        o.order_number,
        o.subtotal,
        o.discount_amount,
        o.shipping_fee,
        o.total_amount
    HAVING
        COUNT(oi.order_item_id) = 0
        OR o.subtotal <> COALESCE(SUM(oi.line_total), 0)
        OR o.total_amount <>
           (
               o.subtotal
               - o.discount_amount
               + o.shipping_fee
           );


    -- Audit 2: Payment amount consistency

    SELECT
        o.order_id,
        o.order_number,
        o.total_amount,
        p.amount AS payment_amount,
        p.payment_status
    FROM orders o
    JOIN payments p
        ON o.order_id = p.order_id
    WHERE o.total_amount <> p.amount;


    -- Audit 3: Orders without payment records

    SELECT
        o.order_id,
        o.order_number,
        o.total_amount
    FROM orders o
    LEFT JOIN payments p
        ON o.order_id = p.order_id
    WHERE p.payment_id IS NULL;


    -- Audit 4: Order and payment status consistency

    SELECT
        o.order_number,
        o.order_status,
        p.payment_status
    FROM orders o
    JOIN payments p
        ON o.order_id = p.order_id
    WHERE

        (
            o.order_status IN (
                'processing',
                'shipped',
                'delivered'
            )
            AND p.payment_status <> 'paid'
        )

        OR

        (
            o.order_status = 'cancelled'
            AND p.payment_status NOT IN (
                'failed',
                'refunded'
            )
        )

        OR

        (
            o.order_status = 'pending'
            AND p.payment_status <> 'pending'
        );


    -- Audit 5: Invalid customer addresses

    SELECT
        o.order_id,
        o.customer_id,
        o.shipping_address_id,
        a.customer_id AS address_owner
    FROM orders o
    JOIN addresses a
        ON o.shipping_address_id = a.address_id
    WHERE o.customer_id <> a.customer_id;


    -- Audit 6: Shipment consistency

    SELECT
        o.order_id,
        o.order_number,
        o.order_status,
        s.shipment_status
    FROM orders o
    LEFT JOIN shipments s
        ON o.order_id = s.order_id
    WHERE

        (
            o.order_status = 'delivered'
            AND (
                s.shipment_id IS NULL
                OR s.shipment_status <> 'delivered'
            )
        )

        OR

        (
            o.order_status = 'shipped'
            AND (
                s.shipment_id IS NULL
                OR s.shipment_status NOT IN (
                    'shipped',
                    'in_transit'
                )
            )
        )

        OR

        (
            o.order_status IN ('pending', 'cancelled')
            AND s.shipment_id IS NOT NULL
        );


    -- Audit 7: Duplicate successful payments

    SELECT
        order_id,
        COUNT(*) AS successful_payments
    FROM payments
    WHERE payment_status = 'paid'
    GROUP BY order_id
    HAVING COUNT(*) > 1;

END$$

DELIMITER ;


-- ============================================================
-- VERIFY STORED PROCEDURES
-- ============================================================

SHOW PROCEDURE STATUS
WHERE Db = 'ecommerce_db_final';


-- ============================================================
-- PHASE 6: EXPANDED DATA GENERATION
-- ============================================================
-- Generate 999 orders.
-- One additional order will be created through the permanent
-- order procedure, bringing the final total to 1,000.
-- The temporary generator routine is removed after use.
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_generate_techmart_demo_data()
BEGIN

    DECLARE i INT DEFAULT 1;

    DECLARE v_customer_id BIGINT UNSIGNED;

    DECLARE v_address_id BIGINT UNSIGNED;

    DECLARE v_product_id BIGINT UNSIGNED;

    DECLARE v_second_product BIGINT UNSIGNED;

    DECLARE v_order_id BIGINT UNSIGNED;

    DECLARE v_quantity INT;

    DECLARE v_price DECIMAL(12,2);

    DECLARE v_second_price DECIMAL(12,2);

    DECLARE v_subtotal DECIMAL(12,2);

    DECLARE v_discount DECIMAL(12,2);

    DECLARE v_shipping DECIMAL(12,2);

    DECLARE v_total DECIMAL(12,2);

    DECLARE v_order_status VARCHAR(20);

    DECLARE v_payment_status VARCHAR(20);

    DECLARE v_payment_method VARCHAR(30);

    DECLARE v_order_date DATETIME;

    DECLARE v_courier VARCHAR(50);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN

        ROLLBACK;

        RESIGNAL;

    END;

    START TRANSACTION;

    WHILE i <= 999 DO


        -- Select customer and matching address

        SET v_customer_id = MOD(i - 1, 10) + 1;

        SET v_address_id = v_customer_id;


        -- Select product and quantity

        SET v_product_id = MOD(i - 1, 20) + 1;

        SET v_quantity = MOD(i, 3) + 1;

        SELECT price
        INTO v_price
        FROM products
        WHERE product_id = v_product_id;


        -- Add a second product to selected orders

        SET v_second_product = MOD(v_product_id + 4, 20) + 1;

        SET v_second_price = 0;

        IF MOD(i, 3) = 0 THEN

            SELECT price
            INTO v_second_price
            FROM products
            WHERE product_id = v_second_product;

        END IF;


        -- Calculate order amounts

        SET v_subtotal =
            (v_price * v_quantity) + v_second_price;

        SET v_discount =
            ROUND(v_subtotal * (MOD(i, 4) * 0.02), 2);

        SET v_shipping =
            CASE
                WHEN v_subtotal >= 500 THEN 0.00
                WHEN v_subtotal >= 100 THEN 5.00
                ELSE 10.00
            END;

        SET v_total =
            v_subtotal - v_discount + v_shipping;


        -- Generate historical order dates

        SET v_order_date =
            DATE_SUB(
                CURRENT_TIMESTAMP,
                INTERVAL (10 + MOD(i * 17, 330)) DAY
            );


        -- Generate order status

        SET v_order_status =
            CASE MOD(FLOOR((i - 1) / 10), 5)
                WHEN 0 THEN 'pending'
                WHEN 1 THEN 'processing'
                WHEN 2 THEN 'shipped'
                WHEN 3 THEN 'delivered'
                ELSE 'cancelled'
            END;


        -- Generate matching payment status

        SET v_payment_status =
            CASE
                WHEN v_order_status = 'pending'
                    THEN 'pending'

                WHEN v_order_status = 'cancelled'
                    THEN 'failed'

                ELSE 'paid'
            END;


        -- Select payment method

        SET v_payment_method =
            CASE MOD(i, 5)
                WHEN 0 THEN 'credit_card'
                WHEN 1 THEN 'debit_card'
                WHEN 2 THEN 'bank_transfer'
                WHEN 3 THEN 'e_wallet'
                ELSE 'cash_on_delivery'
            END;


        -- Select courier

        SET v_courier =
            CASE MOD(i, 4)
                WHEN 0 THEN 'JNE'
                WHEN 1 THEN 'J&T Express'
                WHEN 2 THEN 'SiCepat'
                ELSE 'DHL'
            END;


        -- Create pending order first

        INSERT INTO orders (
            order_number,
            customer_id,
            shipping_address_id,
            order_date,
            order_status,
            subtotal,
            discount_amount,
            shipping_fee,
            total_amount,
            notes
        )
        VALUES (
            CONCAT('TM-DEMO-', LPAD(i, 6, '0')),
            v_customer_id,
            v_address_id,
            v_order_date,
            'pending',
            v_subtotal,
            v_discount,
            v_shipping,
            v_total,
            'Generated TechMart sample transaction'
        );

        SET v_order_id = LAST_INSERT_ID();


        -- Insert first product

        INSERT INTO order_items (
            order_id,
            product_id,
            quantity,
            unit_price
        )
        VALUES (
            v_order_id,
            v_product_id,
            v_quantity,
            v_price
        );


        -- Insert second product where applicable

        IF MOD(i, 3) = 0 THEN

            INSERT INTO order_items (
                order_id,
                product_id,
                quantity,
                unit_price
            )
            VALUES (
                v_order_id,
                v_second_product,
                1,
                v_second_price
            );

        END IF;


        -- Restore reserved stock for cancelled demo orders
        -- Historical order lines are retained.

        IF v_order_status = 'cancelled' THEN

            UPDATE products
            SET stock_quantity =
                stock_quantity + v_quantity
            WHERE product_id = v_product_id;

            IF MOD(i, 3) = 0 THEN

                UPDATE products
                SET stock_quantity =
                    stock_quantity + 1
                WHERE product_id = v_second_product;

            END IF;

        END IF;


        -- Apply final order status

        UPDATE orders
        SET order_status = v_order_status
        WHERE order_id = v_order_id;


        -- Insert payment

        INSERT INTO payments (
            order_id,
            payment_method,
            payment_status,
            amount,
            transaction_reference,
            paid_at,
            created_at
        )
        VALUES (
            v_order_id,
            v_payment_method,
            v_payment_status,
            v_total,

            CASE
                WHEN v_payment_status = 'paid'
                THEN CONCAT('TXN-', LPAD(i, 8, '0'))
                ELSE NULL
            END,

            CASE
                WHEN v_payment_status = 'paid'
                THEN DATE_ADD(
                    v_order_date,
                    INTERVAL 15 MINUTE
                )
                ELSE NULL
            END,

            v_order_date
        );


        -- Insert shipment records for fulfilled orders

        IF v_order_status IN ('shipped', 'delivered') THEN

            INSERT INTO shipments (
                order_id,
                courier,
                tracking_number,
                shipment_status,
                shipped_at,
                delivered_at,
                created_at
            )
            VALUES (
                v_order_id,
                v_courier,
                CONCAT('TRK-', LPAD(i, 8, '0')),

                CASE
                    WHEN v_order_status = 'delivered'
                    THEN 'delivered'
                    ELSE 'in_transit'
                END,

                DATE_ADD(
                    v_order_date,
                    INTERVAL 1 DAY
                ),

                CASE
                    WHEN v_order_status = 'delivered'
                    THEN DATE_ADD(
                        v_order_date,
                        INTERVAL 4 DAY
                    )
                    ELSE NULL
                END,

                DATE_ADD(
                    v_order_date,
                    INTERVAL 1 DAY
                )
            );

        END IF;

        SET i = i + 1;

    END WHILE;

    COMMIT;

END$$

DELIMITER ;


-- Execute data generation

CALL sp_generate_techmart_demo_data();


-- Remove the temporary generation procedure
-- Keep only the two permanent project procedures

DROP PROCEDURE sp_generate_techmart_demo_data;


-- ============================================================
-- VERIFY EXPANDED DATA
-- ============================================================

SELECT COUNT(*) AS generated_orders
FROM orders;

SELECT COUNT(*) AS generated_order_items
FROM order_items;

SELECT COUNT(*) AS generated_payments
FROM payments;

SELECT COUNT(*) AS generated_shipments
FROM shipments;


-- ============================================================
-- PHASE 7: ADVANCED FEATURES AND TESTING
-- ============================================================


-- ============================================================
-- TEST 1: SUCCESSFUL ORDER CREATION AND STOCK DEDUCTION
-- ============================================================

SET @test_customer = 1;
SET @test_address = 1;
SET @test_product = 1;


-- Capture stock before order creation

SELECT stock_quantity
INTO @stock_before_order
FROM products
WHERE product_id = @test_product;


SELECT
    product_id,
    product_name,
    stock_quantity AS stock_before_order
FROM products
WHERE product_id = @test_product;


-- Create order number 1,000

CALL sp_create_techmart_order_v1(
    @test_customer,
    @test_address,
    @test_product,
    2,
    100.00,
    50.00,
    'credit_card'
);


-- Save exact order ID for subsequent tests

SET @test_order = @last_techmart_order_id;


-- Verify newly created order

SELECT *
FROM orders
WHERE order_id = @test_order;


-- Verify order items

SELECT *
FROM order_items
WHERE order_id = @test_order;


-- Verify payment

SELECT *
FROM payments
WHERE order_id = @test_order;


-- Verify inventory deduction

SELECT
    product_id,
    product_name,
    @stock_before_order AS original_stock,
    stock_quantity AS current_stock,
    @stock_before_order - stock_quantity
        AS deducted_quantity,

    CASE
        WHEN stock_quantity = @stock_before_order - 2
        THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM products
WHERE product_id = @test_product;


-- ============================================================
-- TEST 2: AUTOMATIC STOCK RESTORATION AFTER DELETE
-- ============================================================

SELECT order_item_id
INTO @test_item
FROM order_items
WHERE order_id = @test_order
  AND product_id = @test_product;


SELECT stock_quantity
INTO @stock_before_delete
FROM products
WHERE product_id = @test_product;


START TRANSACTION;


DELETE FROM order_items
WHERE order_item_id = @test_item;


-- Verify stock restoration

SELECT
    product_id,
    product_name,
    @stock_before_delete AS stock_before_delete,
    stock_quantity AS stock_after_delete,

    CASE
        WHEN stock_quantity = @stock_before_delete + 2
        THEN 'PASS'
        ELSE 'FAIL'
    END AS restoration_test

FROM products
WHERE product_id = @test_product;


-- Undo the test so the order remains complete

ROLLBACK;


-- Verify original order item still exists

SELECT *
FROM order_items
WHERE order_item_id = @test_item;


-- ============================================================
-- TEST 3: AUTOMATIC STOCK ADJUSTMENT AFTER UPDATE
-- ============================================================

SELECT stock_quantity
INTO @stock_before_update
FROM products
WHERE product_id = @test_product;


START TRANSACTION;


UPDATE order_items
SET quantity = quantity + 1
WHERE order_item_id = @test_item;


SELECT
    product_id,
    product_name,
    @stock_before_update AS stock_before_update,
    stock_quantity AS stock_after_update,

    CASE
        WHEN stock_quantity = @stock_before_update - 1
        THEN 'PASS'
        ELSE 'FAIL'
    END AS inventory_update_test

FROM products
WHERE product_id = @test_product;


-- Undo the test

ROLLBACK;


-- ============================================================
-- TEST 4: TRANSACTION ROLLBACK
-- ============================================================

SELECT stock_quantity
INTO @original_stock
FROM products
WHERE product_id = @test_product;


START TRANSACTION;


UPDATE products
SET stock_quantity = stock_quantity + 50
WHERE product_id = @test_product;


-- Stock temporarily increased

SELECT
    product_id,
    product_name,
    @original_stock AS original_stock,
    stock_quantity AS temporary_stock
FROM products
WHERE product_id = @test_product;


ROLLBACK;


-- Verify rollback

SELECT
    product_id,
    product_name,
    @original_stock AS original_stock,
    stock_quantity AS stock_after_rollback,

    CASE
        WHEN stock_quantity = @original_stock
        THEN 'PASS'
        ELSE 'FAIL'
    END AS rollback_test

FROM products
WHERE product_id = @test_product;


-- ============================================================
-- TEST 5: PAYMENT CONFIRMATION AND COMMIT
-- ============================================================

START TRANSACTION;


SELECT order_id
FROM orders
WHERE order_id = @test_order
FOR UPDATE;


UPDATE payments
SET
    payment_status = 'paid',
    transaction_reference = CONCAT(
        'TXN-TEST-',
        @test_order
    ),
    paid_at = CURRENT_TIMESTAMP
WHERE order_id = @test_order
  AND payment_status = 'pending';


UPDATE orders
SET order_status = 'processing'
WHERE order_id = @test_order
  AND order_status = 'pending'
  AND EXISTS (
        SELECT 1
        FROM payments
        WHERE payments.order_id = @test_order
          AND payment_status = 'paid'
  );


COMMIT;


-- Verify successful payment

SELECT
    o.order_number,
    o.order_status,
    p.payment_method,
    p.payment_status,
    p.amount,
    p.transaction_reference,
    p.paid_at
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
WHERE o.order_id = @test_order;


-- ============================================================
-- TEST 6: CREATE SHIPMENT
-- ============================================================

START TRANSACTION;


SELECT order_id
FROM orders
WHERE order_id = @test_order
FOR UPDATE;


INSERT INTO shipments (
    order_id,
    courier,
    tracking_number,
    shipment_status,
    shipped_at
)
SELECT
    o.order_id,
    'JNE',
    CONCAT('TRK-TEST-', o.order_id),
    'shipped',
    CURRENT_TIMESTAMP
FROM orders o
WHERE o.order_id = @test_order
  AND o.order_status = 'processing'
  AND EXISTS (
        SELECT 1
        FROM payments p
        WHERE p.order_id = o.order_id
          AND p.payment_status = 'paid'
  )
  AND NOT EXISTS (
        SELECT 1
        FROM shipments s
        WHERE s.order_id = o.order_id
  );


UPDATE orders
SET order_status = 'shipped'
WHERE order_id = @test_order
  AND order_status = 'processing'
  AND EXISTS (
        SELECT 1
        FROM shipments
        WHERE shipments.order_id = @test_order
          AND shipment_status = 'shipped'
  );


COMMIT;


-- Verify shipment creation

SELECT
    o.order_number,
    o.order_status,
    s.courier,
    s.tracking_number,
    s.shipment_status,
    s.shipped_at
FROM orders o
JOIN shipments s
    ON o.order_id = s.order_id
WHERE o.order_id = @test_order;


-- ============================================================
-- TEST 7: UPDATE SHIPMENT TO IN TRANSIT
-- ============================================================

START TRANSACTION;


UPDATE shipments
SET shipment_status = 'in_transit'
WHERE order_id = @test_order
  AND shipment_status = 'shipped';


COMMIT;


SELECT *
FROM shipments
WHERE order_id = @test_order;


-- ============================================================
-- TEST 8: COMPLETE DELIVERY
-- ============================================================

START TRANSACTION;


SELECT order_id
FROM orders
WHERE order_id = @test_order
FOR UPDATE;


UPDATE shipments
SET
    shipment_status = 'delivered',
    delivered_at = CURRENT_TIMESTAMP
WHERE order_id = @test_order
  AND shipment_status = 'in_transit';


UPDATE orders
SET order_status = 'delivered'
WHERE order_id = @test_order
  AND order_status = 'shipped'
  AND EXISTS (
        SELECT 1
        FROM shipments
        WHERE shipments.order_id = @test_order
          AND shipment_status = 'delivered'
  );


COMMIT;


-- Verify completed order lifecycle

SELECT
    o.order_number,
    o.order_status,
    p.payment_status,
    s.courier,
    s.tracking_number,
    s.shipment_status,
    s.shipped_at,
    s.delivered_at
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
JOIN shipments s
    ON o.order_id = s.order_id
WHERE o.order_id = @test_order;


-- ============================================================
-- TEST 9: INSUFFICIENT STOCK AND INVALID PAYMENT
-- EXPECTED ERRORS ARE CAUGHT AUTOMATICALLY
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_test_techmart_validation()
BEGIN

    DECLARE v_rejected INT DEFAULT 0;

    DECLARE v_before BIGINT;

    DECLARE v_after BIGINT;

    DECLARE v_available INT;

    DECLARE v_previous_stock INT;

    DECLARE v_current_stock INT;


    SELECT COUNT(*)
    INTO v_before
    FROM orders;


    SELECT stock_quantity
    INTO v_available
    FROM products
    WHERE product_id = 1;


    SET v_previous_stock = v_available;


    -- Attempt to order more units than available

    BEGIN

        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
        SET v_rejected = 1;

        CALL sp_create_techmart_order_v1(
            1,
            1,
            1,
            v_available + 1,
            0.00,
            5.00,
            'credit_card'
        );

    END;


    SELECT COUNT(*)
    INTO v_after
    FROM orders;


    SELECT stock_quantity
    INTO v_current_stock
    FROM products
    WHERE product_id = 1;


    SELECT
        'Insufficient stock protection' AS test_name,
        v_before AS orders_before,
        v_after AS orders_after,
        v_previous_stock AS stock_before,
        v_current_stock AS stock_after,

        CASE
            WHEN v_rejected = 1
             AND v_before = v_after
             AND v_previous_stock = v_current_stock
            THEN 'PASS'
            ELSE 'FAIL'
        END AS test_result;


    -- Invalid payment amount test

    SET v_rejected = 0;

    START TRANSACTION;

    BEGIN

        DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
        SET v_rejected = 1;

        UPDATE payments
        SET amount = amount + 1.00
        WHERE order_id = 1;

    END;

    ROLLBACK;


    SELECT
        'Invalid payment amount protection' AS test_name,

        CASE
            WHEN v_rejected = 1
            THEN 'PASS'
            ELSE 'FAIL'
        END AS test_result;

END$$

DELIMITER ;


CALL sp_test_techmart_validation();

DROP PROCEDURE sp_test_techmart_validation;


-- ============================================================
-- SECTION 8: INDEX CREATION AND OPTIMIZATION
-- ============================================================


-- Index 1: Customer surname search

CREATE INDEX idx_customers_last_name
ON customers(last_name);


-- Index 2: Customer order history

CREATE INDEX idx_orders_customer_date
ON orders(customer_id, order_date);


-- Index 3: Order status and date

CREATE INDEX idx_orders_status_date
ON orders(order_status, order_date);


-- Index 4: Category and product price

CREATE INDEX idx_products_category_price
ON products(category_id, price);


-- Index 5: Payment status and payment method

CREATE INDEX idx_payments_status_method
ON payments(payment_status, payment_method);


-- Index 6: Payment lookup by order

CREATE INDEX idx_payments_order_created
ON payments(order_id, created_at);


-- Index 7: Shipment tracking by status

CREATE INDEX idx_shipments_status
ON shipments(shipment_status);


-- ============================================================
-- VERIFY INDEXES
-- ============================================================

SHOW INDEX FROM customers;

SHOW INDEX FROM addresses;

SHOW INDEX FROM categories;

SHOW INDEX FROM products;

SHOW INDEX FROM orders;

SHOW INDEX FROM order_items;

SHOW INDEX FROM payments;

SHOW INDEX FROM shipments;


-- ============================================================
-- SECTION 9: CREATE DATABASE VIEW
-- ============================================================

CREATE VIEW vw_order_details AS

SELECT

    o.order_id,

    o.order_number,

    o.order_date,

    o.order_status,

    c.customer_id,

    CONCAT(
        c.first_name,
        ' ',
        c.last_name
    ) AS customer_name,

    c.email,

    a.city,

    a.country,

    p.product_id,

    p.product_name,

    cat.category_name,

    oi.quantity,

    oi.unit_price,

    oi.line_total,

    o.subtotal,

    o.discount_amount,

    o.shipping_fee,

    o.total_amount

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

JOIN addresses a
    ON o.shipping_address_id = a.address_id

JOIN order_items oi
    ON o.order_id = oi.order_id

JOIN products p
    ON oi.product_id = p.product_id

JOIN categories cat
    ON p.category_id = cat.category_id;


-- Verify view

SELECT *
FROM vw_order_details
ORDER BY order_id
LIMIT 30;


SHOW FULL TABLES
WHERE Table_type = 'VIEW';


-- ============================================================
-- SECTION 10: BASIC SQL QUERIES
-- ============================================================


-- Query 1: Display all customers

SELECT *
FROM customers;


-- Query 2: Display active customers

SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM customers
WHERE customer_status = 'active';


-- Query 3: Search customer by surname

SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM customers
WHERE last_name = 'Smith';


-- Query 4: Display all products

SELECT
    product_id,
    sku,
    product_name,
    price,
    stock_quantity
FROM products
ORDER BY price DESC;


-- Query 5: Products above 500 USD

SELECT
    product_name,
    price
FROM products
WHERE price > 500
ORDER BY price DESC;


-- Query 6: Products between 100 and 500 USD

SELECT
    product_name,
    price
FROM products
WHERE price BETWEEN 100 AND 500
ORDER BY price;


-- Query 7: Search products by keyword

SELECT
    product_id,
    product_name,
    price
FROM products
WHERE product_name LIKE '%Samsung%';


-- Query 8: Display latest orders

SELECT
    order_id,
    order_number,
    order_date,
    order_status,
    total_amount
FROM orders
ORDER BY order_date DESC
LIMIT 20;


-- ============================================================
-- SECTION 11: JOIN OPERATIONS
-- ============================================================


-- Query 9: Customer order history

SELECT
    o.order_number,

    CONCAT(
        c.first_name,
        ' ',
        c.last_name
    ) AS customer_name,

    o.order_date,
    o.order_status,
    o.total_amount

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC
LIMIT 30;


-- Query 10: Product and category details

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock_quantity
FROM products p
JOIN categories c
    ON p.category_id = c.category_id
ORDER BY c.category_name, p.price DESC;


-- Query 11: Complete order details

SELECT
    o.order_number,

    CONCAT(
        c.first_name,
        ' ',
        c.last_name
    ) AS customer_name,

    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.line_total,
    o.order_status

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

JOIN products p
    ON oi.product_id = p.product_id

ORDER BY o.order_id
LIMIT 40;


-- Query 12: Orders and payments

SELECT
    o.order_number,
    o.total_amount,
    p.payment_method,
    p.payment_status,
    p.amount,
    p.paid_at
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
ORDER BY o.order_id
LIMIT 30;


-- Query 13: Orders and shipment information

SELECT
    o.order_number,
    o.order_status,
    s.courier,
    s.tracking_number,
    s.shipment_status,
    s.shipped_at,
    s.delivered_at
FROM orders o
LEFT JOIN shipments s
    ON o.order_id = s.order_id
ORDER BY o.order_id
LIMIT 40;


-- Query 14: Customers and shipping addresses

SELECT
    c.customer_id,

    CONCAT(
        c.first_name,
        ' ',
        c.last_name
    ) AS customer_name,

    a.address_line1,
    a.city,
    a.state_province,
    a.postal_code,
    a.country

FROM customers c

LEFT JOIN addresses a
    ON c.customer_id = a.customer_id;


-- ============================================================
-- SECTION 12: AGGREGATE FUNCTIONS
-- ============================================================


-- Query 15: Total number of orders

SELECT COUNT(*) AS total_orders
FROM orders;


-- Query 16: Total value of paid payments

SELECT
    COUNT(*) AS paid_transactions,
    SUM(amount) AS total_paid_amount
FROM payments
WHERE payment_status = 'paid';


-- Query 17: Average paid order value

SELECT
    ROUND(AVG(total_amount), 2)
        AS average_order_value
FROM orders
WHERE order_status IN (
    'processing',
    'shipped',
    'delivered'
);


-- Query 18: Highest and lowest product prices

SELECT
    MAX(price) AS highest_price,
    MIN(price) AS lowest_price,
    ROUND(AVG(price), 2) AS average_price
FROM products;


-- Query 19: Order status distribution

SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS total_order_value
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- Query 20: Payment method distribution

SELECT
    payment_method,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_paid_amount
FROM payments
WHERE payment_status = 'paid'
GROUP BY payment_method
ORDER BY total_paid_amount DESC;


-- Query 21: Sales by product category

SELECT
    c.category_name,

    COUNT(DISTINCT o.order_id)
        AS total_orders,

    SUM(oi.quantity)
        AS units_sold,

    SUM(oi.line_total)
        AS product_sales_value

FROM categories c

JOIN products p
    ON p.category_id = c.category_id

JOIN order_items oi
    ON oi.product_id = p.product_id

JOIN orders o
    ON o.order_id = oi.order_id

WHERE o.order_status IN (
    'processing',
    'shipped',
    'delivered'
)

GROUP BY
    c.category_id,
    c.category_name

ORDER BY product_sales_value DESC;


-- Query 22: Best-selling products

SELECT
    p.product_id,
    p.product_name,

    SUM(oi.quantity)
        AS total_units_sold,

    SUM(oi.line_total)
        AS gross_product_sales

FROM products p

JOIN order_items oi
    ON p.product_id = oi.product_id

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status IN (
    'processing',
    'shipped',
    'delivered'
)

GROUP BY
    p.product_id,
    p.product_name

ORDER BY total_units_sold DESC
LIMIT 10;


-- Query 23: Monthly sales report

SELECT
    DATE_FORMAT(order_date, '%Y-%m')
        AS sales_month,

    COUNT(*) AS total_orders,

    SUM(total_amount)
        AS total_order_value,

    ROUND(AVG(total_amount), 2)
        AS average_order_value

FROM orders

WHERE order_status IN (
    'processing',
    'shipped',
    'delivered'
)

GROUP BY DATE_FORMAT(order_date, '%Y-%m')

ORDER BY sales_month;


-- Query 24: Customer purchase ranking

SELECT
    c.customer_id,

    CONCAT(
        c.first_name,
        ' ',
        c.last_name
    ) AS customer_name,

    COUNT(o.order_id)
        AS total_orders,

    SUM(o.total_amount)
        AS total_spending

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

WHERE o.order_status IN (
    'processing',
    'shipped',
    'delivered'
)

GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name

ORDER BY total_spending DESC;


-- ============================================================
-- SECTION 13: HAVING AND SUBQUERIES
-- ============================================================


-- Query 25: Customers with more than 20 paid orders

SELECT
    customer_id,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status IN (
    'processing',
    'shipped',
    'delivered'
)
GROUP BY customer_id
HAVING COUNT(*) > 20
ORDER BY total_orders DESC;


-- Query 26: Products above average price

SELECT
    product_id,
    product_name,
    price
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
)
ORDER BY price DESC;


-- Query 27: Most expensive product

SELECT
    product_name,
    price
FROM products
WHERE price = (
    SELECT MAX(price)
    FROM products
);


-- Query 28: Customers who placed an order

SELECT
    customer_id,
    first_name,
    last_name
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT customer_id
    FROM orders
);


-- Query 29: Orders above average value

SELECT
    order_number,
    total_amount
FROM orders
WHERE total_amount > (
    SELECT AVG(total_amount)
    FROM orders
)
ORDER BY total_amount DESC
LIMIT 20;


-- Query 30: Customers without orders

SELECT
    c.customer_id,
    c.first_name,
    c.last_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
);


-- ============================================================
-- SECTION 14: FINAL DATABASE VERIFICATION
-- ============================================================


-- 14.1 Check current database

SELECT DATABASE() AS current_database;


-- 14.2 Display tables and views

SHOW FULL TABLES;


-- 14.3 Verify exactly eight base tables

SELECT
    COUNT(*) AS total_base_tables
FROM information_schema.tables
WHERE table_schema = 'ecommerce_db_final'
  AND table_type = 'BASE TABLE';


-- 14.4 Verify record counts

SELECT 'Customers' AS table_name, COUNT(*) AS total
FROM customers

UNION ALL

SELECT 'Addresses', COUNT(*)
FROM addresses

UNION ALL

SELECT 'Categories', COUNT(*)
FROM categories

UNION ALL

SELECT 'Products', COUNT(*)
FROM products

UNION ALL

SELECT 'Orders', COUNT(*)
FROM orders

UNION ALL

SELECT 'Order Items', COUNT(*)
FROM order_items

UNION ALL

SELECT 'Payments', COUNT(*)
FROM payments

UNION ALL

SELECT 'Shipments', COUNT(*)
FROM shipments;


-- 14.5 Verify total records

SELECT

    (SELECT COUNT(*) FROM customers)

    + (SELECT COUNT(*) FROM addresses)

    + (SELECT COUNT(*) FROM categories)

    + (SELECT COUNT(*) FROM products)

    + (SELECT COUNT(*) FROM orders)

    + (SELECT COUNT(*) FROM order_items)

    + (SELECT COUNT(*) FROM payments)

    + (SELECT COUNT(*) FROM shipments)

    AS total_database_records;


-- 14.6 Verify storage engines

SELECT
    table_name,
    engine
FROM information_schema.tables
WHERE table_schema = 'ecommerce_db_final'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;


-- 14.7 Verify primary keys

SELECT
    table_name,
    column_name,
    constraint_name
FROM information_schema.key_column_usage
WHERE table_schema = 'ecommerce_db_final'
  AND constraint_name = 'PRIMARY'
ORDER BY table_name;


-- 14.8 Verify foreign keys

SELECT
    table_name,
    column_name,
    constraint_name,
    referenced_table_name,
    referenced_column_name
FROM information_schema.key_column_usage
WHERE table_schema = 'ecommerce_db_final'
  AND referenced_table_name IS NOT NULL
ORDER BY
    table_name,
    constraint_name,
    ordinal_position;


-- 14.9 Verify database constraints

SELECT
    table_name,
    constraint_name,
    constraint_type
FROM information_schema.table_constraints
WHERE table_schema = 'ecommerce_db_final'
ORDER BY table_name, constraint_type;


-- 14.10 Verify database indexes

SELECT
    table_name,
    index_name,
    column_name,
    non_unique,
    seq_in_index
FROM information_schema.statistics
WHERE table_schema = 'ecommerce_db_final'
ORDER BY
    table_name,
    index_name,
    seq_in_index;


-- 14.11 Verify five triggers

SELECT
    trigger_name,
    event_manipulation,
    event_object_table,
    action_timing
FROM information_schema.triggers
WHERE trigger_schema = 'ecommerce_db_final'
ORDER BY trigger_name;


-- 14.12 Verify two permanent stored procedures

SELECT
    routine_name,
    routine_type
FROM information_schema.routines
WHERE routine_schema = 'ecommerce_db_final'
ORDER BY routine_name;


-- 14.13 Verify view

SELECT
    table_name AS view_name
FROM information_schema.views
WHERE table_schema = 'ecommerce_db_final';


-- ============================================================
-- SECTION 15: REFERENTIAL INTEGRITY AUDIT
-- ============================================================

SELECT
    'Orders without customers' AS audit_check,
    COUNT(*) AS errors
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'Orders with invalid addresses',
    COUNT(*)
FROM orders o
LEFT JOIN addresses a
    ON o.shipping_address_id = a.address_id
   AND o.customer_id = a.customer_id
WHERE a.address_id IS NULL

UNION ALL

SELECT
    'Addresses without customers',
    COUNT(*)
FROM addresses a
LEFT JOIN customers c
    ON a.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'Products without categories',
    COUNT(*)
FROM products p
LEFT JOIN categories c
    ON p.category_id = c.category_id
WHERE c.category_id IS NULL

UNION ALL

SELECT
    'Order items without products',
    COUNT(*)
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'Order items without orders',
    COUNT(*)
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Payments without orders',
    COUNT(*)
FROM payments p
LEFT JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Shipments without orders',
    COUNT(*)
FROM shipments s
LEFT JOIN orders o
    ON s.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ============================================================
-- SECTION 16: FINANCIAL CONSISTENCY AUDIT
-- ============================================================


-- 16.1 Check order subtotals and totals

SELECT
    o.order_number,

    o.subtotal,

    COALESCE(SUM(oi.line_total), 0)
        AS calculated_subtotal,

    o.total_amount,

    (
        o.subtotal
        - o.discount_amount
        + o.shipping_fee
    ) AS calculated_total

FROM orders o

LEFT JOIN order_items oi
    ON o.order_id = oi.order_id

GROUP BY
    o.order_id,
    o.order_number,
    o.subtotal,
    o.discount_amount,
    o.shipping_fee,
    o.total_amount

HAVING
    COUNT(oi.order_item_id) = 0

    OR o.subtotal <> COALESCE(SUM(oi.line_total), 0)

    OR o.total_amount <>
        (
            o.subtotal
            - o.discount_amount
            + o.shipping_fee
        );


-- 16.2 Check payment amount mismatch

SELECT
    o.order_number,
    o.total_amount,
    p.amount AS payment_amount,
    p.payment_status
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
WHERE o.total_amount <> p.amount;


-- 16.3 Check orders without payments

SELECT
    o.order_number,
    o.total_amount
FROM orders o
LEFT JOIN payments p
    ON o.order_id = p.order_id
WHERE p.payment_id IS NULL;


-- 16.4 Order and payment status distribution

SELECT
    o.order_status,
    p.payment_status,
    COUNT(*) AS total_records
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY
    o.order_status,
    p.payment_status
ORDER BY
    o.order_status,
    p.payment_status;


-- 16.5 Payment status distribution

SELECT
    payment_status,
    COUNT(*) AS total_payments,
    SUM(amount) AS total_amount
FROM payments
GROUP BY payment_status;


-- 16.6 Payment method distribution

SELECT
    payment_method,
    COUNT(*) AS total_transactions
FROM payments
GROUP BY payment_method;


-- 16.7 Shipment status distribution

SELECT
    shipment_status,
    COUNT(*) AS total_shipments
FROM shipments
GROUP BY shipment_status;


-- ============================================================
-- SECTION 17: INVENTORY VERIFICATION
-- ============================================================


-- Check negative stock

SELECT *
FROM products
WHERE stock_quantity < 0;


-- Check inventory condition

SELECT
    product_id,
    product_name,
    stock_quantity,
    product_status,

    CASE
        WHEN stock_quantity = 0
            THEN 'OUT OF STOCK'

        WHEN stock_quantity <= 5
            THEN 'LOW STOCK'

        ELSE 'AVAILABLE'
    END AS inventory_condition

FROM products

ORDER BY stock_quantity ASC;


-- Inventory summary

SELECT

    COUNT(*) AS total_products,

    SUM(stock_quantity)
        AS total_units_in_stock,

    SUM(
        CASE
            WHEN stock_quantity = 0
            THEN 1 ELSE 0
        END
    ) AS out_of_stock_products,

    SUM(
        CASE
            WHEN stock_quantity > 0
            THEN 1 ELSE 0
        END
    ) AS available_products,

    SUM(price * stock_quantity)
        AS inventory_retail_value

FROM products;


-- Reconcile stock against the initial 500 units per product
-- Valid for this generated dataset before any manual restocking

SELECT
    p.product_id,
    p.product_name,
    p.stock_quantity AS actual_stock,

    500 - COALESCE(
        SUM(
            CASE
                WHEN o.order_status <> 'cancelled'
                THEN oi.quantity
                ELSE 0
            END
        ),
        0
    ) AS expected_stock

FROM products p

LEFT JOIN order_items oi
    ON p.product_id = oi.product_id

LEFT JOIN orders o
    ON oi.order_id = o.order_id

GROUP BY
    p.product_id,
    p.product_name,
    p.stock_quantity

HAVING actual_stock <> expected_stock;


-- ============================================================
-- SECTION 18: RUN COMPLETE CONSISTENCY PROCEDURE
-- ============================================================

CALL sp_audit_techmart_consistency();


-- ============================================================
-- SECTION 19: THREE EXPLAIN ANALYZE TESTS
-- MATCHING APPENDIX B OF THE REPORT
-- ============================================================


-- ============================================================
-- TEST 1: CUSTOMER ORDER HISTORY
-- ============================================================

EXPLAIN ANALYZE

SELECT
    order_id,
    order_number,
    order_date,
    order_status,
    total_amount

FROM orders

WHERE customer_id = 1

ORDER BY order_date DESC;


-- ============================================================
-- TEST 2: PRODUCT CATEGORY SALES AGGREGATION
-- ============================================================

EXPLAIN ANALYZE

SELECT

    c.category_name,

    COUNT(DISTINCT o.order_id)
        AS total_orders,

    SUM(oi.quantity)
        AS units_sold,

    SUM(oi.line_total)
        AS product_sales_value

FROM categories c

JOIN products p
    ON p.category_id = c.category_id

JOIN order_items oi
    ON oi.product_id = p.product_id

JOIN orders o
    ON o.order_id = oi.order_id

WHERE o.order_status IN (
    'processing',
    'shipped',
    'delivered'
)

GROUP BY
    c.category_id,
    c.category_name

ORDER BY product_sales_value DESC;


-- ============================================================
-- TEST 3: PAYMENT LOOKUP BY ORDER
-- ============================================================

EXPLAIN ANALYZE

SELECT
    payment_id,
    order_id,
    payment_method,
    payment_status,
    amount,
    transaction_reference,
    created_at

FROM payments

WHERE order_id = 1

ORDER BY created_at DESC;


-- ============================================================
-- SECTION 20: ADDITIONAL PERFORMANCE TESTS
-- RETAINED FROM YOUR PREVIOUS PHASE 7 SCRIPT
-- ============================================================


-- Additional Test 1: Product catalogue filtering

EXPLAIN ANALYZE

SELECT
    p.product_name,
    p.price,
    c.category_name

FROM products p

JOIN categories c
    ON p.category_id = c.category_id

WHERE p.category_id = 1

ORDER BY p.price DESC;


-- Additional Test 2: Payment aggregation

EXPLAIN ANALYZE

SELECT
    payment_method,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_amount

FROM payments

WHERE payment_status = 'paid'

GROUP BY payment_method;


-- ============================================================
-- SECTION 21: FINAL PROJECT SUMMARY
-- ============================================================

SELECT

    DATABASE() AS database_name,

    VERSION() AS mysql_version,

    (
        SELECT COUNT(*)
        FROM information_schema.tables
        WHERE table_schema = DATABASE()
          AND table_type = 'BASE TABLE'
    ) AS total_tables,

    (
        SELECT COUNT(*)
        FROM information_schema.views
        WHERE table_schema = DATABASE()
    ) AS total_views,

    (
        SELECT COUNT(*)
        FROM information_schema.triggers
        WHERE trigger_schema = DATABASE()
    ) AS total_triggers,

    (
        SELECT COUNT(*)
        FROM information_schema.routines
        WHERE routine_schema = DATABASE()
          AND routine_type = 'PROCEDURE'
    ) AS total_procedures,

    (
        SELECT COUNT(*)
        FROM customers
    ) AS total_customers,

    (
        SELECT COUNT(*)
        FROM products
    ) AS total_products,

    (
        SELECT COUNT(*)
        FROM orders
    ) AS total_orders,

    (
        SELECT COUNT(*)
        FROM order_items
    ) AS total_order_items,

    (
        SELECT COUNT(*)
        FROM payments
    ) AS total_payments,

    (
        SELECT COUNT(*)
        FROM shipments
    ) AS total_shipments;


