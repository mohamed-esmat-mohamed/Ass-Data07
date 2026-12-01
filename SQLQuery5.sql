
-- Ass7

USE Hospital;
GO

CREATE OR ALTER PROCEDURE GetAllPatients
AS
BEGIN
    SELECT * FROM Patients;
END;
GO

CREATE OR ALTER PROCEDURE GetAllConsultants
AS
BEGIN
    SELECT Id, Name, Salary
    FROM Consultants;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientsWithWards
AS
BEGIN
    SELECT
        P.Id,
        P.Name,
        P.DOB,
        W.Name AS WardName
    FROM Patients P
    LEFT JOIN Wards W ON P.WardId = W.Id;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientById
    @PatientId INT
AS
BEGIN
    SELECT *
    FROM Patients
    WHERE Id = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE GetConsultantsByMinSalary
    @MinSalary DECIMAL(18,2)
AS
BEGIN
    SELECT *
    FROM Consultants
    WHERE Salary >= @MinSalary;
END;
GO

-- Changed procedure name to avoid object type conflict
CREATE OR ALTER PROCEDURE GetPatientsByWard_SP
    @WardId INT
AS
BEGIN
    SELECT *
    FROM Patients
    WHERE WardId = @WardId;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientCount
    @TotalPatients INT OUTPUT
AS
BEGIN
    SELECT @TotalPatients = COUNT(*)
    FROM Patients;
END;
GO

CREATE OR ALTER PROCEDURE GetAverageConsultantSalary
    @AverageSalary DECIMAL(18,2) OUTPUT
AS
BEGIN
    SELECT @AverageSalary = AVG(Salary)
    FROM Consultants;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientMedicationQuantity
    @PatientId INT,
    @TotalQuantity DECIMAL(18,2) OUTPUT
AS
BEGIN
    SELECT @TotalQuantity =
        ISNULL(SUM(TRY_CONVERT(DECIMAL(18,2), Dosage)), 0)
    FROM DrugAdministrations
    WHERE PatientId = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE IncreaseSalary
    @Salary DECIMAL(18,2) OUTPUT,
    @Percentage DECIMAL(5,2)
AS
BEGIN
    SET @Salary = @Salary + (@Salary * @Percentage / 100);
END;
GO

CREATE OR ALTER PROCEDURE IncreaseMedicationQuantity
    @Quantity DECIMAL(18,2) OUTPUT,
    @AdditionalQuantity DECIMAL(18,2)
AS
BEGIN
    SET @Quantity = @Quantity + @AdditionalQuantity;
END;
GO

CREATE OR ALTER PROCEDURE ConvertMonthlyToAnnualSalary
    @MonthlySalary DECIMAL(18,2) OUTPUT
AS
BEGIN
    SET @MonthlySalary = @MonthlySalary * 12;
END;
GO

CREATE OR ALTER PROCEDURE InsertPatientWithErrorHandling
    @Id INT,
    @Name NVARCHAR(100),
    @DOB DATE,
    @WardId INT
AS
BEGIN
    BEGIN TRY
        INSERT INTO Patients (Id, Name, DOB, WardId)
        VALUES (@Id, @Name, @DOB, @WardId);
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE UpdateConsultantWithErrorHandling
    @Id INT,
    @Salary DECIMAL(18,2)
AS
BEGIN
    BEGIN TRY
        UPDATE Consultants
        SET Salary = @Salary
        WHERE Id = @Id;

        IF @@ROWCOUNT = 0
            THROW 50001, 'Consultant not found', 1;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE DeletePatientWithErrorHandling
    @PatientId INT
AS
BEGIN
    BEGIN TRY
        DELETE FROM Patients
        WHERE Id = @PatientId;

        IF @@ROWCOUNT = 0
            THROW 50002, 'Patient not found', 1;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE AddPatient
    @Id INT,
    @Name NVARCHAR(100),
    @DOB DATE,
    @WardId INT
AS
BEGIN
    INSERT INTO Patients (Id, Name, DOB, WardId)
    VALUES (@Id, @Name, @DOB, @WardId);
END;
GO

CREATE OR ALTER PROCEDURE AddConsultant
    @Id INT,
    @Name NVARCHAR(100),
    @Salary DECIMAL(18,2)
AS
BEGIN
    INSERT INTO Consultants (Id, Name, Salary)
    VALUES (@Id, @Name, @Salary);
END;
GO

CREATE OR ALTER PROCEDURE RecordMedicationAdministration
    @NurseId INT,
    @DrugCode INT,
    @PatientId INT,
    @Dosage NVARCHAR(100),
    @Date DATE,
    @Time TIME
