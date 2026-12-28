# VitalWatch - Sprint 1 Database

**Track:** Python 3.13  
**Database:** Microsoft SQL Server 2025  
**Database name:** `VitalWatchDB`

## Sprint 1 deliverables

- Six-table SQL Server schema with primary keys and the four foreign-key relationships explicitly listed in Section 3.2.
- ER diagram in `diagrams/vitalwatch_erd.png` and editable Mermaid source in `diagrams/vitalwatch_erd.mmd`.
- Sample data: 10 wards, 10 patients, 20 devices, 200 vital readings, 10 alerts and 10 care-team assignments.
- Constraint verification script covering the UNIQUE, CHECK, DEFAULT and FOREIGN KEY constraints in this implementation.
- Initial Python package structure with `__init__.py` files.

## Run in SQL Server Management Studio (SSMS)

Open the files in the `sql` folder and execute them in this order:

1. `01_create_database.sql` - creates and selects `VitalWatchDB`.
2. `02_create_tables.sql` - creates the six tables, constraints and the VitalReading lookup index.
3. `03_insert_sample_data.sql` - inserts the sample records, including 200 VitalReading rows.
4. `04_verify_constraints.sql` - runs valid and invalid insert tests. Expected rejections are caught and reported as `PASS`.
5. `05_review_queries.sql` - displays row counts, patient/device/alert views, recent readings, disconnected devices and the VitalReading index columns.

The sample-data script is intentionally designed for an empty set of tables. It stops rather than duplicating records if sample data already exists.

## Expected sample row counts

| Table | Expected rows |
|---|---:|
| Ward | 10 |
| Patient | 10 |
| Device | 20 |
| VitalReading | 200 |
| Alert | 10 |
| CareTeamAssignment | 10 |

`Device` contains 20 rows so each of the 10 patients has a heart-rate monitor and a pulse oximeter. `VitalReading` contains 10 readings for each device, giving 200 rows in the highest-volume table.

## Constraints and explicit assumptions

The supplied case-study excerpt explicitly defines the primary keys, four foreign keys, three defaults, data types and the `VitalReading(DeviceID, RecordedAt)` index. It does **not** list specific UNIQUE or CHECK rules, although Sprint task S1-T5 asks that these be verified. To make S1-T5 demonstrable, this implementation adds the following sensible domain constraints as implementation assumptions:

- `UQ_Ward_WardName`: ward names are unique.
- `UQ_CareTeamAssignment_Patient_Nurse_Date`: the same nurse cannot be assigned to the same patient twice on the same date.
- CHECK constraints restrict patient status, device status, vital type, positive vital values, alert severity, alert status, positive `AcknowledgedBy` when supplied, and positive `NurseID`.

Confirm these additional allowed values and uniqueness rules with the trainer. They are clearly named in `02_create_tables.sql` and tested in `04_verify_constraints.sql`.

### Patient.WardID ambiguity

`Patient.WardID` is described as the identifier of the related ward, but Section 3.1 shows no Patient foreign key and Section 3.2 lists exactly four relationships without Patient-to-Ward. To preserve the four explicit relationships, this version stores `Patient.WardID` as an integer but does not declare it as a foreign key. The ERD marks this ambiguity. Ask the trainer whether `Patient.WardID` should reference `Ward.WardID`; if yes, add that fifth relationship and test it too.

### Nurse references

The case study has no Nurse table. Therefore, `NurseID` and `AcknowledgedBy` are stored as integer identifiers without foreign keys, as specified.

## SQL Server type decisions

- Text columns use `NVARCHAR(n)`.
- Auto-generated keys use `INT IDENTITY(1,1)`; `VitalReading.ReadingID` uses `BIGINT IDENTITY(1,1)`.
- `ReadingValue` uses `DECIMAL(6,2)`.
- `RecordedAt` and `TriggeredAt` use `DATETIME2(6)` because SQL Server `TIMESTAMP` is a row-versioning type, not a date/time type.
- The lookup index is `IX_VitalReading_DeviceID_RecordedAt` on `(DeviceID, RecordedAt)`.

## Python package structure

```text
VitalWatch_Sprint1_SQLServer2025/
├── entity/
├── dao/
├── exception/
├── util/
├── main/
├── tests/
├── diagrams/
├── sql/
├── db.properties.example
└── requirements.txt
```

The Python folders are packages and each contains `__init__.py`. Database connectivity and application-layer code will be added in the later sprints.
