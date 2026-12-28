IF DB_ID(N'VitalWatchDB') IS NULL
BEGIN
    CREATE DATABASE VitalWatchDB;
END;
GO

USE VitalWatchDB;
GO

SELECT DB_NAME() AS CurrentDatabase;
GO