AS
BEGIN
    INSERT INTO DrugAdministrations
        (NurseId, DrugCode, PatientId, Dosage, DATE, Time)
    VALUES
        (@NurseId, @DrugCode, @PatientId, @Dosage, @Date, @Time);
END;
GO

CREATE OR ALTER PROCEDURE UpdatePatientInformation
    @PatientId INT,
    @Name NVARCHAR(100),
    @DOB DATE,
    @WardId INT
AS
BEGIN
    UPDATE Patients
    SET Name = @Name,
        DOB = @DOB,
        WardId = @WardId
    WHERE Id = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE UpdateConsultantSalary
    @Id INT,
    @Salary DECIMAL(18,2)
AS
BEGIN
    UPDATE Consultants
    SET Salary = @Salary
    WHERE Id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE IncreaseNurseSalary
    @NurseId INT,
    @Percentage DECIMAL(5,2)
AS
BEGIN
    UPDATE Nurses
    SET Salary = Salary + (Salary * @Percentage / 100)
    WHERE Number = @NurseId;
END;
GO

CREATE OR ALTER PROCEDURE DeletePatient
    @PatientId INT
AS
BEGIN
    DELETE FROM Patients
    WHERE Id = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE DeleteConsultant
    @ConsultantId INT
AS
BEGIN
    DELETE FROM Consultants
    WHERE Id = @ConsultantId;
END;
GO

CREATE OR ALTER PROCEDURE DeleteMedicationAdministration
    @NurseId INT,
    @DrugCode INT,
    @PatientId INT,
    @Date DATE,
    @Time TIME
AS
BEGIN
    DELETE FROM DrugAdministrations
    WHERE NurseId = @NurseId
      AND DrugCode = @DrugCode
      AND PatientId = @PatientId
      AND DATE = @Date
      AND Time = @Time;
END;
GO

--INSERT INTO



--====================================================
--===================================================




USE Hospital;
GO

-- Question 1
DROP TABLE IF EXISTS PatientsProcedureResult;
GO

CREATE TABLE PatientsProcedureResult
(
    Id INT,
    Name NVARCHAR(100),
    DOB DATE,
    WardId INT
);
GO

INSERT INTO PatientsProcedureResult
EXEC GetAllPatients;
GO


-- Question 2
DROP TABLE IF EXISTS HighSalaryConsultants;
GO

CREATE TABLE HighSalaryConsultants
(
    Id INT,
    Name NVARCHAR(100),
    Salary DECIMAL(18,2)
);
GO

INSERT INTO HighSalaryConsultants
EXEC GetConsultantsByMinSalary @MinSalary = 50000;
GO


-- Question 3
DROP TABLE IF EXISTS WardPatientsResult;
GO

CREATE TABLE WardPatientsResult
(
    Id INT,
    Name NVARCHAR(100),
    DOB DATE,
    WardId INT
);
GO

INSERT INTO WardPatientsResult
EXEC GetPatientsByWard_SP @WardId = 1;
GO


-- Display Results
SELECT * FROM PatientsProcedureResult;
SELECT * FROM HighSalaryConsultants;
SELECT * FROM WardPatientsResult;
GO


--=================================
--==============================
--==================================================





USE Hospital;
GO

DROP TABLE IF EXISTS PatientAudit;
DROP TABLE IF EXISTS ConsultantSalaryAudit;
DROP TABLE IF EXISTS PatientWardAudit;
DROP TABLE IF EXISTS DeletedPatients;
DROP TABLE IF EXISTS DeletedConsultants;
GO

CREATE TABLE PatientAudit
(
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    PatientId INT,
    OperationType NVARCHAR(20),
    OperationDate DATETIME DEFAULT GETDATE()
);
GO

CREATE OR ALTER TRIGGER TR_Patient_AfterInsert
ON Patients
AFTER INSERT
AS
BEGIN
    INSERT INTO PatientAudit (PatientId, OperationType)
    SELECT Id, 'INSERT'
    FROM inserted;
END;
GO

CREATE TABLE ConsultantSalaryAudit
(
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    ConsultantId INT,
    OldSalary DECIMAL(18,2),
    NewSalary DECIMAL(18,2),
    OperationDate DATETIME DEFAULT GETDATE()
);
GO

CREATE OR ALTER TRIGGER TR_Consultant_SalaryAudit
ON Consultants
AFTER UPDATE
AS
BEGIN
    INSERT INTO ConsultantSalaryAudit
        (ConsultantId, OldSalary, NewSalary)
    SELECT
        D.Id,
        D.Salary,
        I.Salary
    FROM deleted D
    INNER JOIN inserted I ON D.Id = I.Id
    WHERE D.Salary <> I.Salary;
END;
GO

