SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[GetMonthName] (@InputDate date)
RETURNS varchar(20)
AS
BEGIN
    RETURN DATENAME(MONTH, @InputDate)
END
GO

-----------------------------

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[GetValuesBetween] (@Start int, @End int)
RETURNS @Result TABLE 
(
    Value int
)
AS
BEGIN
    DECLARE @Current int = @Start
    WHILE @Current <= @End
    BEGIN
        INSERT INTO @Result (Value)
        VALUES (@Current)
        SET @Current = @Current + 1
    END
    RETURN
END
GO

--------------------------------
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[GetStudentDepartment] (@StudentId int)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        s.St_Id,
        ISNULL(s.St_Fname + ' ' + s.St_Lname, 'Unknown') AS FullName,
        ISNULL(d.Dept_Name, 'No Department') AS DepartmentName
    FROM [dbo].[Student] s
    LEFT JOIN [dbo].[Department] d ON s.Dept_Id = d.Dept_Id
    WHERE s.St_Id = @StudentId
)
GO

------------------------------------------
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[CheckStudentName] (@StudentId int)
RETURNS varchar(100)
AS
BEGIN
    DECLARE @Fname nvarchar(50)
    DECLARE @Lname nchar(10)
    DECLARE @Message varchar(100)
    
    SELECT @Fname = St_Fname, @Lname = St_Lname
    FROM [dbo].[Student]
    WHERE St_Id = @StudentId
    
    SET @Message = 
        CASE 
            WHEN @Fname IS NULL AND @Lname IS NULL THEN 'First name & last name are null'
            WHEN @Fname IS NULL THEN 'first name is null'
            WHEN @Lname IS NULL THEN 'last name is null'
            ELSE 'First name & last name are not null'
        END
    
    RETURN @Message
END
GO
--------------------------------------------
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[GetManagerHireDate] (@DateFormat int)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        d.Dept_Name,
        i.Ins_Name AS ManagerName,
        CASE @DateFormat
            WHEN 101 THEN CONVERT(varchar, d.Manager_hiredate, 101) -- mm/dd/yyyy
            WHEN 103 THEN CONVERT(varchar, d.Manager_hiredate, 103) -- dd/mm/yyyy
            WHEN 104 THEN CONVERT(varchar, d.Manager_hiredate, 104) -- dd.mm.yyyy
            WHEN 120 THEN CONVERT(varchar, d.Manager_hiredate, 120) -- yyyy-mm-dd
            ELSE CONVERT(varchar, d.Manager_hiredate, 101) -- default to mm/dd/yyyy
        END AS HireDate
    FROM [dbo].[Department] d
    JOIN [dbo].[Instructor] i ON d.Dept_Manager = i.Ins_Id
    WHERE d.Manager_hiredate IS NOT NULL
)
GO
-------------------------------------------------
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[GetStudentNameByType] (@NameType varchar(20))
RETURNS @Result TABLE 
(
    StudentId int,
    Name varchar(max)
)
AS
BEGIN
    IF @NameType = 'first name'
        INSERT INTO @Result
        SELECT St_Id, ISNULL(St_Fname, 'Unknown') 
        FROM [dbo].[Student]
    ELSE IF @NameType = 'last name'
        INSERT INTO @Result
        SELECT St_Id, ISNULL(St_Lname, 'Unknown') 
        FROM [dbo].[Student]
    ELSE IF @NameType = 'full name'
        INSERT INTO @Result
        SELECT St_Id, ISNULL(St_Fname + ' ' + St_Lname, 'Unknown') 
        FROM [dbo].[Student]
    RETURN
END
GO



---------------------------
USE [MyCompany]
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[GetEmployeesByProject] (@ProjectNo int)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        e.EmpId,
        e.EmpName
    FROM [dbo].[Employee] e
    INNER JOIN [dbo].[ProjectEmployee] pe ON e.EmpId = pe.EmpId
    WHERE pe.ProjectNo = @ProjectNo
)
GO