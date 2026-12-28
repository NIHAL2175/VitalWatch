USE VitalWatchDB;
GO

IF OBJECT_ID(N'dbo.Ward', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Ward
    (
        WardID INT IDENTITY(1,1) NOT NULL,
        WardName NVARCHAR(100) NOT NULL,
        CONSTRAINT PK_Ward PRIMARY KEY (WardID),
        CONSTRAINT UQ_Ward_WardName UNIQUE (WardName)
    );
END;
GO

IF OBJECT_ID(N'dbo.Patient', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Patient
    (
        PatientID INT IDENTITY(1,1) NOT NULL,
        FirstName NVARCHAR(50) NOT NULL,
        LastName NVARCHAR(50) NOT NULL,
        WardID INT NOT NULL,
        Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Patient_Status DEFAULT (N'Monitored'),
        CONSTRAINT PK_Patient PRIMARY KEY (PatientID),
        CONSTRAINT CK_Patient_Status CHECK (Status IN (N'Monitored', N'Stable', N'Critical', N'Discharged'))
    );
END;
GO

IF OBJECT_ID(N'dbo.Device', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Device
    (
        DeviceID INT IDENTITY(1,1) NOT NULL,
        PatientID INT NOT NULL,
        DeviceType NVARCHAR(30) NOT NULL,
        Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Device_Status DEFAULT (N'Active'),
        CONSTRAINT PK_Device PRIMARY KEY (DeviceID),
        CONSTRAINT FK_Device_Patient FOREIGN KEY (PatientID) REFERENCES dbo.Patient(PatientID),
        CONSTRAINT CK_Device_Status CHECK (Status IN (N'Active', N'Disconnected', N'Inactive'))
    );
END;
GO

IF OBJECT_ID(N'dbo.VitalReading', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.VitalReading
    (
        ReadingID BIGINT IDENTITY(1,1) NOT NULL,
        DeviceID INT NOT NULL,
        VitalType NVARCHAR(20) NOT NULL,
        ReadingValue DECIMAL(6,2) NOT NULL,
        RecordedAt DATETIME2(6) NOT NULL,
        CONSTRAINT PK_VitalReading PRIMARY KEY (ReadingID),
        CONSTRAINT FK_VitalReading_Device FOREIGN KEY (DeviceID) REFERENCES dbo.Device(DeviceID),
        CONSTRAINT CK_VitalReading_VitalType CHECK (VitalType IN (N'HeartRate', N'SpO2')),
        CONSTRAINT CK_VitalReading_ReadingValue CHECK (ReadingValue > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.Alert', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Alert
    (
        AlertID INT IDENTITY(1,1) NOT NULL,
        PatientID INT NOT NULL,
        Severity NVARCHAR(20) NOT NULL,
        TriggeredAt DATETIME2(6) NOT NULL,
        Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Alert_Status DEFAULT (N'Open'),
        AcknowledgedBy INT NULL,
        CONSTRAINT PK_Alert PRIMARY KEY (AlertID),
        CONSTRAINT FK_Alert_Patient FOREIGN KEY (PatientID) REFERENCES dbo.Patient(PatientID),
        CONSTRAINT CK_Alert_Severity CHECK (Severity IN (N'Low', N'Medium', N'High', N'Critical')),
        CONSTRAINT CK_Alert_Status CHECK (Status IN (N'Open', N'Acknowledged', N'Closed')),
        CONSTRAINT CK_Alert_AcknowledgedBy CHECK (AcknowledgedBy IS NULL OR AcknowledgedBy > 0)
    );
END;
GO

IF OBJECT_ID(N'dbo.CareTeamAssignment', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CareTeamAssignment
    (
        AssignmentID INT IDENTITY(1,1) NOT NULL,
        PatientID INT NOT NULL,
        NurseID INT NOT NULL,
        AssignedFrom DATE NOT NULL,
        CONSTRAINT PK_CareTeamAssignment PRIMARY KEY (AssignmentID),
        CONSTRAINT FK_CareTeamAssignment_Patient FOREIGN KEY (PatientID) REFERENCES dbo.Patient(PatientID),
        CONSTRAINT UQ_CareTeamAssignment_Patient_Nurse_Date UNIQUE (PatientID, NurseID, AssignedFrom),
        CONSTRAINT CK_CareTeamAssignment_NurseID CHECK (NurseID > 0)
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = N'IX_VitalReading_DeviceID_RecordedAt'
      AND object_id = OBJECT_ID(N'dbo.VitalReading')
)
BEGIN
    CREATE INDEX IX_VitalReading_DeviceID_RecordedAt
    ON dbo.VitalReading(DeviceID, RecordedAt);
END;
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = N'BASE TABLE'
ORDER BY TABLE_NAME;
GO
