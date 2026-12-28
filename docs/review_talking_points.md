# Sprint 1 review - quick explanation

## 60-second project explanation

VitalWatchDB stores patients, wards, wearable devices, vital readings, alerts and care-team assignments. Each table has its own primary key. The four foreign-key relationships explicitly listed in the case study connect Device to Patient, VitalReading to Device, Alert to Patient and CareTeamAssignment to Patient. The VitalReading table is the highest-volume table because wearable devices produce repeated measurements, so the sample data contains 200 readings. A composite index on DeviceID and RecordedAt supports a device's time-ordered reading history.

## Questions the reviewer may ask

**Why is VitalReading.ReadingID BIGINT?**  
Vital readings are generated frequently, so the identifier needs more capacity than the smaller reference tables.

**Why use DATETIME2(6) instead of TIMESTAMP?**  
In SQL Server, TIMESTAMP is a row-versioning type, not a date/time type. DATETIME2(6) stores date/time values with six fractional-second digits.

**Why is there an index on DeviceID and RecordedAt?**  
A common history query filters by device and sorts or filters by recording time. The composite index supports that access pattern.

**Why are there 20 devices but 10 patients?**  
The sample creates two devices per patient: one heart-rate monitor and one pulse oximeter.

**How are 200 vital readings created?**  
The seed script takes 20 devices and generates 10 readings per device: 20 x 10 = 200.

**Why does Patient.WardID not have a foreign key in this version?**  
The column is present, but Section 3.1 leaves the Patient foreign-key list blank and Section 3.2 lists only four relationships. This inconsistency is documented and needs trainer confirmation. If the trainer confirms the intended relationship, add `FOREIGN KEY (WardID) REFERENCES dbo.Ward(WardID)` and include its valid/invalid FK tests.

**Why are NurseID and AcknowledgedBy not foreign keys?**  
The supplied design has no Nurse table. The two values are therefore stored as integer identifiers without inventing a seventh entity.

**Where did the UNIQUE and CHECK rules come from?**  
The supplied excerpt does not enumerate them, but Sprint 1 task S1-T5 requires them to be tested. The implementation adds clearly documented assumptions for unique ward names, duplicate assignment prevention and sensible allowed-value/positive-value checks. Confirm the exact allowed values and uniqueness rules with the trainer.

## Demo sequence

1. Open the ER diagram and identify the six entities and four specified relationships.
2. In SSMS, show the six tables under `VitalWatchDB` and point out their primary keys and foreign keys.
3. Run `05_review_queries.sql` and show the sample row counts, recent vital readings and disconnected devices.
4. Run `04_verify_constraints.sql` and show PASS messages for accepted valid rows, defaults, and rejected invalid rows.
5. Show `IX_VitalReading_DeviceID_RecordedAt` in the index query results.
