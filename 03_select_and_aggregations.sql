USE SkiRentalDB;
GO

-- Query 1: Aggregation (COUNT, SUM, AVG) + GROUP BY + ORDER BY DESC
SELECT
    c.CategoryName,
    COUNT(e.EquipmentID) AS ModelsCount,
    SUM(e.AvailableQuantity) AS TotalAvailableUnits,
    AVG(e.DailyRate) AS AvgDailyRate
FROM Categories c
LEFT JOIN Equipment e ON c.CategoryID = e.CategoryID
GROUP BY c.CategoryName
ORDER BY AvgDailyRate DESC;

-- Query 2: Pagination (OFFSET / FETCH NEXT) + ORDER BY ASC
SELECT
    EquipmentID,
    ModelName,
    SizeLabel,
    DailyRate,
    AvailableQuantity
FROM Equipment
ORDER BY DailyRate ASC, EquipmentID ASC
OFFSET 2 ROWS FETCH NEXT 2 ROWS ONLY;

-- Query 3: Order statistics by status (COUNT, SUM, AVG) + GROUP BY + ORDER BY DESC
SELECT
    Status,
    COUNT(RentalID) AS RentalsCount,
    SUM(TotalAmount) AS TotalRevenue,
    AVG(TotalAmount) AS AvgRentalAmount
FROM Rentals
GROUP BY Status
ORDER BY TotalRevenue DESC;
GO