USE SkiRentalDB;
GO


INSERT INTO Categories (CategoryName)
VALUES
    (N'Alpine Skis'),
    (N'Snowboards'),
    (N'Ski Boots'),
    (N'Helmets');

INSERT INTO Customers (FullName, Phone, Email, DocumentNumber)
VALUES
    (N'Olena Kovalenko', N'+37061110001', N'olena.k@example.com', N'LT-849201'),
    (N'Tomasz Nowak', N'+37061110002', N'tomasz.n@example.com', N'PL-551920'),
    (N'Mantas Petrauskas', N'+37061110003', N'mantas.p@example.com', N'LT-339184'),
    (N'Anna Zielinska', N'+37061110004', NULL, N'PL-774012');

INSERT INTO Equipment (CategoryID, ModelName, SizeLabel, DailyRate, TotalQuantity, AvailableQuantity, IsActive)
VALUES
    (1, N'Atomic Redster X9', N'170 cm', 28.00, 8, 6, 1),
    (1, N'Rossignol Experience 82', N'164 cm', 24.00, 6, 5, 1),
    (2, N'Burton Custom Flying V', N'158 cm', 30.00, 5, 4, 1),
    (3, N'Salomon S/Pro 110', N'27.5', 14.00, 10, 8, 1),
    (4, N'Uvex Jakkyl Hde', N'M/L', 9.00, 12, 11, 1);

INSERT INTO Rentals (CustomerID, StartDate, EndDate, Status, TotalAmount)
VALUES
    (1, '2026-12-10 09:00:00', '2026-12-13 18:00:00', 'Active', 126.00),
    (2, '2026-12-11 10:00:00', '2026-12-12 18:00:00', 'Active', 39.00),
    (3, '2026-11-20 09:00:00', '2026-11-22 18:00:00', 'Completed', 56.00),
    (4, '2026-12-05 12:00:00', '2026-12-06 12:00:00', 'Cancelled', 0.00);

INSERT INTO RentalItems (RentalID, EquipmentID, Quantity, PricePerDay)
VALUES
    (1, 1, 1, 28.00),
    (1, 4, 1, 14.00),
    (2, 3, 1, 30.00),
    (2, 5, 1, 9.00),
    (3, 2, 1, 28.00);

INSERT INTO TempImportQueue (RawNote)
VALUES
    (N'Test batch 1'),
    (N'Test batch 2');
GO


UPDATE Equipment
SET DailyRate = DailyRate + 2.00
WHERE CategoryID = 1 AND IsActive = 1;

UPDATE Customers
SET Email = N'anna.z@example.com'
WHERE CustomerID = 4;
GO

DELETE FROM Rentals
WHERE Status = 'Cancelled' AND CustomerID = 4;

TRUNCATE TABLE TempImportQueue;
GO