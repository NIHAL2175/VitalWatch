# Constraint assumptions to confirm with the trainer

The supplied Section 3.3 excerpt does not enumerate UNIQUE or CHECK constraints, while Sprint task S1-T5 requires tests for both. This implementation therefore uses clearly named assumptions:

| Constraint | Implementation rule |
|---|---|
| UQ_Ward_WardName | WardName must be unique. |
| UQ_CareTeamAssignment_Patient_Nurse_Date | PatientID + NurseID + AssignedFrom must be unique. |
| CK_Patient_Status | Monitored, Stable, Critical, Discharged. |
| CK_Device_Status | Active, Disconnected, Inactive. |
| CK_VitalReading_VitalType | HeartRate or SpO2. |
| CK_VitalReading_ReadingValue | ReadingValue must be greater than zero. |
| CK_Alert_Severity | Low, Medium, High, Critical. |
| CK_Alert_Status | Open, Acknowledged, Closed. |
| CK_Alert_AcknowledgedBy | NULL or a positive integer. |
| CK_CareTeamAssignment_NurseID | NurseID must be positive. |

`Patient.WardID` is not made a foreign key because the supplied relationship section lists only four relationships and the Patient foreign-key column in Section 3.1 is shown as blank. Confirm whether the trainer expects an additional Patient-to-Ward relationship.
