
GRANT CREATE SESSION TO USER2;

CREATE SEQUENCE seq_menuitem_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_customer_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_order_id START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_order_log_id START WITH 1 INCREMENT BY 1 NOCACHE;


CREATE TABLE MenuItems (
    ItemID  NUMBER DEFAULT seq_menuitem_id.NEXTVAL PRIMARY KEY,
    Name VARCHAR2(100) CONSTRAINT notnull_item_name NOT NULL,
    Category VARCHAR2(50) CONSTRAINT notnull_item_category NOT NULL,
    Price NUMBER(10, 2) 
        CONSTRAINT notnull_item_price NOT NULL 
        CONSTRAINT check_item_price CHECK (Price > 0),
    IsAvailable NUMBER(1) DEFAULT 1 
        CONSTRAINT notnull_item_isavailable NOT NULL
        CONSTRAINT check_item_isavailable CHECK (IsAvailable IN (0, 1))
);

CREATE TABLE Customers (
    CustomerID NUMBER DEFAULT seq_customer_id.NEXTVAL PRIMARY KEY,
    Name VARCHAR2(100) CONSTRAINT notnull_customer_name NOT NULL,
    Phone VARCHAR2(20) 
        CONSTRAINT notnull_customer_phone NOT NULL
        CONSTRAINT unique_customer_phone UNIQUE
);

CREATE TABLE Orders (
    OrderID NUMBER DEFAULT seq_order_id.NEXTVAL PRIMARY KEY,
    ItemID NUMBER
        CONSTRAINT notnull_orders_item NOT NULL
        CONSTRAINT fk_orders_item REFERENCES MenuItems (ItemID),
    CustomerID NUMBER
        CONSTRAINT notnull_orders_customer NOT NULL
        CONSTRAINT fk_orders_customer REFERENCES Customers (CustomerID),
    OrderDate DATE DEFAULT SYSDATE 
        CONSTRAINT notnull_orders_date NOT NULL,
    Quantity NUMBER(5) 
        CONSTRAINT notnull_orders_quantity NOT NULL
        CONSTRAINT check_orders_quantity CHECK (Quantity > 0),
    Total NUMBER(10, 2) 
        CONSTRAINT notnull_orders_total NOT NULL
        CONSTRAINT check_orders_total CHECK (Total > 0),
    Status VARCHAR2(20) DEFAULT 'PLACED'
        CONSTRAINT notnull_orders_status NOT NULL
        CONSTRAINT check_orders_status CHECK (Status IN ('PLACED', 'SERVED', 'CANCELLED'))
);

CREATE TABLE Orders_LOG (
    LogID NUMBER DEFAULT seq_order_log_id.NEXTVAL PRIMARY KEY,
    OrderID NUMBER CONSTRAINT notnull_log_order_id NOT NULL,
    ActionType VARCHAR2(10)
        CONSTRAINT notnull_log_action NOT NULL
        CONSTRAINT check_log_action CHECK (ActionType IN ('INSERT', 'UPDATE')),
    ActionTime TIMESTAMP DEFAULT SYSTIMESTAMP CONSTRAINT notnull_log_time NOT NULL
);

INSERT INTO MenuItems (Name, Category, Price, IsAvailable) 
VALUES ('Classic Cheeseburger', 'Main Course', 12.50, 1);

INSERT INTO MenuItems (Name, Category, Price, IsAvailable) 
VALUES ('Margherita Pizza', 'Main Course', 15.00, 1);

INSERT INTO MenuItems (Name, Category, Price, IsAvailable) 
VALUES ('Grilled Chicken Wrap', 'Main Course', 10.00, 1);

INSERT INTO MenuItems (Name, Category, Price, IsAvailable) 
VALUES ('Crispy French Fries', 'Appetizer', 4.50, 1);

INSERT INTO MenuItems (Name, Category, Price, IsAvailable) 
VALUES ('Caesar Salad', 'Appetizer', 7.00, 1);

INSERT INTO MenuItems (Name, Category, Price, IsAvailable) 
VALUES ('Fresh Orange Juice', 'Beverage', 3.50, 1);

INSERT INTO MenuItems (Name, Category, Price, IsAvailable) 
VALUES ('Seasonal Truffle Pasta', 'Main Course', 22.00, 0);

INSERT INTO Customers (Name, Phone) VALUES ('Ahmed Hassan', '01012345678');
INSERT INTO Customers (Name, Phone) VALUES ('Sara Mahmoud', '01123456789');
INSERT INTO Customers (Name, Phone) VALUES ('Omar Khaled', '01234567890');
INSERT INTO Customers (Name, Phone) VALUES ('Nour El-Din', '01545678901');
INSERT INTO Customers (Name, Phone) VALUES ('Mona Adel', '01098765432');
INSERT INTO Customers (Name, Phone) VALUES ('Youssef Tarek', '01187654321');

COMMIT;

SELECT * FROM MenuItems ORDER BY ItemID;
SELECT * FROM Customers ORDER BY CustomerID;


GRANT SELECT ON Customers TO USER2;
GRANT SELECT ON Orders TO USER2;
GRANT SELECT ON MenuItems TO USER2 WITH GRANT OPTION;
GRANT SELECT ON seq_order_id TO USER2;
GRANT INSERT, UPDATE ON Orders TO USER2;
GRANT UPDATE ON MenuItems TO USER2;


SELECT * FROM USER_TAB_PRIVS_MADE WHERE Grantee = 'USER2';
SELECT * FROM USER_SYS_PRIVS;





