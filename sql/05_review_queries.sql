USE VitalWatchDB;
GO

SELECT N'Ward' AS TableName, COUNT_BIG(*) AS TotalRows FROM dbo.Ward
UNION ALL SELECT N'Patient', COUNT_BIG(*) FROM dbo.Patient
UNION ALL SELECT N'Device', COUNT_BIG(*) FROM dbo.Device
UNION ALL SELECT N'VitalReading', COUNT_BIG(*) FROM dbo.VitalReading
UNION ALL SELECT N'Alert', COUNT_BIG(*) FROM dbo.Alert
UNION ALL SELECT N'CareTeamAssignment', COUNT_BIG(*) FROM dbo.CareTeamAssignment;
GO

SELECT p.PatientID, p.FirstName, p.LastName, p.WardID, p.Status,
       COUNT(DISTINCT d.DeviceID) AS DeviceCount,
       COUNT(DISTINCT a.AlertID) AS AlertCount
FROM dbo.Patient AS p
LEFT JOIN dbo.Device AS d ON d.PatientID = p.PatientID
LEFT JOIN dbo.Alert AS a ON a.PatientID = p.PatientID
GROUP BY p.PatientID, p.FirstName, p.LastName, p.WardID, p.Status
ORDER BY p.PatientID;
GO

SELECT TOP (20)
       vr.ReadingID, vr.DeviceID, d.PatientID, vr.VitalType,
       vr.ReadingValue, vr.RecordedAt
FROM dbo.VitalReading AS vr
INNER JOIN dbo.Device AS d ON d.DeviceID = vr.DeviceID
ORDER BY vr.RecordedAt DESC;
GO

SELECT d.DeviceID, d.PatientID, d.DeviceType, d.Status
FROM dbo.Device AS d
WHERE d.Status = N'Disconnected'
ORDER BY d.DeviceID;
GO

SELECT a.AlertID, a.PatientID, a.Severity, a.TriggeredAt, a.Status, a.AcknowledgedBy
FROM dbo.Alert AS a
ORDER BY a.TriggeredAt DESC;
GO

SELECT OBJECT_NAME(i.object_id) AS TableName, i.name AS IndexName,
       c.name AS ColumnName, ic.key_ordinal
FROM sys.indexes AS i
INNER JOIN sys.index_columns AS ic
    ON ic.object_id = i.object_id AND ic.index_id = i.index_id
INNER JOIN sys.columns AS c
    ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE i.object_id = OBJECT_ID(N'dbo.VitalReading')
ORDER BY i.name, ic.key_ordinal;
GO