CREATE TABLE PatientWardAudit
(
    AuditId INT IDENTITY(1,1) PRIMARY KEY,
    PatientId INT,
    OldWardId INT,
    NewWardId INT,
    OperationDate DATETIME DEFAULT GETDATE()
);
GO

CREATE OR ALTER TRIGGER TR_Patient_WardAudit
ON Patients
AFTER UPDATE
AS
BEGIN
    INSERT INTO PatientWardAudit
        (PatientId, OldWardId, NewWardId)
    SELECT
        D.Id,
        D.WardId,
        I.WardId
    FROM deleted D
    INNER JOIN inserted I ON D.Id = I.Id
    WHERE ISNULL(D.WardId, -1) <> ISNULL(I.WardId, -1);
END;
GO

CREATE TABLE DeletedPatients
(
    Id INT,
    Name NVARCHAR(100),
    DOB DATE,
    WardId INT,
    DeletedDate DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE DeletedConsultants
(
    Id INT,
    Name NVARCHAR(100),
    Salary DECIMAL(18,2),
    DeletedDate DATETIME DEFAULT GETDATE()
);
GO

CREATE OR ALTER TRIGGER TR_Consultant_AfterDelete
ON Consultants
AFTER DELETE
AS
BEGIN
    INSERT INTO DeletedConsultants (Id, Name, Salary)
    SELECT Id, Name, Salary
    FROM deleted;
END;
GO

CREATE OR ALTER TRIGGER TR_Consultant_ShowSalaryChanges
ON Consultants
AFTER UPDATE
AS
BEGIN
    SELECT
        D.Id AS ConsultantId,
        D.Salary AS OldSalary,
        I.Salary AS NewSalary
    FROM deleted D
    INNER JOIN inserted I ON D.Id = I.Id
    WHERE D.Salary <> I.Salary;
END;
GO

CREATE OR ALTER TRIGGER TR_Patient_ShowWardChanges
ON Patients
AFTER UPDATE
AS
BEGIN
    SELECT
        D.Id AS PatientId,
        D.WardId AS OldWard,
        I.WardId AS NewWard
    FROM deleted D
    INNER JOIN inserted I ON D.Id = I.Id
    WHERE ISNULL(D.WardId, -1) <> ISNULL(I.WardId, -1);
END;
GO

IF NOT EXISTS (SELECT 1 FROM Patients WHERE Id = 9001)
BEGIN
    INSERT INTO Patients (Id, Name, DOB, WardId)
    VALUES (9001, 'Patient One', '2000-01-01', 1);
END;

IF NOT EXISTS (SELECT 1 FROM Patients WHERE Id = 9002)
BEGIN
    INSERT INTO Patients (Id, Name, DOB, WardId)
    VALUES (9002, 'Patient Two', '2001-02-02', 1);
END;

IF NOT EXISTS (SELECT 1 FROM Patients WHERE Id = 9003)
BEGIN
    INSERT INTO Patients (Id, Name, DOB, WardId)
    VALUES (9003, 'Patient Three', '2002-03-03', 1);
END;
GO

SELECT * FROM PatientAudit;
SELECT * FROM ConsultantSalaryAudit;
SELECT * FROM PatientWardAudit;
SELECT * FROM DeletedPatients;
SELECT * FROM DeletedConsultants;
GO
--===========================================
--==INSTEAD OF Triggers===========



Go

CREATE OR ALTER TRIGGER TR_Patient_ValidateInsert
ON Patients
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted WHERE WardId IS NULL)
    BEGIN
        THROW 50003, 'WardId cannot be NULL', 1;
    END;

    IF EXISTS (SELECT 1 FROM inserted WHERE DOB > CAST(GETDATE() AS DATE))
    BEGIN
        THROW 50004, 'Date of birth cannot be in the future', 1;
    END;

    INSERT INTO Patients (Id, Name, DOB, WardId)
    SELECT Id, Name, DOB, WardId
    FROM inserted;
END;
GO

CREATE OR ALTER TRIGGER TR_Consultant_PreventSalaryReduction
ON Consultants
INSTEAD OF UPDATE
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM inserted I
        INNER JOIN deleted D ON I.Id = D.Id
        WHERE I.Salary < D.Salary
    )
    BEGIN
        THROW 50005, 'Salary reduction is not allowed', 1;
    END;

    UPDATE C
    SET C.Name = I.Name,
        C.Salary = I.Salary
    FROM Consultants C
    INNER JOIN inserted I ON C.Id = I.Id;
END;
GO

