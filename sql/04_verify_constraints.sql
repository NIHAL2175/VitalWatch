USE VitalWatchDB;
GO

SET NOCOUNT ON;

PRINT 'VITALWATCH SPRINT 1 - CONSTRAINT VERIFICATION';
PRINT 'Sample data must already be loaded.';

PRINT 'UNIQUE: valid new ward name';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Ward (WardName) VALUES (N'Sprint1 Unique Valid Ward');
    PRINT 'PASS - unique constraint accepts a new WardName.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - unique valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'UNIQUE: duplicate ward name';
BEGIN TRY
    INSERT INTO dbo.Ward (WardName) VALUES (N'General Ward 01');
    PRINT 'FAIL - duplicate WardName was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - duplicate WardName rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'UNIQUE: duplicate care-team assignment';
BEGIN TRY
    INSERT INTO dbo.CareTeamAssignment (PatientID, NurseID, AssignedFrom)
    VALUES (1, 501, '2026-12-01');
    PRINT 'FAIL - duplicate patient/nurse/date assignment was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - duplicate care-team assignment rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: valid patient status';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Patient (FirstName, LastName, WardID, Status)
    VALUES (N'Valid', N'Patient', 1, N'Monitored');
    PRINT 'PASS - valid Patient.Status accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - patient status valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: invalid patient status';
BEGIN TRY
    INSERT INTO dbo.Patient (FirstName, LastName, WardID, Status)
    VALUES (N'Invalid', N'Patient', 1, N'Unknown');
    PRINT 'FAIL - invalid Patient.Status was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - invalid Patient.Status rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: valid device status';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Device (PatientID, DeviceType, Status)
    VALUES (1, N'Test Monitor', N'Active');
    PRINT 'PASS - valid Device.Status accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - device status valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: invalid device status';
BEGIN TRY
    INSERT INTO dbo.Device (PatientID, DeviceType, Status)
    VALUES (1, N'Test Monitor', N'Unknown');
    PRINT 'FAIL - invalid Device.Status was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - invalid Device.Status rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: valid vital type and value';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.VitalReading (DeviceID, VitalType, ReadingValue, RecordedAt)
    VALUES (1, N'HeartRate', 78.00, SYSUTCDATETIME());
    PRINT 'PASS - valid VitalType and ReadingValue accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - vital reading valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: invalid vital type';
BEGIN TRY
    INSERT INTO dbo.VitalReading (DeviceID, VitalType, ReadingValue, RecordedAt)
    VALUES (1, N'Temperature', 37.00, SYSUTCDATETIME());
    PRINT 'FAIL - invalid VitalType was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - invalid VitalType rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: invalid vital value';
BEGIN TRY
    INSERT INTO dbo.VitalReading (DeviceID, VitalType, ReadingValue, RecordedAt)
    VALUES (1, N'HeartRate', 0.00, SYSUTCDATETIME());
    PRINT 'FAIL - non-positive ReadingValue was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - non-positive ReadingValue rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: valid alert severity and status';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Alert (PatientID, Severity, TriggeredAt, Status, AcknowledgedBy)
    VALUES (1, N'Medium', SYSUTCDATETIME(), N'Open', NULL);
    PRINT 'PASS - valid Alert severity and status accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - alert valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: invalid alert severity';
BEGIN TRY
    INSERT INTO dbo.Alert (PatientID, Severity, TriggeredAt, Status, AcknowledgedBy)
    VALUES (1, N'UrgentNow', SYSUTCDATETIME(), N'Open', NULL);
    PRINT 'FAIL - invalid Alert.Severity was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - invalid Alert.Severity rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: invalid alert status';
BEGIN TRY
    INSERT INTO dbo.Alert (PatientID, Severity, TriggeredAt, Status, AcknowledgedBy)
    VALUES (1, N'Low', SYSUTCDATETIME(), N'Pending', NULL);
    PRINT 'FAIL - invalid Alert.Status was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - invalid Alert.Status rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: invalid acknowledged-by value';
BEGIN TRY
    INSERT INTO dbo.Alert (PatientID, Severity, TriggeredAt, Status, AcknowledgedBy)
    VALUES (1, N'Low', SYSUTCDATETIME(), N'Open', -5);
    PRINT 'FAIL - negative AcknowledgedBy was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - negative AcknowledgedBy rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: valid nurse ID';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.CareTeamAssignment (PatientID, NurseID, AssignedFrom)
    VALUES (1, 999, '2026-12-28');
    PRINT 'PASS - positive NurseID accepted.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - NurseID valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CHECK: invalid nurse ID';
