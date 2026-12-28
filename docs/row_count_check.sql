USE VitalWatchDB;
GO

SELECT N'Ward' AS TableName, COUNT_BIG(*) AS TotalRows, 10 AS MinimumExpected FROM dbo.Ward
UNION ALL SELECT N'Patient', COUNT_BIG(*), 10 FROM dbo.Patient
UNION ALL SELECT N'Device', COUNT_BIG(*), 10 FROM dbo.Device
UNION ALL SELECT N'VitalReading', COUNT_BIG(*), 200 FROM dbo.VitalReading
UNION ALL SELECT N'Alert', COUNT_BIG(*), 10 FROM dbo.Alert
UNION ALL SELECT N'CareTeamAssignment', COUNT_BIG(*), 10 FROM dbo.CareTeamAssignment;
GO
