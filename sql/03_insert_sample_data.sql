USE VitalWatchDB;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF EXISTS (SELECT 1 FROM dbo.Ward)
   OR EXISTS (SELECT 1 FROM dbo.Patient)
   OR EXISTS (SELECT 1 FROM dbo.Device)
   OR EXISTS (SELECT 1 FROM dbo.VitalReading)
   OR EXISTS (SELECT 1 FROM dbo.Alert)
   OR EXISTS (SELECT 1 FROM dbo.CareTeamAssignment)
BEGIN
    ;THROW 51000,
        'Sample data was not inserted because one or more tables already contain rows. Use a fresh database or clear the sample tables first.',
        1;
END;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Ward (WardName)
    VALUES
        (N'General Ward 01'),
        (N'General Ward 02'),
        (N'Cardiology Ward'),
        (N'Recovery Ward'),
        (N'Neurology Ward'),
        (N'Orthopaedic Ward'),
        (N'Respiratory Ward'),
        (N'Surgical Ward'),
        (N'Observation Ward'),
        (N'Private Ward');

    INSERT INTO dbo.Patient (FirstName, LastName, WardID, Status)
    VALUES
        (N'Aarav', N'Sharma', 1, N'Monitored'),
        (N'Maya', N'Rao', 2, N'Stable'),
        (N'Noah', N'Patel', 3, N'Monitored'),
        (N'Anika', N'Iyer', 4, N'Critical'),
        (N'Ethan', N'Kumar', 5, N'Monitored'),
        (N'Sara', N'Menon', 6, N'Stable'),
        (N'Ryan', N'Reddy', 7, N'Monitored'),
        (N'Leah', N'Gupta', 8, N'Discharged'),
        (N'Kabir', N'Nair', 9, N'Monitored');

    INSERT INTO dbo.Patient (FirstName, LastName, WardID)
    VALUES
        (N'Priya', N'Fernandez', 10);

    INSERT INTO dbo.Device (PatientID, DeviceType)
    VALUES
        (1, N'Heart Rate Monitor'),
        (1, N'Pulse Oximeter'),
        (2, N'Heart Rate Monitor'),
        (2, N'Pulse Oximeter'),
        (3, N'Heart Rate Monitor'),
        (3, N'Pulse Oximeter'),
        (4, N'Heart Rate Monitor'),
        (4, N'Pulse Oximeter'),
        (5, N'Heart Rate Monitor'),
        (5, N'Pulse Oximeter'),
        (6, N'Heart Rate Monitor'),
        (6, N'Pulse Oximeter'),
        (7, N'Heart Rate Monitor'),
        (7, N'Pulse Oximeter'),
        (8, N'Heart Rate Monitor'),
        (8, N'Pulse Oximeter'),
        (9, N'Heart Rate Monitor'),
        (9, N'Pulse Oximeter');

    INSERT INTO dbo.Device (PatientID, DeviceType, Status)
    VALUES
        (10, N'Heart Rate Monitor', N'Disconnected'),
        (10, N'Pulse Oximeter', N'Disconnected');

    INSERT INTO dbo.Alert (PatientID, Severity, TriggeredAt, Status, AcknowledgedBy)
    VALUES
        (1, N'Low', DATEADD(MINUTE, -55, SYSUTCDATETIME()), N'Closed', 501),
        (2, N'Medium', DATEADD(MINUTE, -48, SYSUTCDATETIME()), N'Acknowledged', 502),
        (3, N'High', DATEADD(MINUTE, -42, SYSUTCDATETIME()), N'Open', NULL),
        (4, N'Critical', DATEADD(MINUTE, -36, SYSUTCDATETIME()), N'Acknowledged', 504),
        (5, N'Low', DATEADD(MINUTE, -30, SYSUTCDATETIME()), N'Closed', 505),
        (6, N'Medium', DATEADD(MINUTE, -24, SYSUTCDATETIME()), N'Open', NULL),
        (7, N'High', DATEADD(MINUTE, -18, SYSUTCDATETIME()), N'Acknowledged', 507),
        (8, N'Low', DATEADD(MINUTE, -12, SYSUTCDATETIME()), N'Closed', 508),
        (9, N'Medium', DATEADD(MINUTE, -6, SYSUTCDATETIME()), N'Open', NULL);

    INSERT INTO dbo.Alert (PatientID, Severity, TriggeredAt, AcknowledgedBy)
    VALUES
        (10, N'High', SYSUTCDATETIME(), NULL);

    INSERT INTO dbo.CareTeamAssignment (PatientID, NurseID, AssignedFrom)
    VALUES
        (1, 501, '2026-12-01'),
        (2, 502, '2026-12-02'),
        (3, 503, '2026-12-03'),
        (4, 504, '2026-12-04'),
        (5, 505, '2026-12-05'),
        (6, 506, '2026-12-06'),
        (7, 507, '2026-12-07'),
        (8, 508, '2026-12-08'),
        (9, 509, '2026-12-09'),
        (10, 510, '2026-12-10');

    ;WITH ReadingTicks AS
    (
        SELECT n
        FROM (VALUES
            (1),(2),(3),(4),(5),
            (6),(7),(8),(9),(10)
        ) AS v(n)
    )
    INSERT INTO dbo.VitalReading
        (DeviceID, VitalType, ReadingValue, RecordedAt)
    SELECT
        d.DeviceID,
        CASE
            WHEN d.DeviceType = N'Heart Rate Monitor'
                THEN N'HeartRate'
            ELSE N'SpO2'
        END,
        CASE
            WHEN d.DeviceType = N'Heart Rate Monitor'
                THEN CAST(68 + ((d.DeviceID * 3 + rt.n * 2) % 42) AS DECIMAL(6,2))
            ELSE CAST(94 + ((d.DeviceID + rt.n) % 6) AS DECIMAL(6,2))
        END,
        DATEADD(
            MINUTE,
            -((rt.n - 1) * 3),
            DATEADD(SECOND, -(d.DeviceID % 7), SYSUTCDATETIME())
        )
    FROM dbo.Device AS d
    CROSS JOIN ReadingTicks AS rt;

    COMMIT TRANSACTION;

    PRINT 'Sample data inserted successfully.';

END TRY
BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;

SELECT
    N'Ward' AS TableName,
    COUNT_BIG(*) AS TotalRecords
FROM dbo.Ward

UNION ALL

SELECT N'Patient', COUNT_BIG(*) FROM dbo.Patient

UNION ALL

SELECT N'Device', COUNT_BIG(*) FROM dbo.Device

UNION ALL

SELECT N'VitalReading', COUNT_BIG(*) FROM dbo.VitalReading

UNION ALL

SELECT N'Alert', COUNT_BIG(*) FROM dbo.Alert

UNION ALL

SELECT N'CareTeamAssignment', COUNT_BIG(*) FROM dbo.CareTeamAssignment;

GO