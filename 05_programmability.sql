USE SkiRentalDB;
GO

-- 5.1. Scalar Function: calculates rental cost based on days (minimum 1 day)
CREATE OR ALTER FUNCTION dbo.fn_CalculateRentalCost
(
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @DailyRate DECIMAL(10, 2)
)
RETURNS DECIMAL(10, 2)
AS
BEGIN
    DECLARE @Days INT = DATEDIFF(DAY, @StartDate, @EndDate);
    IF @Days < 1 SET @Days = 1;
    RETURN CAST(@Days * @DailyRate AS DECIMAL(10, 2));
END;
GO

-- Test the function
SELECT dbo.fn_CalculateRentalCost('2026-12-10', '2026-12-13', 28.00) AS CalculatedCost;
GO

-- 5.2. Trigger: logs DailyRate changes into PriceAuditLog
CREATE OR ALTER TRIGGER trg_Equipment_PriceAudit
ON Equipment
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(DailyRate)
    BEGIN
        INSERT INTO PriceAuditLog (EquipmentID, OldDailyRate, NewDailyRate)
        SELECT
            i.EquipmentID,
            d.DailyRate,
            i.DailyRate
        FROM inserted i
        INNER JOIN deleted d ON i.EquipmentID = d.EquipmentID
        WHERE i.DailyRate <> d.DailyRate;
    END
END;
GO

-- Test the trigger
UPDATE Equipment
SET DailyRate = 32.00
WHERE EquipmentID = 1;

SELECT * FROM PriceAuditLog;
GO

-- 5.3. Stored Procedure: completes a rental and restores equipment stock
CREATE OR ALTER PROCEDURE dbo.sp_CompleteRental
    @RentalID INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE e
    SET e.AvailableQuantity = e.AvailableQuantity + ri.Quantity
    FROM Equipment e
    INNER JOIN RentalItems ri ON e.EquipmentID = ri.EquipmentID
    WHERE ri.RentalID = @RentalID;

    UPDATE Rentals
    SET Status = 'Completed'
    WHERE RentalID = @RentalID;
END;
GO

-- 5.4. Manual Transaction: creates a new rental with stock validation
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @CustomerID INT = 1;
    DECLARE @EquipmentID INT = 2;
    DECLARE @Qty INT = 2;
    DECLARE @StartDate DATETIME2 = '2026-12-15 09:00:00';
    DECLARE @EndDate DATETIME2 = '2026-12-17 18:00:00';
    DECLARE @Rate DECIMAL(10, 2);
    DECLARE @Avail INT;
    DECLARE @NewRentalID INT;

    SELECT
        @Rate = DailyRate,
        @Avail = AvailableQuantity
    FROM Equipment
    WHERE EquipmentID = @EquipmentID;

    IF @Rate IS NULL OR @Avail < @Qty
    BEGIN
        THROW 50001, 'Not enough equipment available in stock.', 1;
    END;

    INSERT INTO Rentals (CustomerID, StartDate, EndDate, Status, TotalAmount)
    VALUES (
        @CustomerID,
        @StartDate,
        @EndDate,
        'Active',
        dbo.fn_CalculateRentalCost(@StartDate, @EndDate, @Rate * @Qty)
    );

    SET @NewRentalID = SCOPE_IDENTITY();

    INSERT INTO RentalItems (RentalID, EquipmentID, Quantity, PricePerDay)
    VALUES (@NewRentalID, @EquipmentID, @Qty, @Rate);

    UPDATE Equipment
    SET AvailableQuantity = AvailableQuantity - @Qty
    WHERE EquipmentID = @EquipmentID;

    COMMIT TRANSACTION;
    PRINT 'Rental created successfully. New RentalID = ' + CAST(@NewRentalID AS NVARCHAR(20));
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO