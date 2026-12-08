
IF DB_ID('SkiRentalDB') IS NULL
BEGIN
    CREATE DATABASE SkiRentalDB;
END
GO

USE SkiRentalDB;
GO


CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(120) NOT NULL,
    Phone NVARCHAR(25) NOT NULL,
    Email NVARCHAR(120) NULL,
    DocumentNumber NVARCHAR(40) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);


CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(80) NOT NULL
);


CREATE TABLE Equipment (
    EquipmentID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryID INT NOT NULL,
    ModelName NVARCHAR(120) NOT NULL,
    SizeLabel NVARCHAR(30) NOT NULL,
    DailyRate DECIMAL(10, 2) NOT NULL CHECK (DailyRate > 0),
    TotalQuantity INT NOT NULL CHECK (TotalQuantity >= 0),
    AvailableQuantity INT NOT NULL CHECK (AvailableQuantity >= 0),
    IsActive BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_Equipment_Categories FOREIGN KEY (CategoryID)
        REFERENCES Categories(CategoryID)
);


CREATE TABLE Rentals (
    RentalID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    StartDate DATETIME2 NOT NULL,
    EndDate DATETIME2 NOT NULL,
    Status NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (Status IN ('Active', 'Completed', 'Cancelled')),
    TotalAmount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    CONSTRAINT FK_Rentals_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers(CustomerID),
    CONSTRAINT CHK_Rentals_Dates CHECK (EndDate >= StartDate)
);


CREATE TABLE RentalItems (
    RentalItemID INT IDENTITY(1,1) PRIMARY KEY,
    RentalID INT NOT NULL,
    EquipmentID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    PricePerDay DECIMAL(10, 2) NOT NULL CHECK (PricePerDay > 0),
    CONSTRAINT FK_RentalItems_Rentals FOREIGN KEY (RentalID)
        REFERENCES Rentals(RentalID) ON DELETE CASCADE,
    CONSTRAINT FK_RentalItems_Equipment FOREIGN KEY (EquipmentID)
        REFERENCES Equipment(EquipmentID)
);


CREATE TABLE PriceAuditLog (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    EquipmentID INT NOT NULL,
    OldDailyRate DECIMAL(10, 2) NOT NULL,
    NewDailyRate DECIMAL(10, 2) NOT NULL,
    ChangedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT FK_PriceAuditLog_Equipment FOREIGN KEY (EquipmentID)
        REFERENCES Equipment(EquipmentID)
);


CREATE TABLE TempImportQueue (
    QueueID INT IDENTITY(1,1) PRIMARY KEY,
    RawNote NVARCHAR(200) NOT NULL,
    ImportedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO


CREATE UNIQUE INDEX UQ_Customers_DocumentNumber
    ON Customers(DocumentNumber);

CREATE UNIQUE INDEX UQ_Categories_CategoryName
    ON Categories(CategoryName);

CREATE NONCLUSTERED INDEX IX_Equipment_CategoryID_DailyRate
    ON Equipment(CategoryID, DailyRate);

CREATE NONCLUSTERED INDEX IX_Rentals_CustomerID_Status
    ON Rentals(CustomerID, Status);
GO