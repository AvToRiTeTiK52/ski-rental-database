USE SkiRentalDB;
GO

-- 4.1. Two-table JOIN (LEFT JOIN: returns all customers, including those without rentals)
SELECT
    cu.CustomerID,
    cu.FullName,
    cu.Phone,
    r.RentalID,
    r.Status,
    r.TotalAmount
FROM Customers cu
LEFT JOIN Rentals r ON cu.CustomerID = r.CustomerID
ORDER BY cu.FullName ASC;

-- 4.2. Three-table JOIN (INNER JOIN: customer + rental header + rental items)
SELECT
    cu.FullName AS CustomerName,
    r.RentalID,
    r.StartDate,
    r.EndDate,
    ri.EquipmentID,
    ri.Quantity,
    ri.PricePerDay
FROM Customers cu
INNER JOIN Rentals r ON cu.CustomerID = r.CustomerID
INNER JOIN RentalItems ri ON r.RentalID = ri.RentalID
ORDER BY r.StartDate DESC;


USE SkiRentalDB;
GO

-- 4.3. View combining 3 tables (Rentals + Customers + RentalItems)
CREATE OR ALTER VIEW vw_RentalSummaryByCustomer
AS
SELECT
    r.RentalID,
    cu.FullName AS CustomerName,
    cu.DocumentNumber,
    r.StartDate,
    r.EndDate,
    r.Status,
    SUM(ri.Quantity) AS TotalItemsCount,
    SUM(ri.Quantity * ri.PricePerDay) AS ItemsSubtotal
FROM Rentals r
INNER JOIN Customers cu ON r.CustomerID = cu.CustomerID
INNER JOIN RentalItems ri ON r.RentalID = ri.RentalID
GROUP BY
    r.RentalID,
    cu.FullName,
    cu.DocumentNumber,
    r.StartDate,
    r.EndDate,
    r.Status;
GO

-- Verify the View
SELECT *
FROM vw_RentalSummaryByCustomer
ORDER BY RentalID ASC;
GO