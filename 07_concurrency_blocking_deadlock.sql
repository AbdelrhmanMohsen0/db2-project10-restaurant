
-- BLOCKING DEMONSTRATION

-- SESSION A (USER1)
UPDATE Orders SET Quantity = 3, Total    = 37.50
WHERE OrderID = 1;

-- SESSION B (USER2)
UPDATE USER1.Orders SET Status = 'SERVED'
WHERE OrderID = 1;

-- SESSION C (MANAGER_USER)
SELECT
        CASE
            WHEN BLOCKING_SESSION IS NOT NULL THEN 'WAITING SESSION'
            ELSE 'BLOCKER SESSION'
        END AS Session_Role,
       Username,
       Sid,
       Serial#,
       Status,
       Event,
       BLOCKING_SESSION
FROM V$SESSION
WHERE Username IN ('USER1', 'USER2');

 -- SESSION A (USER1)
 COMMIT;
 
 
 -- DEADLOCK DEMONSTRATION
 
 -- STEP 1 (USER1)
UPDATE Orders SET Quantity = 2, Total = 30.00
WHERE OrderID = 2;
 
 -- STEP 2 (USER2)
UPDATE USER1.MenuItems SET Price = 13.00
WHERE ItemID = 1;
 
 -- STEP 3 (USER1) 
UPDATE MenuItems SET Price = 12.50
WHERE ItemID = 1;

-- STEP 4 (USER2)
UPDATE USER1.Orders SET Status = 'PLACED'
WHERE OrderID = 2;

ROLLBACK;