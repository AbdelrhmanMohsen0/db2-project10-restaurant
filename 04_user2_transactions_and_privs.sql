
INSERT INTO USER1.Orders (ItemID, CustomerID, OrderDate, Quantity, Total, Status)
VALUES (1, 1, SYSDATE - 2, 2, 25.00, 'SERVED');

INSERT INTO USER1.Orders (ItemID, CustomerID, OrderDate, Quantity, Total, Status)
VALUES (2, 2, SYSDATE - 1, 1, 15.00, 'SERVED');

INSERT INTO USER1.Orders (ItemID, CustomerID, OrderDate, Quantity, Total, Status)
VALUES (4, 3, SYSDATE, 3, 13.50, 'PLACED');

INSERT INTO USER1.Orders (ItemID, CustomerID, OrderDate, Quantity, Total, Status)
VALUES (6, 1, SYSDATE, 2, 7.00, 'PLACED');

INSERT INTO USER1.Orders (ItemID, CustomerID, OrderDate, Quantity, Total, Status)
VALUES (5, 4, SYSDATE - 1, 2, 14.00, 'CANCELLED');

COMMIT;


SELECT * FROM USER_TAB_PRIVS_RECD;
SELECT * FROM USER_SYS_PRIVS;