BEGIN TRY
    INSERT INTO dbo.CareTeamAssignment (PatientID, NurseID, AssignedFrom)
    VALUES (1, 0, '2026-12-28');
    PRINT 'FAIL - non-positive NurseID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - non-positive NurseID rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'DEFAULT: Patient.Status';
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @PatientStatus NVARCHAR(20);
    INSERT INTO dbo.Patient (FirstName, LastName, WardID)
    VALUES (N'Default', N'Patient', 1);
    SET @PatientStatus = (SELECT Status FROM dbo.Patient WHERE PatientID = SCOPE_IDENTITY());
    IF @PatientStatus = N'Monitored'
        PRINT 'PASS - Patient.Status default is Monitored.';
    ELSE
        PRINT 'FAIL - Patient.Status default did not match.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - Patient.Status default test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'DEFAULT: Device.Status';
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @DeviceStatus NVARCHAR(20);
    INSERT INTO dbo.Device (PatientID, DeviceType)
    VALUES (1, N'Default Test Device');
    SET @DeviceStatus = (SELECT Status FROM dbo.Device WHERE DeviceID = SCOPE_IDENTITY());
    IF @DeviceStatus = N'Active'
        PRINT 'PASS - Device.Status default is Active.';
    ELSE
        PRINT 'FAIL - Device.Status default did not match.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - Device.Status default test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'DEFAULT: Alert.Status';
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @AlertStatus NVARCHAR(20);
    INSERT INTO dbo.Alert (PatientID, Severity, TriggeredAt, AcknowledgedBy)
    VALUES (1, N'Low', SYSUTCDATETIME(), NULL);
    SET @AlertStatus = (SELECT Status FROM dbo.Alert WHERE AlertID = SCOPE_IDENTITY());
    IF @AlertStatus = N'Open'
        PRINT 'PASS - Alert.Status default is Open.';
    ELSE
        PRINT 'FAIL - Alert.Status default did not match.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - Alert.Status default test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'FOREIGN KEY: valid Device.PatientID';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Device (PatientID, DeviceType) VALUES (1, N'Valid FK Device');
    PRINT 'PASS - existing PatientID accepted by Device.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - Device.PatientID valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'FOREIGN KEY: invalid Device.PatientID';
BEGIN TRY
    INSERT INTO dbo.Device (PatientID, DeviceType) VALUES (999999, N'Invalid FK Device');
    PRINT 'FAIL - invalid Device.PatientID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - invalid Device.PatientID rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'FOREIGN KEY: valid VitalReading.DeviceID';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.VitalReading (DeviceID, VitalType, ReadingValue, RecordedAt)
    VALUES (1, N'HeartRate', 80.00, SYSUTCDATETIME());
    PRINT 'PASS - existing DeviceID accepted by VitalReading.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - VitalReading.DeviceID valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'FOREIGN KEY: invalid VitalReading.DeviceID';
BEGIN TRY
    INSERT INTO dbo.VitalReading (DeviceID, VitalType, ReadingValue, RecordedAt)
    VALUES (999999, N'HeartRate', 80.00, SYSUTCDATETIME());
    PRINT 'FAIL - invalid VitalReading.DeviceID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - invalid VitalReading.DeviceID rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'FOREIGN KEY: valid Alert.PatientID';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.Alert (PatientID, Severity, TriggeredAt)
    VALUES (1, N'Low', SYSUTCDATETIME());
    PRINT 'PASS - existing PatientID accepted by Alert.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - Alert.PatientID valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'FOREIGN KEY: invalid Alert.PatientID';
BEGIN TRY
    INSERT INTO dbo.Alert (PatientID, Severity, TriggeredAt)
    VALUES (999999, N'Low', SYSUTCDATETIME());
    PRINT 'FAIL - invalid Alert.PatientID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - invalid Alert.PatientID rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'FOREIGN KEY: valid CareTeamAssignment.PatientID';
BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO dbo.CareTeamAssignment (PatientID, NurseID, AssignedFrom)
    VALUES (1, 998, '2026-12-28');
    PRINT 'PASS - existing PatientID accepted by CareTeamAssignment.';
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT 'FAIL - CareTeamAssignment.PatientID valid-row test: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'FOREIGN KEY: invalid CareTeamAssignment.PatientID';
BEGIN TRY
    INSERT INTO dbo.CareTeamAssignment (PatientID, NurseID, AssignedFrom)
    VALUES (999999, 998, '2026-12-28');
    PRINT 'FAIL - invalid CareTeamAssignment.PatientID was accepted.';
END TRY
BEGIN CATCH
    PRINT 'PASS - invalid CareTeamAssignment.PatientID rejected: ' + ERROR_MESSAGE();
END CATCH;

PRINT 'CONSTRAINT VERIFICATION COMPLETED';
GO