CREATE OR ALTER TRIGGER TR_Patient_ControlUpdate
ON Patients
INSTEAD OF UPDATE
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM inserted I
        INNER JOIN deleted D ON I.Id = D.Id
        WHERE I.Id <> D.Id
    )
    BEGIN
        THROW 50006, 'Patient ID cannot be changed', 1;
    END;

    UPDATE P
    SET P.Name = I.Name,
        P.DOB = I.DOB,
        P.WardId = I.WardId
    FROM Patients P
    INNER JOIN inserted I ON P.Id = I.Id;
END;
GO

CREATE OR ALTER TRIGGER TR_Patient_PreventDelete
ON Patients
INSTEAD OF DELETE
AS
BEGIN
    THROW 50007, 'Patient deletion is not allowed', 1;
END;
GO


--===================================
--   ===================================





CREATE OR ALTER TRIGGER TR_Patient_PreventDelete
ON Patients
INSTEAD OF DELETE
AS
BEGIN
    INSERT INTO DeletedPatients (Id, Name, DOB, WardId)
    SELECT Id, Name, DOB, WardId
    FROM deleted;

    DELETE P
    FROM Patients P
    INNER JOIN deleted D ON P.Id = D.Id;
END;
GO











USE Hospital;
GO

CREATE OR ALTER PROCEDURE AddPatientWithAudit
    @Id INT,
    @Name NVARCHAR(100),
    @DOB DATE,
    @WardId INT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Patients WHERE Id = @Id)
    BEGIN
        THROW 50010, 'Patient already exists', 1;
    END;

    INSERT INTO Patients (Id, Name, DOB, WardId)
    VALUES (@Id, @Name, @DOB, @WardId);
END;
GO

EXEC AddPatientWithAudit
    @Id = 9011,
    @Name = 'Test Patient',
    @DOB = '2000-01-01',
    @WardId = 1;
GO

CREATE OR ALTER PROCEDURE UpdateConsultantWithAudit
    @Id INT,
    @NewSalary DECIMAL(18,2)
AS
BEGIN
    UPDATE Consultants
    SET Salary = @NewSalary
    WHERE Id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE DeletePatientWithArchive
    @PatientId INT
AS
BEGIN
    DELETE FROM Patients
    WHERE Id = @PatientId;
END;
GO

CREATE OR ALTER PROCEDURE UpdatePatientWardAndAddMedication
    @PatientId INT,
    @WardId INT,
    @NurseId INT,
    @DrugCode INT,
    @Dosage NVARCHAR(100),
    @Date DATE,
    @Time TIME
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Patients
        SET WardId = @WardId
        WHERE Id = @PatientId;

        IF @@ROWCOUNT = 0
            THROW 50008, 'Patient not found', 1;

        INSERT INTO DrugAdministrations
            (NurseId, DrugCode, PatientId, Dosage, DATE, Time)
        VALUES
            (@NurseId, @DrugCode, @PatientId, @Dosage, @Date, @Time);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO


--Stored Procedures===========================






CREATE OR ALTER PROCEDURE GetHospitalStatistics
AS
BEGIN
    SELECT
        (SELECT COUNT(*) FROM Patients) AS TotalPatients,
        (SELECT COUNT(*) FROM Consultants) AS TotalConsultants,
        (SELECT AVG(Salary) FROM Consultants) AS AverageConsultantSalary,
        (
            SELECT ISNULL(
                SUM(TRY_CONVERT(DECIMAL(18,2), Dosage)), 0
            )
            FROM DrugAdministrations
        ) AS TotalMedicationQuantity;
END;
GO

CREATE OR ALTER PROCEDURE GetPatientMedicationQuantityWithErrorHandling
    @PatientId INT,
    @TotalQuantity DECIMAL(18,2) OUTPUT
AS
BEGIN
    BEGIN TRY
        SELECT @TotalQuantity =
            ISNULL(SUM(TRY_CONVERT(DECIMAL(18,2), Dosage)), 0)
        FROM DrugAdministrations
        WHERE PatientId = @PatientId;
    END TRY
    BEGIN CATCH
        SET @TotalQuantity = 0;
        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE GetFinalPatientSummary
    @PatientId INT
AS
BEGIN
    BEGIN TRY
        SELECT
            P.Id,
            P.Name,
            P.DOB,
            W.Name AS WardName,
            COUNT(DA.PatientId) AS MedicationAdministrations,
            ISNULL(
                SUM(TRY_CONVERT(DECIMAL(18,2), DA.Dosage)), 0
            ) AS TotalMedicationQuantity
        FROM Patients P
        LEFT JOIN Wards W
            ON P.WardId = W.Id
        LEFT JOIN DrugAdministrations DA
            ON P.Id = DA.PatientId
        WHERE P.Id = @PatientId
        GROUP BY
            P.Id,
            P.Name,
            P.DOB,
            W.Name;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS ErrorMessage;
    END CATCH;
END;
GO