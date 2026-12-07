
--- FUNCTIONS
CREATE OR REPLACE FUNCTION fn_avg_total_by_category (p_menu_category MenuItems.Category%TYPE)
RETURN NUMBER 
AS
    average_order_total NUMBER;
BEGIN
    SELECT NVL(AVG(o.Total), 0) INTO average_order_total
    FROM Orders o
    JOIN MenuItems m ON o.ItemID = m.ItemID
    WHERE UPPER(m.Category) = UPPER(p_menu_category)
    AND o.Status <> 'CANCELLED';
    
    RETURN ROUND(average_order_total, 2);
END;
/

CREATE OR REPLACE FUNCTION fn_customer_total_spending (p_customer_id Customers.CustomerID%TYPE)
RETURN NUMBER
AS
    total_spent NUMBER;
BEGIN
    SELECT NVL(SUM(o.Total), 0)
    INTO total_spent
    FROM Orders o
    WHERE o.CustomerID = p_customer_id
    AND o.Status <> 'CANCELLED';

    RETURN total_spent;
END;
/

CREATE OR REPLACE FUNCTION fn_most_ordered_item
RETURN VARCHAR2
AS
    item_name MenuItems.Name%TYPE;
BEGIN
    SELECT Name
    INTO item_name
    FROM (
                    SELECT m.ItemID , m.Name, SUM (o.Quantity) AS TOTAL_QTY
                    FROM Orders o
                    JOIN MenuItems m ON o.ItemID = m.ItemID
                    WHERE o.Status <> 'CANCELLED'
                    GROUP BY m.ItemID , m.Name
                    ORDER BY TOTAL_QTY DESC , M.ItemID ASC
                )
    WHERE ROWNUM = 1;

    RETURN item_name;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'No orders found';
END;
/

SELECT fn_avg_total_by_category('Main Course') AS avg_main_course FROM dual;
SELECT fn_avg_total_by_category('Dessert') AS avg_no_match FROM dual;

SELECT fn_customer_total_spending(1) AS cust_1_spending FROM dual;
SELECT fn_customer_total_spending(4) AS cust_4_spending FROM dual;

SELECT fn_most_ordered_item() AS best_selling_item FROM dual;




-- PLACE_ORDER PROCEDURE
SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE PLACE_ORDER (
    p_item_id MenuItems.ItemID%TYPE,
    p_customer_id Customers.CustomerID%TYPE,
    p_quantity Orders.Quantity%TYPE
)
AS
    v_price MenuItems.Price%TYPE;
    v_is_available MenuItems.IsAvailable%TYPE;
    v_cust_count NUMBER;
    v_total Orders.Total%TYPE;
BEGIN
    -- Check positive quantity
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Order quantity must be greater than zero.');
    END IF;

    -- Check customer exists
    SELECT COUNT(*)
      INTO v_cust_count
      FROM Customers
     WHERE CustomerID = p_customer_id;

    IF v_cust_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Customer ID ' || p_customer_id || ' does not exist.');
    END IF;

    -- Fetch menu item & check existence + availability
    BEGIN
        SELECT Price, IsAvailable
        INTO v_price, v_is_available
        FROM MenuItems
        WHERE ItemID = p_item_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20004, 'Menu Item ID ' || p_item_id || ' does not exist.');
    END;

    IF v_is_available = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Menu item ID ' || p_item_id || ' is currently unavailable (IsAvailable = 0).');
    END IF;

    v_total := p_quantity * v_price;

    INSERT INTO Orders (ItemID, CustomerID, OrderDate, Quantity, Total, Status)
    VALUES (p_item_id, p_customer_id, SYSDATE, p_quantity, v_total, 'PLACED');

    DBMS_OUTPUT.PUT_LINE('SUCCESS: Order placed for Customer ' || p_customer_id || ', Item ' || p_item_id || ', Qty ' || p_quantity ||
                                                ', Total = $' || TO_CHAR(v_total, '9990.00'));
END PLACE_ORDER;
/


GRANT EXECUTE ON PLACE_ORDER TO USER2;

-- Successful order placing
BEGIN
    PLACE_ORDER(2, 5, 2);
    COMMIT;
END;
/

-- Item is not available
BEGIN
    PLACE_ORDER(7, 1, 1);
    COMMIT;
END;
/

-- Invalid quantity
BEGIN
    PLACE_ORDER(1, 1, 0);
    COMMIT;
END;
/

-- Customer doesn't exist
BEGIN
    PLACE_ORDER(1, 999, 1);
    COMMIT;
END;
/

-- Menu item doesn't exist
BEGIN
    PLACE_ORDER(999, 1, 1);
    COMMIT;
END;
/

SELECT * FROM Orders ORDER BY OrderID;



-- TRIGGER
CREATE OR REPLACE TRIGGER TRG_Orders_LOG
AFTER INSERT OR UPDATE ON Orders
FOR EACH ROW
DECLARE
    v_action_type VARCHAR2(10);
BEGIN
    IF UPDATING THEN
        v_action_type := 'UPDATE';
    ELSIF INSERTING THEN
        v_action_type := 'INSERT';
    END IF;
    
    INSERT INTO Orders_LOG (OrderID, ActionType)
    VALUES (:NEW.OrderID, v_action_type);
END;
/

INSERT INTO Orders (ItemID, CustomerID, OrderDate, Quantity, Total, Status)
VALUES (1, 1, SYSDATE, 2, 25.00, 'PLACED');

UPDATE Orders SET Status = 'SERVED' WHERE OrderID = (SELECT MAX(OrderID) FROM Orders);

COMMIT;

SELECT * FROM Orders_LOG;

