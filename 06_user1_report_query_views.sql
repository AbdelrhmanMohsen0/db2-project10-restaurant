
SET SERVEROUTPUT ON;

 -- REPORTING BLOCK
DECLARE
    v_status_label VARCHAR(30);
BEGIN
    DBMS_OUTPUT.PUT_LINE ('======================== ORDERS REPORT ========================');
    FOR rec IN (SELECT o.OrderID, c.Name AS cn, m.Name AS mn, m.Category, o.OrderDate, o.Quantity, o.Total, o.Status
                        FROM Orders o
                        JOIN MenuItems m ON m.ItemID = o.ItemID
                        JOIN Customers c ON c.CustomerID = o.CustomerID
                        )
    LOOP
        DBMS_OUTPUT.PUT_LINE ('Order # ' || rec.OrderID);
        DBMS_OUTPUT.PUT_LINE ('Customer Name : ' || rec.cn);
        DBMS_OUTPUT.PUT_LINE ('Menu Item Name : ' || rec.mn);
        DBMS_OUTPUT.PUT_LINE ('Category : ' || rec.Category);
        DBMS_OUTPUT.PUT_LINE ('Order Date : ' || rec.OrderDate);
        DBMS_OUTPUT.PUT_LINE ('Quantity : ' || rec.Quantity);
        DBMS_OUTPUT.PUT_LINE ('Total : ' || TO_CHAR(rec.Total, '9990.00'));
        IF rec.Status = 'PLACED' THEN
            v_status_label := 'In kitchen';
        ELSIF rec.Status = 'SERVED' THEN
            v_status_label := 'Served';
        ELSIF rec.Status = 'CANCELLED' THEN
            v_status_label := 'Cancelled';
        ELSE
            v_status_label := 'Unknown Status';
        END IF;
        DBMS_OUTPUT.PUT_LINE ('Order Status : ' || v_status_label);
        DBMS_OUTPUT.PUT_LINE ('--------------------------------------------');
    END LOOP;
END;
/



-- ADDITIONAL QUERY
SELECT m.Category,
            COUNT (*) AS TOTAL_ORDERS,
            SUM(o.Quantity) AS TOTAL_ITEMS_SOLD,
            ROUND(AVG(o.Total), 2) AS AVERAGE_ORDER_VALUE, 
            SUM (o.Total) AS TOTAL_SALES
FROM Orders o
JOIN MenuItems m ON m.ItemID = o.ItemID
WHERE o.Status <> 'CANCELLED'
GROUP BY m.Category
ORDER BY TOTAL_SALES DESC;


-- VIEWS
CREATE OR REPLACE VIEW V_Orders_DETAILS AS
SELECT o.OrderID, c.Name AS CUSTOMER_NAME , m.Name AS MENU_ITEM_NAME, m.Category, o.OrderDate, o.Quantity, o.Total, o.Status
FROM Orders o
JOIN MenuItems m ON o.ItemID = m.ItemID
JOIN Customers c ON o.CustomerID = c.CustomerID;


CREATE OR REPLACE VIEW V_Orders_SUMMARY AS
SELECT m.Category, COUNT (*) AS NUMBER_OF_ORDERS, SUM (o.Total) AS TOTAL_SALES
FROM Orders o
JOIN MenuItems m ON m.ItemID = o.ItemID
WHERE o.Status <> 'CANCELLED'
GROUP BY m.Category
ORDER BY TOTAL_SALES DESC;

SELECT * FROM V_Orders_DETAILS;
SELECT * FROM V_Orders_SUMMARY;



